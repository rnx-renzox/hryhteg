#==========================================================================
# 05_tab_adb.ps1 - TAB SAMSUNG UTILS
# MODIFICADO RNX v4:
# - Tab: "SAMSUNG UTILS"
# - grpA1 INFO/CONTROL: queda 2 botones (LEER INFO + REINICIAR MODO)
#   BLOQUEAR OTA y REMOVER ADWARE -> movidos a 06_tab_generales.ps1
# - grpA2 REPARACION: INSTALAR MAGISK y SAMFW FIRMWARE handlers RESTAURADOS (FULL)
# - grpA3 HERRAMIENTAS SAMSUNG: 4 botones (EFS SIM2, CAMBIAR SN, ODIN3, CAMBIAR CSC)
# CORRECCION: handlers INSTALAR MAGISK y SAMFW FIRMWARE restaurados desde version
#             funcional (con mini-interfaz, seleccion v24/v27, autodeteccion modelo)
#==========================================================================

$tabAdb           = New-Object Windows.Forms.TabPage
$tabAdb.Text      = "SAMSUNG UTILS"
$tabAdb.BackColor = [System.Drawing.Color]::FromArgb(30,30,30)
$tabs.TabPages.Add($tabAdb)

# ---------------------------------------------------------------
# METRICAS
# ---------------------------------------------------------------
$AX=6; $AGAP=8; $ALOGX=436
$ABTW=195; $ABTH=56; $APX=14; $APY=20; $AGX=8; $AGY=8
$AGW=422; $ALOGW=$AGW

# grpA1: 1 fila (2 btn: LEER INFO + REINICIAR MODO)
$AGH1 = $APY + 1*($ABTH+$AGY) - $AGY + 14
# grpA2: 3 filas (6 btn)
$AGH2 = $APY + 3*($ABTH+$AGY) - $AGY + 14
# grpA3: 2 filas (4 btn)
$AGH3 = $APY + 3*($ABTH+$AGY) - $AGY + 14

$AY1=6
$AY2=$AY1+$AGH1+$AGAP
$AY3=$AY2+$AGH2+$AGAP

# --- GRUPOS ---
$grpA1 = New-GBox $tabAdb "INFO, CONTROL Y PROTECCION"   $AX $AY1 $AGW $AGH1 "Cyan"
$grpA2 = New-GBox $tabAdb "REPARACION Y BYPASS"          $AX $AY2 $AGW $AGH2 "Orange"
$grpA3 = New-GBox $tabAdb "HERRAMIENTAS SAMSUNG"         $AX $AY3 $AGW $AGH3 "Lime"

# grpA1: solo 2 botones (OTA y ADWARE se fueron a generales)
$AL1=@("LEER INFO COMPLETA","REINICIAR MODO")
$AL2=@("AUTOROOT MAGISK","BYPASS BANCARIO","FIX LOGO SAMSUNG","ACTIVAR SIM 2 SAMSUNG","INSTALAR MAGISK","SAMFW FIRMWARE")
$AL3=@("EFS SAMSUNG SIM 2","CAMBIAR SN","ODIN3","CAMBIAR CSC","DESACTIVAR OTA SAMSUNG","[RESERVADO]")

$btnsA1=Place-Grid $grpA1 $AL1 "Cyan"    2 $ABTW $ABTH $APX $APY $AGX $AGY
$btnsA2=Place-Grid $grpA2 $AL2 "Orange"  2 $ABTW $ABTH $APX $APY $AGX $AGY
$btnsA3=Place-Grid $grpA3 $AL3 "Lime"    2 $ABTW $ABTH $APX $APY $AGX $AGY

$btnReadAdb  = $btnsA1[0]
$btnRebootSys= $btnsA1[1]
$btnRemFRP   = $btnsA2[0]

# Log columna derecha
$ALOGY=$AY1; $ALOGH=616

$script:ADB_ACTIVE_PROC = $null

$adbStopH=26; $adbStopGap=4
$btnAdbStop           = New-Object Windows.Forms.Button
$btnAdbStop.Text      = "STOP"
$btnAdbStop.Location  = New-Object System.Drawing.Point($ALOGX, $ALOGY)
$btnAdbStop.Size      = New-Object System.Drawing.Size($ALOGW, $adbStopH)
$btnAdbStop.FlatStyle = "Flat"
$btnAdbStop.ForeColor = [System.Drawing.Color]::White
$btnAdbStop.BackColor = [System.Drawing.Color]::FromArgb(55,25,25)
$btnAdbStop.FlatAppearance.BorderColor = [System.Drawing.Color]::White
$btnAdbStop.Font      = New-Object System.Drawing.Font("Segoe UI",9.5,[System.Drawing.FontStyle]::Bold)
$btnAdbStop.Enabled   = $false
$tabAdb.Controls.Add($btnAdbStop)
$Global:btnAdbStop = $btnAdbStop

# Variable que apunta al patcher C# activo en esta tab (EFS SIM2, CAMBIAR SN)
$script:ADB_ACTIVE_PATCHER = $null

$btnAdbStop.Add_Click({
    # Detener proceso ADB externo si existe
    if ($script:ADB_ACTIVE_PROC -and -not $script:ADB_ACTIVE_PROC.HasExited) {
        try { $script:ADB_ACTIVE_PROC.Kill(); AdbLog "[!] Proceso ADB detenido." }
        catch { AdbLog "[!] No se pudo detener proceso: $_" }
    }
    # Cancelar patcher C# activo (EFS SIM2 / CAMBIAR SN)
    if ($script:ADB_ACTIVE_PATCHER) {
        try {
            $f = $script:ADB_ACTIVE_PATCHER.GetField("Cancel")
            if ($f) { $f.SetValue($null, $true) }
            AdbLog "[!] STOP solicitado - cancelando patcher..."
        } catch { AdbLog "[!] No se pudo cancelar patcher: $_" }
    }
    $btnAdbStop.Enabled = $false
})

$adbLogRealY = $ALOGY + $adbStopH + $adbStopGap
$adbLogRealH = $ALOGH - $adbStopH - $adbStopGap

$Global:logAdb           = New-Object Windows.Forms.TextBox
$Global:logAdb.Multiline = $true
$Global:logAdb.Location  = New-Object System.Drawing.Point($ALOGX, $adbLogRealY)
$Global:logAdb.Size      = New-Object System.Drawing.Size($ALOGW, $adbLogRealH)
$Global:logAdb.BackColor = "Black"
$Global:logAdb.ForeColor = [System.Drawing.Color]::Cyan
$Global:logAdb.BorderStyle = "FixedSingle"
$Global:logAdb.ScrollBars = "Vertical"
$Global:logAdb.Font      = New-Object System.Drawing.Font("Consolas",8.5)
$tabAdb.Controls.Add($Global:logAdb)

$ctxAdb = New-Object System.Windows.Forms.ContextMenuStrip
$mnuClearAdb = $ctxAdb.Items.Add("Limpiar Log")
$mnuClearAdb.Font = New-Object System.Drawing.Font("Segoe UI",9,[System.Drawing.FontStyle]::Bold)
$mnuClearAdb.ForeColor = [System.Drawing.Color]::OrangeRed
$mnuClearAdb.Add_Click({ $Global:logAdb.Clear() })
$Global:logAdb.ContextMenuStrip = $ctxAdb


# Helper: drain Queue linea a linea para patchers C# en esta tab
function AdbDrain($type) {
    $msg = ""
    while ($type::Q.TryDequeue([ref]$msg)) {
        foreach ($line in ($msg -split "`r`n|`n")) {
            if ($line -ne "") { AdbLog $line }
        }
    }
}
#==========================================================================
# COLORES
#==========================================================================
$btnRemFRP.Text = "AUTOROOT MAGISK"
$btnRemFRP.ForeColor = [System.Drawing.Color]::Magenta
$btnRemFRP.FlatAppearance.BorderColor = [System.Drawing.Color]::Magenta

$btnsA2[1].Text = "BYPASS BANCARIO"
$btnsA2[1].ForeColor = [System.Drawing.Color]::FromArgb(255,215,0)
$btnsA2[1].BackColor = [System.Drawing.Color]::FromArgb(40,35,10)
$btnsA2[1].FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(255,215,0)
$btnsA2[1].Font = New-Object System.Drawing.Font("Segoe UI",7.5,[System.Drawing.FontStyle]::Bold)

$btnsA2[4].Text = "INSTALAR MAGISK"
$btnsA2[4].ForeColor = [System.Drawing.Color]::FromArgb(150,80,255)
$btnsA2[4].FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(150,80,255)
$btnsA2[4].Font = New-Object System.Drawing.Font("Segoe UI",7.5,[System.Drawing.FontStyle]::Bold)

$btnsA2[5].Text = "SAMFW FIRMWARE"
$btnsA2[5].ForeColor = [System.Drawing.Color]::FromArgb(0,180,255)
$btnsA2[5].FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(0,180,255)
$btnsA2[5].Font = New-Object System.Drawing.Font("Segoe UI",7.5,[System.Drawing.FontStyle]::Bold)

$btnsA3[0].Text = "EFS SAMSUNG SIM 2"
$btnsA3[0].ForeColor = [System.Drawing.Color]::FromArgb(0,200,200)
$btnsA3[0].FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(0,200,200)
$btnsA3[0].Font = New-Object System.Drawing.Font("Segoe UI",7.5,[System.Drawing.FontStyle]::Bold)

$btnsA3[1].Text = "CAMBIAR SN"
$btnsA3[1].ForeColor = [System.Drawing.Color]::FromArgb(50,255,120)
$btnsA3[1].FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(50,255,120)
$btnsA3[1].Font = New-Object System.Drawing.Font("Segoe UI",7.5,[System.Drawing.FontStyle]::Bold)

$btnsA3[2].Text = "ODIN3"
$btnsA3[2].ForeColor = [System.Drawing.Color]::FromArgb(255,200,0)
$btnsA3[2].FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(255,200,0)
$btnsA3[2].Font = New-Object System.Drawing.Font("Segoe UI",7.5,[System.Drawing.FontStyle]::Bold)

$btnsA3[3].Text = "CAMBIAR CSC"
$btnsA3[3].ForeColor = [System.Drawing.Color]::FromArgb(100,200,255)
$btnsA3[3].FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(100,200,255)
$btnsA3[3].Font = New-Object System.Drawing.Font("Segoe UI",7.5,[System.Drawing.FontStyle]::Bold)

#==========================================================================
# LOGICA - LEER INFO
#==========================================================================
$btnReadAdb.Add_Click({
    if ($Global:logAdb) { $Global:logAdb.Clear() }
    AdbLog "[*] Iniciando lectura profunda..."
    if (-not (Check-ADB)) { return }
    try {
        function SafeShell { param($cmd)
            $r = & adb shell $cmd 2>$null
            if ($null -eq $r) { return "" }
            if ($r -is [array]) { return ($r -join " ").Trim() }
            return $r.ToString().Trim()
        }
        function SafeAdb { param($cmd)
            $parts = $cmd -split " "
            $r = & adb @parts 2>$null
            if ($null -eq $r) { return "" }
            if ($r -is [array]) { return ($r -join " ").Trim() }
            return $r.ToString().Trim()
        }

        $brand    = (SafeShell "getprop ro.product.brand").ToUpper()
        $model    = SafeShell "getprop ro.product.model"
        $deviceId = (SafeShell "getprop ro.product.device").ToUpper()
        $modDevId = (SafeShell "getprop ro.product.mod_device").ToUpper()
        $devId    = if ($modDevId -ne "" -and $modDevId -ne $deviceId) { $modDevId } else { $deviceId }
        $modelFull = if ($devId -ne "" -and $devId -ne $model.ToUpper()) { "$model [$devId]" } else { $model }

        $android = SafeShell "getprop ro.build.version.release"
        $patch   = SafeShell "getprop ro.build.version.security_patch"
        $build   = SafeShell "getprop ro.build.display.id"
        $serial  = SafeAdb "get-serialno"
        $bootldr = SafeShell "getprop ro.boot.bootloader"
        $cpu     = Get-TechnicalCPU
        $frp1    = SafeShell "getprop ro.frp.pst"
        $oemLk   = SafeShell "getprop ro.boot.flash.locked"
        $root    = Detect-Root

        $ufsNode3 = SafeShell "ls /sys/class/ufs 2>/dev/null"
        $ufsDev3  = SafeShell "ls /dev/block/sda 2>/dev/null"
        $ufsHost3 = SafeShell "ls /sys/bus/platform/drivers/ufshcd 2>/dev/null"
        $ufsType3 = SafeShell "getprop ro.boot.storage_type"
        $mmcBlk3  = SafeShell "ls /dev/block/mmcblk0 2>/dev/null"
        $isUFS3   = ($ufsNode3 -ne "" -or $ufsDev3 -ne "" -or $ufsHost3 -ne "" -or ($ufsType3 -imatch "ufs") -or ($mmcBlk3 -eq "" -and $ufsDev3 -ne ""))
        $storage  = if ($isUFS3) { "UFS" } else { "eMMC" }

        $imeiRaw = SafeShell "service call iphonesubinfo 1"
        $imei = "UNKNOWN"
        if ($imeiRaw -match "[0-9]{15}") { $imei = $Matches[0] }
        elseif ($imeiRaw -match "Result: Parcel") {
            $digits = ($imeiRaw -replace "[^0-9]","")
            if ($digits.Length -ge 15) { $imei = $digits.Substring(0,15) }
        }

        $frpStr  = if ($frp1 -and $frp1 -ne "") { "PRESENT" } else { "NOT SET" }
        $oemStr  = if ($oemLk -eq "1") { "LOCKED" } else { "UNLOCKED" }
        $rootStr = if ($root -ne "NO ROOT") { "SI" } else { "NO" }

        AdbLog ""; AdbLog "=============================================="
        AdbLog " INFO - $brand $modelFull"
        AdbLog "=============================================="
        AdbLog " MARCA  : $brand"
        AdbLog " MODELO : $modelFull"
        AdbLog " ANDROID: $android"
        AdbLog " PARCHE : $patch"
        AdbLog " BUILD  : $build"
        AdbLog " CPU    : $cpu"
        AdbLog " SERIAL : $serial"
        AdbLog " STORAGE: $storage"
        AdbLog ""
        AdbLog " ROOT   : $rootStr"
        AdbLog " FRP    : $frpStr"
        AdbLog " OEM    : $oemStr"
        AdbLog ""

        if ($brand -match "SAMSUNG") {
            AdbLog " --- SAMSUNG ---"
            $cscProp = SafeShell "getprop ro.csc.country.code"
            if ($cscProp -eq "") { $cscProp = SafeShell "getprop ro.product.csc" }
            if ($cscProp -ne "") { AdbLog " CSC  : $cscProp - $(Get-CSCDecoded $cscProp)" }
            $kg   = SafeShell "getprop ro.boot.kg_state"
            $knox = SafeShell "getprop ro.boot.warranty_bit"
            if ($kg   -ne "") { AdbLog " KG STATE : $kg" }
            if ($knox -ne "") { AdbLog " WARRANTY : $knox" }
            AdbLog " BOOTLOADER: $bootldr"
            AdbLog " BINARIO   : $(Get-BinaryFromBuild $bootldr)"
        }

        AdbLog ""; AdbLog "[OK] LECTURA COMPLETADA"

        $Global:lblDisp.Text    = "DISPOSITIVO : $brand"
        $Global:lblModel.Text   = "MODELO      : $modelFull"
        $Global:lblSerial.Text  = "SERIAL      : $serial"
        $Global:lblCPU.Text     = "CPU         : $cpu"
        $Global:lblStorage.Text = "STORAGE     : $storage"
        $Global:lblFRP.Text     = "FRP         : $frpStr"
        $Global:lblFRP.ForeColor = if ($frp1 -and $frp1 -ne "") { [System.Drawing.Color]::Red } else { [System.Drawing.Color]::Lime }
        $Global:lblRoot.Text    = "ROOT        : $rootStr"
        $Global:lblRoot.ForeColor = if ($root -ne "NO ROOT") { [System.Drawing.Color]::Lime } else { [System.Drawing.Color]::Red }

    } catch { AdbLog "[!] Error: $_" }
})

