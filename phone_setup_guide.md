# iPhone Camera Setup

1. Install an iPhone streaming app that supports RTMP, such as Larix Broadcaster.
2. Connect the phone and PC to the same Wi-Fi network.
3. In the app, select RTMP and enter the camera URL shown in the dashboard:
   - Camera 01: `rtmp://YOUR-PC-IP:1935/live/phone_1`
   - Camera 02: `rtmp://YOUR-PC-IP:1935/live/phone_2`
4. Start the stream. Its dashboard card should show **PHONE LIVE**.
5. Press **Record** to start a local recording on that camera. Press **Stop** to save the MKV and begin MP4 conversion.

Use the matching stream URL for each phone; the two cameras have independent stream and recording status. For a network sender that expects a separate stream name, use the PC address and port as the server and `live/phone_1` or `live/phone_2` as the stream path.

Recommended initial quality: H.264, 720p, 30 fps, about 1.5 Mbps. Keep the phone powered and screen streaming app active during a session.
