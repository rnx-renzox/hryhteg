#==========================================================================
# 07_tab_fastboot.ps1 - TAB XIAOMI UTILS
# MODIFICADO RNX v4:
#  - BLOQUE 3 "FUNCIONES ADB / XIAOMI": 4 -> 6 botones (2 nuevos reservados)
#  - NUEVO BLOQUE 4 "PATCH MI ACCOUNT": 2 botones
#    [0] MODEM MI ACCOUNT  (copiado desde tab generales, se elimina de ahi)
#    [1] PERSIST MI ACCOUNT (copiado desde tab generales, se elimina de ahi)
#==========================================================================

# =========================================================================
# FUNCIONES AUXILIARES
# =========================================================================
if (-not (Get-Command "Get-XiaomiCodename" -ErrorAction SilentlyContinue)) {
    function Get-XiaomiCodename($device) {
        if (-not $device -or $device -eq "") { return "" }
        $d=$device.ToLower().Trim()
        $map=@{"vayu"="POCO X3 Pro";"surya"="POCO X3 NFC";"veux"="POCO X4 Pro 5G";"ares"="POCO X5 Pro 5G";"marble"="POCO X5 Pro 5G";"camellia"="POCO M3 Pro 5G";"gram"="POCO M4 Pro";"fleur"="POCO M4 Pro 5G";"light"="POCO M5";"earth"="POCO M5s";"fog"="POCO M4 5G";"lmi"="POCO F2 Pro";"alioth"="POCO X3 GT / Redmi K40";"spes"="Redmi Note 11 4G";"sapphire"="Redmi Note 13 5G";"emerald"="Redmi Note 12 5G";"tapas"="Redmi Note 12 4G";"sweet"="Redmi Note 10 Pro";"curtana"="Redmi Note 9 Pro";"merlin"="Redmi Note 9 4G";"cannon"="Redmi Note 9";"ginkgo"="Redmi Note 8";"violet"="Redmi Note 7 Pro";"lavender"="Redmi Note 7";"begonia"="Redmi Note 8 Pro";"star"="Redmi Note 10 5G";"lancelot"="Redmi 9";"angelica"="Redmi 9A/9C";"carbon"="Redmi 10";"wind"="Redmi 10C";"ice"="Redmi 12C";"sky"="Redmi 12";"apollo"="Mi 10T";"ingres"="Mi 11T Pro";"agate"="Mi 11T";"haydn"="Mi 11 Ultra";"venus"="Mi 11 Pro";"fuxi"="Xiaomi 13";"nuwa"="Xiaomi 13 Pro";"ishtar"="Xiaomi 13T";"corot"="Xiaomi 13T Pro";"houji"="Xiaomi 14";"shennong"="Xiaomi 14 Pro"}
        if ($map.ContainsKey($d)) { return $map[$d] }; return $d
    }
}

function Invoke-Fastboot($fbArgs) {
    $fbExe=Get-FastbootExe; if(-not $fbExe){FbLog "[!] fastboot.exe no encontrado";return $null}
    try {
        $tmpF=[System.IO.Path]::GetTempFileName()
        & cmd.exe /c "`"$fbExe`" $fbArgs > `"$tmpF`" 2>&1"
        $res=if(Test-Path $tmpF){[System.IO.File]::ReadAllText($tmpF,[System.Text.Encoding]::UTF8)}else{""}
        try{Remove-Item $tmpF -Force -EA SilentlyContinue}catch{}; return $res.Trim()
    } catch {FbLog "[!] Error: $_"; return $null}
}

function Invoke-FastbootLive($fbArgs) {
    $fbExe=Get-FastbootExe; if(-not $fbExe){FbLog "[!] fastboot.exe no encontrado";return -1}
    try {
        $psi=New-Object System.Diagnostics.ProcessStartInfo; $psi.FileName=$fbExe; $psi.Arguments=$fbArgs
        $psi.RedirectStandardOutput=$true; $psi.RedirectStandardError=$true; $psi.UseShellExecute=$false; $psi.CreateNoWindow=$true
        $p=New-Object System.Diagnostics.Process; $p.StartInfo=$psi
        $errQ=[System.Collections.Concurrent.ConcurrentQueue[string]]::new()
        $p.add_ErrorDataReceived({param($s,$e);if($e.Data){$errQ.Enqueue($e.Data)}})
        $p.Start() | Out-Null; $p.BeginErrorReadLine(); $script:FB_ACTIVE_PROC=$p
        if($Global:fbBtnStop){$Global:fbBtnStop.Enabled=$true}
        while(-not $p.StandardOutput.EndOfStream){
            $line=$p.StandardOutput.ReadLine(); if($line.Trim()){FbLog " $line"}
            $eq=""; while($errQ.TryDequeue([ref]$eq)){if($eq.Trim()){FbLog " $eq"}}
            [System.Windows.Forms.Application]::DoEvents(); if($p.HasExited){break}
        }
        $p.WaitForExit(); $eq=""; while($errQ.TryDequeue([ref]$eq)){if($eq.Trim()){FbLog " $eq"}}
        return $p.ExitCode
    } catch {FbLog "[!] Error: $_";return -1}
    finally {$script:FB_ACTIVE_PROC=$null; if($Global:fbBtnStop){$Global:fbBtnStop.Enabled=$false}}
}

function Get-FastbootExe {
    $candidates=@((Join-Path $script:TOOLS_DIR "fastboot.exe"),(Join-Path $script:SCRIPT_ROOT "fastboot.exe"),".\fastboot.exe","$env:ProgramFiles\Minimal ADB and Fastboot\fastboot.exe","$env:LOCALAPPDATA\Android\Sdk\platform-tools\fastboot.exe","C:\platform-tools\fastboot.exe","C:\adb\fastboot.exe")
    foreach($c in $candidates){if($c -and (Test-Path $c -EA SilentlyContinue)){return $c}}
    foreach($dir in ($env:PATH -split ";")){$full=Join-Path $dir.Trim() "fastboot.exe";if(Test-Path $full -EA SilentlyContinue){return $full}}
    try{$gc=Get-Command "fastboot" -EA SilentlyContinue;if($gc){return $gc.Source}}catch{}; return $null
}