$btnRebootSys.Add_Click({
    if (-not (Check-ADB)) { return }
    $ctxR = New-Object System.Windows.Forms.ContextMenuStrip
    $ctxR.BackColor = [System.Drawing.Color]::FromArgb(30,30,30)
    $ctxR.ForeColor = [System.Drawing.Color]::Cyan
    $ctxR.Font = New-Object System.Drawing.Font("Segoe UI",9,[System.Drawing.FontStyle]::Bold)

    $i1 = $ctxR.Items.Add("Reiniciar sistema")
    $i1.ForeColor = [System.Drawing.Color]::Cyan
    $i1.Add_Click({ AdbLog "[*] Sistema..."; & adb reboot 2>$null })

    $i2 = $ctxR.Items.Add("Reiniciar a recovery")
    $i2.ForeColor = [System.Drawing.Color]::Orange
    $i2.Add_Click({ AdbLog "[*] Recovery..."; & adb reboot recovery 2>$null })

    $i3 = $ctxR.Items.Add("Reiniciar a fastboot")
    $i3.ForeColor = [System.Drawing.Color]::Lime
    $i3.Add_Click({ AdbLog "[*] Fastboot..."; & adb reboot bootloader 2>$null })

    $i4 = $ctxR.Items.Add("Reiniciar a download")
    $i4.ForeColor = [System.Drawing.Color]::Magenta
    $i4.Add_Click({ AdbLog "[*] Download mode..."; & adb reboot download 2>$null })

    $ctxR.Show($btnRebootSys.PointToScreen([System.Drawing.Point]::new(0, $btnRebootSys.Height)))
})

#==========================================================================
# HANDLER: INSTALAR MAGISK (btnsA2[4]) - COMPLETO con seleccion v24/v27
#==========================================================================
$btnsA2[4].Add_Click({
    $btn = $btnsA2[4]
    $btn.Enabled = $false; $btn.Text = "INSTALANDO..."
    $Global:logAdb.Clear()
    AdbLog "=============================================="
    AdbLog "   INSTALAR MAGISK  -  RNX TOOL PRO"
    AdbLog "   $(Get-Date -Format 'dd/MM/yyyy  HH:mm:ss')"
    AdbLog "=============================================="
    AdbLog ""

    if (-not (Check-ADB)) {
        AdbLog "[!] No hay dispositivo ADB conectado."
        AdbLog "    Habilita Depuracion USB y reconecta el equipo."
        $btn.Enabled = $true; $btn.Text = "INSTALAR MAGISK"; return
    }

    $instModel  = (& adb shell getprop ro.product.model  2>$null).Trim()
    $instSerial = (& adb get-serialno 2>$null).Trim()
    AdbLog "[+] Dispositivo : $instModel  ($instSerial)"
    AdbLog ""
    [System.Windows.Forms.Application]::DoEvents()

    $isLegacyModel = $false
    foreach ($leg in $script:MAGISK_LEGACY_MODELS) {
        if ($instModel.Trim().ToUpper() -eq $leg.ToUpper()) { $isLegacyModel = $true; break }
    }
    $autoSelIdx = if ($isLegacyModel) { 0 } else { 1 }
    $autoLabel  = if ($isLegacyModel) { "v24 (legacy detectado: $instModel)" } else { "v27 (recomendado)" }
    AdbLog "[*] Autodeteccion : Magisk $autoLabel"
    AdbLog ""

    $dlgForm = New-Object Windows.Forms.Form
    $dlgForm.Text = "Seleccionar version de Magisk"
    $dlgForm.ClientSize = New-Object System.Drawing.Size(380, 175)
    $dlgForm.BackColor = [System.Drawing.Color]::FromArgb(28,28,28)
    $dlgForm.FormBorderStyle = "FixedDialog"
    $dlgForm.StartPosition = "CenterScreen"
    $dlgForm.MaximizeBox = $false; $dlgForm.MinimizeBox = $false; $dlgForm.TopMost = $true

    $lblDev = New-Object Windows.Forms.Label
    $lblDev.Text = "Dispositivo: $instModel"
    $lblDev.Location = New-Object System.Drawing.Point(14,12)
    $lblDev.Size = New-Object System.Drawing.Size(352,16)
    $lblDev.ForeColor = [System.Drawing.Color]::FromArgb(160,160,160)
    $lblDev.Font = New-Object System.Drawing.Font("Segoe UI",8)
    $dlgForm.Controls.Add($lblDev)

    $lblSel = New-Object Windows.Forms.Label
    $lblSel.Text = "Version de Magisk a instalar:"
    $lblSel.Location = New-Object System.Drawing.Point(14,34)
    $lblSel.Size = New-Object System.Drawing.Size(352,18)
    $lblSel.ForeColor = [System.Drawing.Color]::Cyan
    $lblSel.Font = New-Object System.Drawing.Font("Segoe UI",9,[System.Drawing.FontStyle]::Bold)
    $dlgForm.Controls.Add($lblSel)

    $cmbVer = New-Object Windows.Forms.ComboBox
    $cmbVer.Location = New-Object System.Drawing.Point(14,58)
    $cmbVer.Size = New-Object System.Drawing.Size(352,26)
    $cmbVer.DropDownStyle = "DropDownList"
    $cmbVer.BackColor = [System.Drawing.Color]::FromArgb(45,45,45)
    $cmbVer.ForeColor = [System.Drawing.Color]::Cyan
    $cmbVer.Font = New-Object System.Drawing.Font("Segoe UI",9,[System.Drawing.FontStyle]::Bold)
    @("Magisk v24  (legacy - A21s / A13 / A51 5G / kernel antiguo)",
      "Magisk v27  (ultima version - recomendado)") | ForEach-Object { $cmbVer.Items.Add($_) | Out-Null }
    $cmbVer.SelectedIndex = $autoSelIdx
    $dlgForm.Controls.Add($cmbVer)

    if ($isLegacyModel) {
        $lblNote = New-Object Windows.Forms.Label
        $lblNote.Text = "  Modelo legacy -> v24 preseleccionada"
        $lblNote.Location = New-Object System.Drawing.Point(14,84)
        $lblNote.Size = New-Object System.Drawing.Size(352,15)
        $lblNote.ForeColor = [System.Drawing.Color]::FromArgb(255,180,0)
        $lblNote.Font = New-Object System.Drawing.Font("Segoe UI",7.5)
        $dlgForm.Controls.Add($lblNote)
    }

    $btnOk = New-Object Windows.Forms.Button
    $btnOk.Text = "INSTALAR"
    $btnOk.Location = New-Object System.Drawing.Point(14,128)
    $btnOk.Size = New-Object System.Drawing.Size(170,34)
    $btnOk.FlatStyle = "Flat"
    $btnOk.ForeColor = [System.Drawing.Color]::Cyan
    $btnOk.BackColor = [System.Drawing.Color]::FromArgb(20,40,55)
    $btnOk.FlatAppearance.BorderColor = [System.Drawing.Color]::Cyan
    $btnOk.Font = New-Object System.Drawing.Font("Segoe UI",8.5,[System.Drawing.FontStyle]::Bold)
    $btnOk.DialogResult = [System.Windows.Forms.DialogResult]::OK
    $dlgForm.Controls.Add($btnOk)

    $btnCan = New-Object Windows.Forms.Button
    $btnCan.Text = "CANCELAR"
    $btnCan.Location = New-Object System.Drawing.Point(196,128)
    $btnCan.Size = New-Object System.Drawing.Size(170,34)
    $btnCan.FlatStyle = "Flat"
    $btnCan.ForeColor = [System.Drawing.Color]::Gray
    $btnCan.BackColor = [System.Drawing.Color]::FromArgb(35,35,35)
    $btnCan.FlatAppearance.BorderColor = [System.Drawing.Color]::Gray
    $btnCan.Font = New-Object System.Drawing.Font("Segoe UI",8.5,[System.Drawing.FontStyle]::Bold)
    $btnCan.DialogResult = [System.Windows.Forms.DialogResult]::Cancel
    $dlgForm.Controls.Add($btnCan)

    $dlgForm.AcceptButton = $btnOk
    $dlgForm.CancelButton = $btnCan
    $dlgResult = $dlgForm.ShowDialog()

    if ($dlgResult -ne [System.Windows.Forms.DialogResult]::OK) {
        AdbLog "[~] Cancelado."
        $btn.Enabled = $true; $btn.Text = "INSTALAR MAGISK"; return
    }

    $selIdx   = $cmbVer.SelectedIndex
    $verLabel = if ($selIdx -eq 0) { "v24" } else { "v27" }
    $apkName  = if ($selIdx -eq 0) { "magisk24.apk" } else { "magisk27.apk" }
    AdbLog "[+] Version : Magisk $verLabel  |  APK: $apkName"
    AdbLog ""

    $apkPath = $null
    foreach ($c in @(
        (Join-Path $script:TOOLS_DIR $apkName),
        (Join-Path $script:SCRIPT_ROOT $apkName),
        (Join-Path $script:SCRIPT_ROOT "tools\$apkName")
    )) { if (Test-Path $c -EA SilentlyContinue) { $apkPath = $c; break } }

    if (-not $apkPath) {
        AdbLog "[~] $apkName no encontrado - selecciona manualmente..."
        $fdApk = New-Object System.Windows.Forms.OpenFileDialog
        $fdApk.Filter = "APK de Magisk (*.apk)|*.apk|Todos|*.*"
        $fdApk.Title  = "Selecciona Magisk $verLabel APK"
        if ($fdApk.ShowDialog() -ne "OK") {
            AdbLog "[~] Cancelado."
            $btn.Enabled = $true; $btn.Text = "INSTALAR MAGISK"; return
        }
        $apkPath = $fdApk.FileName
    }

    AdbLog "[+] Ruta APK : $apkPath"
    AdbLog "[~] Instalando via adb install -r ..."
    AdbLog ""
    [System.Windows.Forms.Application]::DoEvents()

    try {
        $rc = (& adb install -r "$apkPath" 2>&1) -join "`n"
        foreach ($line in ($rc -split "`n")) { $l=$line.Trim(); if ($l) { AdbLog "  $l" } }
        AdbLog ""
        if ($rc -imatch "Success") {
            AdbLog "[OK] Magisk $verLabel instalado correctamente."
            AdbLog "[~] Abre la app Magisk en el equipo para completar el setup."
            $Global:lblStatus.Text = "  RNX TOOL PRO v2.3  |  Magisk $verLabel instalado  |  $instModel"
        } elseif ($rc -imatch "INSTALL_FAILED") {
            $motivo = if ($rc -match "INSTALL_FAILED_([A-Z_]+)") { $Matches[1] } else { "revisa el log" }
            AdbLog "[!] Instalacion fallida: $motivo"
        } else {
            AdbLog "[~] Proceso finalizado (cod desconocido)"
        }
    } catch { AdbLog "[!] Error: $_" }
    finally   { $btn.Enabled = $true; $btn.Text = "INSTALAR MAGISK" }
})

