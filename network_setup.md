# 🌐 Configuración de Red para Múltiples Streams

## Requisitos de Ancho de Banda:
- 15 streams × 1.5 Mbps = 22.5 Mbps upload
- Recomendado: 50+ Mbps de subida

## Configuración Router:
1. **Port Forwarding**: 
   - Puerto 1935 (RTMP) → IP de tu servidor
   - Puerto 8888 (HLS) → IP de tu servidor

2. **Calidad de Servicio (QoS)**: Priorizar tráfico en puertos 1935,8888

## IP Pública Dinámica:
Usar servicio DDNS si no tienes IP fija:
```bash
# Opción: No-IP o DuckDNS
curl "https://www.duckdns.org/update?domains=TU_DOMINIO&token=TU_TOKEN"