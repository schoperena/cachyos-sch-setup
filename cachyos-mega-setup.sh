#!/bin/bash
# =============================================================================
#  🟢 CachyOS SCHOPERENA — Mega Setup Script v2 (EN/ES)
# =============================================================================
#  One-liner:
#    curl -fsSL https://raw.githubusercontent.com/schoperena/cachyos-sch-setup/main/cachyos-mega-setup.sh | bash
# =============================================================================
#  Module mode: ./cachyos-mega-setup.sh [module]
#    Modules: base, desktop, hardware, software, printer, secureboot, limine
#    No argument = full interactive setup
# =============================================================================
set -uo pipefail
export PATH="$HOME/.local/bin:$PATH"

# === CLI Argument Parsing ===
RUN_MODULE="${1:-all}"
case "$RUN_MODULE" in
    all|base|desktop|hardware|software|printer|secureboot|limine|--help|-h) ;;
    *) echo "Unknown module: $RUN_MODULE (see --help)"; exit 1 ;;
esac
if [ "$RUN_MODULE" = "--help" ] || [ "$RUN_MODULE" = "-h" ]; then
    echo "Usage: ./cachyos-mega-setup.sh [module]"
    echo ""
    echo "Modules:"
    echo "  (none)       Full interactive setup (asks everything)"
    echo "  base         Terminal, themes, fonts, Fish, OMF"
    echo "  desktop      GNOME/KDE customization and extensions"
    echo "  hardware     CPU/GPU optimization and power management"
    echo "  software     Browser, Steam, Bambu Studio, VLC, Spotify, KeePassXC, VS Code, Codex CLI, Claude Code"
    echo "  printer      Brother printer installation"
    echo "  secureboot   Secure Boot signing with sbctl"
    echo "  limine       Limine kernel parameters (+ optional theme)"
    echo ""
    exit 0
fi

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
BLUE='\033[0;34m'; CYAN='\033[0;36m'; NC='\033[0m'
BOLD='\033[1m'; DIM='\033[2m'

# =============================================================================
#  i18n System — All user-facing strings
# =============================================================================
LANG_SEL="en"