#==========================================================================
# HANDLER: SAMFW FIRMWARE (btnsA2[5]) - COMPLETO con mini-interfaz dual
#==========================================================================
$btnsA2[5].Add_Click({
    $btn = $btnsA2[5]
    $btn.Enabled = $false; $btn.Text = "BUSCANDO..."
    [System.Windows.Forms.Application]::DoEvents()
    $Global:logAdb.Clear()
    AdbLog "=============================================="
    AdbLog "   SAMFW FIRMWARE DOWNLOADER  -  RNX TOOL PRO"
    AdbLog "   $(Get-Date -Format 'dd/MM/yyyy  HH:mm:ss')"
    AdbLog "=============================================="
    AdbLog ""

    # =========================================================
    # MINI INTERFAZ SAMFW - 2 modos:
    #   A) Auto-identificar desde dispositivo conectado
    #   B) Escribir modelo manualmente
    # =========================================================
    $frmSamFW = New-Object System.Windows.Forms.Form
    $frmSamFW.Text = "SamFW Firmware Downloader - RNX TOOL PRO"
    $frmSamFW.ClientSize = New-Object System.Drawing.Size(560, 400)
    $frmSamFW.BackColor = [System.Drawing.Color]::FromArgb(14,14,22)
    $frmSamFW.FormBorderStyle = "FixedDialog"
    $frmSamFW.StartPosition = "CenterScreen"
    $frmSamFW.TopMost = $true

    # Header
    $lbHdr = New-Object Windows.Forms.Label
    $lbHdr.Text = "  SAMFW FIRMWARE DOWNLOADER"
    $lbHdr.Location = New-Object System.Drawing.Point(0,0)
    $lbHdr.Size = New-Object System.Drawing.Size(560,34)
    $lbHdr.BackColor = [System.Drawing.Color]::FromArgb(0,120,200)
    $lbHdr.ForeColor = [System.Drawing.Color]::White
    $lbHdr.Font = New-Object System.Drawing.Font("Segoe UI",11,[System.Drawing.FontStyle]::Bold)
    $lbHdr.TextAlign = "MiddleLeft"
    $frmSamFW.Controls.Add($lbHdr)

    # ---- SECCION A: Auto-identificar ----
    $pnlAuto = New-Object Windows.Forms.Panel
    $pnlAuto.Location = New-Object System.Drawing.Point(10,44)
    $pnlAuto.Size = New-Object System.Drawing.Size(538,160)
    $pnlAuto.BackColor = [System.Drawing.Color]::FromArgb(20,20,32)
    $pnlAuto.BorderStyle = "FixedSingle"
    $frmSamFW.Controls.Add($pnlAuto)

    $lbAutoTitle = New-Object Windows.Forms.Label
    $lbAutoTitle.Text = "  MODO 1: Auto-identificar (requiere dispositivo conectado por ADB)"
    $lbAutoTitle.Location = New-Object System.Drawing.Point(0,0)
    $lbAutoTitle.Size = New-Object System.Drawing.Size(538,26)
    $lbAutoTitle.BackColor = [System.Drawing.Color]::FromArgb(0,80,140)
    $lbAutoTitle.ForeColor = [System.Drawing.Color]::White
    $lbAutoTitle.Font = New-Object System.Drawing.Font("Segoe UI",8.5,[System.Drawing.FontStyle]::Bold)
    $lbAutoTitle.TextAlign = "MiddleLeft"
    $pnlAuto.Controls.Add($lbAutoTitle)

    $lbAutoModel = New-Object Windows.Forms.Label
    $lbAutoModel.Text = "Modelo  : --"
    $lbAutoModel.Location = New-Object System.Drawing.Point(14,34)
    $lbAutoModel.Size = New-Object System.Drawing.Size(510,18)
    $lbAutoModel.ForeColor = [System.Drawing.Color]::Lime
    $lbAutoModel.Font = New-Object System.Drawing.Font("Consolas",9)
    $pnlAuto.Controls.Add($lbAutoModel)

    $lbAutoCSC = New-Object Windows.Forms.Label
    $lbAutoCSC.Text = "CSC     : --"
    $lbAutoCSC.Location = New-Object System.Drawing.Point(14,54)
    $lbAutoCSC.Size = New-Object System.Drawing.Size(510,18)
    $lbAutoCSC.ForeColor = [System.Drawing.Color]::Lime
    $lbAutoCSC.Font = New-Object System.Drawing.Font("Consolas",9)
    $pnlAuto.Controls.Add($lbAutoCSC)

    $lbAutoBuild = New-Object Windows.Forms.Label
    $lbAutoBuild.Text = "Build   : --"
    $lbAutoBuild.Location = New-Object System.Drawing.Point(14,74)
    $lbAutoBuild.Size = New-Object System.Drawing.Size(510,18)
    $lbAutoBuild.ForeColor = [System.Drawing.Color]::FromArgb(180,180,180)
    $lbAutoBuild.Font = New-Object System.Drawing.Font("Consolas",8)
    $pnlAuto.Controls.Add($lbAutoBuild)

    $lbAutoUrl = New-Object Windows.Forms.Label
    $lbAutoUrl.Text = "URL     : --"
    $lbAutoUrl.Location = New-Object System.Drawing.Point(14,94)
    $lbAutoUrl.Size = New-Object System.Drawing.Size(510,18)
    $lbAutoUrl.ForeColor = [System.Drawing.Color]::Cyan
    $lbAutoUrl.Font = New-Object System.Drawing.Font("Consolas",7.5)
    $pnlAuto.Controls.Add($lbAutoUrl)

    $btnAutoDetect = New-Object Windows.Forms.Button
    $btnAutoDetect.Text = "AUTO IDENTIFICAR"
    $btnAutoDetect.Location = New-Object System.Drawing.Point(14,122)
    $btnAutoDetect.Size = New-Object System.Drawing.Size(160,30)
    $btnAutoDetect.FlatStyle = "Flat"
    $btnAutoDetect.ForeColor = [System.Drawing.Color]::Lime
    $btnAutoDetect.FlatAppearance.BorderColor = [System.Drawing.Color]::Lime
    $btnAutoDetect.BackColor = [System.Drawing.Color]::FromArgb(15,35,15)
    $btnAutoDetect.Font = New-Object System.Drawing.Font("Segoe UI",8,[System.Drawing.FontStyle]::Bold)
    $pnlAuto.Controls.Add($btnAutoDetect)

    $btnAutoOpen = New-Object Windows.Forms.Button
    $btnAutoOpen.Text = "IR A SAMFW"
    $btnAutoOpen.Location = New-Object System.Drawing.Point(184,122)
    $btnAutoOpen.Size = New-Object System.Drawing.Size(130,30)
    $btnAutoOpen.FlatStyle = "Flat"
    $btnAutoOpen.ForeColor = [System.Drawing.Color]::White
    $btnAutoOpen.FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(0,120,200)
    $btnAutoOpen.BackColor = [System.Drawing.Color]::FromArgb(0,60,120)
    $btnAutoOpen.Font = New-Object System.Drawing.Font("Segoe UI",8,[System.Drawing.FontStyle]::Bold)
    $btnAutoOpen.Enabled = $false
    $pnlAuto.Controls.Add($btnAutoOpen)

    $script:SamFW_AutoURL = ""

    $btnAutoDetect.Add_Click({
        $btnAutoDetect.Enabled = $false; $btnAutoDetect.Text = "LEYENDO..."
        [System.Windows.Forms.Application]::DoEvents()
        try {
            function SamFW-Prop2($prop) {
                $r = & adb shell getprop $prop 2>$null
                if ($r -is [array]) { return ($r -join "").Trim() }
                return "$r".Trim()
            }
            $sfModel2 = SamFW-Prop2 "ro.product.model"
            $sfBrand2 = (SamFW-Prop2 "ro.product.brand").ToUpper()
            $sfBuild2 = SamFW-Prop2 "ro.build.display.id"
            $sfBoot2  = SamFW-Prop2 "ro.boot.bootloader"
            $sfCSC2   = SamFW-Prop2 "ro.csc.sales_code"
            if (-not $sfCSC2) { $sfCSC2 = SamFW-Prop2 "ro.csc.country.code" }
            if (-not $sfCSC2) { $sfCSC2 = SamFW-Prop2 "ro.product.csc" }

            if (-not $sfModel2) {
                $lbAutoModel.Text = "Modelo  : [Sin dispositivo ADB]"
                $lbAutoModel.ForeColor = [System.Drawing.Color]::OrangeRed
            } elseif ($sfBrand2 -notmatch "SAMSUNG") {
                $lbAutoModel.Text = "Modelo  : $sfModel2  [$sfBrand2] - Solo Samsung"
                $lbAutoModel.ForeColor = [System.Drawing.Color]::OrangeRed
            } else {
                $lbAutoModel.Text = "Modelo  : $sfModel2"
                $lbAutoModel.ForeColor = [System.Drawing.Color]::Lime
                $lbAutoCSC.Text   = "CSC     : $(if($sfCSC2){$sfCSC2}else{'NO DETECTADO'})"
                $lbAutoBuild.Text = "Build   : $sfBuild2  |  Boot: $sfBoot2"
                $sfURL2 = if ($sfCSC2) { "https://samfw.com/firmware/$sfModel2/$sfCSC2" } else { "https://samfw.com/firmware/$sfModel2" }
                $lbAutoUrl.Text = "URL     : $sfURL2"
                $script:SamFW_AutoURL = $sfURL2
                $btnAutoOpen.Enabled = $true
                AdbLog "[+] Auto-detecto: $sfModel2 | CSC: $sfCSC2 | Build: $sfBuild2"
                AdbLog "[+] URL: $sfURL2"
            }
        } catch {
            $lbAutoModel.Text = "Error: $_"
            $lbAutoModel.ForeColor = [System.Drawing.Color]::Red
        }
        $btnAutoDetect.Enabled = $true; $btnAutoDetect.Text = "AUTO IDENTIFICAR"
    })

    $btnAutoOpen.Add_Click({
        if ($script:SamFW_AutoURL) {
            try { Start-Process $script:SamFW_AutoURL; AdbLog "[OK] Navegador abierto: $($script:SamFW_AutoURL)" }
            catch { AdbLog "[!] Error: $_" }
        }
    })

    # ---- SECCION B: Busqueda manual por modelo ----
    $pnlManual = New-Object Windows.Forms.Panel
    $pnlManual.Location = New-Object System.Drawing.Point(10,216)
    $pnlManual.Size = New-Object System.Drawing.Size(538,140)
    $pnlManual.BackColor = [System.Drawing.Color]::FromArgb(20,20,32)
    $pnlManual.BorderStyle = "FixedSingle"
    $frmSamFW.Controls.Add($pnlManual)

    $lbManualTitle = New-Object Windows.Forms.Label
    $lbManualTitle.Text = "  MODO 2: Buscar por modelo (sin telefono conectado)"
    $lbManualTitle.Location = New-Object System.Drawing.Point(0,0)
    $lbManualTitle.Size = New-Object System.Drawing.Size(538,26)
    $lbManualTitle.BackColor = [System.Drawing.Color]::FromArgb(80,50,0)
    $lbManualTitle.ForeColor = [System.Drawing.Color]::White
    $lbManualTitle.Font = New-Object System.Drawing.Font("Segoe UI",8.5,[System.Drawing.FontStyle]::Bold)
    $lbManualTitle.TextAlign = "MiddleLeft"
    $pnlManual.Controls.Add($lbManualTitle)

    $lbManModel = New-Object Windows.Forms.Label
    $lbManModel.Text = "Modelo Samsung:"
    $lbManModel.Location = New-Object System.Drawing.Point(14,36)
    $lbManModel.Size = New-Object System.Drawing.Size(110,20)
    $lbManModel.ForeColor = [System.Drawing.Color]::LightGray
    $lbManModel.Font = New-Object System.Drawing.Font("Segoe UI",8)
    $pnlManual.Controls.Add($lbManModel)

    $txtManModel = New-Object Windows.Forms.TextBox
    $txtManModel.Location = New-Object System.Drawing.Point(130,34)
    $txtManModel.Size = New-Object System.Drawing.Size(160,24)
    $txtManModel.BackColor = [System.Drawing.Color]::FromArgb(30,30,45)
    $txtManModel.ForeColor = [System.Drawing.Color]::White
    $txtManModel.BorderStyle = "FixedSingle"
    $txtManModel.Font = New-Object System.Drawing.Font("Consolas",9,[System.Drawing.FontStyle]::Bold)
    $txtManModel.Text = "SM-"
    $pnlManual.Controls.Add($txtManModel)

    $lbManCSC = New-Object Windows.Forms.Label
    $lbManCSC.Text = "CSC (opcional):"
    $lbManCSC.Location = New-Object System.Drawing.Point(14,66)
    $lbManCSC.Size = New-Object System.Drawing.Size(110,20)
    $lbManCSC.ForeColor = [System.Drawing.Color]::LightGray
    $lbManCSC.Font = New-Object System.Drawing.Font("Segoe UI",8)
    $pnlManual.Controls.Add($lbManCSC)

    $txtManCSC = New-Object Windows.Forms.TextBox
    $txtManCSC.Location = New-Object System.Drawing.Point(130,64)
    $txtManCSC.Size = New-Object System.Drawing.Size(80,24)
    $txtManCSC.BackColor = [System.Drawing.Color]::FromArgb(30,30,45)
    $txtManCSC.ForeColor = [System.Drawing.Color]::Cyan
    $txtManCSC.BorderStyle = "FixedSingle"
    $txtManCSC.Font = New-Object System.Drawing.Font("Consolas",9)
    $txtManCSC.Text = ""
    $pnlManual.Controls.Add($txtManCSC)

    $lbManHint = New-Object Windows.Forms.Label
    $lbManHint.Text = "Ej: SM-A546B / CSC: ZTO, OXA, EUX, CHC..."
    $lbManHint.Location = New-Object System.Drawing.Point(14,90)
    $lbManHint.Size = New-Object System.Drawing.Size(510,16)
    $lbManHint.ForeColor = [System.Drawing.Color]::FromArgb(100,100,120)
    $lbManHint.Font = New-Object System.Drawing.Font("Segoe UI",7.5)
    $pnlManual.Controls.Add($lbManHint)

    $btnManOpen = New-Object Windows.Forms.Button
    $btnManOpen.Text = "BUSCAR EN SAMFW"
    $btnManOpen.Location = New-Object System.Drawing.Point(300,34)
    $btnManOpen.Size = New-Object System.Drawing.Size(150,56)
    $btnManOpen.FlatStyle = "Flat"
    $btnManOpen.ForeColor = [System.Drawing.Color]::FromArgb(255,180,0)
    $btnManOpen.FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(255,180,0)
    $btnManOpen.BackColor = [System.Drawing.Color]::FromArgb(35,28,0)
    $btnManOpen.Font = New-Object System.Drawing.Font("Segoe UI",9,[System.Drawing.FontStyle]::Bold)
    $pnlManual.Controls.Add($btnManOpen)

    $btnManOpen.Add_Click({
        $manModel = $txtManModel.Text.Trim().ToUpper()
        $manCSC   = $txtManCSC.Text.Trim().ToUpper()
        if (-not $manModel -or $manModel -eq "SM-") {
            [System.Windows.Forms.MessageBox]::Show("Ingresa un modelo Samsung (ej: SM-A546B)","Modelo requerido","OK","Warning") | Out-Null
            return
        }
        $manURL = if ($manCSC) { "https://samfw.com/firmware/$manModel/$manCSC" } else { "https://samfw.com/firmware/$manModel" }
        AdbLog "[+] Busqueda manual: $manModel | CSC: $(if($manCSC){$manCSC}else{'(todos)'})"
        AdbLog "[+] URL: $manURL"
        try { Start-Process $manURL; AdbLog "[OK] Navegador abierto" }
        catch { AdbLog "[!] Error: $_" }
    })

    # Boton cerrar
    $btnClose = New-Object Windows.Forms.Button
    $btnClose.Text = "CERRAR"
    $btnClose.Location = New-Object System.Drawing.Point(200,366)
    $btnClose.Size = New-Object System.Drawing.Size(160,28)
    $btnClose.FlatStyle = "Flat"
    $btnClose.ForeColor = [System.Drawing.Color]::Gray
    $btnClose.FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(70,70,70)
    $btnClose.BackColor = [System.Drawing.Color]::FromArgb(25,25,35)
    $btnClose.Font = New-Object System.Drawing.Font("Segoe UI",8.5,[System.Drawing.FontStyle]::Bold)
    $btnClose.Add_Click({ $frmSamFW.Close() })
    $frmSamFW.Controls.Add($btnClose)

    AdbLog "[i] Mini interfaz SamFW abierta"
    AdbLog "    Modo 1: conecta el telefono por ADB y usa AUTO IDENTIFICAR"
    AdbLog "    Modo 2: escribe el modelo manualmente para buscar sin telefono"
    AdbLog "    SamFW requiere cuenta gratuita para descargar."

    $frmSamFW.ShowDialog() | Out-Null

    $Global:lblStatus.Text = "  RNX TOOL PRO v2.3  |  SamFW Downloader  |  samfw.com"
    $btn.Enabled = $true; $btn.Text = "SAMFW FIRMWARE"
})

