'use strict';

const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');
const os = require('node:os');
const { spawn } = require('node:child_process');

const ROOT = __dirname;
const PORT = Number(process.env.DASHBOARD_PORT || 3000);
const HOST = process.env.DASHBOARD_HOST || '127.0.0.1';
const RECORDINGS = path.join(ROOT, 'recordings');
const MEDIAMTX_API = 'http://127.0.0.1:9997/v3/paths/list';
const cameras = {
  camera_1: { name: 'Camera 01', stream: 'live/phone_1' },
  camera_2: { name: 'Camera 02', stream: 'live/phone_2' },
};
const recorders = Object.fromEntries(Object.keys(cameras).map(id => [id, {
  child: null, recording: false, converting: false, startedAt: null,
  error: null, lastFile: null,
}]));
const playlists = Object.fromEntries(['all', ...Object.keys(cameras)].map(id => [id, {
  mode: 'once', shuffle: false, commandId: 0, command: null, acknowledged: true,
  currentFile: null, currentTime: 0, duration: 0, status: 'waiting', lastSeen: 0,
}]));

function send(res, status, value, type = 'application/json; charset=utf-8') {
  const body = type.startsWith('application/json') ? JSON.stringify(value) : value;
  res.writeHead(status, { 'Content-Type': type, 'Cache-Control': 'no-store', 'X-Content-Type-Options': 'nosniff' });
  res.end(body);
}

function formatBytes(n) {
  if (n < 1024 * 1024) return `${Math.max(1, Math.round(n / 1024))} KB`;
  if (n < 1024 ** 3) return `${(n / 1024 ** 2).toFixed(1)} MB`;
  return `${(n / 1024 ** 3).toFixed(2)} GB`;
}

function findFfmpeg() {
  const candidates = [
    process.env.FFMPEG_PATH,
    path.join(ROOT, 'ffmpeg.exe'),
    'C:\\ffmpeg-2026-08-23-git-1019f8f036-essentials_build\\bin\\ffmpeg.exe',
    ...String(process.env.PATH || '').split(path.delimiter).map(dir => path.join(dir, 'ffmpeg.exe')),
  ].filter(Boolean);
  return candidates.find(file => fs.existsSync(file)) || 'ffmpeg';
}

function elapsed(startedAt) {
  if (!startedAt) return '00:00';
  const seconds = Math.floor((Date.now() - startedAt) / 1000);
  return `${String(Math.floor(seconds / 60)).padStart(2, '0')}:${String(seconds % 60).padStart(2, '0')}`;
}

async function mediaStatus() {
  try {
    const response = await fetch(MEDIAMTX_API, { signal: AbortSignal.timeout(1200) });
    if (!response.ok) throw new Error('MediaMTX API unavailable');
    const result = await response.json();
    const paths = result.items || [];
    return Object.fromEntries(Object.entries(cameras).map(([id, camera]) => {
      const found = paths.find(item => item.name === camera.stream);
      return [id, Boolean(found && found.ready)];
    }));
  } catch {
    return Object.fromEntries(Object.keys(cameras).map(id => [id, false]));
  }
}

async function libraryItems() {
  const items = [];
  async function visit(dir) {
    let entries;
    try { entries = await fs.promises.readdir(dir, { withFileTypes: true }); }
    catch (e) { if (e.code === 'ENOENT') return; throw e; }
    for (const entry of entries) {
      const full = path.join(dir, entry.name);
      if (entry.isDirectory()) await visit(full);
      else if (entry.isFile() && /\.(mkv|mp4)$/i.test(entry.name)) {
        const stat = await fs.promises.stat(full);
        const relative = path.relative(RECORDINGS, full).split(path.sep).join('/');
        items.push({ file: relative, name: entry.name, folder: path.dirname(relative).split(path.sep).join('/'), format: path.extname(entry.name).slice(1), size: formatBytes(stat.size), modified: stat.mtimeMs });
      }
    }
  }
  await visit(RECORDINGS);
  return items.sort((a, b) => b.modified - a.modified);
}