load_strings() {
if [ "$LANG_SEL" = "es" ]; then
  S_LANG_Q="Selecciona idioma / Select language:"; S_LANG_1="1) English"; S_LANG_2="2) Español"
  S_BANNER_SUB="Instalador unificado de todo el sistema"
  S_DET_DE="Escritorio detectado"; S_DET_CPU="CPU detectada"; S_DET_GPU="GPU detectada"; S_ARCH_L="Arquitectura"; S_HYBRID="Híbrida (P-core / E-core)"
  S_SUDO="[!] Ingresa tu contraseña para autorizar la instalación:"
  S_AUR="Instalando helper AUR (paru)"; S_AUR_E="No se pudo instalar paru: los paquetes AUR fallarán"
  S_SYSUP="Actualizando sistema completo (pacman -Syu)"; S_SYSUP_D="Sistema actualizado antes del setup"; S_SYSUP_E="No se pudo actualizar el sistema. Abortando para evitar inconsistencias."
  S_CFG="📋  CONFIGURACIÓN DEL SETUP"
  S_BRW_Q="¿Qué navegador web prefieres instalar?"; S_BRW_3="Ninguno / Mantener el actual"
  S_SEL="Selecciona"; S_DEF="default"
  S_STM_Q="¿Instalar Steam (y meta-paquete gaming)?"; S_BMB_Q="¿Instalar Bambu Studio (impresión 3D)?"
  S_VLC_Q="¿Instalar VLC?"; S_SPOTIFY_Q="¿Instalar Spotify (AUR)?"; S_KPX_Q="¿Instalar KeePassXC (Flatpak, usuario)?"
  S_VSC_Q="¿Instalar Visual Studio Code?"
  S_IVC="Instalando Visual Studio Code"; S_VCD="IDE: Visual Studio Code instalado"
  S_CDX_Q="¿Instalar Codex CLI (repos)?"; S_CDX_I="Instalando Codex CLI (openai-codex)"; S_CDX_D="CLI: Codex instalado"; S_CDX_A="Codex CLI ya instalado"
  S_CLD_Q="¿Instalar Claude Code (instalador nativo)?"; S_CLD_I="Instalando Claude Code (instalador nativo)"; S_CLD_D="CLI: Claude Code instalado"; S_CLD_A="Claude Code ya instalado"
  S_PRT_Q="¿Instalar impresora Brother?"
  S_PRT_MD="Modelo por defecto"; S_PRT_MQ="Modelo de impresora (Enter para default)"
  S_PRT_ID="IP por defecto"; S_PRT_IQ="IP de la impresora (Enter para default)"
  S_SB_Q="¿Firmar el bootloader (Secure Boot)?"; S_SB_N="Requiere haber borrado las llaves de fábrica en BIOS."
  S_LM_Q="¿Aplicar parámetros de kernel en Limine (/etc/default/limine)?"
  S_LM_U="¿Actualizar parche de Limine?"
  S_LT_Q="¿Aplicar un tema a Limine?"
  S_LTH_SEL="Tema de Limine"; S_LTH_GREEN="paleta verde Catppuccin"; S_LTH_INV="Opción no válida, se usa CachyOS."
  S_LTH_APPLY="¿Aplicar"
  S_UPD="Actualización disponible"
  S_TS_Q="¿Instalar la extensión Tailscale Status para GNOME?"; S_TS_N="Gestionar conexiones Tailscale desde el escritorio."
  S_SUM="✅  RESUMEN DE SELECCIÓN"
  S_L_DE="Escritorio"; S_L_CPU="CPU"; S_L_GPU="GPU"; S_L_BRW="Navegador"; S_L_PRT="Impresora"; S_L_VSC="VS Code"
  S_YES="Sí"; S_NO="No"; S_NOINST="No instalar"
  S_CONFIRM="¿Todo correcto? Enter para continuar o Ctrl+C para cancelar..."
  S_YN="(s/N):"; S_YN_DY="(S/n):"; S_YN_RE="^[Ss]$"; S_YN_Y="s"; S_ALR="Ya instalado"
  S_M1="⚙️  MÓDULO 1: Setup Base del Sistema"
  S_CLK="Ajustando el reloj local para Dual Boot"; S_CLK_D="Reloj sincronizado para Dual Boot"
  S_BASE="Instalando herramientas base, temas y Nerd Fonts"; S_BASE_D="Herramientas base instaladas/verificadas"
  S_ALA="Configurando Alacritty..."; S_ALA_D="Alacritty configurado con tema Catppuccin verde"
  S_ZEL="Configurando tema verde para Zellij..."; S_ZEL_D="Zellij configurado con tema cachy-green"
  S_OMF_DL="Descargando Oh My Fish"; S_OMF_IN="Instalando Oh My Fish"
  S_OMF_EX="Oh My Fish ya instalado."; S_OMF_D="Oh My Fish instalado"
  S_BOB_IN="Instalando tema bobthefish"; S_BOB_EX="Tema bobthefish ya configurado."; S_BOB_D="Tema bobthefish instalado"
  S_FSH="Inyectando configuraciones en Fish..."; S_FSH_D="Fish Shell configurado con bobthefish + Fastfetch"
  S_M2="🎨  MÓDULO 2: Personalización del Escritorio"
  S_GT="Instalando herramientas de GNOME"; S_GT_D="GNOME Tweaks, conector y extensiones base instalados"
  S_CAF="Instalando Caffeine (repos)"; S_D2D="Instalando Dash to Dock (repos)"
  S_THM="Aplicando tema Orchis-Green-Dark en GNOME..."; S_THM_D="Apariencia GNOME: Orchis-Green-Dark"
  S_ENX="Habilitando extensiones de repos..."; S_END="Habilitada"
  S_EXD="Extensiones base habilitadas: User Themes, Places, Drive Menu, System Monitor, Caffeine, Dash to Dock"
  S_DLE="Descargando extensiones de extensions.gnome.org..."; S_INE="Instalando extensión"
  S_EAD="Extensiones adicionales: Extension List, Tiling Assistant, Transparent Top Bar"
  S_TSD="Extensión Tailscale Status instalada"
  S_KKV="Instalando Kvantum y herramientas KDE"; S_KOR="Instalando tema Orchis para KDE Plasma"
  S_KCF="Configurando personalización verde en KDE Plasma..."
  S_KLS="Copiando la disposición de monitores a la pantalla de inicio de sesión"; S_KLD="Login: misma pantalla principal que en Plasma"
  S_KWR="Abrir ventanas nuevas en el monitor principal"; S_KWD="KDE: ventanas nuevas se abren en el monitor principal"
  S_KD1="KDE: Orchis Dark + Kvantum + esquema verde Schoperena"; S_KD2="Iconos: Tela-circle-green-dark en KDE"
  S_DUK="Escritorio no reconocido. Saltando personalización."; S_DSK="Personalización: Saltada"
  S_M3="🔧  MÓDULO 3: Optimización de Hardware"
  S_MCU_I="Instalando microcódigo de CPU"; S_MCU_ID="-> Microcódigo Intel instalado/verificado"; S_MCU_AD="-> Microcódigo AMD instalado/verificado"
  S_IVA="Instalando aceleración de video Intel"; S_IVD="-> Aceleración Intel (VA-API) configurada"
  S_ITH="Instalando thermald (térmico Intel híbrida)"; S_ITA="Activando thermald"
  S_ITD="-> Intel 12th gen+: thermald activado para P-core/E-core"
  S_AVA="Verificando aceleración AMD (incluida en mesa)"; S_AVD="-> Aceleración AMD verificada (en mesa)"
  S_LAP="Hardware: Batería presente (Perfil Portátil)"; S_DST="Hardware: Escritorio (Máximo Rendimiento)"
  S_IRQ_I="Instalando irqbalance"; S_IRQ_E="Activando irqbalance"; S_IRQ_D="-> irqbalance habilitado (mejor reparto de interrupciones)"
  S_FWU_I="Instalando fwupd (firmware)"; S_FWU_E="Activando fwupd (firmware)"; S_FWU_D="-> fwupd habilitado para actualizaciones de firmware"
  S_HYB_LAP="-> Perfil Intel híbrido portátil aplicado (thermald + irqbalance + microcódigo)"
  S_PWR="Instalando utilidades de ahorro de energía"
  S_ENV="Instalando EnvyControl para NVIDIA"; S_EVD="-> NVIDIA: EnvyControl configurado"
  S_EVT="   Usa 'sudo envycontrol -s integrated' para máxima batería"
  S_PPS="Deteniendo power-profiles-daemon"; S_PPM="Enmascarando power-profiles-daemon"
  S_ACF="Activando auto-cpufreq"; S_PWT="Activando powertop auto-tune"
  S_PWD="-> auto-cpufreq y powertop habilitados"
  S_M4="📦  MÓDULO 4: Software Opcional"
  S_IBR="Instalando navegador"; S_BRD="Navegador instalado"; S_BRS="Navegador: Mantuvo el predeterminado"
  S_IST="Instalando Steam y herramientas gaming"; S_STD="Gaming: Steam y utilidades instaladas"
  S_GMD_I="Instalando Gamemode y librería 32-bits (gamemode + lib32-gamemode)"; S_GMD_D="Gaming: Gamemode instalado y activo"; S_GMD_A="Gamemode ya instalado"
  S_GMD_E="Habilitando servicio gamemoded (usuario)"; S_GMD_S="Estado de Gamemode"; S_STM_GMD_N="Para optimizar juegos en Steam, añade en Propiedades del juego > Parámetros de lanzamiento: gamemoderun %command%"
  S_STM_GMD_HYBRID_N="Gráficos híbridos NVIDIA detectados. Usa prime-run en Parámetros de lanzamiento: gamemoderun prime-run %command%"
  S_FLT_I="Instalando Flatpak"; S_FHB_I="Configurando repositorio Flathub"
  S_IBA="Instalando Bambu Studio (Flatpak)"
  S_BAD="Impresión 3D: Bambu Studio instalado desde Flathub"
  S_VLC_I="Instalando VLC"; S_VLC_D="Multimedia: VLC instalado"
  S_SPOTIFY_I="Instalando Spotify (AUR)"; S_SPOTIFY_D="Multimedia: Spotify instalado"
  S_KPX_I="Instalando KeePassXC (Flatpak usuario)"; S_KPX_D="Seguridad: KeePassXC instalado"
  S_M5="🖨️  MÓDULO 5: Impresora Brother"
  S_MLB="Habilitando repositorio multilib..."; S_MLS="Sincronizando multilib"; S_MLD="Multilib habilitado"
  S_MLF="No se pudo habilitar multilib."
  S_PDP="Instalando dependencias de impresora"; S_CPS="Habilitando CUPS"; S_LPD="añadido al grupo lp"
  S_DBR="Descargando instalador Brother"; S_DCM="Descomprimiendo instalador Brother..."
  S_RBR="Ejecutando instalador Brother para"; S_SCN="Registrando escáner"
  S_POK="registrada en CUPS"; S_PVR="Verificar en http://localhost:631"; S_PDN="configurada (IP:"
  S_M6="🔒  MÓDULO 6: Secure Boot — Firma del Bootloader"
  S_NUE="Error: Sistema no arrancó en modo UEFI."; S_NU2="Secure Boot no disponible en Legacy/BIOS."
  S_SBS="Secure Boot: SALTADO (no UEFI)"
  S_SBE="sbctl ya instalado."; S_SBI="Estado de Secure Boot:"
  S_SMD="Setup Mode detectado."; S_CKY="Creando llaves criptográficas"
  S_EKY="Inscribiendo llaves (compatibilidad Microsoft)"; S_SBT="Firmando el bootloader Limine"
  S_SFB="Firmando el bootloader de respaldo (BOOTX64.EFI)"; S_VFN="Nota: los vmlinuz dentro de /boot/<machine-id>/ aparecen sin firma y es normal: Limine los valida por hash BLAKE2. No los firmes."
  S_VFY="Verificación final de firmas:"; S_SBD="Secure Boot: Llaves creadas y bootloader firmado"
  S_SBR="   -> Reinicia y activa Secure Boot en BIOS"
  S_NSM="Setup Mode no habilitado."; S_FKY="Llaves de fábrica siguen en la placa."
  S_INS="📋 INSTRUCCIONES:"
  S_IN1="1. Reinicia y entra a la BIOS."; S_IN2="2. Seguridad > Desactiva Secure Boot."
  S_IN3="3. Borra llaves (Clear Secure Boot Keys)."; S_IN4="4. Guarda (F10) y re-ejecuta este script."
  S_SBF="Secure Boot: No se pudo firmar (Setup Mode no activo)"
  S_RBQ="¿Reiniciar a la BIOS?"; S_RBG="Reiniciando a la BIOS..."
  S_M7="🔧  MÓDULO 7: Limine Kernel Cmdline Patch"
  S_LMS="Instalando limine-patch-cmdline"; S_LMH="Retirando hook de pacman antiguo"
  S_LMA="Aplicando parámetros de kernel y regenerando limine.conf"; S_LMD="Limine: parámetros de kernel en /etc/default/limine"
  S_LTT="Aplicando tema de Limine"; S_LTD="Tema de Limine aplicado"
  S_FTL="📋  RESUMEN DE LA INSTALACIÓN SCHOPERENA"
  S_GN="📝 NOTAS POST-INSTALACIÓN (GNOME):"
  S_G1="Cierra sesión y vuelve a entrar para activar extensiones."
  S_G2="Abre Extensiones o GNOME Tweaks para ajustar extensiones."
  S_G3="Activa User Themes para que la barra superior aplique el tema."
  S_G4="gnome-browser-connector permite instalar más extensiones desde"
  S_KN="📝 NOTAS POST-INSTALACIÓN (KDE):"
  S_K1="Cierra sesión para que el tema surta efecto."
  S_K2="Abre Kvantum Manager y selecciona 'Orchis-dark'."
  S_K3="En Configuración > Apariencia > Colores, selecciona SchoperenaGreen."
  S_K4="Activa Desenfoque en Efectos del Escritorio."
  S_CMP="¡Mega Setup v2 completado! 🎉"; S_CLT="Cierra esta terminal y abre una nueva."
  S_DON="completado."; S_FAI="falló. Revisa ~/cachyos-setup-debug.log"
  S_GDF="No se detectó la versión de GNOME Shell."
  S_ENF="Extensión no encontrada para GNOME"; S_ENU="Sin URL de descarga para"
else
  S_LANG_Q="Select language / Selecciona idioma:"; S_LANG_1="1) English"; S_LANG_2="2) Español"
  S_BANNER_SUB="Unified system installer"
  S_DET_DE="Desktop detected"; S_DET_CPU="CPU detected"; S_DET_GPU="GPU detected"; S_ARCH_L="Architecture"; S_HYBRID="Hybrid (P-core / E-core)"
  S_SUDO="[!] Please enter your password to authorize the installation:"
  S_AUR="Installing AUR helper (paru)"; S_AUR_E="Could not install paru: AUR packages will fail"
  S_SYSUP="Updating full system (pacman -Syu)"; S_SYSUP_D="System updated before setup"; S_SYSUP_E="System update failed. Aborting to avoid inconsistencies."
  S_CFG="📋  SETUP CONFIGURATION"
  S_BRW_Q="Which web browser do you prefer?"; S_BRW_3="None / Keep current"
  S_SEL="Select"; S_DEF="default"
  S_STM_Q="Install Steam (and gaming meta-package)?"; S_BMB_Q="Install Bambu Studio (3D printing)?"
  S_VLC_Q="Install VLC?"; S_SPOTIFY_Q="Install Spotify (AUR)?"; S_KPX_Q="Install KeePassXC (Flatpak, user)?"
  S_VSC_Q="Install Visual Studio Code?"
  S_IVC="Installing Visual Studio Code"; S_VCD="IDE: Visual Studio Code installed"
  S_CDX_Q="Install Codex CLI (repos)?"; S_CDX_I="Installing Codex CLI (openai-codex)"; S_CDX_D="CLI: Codex installed"; S_CDX_A="Codex CLI already installed"
  S_CLD_Q="Install Claude Code (native installer)?"; S_CLD_I="Installing Claude Code (native installer)"; S_CLD_D="CLI: Claude Code installed"; S_CLD_A="Claude Code already installed"
  S_PRT_Q="Install Brother printer?"
  S_PRT_MD="Default model"; S_PRT_MQ="Printer model (Enter for default)"
  S_PRT_ID="Default IP"; S_PRT_IQ="Printer IP (Enter for default)"
  S_SB_Q="Sign bootloader (Secure Boot)?"; S_SB_N="Requires factory keys cleared in BIOS."
  S_LM_Q="Apply Limine kernel parameters (/etc/default/limine)?"
  S_LM_U="Update Limine patch?"
  S_LT_Q="Apply a Limine theme?"
  S_LTH_SEL="Limine theme"; S_LTH_GREEN="green Catppuccin palette"; S_LTH_INV="Invalid option, using CachyOS."
  S_LTH_APPLY="Apply"
  S_UPD="Update available"
  S_TS_Q="Install Tailscale Status extension for GNOME?"; S_TS_N="Manage Tailscale connections from desktop."
  S_SUM="✅  SELECTION SUMMARY"
  S_L_DE="Desktop"; S_L_CPU="CPU"; S_L_GPU="GPU"; S_L_BRW="Browser"; S_L_PRT="Printer"
  S_YES="Yes"; S_NO="No"; S_NOINST="Don't install"
  S_CONFIRM="All correct? Press Enter to continue or Ctrl+C to cancel..."
  S_YN="(y/N):"; S_YN_DY="(Y/n):"; S_YN_RE="^[Yy]$"; S_YN_Y="y"; S_ALR="Already installed"
  S_M1="⚙️  MODULE 1: Base System Setup"
  S_CLK="Adjusting local clock for Dual Boot"; S_CLK_D="Hardware clock synced for Dual Boot"
  S_BASE="Installing base tools, themes and Nerd Fonts"; S_BASE_D="Base tools installed/verified"
  S_ALA="Configuring Alacritty..."; S_ALA_D="Alacritty configured with Catppuccin green theme"
  S_ZEL="Configuring green theme for Zellij..."; S_ZEL_D="Zellij configured with cachy-green theme"
  S_OMF_DL="Downloading Oh My Fish"; S_OMF_IN="Installing Oh My Fish"
  S_OMF_EX="Oh My Fish already installed."; S_OMF_D="Oh My Fish installed"
  S_BOB_IN="Installing bobthefish theme"; S_BOB_EX="bobthefish already configured."; S_BOB_D="bobthefish theme installed"
  S_FSH="Injecting Fish configurations..."; S_FSH_D="Fish Shell configured with bobthefish + Fastfetch"
  S_M2="🎨  MODULE 2: Desktop Customization"
  S_GT="Installing GNOME tools"; S_GT_D="GNOME Tweaks, browser connector and base extensions installed"
  S_CAF="Installing Caffeine (repos)"; S_D2D="Installing Dash to Dock (repos)"
  S_THM="Applying Orchis-Green-Dark theme on GNOME..."; S_THM_D="GNOME appearance: Orchis-Green-Dark"
  S_ENX="Enabling extensions from repos..."; S_END="Enabled"
  S_EXD="Base extensions enabled: User Themes, Places, Drive Menu, System Monitor, Caffeine, Dash to Dock"
  S_DLE="Downloading extensions from extensions.gnome.org..."; S_INE="Installing extension"
  S_EAD="Additional extensions: Extension List, Tiling Assistant, Transparent Top Bar"
  S_TSD="Tailscale Status extension installed"
  S_KKV="Installing Kvantum and KDE tools"; S_KOR="Installing Orchis theme for KDE Plasma"
  S_KCF="Configuring dark green customization on KDE Plasma..."
  S_KLS="Copying monitor layout to the login screen"; S_KLD="Login: same primary monitor as in Plasma"
  S_KWR="Open new windows on the primary monitor"; S_KWD="KDE: new windows open on the primary monitor"
  S_KD1="KDE: Orchis Dark + Kvantum + Schoperena green scheme"; S_KD2="Icons: Tela-circle-green-dark on KDE"
  S_DUK="Desktop not recognized. Skipping customization."; S_DSK="Customization: Skipped"
  S_M3="🔧  MODULE 3: Hardware Optimization"
  S_MCU_I="Installing CPU microcode"; S_MCU_ID="-> Intel microcode installed/verified"; S_MCU_AD="-> AMD microcode installed/verified"
  S_IVA="Installing Intel video acceleration"; S_IVD="-> Intel acceleration (VA-API) configured"
  S_ITH="Installing thermald (Intel hybrid thermal)"; S_ITA="Enabling thermald"
  S_ITD="-> Intel 12th gen+: thermald enabled for P-core/E-core"
  S_AVA="Verifying AMD acceleration (included in mesa)"; S_AVD="-> AMD acceleration verified (in mesa)"
  S_LAP="Hardware: Battery present (Laptop Profile)"; S_DST="Hardware: Desktop PC (Max Performance)"
  S_IRQ_I="Installing irqbalance"; S_IRQ_E="Enabling irqbalance"; S_IRQ_D="-> irqbalance enabled (better interrupt distribution)"
  S_FWU_I="Installing fwupd (firmware)"; S_FWU_E="Enabling fwupd (firmware)"; S_FWU_D="-> fwupd enabled for firmware updates"
  S_HYB_LAP="-> Intel hybrid laptop profile applied (thermald + irqbalance + microcode)"
  S_PWR="Installing power saving utilities"
  S_ENV="Installing EnvyControl for NVIDIA"; S_EVD="-> NVIDIA: EnvyControl configured"
  S_EVT="   Use 'sudo envycontrol -s integrated' for max battery"
  S_PPS="Stopping power-profiles-daemon"; S_PPM="Masking power-profiles-daemon"
  S_ACF="Enabling auto-cpufreq"; S_PWT="Enabling powertop auto-tune"
  S_PWD="-> auto-cpufreq and powertop enabled"
  S_M4="📦  MODULE 4: Optional Software"
  S_IBR="Installing browser"; S_BRD="Browser installed"; S_BRS="Browser: Kept default"
  S_IST="Installing Steam and gaming tools"; S_STD="Gaming: Steam and utilities installed"
  S_GMD_I="Installing Gamemode and 32-bit library (gamemode + lib32-gamemode)"; S_GMD_D="Gaming: Gamemode installed and active"; S_GMD_A="Gamemode already installed"
  S_GMD_E="Enabling gamemoded service (user)"; S_GMD_S="Gamemode status"; S_STM_GMD_N="To optimize games in Steam, go to game Properties > Launch Options and add: gamemoderun %command%"
  S_STM_GMD_HYBRID_N="Hybrid NVIDIA graphics detected. Use prime-run in Launch Options: gamemoderun prime-run %command%"
  S_FLT_I="Installing Flatpak"; S_FHB_I="Configuring Flathub repository"
  S_IBA="Installing Bambu Studio (Flatpak)"
  S_BAD="3D Printing: Bambu Studio installed from Flathub"
  S_VLC_I="Installing VLC"; S_VLC_D="Multimedia: VLC installed"
  S_SPOTIFY_I="Installing Spotify (AUR)"; S_SPOTIFY_D="Multimedia: Spotify installed"
  S_KPX_I="Installing KeePassXC (Flatpak user)"; S_KPX_D="Security: KeePassXC installed"
  S_M5="🖨️  MODULE 5: Brother Printer"
  S_MLB="Enabling multilib repository..."; S_MLS="Syncing multilib"; S_MLD="Multilib enabled"
  S_MLF="Could not enable multilib automatically."
  S_PDP="Installing printer dependencies"; S_CPS="Enabling CUPS"; S_LPD="added to lp group"
  S_DBR="Downloading Brother installer"; S_DCM="Decompressing Brother installer..."
  S_RBR="Running Brother installer for"; S_SCN="Registering scanner"
  S_POK="registered in CUPS"; S_PVR="Verify at http://localhost:631"; S_PDN="configured (IP:"
  S_M6="🔒  MODULE 6: Secure Boot — Bootloader Signing"
  S_NUE="Error: System did not boot in UEFI mode."; S_NU2="Secure Boot unavailable on Legacy/BIOS."
  S_SBS="Secure Boot: SKIPPED (not UEFI)"
  S_SBE="sbctl already installed."; S_SBI="Secure Boot status:"
  S_SMD="Setup Mode detected."; S_CKY="Creating custom cryptographic keys"
  S_EKY="Enrolling keys (Microsoft compatibility)"; S_SBT="Signing Limine bootloader"
  S_SFB="Signing fallback bootloader (BOOTX64.EFI)"; S_VFN="Note: vmlinuz files under /boot/<machine-id>/ show as unsigned and that is expected: Limine checks them by BLAKE2 hash. Do not sign them."
  S_VFY="Final signature verification:"; S_SBD="Secure Boot: Keys created and bootloader signed"
  S_SBR="   -> Reboot and enable Secure Boot in BIOS"
  S_NSM="Setup Mode not enabled."; S_FKY="Factory keys still on motherboard."
  S_INS="📋 INSTRUCTIONS:"
  S_IN1="1. Reboot and enter BIOS (UEFI)."; S_IN2="2. Security > Disable Secure Boot."
  S_IN3="3. Clear keys (Clear Secure Boot Keys)."; S_IN4="4. Save (F10) and re-run this script."
  S_SBF="Secure Boot: Could not sign (Setup Mode not active)"
  S_RBQ="Reboot to BIOS?"; S_RBG="Rebooting to BIOS..."
  S_M7="🔧  MODULE 7: Limine Kernel Cmdline Patch"
  S_LMS="Installing limine-patch-cmdline"; S_LMH="Removing legacy pacman hook"
  S_LMA="Applying kernel parameters and regenerating limine.conf"; S_LMD="Limine: kernel parameters in /etc/default/limine"
  S_LTT="Applying Limine theme"; S_LTD="Limine theme applied"
  S_FTL="📋  SCHOPERENA INSTALLATION SUMMARY"
  S_GN="📝 POST-INSTALL NOTES (GNOME):"
  S_G1="Log out and back in to activate new extensions."
  S_G2="Open Extensions or GNOME Tweaks to configure extensions."
  S_G3="Enable User Themes for the top bar to apply the theme."
  S_G4="gnome-browser-connector lets you install more extensions from"
  S_KN="📝 POST-INSTALL NOTES (KDE):"
  S_K1="Log out and back in for the theme to take effect."
  S_K2="Open Kvantum Manager and select 'Orchis-dark'."
  S_K3="In System Settings > Appearance > Colors, select SchoperenaGreen."
  S_K4="Enable Blur in Desktop Effects for transparency."
  S_CMP="Mega Setup v2 completed successfully! 🎉"; S_CLT="Close this terminal and open a new one."
  S_DON="completed."; S_FAI="failed. Check ~/cachyos-setup-debug.log"
  S_GDF="Could not detect GNOME Shell version."
  S_ENF="Extension not found for GNOME"; S_ENU="No download URL for"
fi
}

