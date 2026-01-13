#!/bin/bash

# ============================================================
#  KALI-SENTINEL v3.1 - THE GUARDIAN
#  Suite de Hardening, Detección de Rootkits y Auditoría.
# ============================================================

ROJO='\033[0;31m'
VERDE='\033[0;32m'
AMARILLO='\033[1;33m'
AZUL='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

FECHA=$(date +"%d-%m-%Y_%H-%M")
BACKUP_DIR="/root/sentinel_backups/$FECHA"
REPORTE_FINAL="Reporte_Sentinel_$FECHA.txt"

if [ "$EUID" -ne 0 ]; then 
    echo -e "${ROJO}[STOP] ESTE SCRIPT REQUIERE ROOT. Ejecuta: sudo $0${NC}"
    exit 1
fi

banner() {
    clear
    echo -e "${CYAN}>>> KALI SENTINEL v3.1 (GUARDIAN EDITION)${NC}"
    echo "------------------------------------------------"
}

pause() {
    read -p "Presiona [Enter] para continuar..." fackEnterKey
}

modulo_preparacion() {
    echo -e "\n${AZUL}[PHASE 1] BACKUPS & PREPARACIÓN...${NC}"
    mkdir -p $BACKUP_DIR
    ARCHIVOS=("/etc/ssh/sshd_config" "/etc/sysctl.conf" "/etc/fail2ban/jail.conf" "/etc/resolv.conf" "/etc/hosts")
    for f in "${ARCHIVOS[@]}"; do
        [ -f "$f" ] && cp "$f" "$BACKUP_DIR/"
    done
    apt-get update -qq && apt-get install lynis rkhunter chkrootkit fail2ban ufw -y -qq > /dev/null 2>&1
    echo -e "${VERDE}[OK] Backups listos en $BACKUP_DIR${NC}"
    pause
}

modulo_cazador() {
    echo -e "\n${ROJO}[PHASE 2] CAZANDO ROOTKITS...${NC}"
    rkhunter --update --propupd > /dev/null 2>&1
    rkhunter --check --sk --rwo > rkhunter_scan.log
    chkrootkit -q > chkrootkit_scan.log
    echo -e "${VERDE}[OK] Escaneo finalizado. Revisa los logs.${NC}"
    pause
}

modulo_hardening() {
    echo -e "\n${AZUL}[PHASE 3] BLINDAJE (HARDENING)...${NC}"
    # Kernel
    cat <<EOF > /etc/sysctl.d/99-sentinel.conf
kernel.sysrq = 0
net.ipv4.conf.all.send_redirects = 0
net.ipv4.icmp_echo_ignore_broadcasts = 1
net.ipv4.tcp_syncookies = 1
EOF
    sysctl -p /etc/sysctl.d/99-sentinel.conf > /dev/null 2>&1
    
    # Firewall
    ufw default deny incoming
    ufw default allow outgoing
    ufw allow ssh
    ufw --force enable > /dev/null 2>&1
    
    # SSH (Fix aplicado: ssh en lugar de sshd)
    sed -i 's/#PermitRootLogin.*/PermitRootLogin no/' /etc/ssh/sshd_config
    systemctl restart ssh
    
    echo -e "${VERDE}[OK] Firewall y SSH asegurados.${NC}"
    pause
}

modulo_final() {
    echo -e "\n${CYAN}[PHASE 4] REPORTE FINAL...${NC}"
    lynis audit system --quick --quiet > /dev/null
    # Fix aplicado: tail -n 1 para obtener solo el último puntaje
    SCORE=$(grep "Hardening index" /var/log/lynis.log | tail -n 1 | awk '{print $4}')
    
    echo "REPORTE SENTINEL v3.1" > $REPORTE_FINAL
    echo "Fecha: $FECHA" >> $REPORTE_FINAL
    echo "Score de Seguridad: $SCORE / 100" >> $REPORTE_FINAL
    echo "Backups: $BACKUP_DIR" >> $REPORTE_FINAL
    
    echo -e "${VERDE}>>> REPORTE GENERADO: $REPORTE_FINAL ($SCORE/100)${NC}"
    pause
}

while true; do
    banner
    echo "1. Ejecutar Todo (Recomendado)"
    echo "2. Salir"
    read -p "Opción: " opc
    case $opc in
        1) modulo_preparacion; modulo_cazador; modulo_hardening; modulo_final; break ;;
        2) exit 0 ;;
        *) echo "Inválido" ;;
    esac
done