function Check-Fastboot {
    $fbExe=Get-FastbootExe
    if(-not $fbExe){FbLog "[!] fastboot.exe no encontrado. Coloca fastboot.exe en tools\";return $false}
    $devOut=Invoke-Fastboot "devices"
    if(-not $devOut -or $devOut -notmatch "\tfastboot"){FbLog "[!] No hay dispositivo en Fastboot mode. Ejecuta: adb reboot bootloader";return $false}
    return $true
}

#==========================================================================
# CONSTRUCCION UI - TAB XIAOMI UTILS
#==========================================================================
$tabFb=New-Object Windows.Forms.TabPage; $tabFb.Text="XIAOMI UTILS"
$tabFb.BackColor=[System.Drawing.Color]::FromArgb(30,30,30); $tabs.TabPages.Add($tabFb)

$FB_PAD=6; $FB_GW=422; $FB_GAP=8; $FB_BW=195; $FB_BH=46; $FB_PX=14; $FB_PY=20; $FB_GX=8; $FB_GY=6
$FB_COL2=$FB_PAD+$FB_GW+$FB_GAP

# Alturas grupos
$fbG1H=$FB_PY+2*($FB_BH+$FB_GY)-$FB_GY+14  # G1 INFO Y CONTROL: 2 filas (4 btn)
$fbG2H=$FB_PY+2*($FB_BH+$FB_GY)-$FB_GY+14  # G2 FASTBOOT/ENG ROM: 2 filas (4 btn)
$fbG3H=$FB_PY+2*($FB_BH+$FB_GY)-$FB_GY+14  # G3 FUNCIONES ADB: 2 filas (4 btn)
$fbG4H=$FB_PY+2*($FB_BH+$FB_GY)-$FB_GY+14  # G4 PATCH MI ACCOUNT: 2 filas (4 btn)

$fbG1Y=$FB_PAD
$fbG2Y=$fbG1Y+$fbG1H+$FB_GAP
$fbG3Y=$fbG2Y+$fbG2H+$FB_GAP
$fbG4Y=$fbG3Y+$fbG3H+$FB_GAP

# ---- BLOQUE 1: INFO Y CONTROL ----
$fbGrp1=New-GBox $tabFb "INFO Y CONTROL XIAOMI"        $FB_PAD $fbG1Y $FB_GW $fbG1H "Cyan"
$fbBtnLeerInfo  =New-FlatBtn $fbGrp1 "LEER INFO DINAMICO"       "Cyan"   $FB_PX $FB_PY $FB_BW $FB_BH
$fbBtnSlotVer   =New-FlatBtn $fbGrp1 "VER SLOT ACTIVO"          "Cyan"   ($FB_PX+$FB_BW+$FB_GX) $FB_PY $FB_BW $FB_BH
$fbBtnAntiRB    =New-FlatBtn $fbGrp1 "VER A/R ANTI-ROLLBACK"    "Cyan"   $FB_PX ($FB_PY+$FB_BH+$FB_GY) $FB_BW $FB_BH
$fbBtnMiAccount =New-FlatBtn $fbGrp1 "VER ESTADO CUENTA MI"     "Cyan"   ($FB_PX+$FB_BW+$FB_GX) ($FB_PY+$FB_BH+$FB_GY) $FB_BW $FB_BH

# ---- BLOQUE 2: FASTBOOT / ENG ROM ----
$fbGrp2=New-GBox $tabFb "FASTBOOT / ENG ROM"     $FB_PAD $fbG2Y $FB_GW $fbG2H "Orange"
$fbBtnCambiarSlot=New-FlatBtn $fbGrp2 "CAMBIAR SLOT ACTIVO v"  "Orange" $FB_PX $FB_PY $FB_BW $FB_BH
$fbBtnFixSys    =New-FlatBtn $fbGrp2 "FIX SYSTEM DESTROYED"   "Orange" ($FB_PX+$FB_BW+$FB_GX) $FB_PY $FB_BW $FB_BH
$fbBtnBorrarEFS =New-FlatBtn $fbGrp2 "BORRAR EFS"             "Red"    $FB_PX ($FB_PY+$FB_BH+$FB_GY) $FB_BW $FB_BH
$fbBtnPartMgr   =New-FlatBtn $fbGrp2 "BORRAR / ESCRIBIR PART." "Orange" ($FB_PX+$FB_BW+$FB_GX) ($FB_PY+$FB_BH+$FB_GY) $FB_BW $FB_BH
$fbBtnBorrarEFS.BackColor=[System.Drawing.Color]::FromArgb(50,15,15); $fbBtnBorrarEFS.FlatAppearance.BorderColor=[System.Drawing.Color]::Red

# ---- BLOQUE 3: FUNCIONES ADB / XIAOMI - AMPLIADO a 6 botones ----
$fbGrp3=New-GBox $tabFb "FUNCIONES ADB / XIAOMI"  $FB_PAD $fbG3Y $FB_GW $fbG3H "Lime"
$fbBtnActivarDiag=New-FlatBtn $fbGrp3 "ACTIVAR DIAG"          "Lime"   $FB_PX $FB_PY $FB_BW $FB_BH
$fbBtnDebloat    =New-FlatBtn $fbGrp3 "DEBLOAT XIAOMI"        "Lime"   ($FB_PX+$FB_BW+$FB_GX) $FB_PY $FB_BW $FB_BH
$fbBtnXiaoUtils  =New-FlatBtn $fbGrp3 "XIAOMI IMEI TOOLS"     "Yellow" $FB_PX ($FB_PY+$FB_BH+$FB_GY) $FB_BW $FB_BH
$fbBtnFirmDL     =New-FlatBtn $fbGrp3 "DESCARGA DE FIRMWARES" "Lime"   ($FB_PX+$FB_BW+$FB_GX) ($FB_PY+$FB_BH+$FB_GY) $FB_BW $FB_BH
# 2 botones nuevos reservados (fila 3)
$fbBtnXiaoUtils.BackColor=[System.Drawing.Color]::FromArgb(40,38,10); $fbBtnXiaoUtils.FlatAppearance.BorderColor=[System.Drawing.Color]::Yellow
# Estilo botones reservados

# ---- BLOQUE 4: PATCH MI ACCOUNT - NUEVO ----
$fbGrp4=New-GBox $tabFb "PATCH MI ACCOUNT"                   $FB_PAD $fbG4Y $FB_GW $fbG4H "Magenta"
$fbBtnModemMi    =New-FlatBtn $fbGrp4 "PARCHAR MODEM A/B"      "Magenta" $FB_PX $FB_PY $FB_BW $FB_BH
$fbBtnPersistMi  =New-FlatBtn $fbGrp4 "PARCHAR PERSIST"    "Magenta" ($FB_PX+$FB_BW+$FB_GX) $FB_PY $FB_BW $FB_BH
$fbBtnVerMi      =New-FlatBtn $fbGrp4 "VER ESTADO CUENTA MI"  "Cyan"    $FB_PX ($FB_PY+$FB_BH+$FB_GY) $FB_BW $FB_BH
$fbBtnMiEdl      =New-FlatBtn $fbGrp4 "MI ACCOUNT EDL (TP)"        "Cyan"    ($FB_PX+$FB_BW+$FB_GX) ($FB_PY+$FB_BH+$FB_GY) $FB_BW $FB_BH
$fbBtnModemMi.ForeColor=[System.Drawing.Color]::FromArgb(255,80,200);  $fbBtnModemMi.FlatAppearance.BorderColor=[System.Drawing.Color]::FromArgb(255,80,200)
$fbBtnPersistMi.ForeColor=[System.Drawing.Color]::FromArgb(255,80,200); $fbBtnPersistMi.FlatAppearance.BorderColor=[System.Drawing.Color]::FromArgb(255,80,200)
$fbBtnVerMi.ForeColor=[System.Drawing.Color]::FromArgb(0,220,255);      $fbBtnVerMi.FlatAppearance.BorderColor=[System.Drawing.Color]::FromArgb(0,220,255)
$fbBtnMiEdl.ForeColor=[System.Drawing.Color]::FromArgb(0,200,200);      $fbBtnMiEdl.FlatAppearance.BorderColor=[System.Drawing.Color]::FromArgb(0,200,200)

# ---- COLUMNA DERECHA: STOP + Log ----
$fbStopH=28; $fbStopGap=4; $fbLogReal=$FB_PAD+$fbStopH+$fbStopGap; $fbLogH=628-$fbLogReal-$FB_PAD
$fbBtnStop=New-Object Windows.Forms.Button; $fbBtnStop.Text="STOP"
$fbBtnStop.Location=New-Object System.Drawing.Point($FB_COL2,$FB_PAD); $fbBtnStop.Size=New-Object System.Drawing.Size($FB_GW,$fbStopH)
$fbBtnStop.FlatStyle="Flat"; $fbBtnStop.ForeColor=[System.Drawing.Color]::White; $fbBtnStop.BackColor=[System.Drawing.Color]::FromArgb(45,20,20)
$fbBtnStop.FlatAppearance.BorderColor=[System.Drawing.Color]::White; $fbBtnStop.Font=New-Object System.Drawing.Font("Segoe UI",9.5,[System.Drawing.FontStyle]::Bold)
$fbBtnStop.Enabled=$false; $tabFb.Controls.Add($fbBtnStop)
$Global:logFb=New-Object Windows.Forms.TextBox; $Global:logFb.Multiline=$true
$Global:logFb.Location=New-Object System.Drawing.Point($FB_COL2,$fbLogReal); $Global:logFb.Size=New-Object System.Drawing.Size($FB_GW,$fbLogH)
$Global:logFb.BackColor="Black"; $Global:logFb.ForeColor=[System.Drawing.Color]::Cyan; $Global:logFb.BorderStyle="FixedSingle"
$Global:logFb.ScrollBars="Vertical"; $Global:logFb.Font=New-Object System.Drawing.Font("Consolas",8.5); $Global:logFb.ReadOnly=$true
$tabFb.Controls.Add($Global:logFb)
$ctxFb=New-Object System.Windows.Forms.ContextMenuStrip; $mnuClearFb=$ctxFb.Items.Add("Limpiar Log")
$mnuClearFb.Font=New-Object System.Drawing.Font("Segoe UI",9,[System.Drawing.FontStyle]::Bold); $mnuClearFb.ForeColor=[System.Drawing.Color]::OrangeRed
$mnuClearFb.Add_Click({$Global:logFb.Clear()}); $Global:logFb.ContextMenuStrip=$ctxFb
$script:FB_ACTIVE_PROC=$null; $Global:fbBtnStop=$fbBtnStop

$fbBtnStop.Add_Click({
    if($script:FB_ACTIVE_PROC -and -not $script:FB_ACTIVE_PROC.HasExited){
        try{$script:FB_ACTIVE_PROC.Kill();FbLog "[!] Proceso detenido."}catch{FbLog "[!] No se pudo detener: $_"}
    }else{FbLog "[~] No hay proceso activo."}; $fbBtnStop.Enabled=$false
})

#==========================================================================
# LOGICA HELPERS
#==========================================================================
function Detect-DeviceMode {
    $adbDevs=(& adb devices 2>$null) | Where-Object {$_ -match "\tdevice$"}; if($adbDevs){return "adb"}
    $adbSide=(& adb devices 2>$null) | Where-Object {$_ -match "\tsideload"}; if($adbSide){return "sideload"}
    $fbExe=Get-FastbootExe
    if($fbExe){$fbDevs=(& cmd.exe /c "`"$fbExe`" devices" 2>$null) | Where-Object {$_ -match "\tfastboot"};if($fbDevs){return "fastboot"}}
    return $null
}
function SafeShellXu { param($cmd)
    $r=& adb shell $cmd 2>$null
    if($null -eq $r){return ""}; if($r -is [array]){return ($r -join " ").Trim()}; return $r.ToString().Trim()
}

#==========================================================================
# BLOQUE 1 - HANDLERS (igual al original, sin cambios)
#==========================================================================
$fbBtnLeerInfo.Add_Click({
    $btn=$fbBtnLeerInfo; $btn.Enabled=$false; $btn.Text="DETECTANDO..."; $Global:logFb.Clear()
    FbLog "[~] Detectando modo..."; [System.Windows.Forms.Application]::DoEvents()
    $modo=Detect-DeviceMode
    if(-not $modo){FbLog "[!] No se detecta dispositivo. Conecta en ADB o Fastboot mode.";$btn.Enabled=$true;$btn.Text="LEER INFO DINAMICO";return}
    FbLog "[+] Modo: $($modo.ToUpper())"; FbLog ""
    if($modo -eq "adb"){
        FbLog "=============================================="; FbLog " INFO - MODO ADB"; FbLog "=============================================="; FbLog ""
        try {
            $brand=(SafeShellXu "getprop ro.product.brand").ToUpper(); $model=SafeShellXu "getprop ro.product.model"
            $deviceId=(SafeShellXu "getprop ro.product.device").ToUpper(); $android=SafeShellXu "getprop ro.build.version.release"
            $patch=SafeShellXu "getprop ro.build.version.security_patch"; $build=SafeShellXu "getprop ro.build.display.id"
            $serial=(& adb get-serialno 2>$null); if($serial -is [array]){$serial=$serial[0].Trim()}else{$serial="$serial".Trim()}
            $miuiVer=SafeShellXu "getprop ro.miui.ui.version.name"; $region=SafeShellXu "getprop ro.miui.region"
            $blLock=SafeShellXu "getprop ro.boot.flash.locked"; $vbs=SafeShellXu "getprop ro.boot.verifiedbootstate"
            $antiRaw=SafeShellXu "getprop ro.boot.anti_version"; $blStr=if($blLock -eq "1"){"LOCKED"}else{"UNLOCKED"}
            $codename=Get-XiaomiCodename $deviceId
            $imeiRaw=SafeShellXu "service call iphonesubinfo 1"; $imei="UNKNOWN"
            if($imeiRaw -match "[0-9]{15}"){$imei=$Matches[0]}
            FbLog " MARCA : $brand"; FbLog " MODELO : $model"; if($codename -ne "" -and $codename -ne $deviceId){FbLog " CODENAME: $codename"}
            FbLog " ANDROID: $android"; FbLog " PARCHE : $patch"; FbLog " BUILD  : $build"
            if($miuiVer -ne ""){FbLog " MIUI   : $miuiVer"}; if($region -ne ""){FbLog " REGION : $region"}
            FbLog " SERIAL : $serial"; FbLog " IMEI   : $imei"; FbLog ""; FbLog " BL LOCK : $blStr"; FbLog " BOOT STATE: $vbs"
            if($antiRaw -ne "" -and $antiRaw -match "^\d+$"){FbLog " ANTI-ROLLBACK: $antiRaw"}
            FbLog ""; FbLog "[OK] LECTURA ADB COMPLETADA"
            $Global:lblModo.Text="MODO : ADB"; $Global:lblModo.ForeColor=[System.Drawing.Color]::Cyan
            $Global:lblDisp.Text="DISPOSITIVO : $brand"; $Global:lblModel.Text="MODELO : $model"; $Global:lblSerial.Text="SERIAL : $serial"
        } catch {FbLog "[!] Error: $_"}
    } elseif($modo -eq "fastboot"){
        FbLog "=============================================="; FbLog " INFO - MODO FASTBOOT"; FbLog "=============================================="; FbLog ""
        try {
            $fbExe=Get-FastbootExe
            function RunFbD($exe,$args){$t=[System.IO.Path]::GetTempFileName();& cmd.exe /c "`"$exe`" $args > `"$t`" 2>&1";$r=if(Test-Path $t){[System.IO.File]::ReadAllText($t,[System.Text.Encoding]::UTF8)}else{""};try{Remove-Item $t -Force -EA SilentlyContinue}catch{};return $r.Trim()}
            $allVars=RunFbD $fbExe "getvar all"; $devOut=RunFbD $fbExe "devices"
            $devLine=($devOut -split "`n") | Where-Object{$_ -imatch "fastboot"} | Select-Object -First 1
            $serial=("$devLine").Trim() -replace "\s*fastboot\s*$",""
            $info=@{Product="?";VersionBoot="?";Unlocked="?";FlashingUnlocked="?";SlotCount="1";CurrentSlot="N/A";Anti="?"}
            foreach($line in ($allVars -split "`n")){
                $l=$line.Trim() -replace "^\(bootloader\)\s*","" -replace "^INFO\s*","" -replace "^OKAY\s*",""; $l=$l.Trim(); if(-not $l){continue}
                if($l -imatch "^product\s*:\s*(.+)"){$info.Product=$Matches[1].Trim()}
                if($l -imatch "version-bootloader\s*:\s*(.+)"){$info.VersionBoot=$Matches[1].Trim()}
                if($l -imatch "^unlocked\s*:\s*(.+)"){$info.Unlocked=$Matches[1].Trim()}
                if($l -imatch "flashing-unlocked\s*:\s*(.+)"){$info.FlashingUnlocked=$Matches[1].Trim()}
                if($l -imatch "slot-count\s*:\s*(.+)"){$info.SlotCount=$Matches[1].Trim()}
                if($l -imatch "current-slot\s*:\s*(.+)"){$info.CurrentSlot=$Matches[1].Trim()}
                if($l -imatch "^anti\s*:\s*(.+)"){$info.Anti=$Matches[1].Trim()}
            }
            $blU=($info.Unlocked -imatch "yes|true|1") -or ($info.FlashingUnlocked -imatch "yes|true|1")
            $blStr=if($blU){"UNLOCKED"}else{"LOCKED"}; $hasAB=($info.SlotCount -match "2")
            FbLog " PRODUCTO   : $($info.Product)"; FbLog " SERIAL     : $serial"; FbLog " BOOTLOADER : $($info.VersionBoot)"
            FbLog " BL STATUS  : $blStr"; if($info.Anti -ne "?"){FbLog " ANTI-ROLLBACK: $($info.Anti)"}
            FbLog " SLOTS A/B  : $(if($hasAB){'SI (2 slots)'}else{'NO'})"; if($hasAB){FbLog " SLOT ACTIVO: $($info.CurrentSlot)"}
            FbLog ""; FbLog "[OK] LECTURA FASTBOOT COMPLETADA"
            $Global:lblModo.Text="MODO : FASTBOOT"; $Global:lblModo.ForeColor=[System.Drawing.Color]::Yellow
            $Global:lblDisp.Text="DISPOSITIVO : $($info.Product)"; $Global:lblSerial.Text="SERIAL : $serial"
            $Global:lblFRP.Text="BL : $blStr"; $Global:lblFRP.ForeColor=if($blU){[System.Drawing.Color]::Lime}else{[System.Drawing.Color]::Red}
        } catch {FbLog "[!] Error: $_"}
    } elseif($modo -eq "sideload"){
        FbLog " Equipo en modo ADB Sideload."; FbLog " Para flashear: adb sideload <archivo.zip>"
        $Global:lblModo.Text="MODO : SIDELOAD"; $Global:lblModo.ForeColor=[System.Drawing.Color]::Magenta
    }
    $btn.Enabled=$true; $btn.Text="LEER INFO DINAMICO"
})