#==========================================================================
# HANDLER: EFS SAMSUNG SIM 2 (btnsA3[0])
# FIX: activa STOP, drain linea-a-linea, restaura boton al terminar
#==========================================================================
$btnsA3[0].Add_Click({
    $btn=$btnsA3[0]; $btn.Enabled=$false; $btn.Text="PROCESANDO..."
    [System.Windows.Forms.Application]::DoEvents()
    try {
        AdbLog ""; AdbLog "[*] === EFS SAMSUNG SIM 2 ==="
        $fd=New-Object System.Windows.Forms.OpenFileDialog
        $fd.Filter="EFS Image (*.img;*.bin;*.tar;*.tar.md5)|*.img;*.bin;*.tar;*.tar.md5|Todos|*.*"
        $fd.Title="Selecciona sec_efs / efs.img"
        if ($fd.ShowDialog() -ne "OK") { AdbLog "[~] Cancelado."; $btn.Enabled=$true; $btn.Text="EFS SAMSUNG SIM 2"; return }
        $efsPath=$fd.FileName
        AdbLog "[+] Archivo: $([System.IO.Path]::GetFileName($efsPath)) ($([math]::Round((Get-Item $efsPath).Length/1KB,2)) KB)"
        $stamp  = Get-Date -Format "dd-MM-yyyy_HH-mm-ss"
        $backDir= [System.IO.Path]::Combine($script:SCRIPT_ROOT,"BACKUPS","EFS_SAMSUNG_SIM2",$stamp)
        [EfsSamsungPatcher]::Cancel = $false
        [EfsSamsungPatcher]::Run($efsPath, $backDir)
        $script:ADB_ACTIVE_PATCHER = [EfsSamsungPatcher]
        $Global:btnAdbStop.Enabled  = $true
        $Global:_efsTimer2 = New-Object System.Windows.Forms.Timer; $Global:_efsTimer2.Interval=350
        $Global:_efsTimer2.Add_Tick({
            AdbDrain ([EfsSamsungPatcher])
            if ([EfsSamsungPatcher]::Done) {
                $Global:_efsTimer2.Stop(); $Global:_efsTimer2.Dispose()
                $script:ADB_ACTIVE_PATCHER  = $null
                $Global:btnAdbStop.Enabled  = $false
                $btn.Enabled=$true; $btn.Text="EFS SAMSUNG SIM 2"
            }
        }); $Global:_efsTimer2.Start()
    } catch { AdbLog "[!] Error: $_"; $btn.Enabled=$true; $btn.Text="EFS SAMSUNG SIM 2" }
})

#==========================================================================
# HANDLER: CAMBIAR SN (btnsA3[1]) - EfsSamsungSnPatcher
# FIX: activa STOP, drain linea-a-linea, restaura boton al terminar
#==========================================================================
$btnsA3[1].Add_Click({
    $btn = $btnsA3[1]; $btn.Enabled = $false; $btn.Text = "PROCESANDO..."
    [System.Windows.Forms.Application]::DoEvents()
    try {
        AdbLog ""; AdbLog "=============================================="
        AdbLog "   CAMBIAR SN - EFS SAMSUNG  |  RNX TOOL PRO"
        AdbLog "   $(Get-Date -Format 'dd/MM/yyyy  HH:mm:ss')"
        AdbLog "=============================================="
        AdbLog ""

        $fd = New-Object System.Windows.Forms.OpenFileDialog
        $fd.Filter = "EFS Samsung (*.img;*.bin;*.tar;*.tar.md5)|*.img;*.bin;*.tar;*.tar.md5|Todos|*.*"
        $fd.Title  = "Selecciona sec_efs / efs.img Samsung"
        if ($fd.ShowDialog() -ne "OK") { AdbLog "[~] Cancelado."; $btn.Enabled=$true; $btn.Text="CAMBIAR SN"; return }

        $efsPath   = $fd.FileName
        $efsFname  = [System.IO.Path]::GetFileName($efsPath)
        $efsSizeMB = [math]::Round((Get-Item $efsPath).Length / 1MB, 2)
        AdbLog "[+] Archivo: $efsFname  ($efsSizeMB MB)"; AdbLog ""

        $btn.Text = "LEYENDO..."; [System.Windows.Forms.Application]::DoEvents()
        $efsBytes = [System.IO.File]::ReadAllBytes($efsPath)

        if (-not [EfsSamsungSnPatcher]::ValidateEFS($efsBytes)) {
            AdbLog "[!] El archivo no contiene 'serialNumber' en formato JSON."
            AdbLog "[!] Asegurate de seleccionar el sec_efs / efs.img correcto."
            $btn.Enabled=$true; $btn.Text="CAMBIAR SN"; return
        }

        $snList   = [EfsSamsungSnPatcher]::FindSerials($efsBytes)
        AdbLog "[+] EFS valido: serialNumber detectado"
        AdbLog "[+] SN encontrados: $($snList.Count)"
        foreach ($sn in $snList) { AdbLog "    - $sn" }
        AdbLog ""
        $snActual = if ($snList.Count -gt 0) { $snList[0] } else { "" }

        # Dialogo
        $frmSN = New-Object System.Windows.Forms.Form
        $frmSN.Text            = "CAMBIAR SN - EFS SAMSUNG  |  RNX TOOL PRO"
        $frmSN.ClientSize      = New-Object System.Drawing.Size(520,310)
        $frmSN.BackColor       = [System.Drawing.Color]::FromArgb(18,18,28)
        $frmSN.FormBorderStyle = "FixedDialog"
        $frmSN.StartPosition   = "CenterScreen"; $frmSN.TopMost = $true

        $lbH2 = New-Object Windows.Forms.Label; $lbH2.Text="  CAMBIAR SERIAL NUMBER (SN) - SAMSUNG EFS"
        $lbH2.Location=New-Object System.Drawing.Point(0,0); $lbH2.Size=New-Object System.Drawing.Size(520,34)
        $lbH2.BackColor=[System.Drawing.Color]::FromArgb(0,160,80); $lbH2.ForeColor=[System.Drawing.Color]::White
        $lbH2.Font=New-Object System.Drawing.Font("Segoe UI",10,[System.Drawing.FontStyle]::Bold); $lbH2.TextAlign="MiddleLeft"; $frmSN.Controls.Add($lbH2)

        $lbF2=New-Object Windows.Forms.Label; $lbF2.Text="Archivo : $efsFname"
        $lbF2.Location=New-Object System.Drawing.Point(14,44); $lbF2.Size=New-Object System.Drawing.Size(492,18)
        $lbF2.ForeColor=[System.Drawing.Color]::FromArgb(140,140,160); $lbF2.Font=New-Object System.Drawing.Font("Consolas",8); $frmSN.Controls.Add($lbF2)

        $lbST=New-Object Windows.Forms.Label; $lbST.Text="SN detectados en el EFS:"
        $lbST.Location=New-Object System.Drawing.Point(14,70); $lbST.Size=New-Object System.Drawing.Size(200,18)
        $lbST.ForeColor=[System.Drawing.Color]::Cyan; $lbST.Font=New-Object System.Drawing.Font("Segoe UI",8.5,[System.Drawing.FontStyle]::Bold); $frmSN.Controls.Add($lbST)

        $lbSL=New-Object Windows.Forms.Label; $lbSL.Text=if($snList.Count-gt 0){($snList -join "  |  ")}else{"(ninguno)"}
        $lbSL.Location=New-Object System.Drawing.Point(14,90); $lbSL.Size=New-Object System.Drawing.Size(492,18)
        $lbSL.ForeColor=[System.Drawing.Color]::Lime; $lbSL.Font=New-Object System.Drawing.Font("Consolas",9,[System.Drawing.FontStyle]::Bold); $frmSN.Controls.Add($lbSL)

        $lbSP=New-Object Windows.Forms.Label; $lbSP.Text="----------------------------------------------------------------------"
        $lbSP.Location=New-Object System.Drawing.Point(14,116); $lbSP.Size=New-Object System.Drawing.Size(492,14)
        $lbSP.ForeColor=[System.Drawing.Color]::FromArgb(50,50,70); $lbSP.Font=New-Object System.Drawing.Font("Segoe UI",7); $frmSN.Controls.Add($lbSP)

        $lbN2=New-Object Windows.Forms.Label; $lbN2.Text="Nuevo SN:"
        $lbN2.Location=New-Object System.Drawing.Point(14,138); $lbN2.Size=New-Object System.Drawing.Size(90,22)
        $lbN2.ForeColor=[System.Drawing.Color]::White; $lbN2.Font=New-Object System.Drawing.Font("Segoe UI",9,[System.Drawing.FontStyle]::Bold); $frmSN.Controls.Add($lbN2)

        $txN2=New-Object Windows.Forms.TextBox; $txN2.Location=New-Object System.Drawing.Point(112,135)
        $txN2.Size=New-Object System.Drawing.Size(220,26); $txN2.MaxLength=20
        $txN2.BackColor=[System.Drawing.Color]::FromArgb(28,28,45); $txN2.ForeColor=[System.Drawing.Color]::Lime
        $txN2.BorderStyle="FixedSingle"; $txN2.Font=New-Object System.Drawing.Font("Consolas",11,[System.Drawing.FontStyle]::Bold)
        $txN2.Text=$snActual; $frmSN.Controls.Add($txN2)

        $lbCC=New-Object Windows.Forms.Label; $lbCC.Text="$($txN2.TextLength)/20"
        $lbCC.Location=New-Object System.Drawing.Point(340,140); $lbCC.Size=New-Object System.Drawing.Size(70,18)
        $lbCC.ForeColor=[System.Drawing.Color]::FromArgb(120,120,140); $lbCC.Font=New-Object System.Drawing.Font("Segoe UI",8.5); $frmSN.Controls.Add($lbCC)
        $txN2.Add_TextChanged({$lbCC.Text="$($txN2.TextLength)/20";$lbCC.ForeColor=if($txN2.TextLength-ge 6){[System.Drawing.Color]::Lime}else{[System.Drawing.Color]::OrangeRed}})

        $lbHI=New-Object Windows.Forms.Label; $lbHI.Text="Min 6 - Max 20 chars alfanumericos  |  SN actual pre-cargado"
        $lbHI.Location=New-Object System.Drawing.Point(14,166); $lbHI.Size=New-Object System.Drawing.Size(492,16)
        $lbHI.ForeColor=[System.Drawing.Color]::FromArgb(80,80,100); $lbHI.Font=New-Object System.Drawing.Font("Segoe UI",7.5); $frmSN.Controls.Add($lbHI)

        $lbOU=New-Object Windows.Forms.Label; $lbOU.Text="Salida : BACKUPS\CAMBIAR_SN\<timestamp>\"
        $lbOU.Location=New-Object System.Drawing.Point(14,186); $lbOU.Size=New-Object System.Drawing.Size(492,16)
        $lbOU.ForeColor=[System.Drawing.Color]::FromArgb(90,90,120); $lbOU.Font=New-Object System.Drawing.Font("Consolas",7.5); $frmSN.Controls.Add($lbOU)

        $script:snOK3=$false
        $bOK=New-Object Windows.Forms.Button; $bOK.Text="APLICAR PATCH"
        $bOK.Location=New-Object System.Drawing.Point(70,232); $bOK.Size=New-Object System.Drawing.Size(160,38)
        $bOK.FlatStyle="Flat"; $bOK.ForeColor=[System.Drawing.Color]::Lime; $bOK.BackColor=[System.Drawing.Color]::FromArgb(10,40,15)
        $bOK.FlatAppearance.BorderColor=[System.Drawing.Color]::Lime; $bOK.Font=New-Object System.Drawing.Font("Segoe UI",9,[System.Drawing.FontStyle]::Bold)
        $bOK.Add_Click({$script:snOK3=$true;$frmSN.Close()}); $frmSN.Controls.Add($bOK)

        $bCN=New-Object Windows.Forms.Button; $bCN.Text="CANCELAR"
        $bCN.Location=New-Object System.Drawing.Point(260,232); $bCN.Size=New-Object System.Drawing.Size(160,38)
        $bCN.FlatStyle="Flat"; $bCN.ForeColor=[System.Drawing.Color]::Gray; $bCN.BackColor=[System.Drawing.Color]::FromArgb(28,28,28)
        $bCN.FlatAppearance.BorderColor=[System.Drawing.Color]::FromArgb(70,70,70); $bCN.Font=New-Object System.Drawing.Font("Segoe UI",9,[System.Drawing.FontStyle]::Bold)
        $bCN.Add_Click({$frmSN.Close()}); $frmSN.Controls.Add($bCN)

        $frmSN.AcceptButton=$bOK; $frmSN.CancelButton=$bCN
        $frmSN.ShowDialog() | Out-Null

        if (-not $script:snOK3) { AdbLog "[~] Cancelado."; $btn.Enabled=$true; $btn.Text="CAMBIAR SN"; return }

        $newSN=$txN2.Text.Trim()
        if ($newSN.Length -lt 6 -or $newSN.Length -gt 20) {
            AdbLog "[!] SN invalido: '$newSN' (debe ser 6-20 chars)."; $btn.Enabled=$true; $btn.Text="CAMBIAR SN"; return
        }

        $btn.Text="PATCHEANDO..."; [System.Windows.Forms.Application]::DoEvents()
        $stamp   = Get-Date -Format "dd-MM-yyyy_HH-mm-ss"
        $backDir = [System.IO.Path]::Combine($script:SCRIPT_ROOT,"BACKUPS","CAMBIAR_SN",$stamp)
        AdbLog "[~] Lanzando EfsSamsungSnPatcher..."
        AdbLog "[+] SN nuevo : $newSN"; AdbLog "[+] Destino  : $backDir"; AdbLog ""

        [EfsSamsungSnPatcher]::Cancel = $false
        [EfsSamsungSnPatcher]::Run($efsPath, $backDir, $newSN)
        $script:ADB_ACTIVE_PATCHER = [EfsSamsungSnPatcher]
        $Global:btnAdbStop.Enabled  = $true

        $Global:_snTimer = New-Object System.Windows.Forms.Timer; $Global:_snTimer.Interval=350
        $Global:_snTimer.Add_Tick({
            AdbDrain ([EfsSamsungSnPatcher])
            if ([EfsSamsungSnPatcher]::Done) {
                $Global:_snTimer.Stop(); $Global:_snTimer.Dispose()
                $script:ADB_ACTIVE_PATCHER = $null
                $Global:btnAdbStop.Enabled = $false
                $btn.Enabled=$true; $btn.Text="CAMBIAR SN"
                if (Test-Path $backDir) {
                    $r=[System.Windows.Forms.MessageBox]::Show("Patch completado.`nCarpeta:`n$backDir`n`nAbrir?","CAMBIAR SN","YesNo","Information")
                    if ($r -eq "Yes") { Start-Process explorer.exe $backDir }
                }
            }
        }); $Global:_snTimer.Start()

    } catch { AdbLog "[!] Error inesperado: $_"; $btn.Enabled=$true; $btn.Text="CAMBIAR SN" }
})