load_strings  # Default English

# === Core Functions ===
LOG_FILE="$HOME/cachyos-setup-debug.log"
: > "$LOG_FILE" # Inicializar y limpiar el log

run_task() {
    local text="$1"; shift
    echo -e "\n=============================================" >> "$LOG_FILE"
    echo "Task: $text" >> "$LOG_FILE"
    echo "Command: $*" >> "$LOG_FILE"
    echo "=============================================" >> "$LOG_FILE"
    
    "$@" >> "$LOG_FILE" 2>&1 </dev/null &
    local pid=$!; local delay=0.2; local spinstr='⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏'
    local cols last max start=$SECONDS
    while kill -0 $pid 2>/dev/null; do
        local temp=${spinstr#?}
        # Show the last line of the command's output (download progress, current
        # package...) so long tasks don't look frozen. Truncated to the terminal width.
        cols=$(tput cols 2>/dev/null || echo 80)
        last=$(tail -c 400 "$LOG_FILE" 2>/dev/null | tr '\r' '\n' | sed -e 's/\x1b\[[0-9;?]*[a-zA-Z]//g' -e '/^[[:space:]]*$/d' | tail -n1)
        max=$(( cols - ${#text} - 18 ))
        [ $max -lt 10 ] && last="" || last=${last:0:$max}
        printf "\r${CYAN}[%s] %s (%ds)${NC} ${DIM}%s${NC}\033[K" "${spinstr:0:1}" "$text" $((SECONDS - start)) "$last"
        local spinstr=$temp${spinstr%"$temp"}; sleep $delay
    done
    wait $pid; local ec=$?
    if [ $ec -eq 0 ]; then
        printf "\r${GREEN}[✔] %s ${S_DON}${NC}\033[K\n" "$text"
    else
        printf "\r${RED}[✖] %s ${S_FAI}${NC}\033[K\n" "$text"
        echo "FAILED WITH EXIT CODE $ec" >> "$LOG_FILE"
    fi
    return $ec
}

prompt_optional_cmd_install() {
    local check_cmd="$1" prompt_text="$2" out_var="$3" menu_label="${4:-}" summary_var="${5:-}"
    local answer
    if command -v "$check_cmd" >/dev/null 2>&1; then
        if [ -n "$menu_label" ]; then
            echo -e "${CYAN}${menu_label} ${prompt_text}${NC} ${DIM}(${S_ALR})${NC}"
        else
            echo -e "${CYAN}${prompt_text}${NC} ${DIM}(${S_ALR})${NC}"
        fi
        printf -v "$out_var" "n"
        [ -n "$summary_var" ] && printf -v "$summary_var" "%s" "$S_ALR"
    else
        if [ -n "$menu_label" ]; then
            echo -e "${CYAN}${menu_label} ${prompt_text}${NC}"
        else
            echo -e "${CYAN}${prompt_text}${NC}"
        fi
        read -p "   ${S_YN} " answer </dev/tty
        answer=${answer:-n}
        printf -v "$out_var" "%s" "$answer"
        [ -n "$summary_var" ] && printf -v "$summary_var" "%s" "$([[ "$answer" =~ $S_YN_RE ]] && echo "$S_YES" || echo "$S_NO")"
        echo ""
    fi
}

answer_is_yes_default() {
    local answer="$1"
    [ -z "$answer" ] || [[ "$answer" =~ $S_YN_RE ]]
}

ensure_local_bin_path() {
    mkdir -p "$HOME/.config/fish/conf.d"
    grep -qF 'export PATH="$HOME/.local/bin:$PATH"' "$HOME/.profile" 2>/dev/null || echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.profile"
    if [ ! -f "$HOME/.config/fish/conf.d/99-local-bin.fish" ] || ! grep -q "fish_add_path -m ~/.local/bin" "$HOME/.config/fish/conf.d/99-local-bin.fish"; then
        echo 'fish_add_path -m ~/.local/bin' >> "$HOME/.config/fish/conf.d/99-local-bin.fish"
    fi
}
smart_install() {
    local tool="$1"; shift; local m=()
    for p in "$@"; do
        if pacman -Qq "$p" >/dev/null 2>&1; then continue; fi
        if [[ "$p" == "tela-circle-icon-theme"* ]] && pacman -Qq | grep -q "^tela-circle-icon-theme"; then continue; fi
        m+=("$p")
    done
    [ ${#m[@]} -eq 0 ] && return 0
    # if/else (not "&& ||"): a failed paru install must not fall through to pacman
    if [ "$tool" = "paru" ]; then
        local helper="${AUR_HELPER:-paru}"
        command -v "$helper" >/dev/null 2>&1 || { echo "AUR helper '$helper' not found"; return 127; }
        "$helper" -S --noconfirm --needed "${m[@]}"
    else
        sudo pacman -S --noconfirm --needed "${m[@]}"
    fi
}
# Make sure an AUR helper exists. Prefer paru; fall back to an existing yay.
# paru is in the [cachyos] repo; if that fails, build it from the AUR.
AUR_HELPER=""
ensure_aur_helper() {
    if command -v paru >/dev/null 2>&1; then AUR_HELPER=paru; return 0; fi
    if sudo pacman -S --noconfirm --needed paru; then AUR_HELPER=paru; return 0; fi
    if command -v yay >/dev/null 2>&1; then AUR_HELPER=yay; return 0; fi
    sudo pacman -S --noconfirm --needed base-devel git || return 1
    local tmp; tmp=$(mktemp -d) || return 1
    git clone --depth 1 https://aur.archlinux.org/paru-bin.git "$tmp/paru-bin" \
        && (cd "$tmp/paru-bin" && makepkg -si --noconfirm) && AUR_HELPER=paru
    local rc=$?; rm -rf "$tmp"; return $rc
}
# claudeX: Claude Code with permission checks bypassed. fish gets a conf.d file
# (config.fish is rewritten by the base module); bash/zsh get a marked rc line.
ensure_claudex_alias() {
    mkdir -p "$HOME/.config/fish/conf.d"
    echo 'alias claudeX "claude --permission-mode bypassPermissions"' > "$HOME/.config/fish/conf.d/98-claudex.fish"
    local rc
    for rc in "$HOME/.bashrc" "$HOME/.zshrc"; do
        [ -f "$rc" ] || continue
        grep -q "alias claudeX=" "$rc" || echo "alias claudeX='claude --permission-mode bypassPermissions'" >> "$rc"
    done
    return 0
}
# Keep a timestamped copy of a config file before overwriting it
backup_file() {
    [ -f "$1" ] && cp -a "$1" "$1.bak.$(date +%Y%m%d-%H%M%S)"
    return 0
}
ensure_flathub() {
    smart_install pacman flatpak && sudo flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
}
ensure_user_flathub() {
    ensure_flathub && flatpak --user remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
}
# Copy the user's KWin monitor layout to the display manager's greeter
# (Plasma Login Manager or SDDM). No-op if there is no layout or no greeter user.
sync_greeter_outputs() {
    local src="$HOME/.config/kwinoutputconfig.json" u home
    [ -f "$src" ] || return 1
    for u in plasmalogin sddm; do
        home=$(getent passwd "$u" | cut -d: -f6)
        [ -n "$home" ] || continue
        run_task "$S_KLS ($u)" sudo install -D -o "$u" -g "$u" -m 0644 "$src" "$home/.config/kwinoutputconfig.json" || return 1
        return 0
    done
    return 1
}
# KWin opens new windows on the "active" output (where the mouse/focus is), not the
# primary one, so apps keep popping up on the secondary monitor. Add a window rule
# that places normal windows on output 0 (KWin sorts outputs by priority, so 0 is
# the primary) when they first map; they can still be moved freely afterwards.
ensure_kwin_primary_rule() {
    local id="apps-en-principal" order
    [ -n "${KWC:-}" ] || return 1
    $KWC --file kwinrulesrc --group "$id" --key Description "$S_KWR"
    $KWC --file kwinrulesrc --group "$id" --key screen 0
    $KWC --file kwinrulesrc --group "$id" --key screenrule 3   # 3 = apply initially
    $KWC --file kwinrulesrc --group "$id" --key types 1        # normal windows only, not dialogs
    $KWC --file kwinrulesrc --group "$id" --key wmclassmatch 0 # any app
    order=$(kreadconfig6 --file kwinrulesrc --group General --key Order 2>/dev/null)
    case ",$order," in *",$id,"*) ;; *) $KWC --file kwinrulesrc --group General --key Order "${order:+$order,}$id" ;; esac
    qdbus6 org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true
}

install_gnome_extension() {
    local uuid="$1" gv; gv=$(gnome-shell --version 2>/dev/null | grep -oP '\d+' | head -1)
    [ -z "$gv" ] && { echo -e "${RED}[✖] ${S_GDF}${NC}"; return 1; }
    local info; info=$(curl -sf "https://extensions.gnome.org/extension-info/?uuid=${uuid}&shell_version=${gv}")
    [ -z "$info" ] && { echo -e "${YELLOW}[!] ${S_ENF} $gv: $uuid${NC}"; return 1; }
    local dl; dl=$(echo "$info" | python3 -c "import sys,json;print(json.load(sys.stdin)['download_url'])" 2>/dev/null)
    [ -z "$dl" ] && { echo -e "${YELLOW}[!] ${S_ENU} '$uuid'${NC}"; return 1; }
    local tz rc=0; tz=$(mktemp /tmp/gnome-ext-XXXXXX.zip)
    curl -fsSL "https://extensions.gnome.org${dl}" -o "$tz" && gnome-extensions install --force "$tz" || rc=1
    rm -f "$tz"
    [ $rc -eq 0 ] && enable_gnome_extension "$uuid"
    return $rc
}
# On Wayland, a freshly installed extension is unknown to the running shell until
# the next login, so "gnome-extensions enable" fails. Fall back to adding it to the
# enabled-extensions key, which GNOME applies on next login.
enable_gnome_extension() {
    local uuid="$1"
    gnome-extensions enable "$uuid" 2>/dev/null && return 0
    local cur new
    cur=$(gsettings get org.gnome.shell enabled-extensions 2>/dev/null) || return 0
    new=$(python3 -c '
import ast, sys
cur = sys.argv[1].replace("@as ", "")
lst = ast.literal_eval(cur) if cur.strip() else []
if sys.argv[2] not in lst:
    lst.append(sys.argv[2])
print(str(lst))' "$cur" "$uuid" 2>/dev/null) || return 0
    gsettings set org.gnome.shell enabled-extensions "$new" 2>/dev/null || true
}
SUMMARY=()
# === Limine themes ===
# Option 0: CachyOS wallpaper (diegons490/cachyos-limine-theme) + green Catppuccin palette.
# Options 1-16: Spont-427/limine-theme (MIT), wallpapers generated locally by its Python engine.
# Both sources are pinned to a commit and verified by sha256.
LT_COMMIT="8464feddf094ded0f68ce2b370cdf2442fc2b0ee"
LT_SHA256="7dacf905f4729ce913b9580ca96248e007627e7c3fa4f4ab0eb0d0d4389a47d8"
CL_COMMIT="81500891c2dd6da1af3eacd650eba86f2e4dc64c"
CL_SHA256="2081cd64e7a1e355b502f481772c1486d9a5ce6cd663543fcbb2db477fa28910"
LT_THEMES=(catppuccin-mocha nord gruvbox tokyo-night rose-pine dracula solarized-dark
           synthwave neon-city matrix crt-amber crt-green gameboy old-bios glass minimal)
LIMINE_THEME_KEYS='term_palette|term_palette_bright|term_background|term_foreground|term_background_bright|term_foreground_bright|term_margin|term_margin_gradient|term_font_spacing|term_font_scale|term_font|wallpaper|wallpaper_style|backdrop|interface_branding|interface_branding_colou?r|interface_help_colou?r|interface_help_colou?r_bright|interface_help_hidden|interface_resolution|timeout|default_entry'
LIMINE_THEME_CHOICE=0; LIMINE_THEME_NAME="CachyOS"

# Locate limine.conf on the EFI system partition (CachyOS mounts it at /boot by default)
find_limine_conf() {
    local d
    for d in /boot /efi /boot/efi; do
        sudo test -f "$d/limine.conf" && { echo "$d/limine.conf"; return 0; }
        sudo test -f "$d/EFI/limine/limine.conf" && { echo "$d/EFI/limine/limine.conf"; return 0; }
    done
    return 1
}
# Download a pinned file and verify its sha256: fetch_pinned <url> <sha256> <dest>
fetch_pinned() {
    curl -fsSL "$1" -o "$3" || return 1
    echo "$2  $3" | sha256sum -c --quiet - || { echo "checksum mismatch: $1"; rm -f "$3"; return 1; }
}
# Preferred mode of the first connected display, e.g. 2560x1440
limine_native_res() {
    local s m
    for s in /sys/class/drm/card*-*/status; do
        [ "$(cat "$s" 2>/dev/null)" = connected ] || continue
        m=$(head -n1 "${s%status}modes" 2>/dev/null)
        [[ $m =~ ^[0-9]+x[0-9]+$ ]] && { echo "$m"; return 0; }
    done
    return 1
}
# Remove both theme formats from the header only (up to the first /entry). Idempotent.
limine_theme_reset() {
    local conf=$1 dir; dir=$(dirname "$conf")
    sudo sed -i -e '/^# >>> limine-theme >>>$/,/^# <<< limine-theme <<<$/d' \
                -e 's/^#\[limine-theme\] //' "$conf"
    sudo sed -i -E "0,/^\//{/^(${LIMINE_THEME_KEYS})[[:space:]]*:/Id}" "$conf"
    sudo rm -f "$dir"/limine-theme/wp* "$dir"/limine-theme/font.bin "$dir/cachyos.png"
}
# Interactive: menu + terminal preview. Runs BEFORE run_task (needs the TTY).
# Sets LIMINE_THEME_CHOICE / LIMINE_THEME_NAME; returns 1 if the user backs out.
select_limine_theme() {
    local choice i ans tmp
    echo "      0) CachyOS (cachyos.png + ${S_LTH_GREEN})"
    for i in "${!LT_THEMES[@]}"; do printf '      %d) %s\n' $((i+1)) "${LT_THEMES[$i]}"; done
    read -rp "   ${S_LTH_SEL} [0-${#LT_THEMES[@]}] (${S_DEF}: 0): " choice </dev/tty
    choice=${choice:-0}
    if ! [[ $choice =~ ^[0-9]+$ ]] || [ "$choice" -gt ${#LT_THEMES[@]} ]; then
        echo -e "   ${YELLOW}${S_LTH_INV}${NC}"; choice=0
    fi
    LIMINE_THEME_CHOICE=$choice; LIMINE_THEME_NAME="CachyOS"
    [ "$choice" -eq 0 ] && return 0
    LIMINE_THEME_NAME=${LT_THEMES[$((choice-1))]}
    # Preview in the terminal (as the user, writes nothing). Needs python3.
    if command -v python3 >/dev/null 2>&1; then
        tmp=$(mktemp -d)
        if fetch_pinned "https://raw.githubusercontent.com/Spont-427/limine-theme/$LT_COMMIT/limine-theme.sh" "$LT_SHA256" "$tmp/lt.sh"; then
            bash "$tmp/lt.sh" preview "$LIMINE_THEME_NAME" </dev/tty || true
        fi
        rm -rf "$tmp"
    fi
    read -rp "   ${S_LTH_APPLY} '$LIMINE_THEME_NAME'? ${S_YN_DY} " ans </dev/tty
    if [ -n "$ans" ] && ! [[ "$ans" =~ $S_YN_RE ]]; then
        LIMINE_THEME_CHOICE=0; LIMINE_THEME_NAME="CachyOS"; return 1
    fi
    return 0
}
# Non-interactive: applies LIMINE_THEME_CHOICE. Safe inside run_task.
# Only global options are touched; limine-update keeps them when regenerating entries.
apply_limine_theme() {
    local conf dir esp rel bak tmp h rc=0 res
    conf=$(find_limine_conf) || { echo "limine.conf not found"; return 1; }
    dir=$(dirname "$conf")
    # boot():/ is the root of the partition holding limine.conf (the ESP)
    esp=$(findmnt -no TARGET -T "$dir" 2>/dev/null) || esp="$dir"
    rel=${dir#"$esp"}
    tmp=$(mktemp -d)
    if [ "$LIMINE_THEME_CHOICE" -gt 0 ]; then
        smart_install pacman python || rc=1
        [ $rc -eq 0 ] && { fetch_pinned "https://raw.githubusercontent.com/Spont-427/limine-theme/$LT_COMMIT/limine-theme.sh" "$LT_SHA256" "$tmp/lt.sh" || rc=1; }
    else
        fetch_pinned "https://raw.githubusercontent.com/diegons490/cachyos-limine-theme/$CL_COMMIT/cachyos.png" "$CL_SHA256" "$tmp/cachyos.png" || rc=1
    fi
    [ $rc -eq 0 ] || { rm -rf "$tmp"; return 1; }

    bak="$conf.bak-theme-$(date +%Y%m%d-%H%M%S)"
    sudo cp -a "$conf" "$bak" || { rm -rf "$tmp"; return 1; }
    limine_theme_reset "$conf"

    if [ "$LIMINE_THEME_CHOICE" -gt 0 ]; then
        local args=(-c "$conf" -t "$LIMINE_THEME_NAME" -y --hash --colour-mode hex)
        # card/hud frames are drawn per pixel: use the native resolution, or no frame
        if res=$(limine_native_res); then args+=(--screen "$res"); else args+=(--ui none); fi
        sudo bash "$tmp/lt.sh" "${args[@]}" </dev/null || rc=1
    else
        sudo install -m 0644 "$tmp/cachyos.png" "$dir/cachyos.png" || rc=1
        # #blake2b hash: with Secure Boot + enrolled config, Limine ignores unhashed wallpapers
        h=$(b2sum "$tmp/cachyos.png" | cut -d' ' -f1)
        [ $rc -eq 0 ] && { sudo sed -i "1iterm_palette_bright: 585b70;f38ba8;a6e3a1;f9e2af;89b4fa;f5c2e7;94e2d5;cdd6f4\nterm_background: ffffffff\nterm_foreground: cdd6f4\nterm_background_bright: ffffffff\nterm_foreground_bright: cdd6f4\nwallpaper: boot():${rel}/cachyos.png#${h}\ninterface_branding:" "$conf" || rc=1; }
    fi
    # Theme-independent globals, always at the top (before any /entry)
    [ $rc -eq 0 ] && { sudo sed -i '1itimeout: 10\ndefault_entry: 2' "$conf" || rc=1; }
    rm -rf "$tmp"
    if [ $rc -ne 0 ]; then
        sudo cp -a "$bak" "$conf"
        echo "theme failed, limine.conf restored from $bak"
        return 1
    fi
    # limine.conf was edited by hand: re-enroll its checksum (if enabled) and re-sign Limine
    if command -v limine-enroll-config >/dev/null 2>&1; then
        sudo limine-enroll-config || { sudo cp -a "$bak" "$conf"; sudo limine-enroll-config; return 1; }
    fi
}

# === Detect Desktop + CPU ===
detect_desktop() {
    if [ "${XDG_CURRENT_DESKTOP:-}" = "GNOME" ] || echo "${XDG_CURRENT_DESKTOP:-}" | grep -qi "GNOME"; then DESKTOP_ENV="gnome"
    elif echo "${XDG_CURRENT_DESKTOP:-}" | grep -qi "KDE"; then DESKTOP_ENV="kde"
    elif pgrep -x "gnome-shell" >/dev/null 2>&1; then DESKTOP_ENV="gnome"
    elif pgrep -x "plasmashell" >/dev/null 2>&1; then DESKTOP_ENV="kde"
    else DESKTOP_ENV="unknown"; fi
}
detect_cpu() {
    CPU_VENDOR="unknown"; CPU_IS_HYBRID=false; CPU_MODEL_NAME=""
    if grep -qi "GenuineIntel" /proc/cpuinfo 2>/dev/null; then
        CPU_VENDOR="intel"; CPU_MODEL_NAME=$(grep -m1 "model name" /proc/cpuinfo | cut -d: -f2 | xargs)
        if echo "$CPU_MODEL_NAME" | grep -qP "i[3579]-(1[2-9]|[2-9]\d)\d{2}" || echo "$CPU_MODEL_NAME" | grep -qi "Core.*Ultra"; then CPU_IS_HYBRID=true; fi
    elif grep -qi "AuthenticAMD" /proc/cpuinfo 2>/dev/null; then
        CPU_VENDOR="amd"; CPU_MODEL_NAME=$(grep -m1 "model name" /proc/cpuinfo | cut -d: -f2 | xargs)
    fi
}
detect_gpu() {
    GPU_VENDOR="unknown"; GPU_IS_HYBRID=false; GPU_MODEL_NAME=""
    local _gpus
    _gpus=$(lspci -nn 2>/dev/null | grep -iE 'vga compatible controller|3d controller|display controller')
    GPU_MODEL_NAME=$(echo "$_gpus" | head -n1 | sed -E 's/^.*: //')
    if echo "$_gpus" | grep -qi "nvidia"; then
        GPU_VENDOR="nvidia"
        echo "$_gpus" | grep -qiE "intel|amd" && GPU_IS_HYBRID=true
    elif echo "$_gpus" | grep -qi "amd"; then GPU_VENDOR="amd"
    elif echo "$_gpus" | grep -qi "intel"; then GPU_VENDOR="intel"
    fi
}
detect_desktop; detect_cpu; detect_gpu

# === Language Selection + Banner ===
clear; echo ""
echo -e "${GREEN}╔═══════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║   🟢  CachyOS SCHOPERENA — Mega Setup v2               ║${NC}"
echo -e "${GREEN}╚═══════════════════════════════════════════════════════════╝${NC}"
echo ""; echo -e "${CYAN}${S_LANG_Q}${NC}"; echo "  ${S_LANG_1}"; echo "  ${S_LANG_2}"
read -p "  [1-2] (default: 1): " LANG_INPUT </dev/tty
[ "${LANG_INPUT:-1}" = "2" ] && LANG_SEL="es"
load_strings
clear; echo ""
echo -e "${GREEN}╔═══════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║   🟢  CachyOS SCHOPERENA — Mega Setup v2               ║${NC}"
echo -e "${GREEN}║       ${S_BANNER_SUB}$(printf '%*s' $((34 - ${#S_BANNER_SUB})) '')║${NC}"
echo -e "${GREEN}╚═══════════════════════════════════════════════════════════╝${NC}"
echo -e "${DIM}  ${S_DET_DE}: ${BOLD}${DESKTOP_ENV^^}${NC}"
echo -e "${DIM}  ${S_DET_CPU}: ${BOLD}${CPU_MODEL_NAME:-Unknown}${NC}"
$CPU_IS_HYBRID && echo -e "${DIM}  ${S_ARCH_L}: ${BOLD}${S_HYBRID}${NC}"
echo -e "${DIM}  ${S_DET_GPU}: ${BOLD}${GPU_VENDOR^^}${NC}"
echo -e "${DIM}  ${S_L_GPU}: ${BOLD}${GPU_MODEL_NAME:-Unknown}${NC}"
echo ""

# === Sudo ===
echo -e "${YELLOW}${S_SUDO}${NC}"; sudo -v
(while true; do sudo -n true; sleep 60; kill -0 "$$" || exit; done 2>/dev/null) &
SUDO_KEEPALIVE_PID=$!
trap 'kill "$SUDO_KEEPALIVE_PID" 2>/dev/null' EXIT
echo ""

# === Mandatory full update before setup ===
if ! run_task "$S_SYSUP" sudo pacman -Syu --noconfirm; then
    echo -e "${RED}[✖] ${S_SYSUP_E}${NC}"
    exit 1
fi
SUMMARY+=("$S_SYSUP_D")

# === AUR helper (needed by every "smart_install paru ...") ===
if command -v paru >/dev/null 2>&1; then AUR_HELPER=paru
elif ! run_task "$S_AUR" ensure_aur_helper; then echo -e "${RED}[✖] ${S_AUR_E}${NC}"
fi
command -v paru >/dev/null 2>&1 && AUR_HELPER=paru
[ -z "$AUR_HELPER" ] && command -v yay >/dev/null 2>&1 && AUR_HELPER=yay

# === Default variable values (for module-only mode) ===
BROWSER_PKG=""; BROWSER_CHOICE=3; INSTALL_STEAM="n"; INSTALL_BAMBU="${S_YN_Y}"; INSTALL_VLC="${S_YN_Y}"; INSTALL_SPOTIFY="n"; INSTALL_KEEPASSXC="n"; INSTALL_VSCODE="n"; INSTALL_CODEX="n"; INSTALL_CLAUDE_CODE="n"
INSTALL_PRINTER="n"; SIGN_BOOTLOADER="n"; INSTALL_LIMINE_PATCH="n"; INSTALL_TAILSCALE_EXT="n"
IS_LAPTOP=false
INSTALL_LIMINE_THEME="n"
PRINTER_MODEL="DCP-L2640DW"; PRINTER_IP="10.0.2.220"

# For single-module mode, auto-enable relevant flags
if [ "$RUN_MODULE" = "printer" ]; then INSTALL_PRINTER="${S_YN_Y}"; fi
if [ "$RUN_MODULE" = "secureboot" ]; then SIGN_BOOTLOADER="${S_YN_Y}"; fi
if [ "$RUN_MODULE" = "limine" ]; then INSTALL_LIMINE_PATCH="${S_YN_Y}"; fi

# === Mega Menu (only in full interactive mode) ===
if [ "$RUN_MODULE" = "all" ]; then
echo -e "${BOLD}${CYAN}╭───────────────────────────────────────────────────────────╮${NC}"
echo -e "${BOLD}${CYAN}│            ${S_CFG}                   │${NC}"
echo -e "${BOLD}${CYAN}╰───────────────────────────────────────────────────────────╯${NC}"
echo ""
_M_BRW="$S_NOINST"
_M_BRW_INST="n"
if pacman -Qq google-chrome >/dev/null 2>&1; then _M_BRW="Google Chrome (${S_ALR})"; _M_BRW_INST="y"; fi
if pacman -Qq brave-bin >/dev/null 2>&1; then _M_BRW="Brave Browser (${S_ALR})"; _M_BRW_INST="y"; fi

if [ "$_M_BRW_INST" = "y" ]; then
    echo -e "${CYAN}1. ${S_BRW_Q}${NC} ${DIM}($_M_BRW)${NC}"
    BROWSER_CHOICE=3; BROWSER_PKG=""; echo ""
else
    echo -e "${CYAN}1. ${S_BRW_Q}${NC}"; echo "   1) Google Chrome"; echo "   2) Brave Browser"; echo "   3) ${S_BRW_3}"
    read -p "   ${S_SEL} [1-3] (${S_DEF}: 3): " BROWSER_CHOICE </dev/tty
    BROWSER_CHOICE=${BROWSER_CHOICE:-3}; BROWSER_PKG=""
    case $BROWSER_CHOICE in 1) BROWSER_PKG="google-chrome"; _M_BRW="$BROWSER_PKG";; 2) BROWSER_PKG="brave-bin"; _M_BRW="$BROWSER_PKG";; esac; echo ""
fi

if pacman -Qq steam >/dev/null 2>&1 || pacman -Qq cachyos-gaming-meta >/dev/null 2>&1; then
    echo -e "${CYAN}2. ${S_STM_Q}${NC} ${DIM}(${S_ALR})${NC}"
    INSTALL_STEAM="n"; _M_STM="${S_ALR}"
else
    echo -e "${CYAN}2. ${S_STM_Q}${NC}"; read -p "   ${S_YN} " INSTALL_STEAM </dev/tty; INSTALL_STEAM=${INSTALL_STEAM:-n}; echo ""
    _M_STM=$([[ "$INSTALL_STEAM" =~ $S_YN_RE ]] && echo "$S_YES" || echo "$S_NO")
fi

if flatpak info com.bambulab.BambuStudio >/dev/null 2>&1 || pacman -Qq bambustudio-bin >/dev/null 2>&1 || pacman -Qq bambustudio-nvidia-bin >/dev/null 2>&1; then
    echo -e "${CYAN}3. ${S_BMB_Q}${NC} ${DIM}(${S_ALR})${NC}"
    INSTALL_BAMBU="n"; _M_BMB="${S_ALR}"
else
    echo -e "${CYAN}3. ${S_BMB_Q}${NC}"; read -p "   ${S_YN_DY} " INSTALL_BAMBU </dev/tty; INSTALL_BAMBU=${INSTALL_BAMBU:-$S_YN_Y}; echo ""
    _M_BMB=$(answer_is_yes_default "$INSTALL_BAMBU" && echo "$S_YES" || echo "$S_NO")
fi

if pacman -Qq vlc >/dev/null 2>&1; then
    echo -e "${CYAN}3b. ${S_VLC_Q}${NC} ${DIM}(${S_ALR})${NC}"
    INSTALL_VLC="n"; _M_VLC="${S_ALR}"
else
    echo -e "${CYAN}3b. ${S_VLC_Q}${NC}"; read -p "   ${S_YN_DY} " INSTALL_VLC </dev/tty; INSTALL_VLC=${INSTALL_VLC:-$S_YN_Y}; echo ""
    _M_VLC=$(answer_is_yes_default "$INSTALL_VLC" && echo "$S_YES" || echo "$S_NO")
fi

if pacman -Qq spotify >/dev/null 2>&1; then
    echo -e "${CYAN}3c. ${S_SPOTIFY_Q}${NC} ${DIM}(${S_ALR})${NC}"
    INSTALL_SPOTIFY="n"; _M_SPOTIFY="${S_ALR}"
else
    echo -e "${CYAN}3c. ${S_SPOTIFY_Q}${NC}"; read -p "   ${S_YN} " INSTALL_SPOTIFY </dev/tty; INSTALL_SPOTIFY=${INSTALL_SPOTIFY:-n}; echo ""
    _M_SPOTIFY=$([[ "$INSTALL_SPOTIFY" =~ $S_YN_RE ]] && echo "$S_YES" || echo "$S_NO")
fi

if flatpak --user info org.keepassxc.KeePassXC >/dev/null 2>&1 || command -v keepassxc >/dev/null 2>&1; then
    echo -e "${CYAN}3d. ${S_KPX_Q}${NC} ${DIM}(${S_ALR})${NC}"
    INSTALL_KEEPASSXC="n"; _M_KPX="${S_ALR}"
else
    echo -e "${CYAN}3d. ${S_KPX_Q}${NC}"; read -p "   ${S_YN} " INSTALL_KEEPASSXC </dev/tty; INSTALL_KEEPASSXC=${INSTALL_KEEPASSXC:-n}; echo ""
    _M_KPX=$([[ "$INSTALL_KEEPASSXC" =~ $S_YN_RE ]] && echo "$S_YES" || echo "$S_NO")
fi

if pacman -Qq visual-studio-code-bin >/dev/null 2>&1; then
    echo -e "${CYAN}3e. ${S_VSC_Q}${NC} ${DIM}(${S_ALR})${NC}"
    INSTALL_VSCODE="n"; _M_VSC="${S_ALR}"
else
    echo -e "${CYAN}3e. ${S_VSC_Q}${NC}"; read -p "   ${S_YN} " INSTALL_VSCODE </dev/tty; INSTALL_VSCODE=${INSTALL_VSCODE:-n}; echo ""
    _M_VSC=$([[ "$INSTALL_VSCODE" =~ $S_YN_RE ]] && echo "$S_YES" || echo "$S_NO")
fi

prompt_optional_cmd_install "codex" "$S_CDX_Q" "INSTALL_CODEX" "3f." "_M_CDX"
prompt_optional_cmd_install "claude" "$S_CLD_Q" "INSTALL_CLAUDE_CODE" "3g." "_M_CLD"

echo -e "${CYAN}4. ${S_PRT_Q}${NC}"; read -p "   ${S_YN} " INSTALL_PRINTER </dev/tty; INSTALL_PRINTER=${INSTALL_PRINTER:-n}
PRINTER_MODEL="DCP-L2640DW"; PRINTER_IP="10.0.2.220"
if [[ "$INSTALL_PRINTER" =~ $S_YN_RE ]]; then
    echo ""; echo -e "${DIM}   ${S_PRT_MD}: ${PRINTER_MODEL}${NC}"
    read -p "   ${S_PRT_MQ}: " INPUT_MODEL </dev/tty; PRINTER_MODEL=${INPUT_MODEL:-$PRINTER_MODEL}
    echo -e "${DIM}   ${S_PRT_ID}: ${PRINTER_IP}${NC}"
    read -p "   ${S_PRT_IQ}: " INPUT_IP </dev/tty; PRINTER_IP=${INPUT_IP:-$PRINTER_IP}
fi; echo ""

echo -e "${CYAN}5. ${S_SB_Q}${NC}"
echo -e "${DIM}   ${S_SB_N}${NC}"
if pacman -Qq sbctl >/dev/null 2>&1; then
    echo -e "${DIM}   sbctl: ${S_ALR}${NC}"
fi
read -p "   ${S_YN} " SIGN_BOOTLOADER </dev/tty; SIGN_BOOTLOADER=${SIGN_BOOTLOADER:-n}; echo ""
_M_SB=$([[ "$SIGN_BOOTLOADER" =~ $S_YN_RE ]] && echo "$S_YES" || echo "$S_NO")

if [ -f "/usr/local/bin/limine-patch-cmdline" ]; then
    TMP_LM=$(mktemp)
    BASE_URL="https://raw.githubusercontent.com/schoperena/cachyos-sch-setup/main"
    FETCH_OK=false
    curl -fsSL -m 3 "$BASE_URL/limine-patch-cmdline" -o "$TMP_LM" && FETCH_OK=true

    if $FETCH_OK && ! cmp -s "$TMP_LM" /usr/local/bin/limine-patch-cmdline; then
        echo -e "${CYAN}6. ${S_LM_U}${NC} ${DIM}(${S_UPD})${NC}"
        read -p "   ${S_YN} " INSTALL_LIMINE_PATCH </dev/tty; INSTALL_LIMINE_PATCH=${INSTALL_LIMINE_PATCH:-n}; echo ""
        _M_LM=$([[ "$INSTALL_LIMINE_PATCH" =~ $S_YN_RE ]] && echo "$S_YES" || echo "$S_NO")
    else
        echo -e "${CYAN}6. ${S_LM_Q}${NC} ${DIM}(${S_ALR})${NC}"
        INSTALL_LIMINE_PATCH="n"; _M_LM="${S_ALR}"
    fi
    rm -f "$TMP_LM"
else
    echo -e "${CYAN}6. ${S_LM_Q}${NC}"; read -p "   ${S_YN} " INSTALL_LIMINE_PATCH </dev/tty; INSTALL_LIMINE_PATCH=${INSTALL_LIMINE_PATCH:-n}; echo ""
    _M_LM=$([[ "$INSTALL_LIMINE_PATCH" =~ $S_YN_RE ]] && echo "$S_YES" || echo "$S_NO")
fi

echo -e "${CYAN}6b. ${S_LT_Q}${NC}"
read -p "   ${S_YN} " INSTALL_LIMINE_THEME </dev/tty; INSTALL_LIMINE_THEME=${INSTALL_LIMINE_THEME:-n}
if [[ "$INSTALL_LIMINE_THEME" =~ $S_YN_RE ]]; then
    select_limine_theme || INSTALL_LIMINE_THEME="n"
fi
echo ""
_M_LT=$([[ "$INSTALL_LIMINE_THEME" =~ $S_YN_RE ]] && echo "$S_YES ($LIMINE_THEME_NAME)" || echo "$S_NO")

INSTALL_TAILSCALE_EXT="n"; _M_TS="$S_NO"
if [ "$DESKTOP_ENV" = "gnome" ]; then
    if gnome-extensions list 2>/dev/null | grep -q "tailscale-status"; then
        echo -e "${CYAN}7. ${S_TS_Q}${NC} ${DIM}(${S_ALR})${NC}"
        INSTALL_TAILSCALE_EXT="n"; _M_TS="${S_ALR}"
    else
        echo -e "${CYAN}7. ${S_TS_Q}${NC}"; echo -e "${DIM}   ${S_TS_N}${NC}"
        read -p "   ${S_YN} " INSTALL_TAILSCALE_EXT </dev/tty; INSTALL_TAILSCALE_EXT=${INSTALL_TAILSCALE_EXT:-n}; echo ""
        _M_TS=$([[ "$INSTALL_TAILSCALE_EXT" =~ $S_YN_RE ]] && echo "$S_YES" || echo "$S_NO")
    fi
fi

# Summary
echo -e "${BOLD}${GREEN}╭───────────────────────────────────────────────────────────╮${NC}"
echo -e "${BOLD}${GREEN}│           ${S_SUM}                       │${NC}"
echo -e "${BOLD}${GREEN}╰───────────────────────────────────────────────────────────╯${NC}"
echo -e "   ${S_L_DE}:        ${BOLD}${DESKTOP_ENV^^}${NC}"
echo -e "   ${S_L_CPU}:           ${BOLD}${CPU_VENDOR^^}${NC} $($CPU_IS_HYBRID && echo "(${S_HYBRID})")"
echo -e "   ${S_L_GPU}:           ${BOLD}${GPU_VENDOR^^}${NC} ${GPU_MODEL_NAME:+($GPU_MODEL_NAME)}"
echo -e "   ${S_L_BRW}:       $_M_BRW"
echo -e "   Steam:          $_M_STM"
echo -e "   Bambu Studio:   $_M_BMB"
echo -e "   VLC:            $_M_VLC"
echo -e "   Spotify:        $_M_SPOTIFY"
echo -e "   KeePassXC:      $_M_KPX"
echo -e "   VS Code:        $_M_VSC"
echo -e "   Codex CLI:      $_M_CDX"
echo -e "   Claude Code:    $_M_CLD"
echo -e "   ${S_L_PRT}:       $([[ "$INSTALL_PRINTER" =~ $S_YN_RE ]] && echo "$PRINTER_MODEL @ $PRINTER_IP" || echo "$S_NO")"
echo -e "   Secure Boot:    $_M_SB"
echo -e "   Limine Patch:   $_M_LM"
echo -e "   Limine Theme:   $_M_LT"
[ "$DESKTOP_ENV" = "gnome" ] && echo -e "   Tailscale:      $_M_TS"
echo ""; read -p "${S_CONFIRM} " </dev/tty; echo ""

# --- Module-only mode: ask module-specific questions ---
elif [ "$RUN_MODULE" = "limine" ]; then
    echo -e "${CYAN}${S_LT_Q}${NC}"
    read -p "   ${S_YN_DY} " INSTALL_LIMINE_THEME </dev/tty; INSTALL_LIMINE_THEME=${INSTALL_LIMINE_THEME:-$S_YN_Y}
    if [[ "$INSTALL_LIMINE_THEME" =~ $S_YN_RE ]]; then
        select_limine_theme || INSTALL_LIMINE_THEME="n"
    fi
    echo ""
elif [ "$RUN_MODULE" = "printer" ]; then
    echo -e "${DIM}   ${S_PRT_MD}: ${PRINTER_MODEL}${NC}"
    read -p "   ${S_PRT_MQ}: " INPUT_MODEL </dev/tty; PRINTER_MODEL=${INPUT_MODEL:-$PRINTER_MODEL}
    echo -e "${DIM}   ${S_PRT_ID}: ${PRINTER_IP}${NC}"
    read -p "   ${S_PRT_IQ}: " INPUT_IP </dev/tty; PRINTER_IP=${INPUT_IP:-$PRINTER_IP}
elif [ "$RUN_MODULE" = "software" ]; then
    _M_BRW_INST="n"
    if pacman -Qq google-chrome >/dev/null 2>&1 || pacman -Qq brave-bin >/dev/null 2>&1; then _M_BRW_INST="y"; fi

    if [ "$_M_BRW_INST" = "y" ]; then
        echo -e "${CYAN}1. ${S_BRW_Q}${NC} ${DIM}(${S_ALR})${NC}"
        BROWSER_CHOICE=3; BROWSER_PKG=""
    else
        echo -e "${CYAN}1. ${S_BRW_Q}${NC}"; echo "   1) Google Chrome"; echo "   2) Brave Browser"; echo "   3) ${S_BRW_3}"
        read -p "   ${S_SEL} [1-3] (${S_DEF}: 3): " BROWSER_CHOICE </dev/tty; BROWSER_CHOICE=${BROWSER_CHOICE:-3}
        case $BROWSER_CHOICE in 1) BROWSER_PKG="google-chrome";; 2) BROWSER_PKG="brave-bin";; esac
    fi

    if pacman -Qq steam >/dev/null 2>&1 || pacman -Qq cachyos-gaming-meta >/dev/null 2>&1; then
        echo -e "${CYAN}${S_STM_Q}${NC} ${DIM}(${S_ALR})${NC}"; INSTALL_STEAM="n"
    else
        echo -e "${CYAN}${S_STM_Q}${NC}"; read -p "   ${S_YN} " INSTALL_STEAM </dev/tty; INSTALL_STEAM=${INSTALL_STEAM:-n}
    fi
    
    if flatpak info com.bambulab.BambuStudio >/dev/null 2>&1 || pacman -Qq bambustudio-bin >/dev/null 2>&1 || pacman -Qq bambustudio-nvidia-bin >/dev/null 2>&1; then
        echo -e "${CYAN}${S_BMB_Q}${NC} ${DIM}(${S_ALR})${NC}"; INSTALL_BAMBU="n"
    else
        echo -e "${CYAN}${S_BMB_Q}${NC}"; read -p "   ${S_YN_DY} " INSTALL_BAMBU </dev/tty; INSTALL_BAMBU=${INSTALL_BAMBU:-$S_YN_Y}
    fi

    if pacman -Qq vlc >/dev/null 2>&1; then
        echo -e "${CYAN}${S_VLC_Q}${NC} ${DIM}(${S_ALR})${NC}"; INSTALL_VLC="n"
    else
        echo -e "${CYAN}${S_VLC_Q}${NC}"; read -p "   ${S_YN_DY} " INSTALL_VLC </dev/tty; INSTALL_VLC=${INSTALL_VLC:-$S_YN_Y}
    fi

    if pacman -Qq spotify >/dev/null 2>&1; then
        echo -e "${CYAN}${S_SPOTIFY_Q}${NC} ${DIM}(${S_ALR})${NC}"; INSTALL_SPOTIFY="n"
    else
        echo -e "${CYAN}${S_SPOTIFY_Q}${NC}"; read -p "   ${S_YN} " INSTALL_SPOTIFY </dev/tty; INSTALL_SPOTIFY=${INSTALL_SPOTIFY:-n}
    fi

    if flatpak --user info org.keepassxc.KeePassXC >/dev/null 2>&1 || command -v keepassxc >/dev/null 2>&1; then
        echo -e "${CYAN}${S_KPX_Q}${NC} ${DIM}(${S_ALR})${NC}"; INSTALL_KEEPASSXC="n"
    else
        echo -e "${CYAN}${S_KPX_Q}${NC}"; read -p "   ${S_YN} " INSTALL_KEEPASSXC </dev/tty; INSTALL_KEEPASSXC=${INSTALL_KEEPASSXC:-n}
    fi

    if pacman -Qq visual-studio-code-bin >/dev/null 2>&1; then
        echo -e "${CYAN}${S_VSC_Q}${NC} ${DIM}(${S_ALR})${NC}"; INSTALL_VSCODE="n"
    else
        echo -e "${CYAN}${S_VSC_Q}${NC}"; read -p "   ${S_YN} " INSTALL_VSCODE </dev/tty; INSTALL_VSCODE=${INSTALL_VSCODE:-n}
    fi

    prompt_optional_cmd_install "codex" "$S_CDX_Q" "INSTALL_CODEX"
    prompt_optional_cmd_install "claude" "$S_CLD_Q" "INSTALL_CLAUDE_CODE"
fi  # end menu
# =============================================================================
#  MODULES 1-7: Execution
# =============================================================================

# === MODULE 1: Base System ===
if [ "$RUN_MODULE" = "all" ] || [ "$RUN_MODULE" = "base" ]; then
echo -e "${GREEN}═══════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}  ${S_M1}${NC}"
echo -e "${GREEN}═══════════════════════════════════════════════════════════${NC}"; echo ""

run_task "$S_CLK" sudo timedatectl set-local-rtc 1 --adjust-system-clock; SUMMARY+=("$S_CLK_D")
run_task "$S_BASE" smart_install pacman zellij orchis-theme tela-circle-icon-theme-all python python-pip ttf-meslo-nerd curl git fastfetch mesa; SUMMARY+=("$S_BASE_D")

echo -e "${BLUE}[ℹ] ${S_ALA}${NC}"; mkdir -p ~/.config/alacritty; backup_file ~/.config/alacritty/alacritty.toml
cat << 'EOF' > ~/.config/alacritty/alacritty.toml
[window]
opacity = 0.85
padding = { x = 10, y = 10 }
[window.dimensions]
columns = 100
lines = 30
[font]
size = 11.0
[font.normal]
family = "MesloLGS Nerd Font"
style = "Regular"
[colors.primary]
background = '#1e1e2e'
foreground = '#cdd6f4'
[colors.normal]
black   = '#45475a'
red     = '#f38ba8'
green   = '#a6e3a1'
yellow  = '#f9e2af'
blue    = '#89b4fa'
magenta = '#f5c2e7'
cyan    = '#94e2d5'
white   = '#bac2de'
[colors.bright]
black   = '#585b70'
red     = '#f38ba8'
green   = '#a6e3a1'
yellow  = '#f9e2af'
blue    = '#89b4fa'
magenta = '#f5c2e7'
cyan    = '#94e2d5'
white   = '#a6adc8'
EOF
SUMMARY+=("$S_ALA_D")

echo -e "${BLUE}[ℹ] ${S_ZEL}${NC}"; mkdir -p ~/.config/zellij; backup_file ~/.config/zellij/config.kdl
cat << 'EOF' > ~/.config/zellij/config.kdl
theme "cachy-green"
themes {
    cachy-green {
        fg "#cdd6f4"
        bg "#1e1e2e"
        black "#1e1e2e"
        red "#f38ba8"
        green "#a6e3a1"
        yellow "#f9e2af"
        blue "#89b4fa"
        magenta "#f5c2e7"
        cyan "#94e2d5"
        white "#bac2de"
        orange "#fab387"
    }
}
EOF
SUMMARY+=("$S_ZEL_D")

if [ ! -d "$HOME/.local/share/omf" ] && [ ! -d "$HOME/.config/omf" ]; then
    run_task "$S_OMF_DL" curl -sL https://raw.githubusercontent.com/oh-my-fish/oh-my-fish/master/bin/install -o /tmp/install_omf
    run_task "$S_OMF_IN" fish /tmp/install_omf --noninteractive --yes; rm -f /tmp/install_omf; SUMMARY+=("$S_OMF_D")
else printf "\r${GREEN}[✔] ${S_OMF_EX}${NC}\033[K\n"; fi
if ! fish -c "omf list" 2>/dev/null | grep -q "bobthefish"; then
    run_task "$S_BOB_IN" fish -c "omf install bobthefish"; SUMMARY+=("$S_BOB_D")
else printf "\r${GREEN}[✔] ${S_BOB_EX}${NC}\033[K\n"; fi

echo -e "${BLUE}[ℹ] ${S_FSH}${NC}"; mkdir -p ~/.config/fish; backup_file ~/.config/fish/config.fish
cat << 'EOF' > ~/.config/fish/config.fish
# Keep CachyOS defaults (aliases, PATH, done notifications), but silence its
# fastfetch greeting: fastfetch runs inside Zellij below instead.
if test -f /usr/share/cachyos-fish-config/cachyos-config.fish
    source /usr/share/cachyos-fish-config/cachyos-config.fish
end
function fish_greeting
end
set -g theme_color_scheme terminal
set -g theme_display_git yes
set -g theme_display_git_dirty yes
set -g theme_nerd_fonts yes
set -g theme_show_exit_status yes
if status is-interactive
    # Auto-start Zellij, except inside it already or in editor-embedded terminals
    if not set -q ZELLIJ; and test "$TERM_PROGRAM" != vscode
        zellij
    else
        fastfetch
    end
end
EOF
SUMMARY+=("$S_FSH_D")
fi  # end module base

# === MODULE 2: Desktop Customization ===
if [ "$RUN_MODULE" = "all" ] || [ "$RUN_MODULE" = "desktop" ]; then
echo ""; echo -e "${GREEN}═══════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}  ${S_M2} (${DESKTOP_ENV^^})${NC}"
echo -e "${GREEN}═══════════════════════════════════════════════════════════${NC}"; echo ""

if [ "$DESKTOP_ENV" = "gnome" ]; then
    run_task "$S_GT" smart_install pacman gnome-tweaks gnome-browser-connector gnome-shell-extensions; SUMMARY+=("$S_GT_D")
    run_task "$S_CAF" smart_install pacman gnome-shell-extension-caffeine
    run_task "$S_D2D" smart_install pacman gnome-shell-extension-dash-to-dock
    echo -e "${BLUE}[ℹ] ${S_THM}${NC}"
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' 2>/dev/null || true
    gsettings set org.gnome.desktop.interface gtk-theme 'Orchis-Green-Dark' 2>/dev/null || true
    gsettings set org.gnome.desktop.interface icon-theme 'Tela-circle-green-dark' 2>/dev/null || true
    gsettings set org.gnome.desktop.wm.preferences theme 'Orchis-Green-Dark' 2>/dev/null || true
    mkdir -p ~/.config/gtk-4.0
    [ -d "/usr/share/themes/Orchis-Green-Dark/gtk-4.0" ] && cp -r /usr/share/themes/Orchis-Green-Dark/gtk-4.0/* ~/.config/gtk-4.0/
    SUMMARY+=("$S_THM_D")
    echo -e "${BLUE}[ℹ] ${S_ENX}${NC}"
    for eu in "user-theme@gnome-shell-extensions.gcampax.github.com" "places-menu@gnome-shell-extensions.gcampax.github.com" "drive-menu@gnome-shell-extensions.gcampax.github.com" "system-monitor@gnome-shell-extensions.gcampax.github.com" "caffeine@patapon.info" "dash-to-dock@micxgx.gmail.com"; do
        enable_gnome_extension "$eu"; printf "${GREEN}[✔] ${S_END}: %s${NC}\n" "$eu"
    done; SUMMARY+=("$S_EXD")
    echo ""; echo -e "${BLUE}[ℹ] ${S_DLE}${NC}"
    REXT=("extension-list@tu.berry" "tiling-assistant@leleat-on-github" "transparent-top-bar@ftpix.com")
    [[ "$INSTALL_TAILSCALE_EXT" =~ $S_YN_RE ]] && REXT+=("tailscale-status@maxgallup.github.com")
    for eu in "${REXT[@]}"; do run_task "${S_INE}: $eu" install_gnome_extension "$eu"; done
    SUMMARY+=("$S_EAD")
    [[ "$INSTALL_TAILSCALE_EXT" =~ $S_YN_RE ]] && SUMMARY+=("$S_TSD")
elif [ "$DESKTOP_ENV" = "kde" ]; then
    run_task "$S_KKV" smart_install pacman kvantum
    run_task "$S_KOR" smart_install paru plasma6-themes-orchis-kde-git
    echo -e "${BLUE}[ℹ] ${S_KCF}${NC}"
    mkdir -p ~/.config/Kvantum; echo -e "[General]\ntheme=Orchis-dark" > ~/.config/Kvantum/kvantumrc
    command -v plasma-apply-desktoptheme >/dev/null 2>&1 && plasma-apply-desktoptheme Orchis-dark 2>/dev/null || true
    KWC=""; command -v kwriteconfig6 >/dev/null 2>&1 && KWC="kwriteconfig6" || { command -v kwriteconfig5 >/dev/null 2>&1 && KWC="kwriteconfig5"; }
    if [ -n "$KWC" ]; then
        $KWC --file kdeglobals --group General --key widgetStyle kvantum
        $KWC --file kdeglobals --group General --key ColorScheme SchoperenaGreen
        $KWC --file kdeglobals --group Icons --key Theme Tela-circle-green-dark
    fi
    mkdir -p ~/.local/share/color-schemes
    cat << 'KEOF' > ~/.local/share/color-schemes/SchoperenaGreen.colors
[General]
ColorScheme=SchoperenaGreen
Name=Schoperena Green
[Colors:Window]
BackgroundNormal=30,30,46
ForegroundNormal=205,214,244
[Colors:View]
BackgroundNormal=36,36,54
ForegroundNormal=205,214,244
[Colors:Button]
BackgroundNormal=49,50,68
ForegroundNormal=205,214,244
DecorationFocus=166,227,161
DecorationHover=166,227,161
[Colors:Selection]
BackgroundNormal=166,227,161
ForegroundNormal=30,30,46
[WM]
activeBackground=30,30,46
activeForeground=205,214,244
inactiveBackground=24,24,37
inactiveForeground=127,132,156
KEOF
    [ -n "$KWC" ] && $KWC --file kdeglobals --group General --key ColorScheme SchoperenaGreen
    SUMMARY+=("$S_KD1"); SUMMARY+=("$S_KD2")
    # The greeter runs its own KWin as a system user and never sees ~/.config, so it
    # picks its own primary monitor (password box on the wrong screen). Copy the
    # session's monitor layout, like "Apply Plasma Settings" in Login Screen settings.
    sync_greeter_outputs && SUMMARY+=("$S_KLD")
    ensure_kwin_primary_rule && SUMMARY+=("$S_KWD")
else echo -e "${YELLOW}[!] ${S_DUK}${NC}"; SUMMARY+=("$S_DSK"); fi
fi  # end module desktop

# === MODULE 3: Hardware ===
if [ "$RUN_MODULE" = "all" ] || [ "$RUN_MODULE" = "hardware" ]; then
echo ""; echo -e "${GREEN}═══════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}  ${S_M3}${NC}"
echo -e "${GREEN}═══════════════════════════════════════════════════════════${NC}"; echo ""
if [ "$CPU_VENDOR" = "intel" ]; then
    run_task "$S_MCU_I" smart_install pacman intel-ucode; SUMMARY+=("$S_MCU_ID")
    run_task "$S_IVA" smart_install pacman intel-media-driver libva-intel-driver; SUMMARY+=("$S_IVD")
    if $CPU_IS_HYBRID; then
        run_task "$S_ITH" smart_install pacman thermald
        run_task "$S_ITA" sudo systemctl enable --now thermald; SUMMARY+=("$S_ITD")
    fi
elif [ "$CPU_VENDOR" = "amd" ]; then
    run_task "$S_MCU_I" smart_install pacman amd-ucode; SUMMARY+=("$S_MCU_AD")
    run_task "$S_AVA" smart_install pacman mesa; SUMMARY+=("$S_AVD")
fi
run_task "$S_IRQ_I" smart_install pacman irqbalance
run_task "$S_IRQ_E" sudo systemctl enable --now irqbalance; SUMMARY+=("$S_IRQ_D")
IS_LAPTOP=false
if [ -d /sys/class/power_supply ]; then
    for supply in /sys/class/power_supply/*; do
        if [ -e "$supply/type" ] && grep -qi "Battery" "$supply/type"; then
            IS_LAPTOP=true
            break
        fi
    done
fi
if $IS_LAPTOP; then
    SUMMARY+=("$S_LAP"); run_task "$S_PWR" smart_install paru auto-cpufreq powertop
    run_task "$S_FWU_I" smart_install pacman fwupd
    run_task "$S_FWU_E" sudo systemctl enable --now fwupd.service; SUMMARY+=("$S_FWU_D")
    if [ "$CPU_VENDOR" = "intel" ] && $CPU_IS_HYBRID; then
        SUMMARY+=("$S_HYB_LAP")
    fi
    if [ "$GPU_VENDOR" = "nvidia" ]; then
        run_task "$S_ENV" smart_install paru envycontrol; SUMMARY+=("$S_EVD"); SUMMARY+=("$S_EVT")
    fi
    # power-profiles-daemon conflicts with auto-cpufreq. It is D-Bus activated, so it
    # may not show as "enabled"; mask it whenever the unit exists.
    # Only if auto-cpufreq actually got installed, otherwise we'd leave no power manager.
    if pacman -Qq auto-cpufreq >/dev/null 2>&1; then
    systemctl is-active --quiet power-profiles-daemon 2>/dev/null && run_task "$S_PPS" sudo systemctl stop power-profiles-daemon
    if systemctl list-unit-files power-profiles-daemon.service >/dev/null 2>&1 \
       && [ "$(systemctl is-enabled power-profiles-daemon 2>/dev/null)" != "masked" ]; then
        run_task "$S_PPM" sudo systemctl mask power-profiles-daemon
    fi
    fi
    pacman -Qq auto-cpufreq >/dev/null 2>&1 && run_task "$S_ACF" sudo systemctl enable --now auto-cpufreq
    if pacman -Qq powertop >/dev/null 2>&1; then
    sudo tee /etc/systemd/system/powertop.service >/dev/null << 'SVCEOF'
[Unit]
Description=Powertop tunings
[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=-/usr/bin/powertop --auto-tune
# --auto-tune enables USB autosuspend, which causes laggy/dropping USB mice and
# keyboards (the same reason usbcore.autosuspend=-1 is set in Limine). Undo it.
ExecStartPost=/bin/sh -c 'for f in /sys/bus/usb/devices/*/power/control; do echo on > "$$f"; done'
[Install]
WantedBy=multi-user.target
SVCEOF
    sudo systemctl daemon-reload; run_task "$S_PWT" sudo systemctl enable --now powertop.service
    fi
    SUMMARY+=("$S_PWD")
else SUMMARY+=("$S_DST"); fi
fi  # end module hardware

# === MODULE 4: Optional Software ===
if [ "$RUN_MODULE" = "all" ] || [ "$RUN_MODULE" = "software" ]; then
echo ""; echo -e "${GREEN}═══════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}  ${S_M4}${NC}"
echo -e "${GREEN}═══════════════════════════════════════════════════════════${NC}"; echo ""
if [ -n "$BROWSER_PKG" ]; then run_task "${S_IBR} ($BROWSER_PKG)" smart_install paru "$BROWSER_PKG"; SUMMARY+=("${S_BRD}: $BROWSER_PKG")
else SUMMARY+=("$S_BRS"); fi
if [[ "$INSTALL_STEAM" =~ $S_YN_RE ]]; then
    run_task "$S_IST" smart_install pacman steam cachyos-gaming-meta
    SUMMARY+=("$S_STD")
    # prime-run (used in the hybrid-GPU launch options below) comes from nvidia-prime
    $GPU_IS_HYBRID && run_task "nvidia-prime (prime-run)" smart_install pacman nvidia-prime
    # Install / verify gamemode + 32-bit library
    if pacman -Qq gamemode >/dev/null 2>&1 && pacman -Qq lib32-gamemode >/dev/null 2>&1; then
        printf "${GREEN}[✔] ${S_GMD_A}${NC}\n"
    else
        run_task "$S_GMD_I" smart_install pacman gamemode lib32-gamemode
        SUMMARY+=("$S_GMD_D")
    fi
    # Enable user-level gamemoded service
    run_task "$S_GMD_E" systemctl --user enable --now gamemoded.service
    # Show service status
    echo -e "${BLUE}[ℹ] ${S_GMD_S}:${NC}"
    gamemoded -s 2>/dev/null || true
fi
if answer_is_yes_default "$INSTALL_BAMBU"; then
    run_task "$S_FLT_I / $S_FHB_I" ensure_flathub
    # --system + --noninteractive: never stop on the hidden "which installation?" prompt
    # that appears when flathub exists both as a system and a user remote.
    run_task "$S_IBA" sudo flatpak install --system --noninteractive -y flathub com.bambulab.BambuStudio
    SUMMARY+=("$S_BAD")
fi
if answer_is_yes_default "$INSTALL_VLC"; then run_task "$S_VLC_I" smart_install pacman vlc; SUMMARY+=("$S_VLC_D"); fi
if [[ "$INSTALL_SPOTIFY" =~ $S_YN_RE ]]; then run_task "$S_SPOTIFY_I" smart_install paru spotify; SUMMARY+=("$S_SPOTIFY_D"); fi
if [[ "$INSTALL_KEEPASSXC" =~ $S_YN_RE ]]; then
    run_task "$S_FLT_I / $S_FHB_I" ensure_user_flathub
    run_task "$S_KPX_I" flatpak install --user --noninteractive -y flathub org.keepassxc.KeePassXC
    SUMMARY+=("$S_KPX_D")
fi
if [[ "$INSTALL_VSCODE" =~ $S_YN_RE ]]; then run_task "$S_IVC" smart_install paru visual-studio-code-bin; SUMMARY+=("$S_VCD"); fi
if [[ "$INSTALL_CODEX" =~ $S_YN_RE ]]; then
    # Packaged in Arch [extra]; updates with the system (no npm needed)
    run_task "$S_CDX_I" smart_install pacman openai-codex
    SUMMARY+=("$S_CDX_D")
fi
if [[ "$INSTALL_CLAUDE_CODE" =~ $S_YN_RE ]]; then
    # Official native installer (npm install is deprecated); installs to ~/.local/bin
    # and keeps itself updated in the background.
    run_task "$S_CLD_I" bash -c 'curl -fsSL https://claude.ai/install.sh | bash'
    ensure_local_bin_path
    ensure_claudex_alias
    SUMMARY+=("$S_CLD_D")
fi
fi  # end module software

# === MODULE 5: Brother Printer ===
if [[ "$INSTALL_PRINTER" =~ $S_YN_RE ]]; then
    echo ""; echo -e "${GREEN}═══════════════════════════════════════════════════════════${NC}"
    echo -e "${GREEN}  ${S_M5} ${PRINTER_MODEL}${NC}"
    echo -e "${GREEN}═══════════════════════════════════════════════════════════${NC}"; echo ""
    INSTALLER_URL="https://download.brother.com/welcome/dlf006893/linux-brprinter-installer-2.2.6-0.gz"
    INSTALLER_GZ="linux-brprinter-installer-2.2.6-0.gz"; INSTALLER_BIN="linux-brprinter-installer-2.2.6-0"
    BROTHER_WORKDIR="$(mktemp -d /tmp/brother-install-XXXXXX)"
    if ! grep -q "^\[multilib\]" /etc/pacman.conf; then
        echo -e "${YELLOW}[!] ${S_MLB}${NC}"
        sudo sed -i '/^#\[multilib\]/{N; s/#\[multilib\]\n#Include/[multilib]\nInclude/}' /etc/pacman.conf
        grep -q "^\[multilib\]" /etc/pacman.conf && { run_task "$S_MLS" sudo pacman -Sy --noconfirm; SUMMARY+=("$S_MLD"); } || echo -e "${YELLOW}[!] ${S_MLF}${NC}"
    fi
    run_task "$S_PDP" smart_install pacman cups dpkg curl wget sane lib32-glibc
    run_task "$S_CPS" sudo systemctl enable --now cups
    REAL_USER="${SUDO_USER:-$USER}"; id -nG "$REAL_USER" | grep -qw lp || { sudo usermod -aG lp "$REAL_USER"; SUMMARY+=("$REAL_USER $S_LPD"); }
    run_task "$S_DBR" bash -c "cd '$BROTHER_WORKDIR' && wget -q -T 30 -O '$INSTALLER_GZ' '$INSTALLER_URL'"
    echo -e "${BLUE}[ℹ] ${S_DCM}${NC}"; gunzip -f "$BROTHER_WORKDIR/$INSTALLER_GZ"; chmod +x "$BROTHER_WORKDIR/$INSTALLER_BIN"
    run_task "${S_RBR} $PRINTER_MODEL" bash -c "cd '$BROTHER_WORKDIR'; printf '%s\n' '$PRINTER_MODEL' y y y y y y y 10 '$PRINTER_IP' n | ./'$INSTALLER_BIN' || true"
    command -v brsaneconfig5 &>/dev/null && { run_task "$S_SCN" sudo brsaneconfig5 -a name="$PRINTER_MODEL" model="$PRINTER_MODEL" ip="$PRINTER_IP"; }
    lpstat -p "$PRINTER_MODEL" &>/dev/null 2>&1 && SUMMARY+=("$PRINTER_MODEL $S_POK") || SUMMARY+=("$PRINTER_MODEL: $S_PVR")
    rm -rf "$BROTHER_WORKDIR"; SUMMARY+=("Brother $PRINTER_MODEL $S_PDN $PRINTER_IP)")
fi

# === MODULE 6: Secure Boot ===
if [[ "$SIGN_BOOTLOADER" =~ $S_YN_RE ]]; then
    echo ""; echo -e "${GREEN}═══════════════════════════════════════════════════════════${NC}"
    echo -e "${GREEN}  ${S_M6}${NC}"
    echo -e "${GREEN}═══════════════════════════════════════════════════════════${NC}"; echo ""
    if [ ! -d "/sys/firmware/efi" ]; then
        echo -e "${RED}[✖] ${S_NUE}${NC}"; echo -e "${RED}    ${S_NU2}${NC}"; SUMMARY+=("$S_SBS")
    else
        command -v sbctl >/dev/null 2>&1 || run_task "sbctl" smart_install pacman sbctl
        printf "${GREEN}[✔] ${S_SBE}${NC}\n"
        echo -e "${BLUE}[ℹ] ${S_SBI}${NC}"; sudo sbctl status; echo ""
        if sudo sbctl status | grep -q -i "Setup Mode:.*Enabled"; then
            echo -e "${GREEN}✅ ${S_SMD}${NC}"; echo ""
            # Each step depends on the previous one: never sign with keys that were not enrolled.
            # limine-enroll-config signs the Limine EFI binary with sbctl; from then on
            # limine-update re-signs it automatically on every bootloader/kernel update.
            run_task "$S_CKY" sudo sbctl create-keys \
              && run_task "$S_EKY" sudo sbctl enroll-keys --microsoft \
              && run_task "$S_SBT" sudo limine-enroll-config \
              && { ! sudo test -f /boot/EFI/BOOT/BOOTX64.EFI \
                   || run_task "$S_SFB" sudo sbctl sign -s /boot/EFI/BOOT/BOOTX64.EFI; }
            echo ""; echo -e "${BLUE}[ℹ] ${S_VFY}${NC}"; sudo sbctl verify; echo -e "${DIM}${S_VFN}${NC}"; echo ""
            SUMMARY+=("$S_SBD"); SUMMARY+=("$S_SBR")
        else
            echo -e "${RED}❌ ${S_NSM}${NC}"; echo -e "${YELLOW}${S_FKY}${NC}"; echo ""
            echo -e "${CYAN}${S_INS}${NC}"; echo "  $S_IN1"; echo "  $S_IN2"; echo "  $S_IN3"; echo "  $S_IN4"; echo ""
            SUMMARY+=("$S_SBF")
            read -p "${S_RBQ} ${S_YN} " GOTO_BIOS </dev/tty
            [[ "$GOTO_BIOS" =~ $S_YN_RE ]] && { echo -e "${YELLOW}${S_RBG}${NC}"; sudo systemctl reboot --firmware-setup; }
        fi
    fi
fi

# === MODULE 7: Limine Patch ===
if [[ "$INSTALL_LIMINE_PATCH" =~ $S_YN_RE ]] || [[ "$INSTALL_LIMINE_THEME" =~ $S_YN_RE ]]; then
    echo ""; echo -e "${GREEN}═══════════════════════════════════════════════════════════${NC}"
    echo -e "${GREEN}  ${S_M7}${NC}"
    echo -e "${GREEN}═══════════════════════════════════════════════════════════${NC}"; echo ""
    BASE_URL="https://raw.githubusercontent.com/schoperena/cachyos-sch-setup/main"
    if [[ "$INSTALL_LIMINE_PATCH" =~ $S_YN_RE ]]; then
        run_task "$S_LMS" sudo bash -c "curl -fsSL '$BASE_URL/limine-patch-cmdline' -o /usr/local/bin/limine-patch-cmdline && chmod +x /usr/local/bin/limine-patch-cmdline"
        # Older versions edited limine.conf from a pacman hook; limine-update now owns
        # limine.conf and reads the parameters from /etc/default/limine instead.
        [ -f /etc/pacman.d/hooks/limine-cmdline-patch.hook ] && run_task "$S_LMH" sudo rm -f /etc/pacman.d/hooks/limine-cmdline-patch.hook
        run_task "$S_LMA" sudo /usr/local/bin/limine-patch-cmdline && SUMMARY+=("$S_LMD")
    fi
    if [[ "$INSTALL_LIMINE_THEME" =~ $S_YN_RE ]]; then
        run_task "$S_LTT ($LIMINE_THEME_NAME)" apply_limine_theme && SUMMARY+=("$S_LTD: $LIMINE_THEME_NAME")
    fi
fi

# === FINAL SUMMARY ===
echo ""
echo -e "${GREEN}╔═══════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║    ${S_FTL}             ║${NC}"
echo -e "${GREEN}╠═══════════════════════════════════════════════════════════╣${NC}"
if [ ${#SUMMARY[@]} -gt 0 ]; then
    for item in "${SUMMARY[@]}"; do echo -e "${GREEN}║${NC} ${CYAN}👉${NC} $item"; done
fi
echo -e "${GREEN}╚═══════════════════════════════════════════════════════════╝${NC}"
echo ""
if [ "$DESKTOP_ENV" = "gnome" ]; then
    echo -e " ${YELLOW}${S_GN}${NC}"; echo -e "    • ${S_G1}"; echo -e "    • ${S_G2}"
    echo -e "    • ${S_G3}"; echo -e "    • ${S_G4} ${CYAN}https://extensions.gnome.org${NC}"
elif [ "$DESKTOP_ENV" = "kde" ]; then
    echo -e " ${YELLOW}${S_KN}${NC}"; echo -e "    • ${S_K1}"; echo -e "    • ${S_K2}"
    echo -e "    • ${S_K3}"; echo -e "    • ${S_K4}"
fi
if [[ "$INSTALL_STEAM" =~ $S_YN_RE ]]; then
    echo -e " ${YELLOW}🎮 STEAM + GAMEMODE:${NC}"
    if $IS_LAPTOP && $GPU_IS_HYBRID; then
        echo -e "    • ${S_STM_GMD_HYBRID_N}"
    else
        echo -e "    • ${S_STM_GMD_N}"
    fi
    echo ""
fi
echo ""; echo -e " ${YELLOW}${S_CMP}${NC}"; echo -e " ${DIM}${S_CLT}${NC}"; echo ""