# VER SLOT, VER ANTI-ROLLBACK, VER CUENTA MI - handlers compactos (logica identica al original)
$fbBtnSlotVer.Add_Click({
    $btn=$fbBtnSlotVer; $btn.Enabled=$false; $btn.Text="LEYENDO..."
    [System.Windows.Forms.Application]::DoEvents()
    try {
        $modo=Detect-DeviceMode; FbLog ""; FbLog "=== VER SLOT ACTIVO ==="
        if($modo -eq "adb"){
            $slotProp=SafeShellXu "getprop ro.boot.slot_suffix"; $slotCount=SafeShellXu "getprop ro.boot.slot_count"; if(-not $slotCount){$slotCount="1"}
            FbLog " VIA ADB | SLOT: $(if($slotProp){$slotProp.ToUpper()}else{'N/A (slot unico)'}) | TOTAL: $slotCount"
        } elseif($modo -eq "fastboot"){
            if(-not(Check-Fastboot)){return}
            $raw=Invoke-Fastboot "getvar current-slot"; $rawC=Invoke-Fastboot "getvar slot-count"
            $sa="?"; foreach($ln in ($raw -split "`n")){if($ln -imatch "current-slot\s*:\s*(.+)"){$sa=$Matches[1].Trim();break}}
            $sc="?"; foreach($ln in ($rawC -split "`n")){if($ln -imatch "slot-count\s*:\s*(.+)"){$sc=$Matches[1].Trim();break}}
            FbLog " VIA FASTBOOT | SLOT ACTIVO: $($sa.ToUpper()) | TOTAL SLOTS: $sc"
        } else {FbLog "[!] Sin dispositivo conectado."; return}
        FbLog "[OK] Consulta completada."
    } catch {FbLog "[!] Error: $_"}
    finally {$btn.Enabled=$true;$btn.Text="VER SLOT ACTIVO"}
})

$fbBtnAntiRB.Add_Click({
    $btn=$fbBtnAntiRB; $btn.Enabled=$false; $btn.Text="LEYENDO..."
    [System.Windows.Forms.Application]::DoEvents()
    try {
        $modo=Detect-DeviceMode; FbLog ""; FbLog "=== VER ANTI-ROLLBACK ==="
        if($modo -eq "adb"){
            $a1=SafeShellXu "getprop ro.boot.anti_version"; $a2=SafeShellXu "getprop ro.boot.anti"
            $av=if($a1){$a1}elseif($a2){$a2}else{"No disponible"}
            FbLog " VIA ADB | ANTI-ROLLBACK: $av"; FbLog " BOOT STATE: $(SafeShellXu 'getprop ro.boot.verifiedbootstate')"
        } elseif($modo -eq "fastboot"){
            if(-not(Check-Fastboot)){return}
            $raw=Invoke-Fastboot "getvar anti"; $av="No disponible"
            foreach($ln in ($raw -split "`n")){$l=$ln -replace "^\(bootloader\)\s*","" -replace "^INFO\s*","";if($l -imatch "^anti\s*:\s*(.+)"){$av=$Matches[1].Trim();break}}
            FbLog " VIA FASTBOOT | ANTI-ROLLBACK: $av"
        } else {FbLog "[!] Sin dispositivo."; return}
        FbLog ""; FbLog " ROM con Anti MAYOR al dispositivo = no flasheable."; FbLog " ROM con Anti MENOR = riesgo de brick."
        FbLog "[OK] Consulta completada."
    } catch {FbLog "[!] Error: $_"}
    finally {$btn.Enabled=$true;$btn.Text="VER A/R ANTI-ROLLBACK"}
})