function finishRecorder(id, code, signal, stderr) {
  const state = recorders[id];
  clearInterval(state.timer);
  state.timer = null;
  state.child = null;
  state.recording = false;
  state.startedAt = null;
  const source = state.lastFile;
  if (source && code === 0) {
    state.converting = true;
    const target = source.replace(/\.mkv$/i, '.mp4');
    const temp = `${target}.tmp`;
    const convert = spawn(findFfmpeg(), ['-hide_banner', '-y', '-i', source, '-map', '0', '-c', 'copy', '-movflags', '+faststart', '-f', 'mp4', temp], { windowsHide: true, stdio: ['ignore', 'ignore', 'pipe'] });
    let convertError = '';
    convert.stderr.on('data', data => { convertError = (convertError + data.toString()).slice(-3000); });
    convert.on('error', error => { state.converting = false; state.error = `MP4 conversion failed: ${error.message}`; });
    convert.on('close', async convertCode => {
      state.converting = false;
      if (convertCode === 0) {
        try { await fs.promises.rename(temp, target); state.error = null; }
        catch (e) { state.error = `Could not finalize MP4: ${e.message}`; }
      } else {
        state.error = `MP4 conversion failed. The MKV is saved. ${convertError.trim().split('\n').slice(-1)[0] || ''}`.trim();
        await fs.promises.rm(temp, { force: true }).catch(() => {});
      }
    });
    state.stopping = false;
    return;
  }
  if (state.stopping) state.stopping = false;
  if (code !== 0 && code !== null) state.error = stderr.trim().split('\n').slice(-1)[0] || `FFmpeg exited with code ${code}`;
  else if (signal && signal !== 'SIGINT') state.error = `FFmpeg stopped (${signal})`;
}

async function startRecording(id) {
  const state = recorders[id];
  if (state.recording || state.converting) throw new Error('This camera is already recording or converting.');
  if (!(await mediaStatus())[id]) throw new Error('Camera is offline. Start its phone stream, then try again.');
  state.error = null;
  const camera = cameras[id];
  const date = new Date();
  const day = `${date.getFullYear()}-${String(date.getMonth() + 1).padStart(2, '0')}-${String(date.getDate()).padStart(2, '0')}`;
  const stamp = `${day}_${String(date.getHours()).padStart(2, '0')}-${String(date.getMinutes()).padStart(2, '0')}-${String(date.getSeconds()).padStart(2, '0')}-${String(date.getMilliseconds()).padStart(3, '0')}`;
  const dir = path.join(RECORDINGS, day, id);
  await fs.promises.mkdir(dir, { recursive: true });
  const output = path.join(dir, `${id}_${stamp}.mkv`);
  state.lastFile = output;
  const child = spawn(findFfmpeg(), [
    '-hide_banner', '-loglevel', 'warning', '-rtsp_transport', 'tcp',
    '-i', `rtsp://127.0.0.1:8554/${camera.stream}`,
    '-map', '0', '-c', 'copy', '-f', 'matroska', output,
  ], { windowsHide: true, stdio: ['pipe', 'ignore', 'pipe'] });
  let stderr = '';
  child.stderr.on('data', data => { stderr = (stderr + data.toString()).slice(-5000); });
  child.once('error', error => {
    state.recording = false;
    state.child = null;
    state.startedAt = null;
    state.error = `Could not start FFmpeg: ${error.message}`;
  });
  child.once('close', (code, signal) => finishRecorder(id, code, signal, stderr));
  state.child = child;
  state.recording = true;
  state.startedAt = Date.now();
  state.stopping = false;
}

function stopRecording(id) {
  const state = recorders[id];
  if (!state.recording || !state.child) throw new Error('This camera is not recording.');
  state.stopping = true;
  state.child.stdin.write('q\n', error => {
    if (error && state.child) state.child.kill();
  });
}

function validId(id) { return Object.prototype.hasOwnProperty.call(cameras, id); }

async function readBody(req) {
  let body = '';
  for await (const chunk of req) body += chunk;
  if (body.length > 4096) throw new Error('Request too large.');
  return body;
}