#==========================================================================
# HANDLER: ODIN3 (btnsA3[2])
#==========================================================================
$btnsA3[2].Add_Click({
    $btn=$btnsA3[2]; $btn.Enabled=$false; $btn.Text="BUSCANDO..."
    [System.Windows.Forms.Application]::DoEvents()
    AdbLog ""; AdbLog "=== ODIN3 LAUNCHER ==="
    try {
        $zipPath=Join-Path $script:TOOLS_DIR "Odin3.zip"
        if (-not (Test-Path $zipPath)) {
            AdbLog "[!] No se encontro Odin3.zip en tools\"
            [System.Windows.Forms.MessageBox]::Show("No se encontro Odin3.zip en:`n$($script:TOOLS_DIR)","Odin no encontrado","OK","Warning") | Out-Null
        } else {
            $tempDir=Join-Path $env:TEMP ("Odin_"+[guid]::NewGuid().ToString())
            New-Item -ItemType Directory -Path $tempDir | Out-Null
            Expand-Archive -Path $zipPath -DestinationPath $tempDir -Force
            AdbLog "[+] ZIP extraido"
            $odinExeItem=Get-ChildItem -Path $tempDir -Recurse -Filter "Odin3.exe" | Select-Object -First 1
            if (-not $odinExeItem){$odinExeItem=Get-ChildItem -Path $tempDir -Recurse -Filter "Odin*.exe" | Select-Object -First 1}
            if (-not $odinExeItem){Remove-Item $tempDir -Recurse -Force -EA SilentlyContinue; throw "No se encontro Odin3.exe"}
            $iniPath=Join-Path $odinExeItem.Directory.FullName "Odin3.ini"
            if (-not (Test-Path $iniPath)){Remove-Item $tempDir -Recurse -Force -EA SilentlyContinue; AdbLog "[!] Odin3.ini faltante"}
            else {
                $odinProc=Start-Process -FilePath $odinExeItem.FullName -WorkingDirectory $odinExeItem.Directory.FullName -Verb RunAs -PassThru
                $pid2=if($odinProc){$odinProc.Id}else{0}; AdbLog "[OK] Odin3 abierto$(if($pid2){' (PID: '+$pid2+')'})"
                $null=Start-Job -ScriptBlock {param($p,$d); if($p -gt 0){try{$px=Get-Process -Id $p -EA SilentlyContinue;if($px){$px.WaitForExit(600000)}}catch{}}else{$s=Get-Date;while(((Get-Date)-$s).TotalSeconds -lt 300){Start-Sleep 10;if(-not(Get-Process -Name "Odin*" -EA SilentlyContinue)){break}}}; Start-Sleep 5;try{Remove-Item -Path $d -Recurse -Force -EA SilentlyContinue}catch{}} -ArgumentList $pid2,$tempDir
            }
        }
    } catch { AdbLog "[!] Error: $_" }
    $btn.Enabled=$true; $btn.Text="ODIN3"
})

#==========================================================================
# HANDLER: CAMBIAR CSC (btnsA3[3])
#==========================================================================
$btnsA3[3].Add_Click({
    $btn=$btnsA3[3]; $btn.Enabled=$false
    [System.Windows.Forms.Application]::DoEvents()
    $cscTable=@{"ARO"="Argentina Open";"BTU"="Reino Unido (Unlocked)";"CHL"="Chile";"COO"="Colombia";"DBT"="Alemania (T-Mobile)";"EUR"="Europa (Open)";"HKX"="Hong Kong";"INS"="India";"KOR"="Corea del Sur";"LPP"="Peru (Claro)";"MXO"="Mexico (Open)";"NEE"="Finlandia";"OJV"="Japon (Open)";"PHE"="Filipinas";"PRY"="Paraguay";"ROM"="Rumania";"SER"="Serbia";"SIN"="Singapur";"TCE"="Tailandia";"TUR"="Turquia";"UAE"="Emiratos Arabes";"URO"="Europa Open";"VNZ"="Venezuela";"XAA"="EEUU (Unlocked)";"XAC"="Canada (Open)";"XAR"="Argentina";"XEF"="Francia (Open)";"XEO"="Europa Open";"XID"="Indonesia";"XSE"="Suecia";"ZTO"="Sudafrica"}

    $frmCSC=New-Object System.Windows.Forms.Form; $frmCSC.Text="CAMBIAR CSC - RNX TOOL PRO"
    $frmCSC.ClientSize=New-Object System.Drawing.Size(580,520); $frmCSC.BackColor=[System.Drawing.Color]::FromArgb(18,18,28)
    $frmCSC.FormBorderStyle="FixedDialog"; $frmCSC.StartPosition="CenterScreen"; $frmCSC.TopMost=$true

    $lbH=New-Object Windows.Forms.Label; $lbH.Text=" CAMBIAR CSC (REGION/CARRIER) - SAMSUNG"
    $lbH.Location=New-Object System.Drawing.Point(0,0); $lbH.Size=New-Object System.Drawing.Size(580,36)
    $lbH.BackColor=[System.Drawing.Color]::FromArgb(0,100,200); $lbH.ForeColor=[System.Drawing.Color]::White
    $lbH.Font=New-Object System.Drawing.Font("Segoe UI",10,[System.Drawing.FontStyle]::Bold); $lbH.TextAlign="MiddleLeft"; $frmCSC.Controls.Add($lbH)

    $logCSC=New-Object Windows.Forms.TextBox; $logCSC.Multiline=$true; $logCSC.Location=New-Object System.Drawing.Point(10,42)
    $logCSC.Size=New-Object System.Drawing.Size(560,160); $logCSC.BackColor=[System.Drawing.Color]::FromArgb(10,10,20)
    $logCSC.ForeColor=[System.Drawing.Color]::Cyan; $logCSC.BorderStyle="FixedSingle"; $logCSC.ScrollBars="Vertical"
    $logCSC.Font=New-Object System.Drawing.Font("Consolas",8.5); $logCSC.ReadOnly=$true; $frmCSC.Controls.Add($logCSC)

    function CSCLog($msg){$ts=Get-Date -Format "HH:mm:ss";$logCSC.AppendText("[$ts] $msg`r`n");$logCSC.SelectionStart=$logCSC.TextLength;$logCSC.ScrollToCaret();[System.Windows.Forms.Application]::DoEvents()}

    $lbAct=New-Object Windows.Forms.Label; $lbAct.Text="CSC actual: (no detectado)"
    $lbAct.Location=New-Object System.Drawing.Point(10,210); $lbAct.Size=New-Object System.Drawing.Size(560,20)
    $lbAct.ForeColor=[System.Drawing.Color]::Cyan; $lbAct.Font=New-Object System.Drawing.Font("Consolas",9,[System.Drawing.FontStyle]::Bold); $frmCSC.Controls.Add($lbAct)

    $lbNew2=New-Object Windows.Forms.Label; $lbNew2.Text="Nuevo CSC (3 chars):"
    $lbNew2.Location=New-Object System.Drawing.Point(10,238); $lbNew2.Size=New-Object System.Drawing.Size(170,20)
    $lbNew2.ForeColor=[System.Drawing.Color]::White; $lbNew2.Font=New-Object System.Drawing.Font("Segoe UI",9,[System.Drawing.FontStyle]::Bold); $frmCSC.Controls.Add($lbNew2)

    $txCSC=New-Object Windows.Forms.TextBox; $txCSC.Location=New-Object System.Drawing.Point(185,235)
    $txCSC.Size=New-Object System.Drawing.Size(80,26); $txCSC.MaxLength=3
    $txCSC.BackColor=[System.Drawing.Color]::FromArgb(30,30,45); $txCSC.ForeColor=[System.Drawing.Color]::Cyan
    $txCSC.BorderStyle="FixedSingle"; $txCSC.Font=New-Object System.Drawing.Font("Consolas",12,[System.Drawing.FontStyle]::Bold); $txCSC.CharacterCasing="Upper"; $frmCSC.Controls.Add($txCSC)

    $lbDesc=New-Object Windows.Forms.Label; $lbDesc.Text="(descripcion)"
    $lbDesc.Location=New-Object System.Drawing.Point(275,238); $lbDesc.Size=New-Object System.Drawing.Size(300,20)
    $lbDesc.ForeColor=[System.Drawing.Color]::FromArgb(150,200,255); $lbDesc.Font=New-Object System.Drawing.Font("Segoe UI",8.5); $frmCSC.Controls.Add($lbDesc)
    $txCSC.Add_TextChanged({$c=$txCSC.Text.ToUpper().Trim();if($cscTable.ContainsKey($c)){$lbDesc.Text=$cscTable[$c];$lbDesc.ForeColor=[System.Drawing.Color]::Lime}else{$lbDesc.Text=if($c.Length -eq 3){"CSC desconocido"}else{"Ingresa 3 caracteres"};$lbDesc.ForeColor=[System.Drawing.Color]::FromArgb(150,150,150)}})

    $lbCmb=New-Object Windows.Forms.Label; $lbCmb.Text="CSC comunes:"
    $lbCmb.Location=New-Object System.Drawing.Point(10,266); $lbCmb.Size=New-Object System.Drawing.Size(110,18)
    $lbCmb.ForeColor=[System.Drawing.Color]::FromArgb(150,150,170); $lbCmb.Font=New-Object System.Drawing.Font("Segoe UI",8); $frmCSC.Controls.Add($lbCmb)

    $cbCSC=New-Object Windows.Forms.ComboBox; $cbCSC.Location=New-Object System.Drawing.Point(125,263); $cbCSC.Size=New-Object System.Drawing.Size(440,22); $cbCSC.DropDownStyle="DropDownList"
    $cbCSC.BackColor=[System.Drawing.Color]::FromArgb(30,30,45); $cbCSC.ForeColor=[System.Drawing.Color]::White; $cbCSC.Font=New-Object System.Drawing.Font("Segoe UI",8.5)
    $cbCSC.Items.Add("-- Selecciona CSC conocido --") | Out-Null
    foreach($k in ($cscTable.Keys | Sort-Object)){$cbCSC.Items.Add("$k - $($cscTable[$k])") | Out-Null}
    $cbCSC.SelectedIndex=0; $frmCSC.Controls.Add($cbCSC)
    $cbCSC.Add_SelectedIndexChanged({if($cbCSC.SelectedIndex -gt 0){$txCSC.Text=$cbCSC.SelectedItem.ToString().Substring(0,3).Trim()}})

    $cscLocations=@("/efs/imei/mps_code.dat","/efs/carrier/HiddenMenu","/efs/FactoryApp/factorydata","/system/csc/sales_code.dat","/omc/sales_code.dat")
    $script:cscAdbDetected=""

    $btnAdbCSC=New-Object Windows.Forms.Button; $btnAdbCSC.Text="FLUJO 1 - VIA ADB (ROOT)"
    $btnAdbCSC.Location=New-Object System.Drawing.Point(10,298); $btnAdbCSC.Size=New-Object System.Drawing.Size(270,44)
    $btnAdbCSC.FlatStyle="Flat"; $btnAdbCSC.ForeColor=[System.Drawing.Color]::Cyan
    $btnAdbCSC.FlatAppearance.BorderColor=[System.Drawing.Color]::Cyan; $btnAdbCSC.BackColor=[System.Drawing.Color]::FromArgb(10,35,45)
    $btnAdbCSC.Font=New-Object System.Drawing.Font("Segoe UI",8,[System.Drawing.FontStyle]::Bold); $frmCSC.Controls.Add($btnAdbCSC)

    $btnEfsCSC=New-Object Windows.Forms.Button; $btnEfsCSC.Text="FLUJO 2 - VIA ARCHIVO sec_efs"
    $btnEfsCSC.Location=New-Object System.Drawing.Point(300,298); $btnEfsCSC.Size=New-Object System.Drawing.Size(270,44)
    $btnEfsCSC.FlatStyle="Flat"; $btnEfsCSC.ForeColor=[System.Drawing.Color]::FromArgb(255,160,0)
    $btnEfsCSC.FlatAppearance.BorderColor=[System.Drawing.Color]::FromArgb(255,160,0); $btnEfsCSC.BackColor=[System.Drawing.Color]::FromArgb(45,30,5)
    $btnEfsCSC.Font=New-Object System.Drawing.Font("Segoe UI",8,[System.Drawing.FontStyle]::Bold); $frmCSC.Controls.Add($btnEfsCSC)

    $lbInfoCSC=New-Object Windows.Forms.Label; $lbInfoCSC.Text="Flujo 1: ROOT via ADB | Flujo 2: editar archivo sec_efs offline | Factory reset recomendado tras cambio"
    $lbInfoCSC.Location=New-Object System.Drawing.Point(10,350); $lbInfoCSC.Size=New-Object System.Drawing.Size(560,16)
    $lbInfoCSC.ForeColor=[System.Drawing.Color]::FromArgb(100,100,120); $lbInfoCSC.Font=New-Object System.Drawing.Font("Segoe UI",7.5); $frmCSC.Controls.Add($lbInfoCSC)

    $btnAdbCSC.Add_Click({
        $logCSC.Clear(); CSCLog "[*] === FLUJO 1: CAMBIAR CSC VIA ADB ==="
        if(-not(Check-ADB)){CSCLog "[!] Sin ADB.";return}
        $rc=(& adb shell "su -c id" 2>$null); if($rc -notmatch "uid=0"){CSCLog "[!] Sin ROOT. Usa Flujo 2.";return}
        CSCLog "[+] ROOT OK"; $cscCurrent=""
        foreach($prop in @("ro.csc.country.code","ro.product.csc","ro.csc.sales_code")){
            $v=(& adb shell "getprop $prop" 2>$null).Trim()
            if($v -and $v.Length -eq 3){$cscCurrent=$v;CSCLog " [+] $prop = $v";break}elseif($v){CSCLog " [-] $prop = $v"}
        }
        CSCLog "[~] Escaneando ubicaciones CSC..."
        foreach($loc in $cscLocations){$val=(& adb shell "su -c 'cat $loc 2>/dev/null'" 2>$null);$val=("$val").Trim();if($val -and $val.Length -gt 0 -and $val.Length -le 20){CSCLog " [+] $loc = $val"}else{CSCLog " [-] $loc = (vacio)"}}
        if($cscCurrent){$script:cscAdbDetected=$cscCurrent;$desc=if($cscTable[$cscCurrent]){"($($cscTable[$cscCurrent]))"}else{""};$lbAct.Text="CSC: $cscCurrent $desc";$txCSC.Text=$cscCurrent;CSCLog "[+] CSC detectado: $cscCurrent $desc"}
        $stamp=Get-Date -Format "dd-MM-yyyy_HH-mm-ss"; $bDir=Join-Path $script:SCRIPT_ROOT "BACKUPS\CAMBIAR_CSC\$stamp"
        New-Item $bDir -ItemType Directory -Force | Out-Null
        & adb shell "su -c 'cp -r /efs $([char]34)/data/local/tmp/efs_csc_bkp$([char]34) 2>/dev/null'" 2>$null | Out-Null
        & adb pull "/data/local/tmp/efs_csc_bkp" $bDir 2>$null | Out-Null; CSCLog "[+] Backup: $bDir"
        $btnAplC=New-Object Windows.Forms.Button; $btnAplC.Text="APLICAR NUEVO CSC"
        $btnAplC.Location=New-Object System.Drawing.Point(10,450); $btnAplC.Size=New-Object System.Drawing.Size(560,44)
        $btnAplC.FlatStyle="Flat"; $btnAplC.ForeColor=[System.Drawing.Color]::Lime
        $btnAplC.FlatAppearance.BorderColor=[System.Drawing.Color]::Lime; $btnAplC.BackColor=[System.Drawing.Color]::FromArgb(10,40,15)
        $btnAplC.Font=New-Object System.Drawing.Font("Segoe UI",9,[System.Drawing.FontStyle]::Bold); $frmCSC.Controls.Add($btnAplC); $frmCSC.ClientSize=New-Object System.Drawing.Size(580,506)
        $btnAplC.Add_Click({
            $nCSC=$txCSC.Text.ToUpper().Trim(); if($nCSC.Length -ne 3){CSCLog "[!] CSC debe ser 3 chars.";return}
            CSCLog "[~] Aplicando CSC: $nCSC"; $ok=0
            foreach($loc in @("/efs/imei/mps_code.dat","/efs/carrier/HiddenMenu")){$res=(& adb shell "su -c 'echo -n $nCSC > $loc 2>/dev/null && echo OK'" 2>$null);if("$res".Trim() -eq "OK"){CSCLog " [+] $loc";$ok++}}
            & adb shell "su -c 'setprop ro.csc.sales_code $nCSC'" 2>$null | Out-Null; & adb shell "su -c 'setprop ro.product.csc $nCSC'" 2>$null | Out-Null
            if($ok -gt 0){CSCLog "[OK] CSC aplicado en $ok ubicaciones";CSCLog "[~] Realiza factory reset para efecto completo";$lbAct.Text="CSC: $nCSC (aplicado)"}else{CSCLog "[!] No se pudo escribir."}
        })
    })

    $btnEfsCSC.Add_Click({
        $logCSC.Clear(); CSCLog "[*] === FLUJO 2: ARCHIVO sec_efs CSC ==="
        $fd=New-Object System.Windows.Forms.OpenFileDialog; $fd.Filter="EFS / CSC Files (*.img;*.bin;*.tar;*.dat;*.xml;*.mbn)|*.img;*.bin;*.tar;*.dat;*.xml;*.mbn|Todos|*.*"
        if($fd.ShowDialog() -ne "OK"){CSCLog "[~] Cancelado.";return}
        $script:cscEfsPath=$fd.FileName; $fn=[System.IO.Path]::GetFileName($script:cscEfsPath)
        CSCLog "[+] Archivo: $fn ($([math]::Round((Get-Item $script:cscEfsPath).Length/1KB,2)) KB)"
        $bytes=[System.IO.File]::ReadAllBytes($script:cscEfsPath); $ascii=[System.Text.Encoding]::ASCII.GetString($bytes); $detC=""
        foreach($pat in @("mps_code[=\s:]+([A-Z]{3})","sales_code[=\s:]+([A-Z]{3})","CSC[=\s:]+([A-Z]{3})")){if($ascii -match $pat -and $Matches[1].Length -eq 3){$detC=$Matches[1];CSCLog " [+] CSC (patron): $detC";break}}
        if(-not $detC -and $bytes.Length -le 10){$raw=$ascii.Trim();if($raw -match "^[A-Z]{3}$"){$detC=$raw;CSCLog " [+] CSC directo: $detC"}}
        if(-not $detC){CSCLog "[~] Busqueda heuristica...";$m2=[regex]::Matches($ascii,"[A-Z]{3}");$cands2=$m2|ForEach-Object{$_.Value}|Group-Object|Sort-Object Count -Descending|Where-Object{$cscTable.ContainsKey($_.Name)}|Select-Object -First 3;foreach($g in $cands2){CSCLog " [?] Candidato: $($g.Name) - $($cscTable[$g.Name])"};if($cands2){$detC=$cands2[0].Name}}
        if($detC){$script:cscAdbDetected=$detC;$desc2=if($cscTable[$detC]){"($($cscTable[$detC]))"}else{""};$lbAct.Text="CSC en archivo: $detC $desc2";$txCSC.Text=$detC;CSCLog "[+] CSC: $detC $desc2"}else{CSCLog "[~] No detectado. Ingresa manualmente."}
        $btnGC=New-Object Windows.Forms.Button; $btnGC.Text="GENERAR ARCHIVO PATCHEADO"
        $btnGC.Location=New-Object System.Drawing.Point(10,450); $btnGC.Size=New-Object System.Drawing.Size(560,44)
        $btnGC.FlatStyle="Flat"; $btnGC.ForeColor=[System.Drawing.Color]::FromArgb(255,180,0)
        $btnGC.FlatAppearance.BorderColor=[System.Drawing.Color]::FromArgb(255,180,0); $btnGC.BackColor=[System.Drawing.Color]::FromArgb(45,35,0)
        $btnGC.Font=New-Object System.Drawing.Font("Segoe UI",9,[System.Drawing.FontStyle]::Bold); $frmCSC.Controls.Add($btnGC); $frmCSC.ClientSize=New-Object System.Drawing.Size(580,506)
        $btnGC.Add_Click({
            $nCSC=$txCSC.Text.ToUpper().Trim(); if($nCSC.Length -ne 3){CSCLog "[!] CSC debe ser 3 chars.";return}
            $stamp=Get-Date -Format "dd-MM-yyyy_HH-mm-ss"; $bDir=Join-Path $script:SCRIPT_ROOT "BACKUPS\CAMBIAR_CSC_EFS\$stamp"
            New-Item $bDir -ItemType Directory -Force | Out-Null
            $origName=[System.IO.Path]::GetFileName($script:cscEfsPath)
            Copy-Item $script:cscEfsPath (Join-Path $bDir "ORIGINAL_$origName") -Force; CSCLog "[+] Backup original guardado"
            $bytes2=[System.IO.File]::ReadAllBytes($script:cscEfsPath); $oldCSC=$script:cscAdbDetected; $pc2=0
            if($oldCSC -and $oldCSC.Length -eq 3){
                $oB=[System.Text.Encoding]::ASCII.GetBytes($oldCSC); $nB=[System.Text.Encoding]::ASCII.GetBytes($nCSC); $i=0
                while($i -le $bytes2.Length-3){if($bytes2[$i] -eq $oB[0] -and $bytes2[$i+1] -eq $oB[1] -and $bytes2[$i+2] -eq $oB[2]){$bytes2[$i]=$nB[0];$bytes2[$i+1]=$nB[1];$bytes2[$i+2]=$nB[2];$pc2++;CSCLog " [+] Offset 0x{0:X}" -f $i;$i+=3}else{$i++}}
            }else{$bytes2=[System.Text.Encoding]::ASCII.GetBytes($nCSC);$pc2=1;CSCLog "[~] Archivo simple: reescribiendo con CSC nuevo"}
            $pf=Join-Path $bDir "PATCHED_CSC_${nCSC}_${origName}"; [System.IO.File]::WriteAllBytes($pf,$bytes2)
            $d3=if($cscTable[$nCSC]){"($($cscTable[$nCSC]))"}else{""}; CSCLog "[OK] Generado: $([System.IO.Path]::GetFileName($pf)) | CSC: $nCSC $d3 | $pc2 reemplazos"
            $ab=[System.Windows.Forms.MessageBox]::Show("CSC: $nCSC $d3`n`nAbrir carpeta?","LISTO","YesNo","Information"); if($ab -eq "Yes"){Start-Process explorer.exe $bDir}
        })
    })

    $frmCSC.Add_FormClosed({$btn.Enabled=$true;$btn.Text="CAMBIAR CSC"}); $frmCSC.ShowDialog() | Out-Null
})