$fbBtnMiAccount.Add_Click({
    $btn=$fbBtnMiAccount; $btn.Enabled=$false; $btn.Text="LEYENDO..."
    [System.Windows.Forms.Application]::DoEvents()
    try {
        $modo=Detect-DeviceMode; FbLog ""; FbLog "=== VER ESTADO MI ACCOUNT ==="
        if($modo -eq "adb"){
            $fd=SafeShellXu "settings get global find_device_enabled"; $msa=SafeShellXu "persist.sys.miui_msa_globle_login"
            FbLog " Find Device: $fd (1=ACTIVO)"; FbLog " MSA Login: $msa"
            $fPkg=SafeShellXu "pm list packages | grep com.miui.find"; FbLog " Find Device App: $(if($fPkg){'PRESENTE'}else{'NO PRESENTE'})"
            FbLog ""; FbLog " Si Find Device ACTIVO + cuenta vinculada = equipo tiene bloqueo Mi Account"
        } elseif($modo -eq "fastboot"){
            if(-not(Check-Fastboot)){return}
            $raw=Invoke-Fastboot "getvar all"; $miL="DESCONOCIDO"
            foreach($ln in ($raw -split "`n")){$l=$ln -replace "^\(bootloader\)\s*","";if($l -imatch "mi-locked\s*:\s*(.+)"){$miL=$Matches[1].Trim();break}}
            FbLog " VIA FASTBOOT | MI LOCKED: $miL"; FbLog " yes=con bloqueo | no=sin bloqueo"
        } else {FbLog "[!] Sin dispositivo."; return}
        FbLog "[OK] Consulta completada."
    } catch {FbLog "[!] Error: $_"}
    finally {$btn.Enabled=$true;$btn.Text="VER ESTADO CUENTA MI"}
})

#==========================================================================
# BLOQUE 2 - HANDLERS
#==========================================================================
$ctxSlotCambiar=New-Object System.Windows.Forms.ContextMenuStrip
$ctxSlotCambiar.BackColor=[System.Drawing.Color]::FromArgb(28,28,28); $ctxSlotCambiar.ForeColor=[System.Drawing.Color]::Orange
$ctxSlotCambiar.Font=New-Object System.Drawing.Font("Segoe UI",9,[System.Drawing.FontStyle]::Bold)
$slotCamA=$ctxSlotCambiar.Items.Add("Cambiar a SLOT A (set_active a)"); $slotCamA.ForeColor=[System.Drawing.Color]::Cyan; $slotCamA.Font=New-Object System.Drawing.Font("Segoe UI",9,[System.Drawing.FontStyle]::Bold)
$slotCamB=$ctxSlotCambiar.Items.Add("Cambiar a SLOT B (set_active b)"); $slotCamB.ForeColor=[System.Drawing.Color]::Lime; $slotCamB.Font=New-Object System.Drawing.Font("Segoe UI",9,[System.Drawing.FontStyle]::Bold)
$fbBtnCambiarSlot.Add_Click({$ctxSlotCambiar.Show($fbBtnCambiarSlot,0,$fbBtnCambiarSlot.Height)})
$slotCamA.Add_Click({if(-not(Check-Fastboot)){return};$fbBtnCambiarSlot.Enabled=$false;$fbBtnCambiarSlot.Text="CAMBIANDO...";[System.Windows.Forms.Application]::DoEvents();FbLog "";FbLog "[*] === CAMBIAR SLOT -> A ===";$ec=Invoke-FastbootLive "set_active a";if($ec -eq 0){FbLog "[OK] Slot A activado."}else{FbLog "[!] Error cod: $ec"};$fbBtnCambiarSlot.Enabled=$true;$fbBtnCambiarSlot.Text="CAMBIAR SLOT ACTIVO v"})
$slotCamB.Add_Click({if(-not(Check-Fastboot)){return};$fbBtnCambiarSlot.Enabled=$false;$fbBtnCambiarSlot.Text="CAMBIANDO...";[System.Windows.Forms.Application]::DoEvents();FbLog "";FbLog "[*] === CAMBIAR SLOT -> B ===";$ec=Invoke-FastbootLive "set_active b";if($ec -eq 0){FbLog "[OK] Slot B activado."}else{FbLog "[!] Error cod: $ec"};$fbBtnCambiarSlot.Enabled=$true;$fbBtnCambiarSlot.Text="CAMBIAR SLOT ACTIVO v"})

$fbBtnFixSys.Add_Click({
    $btn=$fbBtnFixSys; if(-not(Check-Fastboot)){return}
    $cf=[System.Windows.Forms.MessageBox]::Show("FIX SYSTEM DESTROYED`n`nEjecuta: fastboot oem erase-vb-index`n`nContinuar?","FIX SYSTEM DESTROYED","YesNo","Warning")
    if($cf -ne "Yes"){FbLog "[~] Cancelado.";return}; $btn.Enabled=$false;$btn.Text="EJECUTANDO..."
    [System.Windows.Forms.Application]::DoEvents(); FbLog "";FbLog "[*] === FIX SYSTEM DESTROYED ==="
    $ec=Invoke-FastbootLive "oem erase-vb-index"
    if($ec -eq 0){FbLog "[OK] Completado. Reinicia el equipo."}else{FbLog "[!] Error cod: $ec - puede no estar soportado en este modelo."}
    $btn.Enabled=$true;$btn.Text="FIX SYSTEM DESTROYED"
})

$fbBtnBorrarEFS.Add_Click({
    $btn=$fbBtnBorrarEFS; if(-not(Check-Fastboot)){return}
    $cf=[System.Windows.Forms.MessageBox]::Show("BORRAR EFS`n`nBorrara: fsg, modemst1, modemst2`n`nEsto borra IMEI y calibracion de modem.`nSolo si vas a restaurar un backup de EFS.`n`nConfirmar?","BORRAR EFS","YesNo","Stop")
    if($cf -ne "Yes"){FbLog "[~] Cancelado.";return}
    $cf2=[System.Windows.Forms.MessageBox]::Show("SEGUNDA CONFIRMACION`n`nEsta operacion ES IRREVERSIBLE sin backup.`n`nSeguro?","CONFIRMACION FINAL","YesNo","Warning")
    if($cf2 -ne "Yes"){FbLog "[~] Cancelado.";return}
    $btn.Enabled=$false;$btn.Text="BORRANDO EFS..."; [System.Windows.Forms.Application]::DoEvents()
    FbLog "";FbLog "[*] === BORRAR EFS ==="
    foreach($part in @("fsg","modemst1","modemst2")){FbLog "[~] Borrando: $part";$ec=Invoke-FastbootLive "erase $part";if($ec -eq 0){FbLog "[OK] $part borrada."}else{FbLog "[!] Error $part (cod: $ec)"};FbLog ""}
    FbLog "[i] Sin EFS valido el equipo no tendra IMEI ni senal."
    $btn.Enabled=$true;$btn.Text="BORRAR EFS"
})