async function handle(req, res) {
  const url = new URL(req.url, `http://${req.headers.host || '127.0.0.1'}`);
  if (req.method === 'GET' && url.pathname === '/') {
    try { send(res, 200, await fs.promises.readFile(path.join(ROOT, 'dashboard.html'), 'utf8'), 'text/html; charset=utf-8'); }
    catch (e) { send(res, 500, { error: e.message }); }
    return;
  }
  if (req.method === 'GET' && url.pathname === '/obs-playlist') {
    try { send(res, 200, await fs.promises.readFile(path.join(ROOT, 'obs-playlist.html'), 'utf8'), 'text/html; charset=utf-8'); }
    catch (e) { send(res, 500, { error: e.message }); }
    return;
  }
  if (req.method === 'GET' && url.pathname === '/api/status') {
    const online = await mediaStatus();
    const result = {};
    for (const [id, state] of Object.entries(recorders)) result[id] = {
      online: online[id], recording: state.recording, converting: state.converting,
      elapsed: state.recording ? elapsed(state.startedAt) : null, error: state.error,
    };
    send(res, 200, { cameras: result }); return;
  }
  if (req.method === 'GET' && url.pathname === '/api/recordings') {
    try { send(res, 200, { items: await libraryItems() }); }
    catch (e) { send(res, 500, { error: e.message }); }
    return;
  }
  if (url.pathname === '/api/obs/control' && req.method === 'GET') {
    const camera = url.searchParams.get('camera') || 'all';
    if (!playlists[camera]) { send(res, 400, { error: 'Choose all, camera_1, or camera_2.' }); return; }
    const playback = playlists[camera];
    send(res, 200, { ...playback, connected: Date.now() - playback.lastSeen < 5000, command: playback.acknowledged ? null : playback.command }); return;
  }
  if (url.pathname === '/api/obs/control' && req.method === 'POST') {
    let data;
    try { data = JSON.parse(await readBody(req) || '{}'); }
    catch (e) { send(res, 400, { error: e.message }); return; }
    const camera = data.camera || 'all';
    if (!playlists[camera]) { send(res, 400, { error: 'Choose all, camera_1, or camera_2.' }); return; }
    const playback = playlists[camera];
    if (data.mode !== undefined) {
      if (!['once', 'playlist', 'single'].includes(data.mode)) { send(res, 400, { error: 'Choose once, playlist, or single mode.' }); return; }
      playback.mode = data.mode;
    }
    if (data.shuffle !== undefined) {
      if (typeof data.shuffle !== 'boolean') { send(res, 400, { error: 'Shuffle must be true or false.' }); return; }
      playback.shuffle = data.shuffle;
    }
    if (data.action !== undefined) {
      if (!['play', 'next', 'schedule', 'pause', 'stop', 'resume', 'replay', 'seek'].includes(data.action)) { send(res, 400, { error: 'Unknown playback command.' }); return; }
      let file = null;
      if (['play', 'next', 'schedule'].includes(data.action)) {
        const found = (await libraryItems()).find(item => item.file === data.file && item.format.toLowerCase() === 'mp4');
        if (!found) { send(res, 404, { error: 'Choose a completed MP4 recording.' }); return; }
        if (camera !== 'all' && !found.file.split('/').includes(camera)) { send(res, 400, { error: 'That recording belongs to the other camera.' }); return; }
        file = found.file;
      }
      let at = null;
      if (data.action === 'schedule') {
        const timestamp = Date.parse(data.at);
        if (!Number.isFinite(timestamp) || timestamp <= Date.now()) { send(res, 400, { error: 'Choose a time in the future.' }); return; }
        at = new Date(timestamp).toISOString();
      }
      let seconds = null;
      if (['resume', 'replay', 'seek'].includes(data.action) && !playback.currentFile) {
        send(res, 409, { error: 'Choose a video from the recording library first.' }); return;
      }
      if (data.action === 'seek') {
        seconds = Number(data.seconds);
        if (!Number.isFinite(seconds) || seconds < 0) { send(res, 400, { error: 'Choose a valid playback position.' }); return; }
      }
      playback.commandId += 1;
      playback.command = { id: playback.commandId, action: data.action, file, at, seconds };
      playback.acknowledged = false;
    }
    send(res, 200, { ok: true, mode: playback.mode }); return;
  }
  if (url.pathname === '/api/obs/status' && req.method === 'POST') {
    let data;
    try { data = JSON.parse(await readBody(req) || '{}'); }
    catch (e) { send(res, 400, { error: e.message }); return; }
    const camera = data.camera || 'all';
    if (!playlists[camera]) { send(res, 400, { error: 'Choose all, camera_1, or camera_2.' }); return; }
    const playback = playlists[camera];
    if (Number.isInteger(data.commandId) && data.commandId === playback.commandId) playback.acknowledged = true;
    playback.currentFile = typeof data.currentFile === 'string' ? data.currentFile : null;
    playback.currentTime = Number.isFinite(Number(data.currentTime)) ? Math.max(0, Number(data.currentTime)) : 0;
    playback.duration = Number.isFinite(Number(data.duration)) ? Math.max(0, Number(data.duration)) : 0;
    playback.status = ['playing', 'waiting', 'paused', 'stopped', 'scheduled'].includes(data.status) ? data.status : 'waiting';
    playback.lastSeen = Date.now();
    send(res, 200, { ok: true }); return;
  }
  if (req.method === 'GET' && url.pathname === '/api/config') {
    const addresses = Object.values(os.networkInterfaces()).flatMap(entries => entries || [])
      .filter(entry => entry.family === 'IPv4' && !entry.internal).map(entry => entry.address);
    send(res, 200, { pcAddress: addresses[0] || '127.0.0.1' }); return;
  }
  if (req.method === 'GET' && url.pathname === '/api/recording') {
    let relative;
    try { relative = decodeURIComponent(url.searchParams.get('file') || ''); }
    catch { send(res, 400, { error: 'Invalid recording path.' }); return; }
    const full = path.resolve(RECORDINGS, relative);
    if (!full.startsWith(`${path.resolve(RECORDINGS)}${path.sep}`)) { send(res, 400, { error: 'Invalid recording path.' }); return; }
    try {
      const stat = await fs.promises.stat(full);
      if (!stat.isFile() || !/\.(mkv|mp4)$/i.test(full)) throw new Error('Recording not found.');
      const contentType = full.endsWith('.mp4') ? 'video/mp4' : 'video/x-matroska';
      const headers = { 'Content-Type': contentType, 'Accept-Ranges': 'bytes', 'Content-Disposition': `inline; filename="${path.basename(full).replace(/["\r\n]/g, '')}"` };
      const range = req.headers.range;
      if (range) {
        const match = /^bytes=(\d*)-(\d*)$/.exec(range);
        if (!match || (!match[1] && !match[2])) {
          res.writeHead(416, { 'Content-Range': `bytes */${stat.size}` }); res.end(); return;
        }
        let start = match[1] ? Number(match[1]) : Math.max(0, stat.size - Number(match[2]));
        let end = match[2] && match[1] ? Number(match[2]) : stat.size - 1;
        if (!Number.isSafeInteger(start) || !Number.isSafeInteger(end) || start < 0 || start >= stat.size || end < start) {
          res.writeHead(416, { 'Content-Range': `bytes */${stat.size}` }); res.end(); return;
        }
        end = Math.min(end, stat.size - 1);
        res.writeHead(206, { ...headers, 'Content-Length': end - start + 1, 'Content-Range': `bytes ${start}-${end}/${stat.size}` });
        fs.createReadStream(full, { start, end }).pipe(res);
      } else {
        res.writeHead(200, { ...headers, 'Content-Length': stat.size });
        fs.createReadStream(full).pipe(res);
      }
    } catch { send(res, 404, { error: 'Recording not found.' }); }
    return;
  }
  if (req.method === 'POST' && /^\/api\/record\/(start|stop)$/.test(url.pathname)) {
    let body = '';
    for await (const chunk of req) body += chunk;
    if (body.length > 4096) { send(res, 413, { error: 'Request too large.' }); return; }
    let data;
    try { data = JSON.parse(body || '{}'); } catch { send(res, 400, { error: 'Invalid JSON body.' }); return; }
    if (!validId(data.camera)) { send(res, 400, { error: 'Choose camera_1 or camera_2.' }); return; }
    try {
      if (url.pathname.endsWith('/start')) await startRecording(data.camera);
      else stopRecording(data.camera);
      send(res, 200, { ok: true });
    } catch (e) { send(res, 409, { error: e.message }); }
    return;
  }
  send(res, 404, { error: 'Not found.' });
}

const server = http.createServer((req, res) => {
  handle(req, res).catch(error => { if (!res.headersSent) send(res, 500, { error: error.message }); else res.destroy(); });
});

server.listen(PORT, HOST, () => console.log(`Recording dashboard: http://${HOST}:${PORT}`));
server.on('error', error => { console.error(`Dashboard could not start: ${error.message}`); process.exitCode = 1; });
for (const signal of ['SIGINT', 'SIGTERM']) process.on(signal, () => {
  for (const state of Object.values(recorders)) if (state.recording && state.child) state.child.kill();
  server.close(() => process.exit());
});