# FIX LOGO SAMSUNG - Galeria interactiva de logos extraidos de up_param
# Flujo:
#   1. Verificar ADB + root
#   2. Extraer particion up_param del dispositivo via dd
#   3. Parsear JPEGs embebidos y mostrar galeria con checkboxes
#   4. Usuario elige cual es el logo Samsung original (verde)
#      y cuales quiere reemplazar (rojo)
#   5. Clonar el logo original sobre los destinos en el binario
#   6. Pushear el binario modificado y flashear via dd + root
#   + Backup automatico antes de cualquier escritura
#==========================================================================
$btnsA2[2].Add_Click({
    $btn = $btnsA2[2]

    # -- Estado de sesion: hashtable MUTABLE accesible desde event handlers anidados --
    # (Los scriptblocks Add_Click/Add_CheckedChanged tienen su propio scope y NO pueden
    #  modificar variables simples del scope padre. Un hashtable si es mutable por referencia.)
    $fl = @{
        sourceID      = $null
        selectedTargets = [System.Collections.Generic.List[string]]::new()
        binPath       = $null
        fixedPath     = $null
        dumpDir       = $null
        panels        = [System.Collections.Generic.List[object]]::new()
    }

    $Global:logAdb.Clear()
    AdbLog "=============================================="
    AdbLog "   FIX LOGO SAMSUNG  -  RNX TOOL PRO"
    AdbLog "   $(Get-Date -Format 'dd/MM/yyyy  HH:mm:ss')"
    AdbLog "=============================================="
    AdbLog ""

    # --- VERIFICAR ADB + ROOT ---
    $adbOut = (& adb devices 2>$null) -join ""
    if ($adbOut -notmatch "`tdevice") {
        AdbLog "[!] No hay dispositivo ADB conectado."
        AdbLog "    Conecta el equipo con Depuracion USB habilitada."
        return
    }
    $model  = (& adb shell getprop ro.product.model  2>$null).Trim()
    $serial = (& adb get-serialno 2>$null).Trim()
    AdbLog "[+] Dispositivo : $model  ($serial)"

    AdbLog "[~] Verificando root..."
    $rootCheck = (& adb shell "su -c id" 2>$null) -join ""
    if ($rootCheck -notmatch "uid=0") {
        AdbLog "[!] ROOT no detectado. Fix Logo requiere acceso root."
        AdbLog "    Instala Magisk y otorga permisos root al proceso ADB."
        return
    }
    AdbLog "[+] Root: OK"
    AdbLog ""

    # --- ADVERTENCIA ANTES DE PROCEDER ---
    $warn = [System.Windows.Forms.MessageBox]::Show(
        "FIX LOGO SAMSUNG - Advertencia`n`n" +
        "Esta operacion modifica directamente la particion up_param`n" +
        "del almacenamiento interno del dispositivo.`n`n" +
        "Se creara un backup automatico antes de cualquier escritura.`n`n" +
        "REQUISITOS:`n" +
        "  - Root (Magisk) activo`n" +
        "  - Dispositivo Samsung con particion up_param`n" +
        "  - Bateria >= 30%`n`n" +
        "Continuar?",
        "FIX LOGO SAMSUNG",
        [System.Windows.Forms.MessageBoxButtons]::YesNo,
        [System.Windows.Forms.MessageBoxIcon]::Warning)
    if ($warn -ne "Yes") { AdbLog "[~] Cancelado por el usuario."; return }

    $btn.Enabled = $false; $btn.Text = "EXTRAYENDO..."
    [System.Windows.Forms.Application]::DoEvents()

    # --- PREPARAR CARPETAS ---
    $stamp      = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
    $workDir    = [System.IO.Path]::Combine($script:SCRIPT_ROOT, "BACKUPS", "FIX_LOGO", $stamp)
    $fl.dumpDir   = [System.IO.Path]::Combine($workDir, "img_dump")
    New-Item $workDir        -ItemType Directory -Force | Out-Null
    New-Item $fl.dumpDir     -ItemType Directory -Force | Out-Null

    $fl.binPath   = [System.IO.Path]::Combine($workDir, "up_param_backup.bin")
    $fl.fixedPath = [System.IO.Path]::Combine($workDir, "up_param_fixed.bin")

    # --- PASO 1: EXTRAER up_param via dd + adb pull ---
    AdbLog "[1] Extrayendo particion up_param del dispositivo..."
    AdbLog "[~] Buscando ruta de la particion..."

    # Buscar la particion (puede llamarse up_param o logo segun modelo)
    $partPath = ""
    foreach ($pname in @("up_param","UP_PARAM","logo","LOGO")) {
        $found = (& adb shell "su -c 'ls /dev/block/by-name/$pname 2>/dev/null'" 2>$null) -join ""
        if ($found -imatch $pname) { $partPath = "/dev/block/by-name/$pname"; break }
    }
    if (-not $partPath) {
        # Fallback: buscar via find
        $found2 = (& adb shell "su -c 'find /dev/block/platform -name up_param 2>/dev/null || find /dev/block/platform -name logo 2>/dev/null'" 2>$null) -join ""
        if ($found2.Trim()) { $partPath = $found2.Trim().Split("`n")[0].Trim() }
    }
    if (-not $partPath) {
        AdbLog "[!] No se encontro la particion up_param/logo."
        AdbLog "    Este modelo puede no tener logo editable, o requiere un nombre diferente."
        $btn.Enabled = $true; $btn.Text = "FIX LOGO SAMSUNG"; return
    }
    AdbLog "[+] Particion : $partPath"

    AdbLog "[~] Extrayendo (dd)... puede tardar 10-30 segundos..."
    [System.Windows.Forms.Application]::DoEvents()
    & adb shell "su -c 'dd if=$partPath of=/sdcard/rnx_up_param.bin bs=4096 2>/dev/null'" 2>$null | Out-Null

    AdbLog "[~] Descargando al PC (adb pull)..."
    & adb pull /sdcard/rnx_up_param.bin $fl.binPath 2>$null | Out-Null
    & adb shell "su -c 'rm -f /sdcard/rnx_up_param.bin'" 2>$null | Out-Null

    if (-not (Test-Path $fl.binPath) -or (Get-Item $fl.binPath).Length -lt 1024) {
        AdbLog "[!] Error: no se pudo descargar up_param o el archivo esta vacio."
        AdbLog "    Verifica que el dispositivo tenga la particion accesible con root."
        $btn.Enabled = $true; $btn.Text = "FIX LOGO SAMSUNG"; return
    }
    $binSz = [math]::Round((Get-Item $fl.binPath).Length / 1KB, 1)
    AdbLog "[+] Backup guardado: $($fl.binPath) ($binSz KB)"
    AdbLog ""

    # --- PASO 2: PARSEAR JPEGs EMBEBIDOS ---
    AdbLog "[2] Parseando logos JPEG embebidos..."
    $bin = [System.IO.File]::ReadAllBytes($fl.binPath)
    $jpegCount = 0
    $jpegFiles = @()

    for ($i = 0; $i -lt ($bin.Length - 3); $i++) {
        if ($bin[$i] -eq 0xFF -and $bin[$i+1] -eq 0xD8 -and $bin[$i+2] -eq 0xFF) {
            $jpegStart = $i
            $jpegEnd   = $bin.Length
            for ($j = $i + 2; $j -lt ($bin.Length - 1); $j++) {
                if ($bin[$j] -eq 0xFF -and $bin[$j+1] -eq 0xD9) { $jpegEnd = $j + 2; break }
            }
            $jpegCount++
            $chunk = New-Object byte[] ($jpegEnd - $jpegStart)
            [Array]::Copy($bin, $jpegStart, $chunk, 0, ($jpegEnd - $jpegStart))
            $outJpeg = [System.IO.Path]::Combine($($fl.dumpDir), "img_${jpegCount}.jpg")
            [System.IO.File]::WriteAllBytes($outJpeg, $chunk)
            $jpegFiles += [PSCustomObject]@{ Id=$jpegCount; Path=$outJpeg; Start=$jpegStart; End=$jpegEnd; Size=($jpegEnd-$jpegStart) }
            $i = $jpegEnd - 1  # saltar al siguiente
        }
    }

    AdbLog "[+] Logos encontrados: $jpegCount"
    AdbLog ""

    if ($jpegCount -eq 0) {
        AdbLog "[!] No se encontraron imagenes JPEG en up_param."
        AdbLog "    El archivo puede estar en formato diferente o estar vacio."
        $btn.Enabled = $true; $btn.Text = "FIX LOGO SAMSUNG"; return
    }

    $btn.Text = "GALERIA ABIERTA"
    [System.Windows.Forms.Application]::DoEvents()

    # ===================================================================
    # GALERIA INTERACTIVA - ventana modal estilo RNX
    # ===================================================================
    $pop = New-Object Windows.Forms.Form
    $pop.Text            = "RNX TOOL PRO  -  FIX LOGO SAMSUNG  -  GALERIA DE LOGOS"
    $pop.ClientSize      = New-Object System.Drawing.Size(920, 700)
    $pop.BackColor       = [System.Drawing.Color]::FromArgb(18, 18, 18)
    $pop.FormBorderStyle = "FixedDialog"
    $pop.StartPosition   = "CenterScreen"
    $pop.MaximizeBox     = $false
    $pop.TopMost         = $true

    # -- Barra de instrucciones superior --
    $pnlInstr = New-Object Windows.Forms.Panel
    $pnlInstr.Location  = New-Object System.Drawing.Point(0, 0)
    $pnlInstr.Size      = New-Object System.Drawing.Size(920, 72)
    $pnlInstr.BackColor = [System.Drawing.Color]::FromArgb(28, 28, 28)
    $pop.Controls.Add($pnlInstr)

    # Linea decorativa superior
    $lineTop = New-Object Windows.Forms.Panel
    $lineTop.Location  = New-Object System.Drawing.Point(0, 0)
    $lineTop.Size      = New-Object System.Drawing.Size(920, 2)
    $lineTop.BackColor = [System.Drawing.Color]::FromArgb(0, 188, 212)
    $pnlInstr.Controls.Add($lineTop)

    $lblPaso1 = New-Object Windows.Forms.Label
    $lblPaso1.Text      = "  PASO 1  ->  Haz clic sobre la imagen del Logo Samsung original (se pondra VERDE)"
    $lblPaso1.Location  = New-Object System.Drawing.Point(0, 8)
    $lblPaso1.Size      = New-Object System.Drawing.Size(920, 26)
    $lblPaso1.ForeColor = [System.Drawing.Color]::FromArgb(0, 230, 120)
    $lblPaso1.Font      = New-Object System.Drawing.Font("Segoe UI", 9.5, [System.Drawing.FontStyle]::Bold)
    $pnlInstr.Controls.Add($lblPaso1)

    $lblPaso2 = New-Object Windows.Forms.Label
    $lblPaso2.Text      = "  PASO 2  ->  Marca el checkbox de los logos que quieres REEMPLAZAR (se pondran ROJO)"
    $lblPaso2.Location  = New-Object System.Drawing.Point(0, 38)
    $lblPaso2.Size      = New-Object System.Drawing.Size(920, 26)
    $lblPaso2.ForeColor = [System.Drawing.Color]::FromArgb(255, 80, 80)
    $lblPaso2.Font      = New-Object System.Drawing.Font("Segoe UI", 9.5, [System.Drawing.FontStyle]::Bold)
    $pnlInstr.Controls.Add($lblPaso2)

    # Linea decorativa inferior del header
    $lineHdr = New-Object Windows.Forms.Panel
    $lineHdr.Location  = New-Object System.Drawing.Point(0, 70)
    $lineHdr.Size      = New-Object System.Drawing.Size(920, 2)
    $lineHdr.BackColor = [System.Drawing.Color]::FromArgb(50, 50, 50)
    $pnlInstr.Controls.Add($lineHdr)

    # -- FlowLayoutPanel con scroll para las tarjetas --
    $flGallery = New-Object Windows.Forms.FlowLayoutPanel
    $flGallery.Location   = New-Object System.Drawing.Point(0, 72)
    $flGallery.Size       = New-Object System.Drawing.Size(920, 560)
    $flGallery.AutoScroll = $true
    $flGallery.BackColor  = [System.Drawing.Color]::FromArgb(22, 22, 22)
    $flGallery.Padding    = New-Object Windows.Forms.Padding(12)
    $flGallery.WrapContents = $true
    $pop.Controls.Add($flGallery)

    # -- Barra inferior: contador + boton confirmar --
    $pnlBottom = New-Object Windows.Forms.Panel
    $pnlBottom.Location  = New-Object System.Drawing.Point(0, 632)
    $pnlBottom.Size      = New-Object System.Drawing.Size(920, 68)
    $pnlBottom.BackColor = [System.Drawing.Color]::FromArgb(28, 28, 28)
    $pop.Controls.Add($pnlBottom)

    $lineBot = New-Object Windows.Forms.Panel
    $lineBot.Location  = New-Object System.Drawing.Point(0, 0)
    $lineBot.Size      = New-Object System.Drawing.Size(920, 1)
    $lineBot.BackColor = [System.Drawing.Color]::FromArgb(50, 50, 50)
    $pnlBottom.Controls.Add($lineBot)

    $lblStatus = New-Object Windows.Forms.Label
    $lblStatus.Text      = "Sin seleccion  |  $jpegCount logos encontrados"
    $lblStatus.Location  = New-Object System.Drawing.Point(14, 10)
    $lblStatus.Size      = New-Object System.Drawing.Size(480, 50)
    $lblStatus.ForeColor = [System.Drawing.Color]::FromArgb(140, 140, 140)
    $lblStatus.Font      = New-Object System.Drawing.Font("Segoe UI", 8.5)
    $pnlBottom.Controls.Add($lblStatus)

    $btnConfirm = New-Object Windows.Forms.Button
    $btnConfirm.Text     = "CONFIRMAR SELECCION Y APLICAR"
    $btnConfirm.Location = New-Object System.Drawing.Point(560, 12)
    $btnConfirm.Size     = New-Object System.Drawing.Size(344, 44)
    $btnConfirm.FlatStyle = "Flat"
    $btnConfirm.BackColor = [System.Drawing.Color]::FromArgb(20, 20, 20)
    $btnConfirm.ForeColor = [System.Drawing.Color]::FromArgb(100, 100, 100)
    $btnConfirm.FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(60, 60, 60)
    $btnConfirm.Font     = New-Object System.Drawing.Font("Segoe UI", 9.5, [System.Drawing.FontStyle]::Bold)
    $btnConfirm.Enabled  = $false
    $pnlBottom.Controls.Add($btnConfirm)

    # -- Funcion de actualizacion del estado y boton confirmar --
    $updateStatus = {
        $srcOk  = ($fl.sourceID -ne $null)
        $dstCnt = $fl.selectedTargets.Count
        if ($srcOk -and $dstCnt -gt 0) {
            $lblStatus.Text      = "Logo origen: ID $($fl.sourceID)  |  Destinos a reemplazar: $dstCnt"
            $lblStatus.ForeColor = [System.Drawing.Color]::FromArgb(0, 220, 100)
            $btnConfirm.Enabled  = $true
            $btnConfirm.BackColor = [System.Drawing.Color]::FromArgb(10, 100, 10)
            $btnConfirm.ForeColor = [System.Drawing.Color]::White
            $btnConfirm.FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(0, 200, 80)
        } elseif ($srcOk) {
            $lblStatus.Text      = "Logo origen: ID $($fl.sourceID)  |  Selecciona logos a reemplazar (PASO 2)"
            $lblStatus.ForeColor = [System.Drawing.Color]::FromArgb(0, 188, 212)
            $btnConfirm.Enabled  = $false
            $btnConfirm.BackColor = [System.Drawing.Color]::FromArgb(20, 20, 20)
            $btnConfirm.ForeColor = [System.Drawing.Color]::FromArgb(100, 100, 100)
            $btnConfirm.FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(60, 60, 60)
        } else {
            $lblStatus.Text      = "Sin seleccion  |  $jpegCount logos encontrados  -  Haz clic en el logo original (PASO 1)"
            $lblStatus.ForeColor = [System.Drawing.Color]::FromArgb(140, 140, 140)
            $btnConfirm.Enabled  = $false
        }
    }

    # -- Crear tarjeta por cada JPEG --
    $fl.panels = [System.Collections.Generic.List[object]]::new()
    foreach ($jpeg in $jpegFiles) {
        $jId = $jpeg.Id

        try {
            $jBytes = [System.IO.File]::ReadAllBytes($jpeg.Path)
            $jMs    = New-Object System.IO.MemoryStream(,$jBytes)
            $jImg   = [System.Drawing.Image]::FromStream($jMs)

            # Tarjeta contenedor
            $card = New-Object Windows.Forms.Panel
            $card.Size        = New-Object System.Drawing.Size(190, 248)
            $card.Tag         = $jId
            $card.BackColor   = [System.Drawing.Color]::FromArgb(32, 32, 32)
            $card.BorderStyle = "FixedSingle"
            $card.Margin      = New-Object Windows.Forms.Padding(8)
            $card.Cursor      = "Default"

            # Etiqueta del numero de imagen
            $lblId = New-Object Windows.Forms.Label
            $lblId.Text      = "LOGO  #$jId"
            $lblId.Location  = New-Object System.Drawing.Point(0, 4)
            $lblId.Size      = New-Object System.Drawing.Size(188, 18)
            $lblId.ForeColor = [System.Drawing.Color]::FromArgb(100, 100, 100)
            $lblId.Font      = New-Object System.Drawing.Font("Segoe UI", 7.5, [System.Drawing.FontStyle]::Bold)
            $lblId.TextAlign = "MiddleCenter"
            $card.Controls.Add($lblId)

            # Imagen
            $pb = New-Object Windows.Forms.PictureBox
            $pb.Size     = New-Object System.Drawing.Size(170, 168)
            $pb.Location = New-Object System.Drawing.Point(10, 24)
            $pb.SizeMode = [System.Windows.Forms.PictureBoxSizeMode]::Zoom
            $pb.Image    = $jImg
            $pb.BackColor = [System.Drawing.Color]::FromArgb(12, 12, 12)
            $pb.Cursor   = [System.Windows.Forms.Cursors]::Hand
            $pb.Tag      = $jId
            $card.Controls.Add($pb)

            # Separador entre imagen y checkbox
            $sep = New-Object Windows.Forms.Panel
            $sep.Location  = New-Object System.Drawing.Point(10, 196)
            $sep.Size      = New-Object System.Drawing.Size(170, 1)
            $sep.BackColor = [System.Drawing.Color]::FromArgb(50, 50, 50)
            $card.Controls.Add($sep)

            # Checkbox "REEMPLAZAR ESTE"
            $ck = New-Object Windows.Forms.CheckBox
            $ck.Text      = "REEMPLAZAR ESTE"
            $ck.Location  = New-Object System.Drawing.Point(0, 200)
            $ck.Size      = New-Object System.Drawing.Size(188, 40)
            $ck.ForeColor = [System.Drawing.Color]::FromArgb(160, 160, 160)
            $ck.Font      = New-Object System.Drawing.Font("Segoe UI", 8, [System.Drawing.FontStyle]::Bold)
            $ck.TextAlign = "MiddleCenter"
            $ck.Tag       = $jId
            $ck.BackColor = [System.Drawing.Color]::Transparent
            $card.Controls.Add($ck)

            # --- CLICK en la imagen: seleccionar como LOGO ORIGINAL (verde) ---
            $pb.Add_Click({
                param($sender, $e)
                $clickedId = $sender.Tag

                # Quitar verde de todas las tarjetas que no esten en rojo
                foreach ($pn in $fl.panels) {
                    $pnCk = $pn.Controls | Where-Object { $_ -is [System.Windows.Forms.CheckBox] }
                    $pnLbl = $pn.Controls | Where-Object { $_ -is [System.Windows.Forms.Label] -and $_.Font.Size -lt 8 }
                    if (-not $pnCk.Checked) {
                        $pn.BackColor   = [System.Drawing.Color]::FromArgb(32, 32, 32)
                        $pnLbl.ForeColor = [System.Drawing.Color]::FromArgb(100, 100, 100)
                    }
                }

                # Marcar la tarjeta clickeada como origen (verde)
                $sender.Parent.BackColor = [System.Drawing.Color]::FromArgb(10, 80, 10)
                $lbl = $sender.Parent.Controls | Where-Object { $_ -is [System.Windows.Forms.Label] -and $_.Font.Size -lt 8 }
                $lbl.ForeColor = [System.Drawing.Color]::FromArgb(0, 230, 120)
                $fl.sourceID = $clickedId

                & $updateStatus
            })

            # --- CHECKED: marcar como destino a REEMPLAZAR (rojo) ---
            $ck.Add_CheckedChanged({
                param($sender, $e)
                $ckId = $sender.Tag
                $lbl  = $sender.Parent.Controls | Where-Object { $_ -is [System.Windows.Forms.Label] -and $_.Font.Size -lt 8 }

                if ($sender.Checked) {
                    $sender.Parent.BackColor = [System.Drawing.Color]::FromArgb(80, 10, 10)
                    $sender.ForeColor        = [System.Drawing.Color]::FromArgb(255, 100, 100)
                    $lbl.ForeColor           = [System.Drawing.Color]::FromArgb(255, 100, 100)
                    if ($fl.selectedTargets -notcontains $ckId) {
                        $fl.selectedTargets.Add($ckId)
                    }
                } else {
                    # Restaurar color segun si es el origen o neutro
                    if ($ckId -eq $fl.sourceID) {
                        $sender.Parent.BackColor = [System.Drawing.Color]::FromArgb(10, 80, 10)
                        $lbl.ForeColor           = [System.Drawing.Color]::FromArgb(0, 230, 120)
                    } else {
                        $sender.Parent.BackColor = [System.Drawing.Color]::FromArgb(32, 32, 32)
                        $lbl.ForeColor           = [System.Drawing.Color]::FromArgb(100, 100, 100)
                    }
                    $sender.ForeColor = [System.Drawing.Color]::FromArgb(160, 160, 160)
                    $fl.selectedTargets.Remove($ckId) | Out-Null
                }
                & $updateStatus
            })

            $flGallery.Controls.Add($card)
            $fl.panels.Add($card)

        } catch {
            AdbLog "[~] No se pudo cargar img_${jId}.jpg: $_"
        }
    }

    # --- BOTON CONFIRMAR ---
    $btnConfirm.Add_Click({
        if (-not $fl.sourceID) {
            [System.Windows.Forms.MessageBox]::Show(
                "Debes hacer clic sobre la imagen del logo Samsung original (PASO 1) antes de continuar.",
                "Sin logo origen",
                [System.Windows.Forms.MessageBoxButtons]::OK,
                [System.Windows.Forms.MessageBoxIcon]::Warning) | Out-Null
            return
        }
        if ($fl.selectedTargets.Count -eq 0) {
            [System.Windows.Forms.MessageBox]::Show(
                "No hay logos marcados para reemplazar (PASO 2).`nMarca al menos uno con el checkbox.",
                "Sin destinos",
                [System.Windows.Forms.MessageBoxButtons]::OK,
                [System.Windows.Forms.MessageBoxIcon]::Warning) | Out-Null
            return
        }
        $pop.DialogResult = [System.Windows.Forms.DialogResult]::OK
        $pop.Close()
    })

    $popResult = $pop.ShowDialog()

    # Si cerro sin confirmar
    if ($popResult -ne [System.Windows.Forms.DialogResult]::OK -or -not $fl.sourceID) {
        AdbLog "[~] Galeria cerrada sin confirmar."
        $btn.Enabled = $true; $btn.Text = "FIX LOGO SAMSUNG"; return
    }

    AdbLog "[+] Seleccion confirmada:"
    AdbLog "    Logo origen (Samsung): ID $($fl.sourceID)"
    AdbLog "    Logos a reemplazar   : $($fl.selectedTargets -join ', ')"
    AdbLog ""

    # --- PASO 3: CLONAR LOGO ORIGEN SOBRE DESTINOS ---
    AdbLog "[3] Procesando binario..."
    $btn.Text = "PROCESANDO..."; [System.Windows.Forms.Application]::DoEvents()

    # Recargar el binario original
    $bin2 = [System.IO.File]::ReadAllBytes($fl.binPath)

    # Extraer bytes del logo origen
    $logoBytes = $null
    $cnt = 0
    for ($i = 0; $i -lt ($bin2.Length - 3); $i++) {
        if ($bin2[$i] -eq 0xFF -and $bin2[$i+1] -eq 0xD8 -and $bin2[$i+2] -eq 0xFF) {
            $cnt++
            $jStart = $i; $jEnd = $bin2.Length
            for ($j = $i+2; $j -lt ($bin2.Length-1); $j++) {
                if ($bin2[$j] -eq 0xFF -and $bin2[$j+1] -eq 0xD9) { $jEnd = $j+2; break }
            }
            if ($cnt.ToString() -eq $fl.sourceID.ToString()) {
                $logoBytes = New-Object byte[] ($jEnd - $jStart)
                [Array]::Copy($bin2, $jStart, $logoBytes, 0, ($jEnd - $jStart))
                AdbLog "[+] Logo origen extraido: $($logoBytes.Length) bytes (ID $($fl.sourceID))"
                break
            }
            $i = $jEnd - 1
        }
    }

    if (-not $logoBytes) {
        AdbLog "[!] No se pudo extraer el logo origen del binario."
        $btn.Enabled = $true; $btn.Text = "FIX LOGO SAMSUNG"; return
    }

    # Reemplazar logos destino en el binario
    $cnt = 0; $replaced = 0
    for ($i = 0; $i -lt ($bin2.Length - 3); $i++) {
        if ($bin2[$i] -eq 0xFF -and $bin2[$i+1] -eq 0xD8 -and $bin2[$i+2] -eq 0xFF) {
            $cnt++
            $jStart = $i; $jEnd = $bin2.Length
            for ($j = $i+2; $j -lt ($bin2.Length-1); $j++) {
                if ($bin2[$j] -eq 0xFF -and $bin2[$j+1] -eq 0xD9) { $jEnd = $j+2; break }
            }
            if ($fl.selectedTargets -contains $cnt.ToString()) {
                $space = $jEnd - $jStart
                if ($logoBytes.Length -le $space) {
                    # Limpiar el espacio original con ceros
                    for ($k = $jStart; $k -lt $jEnd; $k++) { $bin2[$k] = 0 }
                    # Escribir el logo origen en su lugar
                    [Array]::Copy($logoBytes, 0, $bin2, $jStart, $logoBytes.Length)
                    AdbLog "[+] ID $cnt reemplazado OK  (espacio: $space B  logo: $($logoBytes.Length) B)"
                    $replaced++
                } else {
                    AdbLog "[!] ID $cnt NO reemplazado - logo origen ($($logoBytes.Length) B) > espacio disponible ($space B)"
                }
            }
            $i = $jEnd - 1
        }
    }

    if ($replaced -eq 0) {
        AdbLog "[!] Ningun logo fue reemplazado (problema de espacio o IDs invalidos)."
        $btn.Enabled = $true; $btn.Text = "FIX LOGO SAMSUNG"; return
    }
    AdbLog "[+] $replaced logo(s) reemplazado(s) correctamente"

    # Guardar binario modificado
    [System.IO.File]::WriteAllBytes($fl.fixedPath, $bin2)
    $fixSz = [math]::Round((Get-Item $fl.fixedPath).Length / 1KB, 1)
    AdbLog "[+] Binario modificado guardado: $($fl.fixedPath) ($fixSz KB)"
    AdbLog ""

    # --- PASO 4: FLASHEAR AL DISPOSITIVO ---
    AdbLog "[4] Flasheando up_param modificado al dispositivo..."
    $btn.Text = "FLASHEANDO..."; [System.Windows.Forms.Application]::DoEvents()

    $confirm2 = [System.Windows.Forms.MessageBox]::Show(
        "Listo para flashear $replaced logo(s) modificado(s).`n`n" +
        "Backup guardado en:`n$($fl.binPath)`n`n" +
        "Se escribira via: dd if=up_param_fixed.bin of=$partPath`n`n" +
        "Confirmas la escritura al dispositivo?",
        "CONFIRMAR FLASH",
        [System.Windows.Forms.MessageBoxButtons]::YesNo,
        [System.Windows.Forms.MessageBoxIcon]::Warning)

    if ($confirm2 -ne "Yes") {
        AdbLog "[~] Flash cancelado por el usuario."
        AdbLog "[~] El binario modificado esta guardado en:"
        AdbLog "    $($fl.fixedPath)"
        AdbLog "[~] Puedes flashearlo manualmente con:"
        AdbLog "    adb push up_param_fixed.bin /sdcard/up_fixed.bin"
        AdbLog "    adb shell su -c 'dd if=/sdcard/up_fixed.bin of=$partPath'"
        $btn.Enabled = $true; $btn.Text = "FIX LOGO SAMSUNG"; return
    }

    # Push al dispositivo
    AdbLog "[~] Subiendo binario al dispositivo..."
    & adb push $fl.fixedPath /sdcard/rnx_up_fixed.bin 2>$null | Out-Null

    $pushCheck = (& adb shell "ls /sdcard/rnx_up_fixed.bin 2>/dev/null" 2>$null) -join ""
    if ($pushCheck -notmatch "rnx_up_fixed") {
        AdbLog "[!] Error: no se pudo subir el binario al dispositivo."
        $btn.Enabled = $true; $btn.Text = "FIX LOGO SAMSUNG"; return
    }
    AdbLog "[+] Binario subido al dispositivo"

    # Flashear via dd con root
    AdbLog "[~] Ejecutando dd (escritura a particion)..."
    $ddOut = (& adb shell "su -c 'dd if=/sdcard/rnx_up_fixed.bin of=$partPath bs=4096 conv=fsync 2>&1'" 2>$null) -join "`n"
    foreach ($dl in ($ddOut -split "`n")) { $dl = $dl.Trim(); if ($dl) { AdbLog "    $dl" } }

    # Limpiar archivo temporal del dispositivo
    & adb shell "su -c 'rm -f /sdcard/rnx_up_fixed.bin'" 2>$null | Out-Null

    AdbLog ""
    if ($ddOut -imatch "records out|bytes|copied") {
        AdbLog "[OK] ============================================"
        AdbLog "[OK]   FIX LOGO SAMSUNG COMPLETADO"
        AdbLog "[OK] ============================================"
        AdbLog "[~] $replaced logo(s) modificado(s) correctamente."
        AdbLog "[~] Reiniciando dispositivo para ver los cambios..."
        AdbLog ""
        AdbLog "[~] Backup del original en:"
        AdbLog "    $($fl.binPath)"
        $Global:lblStatus.Text = "  RNX TOOL PRO v2.3  |  FIX LOGO OK  |  $model"

        $reboot = [System.Windows.Forms.MessageBox]::Show(
            "Logo flasheado correctamente.`n`nReinicia el dispositivo para ver los cambios de logo en el arranque.`n`nReiniciar ahora?",
            "FIX LOGO OK",
            [System.Windows.Forms.MessageBoxButtons]::YesNo,
            [System.Windows.Forms.MessageBoxIcon]::Information)
        if ($reboot -eq "Yes") {
            AdbLog "[~] Reiniciando..."
            & adb reboot 2>$null
        }
    } else {
        AdbLog "[!] El dd no confirmo escritura. Verifica manualmente."
        AdbLog "[~] El binario modificado esta guardado localmente:"
        AdbLog "    $($fl.fixedPath)"
    }

    $btn.Enabled = $true; $btn.Text = "FIX LOGO SAMSUNG"
})
#==========================================================================
# HANDLER: DESACTIVAR OTA SAMSUNG (btnsA3[4])
# Solo actua en equipos Samsung. Bloquea FOTA y servicios OTA de forma pro.
#==========================================================================
$btnsA3[4].ForeColor = [System.Drawing.Color]::FromArgb(0,200,180)
$btnsA3[4].FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(0,200,180)
$btnsA3[4].Font = New-Object System.Drawing.Font("Segoe UI",7,[System.Drawing.FontStyle]::Bold)