$fbBtnPartMgr.Add_Click({
    $btn=$fbBtnPartMgr; if(-not(Check-Fastboot)){return}
    Add-Type -AssemblyName Microsoft.VisualBasic -EA SilentlyContinue
    FbLog "";FbLog "=== BORRAR / ESCRIBIR PARTICION ==="
    $partName=[Microsoft.VisualBasic.Interaction]::InputBox("Particion a borrar o flashear:`n(ej: userdata, cache, vendor, system, boot...)","NOMBRE PARTICION","userdata")
    if(-not $partName){FbLog "[~] Cancelado.";return}
    $accion=[System.Windows.Forms.MessageBox]::Show("Particion: $partName`n`n[SI] = BORRAR (erase)`n[NO] = FLASHEAR (flash con archivo .img)","ACCION","YesNo","Question")
    if($accion -eq "Yes"){
        FbLog "[~] Borrando particion: $partName";$ec=Invoke-FastbootLive "erase $partName"
        if($ec -eq 0){FbLog "[OK] $partName borrada."}else{FbLog "[!] Error (cod: $ec)"}
    } else {
        $fd=New-Object System.Windows.Forms.OpenFileDialog;$fd.Filter="IMG (*.img)|*.img|Todos|*.*"
        if($fd.ShowDialog() -ne "OK"){FbLog "[~] Cancelado.";return}
        FbLog "[~] Flasheando $partName con: $([System.IO.Path]::GetFileName($fd.FileName))"
        $ec=Invoke-FastbootLive "flash $partName `"$($fd.FileName)`""
        if($ec -eq 0){FbLog "[OK] $partName flasheada."}else{FbLog "[!] Error (cod: $ec)"}
    }
})

#==========================================================================
# BLOQUE 3 - HANDLERS (existentes sin cambios)
#==========================================================================
$fbBtnActivarDiag.Add_Click({
    $btn=$fbBtnActivarDiag; $btn.Enabled=$false; $btn.Text="EJECUTANDO..."
    [System.Windows.Forms.Application]::DoEvents()

    $Global:logFb.Clear()
    FbLog "=============================================="
    FbLog "   ACTIVAR DIAG XIAOMI  -  RNX TOOL PRO"
    FbLog "   $(Get-Date -Format 'dd/MM/yyyy  HH:mm:ss')"
    FbLog "=============================================="
    FbLog ""

    if (-not (Check-ADB)) {
        FbLog "[!] Sin dispositivo ADB conectado."
        $btn.Enabled = $true; $btn.Text = "ACTIVAR DIAG"; return
    }

    # Leer info del dispositivo
    $diagModel  = (& adb shell getprop ro.product.model      2>$null).Trim()
    $diagBrand  = (& adb shell getprop ro.product.brand      2>$null).Trim().ToUpper()
    $diagAndro  = (& adb shell getprop ro.build.version.release 2>$null).Trim()
    $diagMiui   = (& adb shell getprop ro.miui.ui.version.name  2>$null).Trim()
    $diagHyper  = (& adb shell getprop ro.mi.os.version.incremental 2>$null).Trim()
    $diagSerial = (& adb get-serialno 2>$null).Trim()

    FbLog "[+] Dispositivo : $diagBrand  $diagModel"
    FbLog "[+] Android     : $diagAndro"
    if ($diagMiui  -ne "") { FbLog "[+] MIUI/HyperOS: $diagMiui" }
    if ($diagHyper -ne "") { FbLog "[+] HyperOS ver : $diagHyper" }
    FbLog "[+] Serial      : $diagSerial"
    FbLog ""

    # Bloquear si no es Xiaomi
    if ($diagBrand -notmatch "XIAOMI|REDMI|POCO") {
        FbLog "[!] ERROR: Este dispositivo es $diagBrand - no es compatible."
        FbLog "[!] midiag.apk usa firma de sistema Xiaomi (android.uid.system)"
        FbLog "[!] y solo puede instalarse en dispositivos Xiaomi/Redmi/Poco."
        FbLog ""
        FbLog "[~] Conecta un dispositivo Xiaomi, Redmi o Poco para usar esta funcion."
        $btn.Enabled = $true; $btn.Text = "ACTIVAR DIAG"; return
    }

    # Buscar midiag.apk en tools\
    $midiagApkName   = "midiag.apk"
    $midiagToolsPath = Join-Path $script:TOOLS_DIR $midiagApkName
    FbLog "[~] Buscando $midiagApkName en: $midiagToolsPath"
    $midiagPath = if (Test-Path $midiagToolsPath -EA SilentlyContinue) { $midiagToolsPath } else { $null }
    if ($midiagPath) {
        FbLog "[+] midiag.apk encontrado en tools\"
    } else {
        FbLog "[~] No encontrado en tools\ -> se pedira seleccion manual."
    }

    # Verificar si MiDiag ya esta instalada en el dispositivo
    FbLog "[~] Verificando si MiDiag ya esta instalada en el equipo..."
    $midiagInstalled = $false
    $midiagPkg = "com.longcheertel.midtest"
    $pkgCheck = (& adb shell "pm list packages $midiagPkg 2>/dev/null" 2>$null) -join ""
    if ($pkgCheck -imatch $midiagPkg) {
        $midiagInstalled = $true
        FbLog "[+] MiDiag ya esta instalada -> omitiendo instalacion."
    } else {
        FbLog "[~] MiDiag no encontrada -> procediendo a instalar..."
        if (-not $midiagPath) {
            FbLog "[~] midiag.apk no encontrado en rutas predeterminadas."
            FbLog "[~] Selecciona manualmente el archivo midiag.apk ..."
            $fdDiag = New-Object System.Windows.Forms.OpenFileDialog
            $fdDiag.Filter = "MiDiag APK (*.apk)|*.apk|Todos|*.*"
            $fdDiag.Title  = "Selecciona midiag.apk"
            if ($fdDiag.ShowDialog() -ne "OK") {
                FbLog "[~] Cancelado."
                $btn.Enabled = $true; $btn.Text = "ACTIVAR DIAG"; return
            }
            $midiagPath = $fdDiag.FileName
        }
        FbLog "[+] APK: $midiagPath"
        FbLog "[~] Instalando midiag.apk via ADB..."

        $psiDiag = New-Object System.Diagnostics.ProcessStartInfo
        $psiDiag.FileName               = "adb"
        $psiDiag.Arguments              = "install -r `"$midiagPath`""
        $psiDiag.RedirectStandardOutput = $true
        $psiDiag.RedirectStandardError  = $true
        $psiDiag.UseShellExecute        = $false
        $psiDiag.CreateNoWindow         = $true
        $pDiag = New-Object System.Diagnostics.Process
        $pDiag.StartInfo = $psiDiag; $pDiag.Start() | Out-Null
        $outDiag = $pDiag.StandardOutput.ReadToEnd()
        $errDiag = $pDiag.StandardError.ReadToEnd()
        $pDiag.WaitForExit()
        $combDiag = ($outDiag + "`n" + $errDiag).Trim()
        foreach ($line in ($combDiag -split "`n")) {
            $l = $line.Trim(); if ($l) { FbLog "    $l" }
        }
        FbLog ""
        if ($combDiag -imatch "Success") {
            FbLog "[OK] MiDiag instalada correctamente."
            $midiagInstalled = $true
        } else {
            FbLog "[!] Error al instalar MiDiag. Verifica el APK e intenta de nuevo."
            $btn.Enabled = $true; $btn.Text = "ACTIVAR DIAG"; return
        }
    }

    FbLog ""

    # Lanzar actividad DIAG en el dispositivo
    if ($midiagInstalled) {
        FbLog "[~] Lanzando MiDiag en el equipo..."
        & adb shell "am start -n com.longcheertel.midtest/com.longcheertel.midtest.Diag" 2>$null | Out-Null
        Start-Sleep -Milliseconds 1500
        FbLog "[+] Comando DIAG enviado al equipo."
        FbLog ""
        FbLog "=============================================="
        FbLog "  PASOS SIGUIENTES:"
        FbLog "=============================================="
        FbLog ""
        FbLog "  [1]  El equipo deberia reiniciarse en modo DIAG"
        FbLog "       (puede tardar 5-15 segundos)."
        FbLog ""
        FbLog "  [2]  En Windows, abre el Administrador de Dispositivos:"
        FbLog "       -> Tecla Win + X -> Administrador de dispositivos"
        FbLog "       -> Busca en: Puertos (COM y LPT)"
        FbLog "       -> Debe aparecer: Qualcomm HS-USB QDLoader 9008"
        FbLog "          o similar con COM port asignado."
        FbLog ""
        FbLog "  [3]  Si NO aparece el puerto:"
        FbLog "       a) Desconecta y reconecta el cable USB"
        FbLog "       b) Espera 10 segundos y revisa de nuevo"
        FbLog "       c) Si persiste, presiona de nuevo ACTIVAR DIAG"
        FbLog "          para re-ejecutar el comando."
        FbLog ""
        FbLog "  [4]  Si el driver no esta instalado, Windows mostrara"
        FbLog "       el dispositivo como desconocido. Instala:"
        FbLog "       Qualcomm HS-USB QDLoader 9008 Driver"
        FbLog "       (disponible en paquetes de Xiaomi Flash Tool)"
        FbLog ""
        FbLog "=============================================="

        # Abrir Administrador de Dispositivos automaticamente
        FbLog "[~] Abriendo Administrador de Dispositivos de Windows..."
        try {
            Start-Process "devmgmt.msc" -ErrorAction SilentlyContinue
            FbLog "[+] Administrador de Dispositivos abierto."
        } catch {
            FbLog "[~] No se pudo abrir devmgmt.msc automaticamente."
            FbLog "[~] Abrelo manualmente: Win+X -> Administrador de dispositivos"
        }

        FbLog ""
        FbLog "[OK] Proceso DIAG ejecutado. Verifica el puerto en el Adm. de Dispositivos."
        $Global:lblStatus.Text = "  RNX TOOL PRO v2.3  |  DIAG EJECUTADO  |  $diagModel"
    }

    $btn.Enabled = $true; $btn.Text = "ACTIVAR DIAG"
})

$fbBtnDebloat.Add_Click({
    $btn=$fbBtnDebloat; $btn.Enabled=$false;$btn.Text="CARGANDO..."
    [System.Windows.Forms.Application]::DoEvents(); FbLog "";FbLog "=== DEBLOAT XIAOMI ==="
    if(-not(Check-ADB)){FbLog "[!] Sin ADB.";$btn.Enabled=$true;$btn.Text="DEBLOAT XIAOMI";return}
    $bloatPkgs=@("com.miui.analytics","com.xiaomi.mipicks","com.miui.msa.global","com.miui.yellowpage","com.miui.cleanmaster","com.miui.videoplayer","com.miui.weather2","com.xiaomi.glgm","com.miui.player","com.miui.bugreport","com.miui.fm","com.milink.service","com.miui.voiceassist","com.xiaomi.joyose","com.miui.daemon")
    FbLog "[~] Paquetes bloatware a remover: $($bloatPkgs.Count)"; FbLog ""
    $rem=0;$fail=0
    foreach($pkg in $bloatPkgs){
        $r=& adb shell "pm uninstall -k --user 0 $pkg" 2>$null
        if("$r".Trim() -eq "Success"){FbLog " [OK] $pkg";$rem++}else{FbLog " [-] $pkg (no presente o error)";$fail++}
    }
    FbLog "";FbLog "[+] Removidos: $rem | No presentes: $fail";FbLog "[OK] Debloat completado."
    $btn.Enabled=$true;$btn.Text="DEBLOAT XIAOMI"
})

