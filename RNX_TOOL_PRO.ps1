#==========================================================================
# RNX TOOL PRO - HYBRID v2.3
# Archivo principal - punto de entrada
#
# Estructura:
# RNX_TOOL_PRO.ps1 <- Este archivo (lanzar este)
# modules\         <- codigo PS1 modularizado
# tools\           <- binarios externos (adb, heimdall, fastboot, edl, magiskboot...)
# modules\         <- ZIPs de modulos Magisk para bypass bancario
#==========================================================================

# Capturar la raiz ANTES de cualquier dot-sourcing
$Global:RNX_ROOT  = $PSScriptRoot
$script:MOD_DIR   = Join-Path $PSScriptRoot "modules"

. "$script:MOD_DIR\00_types.ps1"
. "$script:MOD_DIR\01_init_globals.ps1"
. "$script:MOD_DIR\09_logger.ps1"          # despues de 01 para que SCRIPT_ROOT este definido
. "$script:MOD_DIR\10_services.ps1"        # despues de 09 para que Write-RNXLog este disponible
. "$script:MOD_DIR\11_validations.ps1"     # despues de 10 para que Invoke-ADB/Test-ADBConnected esten listos
. "$script:MOD_DIR\02_ui_main.ps1"
# TAB ORDER: 1-GeneralesUtilities  2-SamsungUtils  3-XiaomiUtils  4-XiaomiFlasher  5-Control  6-EDL
. "$script:MOD_DIR\06_tab_generales.ps1"          # TAB 1 - UTILIDADES GENERALES
. "$script:MOD_DIR\05_tab_adb.ps1"                # TAB 2 - SAMSUNG UTILS
. "$script:MOD_DIR\07_tab_fastboot.ps1"           # TAB 3 - XIAOMI UTILS
. "$script:MOD_DIR\07c_tab_xiaomi_flasher.ps1"    # TAB 4 - XIAOMI FLASHER
. "$script:MOD_DIR\07b_tab_edl.ps1"               # TAB 5 - EDL
. "$script:MOD_DIR\04_tab_control.ps1"            # TAB 6 - CONTROL Y HERRAMIENTAS (ultima)
. "$script:MOD_DIR\08_timers_show.ps1"