$btnsA3[4].Add_Click({
    $btn = $btnsA3[4]; $btn.Enabled = $false; $btn.Text = "PROCESANDO..."
    [System.Windows.Forms.Application]::DoEvents()
    AdbLog ""; AdbLog "=== DESACTIVAR OTA SAMSUNG (Pro) ==="

    if (-not (Check-ADB)) { AdbLog "[!] Sin ADB."; $btn.Enabled=$true; $btn.Text="DESACTIVAR OTA SAMSUNG"; return }

    # 1) Verificar que es Samsung
    $brand = (& adb shell "getprop ro.product.brand" 2>$null).Trim()
    $manufacturer = (& adb shell "getprop ro.product.manufacturer" 2>$null).Trim()
    $isSamsung = ($brand -imatch "samsung") -or ($manufacturer -imatch "samsung")

    if (-not $isSamsung) {
        AdbLog "[!] MARCA DETECTADA: $brand"
        AdbLog "[!] Este boton es exclusivo para equipos Samsung."
        AdbLog "[~] Para otros equipos usa: Utilidades Generales > BLOQUEAR OTA"
        [System.Windows.Forms.MessageBox]::Show(
            "Dispositivo detectado: $brand`n`nEste boton solo funciona en equipos Samsung.`nPara otros equipos usa:`nUtilidades Generales > BLOQUEAR OTA",
            "No es Samsung", "OK", "Warning") | Out-Null
        $btn.Enabled=$true; $btn.Text="DESACTIVAR OTA SAMSUNG"; return
    }

    $model   = (& adb shell "getprop ro.product.model" 2>$null).Trim()
    $android = (& adb shell "getprop ro.build.version.release" 2>$null).Trim()
    AdbLog "[+] Equipo: $brand $model  (Android $android)"

    $hasRoot = $false
    $rootTest = (& adb shell "su -c id" 2>$null)
    if ("$rootTest" -match "uid=0") { $hasRoot = $true; AdbLog "[+] Root: DISPONIBLE" }
    else { AdbLog "[~] Root: NO disponible (algunas funciones limitadas)" }

    # 2) Servicios OTA Samsung especificos a deshabilitar
    $samOtaPkgs = @(
        "com.wssyncmldm",               # Samsung DM/FOTA principal
        "com.samsung.android.fota",     # Samsung FOTA
        "com.samsung.android.fota.fui", # Samsung FOTA UI
        "com.sec.android.fotaagent",    # Samsung FOTA Agent
        "com.samsung.android.sm.policy",# Samsung Device Policy
        "com.samsung.android.mdx",      # Knox MDM (OTA component)
        "com.samsung.android.ota"       # OTA generico Samsung
    )

    AdbLog ""; AdbLog "[*] Desactivando servicios OTA Samsung..."
    $disabled = 0; $notFound = 0
    foreach ($pkg in $samOtaPkgs) {
        $check = (& adb shell "pm list packages $pkg" 2>$null).Trim()
        if ($check -imatch $pkg) {
            $r = (& adb shell "pm disable-user --user 0 $pkg" 2>$null).Trim()
            if ($r -imatch "disabled|new") {
                AdbLog " [OK] Desactivado: $pkg"; $disabled++
            } else {
                AdbLog " [~] $pkg : $r"
            }
        } else {
            AdbLog " [-] No presente: $pkg"; $notFound++
        }
        [System.Windows.Forms.Application]::DoEvents()
    }

    # 3) Bloquear endpoints FOTA Samsung en /etc/hosts (requiere root)
    if ($hasRoot) {
        AdbLog ""; AdbLog "[*] Bloqueando hosts FOTA Samsung..."
        $fotaHosts = @(
            "fota.samsungmobile.com",
            "fg.samsungmobile.com",
            "fus.samsungmobile.com",
            "firmwareupgrade.samsungmobile.com",
            "updateauto.samsungmobile.com",
            "dm.samsungmobile.com",
            "mdm2.samsungmobile.com"
        )
        $hostLines = ($fotaHosts | ForEach-Object { "127.0.0.1 $_" }) -join "; "
        $hostCmds  = ($fotaHosts | ForEach-Object { "echo '127.0.0.1 $_' >> /etc/hosts" }) -join " && "
        # Verificar cuales ya estan bloqueados
        $currentHosts = (& adb shell "su -c 'cat /etc/hosts'" 2>$null) -join "`n"
        $added = 0
        foreach ($host in $fotaHosts) {
            if ($currentHosts -notmatch [regex]::Escape($host)) {
                & adb shell "su -c ""echo '127.0.0.1 $host' >> /etc/hosts""" 2>$null | Out-Null
                AdbLog " [+] Bloqueado: $host"; $added++
            } else {
                AdbLog " [=] Ya bloqueado: $host"
            }
            [System.Windows.Forms.Application]::DoEvents()
        }
        AdbLog "[+] Hosts: $added nuevos bloqueos"
    } else {
        AdbLog "[~] Hosts FOTA: omitido (requiere root)"
    }

    # 4) Desactivar auto-update via settings (no requiere root)
    AdbLog ""; AdbLog "[*] Ajustes de sistema..."
    & adb shell "settings put global auto_update_sns 0"  2>$null | Out-Null
    & adb shell "settings put global software_update_notification 0" 2>$null | Out-Null
    AdbLog " [+] auto_update_sns=0"
    AdbLog " [+] software_update_notification=0"

    # 5) Intentar bloquear via ContentResolver Samsung especifico (root)
    if ($hasRoot) {
        & adb shell "su -c 'content call --uri content://com.wssyncmldm/settings --method set --arg update_enable --extra value:i:0'" 2>$null | Out-Null
        AdbLog " [+] ContentResolver OTA: update_enable=0"
    }

    AdbLog ""
    AdbLog "=================================================="
    AdbLog " RESULTADO:"
    AdbLog "  Servicios desactivados : $disabled"
    AdbLog "  No presentes           : $notFound"
    if ($hasRoot) { AdbLog "  Hosts FOTA bloqueados  : SI (root)" }
    else          { AdbLog "  Hosts FOTA             : NO (sin root)" }
    AdbLog "=================================================="
    AdbLog "[OK] OTA Samsung desactivado."

    $btn.Enabled=$true; $btn.Text="DESACTIVAR OTA SAMSUNG"
})

#==========================================================================
# BOTON [RESERVADO] (btnsA3[5]) - Gris, deshabilitado
#==========================================================================
$btnsA3[5].ForeColor = [System.Drawing.Color]::FromArgb(60,60,60)
$btnsA3[5].FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(50,50,50)
$btnsA3[5].BackColor = [System.Drawing.Color]::FromArgb(25,25,25)
$btnsA3[5].Font = New-Object System.Drawing.Font("Segoe UI",7.5,[System.Drawing.FontStyle]::Bold)
$btnsA3[5].Enabled = $false