$fbBtnXiaoUtils.Add_Click({
    $btn=$fbBtnXiaoUtils;$btn.Enabled=$false;$btn.Text="BUSCANDO..."
    [System.Windows.Forms.Application]::DoEvents(); FbLog "";FbLog "=== XIAOMI IMEI TOOLS ==="
    $xiaoExe=$null
    foreach($c in @((Join-Path $script:TOOLS_DIR "XiaomiIMEITools.exe"),(Join-Path $script:TOOLS_DIR "Xiaomi_IMEI_Tools.exe"),(Join-Path $script:TOOLS_DIR "xiaomi\XiaomiIMEITools.exe"))){if(Test-Path $c -EA SilentlyContinue){$xiaoExe=$c;break}}
    if($xiaoExe){FbLog "[+] Encontrado: $xiaoExe";try{Start-Process $xiaoExe;FbLog "[OK] Xiaomi IMEI Tools abierto"}catch{FbLog "[!] Error: $_"}}
    else{FbLog "[!] XiaomiIMEITools.exe no encontrado en tools\";FbLog "[~] Coloca XiaomiIMEITools.exe en la carpeta tools\"
        $resp=[System.Windows.Forms.MessageBox]::Show("XiaomiIMEITools.exe no encontrado.`nAbrir sitio de descarga?","No encontrado","YesNo","Information")
        if($resp -eq "Yes"){Start-Process "https://xiaomitool.com/"}
    }
    $btn.Enabled=$true;$btn.Text="XIAOMI IMEI TOOLS"
})

$fbBtnFirmDL.Add_Click({
    $btn=$fbBtnFirmDL; $btn.Enabled=$false; $btn.Text="ABRIENDO..."
    [System.Windows.Forms.Application]::DoEvents()
    FbLog ""; FbLog "=============================================="
    FbLog "   DESCARGA DE FIRMWARES XIAOMI  |  RNX TOOL PRO"
    FbLog "   $(Get-Date -Format 'dd/MM/yyyy  HH:mm:ss')"
    FbLog "=============================================="
    FbLog ""

    # Pre-detectar dispositivo ADB
    $autoModel=""; $autoCodename=""; $autoRegion=""; $autoMiui=""
    $modo=Detect-DeviceMode
    if ($modo -eq "adb") {
        $autoModel    = SafeShellXu "getprop ro.product.model"
        $autoCodename = (SafeShellXu "getprop ro.product.device").ToLower().Trim()
        $autoRegion   = SafeShellXu "getprop ro.miui.region"
        $autoMiui     = SafeShellXu "getprop ro.miui.ui.version.name"
        FbLog "[+] ADB detectado: $autoModel | codename: $autoCodename"
        if ($autoMiui)   { FbLog "[+] MIUI: $autoMiui" }
        if ($autoRegion) { FbLog "[+] Region: $autoRegion" }
    } else {
        FbLog "[~] Sin ADB. Usa el Modo 2 para busqueda manual."
    }
    FbLog ""

    Add-Type -AssemblyName System.Windows.Forms -EA SilentlyContinue

    $frmFW = New-Object System.Windows.Forms.Form
    $frmFW.Text = "Xiaomi Firmware Downloader - mifirm.net  |  RNX TOOL PRO"
    $frmFW.ClientSize = New-Object System.Drawing.Size(980,680)
    $frmFW.BackColor  = [System.Drawing.Color]::FromArgb(14,14,22)
    $frmFW.FormBorderStyle = "Sizable"; $frmFW.StartPosition = "CenterScreen"
    $frmFW.MinimumSize = New-Object System.Drawing.Size(780,520)

    $lbHFW=New-Object Windows.Forms.Label; $lbHFW.Text="  XIAOMI FIRMWARE DOWNLOADER  |  mifirm.net"
    $lbHFW.Location=New-Object System.Drawing.Point(0,0); $lbHFW.Size=New-Object System.Drawing.Size(980,34)
    $lbHFW.BackColor=[System.Drawing.Color]::FromArgb(255,100,0); $lbHFW.ForeColor=[System.Drawing.Color]::White
    $lbHFW.Font=New-Object System.Drawing.Font("Segoe UI",11,[System.Drawing.FontStyle]::Bold); $lbHFW.TextAlign="MiddleLeft"; $frmFW.Controls.Add($lbHFW)

    $pnlCtrl=New-Object Windows.Forms.Panel; $pnlCtrl.Location=New-Object System.Drawing.Point(0,34)
    $pnlCtrl.Size=New-Object System.Drawing.Size(980,80); $pnlCtrl.BackColor=[System.Drawing.Color]::FromArgb(20,20,32); $frmFW.Controls.Add($pnlCtrl)

    # MODO 1: ADB Auto
    $lbM1=New-Object Windows.Forms.Label; $lbM1.Text="MODO 1 - ADB:"
    $lbM1.Location=New-Object System.Drawing.Point(10,8); $lbM1.Size=New-Object System.Drawing.Size(100,18)
    $lbM1.ForeColor=[System.Drawing.Color]::Lime; $lbM1.Font=New-Object System.Drawing.Font("Segoe UI",8.5,[System.Drawing.FontStyle]::Bold); $pnlCtrl.Controls.Add($lbM1)

    $lbAutoFW=New-Object Windows.Forms.Label
    $lbAutoFW.Text=if($autoCodename){"$autoModel  [$autoCodename]"}else{"(sin dispositivo ADB)"}
    $lbAutoFW.Location=New-Object System.Drawing.Point(116,8); $lbAutoFW.Size=New-Object System.Drawing.Size(320,18)
    $lbAutoFW.ForeColor=if($autoCodename){[System.Drawing.Color]::Lime}else{[System.Drawing.Color]::FromArgb(120,120,140)}
    $lbAutoFW.Font=New-Object System.Drawing.Font("Consolas",8.5,[System.Drawing.FontStyle]::Bold); $pnlCtrl.Controls.Add($lbAutoFW)

    $btnAutoNav=New-Object Windows.Forms.Button; $btnAutoNav.Text="IR A MIFIRM (AUTO)"
    $btnAutoNav.Location=New-Object System.Drawing.Point(444,4); $btnAutoNav.Size=New-Object System.Drawing.Size(180,28)
    $btnAutoNav.FlatStyle="Flat"; $btnAutoNav.ForeColor=[System.Drawing.Color]::Lime
    $btnAutoNav.FlatAppearance.BorderColor=[System.Drawing.Color]::Lime; $btnAutoNav.BackColor=[System.Drawing.Color]::FromArgb(10,40,10)
    $btnAutoNav.Font=New-Object System.Drawing.Font("Segoe UI",8,[System.Drawing.FontStyle]::Bold); $btnAutoNav.Enabled=[bool]$autoCodename; $pnlCtrl.Controls.Add($btnAutoNav)

    $btnAdbRefresh=New-Object Windows.Forms.Button; $btnAdbRefresh.Text="RELEER ADB"
    $btnAdbRefresh.Location=New-Object System.Drawing.Point(632,4); $btnAdbRefresh.Size=New-Object System.Drawing.Size(110,28)
    $btnAdbRefresh.FlatStyle="Flat"; $btnAdbRefresh.ForeColor=[System.Drawing.Color]::Cyan
    $btnAdbRefresh.FlatAppearance.BorderColor=[System.Drawing.Color]::Cyan; $btnAdbRefresh.BackColor=[System.Drawing.Color]::FromArgb(10,30,40)
    $btnAdbRefresh.Font=New-Object System.Drawing.Font("Segoe UI",8,[System.Drawing.FontStyle]::Bold); $pnlCtrl.Controls.Add($btnAdbRefresh)

    $lbSep=New-Object Windows.Forms.Label; $lbSep.Location=New-Object System.Drawing.Point(8,36); $lbSep.Size=New-Object System.Drawing.Size(960,1)
    $lbSep.BackColor=[System.Drawing.Color]::FromArgb(50,50,70); $pnlCtrl.Controls.Add($lbSep)

    # MODO 2: Manual
    $lbM2=New-Object Windows.Forms.Label; $lbM2.Text="MODO 2 - MANUAL:"
    $lbM2.Location=New-Object System.Drawing.Point(10,46); $lbM2.Size=New-Object System.Drawing.Size(120,18)
    $lbM2.ForeColor=[System.Drawing.Color]::FromArgb(255,180,40); $lbM2.Font=New-Object System.Drawing.Font("Segoe UI",8.5,[System.Drawing.FontStyle]::Bold); $pnlCtrl.Controls.Add($lbM2)

    $txCodename=New-Object Windows.Forms.TextBox; $txCodename.Location=New-Object System.Drawing.Point(136,43); $txCodename.Size=New-Object System.Drawing.Size(180,24)
    $txCodename.BackColor=[System.Drawing.Color]::FromArgb(28,28,45); $txCodename.ForeColor=[System.Drawing.Color]::White
    $txCodename.BorderStyle="FixedSingle"; $txCodename.Font=New-Object System.Drawing.Font("Consolas",9,[System.Drawing.FontStyle]::Bold)
    $txCodename.Text=if($autoCodename){$autoCodename}else{""}; $pnlCtrl.Controls.Add($txCodename)

    $lbCNHint=New-Object Windows.Forms.Label; $lbCNHint.Text="Ej: sweet / vayu / redmi+note+10+pro"
    $lbCNHint.Location=New-Object System.Drawing.Point(324,47); $lbCNHint.Size=New-Object System.Drawing.Size(240,16)
    $lbCNHint.ForeColor=[System.Drawing.Color]::FromArgb(90,90,110); $lbCNHint.Font=New-Object System.Drawing.Font("Segoe UI",7.5); $pnlCtrl.Controls.Add($lbCNHint)

    $btnManNav=New-Object Windows.Forms.Button; $btnManNav.Text="BUSCAR EN MIFIRM"
    $btnManNav.Location=New-Object System.Drawing.Point(572,42); $btnManNav.Size=New-Object System.Drawing.Size(170,28)
    $btnManNav.FlatStyle="Flat"; $btnManNav.ForeColor=[System.Drawing.Color]::FromArgb(255,180,40)
    $btnManNav.FlatAppearance.BorderColor=[System.Drawing.Color]::FromArgb(255,180,40); $btnManNav.BackColor=[System.Drawing.Color]::FromArgb(38,28,0)
    $btnManNav.Font=New-Object System.Drawing.Font("Segoe UI",8,[System.Drawing.FontStyle]::Bold); $pnlCtrl.Controls.Add($btnManNav)

    $btnHomeNav=New-Object Windows.Forms.Button; $btnHomeNav.Text="INICIO"
    $btnHomeNav.Location=New-Object System.Drawing.Point(750,42); $btnHomeNav.Size=New-Object System.Drawing.Size(80,28)
    $btnHomeNav.FlatStyle="Flat"; $btnHomeNav.ForeColor=[System.Drawing.Color]::Gray
    $btnHomeNav.FlatAppearance.BorderColor=[System.Drawing.Color]::FromArgb(70,70,70); $btnHomeNav.BackColor=[System.Drawing.Color]::FromArgb(25,25,35)
    $btnHomeNav.Font=New-Object System.Drawing.Font("Segoe UI",8,[System.Drawing.FontStyle]::Bold); $pnlCtrl.Controls.Add($btnHomeNav)

    # Barra URL
    $pnlNav=New-Object Windows.Forms.Panel; $pnlNav.Location=New-Object System.Drawing.Point(0,114)
    $pnlNav.Size=New-Object System.Drawing.Size(980,28); $pnlNav.BackColor=[System.Drawing.Color]::FromArgb(16,16,26); $frmFW.Controls.Add($pnlNav)

    $lbURL=New-Object Windows.Forms.Label; $lbURL.Text="URL:"
    $lbURL.Location=New-Object System.Drawing.Point(6,7); $lbURL.Size=New-Object System.Drawing.Size(32,16)
    $lbURL.ForeColor=[System.Drawing.Color]::FromArgb(100,100,120); $lbURL.Font=New-Object System.Drawing.Font("Segoe UI",7.5); $pnlNav.Controls.Add($lbURL)

    $txURL=New-Object Windows.Forms.TextBox; $txURL.Location=New-Object System.Drawing.Point(42,4); $txURL.Size=New-Object System.Drawing.Size(860,20)
    $txURL.BackColor=[System.Drawing.Color]::FromArgb(20,20,32); $txURL.ForeColor=[System.Drawing.Color]::FromArgb(140,140,160)
    $txURL.BorderStyle="None"; $txURL.Font=New-Object System.Drawing.Font("Consolas",8); $txURL.ReadOnly=$true; $pnlNav.Controls.Add($txURL)

    # WebBrowser embebido - navega directamente en mifirm.net
    $wb=New-Object System.Windows.Forms.WebBrowser
    $wb.Location=New-Object System.Drawing.Point(0,142); $wb.Size=New-Object System.Drawing.Size(980,498)
    $wb.Anchor="Top,Bottom,Left,Right"; $wb.ScriptErrorsSuppressed=$true; $frmFW.Controls.Add($wb)

    $BASE_URL="https://mifirm.net"

    $wb.Add_Navigated({ $txURL.Text=$wb.Url.ToString(); FbLog "[nav] $($wb.Url)" })

    function NavFW($url) { $txURL.Text=$url; $wb.Navigate($url); FbLog "[~] $url" }

    $btnAutoNav.Add_Click({
        if (-not $autoCodename) { return }
        NavFW "$BASE_URL/devices/$autoCodename"
        FbLog "[+] Auto: $autoModel [$autoCodename]"
    })

    $btnAdbRefresh.Add_Click({
        $m2=Detect-DeviceMode
        if ($m2 -eq "adb") {
            $autoModel    = SafeShellXu "getprop ro.product.model"
            $autoCodename = (SafeShellXu "getprop ro.product.device").ToLower().Trim()
            $lbAutoFW.Text="$autoModel  [$autoCodename]"; $lbAutoFW.ForeColor=[System.Drawing.Color]::Lime
            $txCodename.Text=$autoCodename; $btnAutoNav.Enabled=$true
            FbLog "[+] ADB releido: $autoModel | $autoCodename"
        } else {
            $lbAutoFW.Text="(sin dispositivo ADB)"; $lbAutoFW.ForeColor=[System.Drawing.Color]::FromArgb(120,120,140)
            $btnAutoNav.Enabled=$false; FbLog "[~] No hay ADB."
        }
    })

    $btnManNav.Add_Click({
        $q=$txCodename.Text.Trim()
        if (-not $q) { [System.Windows.Forms.MessageBox]::Show("Ingresa un codename o modelo.","Aviso","OK","Warning")|Out-Null; return }
        $url=if($q -match "^[a-z0-9]+$"){"$BASE_URL/devices/$q"}else{"$BASE_URL/?s=$([Uri]::EscapeDataString($q))"}
        NavFW $url; FbLog "[+] Manual: $q"
    })

    $btnHomeNav.Add_Click({ NavFW $BASE_URL })
    $txCodename.Add_KeyDown({ if($_.KeyCode -eq "Return"){$btnManNav.PerformClick()} })

    $frmFW.Add_Resize({
        $wb.Size=New-Object System.Drawing.Size($frmFW.ClientSize.Width,($frmFW.ClientSize.Height-142))
        $pnlCtrl.Size=New-Object System.Drawing.Size($frmFW.ClientSize.Width,80)
        $pnlNav.Size=New-Object System.Drawing.Size($frmFW.ClientSize.Width,28)
        $txURL.Size=New-Object System.Drawing.Size($frmFW.ClientSize.Width-50,20)
        $lbHFW.Size=New-Object System.Drawing.Size($frmFW.ClientSize.Width,34)
    })

    if ($autoCodename) { NavFW "$BASE_URL/devices/$autoCodename"; FbLog "[+] Navegando a dispositivo detectado" }
    else               { NavFW $BASE_URL; FbLog "[i] Busca por codename Xiaomi (ej: sweet, vayu, alioth, marble)" }

    FbLog "[i] mifirm.net - Firmwares oficiales Xiaomi / Redmi / POCO"
    FbLog "[i] Descarga directo desde la interfaz embebida"

    $frmFW.Add_FormClosed({ $btn.Enabled=$true; $btn.Text="DESCARGA DE FIRMWARES" })
    $frmFW.ShowDialog() | Out-Null
})

