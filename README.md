# 🛡️ Sentinel Suite

**Sentinel Suite** es un framework de ciberseguridad Purple Team (Ataque y Defensa).

## 📂 Módulos

### 🔵 Blue Team: Kali Sentinel v3.1
Script de Bash para hardening de servidores Linux.
- Backups automáticos de configs.
- Detección de Rootkits (`rkhunter`).
- Configuración de Firewall y Kernel.

### 🔴 Red Team: Sentinel Strike v1.0
Orquestador en Python para auditorías de fuerza bruta con Hydra.
- Automatización de sintaxis compleja.
- Soporte para puertos Docker (2222).

## 🚀 Uso

1. **Defensa:** Ejecuta `sudo ./kali_sentinel_v3.sh` en la carpeta Blue-Team.
2. **Ataque:** Ejecuta `python3 sentinel_strike.py` en la carpeta Red-Team.

---
*Desarrollado con fines educativos.*