#==========================================================================
# BLOQUE 4 - HANDLERS: PATCH MI ACCOUNT
#==========================================================================

# ---- MODEM MI ACCOUNT (traido desde 06_tab_generales.ps1) ----
$fbBtnModemMi.Add_Click({
    $btn=$fbBtnModemMi; $btn.Enabled=$false;$btn.Text="PROCESANDO..."
    [System.Windows.Forms.Application]::DoEvents()
    try {
        FbLog ""; FbLog "[*] ==========================================="
        FbLog "[*] MODEM MI ACCOUNT - RNX TOOL PRO"
        FbLog "[*] Renombrar cardapp.xxx -> 00000000000"
        FbLog "[*] ==========================================="
        FbLog "[~] Selecciona 1 o 2 archivos modem (modem.img / modem.bin)"
        FbLog "[~] Algunos Xiaomi traen modem_a y modem_b - selecciona ambos"
        $fd=New-Object System.Windows.Forms.OpenFileDialog
        $fd.Filter="Modem Image (*.img;*.bin)|*.img;*.bin|Todos|*.*"
        $fd.Title="Selecciona modem.img / modem.bin (CTRL para seleccionar 2)"
        $fd.Multiselect=$true
        if($fd.ShowDialog() -ne "OK"){FbLog "[~] Cancelado.";$btn.Enabled=$true;$btn.Text="PARCHAR MODEM A/B";return}
        $selectedFiles=$fd.FileNames
        if($selectedFiles.Count -eq 0){FbLog "[~] Sin archivos.";$btn.Enabled=$true;$btn.Text="PARCHAR MODEM A/B";return}
        if($selectedFiles.Count -gt 2){FbLog "[!] Max 2 archivos.";$btn.Enabled=$true;$btn.Text="PARCHAR MODEM A/B";return}
        FbLog "[+] Archivos: $($selectedFiles.Count)"
        foreach($f in $selectedFiles){FbLog " -> $([System.IO.Path]::GetFileName($f)) ($([math]::Round((Get-Item $f).Length/1MB,2)) MB)"}
        $stamp=Get-Date -Format "dd-MM-yyyy_HH-mm-ss"
        $backDir=[System.IO.Path]::Combine($script:SCRIPT_ROOT,"BACKUPS","MODEM_MI_ACCOUNT",$stamp)
        [ModemMiPatcher]::Run($selectedFiles,$backDir)
        $Global:_modemTimerFb=New-Object System.Windows.Forms.Timer; $Global:_modemTimerFb.Interval=500
        $Global:_modemTimerFb.Add_Tick({
            $msg=""; while([ModemMiPatcher]::Q.TryDequeue([ref]$msg)){FbLog $msg}
            if([ModemMiPatcher]::Done){$Global:_modemTimerFb.Stop();$Global:_modemTimerFb.Dispose();$btn.Enabled=$true;$btn.Text="PARCHAR MODEM A/B"}
        }); $Global:_modemTimerFb.Start()
    } catch {FbLog "[!] Error: $_";$btn.Enabled=$true;$btn.Text="PARCHAR MODEM A/B"}
})

# ---- PERSIST MI ACCOUNT (traido desde 06_tab_generales.ps1) ----
$fbBtnPersistMi.Add_Click({
    $btn=$fbBtnPersistMi; $btn.Enabled=$false;$btn.Text="PROCESANDO..."
    [System.Windows.Forms.Application]::DoEvents()
    try {
        FbLog ""; FbLog "[*] ==========================================="
        FbLog "[*] PERSIST MI ACCOUNT - RNX TOOL PRO"
        FbLog "[*] ==========================================="
        FbLog "[~] Selecciona el archivo persist.img..."
        $fd=New-Object System.Windows.Forms.OpenFileDialog
        $fd.Filter="Persist Image (*.img;*.bin)|*.img;*.bin|Todos|*.*"
        $fd.Title="Selecciona persist.img"
        if($fd.ShowDialog() -ne "OK"){FbLog "[~] Cancelado.";$btn.Enabled=$true;$btn.Text="PARCHAR PERSIST";return}
        $persistPath=$fd.FileName; $fn=[System.IO.Path]::GetFileName($persistPath)
        FbLog "[+] Archivo: $fn ($([math]::Round((Get-Item $persistPath).Length/1MB,2)) MB)"
        $stamp=Get-Date -Format "dd-MM-yyyy_HH-mm-ss"
        $backDir=[System.IO.Path]::Combine($script:SCRIPT_ROOT,"BACKUPS","PERSIST_MI_ACCOUNT",$stamp)
        [PersistMiPatcher]::Run($persistPath,$backDir)
        $Global:_persistTimerFb=New-Object System.Windows.Forms.Timer; $Global:_persistTimerFb.Interval=400
        $Global:_persistTimerFb.Add_Tick({
            $msg=""; while([PersistMiPatcher]::Q.TryDequeue([ref]$msg)){FbLog $msg}
            if([PersistMiPatcher]::Done){$Global:_persistTimerFb.Stop();$Global:_persistTimerFb.Dispose();$btn.Enabled=$true;$btn.Text="PARCHAR PERSIST"}
        }); $Global:_persistTimerFb.Start()
    } catch {FbLog "[!] Error: $_";$btn.Enabled=$true;$btn.Text="PARCHAR PERSIST"}
})

#==========================================================================
# HANDLERS G4 NUEVOS: VER ESTADO CUENTA MI + MI ACCOUNT EDL
#==========================================================================
$fbBtnVerMi.Add_Click({
    $btn=$fbBtnVerMi; $btn.Enabled=$false; $btn.Text="LEYENDO..."
    [System.Windows.Forms.Application]::DoEvents()
    try {
        $modo=Detect-DeviceMode; FbLog ""; FbLog "=== VER ESTADO MI ACCOUNT ==="
        if($modo -eq "adb"){
            $fd=SafeShellXu "settings get global find_device_enabled"; $msa=SafeShellXu "persist.sys.miui_msa_globle_login"
            FbLog " Find Device: $fd (1=ACTIVO)"; FbLog " MSA Login: $msa"
            $fPkg=SafeShellXu "pm list packages | grep com.miui.find"; FbLog " Find Device App: $(if($fPkg){'PRESENTE'}else{'NO PRESENTE'})"
            FbLog ""; FbLog " Si Find Device ACTIVO + cuenta vinculada = equipo tiene bloqueo Mi Account"
        } elseif($modo -eq "fastboot"){
            if(-not(Check-Fastboot)){return}
            $raw=Invoke-Fastboot "getvar all"; $miL="DESCONOCIDO"
            foreach($ln in ($raw -split "`n")){$l=$ln -replace "^\(bootloader\)\s*","";if($l -imatch "mi-locked\s*:\s*(.+)"){$miL=$Matches[1].Trim();break}}
            FbLog " VIA FASTBOOT | MI LOCKED: $miL"; FbLog " yes=con bloqueo | no=sin bloqueo"
        } else {FbLog "[!] Sin dispositivo."; return}
        FbLog "[OK] Consulta completada."
    } catch {FbLog "[!] Error: $_"}
    finally {$btn.Enabled=$true;$btn.Text="VER ESTADO CUENTA MI"}
})

# ---- PATCH MI ACCOUNT: MI ACCOUNT EDL (desde tab EDL) ----
$fbBtnMiEdl.Add_Click({
    $btn=$fbBtnMiEdl; $btn.Enabled=$false; $btn.Text="ANALIZANDO..."
    [System.Windows.Forms.Application]::DoEvents()
    FbLog ""; FbLog "=== MI ACCOUNT REMOVE VIA EDL ==="

    $edl=Get-EdlExe
    if (-not $edl) { FbLog "[!] edl.exe no encontrado."; $btn.Enabled=$true; $btn.Text="MI ACCOUNT EDL (TP)"; return }
    if (-not (Check-EdlDevice)) { $btn.Enabled=$true; $btn.Text="MI ACCOUNT EDL (TP)"; return }

    FbLog "[i] FLUJO MI ACCOUNT EDL:"
    FbLog "    1. Detectar dispositivo y modelo"
    FbLog "    2. Leer particiones persist y modem(s)"
    FbLog "    3. Parchear persist + modem con herramientas de tab Generales"
    FbLog "    4. Sobreescribir particiones parcheadas"
    FbLog ""
    FbLog "[~] PASO 1: Identificando dispositivo..."
    [System.Windows.Forms.Application]::DoEvents()

    $ldrArg = if ($script:EDL_ELF) { "--loader=`"$($script:EDL_ELF)`"" } else { "" }
    $resInfo = Run-Edl "getdevinfo $ldrArg" 15
    FbLog "    $($resInfo.out -replace '`n',' ')"

    # Leer GPT para encontrar persist y modem
    FbLog "[~] PASO 2: Buscando particiones persist y modem..."
    $resGpt = Run-Edl "printgpt $ldrArg" 20
    $persistPart=$null; $modemParts=@()
    foreach ($l in ($resGpt.out -split "`n")) {
        if ($l -imatch "^\s*(persist)\s") { $persistPart=$l.Trim().Split()[0] }
        if ($l -imatch "^\s*(modem[ab]?)\s") { $modemParts += $l.Trim().Split()[0] }
    }
    if (-not $persistPart) { $persistPart = "persist" }
    if ($modemParts.Count -eq 0) { $modemParts = @("modem") }
    FbLog "[+] Persist    : $persistPart"
    FbLog "[+] Modem(s)   : $($modemParts -join ', ')"
    FbLog ""

    $stamp  = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
    $wrkDir = Join-Path (Join-Path $script:SCRIPT_ROOT "BACKUPS") "MI_ACCOUNT_EDL\$stamp"
    New-Item $wrkDir -ItemType Directory -Force | Out-Null

    # Leer particiones
    FbLog "[~] PASO 3: Leyendo particiones al PC..."
    $readParts = @($persistPart) + $modemParts
    $readFiles = @{}
    foreach ($part in $readParts) {
        $outFile = Join-Path $wrkDir "$part.img"
        FbLog "    Leyendo: $part -> $outFile"
        $r = Run-Edl "r $part `"$outFile`" $ldrArg" 120
        if (Test-Path $outFile) {
            $sz=[math]::Round((Get-Item $outFile).Length/1MB,2)
            FbLog "    [OK] $part ($sz MB)"
            $readFiles[$part] = $outFile
        } else { FbLog "    [!] No se pudo leer $part" }
    }

    FbLog ""
    FbLog "[~] PASO 4: Abre el patcher de Mi Account (tab Generales) en las imagenes leidas:"
    foreach ($kv in $readFiles.GetEnumerator()) {
        FbLog "    $($kv.Key): $($kv.Value)"
    }
    FbLog ""
    FbLog "[~] Abriendo carpeta de trabajo..."
    Start-Process explorer.exe $wrkDir

    $resp = [System.Windows.Forms.MessageBox]::Show(
        "PASO 4 MANUAL`n`nArchivos leidos en:`n$wrkDir`n`nAhora:`n  1. Usa MODEM MI ACCOUNT (tab Generales) sobre modem.img`n  2. Usa PERSIST MI ACCOUNT (tab Generales) sobre persist.img`n  3. Cuando termines el parcheo, presiona OK para sobreescribir en el dispositivo",
        "MI ACCOUNT EDL - Paso manual","OK","Information")

    FbLog "[~] PASO 5: Sobreescribiendo particiones parcheadas..."
    foreach ($part in $readParts) {
        $patchFile = Join-Path $wrkDir "$part.img"
        if (Test-Path $patchFile) {
            FbLog "[~] Escribiendo: $part"
            $rW = Run-Edl "w $part `"$patchFile`" $ldrArg" 120
            if ($rW.ok) { FbLog "[OK] $part escrito" }
            else { FbLog "[~] ${part}: $($rW.out)" }
        }
    }
    FbLog ""
    FbLog "[OK] Proceso Mi Account EDL completado"
    FbLog "[~] Reinicia el dispositivo"
    $btn.Enabled=$true; $btn.Text="MI ACCOUNT EDL (TP)"
})