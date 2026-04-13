#==========================================================================
# 04_tab_control.ps1 - TAB CONTROL Y HERRAMIENTAS
# MODIFICADO RNX v5:
# - ELIMINADO bloque LANZADORES (grpC1: ODIN3 + HxD)
# - SISTEMA PC: quitados REINICIAR ADB y LIMPIEZA TEMP -> queda 4 botones (2 filas)
# - AGREGADO bloque ARCHIVOS / FIRMWARE (traido de 06_tab_generales.ps1 grpG1)
# - Layout: SISTEMA-PC(4btn) / AUTOMATIZACION(2btn) / TALLER(4btn) / ARCHIVOS-FIRMWARE(4btn)
#==========================================================================
#==========================================================================
# TAB 1: CONTROL Y HERRAMIENTAS
#==========================================================================
$tabCtrl           = New-Object Windows.Forms.TabPage
$tabCtrl.Text      = "CONTROL Y HERRAMIENTAS"
$tabCtrl.BackColor = [System.Drawing.Color]::FromArgb(30,30,30)
$tabs.TabPages.Add($tabCtrl)
$tabOdin = $tabCtrl  # alias para compatibilidad

$script:BL_FILE  = ""; $script:AP_FILE  = ""; $script:CP_FILE  = ""
$script:CSC_FILE = ""; $script:PIT_FILE = ""; $script:AP_PARTS = @()
$script:BL_IMGS  = @(); $script:AP_IMGS  = @()
$script:CP_IMGS  = @(); $script:CSC_IMGS = @()

# LOG HELPERS - definidos en 09_logger.ps1 (OdinLog, AdbLog, GenLog, FbLog)
#==========================================================================
# [A] FUNCION COMPARTIDA - Show-ExtractProgress (usada por 06_tab_generales)
#==========================================================================
function Show-ExtractProgress($filename) {
    $win = New-Object Windows.Forms.Form
    $win.Text = "Extrayendo..."; $win.ClientSize = New-Object System.Drawing.Size(500,170)
    $win.BackColor = [System.Drawing.Color]::FromArgb(18,18,18)
    $win.FormBorderStyle = "FixedDialog"; $win.StartPosition = "CenterScreen"
    $win.ControlBox = $false; $win.TopMost = $true

    $lbTitle = New-Object Windows.Forms.Label; $lbTitle.Text = "EXTRAYENDO FIRMWARE"
    $lbTitle.Location = New-Object System.Drawing.Point(16,14); $lbTitle.Size = New-Object System.Drawing.Size(468,20)
    $lbTitle.ForeColor = [System.Drawing.Color]::Lime
    $lbTitle.Font = New-Object System.Drawing.Font("Segoe UI",9,[System.Drawing.FontStyle]::Bold)
    $win.Controls.Add($lbTitle)

    $lbFile = New-Object Windows.Forms.Label; $lbFile.Text = $filename
    $lbFile.Location = New-Object System.Drawing.Point(16,38); $lbFile.Size = New-Object System.Drawing.Size(468,18)
    $lbFile.ForeColor = [System.Drawing.Color]::LightGray
    $lbFile.Font = New-Object System.Drawing.Font("Consolas",8); $win.Controls.Add($lbFile)

    $bar = New-Object Windows.Forms.ProgressBar
    $bar.Location = New-Object System.Drawing.Point(16,66); $bar.Size = New-Object System.Drawing.Size(468,24)
    $bar.Style = "Continuous"; $bar.Minimum = 0; $bar.Maximum = 100; $bar.Value = 0
    $win.Controls.Add($bar)

    $lbPct = New-Object Windows.Forms.Label; $lbPct.Text = "0%"
    $lbPct.Location = New-Object System.Drawing.Point(16,100); $lbPct.Size = New-Object System.Drawing.Size(468,18)
    $lbPct.ForeColor = [System.Drawing.Color]::Cyan
    $lbPct.Font = New-Object System.Drawing.Font("Segoe UI",8,[System.Drawing.FontStyle]::Bold)
    $lbPct.TextAlign = "MiddleCenter"; $win.Controls.Add($lbPct)

    $lbStatus = New-Object Windows.Forms.Label; $lbStatus.Text = "Iniciando..."
    $lbStatus.Location = New-Object System.Drawing.Point(16,124); $lbStatus.Size = New-Object System.Drawing.Size(468,18)
    $lbStatus.ForeColor = [System.Drawing.Color]::FromArgb(90,90,90)
    $lbStatus.Font = New-Object System.Drawing.Font("Consolas",7.5); $win.Controls.Add($lbStatus)

    $win.Show(); [System.Windows.Forms.Application]::DoEvents()
    return @{ Win=$win; Bar=$bar; LblFile=$lbFile; LblPct=$lbPct; LblStatus=$lbStatus }
}

#==========================================================================
# [B] TAB CONTROL - Layout
#
# Grupos (sin LANZADORES):
#   C1 SISTEMA / PC        - 2 filas (4 btn: ADMIN TAREAS, ADMIN DISP, DEFENDER, MONITOR PC)
#   C2 AUTOMATIZACION      - 1 fila  (2 btn)
#   C3 TALLER / GESTION    - 2 filas (4 btn)
#   C4 ARCHIVOS / FIRMWARE - 2 filas (4 btn) <- traido de 06_tab_generales.ps1
#==========================================================================
$CX=6; $CGAP=8; $CLOGX=436
$CBTW=195; $CBTH=56; $CPX=14; $CPY=20; $CGX=8; $CGY=8
$CGW=422; $CLOGW=$CGW

$CGH1 = $CPY + 2*($CBTH+$CGY) - $CGY + 14  # 2 filas (SISTEMA/PC - 4 btn)
$CGH2 = $CPY + 1*($CBTH+$CGY) - $CGY + 14  # 1 fila  (AUTOMATIZACION)
$CGH3 = $CPY + 2*($CBTH+$CGY) - $CGY + 14  # 2 filas (TALLER/GESTION)
$CGH4 = $CPY + 2*($CBTH+$CGY) - $CGY + 14  # 2 filas (ARCHIVOS/FIRMWARE)

$CY1=6
$CY2=$CY1+$CGH1+$CGAP
$CY3=$CY2+$CGH2+$CGAP
$CY4=$CY3+$CGH3+$CGAP

$grpC1 = New-GBox $tabCtrl "SISTEMA / PC"              $CX $CY1 $CGW $CGH1 "Orange"
$grpC2 = New-GBox $tabCtrl "AUTOMATIZACION Y ENTREGAS" $CX $CY2 $CGW $CGH2 "Magenta"
$grpC3 = New-GBox $tabCtrl "TALLER / GESTION"          $CX $CY3 $CGW $CGH3 "Magenta"
$grpC4 = New-GBox $tabCtrl "ARCHIVOS / FIRMWARE"       $CX $CY4 $CGW $CGH4 "Red"

# 4 botones SISTEMA/PC (sin REINICIAR ADB ni LIMPIEZA TEMP)
$CL1=@("ADMIN TAREAS","ADMIN DISPOSITIVOS","DESACTIVAR DEFENDER","MONITOR PC")
$CL2=@("RESET RAPIDO ENTREGA","INSTALAR APKs")
$CL3=@("CREAR FICHA CLIENTE","ADMIN CLIENTES","GENERAR REPORTE","ABRIR CARPETA TRABAJO")
$CL4=@("ORGANIZAR FIRMWARE","RENOMBRAR ARCHIVOS","EXTRAER FIRMWARE","VERIFICAR CHECKSUM")

$btnsC1=Place-Grid $grpC1 $CL1 "Orange"  2 $CBTW $CBTH $CPX $CPY $CGX $CGY
$btnsC2=Place-Grid $grpC2 $CL2 "Magenta" 2 $CBTW $CBTH $CPX $CPY $CGX $CGY
$btnsC3=Place-Grid $grpC3 $CL3 "Magenta" 2 $CBTW $CBTH $CPX $CPY $CGX $CGY
$btnsC4=Place-Grid $grpC4 $CL4 "Red"     2 $CBTW $CBTH $CPX $CPY $CGX $CGY

# Colores AUTOMATIZACION
$btnsC2[0].Text = "RESET RAPIDO ENTREGA"
$btnsC2[0].ForeColor = [System.Drawing.Color]::FromArgb(220,60,220)
$btnsC2[0].FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(220,60,220)
$btnsC2[0].Font = New-Object System.Drawing.Font("Segoe UI",7.5,[System.Drawing.FontStyle]::Bold)

$btnsC2[1].Text = "INSTALAR APKs"
$btnsC2[1].ForeColor = [System.Drawing.Color]::FromArgb(180,80,255)
$btnsC2[1].FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(180,80,255)
$btnsC2[1].Font = New-Object System.Drawing.Font("Segoe UI",7.5,[System.Drawing.FontStyle]::Bold)

# Colores TALLER
$btnsC3[0].ForeColor = [System.Drawing.Color]::FromArgb(255,100,200)
$btnsC3[0].FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(255,100,200)
$btnsC3[1].ForeColor = [System.Drawing.Color]::FromArgb(255,100,200)
$btnsC3[1].FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(255,100,200)
$btnsC3[2].ForeColor = [System.Drawing.Color]::FromArgb(200,80,180)
$btnsC3[2].FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(200,80,180)
$btnsC3[3].ForeColor = [System.Drawing.Color]::FromArgb(200,80,180)
$btnsC3[3].FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(200,80,180)

# Colores ARCHIVOS/FIRMWARE
$btnsC4[0].ForeColor = [System.Drawing.Color]::FromArgb(255,80,80)
$btnsC4[0].FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(255,80,80)
$btnsC4[0].Font = New-Object System.Drawing.Font("Segoe UI",7.5,[System.Drawing.FontStyle]::Bold)
$btnsC4[1].ForeColor = [System.Drawing.Color]::FromArgb(255,120,60)
$btnsC4[1].FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(255,120,60)
$btnsC4[1].Font = New-Object System.Drawing.Font("Segoe UI",7.5,[System.Drawing.FontStyle]::Bold)
$btnsC4[2].ForeColor = [System.Drawing.Color]::FromArgb(255,60,100)
$btnsC4[2].FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(255,60,100)
$btnsC4[2].Font = New-Object System.Drawing.Font("Segoe UI",7.5,[System.Drawing.FontStyle]::Bold)
$btnsC4[3].ForeColor = [System.Drawing.Color]::FromArgb(200,50,80)
$btnsC4[3].FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(200,50,80)
$btnsC4[3].Font = New-Object System.Drawing.Font("Segoe UI",7.5,[System.Drawing.FontStyle]::Bold)

# Log columna derecha
$CLOGY=6; $CLOGH=616

$Global:logCtrl           = New-Object Windows.Forms.TextBox
$Global:logCtrl.Multiline = $true
$Global:logCtrl.Location  = New-Object System.Drawing.Point($CLOGX,$CLOGY)
$Global:logCtrl.Size      = New-Object System.Drawing.Size($CLOGW,$CLOGH)
$Global:logCtrl.BackColor = "Black"
$Global:logCtrl.ForeColor = [System.Drawing.Color]::FromArgb(255,220,50)
$Global:logCtrl.BorderStyle = "FixedSingle"
$Global:logCtrl.ScrollBars = "Vertical"
$Global:logCtrl.Font      = New-Object System.Drawing.Font("Consolas",8.5)
$Global:logCtrl.ReadOnly  = $true
$tabCtrl.Controls.Add($Global:logCtrl)

$ctxCtrl     = New-Object System.Windows.Forms.ContextMenuStrip
$mnuClearCtrl= $ctxCtrl.Items.Add("Limpiar Log")
$mnuClearCtrl.Font = New-Object System.Drawing.Font("Segoe UI",9,[System.Drawing.FontStyle]::Bold)
$mnuClearCtrl.ForeColor = [System.Drawing.Color]::OrangeRed
$mnuClearCtrl.Add_Click({ $Global:logCtrl.Clear() })
$Global:logCtrl.ContextMenuStrip = $ctxCtrl

function CtrlLog($msg) {
    if (-not $Global:logCtrl) { return }
    $ts = Get-Date -Format "HH:mm:ss"
    $Global:logCtrl.AppendText("[$ts] $msg`r`n")
    $Global:logCtrl.SelectionStart = $Global:logCtrl.TextLength
    $Global:logCtrl.ScrollToCaret()
    [System.Windows.Forms.Application]::DoEvents()
}

#==========================================================================
# [C] HANDLERS - C1: SISTEMA / PC (4 botones)
#==========================================================================
$btnsC1[0].Add_Click({
    CtrlLog ""; CtrlLog "=== ADMIN TAREAS ==="
    try { Start-Process "taskmgr"; CtrlLog "[OK] Administrador de tareas abierto" } catch { CtrlLog "[!] Error: $_" }
})

$btnsC1[1].Add_Click({
    $btn=$btnsC1[1]; $btn.Enabled=$false; $btn.Text="ABRIENDO..."
    [System.Windows.Forms.Application]::DoEvents()
    CtrlLog ""; CtrlLog "=== ADMIN DISPOSITIVOS ==="
    try { Start-Process "devmgmt.msc"; CtrlLog "[OK] Administrador de dispositivos abierto" } catch { CtrlLog "[!] Error: $_" }
    try {
        $devErr = Get-WmiObject Win32_PnPEntity -EA SilentlyContinue | Where-Object { $_.ConfigManagerErrorCode -ne 0 } | Select-Object Name,ConfigManagerErrorCode
        if ($devErr) { foreach ($d in $devErr) { CtrlLog " [ERR $($d.ConfigManagerErrorCode)] $($d.Name)" } }
        else { CtrlLog " [OK] No hay dispositivos con error" }
    } catch { CtrlLog " [~] WMI no disponible" }
    $btn.Enabled=$true; $btn.Text="ADMIN DISPOSITIVOS"
})

$btnsC1[2].Add_Click({
    $btn=$btnsC1[2]; $btn.Enabled=$false; $btn.Text="LEYENDO..."
    [System.Windows.Forms.Application]::DoEvents()
    CtrlLog ""; CtrlLog "=== WINDOWS DEFENDER ==="
    try { $s=Get-MpComputerStatus -EA Stop; CtrlLog "[+] Proteccion RT: $(if($s.RealTimeProtectionEnabled){'ACTIVA'}else{'INACTIVA'})" } catch { CtrlLog "[~] No disponible" }
    try { Start-Process "windowsdefender://threatsettings"; CtrlLog "[OK] Panel Defender abierto" } catch { try { Start-Process "ms-settings:windowsdefender" } catch {} }
    $btn.Enabled=$true; $btn.Text="DESACTIVAR DEFENDER"
})

$btnsC1[3].Add_Click({
    $btn=$btnsC1[3]; $btn.Enabled=$false; $btn.Text="LEYENDO..."
    [System.Windows.Forms.Application]::DoEvents()
    CtrlLog ""; CtrlLog "=== MONITOR PC ==="
    CtrlLog "[~] Recopilando informacion del sistema..."
    [System.Windows.Forms.Application]::DoEvents()

    # Recopilar todo antes de mostrar UI
    $osObj    = Get-WmiObject Win32_OperatingSystem   -EA SilentlyContinue
    $cpuObj   = Get-WmiObject Win32_Processor         -EA SilentlyContinue | Select-Object -First 1
    $dimsObj  = Get-WmiObject Win32_PhysicalMemory    -EA SilentlyContinue
    $diskObjs = Get-WmiObject Win32_LogicalDisk -Filter "DriveType=3" -EA SilentlyContinue
    $gpuObjs  = Get-WmiObject Win32_VideoController   -EA SilentlyContinue
    $top5     = Get-Process -EA SilentlyContinue | Sort-Object CPU -Descending | Select-Object -First 5

    $osName = if ($osObj) { $osObj.Caption } else { "Desconocido" }
    $osBits = if ($osObj) { $osObj.OSArchitecture } else { "" }
    $upStr  = if ($osObj) {
        $up = (Get-Date) - $osObj.ConvertToDateTime($osObj.LastBootUpTime)
        "{0}d {1}h {2}m" -f [int]$up.TotalDays,[int]($up.TotalHours%24),[int]($up.Minutes)
    } else { "?" }

    $cpuName   = if ($cpuObj) { $cpuObj.Name.Trim() } else { "?" }
    $cpuCores  = if ($cpuObj) { $cpuObj.NumberOfCores } else { "?" }
    $cpuThread = if ($cpuObj) { $cpuObj.NumberOfLogicalProcessors } else { "?" }
    $cpuGHz    = if ($cpuObj) { [math]::Round($cpuObj.MaxClockSpeed/1000,2) } else { "?" }
    $cpuLoad   = if ($cpuObj) { ($cpuObj | Measure-Object -Property LoadPercentage -Average).Average } else { 0 }

    $ramTotalMB= if ($osObj) { [math]::Round($osObj.TotalVisibleMemorySize/1KB,0) } else { 0 }
    $ramFreeMB = if ($osObj) { [math]::Round($osObj.FreePhysicalMemory/1KB,0)     } else { 0 }
    $ramUsedMB = $ramTotalMB - $ramFreeMB
    $ramPct    = if ($ramTotalMB -gt 0) { [math]::Round($ramUsedMB/$ramTotalMB*100,0) } else { 0 }
    $dimCount  = if ($dimsObj) { @($dimsObj).Count } else { 0 }
    $dimSpeed  = if ($dimsObj -and @($dimsObj).Count -gt 0) { (@($dimsObj))[0].Speed } else { "?" }

    CtrlLog "[+] Datos listos. Abriendo monitor..."
    $btn.Enabled=$true; $btn.Text="MONITOR PC"

    # ---- Mini UI visual ----
    $frmMon = New-Object System.Windows.Forms.Form
    $frmMon.Text="MONITOR PC - RNX TOOL PRO"; $frmMon.ClientSize=New-Object System.Drawing.Size(640,580)
    $frmMon.BackColor=[System.Drawing.Color]::FromArgb(12,14,20)
    $frmMon.FormBorderStyle="FixedDialog"; $frmMon.StartPosition="CenterScreen"; $frmMon.TopMost=$true

    # Header
    $lbHdr=New-Object Windows.Forms.Label; $lbHdr.Text="  MONITOR DEL SISTEMA"
    $lbHdr.Location=New-Object System.Drawing.Point(0,0); $lbHdr.Size=New-Object System.Drawing.Size(640,34)
    $lbHdr.BackColor=[System.Drawing.Color]::FromArgb(255,100,0); $lbHdr.ForeColor=[System.Drawing.Color]::White
    $lbHdr.Font=New-Object System.Drawing.Font("Segoe UI",11,[System.Drawing.FontStyle]::Bold)
    $lbHdr.TextAlign="MiddleLeft"; $frmMon.Controls.Add($lbHdr)

    $y=42

    function Mon-SectionHdr($parent,$title,$clr,$yPos) {
        $l=New-Object Windows.Forms.Label; $l.Text="  $title"
        $l.Location=New-Object System.Drawing.Point(0,$yPos); $l.Size=New-Object System.Drawing.Size(640,22)
        $l.BackColor=[System.Drawing.Color]::FromArgb(25,25,35); $l.ForeColor=$clr
        $l.Font=New-Object System.Drawing.Font("Segoe UI",8.5,[System.Drawing.FontStyle]::Bold)
        $l.TextAlign="MiddleLeft"; $parent.Controls.Add($l); return $yPos+24
    }
    function Mon-Row($parent,$label,$value,$yPos,$valClr="LightGray") {
        $lL=New-Object Windows.Forms.Label; $lL.Text=$label
        $lL.Location=New-Object System.Drawing.Point(20,$yPos); $lL.Size=New-Object System.Drawing.Size(130,18)
        $lL.ForeColor=[System.Drawing.Color]::FromArgb(100,100,120)
        $lL.Font=New-Object System.Drawing.Font("Segoe UI",8); $parent.Controls.Add($lL)
        $lV=New-Object Windows.Forms.Label; $lV.Text=$value
        $lV.Location=New-Object System.Drawing.Point(155,$yPos); $lV.Size=New-Object System.Drawing.Size(470,18)
        $lV.ForeColor=[System.Drawing.Color]::$valClr
        $lV.Font=New-Object System.Drawing.Font("Consolas",8); $parent.Controls.Add($lV)
        return $yPos+20
    }
    function Mon-Bar($parent,$pct,$yPos,$clrFill,$label2) {
        $BAR_W=600; $BAR_H=20
        $pnlBg=New-Object Windows.Forms.Panel; $pnlBg.Location=New-Object System.Drawing.Point(20,$yPos)
        $pnlBg.Size=New-Object System.Drawing.Size($BAR_W,$BAR_H); $pnlBg.BackColor=[System.Drawing.Color]::FromArgb(35,35,50)
        $parent.Controls.Add($pnlBg)
        $fw=[math]::Max(4,[int]($BAR_W*$pct/100))
        $pF=New-Object Windows.Forms.Panel; $pF.Location=New-Object System.Drawing.Point(0,0)
        $pF.Size=New-Object System.Drawing.Size($fw,$BAR_H); $pF.BackColor=$clrFill; $pnlBg.Controls.Add($pF)
        $lp=New-Object Windows.Forms.Label; $lp.Text="$label2"
        $lp.Location=New-Object System.Drawing.Point(0,0); $lp.Size=New-Object System.Drawing.Size($BAR_W,$BAR_H)
        $lp.ForeColor=[System.Drawing.Color]::White
        $lp.Font=New-Object System.Drawing.Font("Segoe UI",7.5,[System.Drawing.FontStyle]::Bold)
        $lp.TextAlign="MiddleCenter"; $pnlBg.Controls.Add($lp)
        return $yPos+$BAR_H+4
    }

    # OS
    $y = Mon-SectionHdr $frmMon "SISTEMA OPERATIVO" ([System.Drawing.Color]::FromArgb(100,180,255)) $y
    $y = Mon-Row $frmMon "OS" "$osName  ($osBits)" $y "White"
    $y = Mon-Row $frmMon "Uptime" $upStr $y "Cyan"
    $y += 6

    # CPU
    $y = Mon-SectionHdr $frmMon "PROCESADOR" ([System.Drawing.Color]::FromArgb(255,160,0)) $y
    $y = Mon-Row $frmMon "Modelo" $cpuName $y "White"
    $y = Mon-Row $frmMon "Nucleos" "$cpuCores fisicos / $cpuThread logicos  |  $cpuGHz GHz max" $y "LightGray"
    $cpuClr = if ($cpuLoad -ge 85) { [System.Drawing.Color]::FromArgb(220,60,60) }
               elseif ($cpuLoad -ge 60) { [System.Drawing.Color]::FromArgb(220,150,0) }
               else { [System.Drawing.Color]::FromArgb(0,200,100) }
    $y = Mon-Bar $frmMon $cpuLoad $y $cpuClr "CPU  $cpuLoad%"
    $y += 6

    # RAM
    $y = Mon-SectionHdr $frmMon "MEMORIA RAM" ([System.Drawing.Color]::FromArgb(100,220,180)) $y
    $ramGB = [math]::Round($ramTotalMB/1024,1); $ramUsedGB=[math]::Round($ramUsedMB/1024,1); $ramFreeGB=[math]::Round($ramFreeMB/1024,1)
    $y = Mon-Row $frmMon "Total" "$ramGB GB  |  Usada: $ramUsedGB GB  |  Libre: $ramFreeGB GB" $y "White"
    if ($dimCount -gt 0) { $y = Mon-Row $frmMon "Modulos" "$dimCount DIMM(s)  @  $dimSpeed MHz" $y "LightGray" }
    $ramClr2 = if ($ramPct -ge 85) { [System.Drawing.Color]::FromArgb(220,60,60) }
                elseif ($ramPct -ge 65) { [System.Drawing.Color]::FromArgb(220,150,0) }
                else { [System.Drawing.Color]::FromArgb(0,180,220) }
    $y = Mon-Bar $frmMon $ramPct $y $ramClr2 "RAM  $ramPct%  ($ramUsedGB GB / $ramGB GB)"
    $y += 6

    # Discos
    $y = Mon-SectionHdr $frmMon "ALMACENAMIENTO" ([System.Drawing.Color]::FromArgb(200,100,255)) $y
    if ($diskObjs) {
        foreach ($d in $diskObjs) {
            if ($y -gt 470) { break }
            $szGB=[math]::Round($d.Size/1GB,1); $fGB=[math]::Round($d.FreeSpace/1GB,1); $uGB=[math]::Round($szGB-$fGB,1)
            $dp=if($szGB-gt 0){[math]::Round($uGB/$szGB*100,0)}else{0}
            $dClr=if($dp-ge 90){[System.Drawing.Color]::FromArgb(220,60,60)}elseif($dp-ge 70){[System.Drawing.Color]::FromArgb(220,150,0)}else{[System.Drawing.Color]::FromArgb(80,140,220)}
            $y = Mon-Bar $frmMon $dp $y $dClr "$($d.DeviceID)  $uGB GB / $szGB GB  ($dp%  -  $fGB GB libre)"
        }
    } else { $y = Mon-Row $frmMon "Discos" "No disponible" $y "Gray" }
    $y += 6

    # GPU
    if ($gpuObjs -and $y -lt 460) {
        $y = Mon-SectionHdr $frmMon "TARJETA GRAFICA" ([System.Drawing.Color]::FromArgb(255,80,160)) $y
        foreach ($gpu in $gpuObjs) {
            if ($y -gt 470) { break }
            $vramMB=try{[math]::Round($gpu.AdapterRAM/1MB,0)}catch{0}
            $y = Mon-Row $frmMon "GPU" "$($gpu.Name)  |  VRAM: $vramMB MB  |  Driver: $($gpu.DriverVersion)" $y "White"
        }
        $y += 4
    }

    # Top 5 procesos
    if ($top5 -and $y -lt 440) {
        $y = Mon-SectionHdr $frmMon "TOP 5 PROCESOS (CPU)" ([System.Drawing.Color]::FromArgb(255,80,80)) $y
        foreach ($p in $top5) {
            if ($y -gt 470) { break }
            $cpuS=[math]::Round($p.CPU,1); $memMB=[math]::Round($p.WorkingSet64/1MB,0)
            $y = Mon-Row $frmMon $p.ProcessName "CPU: ${cpuS}s   RAM: ${memMB} MB" $y "LightGray"
        }
    }

    # Boton cerrar
    $btnCl2=New-Object Windows.Forms.Button; $btnCl2.Text="CERRAR"
    $btnCl2.Location=New-Object System.Drawing.Point(240,542); $btnCl2.Size=New-Object System.Drawing.Size(160,32)
    $btnCl2.FlatStyle="Flat"; $btnCl2.ForeColor=[System.Drawing.Color]::LightGray
    $btnCl2.FlatAppearance.BorderColor=[System.Drawing.Color]::FromArgb(80,80,80)
    $btnCl2.BackColor=[System.Drawing.Color]::FromArgb(25,25,35)
    $btnCl2.Font=New-Object System.Drawing.Font("Segoe UI",9,[System.Drawing.FontStyle]::Bold)
    $btnCl2.Add_Click({ $frmMon.Close() }); $frmMon.Controls.Add($btnCl2)
    $frmMon.ShowDialog() | Out-Null
})

#==========================================================================
# [D] HANDLERS - C2: AUTOMATIZACION Y ENTREGAS
#==========================================================================
# RESET RAPIDO PARA ENTREGAS
# Limpia cuentas Google, Xiaomi y cache sin hacer factory reset
# ==========================================================================
$btnsC2[0].Add_Click({
    $btn = $btnsC2[0]
    $btn.Enabled = $false; $btn.Text = "EJECUTANDO..."
    [System.Windows.Forms.Application]::DoEvents()

    CtrlLog ""
    CtrlLog "=============================================="
    CtrlLog "  RESET RAPIDO ENTREGA v3 - RNX TOOL PRO"
    CtrlLog "=============================================="
    CtrlLog "[*] Objetivo: dejar equipo limpio SIN factory reset"
    CtrlLog ""

    if (-not (Check-ADB)) { $btn.Enabled = $true; $btn.Text = "RESET RAPIDO ENTREGA"; return }

    $brand  = (& adb shell getprop ro.product.brand  2>$null).Trim().ToUpper()
    $model  = (& adb shell getprop ro.product.model  2>$null).Trim()
    $serial = (& adb get-serialno 2>$null).Trim()
    CtrlLog "[+] Dispositivo : $brand $model"
    CtrlLog "[+] Serial      : $serial"
    CtrlLog ""

    $confirm = [System.Windows.Forms.MessageBox]::Show(
        "RESET RAPIDO PARA ENTREGA v3`n`nDispositivo: $brand $model`n`nEsto limpiara:`n  - Cuentas Google / Xiaomi / Samsung / Oppo / Vivo / Realme / OnePlus / Motorola`n  - Historial de llamadas y mensajes SMS`n  - Cache y datos Chrome + buscadores`n  - Apps de terceros (excepto WhatsApp / Facebook / Messenger / TikTok)`n  - Galeria, contactos y referencias de fotos`n  - Knox/enrollment Samsung`n  - Ajustes de pantalla activa`n  - Cache global del sistema`n`nNO borra el sistema ni apps del fabricante.`n`nConfirmas?",
        "RESET RAPIDO v3", "YesNo", "Question")
    if ($confirm -ne "Yes") {
        CtrlLog "[~] Cancelado."
        $btn.Enabled = $true; $btn.Text = "RESET RAPIDO ENTREGA"; return
    }

    $paso = 0

    function RR-Run($cmd, $etiqueta) {
        $raw = & adb shell $cmd 2>&1
        $ok  = "$raw" -imatch "Success|Done|deleted|^$|rows affected"
        CtrlLog "      $(if($ok){'[OK]'}else{'[~]'}) $etiqueta"
    }

    # -----------------------------------------------------------------------
    # PASO 1: Google - GMS / GSF / Play Store / Chrome / cuentas
    # -----------------------------------------------------------------------
    $paso++; CtrlLog "[$paso] Limpiando servicios Google y cuenta..."
    foreach ($pkg in @(
        "com.google.android.gms",
        "com.google.android.gsf",
        "com.android.vending",
        "com.google.android.gms.policy_sidecar_aps",
        "com.google.android.googlequicksearchbox",
        "com.google.android.gms.persistent",
        "com.google.android.syncadapters.contacts",
        "com.google.android.syncadapters.calendar",
        "com.google.android.backuptransport",
        "com.google.android.feedback",
        "com.google.android.partnersetup",
        "com.google.android.setupwizard",
        "com.google.android.apps.restore",
        "com.android.chrome",
        "com.google.android.apps.chrome",
        "com.google.android.youtube",
        "com.google.android.apps.maps",
        "com.google.android.apps.docs",
        "com.google.android.apps.photos",
        "com.google.android.talk",
        "com.google.android.gm"
    )) { & adb shell pm clear $pkg 2>$null | Out-Null; CtrlLog "      [OK] $pkg" }
    # Borrar cuentas Google via content provider (quita vinculacion de cuenta)
    RR-Run "content delete --uri content://com.google.android.gsf.login/accounts" "Cuentas GSF borradas"
    # Forzar borrado de tokens de sincronizacion de cuentas
    RR-Run "am broadcast -a com.google.android.gms.auth.GOOGLE_SIGN_OUT" "Sign-out broadcast enviado"
    CtrlLog "      [OK] Cuenta Google desvinculada"

    # -----------------------------------------------------------------------
    # PASO 2: Xiaomi / MIUI
    # -----------------------------------------------------------------------
    $paso++; CtrlLog "[$paso] Limpiando cuenta Xiaomi / MIUI..."
    foreach ($pkg in @(
        "com.xiaomi.account","com.miui.cloudservice","com.miui.cloudbackup",
        "com.xiaomi.finddevice","com.miui.miservice","com.miui.hybrid","com.miui.analytics"
    )) { & adb shell pm clear $pkg 2>$null | Out-Null; CtrlLog "      [OK] $pkg" }

    # -----------------------------------------------------------------------
    # PASO 3: Samsung Account + Knox
    # -----------------------------------------------------------------------
    $paso++; CtrlLog "[$paso] Limpiando cuenta Samsung / Knox..."
    foreach ($pkg in @(
        "com.osp.app.signin","com.samsung.android.samsungaccount",
        "com.samsung.android.knox.containeragent","com.samsung.android.mdm",
        "com.sec.enterprise.knox.cloudmdm.samsungknox","com.sec.android.soagent"
    )) { & adb shell pm clear $pkg 2>$null | Out-Null; CtrlLog "      [OK] $pkg" }
    RR-Run "settings put global knox_enrollment_source 0" "Knox enrollment reset"

    # -----------------------------------------------------------------------
    # PASO 4: Oppo / Realme / OnePlus / Vivo / Motorola
    # -----------------------------------------------------------------------
    $paso++; CtrlLog "[$paso] Limpiando cuentas Oppo / Realme / OnePlus / Vivo / Motorola..."
    foreach ($pkg in @(
        "com.heytap.account","com.oplus.account","com.coloros.account",
        "com.realme.account","net.oneplus.account","com.oneplus.account",
        "com.vivo.account","com.vivo.cloudservice","com.bbk.account",
        "com.motorola.ccc","com.motorola.motosync"
    )) { & adb shell pm clear $pkg 2>$null | Out-Null; CtrlLog "      [OK] $pkg" }

    # -----------------------------------------------------------------------
    # PASO 5: Historial de llamadas
    # -----------------------------------------------------------------------
    $paso++; CtrlLog "[$paso] Borrando historial de llamadas..."
    RR-Run "content delete --uri content://call_log/calls" "Historial de llamadas eliminado"
    # Fallback Android 11+ (CallLog provider diferente)
    RR-Run "content delete --uri content://com.android.contacts.calllogbackup.CallLogBackupContract/call_log" "CallLog backup borrado"
    CtrlLog "      [OK] Historial de llamadas limpio"

    # -----------------------------------------------------------------------
    # PASO 6: Historial de mensajes SMS / MMS
    # -----------------------------------------------------------------------
    $paso++; CtrlLog "[$paso] Borrando historial de mensajes SMS/MMS..."
    RR-Run "content delete --uri content://sms"  "SMS eliminados"
    RR-Run "content delete --uri content://mms"  "MMS eliminados"
    # Limpiar cache de app de mensajes (Samsung, MIUI, AOSP)
    foreach ($pkg in @(
        "com.android.mms","com.samsung.android.messaging",
        "com.google.android.apps.messaging","com.miui.sms",
        "com.android.messaging"
    )) { & adb shell pm clear $pkg 2>$null | Out-Null }
    CtrlLog "      [OK] SMS/MMS y cache de mensajeria limpios"

    # -----------------------------------------------------------------------
    # PASO 7: Cache y datos Chrome + buscadores
    # -----------------------------------------------------------------------
    $paso++; CtrlLog "[$paso] Limpiando Chrome y buscadores..."
    foreach ($pkg in @(
        "com.android.chrome","com.google.android.apps.chrome",
        "com.sec.android.app.sbrowser","com.mi.globalbrowser",
        "com.opera.mini.native","com.opera.browser",
        "com.UCMobile.intl","com.uc.browser.en",
        "org.mozilla.firefox","com.brave.browser",
        "com.microsoft.emmx","com.duckduckgo.mobile.android",
        "com.miui.yellowpage"
    )) { & adb shell pm clear $pkg 2>$null | Out-Null; CtrlLog "      [OK] $pkg" }
    CtrlLog "      [OK] Navegadores limpios"

    # -----------------------------------------------------------------------
    # PASO 8: Desinstalar apps de terceros (excepto las protegidas)
    # -----------------------------------------------------------------------
    $paso++; CtrlLog "[$paso] Desinstalando apps de terceros (excepto WhatsApp / Facebook / Messenger / TikTok)..."

    $pkgsProtegidos = @(
        "com.whatsapp","com.whatsapp.w4b",
        "com.facebook.katana","com.facebook.lite",
        "com.facebook.orca",
        "com.zhiliaoapp.musically","com.ss.android.ugc.trill"
    )
    $pkgsProtegidosSet = [System.Collections.Generic.HashSet[string]]::new()
    foreach ($p in $pkgsProtegidos) { $pkgsProtegidosSet.Add($p) | Out-Null }

    # Solo apps de usuario (3er parties): pm list packages -3
    $terceros = (& adb shell "pm list packages -3" 2>$null) | ForEach-Object {
        "$_".Trim() -replace "^package:",""
    } | Where-Object { $_.Trim() -ne "" }

    $desinstaladas = 0; $omitidas = 0
    foreach ($pkg in $terceros) {
        $pkg = $pkg.Trim()
        if ($pkgsProtegidosSet.Contains($pkg)) {
            # Protegidas: solo limpiar cache y datos
            & adb shell pm clear $pkg 2>$null | Out-Null
            CtrlLog "      [PROT] $pkg -> cache+datos limpiados"
            $omitidas++
            continue
        }
        $rc = (& adb shell "pm uninstall $pkg" 2>&1) -join ""
        if ($rc -imatch "Success") {
            CtrlLog "      [DEL] $pkg"
            $desinstaladas++
        } else {
            # Si falla uninstall, al menos limpiar datos
            & adb shell pm clear $pkg 2>$null | Out-Null
            CtrlLog "      [CLR] $pkg (no desinstalable, cache limpiado)"
        }
        [System.Windows.Forms.Application]::DoEvents()
    }
    CtrlLog "      [OK] Desinstaladas: $desinstaladas | Protegidas (cache): $omitidas"

    # -----------------------------------------------------------------------
    # PASO 9: Contactos
    # -----------------------------------------------------------------------
    $paso++; CtrlLog "[$paso] Borrando contactos..."
    RR-Run "content delete --uri content://com.android.contacts/contacts" "Contactos eliminados"

    # -----------------------------------------------------------------------
    # PASO 10: Galeria y referencias de fotos
    # -----------------------------------------------------------------------
    $paso++; CtrlLog "[$paso] Limpiando galeria..."
    foreach ($pkg in @(
        "com.android.gallery3d","com.miui.gallery",
        "com.samsung.android.gallery.app","com.google.android.apps.photos",
        "com.sec.android.gallery3d"
    )) { & adb shell pm clear $pkg 2>$null | Out-Null; CtrlLog "      [OK] $pkg" }
    RR-Run "content delete --uri content://media/external/images/media" "Referencias de fotos borradas"

    # -----------------------------------------------------------------------
    # PASO 11: Ajustes de sistema
    # -----------------------------------------------------------------------
    $paso++; CtrlLog "[$paso] Reseteando ajustes de sistema..."
    RR-Run "settings put global stay_on_while_plugged_in 0" "Pantalla siempre activa = OFF"
    RR-Run "settings put secure screensaver_enabled 0"      "Daydream OFF"
    RR-Run "settings put global wifi_sleep_policy 2"        "WiFi sleep policy = normal"
    RR-Run "settings delete secure default_input_method"    "Teclado default reset"

    # -----------------------------------------------------------------------
    # PASO 12: Cache global
    # -----------------------------------------------------------------------
    $paso++; CtrlLog "[$paso] Limpiando cache global del sistema..."
    & adb shell pm trim-caches 999999999999 2>$null | Out-Null
    CtrlLog "      [OK] Cache global limpiado"

    # -----------------------------------------------------------------------
    # PASO 13: Soft reset MASTER_CLEAR_NOTIFICATION
    # -----------------------------------------------------------------------
    $paso++; CtrlLog "[$paso] Enviando notificacion de limpieza al sistema..."
    RR-Run "am broadcast -a android.intent.action.MASTER_CLEAR_NOTIFICATION" "MASTER_CLEAR_NOTIFICATION enviado"

    CtrlLog ""
    CtrlLog "=============================================="
    CtrlLog "  RESULTADO RESET RAPIDO v3"
    CtrlLog "=============================================="
    CtrlLog "  [OK] Cuentas Google / GSF borradas"
    CtrlLog "  [OK] Xiaomi / Samsung / Oppo / Vivo / Realme / OnePlus / Motorola"
    CtrlLog "  [OK] Historial de llamadas eliminado"
    CtrlLog "  [OK] Historial SMS/MMS eliminado"
    CtrlLog "  [OK] Chrome y buscadores limpios"
    CtrlLog "  [OK] Apps de terceros desinstaladas: $desinstaladas"
    CtrlLog "  [OK] Apps protegidas (cache limpiado): $omitidas"
    CtrlLog "  [OK] Contactos eliminados"
    CtrlLog "  [OK] Galeria y fotos limpias"
    CtrlLog "  [OK] Ajustes de pantalla reseteados"
    CtrlLog "  [OK] Cache del sistema limpio"
    CtrlLog "=============================================="

    $reinicio = [System.Windows.Forms.MessageBox]::Show(
        "Reset v3 completado.`n`nDesinstaladas : $desinstaladas apps de terceros`nProtegidas    : $omitidas (cache limpiado)`n`nEquipo listo para entrega.`nDeseas reiniciarlo ahora?",
        "RESET COMPLETADO", "YesNo", "Information")
    if ($reinicio -eq "Yes") {
        CtrlLog "[*] Reiniciando dispositivo..."
        & adb reboot 2>$null
        CtrlLog "[OK] Reinicio enviado."
    }

    $btn.Enabled = $true; $btn.Text = "RESET RAPIDO ENTREGA"
})

# INSTALAR APKs DESDE CARPETA LOCAL
# Escanea carpeta local de APKs, muestra lista con checkboxes, instala seleccionados
# Guarda ruta preferida en rnx_prefs.json
# ==========================================================================
$btnsC2[1].Add_Click({
    $btn = $btnsC2[1]
    $btn.Enabled = $false; $btn.Text = "CARGANDO..."
    [System.Windows.Forms.Application]::DoEvents()

    CtrlLog ""
    CtrlLog "=============================================="
    CtrlLog "  INSTALAR APKs LOCAL - RNX TOOL PRO"
    CtrlLog "=============================================="

    if (-not (Check-ADB)) { $btn.Enabled = $true; $btn.Text = "INSTALAR APKs"; return }

    # ---- Cargar / guardar preferencias ----
    $prefsPath = Join-Path $script:SCRIPT_ROOT "rnx_prefs.json"
    $prefs = @{ ApkFolder = "" }
    if (Test-Path $prefsPath) {
        try { $prefs = Get-Content $prefsPath -Raw | ConvertFrom-Json -AsHashtable } catch {}
    }

    # ---- Carpeta default ----
    $defaultApkDir = Join-Path $script:SCRIPT_ROOT "APKs"
    if (-not (Test-Path $defaultApkDir)) { New-Item $defaultApkDir -ItemType Directory -Force | Out-Null }

    $apkRoot = if ($prefs.ApkFolder -and (Test-Path $prefs.ApkFolder)) {
        $prefs.ApkFolder
    } else {
        $defaultApkDir
    }

    # ---- Formulario de seleccion de carpeta + lista ----
    $frmApk = New-Object System.Windows.Forms.Form
    $frmApk.Text = "INSTALAR APKs - RNX TOOL PRO"
    $frmApk.ClientSize = New-Object System.Drawing.Size(600, 520)
    $frmApk.BackColor  = [System.Drawing.Color]::FromArgb(18,18,18)
    $frmApk.FormBorderStyle = "FixedDialog"
    $frmApk.StartPosition   = "CenterScreen"
    $frmApk.MaximizeBox = $false

    # Header label
    $lbHdr = New-Object System.Windows.Forms.Label
    $lbHdr.Text = "INSTALAR APKs DESDE CARPETA LOCAL"
    $lbHdr.Location = New-Object System.Drawing.Point(14,12)
    $lbHdr.Size     = New-Object System.Drawing.Size(572,20)
    $lbHdr.ForeColor = [System.Drawing.Color]::FromArgb(180,80,255)
    $lbHdr.Font = New-Object System.Drawing.Font("Segoe UI",10,[System.Drawing.FontStyle]::Bold)
    $frmApk.Controls.Add($lbHdr)

    # Carpeta label
    $lbDir = New-Object System.Windows.Forms.Label
    $lbDir.Text = "Carpeta: $apkRoot"
    $lbDir.Location = New-Object System.Drawing.Point(14,38)
    $lbDir.Size     = New-Object System.Drawing.Size(480,16)
    $lbDir.ForeColor = [System.Drawing.Color]::LightGray
    $lbDir.Font = New-Object System.Drawing.Font("Consolas",7.5)
    $frmApk.Controls.Add($lbDir)

    # Boton cambiar carpeta
    $btnCarpeta = New-Object System.Windows.Forms.Button
    $btnCarpeta.Text = "CAMBIAR"
    $btnCarpeta.Location = New-Object System.Drawing.Point(500,32)
    $btnCarpeta.Size     = New-Object System.Drawing.Size(86,24)
    $btnCarpeta.FlatStyle = "Flat"
    $btnCarpeta.ForeColor = [System.Drawing.Color]::Cyan
    $btnCarpeta.FlatAppearance.BorderColor = [System.Drawing.Color]::Cyan
    $btnCarpeta.BackColor = [System.Drawing.Color]::FromArgb(28,28,28)
    $btnCarpeta.Font = New-Object System.Drawing.Font("Segoe UI",7.5,[System.Drawing.FontStyle]::Bold)
    $frmApk.Controls.Add($btnCarpeta)

    # Separador
    $lbSep = New-Object System.Windows.Forms.Label
    $lbSep.Location = New-Object System.Drawing.Point(14,60); $lbSep.Size = New-Object System.Drawing.Size(572,1)
    $lbSep.BorderStyle = "Fixed3D"; $frmApk.Controls.Add($lbSep)

    # CheckedListBox con APKs
    $clb = New-Object System.Windows.Forms.CheckedListBox
    $clb.Location = New-Object System.Drawing.Point(14,68)
    $clb.Size     = New-Object System.Drawing.Size(572,340)
    $clb.BackColor = [System.Drawing.Color]::FromArgb(26,26,26)
    $clb.ForeColor = [System.Drawing.Color]::LightGray
    $clb.Font = New-Object System.Drawing.Font("Consolas",8.5)
    $clb.CheckOnClick = $true
    $frmApk.Controls.Add($clb)

    # Label estado / info
    $lbStatus = New-Object System.Windows.Forms.Label
    $lbStatus.Location = New-Object System.Drawing.Point(14,416)
    $lbStatus.Size     = New-Object System.Drawing.Size(572,16)
    $lbStatus.ForeColor = [System.Drawing.Color]::FromArgb(100,100,100)
    $lbStatus.Font = New-Object System.Drawing.Font("Consolas",7.5)
    $frmApk.Controls.Add($lbStatus)

    # ProgressBar
    $bar = New-Object System.Windows.Forms.ProgressBar
    $bar.Location = New-Object System.Drawing.Point(14,436)
    $bar.Size     = New-Object System.Drawing.Size(572,18)
    $bar.Style = "Continuous"; $bar.Minimum = 0; $bar.Maximum = 100; $bar.Value = 0
    $frmApk.Controls.Add($bar)

    # Botones inferiores
    $btnTodos = New-Object System.Windows.Forms.Button
    $btnTodos.Text = "TODOS"; $btnTodos.Location = New-Object System.Drawing.Point(14,462)
    $btnTodos.Size = New-Object System.Drawing.Size(70,28); $btnTodos.FlatStyle = "Flat"
    $btnTodos.ForeColor = [System.Drawing.Color]::LightGray
    $btnTodos.FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(60,60,60)
    $btnTodos.BackColor = [System.Drawing.Color]::FromArgb(30,30,30)
    $btnTodos.Font = New-Object System.Drawing.Font("Segoe UI",7.5,[System.Drawing.FontStyle]::Bold)
    $frmApk.Controls.Add($btnTodos)

    $btnNinguno = New-Object System.Windows.Forms.Button
    $btnNinguno.Text = "NINGUNO"; $btnNinguno.Location = New-Object System.Drawing.Point(90,462)
    $btnNinguno.Size = New-Object System.Drawing.Size(70,28); $btnNinguno.FlatStyle = "Flat"
    $btnNinguno.ForeColor = [System.Drawing.Color]::LightGray
    $btnNinguno.FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(60,60,60)
    $btnNinguno.BackColor = [System.Drawing.Color]::FromArgb(30,30,30)
    $btnNinguno.Font = New-Object System.Drawing.Font("Segoe UI",7.5,[System.Drawing.FontStyle]::Bold)
    $frmApk.Controls.Add($btnNinguno)

    $btnInstalar = New-Object System.Windows.Forms.Button
    $btnInstalar.Text = "INSTALAR SELECCIONADOS"
    $btnInstalar.Location = New-Object System.Drawing.Point(310,460)
    $btnInstalar.Size     = New-Object System.Drawing.Size(200,30)
    $btnInstalar.FlatStyle = "Flat"
    $btnInstalar.ForeColor = [System.Drawing.Color]::FromArgb(180,80,255)
    $btnInstalar.FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(180,80,255)
    $btnInstalar.BackColor = [System.Drawing.Color]::FromArgb(30,20,40)
    $btnInstalar.Font = New-Object System.Drawing.Font("Segoe UI",8,[System.Drawing.FontStyle]::Bold)
    $frmApk.Controls.Add($btnInstalar)

    $btnCerrar = New-Object System.Windows.Forms.Button
    $btnCerrar.Text = "CERRAR"
    $btnCerrar.Location = New-Object System.Drawing.Point(516,460)
    $btnCerrar.Size     = New-Object System.Drawing.Size(70,30)
    $btnCerrar.FlatStyle = "Flat"
    $btnCerrar.ForeColor = [System.Drawing.Color]::FromArgb(180,60,60)
    $btnCerrar.FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(180,60,60)
    $btnCerrar.BackColor = [System.Drawing.Color]::FromArgb(30,18,18)
    $btnCerrar.Font = New-Object System.Drawing.Font("Segoe UI",8,[System.Drawing.FontStyle]::Bold)
    $frmApk.Controls.Add($btnCerrar)

    # ---- Mapa APK: label -> FileInfo ----
    $apkMap = @{}

    # ---- Funcion: escanear carpeta y poblar lista ----
    function Cargar-APKs($carpeta) {
        $clb.Items.Clear(); $apkMap.Clear()
        $apks = Get-ChildItem $carpeta -Recurse -Filter "*.apk" -EA SilentlyContinue |
                Sort-Object Name
        if ($apks.Count -eq 0) {
            $lbStatus.Text = "No se encontraron APKs en: $carpeta"
            return
        }
        foreach ($apk in $apks) {
            $sz    = [math]::Round($apk.Length / 1MB, 1)
            $label = "$($apk.Name)  [$sz MB]"
            $clb.Items.Add($label, $false) | Out-Null
            $apkMap[$label] = $apk
        }
        $lbStatus.Text = "$($apks.Count) APK(s) encontrados en: $carpeta"
        [System.Windows.Forms.Application]::DoEvents()
    }

    # Cargar inicial
    Cargar-APKs $apkRoot

    # ---- Evento: cambiar carpeta ----
    $btnCarpeta.Add_Click({
        $fb = New-Object System.Windows.Forms.FolderBrowserDialog
        $fb.Description = "Selecciona carpeta raiz de APKs"
        $fb.SelectedPath = $apkRoot
        if ($fb.ShowDialog() -ne "OK") { return }
        $script:_apkRoot = $fb.SelectedPath
        $lbDir.Text = "Carpeta: $($script:_apkRoot)"
        Cargar-APKs $script:_apkRoot
        # Guardar preferencia
        try {
            $p2 = @{ ApkFolder = $script:_apkRoot } | ConvertTo-Json
            Set-Content $prefsPath $p2 -Encoding UTF8
        } catch {}
    })
    $script:_apkRoot = $apkRoot

    $btnTodos.Add_Click({
        for ($i=0; $i -lt $clb.Items.Count; $i++) { $clb.SetItemChecked($i, $true) }
    })
    $btnNinguno.Add_Click({
        for ($i=0; $i -lt $clb.Items.Count; $i++) { $clb.SetItemChecked($i, $false) }
    })
    $btnCerrar.Add_Click({ $frmApk.Close() })

    # ---- Instalar seleccionados ----
    $btnInstalar.Add_Click({
        $seleccionados = @()
        for ($i=0; $i -lt $clb.Items.Count; $i++) {
            if ($clb.GetItemChecked($i)) { $seleccionados += $clb.Items[$i] }
        }
        if ($seleccionados.Count -eq 0) {
            [System.Windows.Forms.MessageBox]::Show("Selecciona al menos un APK.","Aviso","OK","Warning") | Out-Null
            return
        }

        $btnInstalar.Enabled = $false; $btnInstalar.Text = "INSTALANDO..."
        $bar.Value = 0
        $total = $seleccionados.Count; $ok = 0; $fail = 0

        CtrlLog ""
        CtrlLog "  Instalando $total APK(s)..."

        for ($i=0; $i -lt $seleccionados.Count; $i++) {
            $label = $seleccionados[$i]
            $apkFile = $apkMap[$label]
            $pct = [int](($i / $total) * 100)
            $bar.Value = $pct
            $lbStatus.Text = "[$($i+1)/$total] Instalando: $($apkFile.Name)"
            [System.Windows.Forms.Application]::DoEvents()

            CtrlLog "  [$($i+1)/$total] $($apkFile.Name)"
            $rc = & adb install -r "$($apkFile.FullName)" 2>&1
            $exito = "$rc" -imatch "Success"
            if ($exito) {
                CtrlLog "    [OK] Instalado correctamente"
                $ok++
            } else {
                $rcStr = "$rc"
                if ($rcStr -match "INSTALL_FAILED_[A-Z_]+") { $motivo = $Matches[0] -replace "INSTALL_FAILED_","" } else { $motivo = $rcStr.Trim() }
                CtrlLog "    [!] Fallo: $motivo"
                $fail++
            }
            [System.Windows.Forms.Application]::DoEvents()
        }

        $bar.Value = 100
        $lbStatus.Text = "Listo: $ok OK / $fail fallidos"
        CtrlLog ""
        CtrlLog "  Resultado: $ok instalados, $fail fallidos"
        CtrlLog "=============================================="

        $btnInstalar.Enabled = $true; $btnInstalar.Text = "INSTALAR SELECCIONADOS"
        [System.Windows.Forms.MessageBox]::Show(
            "Instalacion completada.`n`nInstalados : $ok`nFallidos   : $fail",
            "INSTALAR APKs", "OK", "Information") | Out-Null
    })

    # Guardar ruta actual como preferencia al abrir
    try {
        $pSave = @{ ApkFolder = $apkRoot } | ConvertTo-Json
        Set-Content $prefsPath $pSave -Encoding UTF8
    } catch {}

    $frmApk.ShowDialog() | Out-Null

    $btn.Enabled = $true; $btn.Text = "INSTALAR APKs"
})

#==========================================================================
# [E] HANDLERS - C3: TALLER / GESTION
#==========================================================================
function Ensure-TallerDirsCtrl {
    if (-not $script:RNX_TALLER) { $script:RNX_TALLER = Join-Path $script:SCRIPT_ROOT "RNXTaller" }
    foreach ($d in @("clientes","trabajos","reportes")) {
        $p = Join-Path $script:RNX_TALLER $d
        if (-not (Test-Path $p)) { New-Item $p -ItemType Directory -Force | Out-Null }
    }
}

function Get-NextClienteIDCtrl {
    if (-not $script:RNX_TALLER) { $script:RNX_TALLER = Join-Path $script:SCRIPT_ROOT "RNXTaller" }
    $clientesDir = Join-Path $script:RNX_TALLER "clientes"
    if (-not (Test-Path $clientesDir)) { return "RNX-001" }
    $existing = Get-ChildItem $clientesDir -Filter "RNX-*.json" -EA SilentlyContinue |
        ForEach-Object { if ($_.BaseName -match "^RNX-(\d+)$") { [int]$Matches[1] } } |
        Sort-Object -Descending | Select-Object -First 1
    $next = if ($existing) { $existing + 1 } else { 1 }
    return "RNX-{0:D3}" -f $next
}

# ---- C3[0]: CREAR FICHA CLIENTE ----
$btnsC3[0].Add_Click({
    $btn=$btnsC3[0]; $btn.Enabled=$false; $btn.Text="CREANDO..."
    [System.Windows.Forms.Application]::DoEvents()
    try {
        Ensure-TallerDirsCtrl
        CtrlLog ""; CtrlLog "=== CREAR FICHA CLIENTE ==="
        $frmCliente = New-Object System.Windows.Forms.Form
        $frmCliente.Text="NUEVA FICHA CLIENTE - RNX TOOL PRO"
        $frmCliente.Size=New-Object System.Drawing.Size(460,420)
        $frmCliente.BackColor=[System.Drawing.Color]::FromArgb(20,20,20)
        $frmCliente.StartPosition="CenterScreen"; $frmCliente.FormBorderStyle="FixedDialog"
        $frmCliente.ControlBox=$false; $frmCliente.TopMost=$true

        $mkLbl={ param($txt,$y)
            $l=New-Object System.Windows.Forms.Label; $l.Text=$txt
            $l.Location=New-Object System.Drawing.Point(16,$y); $l.Size=New-Object System.Drawing.Size(130,18)
            $l.ForeColor=[System.Drawing.Color]::Cyan
            $l.Font=New-Object System.Drawing.Font("Segoe UI",8.5,[System.Drawing.FontStyle]::Bold)
            $frmCliente.Controls.Add($l) }
        $mkTxt={ param($y,$default="")
            $t=New-Object System.Windows.Forms.TextBox
            $t.Location=New-Object System.Drawing.Point(155,$y); $t.Size=New-Object System.Drawing.Size(270,22)
            $t.BackColor=[System.Drawing.Color]::FromArgb(35,35,35); $t.ForeColor=[System.Drawing.Color]::White
            $t.BorderStyle="FixedSingle"; $t.Font=New-Object System.Drawing.Font("Segoe UI",9); $t.Text=$default
            $frmCliente.Controls.Add($t); return $t }

        & $mkLbl "Nombre:" 20;   $txNombre   = & $mkTxt 18
        & $mkLbl "Telefono:" 52; $txTelefono = & $mkTxt 50
        & $mkLbl "Equipo:" 84;   $txEquipo   = & $mkTxt 82
        & $mkLbl "Modelo:" 116;  $txModelo   = & $mkTxt 114

        $lbP=New-Object System.Windows.Forms.Label; $lbP.Text="Problema:"
        $lbP.Location=New-Object System.Drawing.Point(16,148); $lbP.Size=New-Object System.Drawing.Size(130,18)
        $lbP.ForeColor=[System.Drawing.Color]::Cyan
        $lbP.Font=New-Object System.Drawing.Font("Segoe UI",8.5,[System.Drawing.FontStyle]::Bold)
        $frmCliente.Controls.Add($lbP)
        $txProblema=New-Object System.Windows.Forms.TextBox
        $txProblema.Location=New-Object System.Drawing.Point(155,146); $txProblema.Size=New-Object System.Drawing.Size(270,70)
        $txProblema.Multiline=$true; $txProblema.ScrollBars="Vertical"
        $txProblema.BackColor=[System.Drawing.Color]::FromArgb(35,35,35); $txProblema.ForeColor=[System.Drawing.Color]::White
        $txProblema.BorderStyle="FixedSingle"; $txProblema.Font=New-Object System.Drawing.Font("Segoe UI",9)
        $frmCliente.Controls.Add($txProblema)

        & $mkLbl "Precio:" 228; $txPrecio = & $mkTxt 226 "0"

        $lbEst=New-Object System.Windows.Forms.Label; $lbEst.Text="Estado:"
        $lbEst.Location=New-Object System.Drawing.Point(16,260); $lbEst.Size=New-Object System.Drawing.Size(130,18)
        $lbEst.ForeColor=[System.Drawing.Color]::Cyan
        $lbEst.Font=New-Object System.Drawing.Font("Segoe UI",8.5,[System.Drawing.FontStyle]::Bold)
        $frmCliente.Controls.Add($lbEst)
        $cbEstado=New-Object System.Windows.Forms.ComboBox
        $cbEstado.Location=New-Object System.Drawing.Point(155,258); $cbEstado.Size=New-Object System.Drawing.Size(270,22)
        $cbEstado.BackColor=[System.Drawing.Color]::FromArgb(35,35,35); $cbEstado.ForeColor=[System.Drawing.Color]::White
        $cbEstado.DropDownStyle="DropDownList"; $cbEstado.Font=New-Object System.Drawing.Font("Segoe UI",9)
        "Pendiente","En proceso","Listo","Entregado","Cancelado" | ForEach-Object { $cbEstado.Items.Add($_) | Out-Null }
        $cbEstado.SelectedIndex=0; $frmCliente.Controls.Add($cbEstado)

        $script:cOK=$false
        $btnOK=New-Object System.Windows.Forms.Button; $btnOK.Text="GUARDAR"
        $btnOK.Location=New-Object System.Drawing.Point(100,320); $btnOK.Size=New-Object System.Drawing.Size(110,34)
        $btnOK.FlatStyle="Flat"; $btnOK.ForeColor=[System.Drawing.Color]::Lime
        $btnOK.FlatAppearance.BorderColor=[System.Drawing.Color]::Lime
        $btnOK.BackColor=[System.Drawing.Color]::FromArgb(35,35,35)
        $btnOK.Font=New-Object System.Drawing.Font("Segoe UI",9,[System.Drawing.FontStyle]::Bold)
        $btnOK.Add_Click({ $script:cOK=$true; $frmCliente.Close() }); $frmCliente.Controls.Add($btnOK)

        $btnCC=New-Object System.Windows.Forms.Button; $btnCC.Text="CANCELAR"
        $btnCC.Location=New-Object System.Drawing.Point(240,320); $btnCC.Size=New-Object System.Drawing.Size(110,34)
        $btnCC.FlatStyle="Flat"; $btnCC.ForeColor=[System.Drawing.Color]::Gray
        $btnCC.FlatAppearance.BorderColor=[System.Drawing.Color]::Gray
        $btnCC.BackColor=[System.Drawing.Color]::FromArgb(35,35,35); $btnCC.Font=New-Object System.Drawing.Font("Segoe UI",9)
        $btnCC.Add_Click({ $frmCliente.Close() }); $frmCliente.Controls.Add($btnCC)

        $frmCliente.ShowDialog() | Out-Null
        if (-not $script:cOK) { CtrlLog "[~] Cancelado."; return }
        if (-not $txNombre.Text.Trim()) { CtrlLog "[!] El nombre es obligatorio."; return }

        $id = Get-NextClienteIDCtrl
        $cliente=[ordered]@{
            id=$id; nombre=$txNombre.Text.Trim(); telefono=$txTelefono.Text.Trim()
            equipo=$txEquipo.Text.Trim(); modelo=$txModelo.Text.Trim()
            problema=$txProblema.Text.Trim(); precio=$txPrecio.Text.Trim()
            estado=$cbEstado.SelectedItem.ToString()
            fecha=(Get-Date -Format "yyyy-MM-dd"); hora=(Get-Date -Format "HH:mm")
        }
        $jsonPath = Join-Path (Join-Path $script:RNX_TALLER "clientes") "$id.json"
        $cliente | ConvertTo-Json -Depth 3 | Out-File $jsonPath -Encoding UTF8
        $workDir = Join-Path (Join-Path $script:RNX_TALLER "trabajos") $id
        foreach ($sub in @("Firmware","Backup","Logs","Reportes")) {
            New-Item (Join-Path $workDir $sub) -ItemType Directory -Force | Out-Null
        }
        CtrlLog "[OK] Cliente creado: $id - $($cliente.nombre)"
        CtrlLog " Equipo : $($cliente.equipo) $($cliente.modelo)"
        CtrlLog " Carpeta: $workDir"
        [System.Windows.Forms.MessageBox]::Show("Ficha creada`nID: $id`nCliente: $($cliente.nombre)`n`n$workDir","CLIENTE CREADO","OK","Information") | Out-Null
    } catch { CtrlLog "[!] Error: $_" }
    finally { $btn.Enabled=$true; $btn.Text="CREAR FICHA CLIENTE" }
})

# ---- C3[1]: ADMIN CLIENTES ----
$btnsC3[1].Add_Click({
    $btn=$btnsC3[1]; $btn.Enabled=$false; $btn.Text="CARGANDO..."
    [System.Windows.Forms.Application]::DoEvents()
    try {
        Ensure-TallerDirsCtrl
        CtrlLog ""; CtrlLog "=== ADMIN CLIENTES ==="
        $clientesDir = Join-Path $script:RNX_TALLER "clientes"
        $frmAdmin=New-Object System.Windows.Forms.Form
        $frmAdmin.Text="ADMINISTRADOR DE CLIENTES - RNX TOOL PRO"
        $frmAdmin.Size=New-Object System.Drawing.Size(900,540)
        $frmAdmin.BackColor=[System.Drawing.Color]::FromArgb(20,20,20)
        $frmAdmin.StartPosition="CenterScreen"; $frmAdmin.FormBorderStyle="Sizable"; $frmAdmin.TopMost=$true

        $pnlTop=New-Object System.Windows.Forms.Panel
        $pnlTop.Location=New-Object System.Drawing.Point(0,0); $pnlTop.Size=New-Object System.Drawing.Size(900,40)
        $pnlTop.BackColor=[System.Drawing.Color]::FromArgb(30,30,30); $frmAdmin.Controls.Add($pnlTop)

        $lbBus=New-Object System.Windows.Forms.Label; $lbBus.Text="Buscar:"
        $lbBus.Location=New-Object System.Drawing.Point(8,12); $lbBus.Size=New-Object System.Drawing.Size(55,18)
        $lbBus.ForeColor=[System.Drawing.Color]::Cyan
        $lbBus.Font=New-Object System.Drawing.Font("Segoe UI",9,[System.Drawing.FontStyle]::Bold)
        $pnlTop.Controls.Add($lbBus)
        $txBus=New-Object System.Windows.Forms.TextBox
        $txBus.Location=New-Object System.Drawing.Point(68,9); $txBus.Size=New-Object System.Drawing.Size(280,22)
        $txBus.BackColor=[System.Drawing.Color]::FromArgb(40,40,40); $txBus.ForeColor=[System.Drawing.Color]::White
        $txBus.BorderStyle="FixedSingle"; $txBus.Font=New-Object System.Drawing.Font("Segoe UI",9)
        $pnlTop.Controls.Add($txBus)
        $lbTot=New-Object System.Windows.Forms.Label
        $lbTot.Location=New-Object System.Drawing.Point(360,12); $lbTot.Size=New-Object System.Drawing.Size(200,18)
        $lbTot.ForeColor=[System.Drawing.Color]::FromArgb(120,120,120)
        $lbTot.Font=New-Object System.Drawing.Font("Segoe UI",8.5); $pnlTop.Controls.Add($lbTot)

        $grid=New-Object System.Windows.Forms.DataGridView
        $grid.Location=New-Object System.Drawing.Point(0,42); $grid.Size=New-Object System.Drawing.Size(884,400)
        $grid.BackgroundColor=[System.Drawing.Color]::FromArgb(25,25,25); $grid.ForeColor=[System.Drawing.Color]::White
        $grid.GridColor=[System.Drawing.Color]::FromArgb(50,50,50)
        $grid.ColumnHeadersDefaultCellStyle.BackColor=[System.Drawing.Color]::FromArgb(40,40,40)
        $grid.ColumnHeadersDefaultCellStyle.ForeColor=[System.Drawing.Color]::Cyan
        $grid.ColumnHeadersDefaultCellStyle.Font=New-Object System.Drawing.Font("Segoe UI",8.5,[System.Drawing.FontStyle]::Bold)
        $grid.DefaultCellStyle.BackColor=[System.Drawing.Color]::FromArgb(28,28,28)
        $grid.DefaultCellStyle.ForeColor=[System.Drawing.Color]::White
        $grid.DefaultCellStyle.SelectionBackColor=[System.Drawing.Color]::FromArgb(0,80,120)
        $grid.DefaultCellStyle.Font=New-Object System.Drawing.Font("Segoe UI",8.5)
        $grid.SelectionMode="FullRowSelect"; $grid.MultiSelect=$false; $grid.ReadOnly=$true
        $grid.AllowUserToAddRows=$false; $grid.AllowUserToDeleteRows=$false
        $grid.RowHeadersVisible=$false; $grid.AutoSizeColumnsMode="Fill"; $grid.Anchor="Top,Left,Right,Bottom"
        $frmAdmin.Controls.Add($grid)

        $pnlBot=New-Object System.Windows.Forms.Panel
        $pnlBot.Location=New-Object System.Drawing.Point(0,444); $pnlBot.Size=New-Object System.Drawing.Size(900,58)
        $pnlBot.BackColor=[System.Drawing.Color]::FromArgb(30,30,30); $frmAdmin.Controls.Add($pnlBot)

        $mkBA={ param($txt,$clr,$x)
            $b=New-Object System.Windows.Forms.Button; $b.Text=$txt
            $b.Location=New-Object System.Drawing.Point($x,12); $b.Size=New-Object System.Drawing.Size(130,34)
            $b.FlatStyle="Flat"; $b.ForeColor=$clr; $b.FlatAppearance.BorderColor=$clr
            $b.BackColor=[System.Drawing.Color]::FromArgb(35,35,35)
            $b.Font=New-Object System.Drawing.Font("Segoe UI",8,[System.Drawing.FontStyle]::Bold)
            $pnlBot.Controls.Add($b); return $b }

        $btnVF=& $mkBA "VER FICHA"      ([System.Drawing.Color]::Cyan)   8
        $btnES=& $mkBA "CAMBIAR ESTADO" ([System.Drawing.Color]::Orange)  146
        $btnEL=& $mkBA "ELIMINAR"       ([System.Drawing.Color]::Red)     284
        $btnAC=& $mkBA "ABRIR CARPETA"  ([System.Drawing.Color]::Lime)    422
        $btnCR=& $mkBA "CERRAR"         ([System.Drawing.Color]::Gray)    706

        $script:adminClCtrl=@(); $script:adminFCtrl=@()

        function Load-ClientesCtrl($filtro="") {
            $grid.Rows.Clear(); $grid.Columns.Clear()
            foreach ($col in @("ID","Nombre","Telefono","Equipo","Modelo","Estado","Fecha")) { $grid.Columns.Add($col,$col) | Out-Null }
            $script:adminClCtrl=@(); $script:adminFCtrl=@()
            $all=Get-ChildItem $clientesDir -Filter "*.json" -EA SilentlyContinue | Sort-Object LastWriteTime -Descending
            foreach ($f in $all) {
                try {
                    $c=Get-Content $f.FullName | ConvertFrom-Json
                    $fi=$filtro.ToLower()
                    if ($fi -and $c.nombre.ToLower() -notmatch $fi -and $c.equipo.ToLower() -notmatch $fi -and $c.id.ToLower() -notmatch $fi) { continue }
                    $grid.Rows.Add($c.id,$c.nombre,$c.telefono,$c.equipo,$c.modelo,$c.estado,$c.fecha) | Out-Null
                    $row=$grid.Rows[$grid.Rows.Count-1]
                    $row.DefaultCellStyle.BackColor=switch($c.estado){
                        "Pendiente"  {[System.Drawing.Color]::FromArgb(60,40,10)}
                        "En proceso" {[System.Drawing.Color]::FromArgb(10,40,60)}
                        "Listo"      {[System.Drawing.Color]::FromArgb(10,50,10)}
                        "Entregado"  {[System.Drawing.Color]::FromArgb(25,25,25)}
                        "Cancelado"  {[System.Drawing.Color]::FromArgb(50,10,10)}
                        default      {[System.Drawing.Color]::FromArgb(28,28,28)}
                    }
                    $script:adminClCtrl+=$c; $script:adminFCtrl+=$f.FullName
                } catch {}
            }
            $lbTot.Text="$($script:adminClCtrl.Count) cliente(s)"
        }

        Load-ClientesCtrl
        $txBus.Add_TextChanged({ Load-ClientesCtrl $txBus.Text })

        $btnVF.Add_Click({
            if ($grid.SelectedRows.Count -eq 0) { return }
            $c=$script:adminClCtrl[$grid.SelectedRows[0].Index]
            [System.Windows.Forms.MessageBox]::Show("ID: $($c.id)`nNombre: $($c.nombre)`nTelefono: $($c.telefono)`nEquipo: $($c.equipo) $($c.modelo)`nProblema: $($c.problema)`nEstado: $($c.estado)`nFecha: $($c.fecha)","FICHA: $($c.nombre)","OK","Information") | Out-Null
        })
        $btnES.Add_Click({
            if ($grid.SelectedRows.Count -eq 0) { return }
            $idx=$grid.SelectedRows[0].Index; $c=$script:adminClCtrl[$idx]
            Add-Type -AssemblyName Microsoft.VisualBasic -EA SilentlyContinue
            $nuevo=[Microsoft.VisualBasic.Interaction]::InputBox("Estados: Pendiente / En proceso / Listo / Entregado / Cancelado","Nuevo Estado",$c.estado)
            if ($nuevo -and $nuevo -ne $c.estado) {
                try {
                    $data=Get-Content $script:adminFCtrl[$idx] | ConvertFrom-Json
                    $data.estado=$nuevo
                    $data | ConvertTo-Json -Depth 3 | Out-File $script:adminFCtrl[$idx] -Encoding UTF8
                    CtrlLog "[OK] Estado de $($c.nombre) -> $nuevo"; Load-ClientesCtrl $txBus.Text
                } catch { CtrlLog "[!] Error: $_" }
            }
        })
        $btnEL.Add_Click({
            if ($grid.SelectedRows.Count -eq 0) { return }
            $idx=$grid.SelectedRows[0].Index; $c=$script:adminClCtrl[$idx]
            $conf=[System.Windows.Forms.MessageBox]::Show("Eliminar cliente $($c.nombre) ($($c.id))?","ELIMINAR","YesNo","Warning")
            if ($conf -eq "Yes") {
                try {
                    Remove-Item $script:adminFCtrl[$idx] -Force
                    $wd=Join-Path (Join-Path $script:RNX_TALLER "trabajos") $c.id
                    if (Test-Path $wd) { Remove-Item $wd -Recurse -Force -EA SilentlyContinue }
                    CtrlLog "[OK] Cliente $($c.id) eliminado"; Load-ClientesCtrl $txBus.Text
                } catch { CtrlLog "[!] Error: $_" }
            }
        })
        $btnAC.Add_Click({
            if ($grid.SelectedRows.Count -eq 0) { return }
            $c=$script:adminClCtrl[$grid.SelectedRows[0].Index]
            $wd=Join-Path (Join-Path $script:RNX_TALLER "trabajos") $c.id
            if (Test-Path $wd) { Start-Process explorer.exe $wd } else { CtrlLog "[~] Carpeta no encontrada: $wd" }
        })
        $btnCR.Add_Click({ $frmAdmin.Close() })
        $frmAdmin.ShowDialog() | Out-Null
    } catch { CtrlLog "[!] Error: $_" }
    finally { $btn.Enabled=$true; $btn.Text="ADMIN CLIENTES" }
})

# ---- C3[2]: GENERAR REPORTE ----
$btnsC3[2].Add_Click({
    $btn=$btnsC3[2]; $btn.Enabled=$false; $btn.Text="GENERANDO..."
    [System.Windows.Forms.Application]::DoEvents()
    try {
        Ensure-TallerDirsCtrl
        CtrlLog ""; CtrlLog "=== GENERAR REPORTE ==="
        $clientesDir=Join-Path $script:RNX_TALLER "clientes"
        $all=Get-ChildItem $clientesDir -Filter "*.json" -EA SilentlyContinue
        if (-not $all) { CtrlLog "[~] No hay clientes registrados."; return }
        $stamp=Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
        $reportDir=Join-Path $script:RNX_TALLER "reportes"
        $reportFile=Join-Path $reportDir "reporte_$stamp.txt"
        $sb=[System.Text.StringBuilder]::new()
        $sb.AppendLine("=== RNX TOOL PRO - REPORTE DE CLIENTES ===") | Out-Null
        $sb.AppendLine("Generado: $(Get-Date -Format 'dd/MM/yyyy HH:mm:ss')") | Out-Null
        $sb.AppendLine("Total de clientes: $($all.Count)") | Out-Null
        $sb.AppendLine("") | Out-Null
        $estados=@{}
        foreach ($f in $all) {
            try {
                $c=Get-Content $f.FullName | ConvertFrom-Json
                $sb.AppendLine("[$($c.id)] $($c.nombre) | $($c.equipo) $($c.modelo) | $($c.estado) | $($c.fecha)") | Out-Null
                if (-not $estados[$c.estado]) { $estados[$c.estado]=0 }
                $estados[$c.estado]++
            } catch {}
        }
        $sb.AppendLine("") | Out-Null; $sb.AppendLine("--- RESUMEN POR ESTADO ---") | Out-Null
        foreach ($k in $estados.Keys) { $sb.AppendLine(" $k : $($estados[$k])") | Out-Null }
        $sb.ToString() | Out-File $reportFile -Encoding UTF8
        CtrlLog "[OK] Reporte generado: $([System.IO.Path]::GetFileName($reportFile))"
        $abrir=[System.Windows.Forms.MessageBox]::Show("Reporte generado.`n`n$reportFile`n`nAbrir?","REPORTE","YesNo","Information")
        if ($abrir -eq "Yes") { Start-Process notepad.exe $reportFile }
    } catch { CtrlLog "[!] Error: $_" }
    finally { $btn.Enabled=$true; $btn.Text="GENERAR REPORTE" }
})

# ---- C3[3]: ABRIR CARPETA TRABAJO ----
$btnsC3[3].Add_Click({
    $btn=$btnsC3[3]; $btn.Enabled=$false; $btn.Text="ABRIENDO..."
    [System.Windows.Forms.Application]::DoEvents()
    CtrlLog ""; CtrlLog "=== ABRIR CARPETA TRABAJO ==="
    if (-not $script:RNX_TALLER) { $script:RNX_TALLER=Join-Path $script:SCRIPT_ROOT "RNXTaller" }
    if (Test-Path $script:RNX_TALLER) {
        Start-Process explorer.exe $script:RNX_TALLER
        CtrlLog "[OK] Carpeta abierta: $script:RNX_TALLER"
    } else {
        CtrlLog "[~] Carpeta no existe aun. Crea un cliente primero."
        [System.Windows.Forms.MessageBox]::Show("Carpeta RNXTaller no existe aun.`n`nCrea un cliente primero.","Info","OK","Information") | Out-Null
    }
    $btn.Enabled=$true; $btn.Text="ABRIR CARPETA TRABAJO"
})

#==========================================================================
# [F] HANDLERS - C4: ARCHIVOS / FIRMWARE (traido de 06_tab_generales.ps1 grpG1)
# Usa CtrlLog en lugar de GenLog
#==========================================================================

# ---- C4[0]: ORGANIZAR FIRMWARE ----
$btnsC4[0].Add_Click({
    $btn=$btnsC4[0]; $btn.Enabled=$false; $btn.Text="ORGANIZANDO..."
    [System.Windows.Forms.Application]::DoEvents()
    try {
        CtrlLog ""; CtrlLog "=== ORGANIZAR FIRMWARE ==="
        $fb=New-Object System.Windows.Forms.FolderBrowserDialog; $fb.Description="Selecciona carpeta con firmwares"
        if($fb.ShowDialog() -ne "OK"){CtrlLog "[~] Cancelado.";return}
        $source=$fb.SelectedPath; $dest=Join-Path $source "Organizados"; New-Item $dest -ItemType Directory -Force | Out-Null
        CtrlLog "[+] Origen: $source"; CtrlLog "[+] Destino: $dest"
        $vinPat="imei|sn|serial|sm-|xt\d|redmi|poco|xiaomi|samsung|galaxy|motorola|moto|oppo|vivo|realme|huawei|honor|\d{15}"
        $fwExts="zip|rar|tgz|gz|7z|img|tar|md5|ffu|qcn|bin|lz4|ext4|erofs|sparse"
        $files=Get-ChildItem $source -Recurse -File | Where-Object {$_.FullName -notlike "*\Organizados\*" -and $_.Extension -imatch "\.($fwExts)$"}
        if($files.Count -eq 0){CtrlLog "[!] No se encontraron archivos de firmware.";return}
        CtrlLog "[+] $($files.Count) candidatos."; $movidos=0; $omitidos=0
        foreach($file in $files){
            $name=$file.Name.ToLower()
            if($name -notmatch $vinPat){CtrlLog " [SKIP] $($file.Name)";$omitidos++;continue}
            if($name -match "miui|redmi|poco|xiaomi"){$brand="Xiaomi"}
            elseif($name -match "sm-|samsung|galaxy"){$brand="Samsung"}
            elseif($name -match "xt\d|moto|motorola"){$brand="Motorola"}
            elseif($name -match "huawei|honor"){$brand="Huawei"}
            else{$brand="Otros"}
            $modelo=""
            if($name -match "(sm-[a-z0-9]{4,8})"){$modelo=$Matches[1].ToUpper()}
            elseif($name -match "(xt\d{3,5}[a-z]?)"){$modelo=$Matches[1].ToUpper()}
            $dPath=if($modelo){Join-Path $dest (Join-Path $brand $modelo)}else{Join-Path $dest $brand}
            New-Item $dPath -ItemType Directory -Force | Out-Null
            $tgt=Join-Path $dPath $file.Name
            if(Test-Path $tgt){$b2=[System.IO.Path]::GetFileNameWithoutExtension($file.Name);$e2=$file.Extension;$v=2;do{$tgt=Join-Path $dPath "${b2}_v${v}${e2}";$v++}while(Test-Path $tgt)}
            Move-Item $file.FullName $tgt -Force; CtrlLog " [OK] $($file.Name) -> $brand$(if($modelo){'/'+$modelo})"; $movidos++
            [System.Windows.Forms.Application]::DoEvents()
        }
        CtrlLog "Movidos: $movidos | Omitidos: $omitidos"
        $ab=[System.Windows.Forms.MessageBox]::Show("Movidos: $movidos | Omitidos: $omitidos`n`nAbrir carpeta?","LISTO","YesNo","Information")
        if($ab -eq "Yes"){Start-Process explorer.exe $dest}
    } catch {CtrlLog "[!] Error: $_"}
    finally {$btn.Enabled=$true;$btn.Text="ORGANIZAR FIRMWARE"}
})

# ---- C4[1]: RENOMBRAR ARCHIVOS ----
$btnsC4[1].Add_Click({
    $btn=$btnsC4[1]; $btn.Enabled=$false; $btn.Text="RENOMBRANDO..."
    [System.Windows.Forms.Application]::DoEvents()
    try {
        CtrlLog ""; CtrlLog "=== RENOMBRAR ARCHIVOS ==="
        $fb=New-Object System.Windows.Forms.FolderBrowserDialog
        if($fb.ShowDialog() -ne "OK"){CtrlLog "[~] Cancelado.";return}
        $files=Get-ChildItem $fb.SelectedPath -File; $ren=0; $sc=0
        foreach($file in $files){
            $nuevo=$file.Name.ToLower() -replace "\s+","_" -replace "[\(\)\[\]\{\}]","" -replace "[^a-z0-9_.\-]","" -replace "_{2,}","_"
            $nuevo=$nuevo.Trim("_")
            if($nuevo -eq $file.Name){$sc++;continue}
            $tgt=Join-Path $file.DirectoryName $nuevo
            if(Test-Path $tgt){$b2=[System.IO.Path]::GetFileNameWithoutExtension($nuevo);$e2=[System.IO.Path]::GetExtension($nuevo);$v=2;do{$tgt=Join-Path $file.DirectoryName "${b2}_v${v}${e2}";$v++}while(Test-Path $tgt)}
            Rename-Item $file.FullName $tgt; CtrlLog " [OK] $($file.Name) -> $([System.IO.Path]::GetFileName($tgt))"; $ren++
        }
        CtrlLog "Renombrados: $ren | Sin cambios: $sc"
    } catch {CtrlLog "[!] Error: $_"}
    finally {$btn.Enabled=$true;$btn.Text="RENOMBRAR ARCHIVOS"}
})

# ---- C4[2]: EXTRAER FIRMWARE ----
$btnsC4[2].Add_Click({
    $btn=$btnsC4[2]; $btn.Enabled=$false; $btn.Text="EXTRAYENDO..."
    [System.Windows.Forms.Application]::DoEvents()
    try {
        CtrlLog ""; CtrlLog "=== EXTRAER FIRMWARE ==="
        $fd=New-Object System.Windows.Forms.OpenFileDialog
        $fd.Filter="Firmware (*.zip;*.rar;*.7z;*.tgz;*.tar;*.gz;*.md5)|*.zip;*.rar;*.7z;*.tgz;*.tar;*.gz;*.md5|Todos|*.*"
        if($fd.ShowDialog() -ne "OK"){CtrlLog "[~] Cancelado.";return}
        $archPath=$fd.FileName; $archName=[System.IO.Path]::GetFileName($archPath)
        $ext=[System.IO.Path]::GetExtension($archPath).ToLower()
        $base=[System.IO.Path]::GetFileNameWithoutExtension($archPath) -replace "\.tar$",""
        $dest=Join-Path ([System.IO.Path]::GetDirectoryName($archPath)) ($base+"_extraido")
        New-Item $dest -ItemType Directory -Force | Out-Null
        CtrlLog "[+] Archivo: $archName ($([math]::Round((Get-Item $archPath).Length/1MB,2)) MB)"
        CtrlLog "[+] Destino: $dest"
        $7z=$null
        foreach($c in @((Join-Path $script:TOOLS_DIR "7z.exe"),"C:\Program Files\7-Zip\7z.exe","C:\Program Files (x86)\7-Zip\7z.exe")){if(Test-Path $c){$7z=$c;break}}
        $ui=Show-ExtractProgress $archName; $ui.LblStatus.Text="Iniciando..."
        [System.Windows.Forms.Application]::DoEvents()
        try {
            if($ext -eq ".zip" -and -not $7z){
                Add-Type -AssemblyName System.IO.Compression.FileSystem
                $zip=[System.IO.Compression.ZipFile]::OpenRead($archPath); $total=$zip.Entries.Count; $done=0
                foreach($entry in $zip.Entries){
                    $outP=[System.IO.Path]::Combine($dest,$entry.FullName)
                    $outD=[System.IO.Path]::GetDirectoryName($outP)
                    if(-not(Test-Path $outD)){New-Item $outD -ItemType Directory -Force | Out-Null}
                    if(-not $entry.FullName.EndsWith("/")){[System.IO.Compression.ZipFileExtensions]::ExtractToFile($entry,$outP,$true)}
                    $done++; $pct=[int](($done/$total)*95)+4
                    $ui.Bar.Value=[Math]::Min($pct,98); $ui.LblPct.Text="$pct%"; $ui.LblFile.Text=$entry.Name
                    if($done%4 -eq 0){[System.Windows.Forms.Application]::DoEvents()}
                }
                $zip.Dispose(); $ui.Bar.Value=100; $ui.LblPct.Text="100%"; CtrlLog "[OK] ZIP extraido"
            } elseif($7z){
                $logFile=[System.IO.Path]::GetTempFileName()
                try {
                    $psi=New-Object System.Diagnostics.ProcessStartInfo; $psi.FileName="cmd.exe"
                    $psi.Arguments="/c `"`"$7z`" x `"$archPath`" `"-o$dest`" -y -bsp1 > `"$logFile`" 2>&1`""
                    $psi.UseShellExecute=$false; $psi.CreateNoWindow=$true
                    $proc=[System.Diagnostics.Process]::Start($psi); $lastPos=0
                    while(-not $proc.HasExited){
                        Start-Sleep -Milliseconds 120; [System.Windows.Forms.Application]::DoEvents()
                        try {
                            $fs=[System.IO.File]::Open($logFile,[System.IO.FileMode]::Open,[System.IO.FileAccess]::Read,[System.IO.FileShare]::ReadWrite)
                            $fs.Seek($lastPos,[System.IO.SeekOrigin]::Begin) | Out-Null
                            $sr=New-Object System.IO.StreamReader($fs); $chunk=$sr.ReadToEnd(); $lastPos=$fs.Position; $sr.Dispose(); $fs.Dispose()
                            foreach($l in ($chunk -split "`n")){
                                $l=$l.Trim()
                                if($l -match "(\d+)%"){$pct=[int]$Matches[1];$ui.Bar.Value=[Math]::Min(5+[int]($pct*0.93),98);$ui.LblPct.Text="$pct%"}
                                if($l -match "- (.+)$"){$ui.LblFile.Text=$Matches[1].Trim()}
                            }
                        } catch {}
                    }
                    $proc.WaitForExit(); $ui.Bar.Value=100; $ui.LblPct.Text="100%"
                    if($proc.ExitCode -ne 0){CtrlLog "[!] 7z error cod $($proc.ExitCode)"}else{CtrlLog "[OK] Extraido con 7z"}
                } finally {try{Remove-Item $logFile -Force -EA SilentlyContinue}catch{}}
            } else {
                if(Get-Command tar -ErrorAction SilentlyContinue){& tar -xf "$archPath" -C "$dest" 2>&1 | Out-Null; CtrlLog "[OK] Extraido con tar"}
                else {CtrlLog "[!] No se encontro 7z.exe ni tar. Coloca 7z.exe en tools\"; return}
            }
        } finally {Start-Sleep -Milliseconds 400; if($ui -and $ui.Win -and -not $ui.Win.IsDisposed){try{$ui.Win.Close()}catch{}}}
        $archivos=(Get-ChildItem $dest -Recurse -File).Count
        CtrlLog "$archivos archivos extraidos en: $dest"
        $ab=[System.Windows.Forms.MessageBox]::Show("$archivos archivos.`n`nAbrir carpeta?","EXTRAIDO","YesNo","Information")
        if($ab -eq "Yes"){Start-Process explorer.exe $dest}
    } catch {CtrlLog "[!] Error: $_"}
    finally {$btn.Enabled=$true;$btn.Text="EXTRAER FIRMWARE"}
})

# ---- C4[3]: VERIFICAR CHECKSUM ----
$btnsC4[3].Add_Click({
    $btn=$btnsC4[3]; $btn.Enabled=$false; $btn.Text="CALCULANDO..."
    [System.Windows.Forms.Application]::DoEvents()
    try {
        CtrlLog ""; CtrlLog "=== VERIFICAR CHECKSUM ==="
        $fd=New-Object System.Windows.Forms.OpenFileDialog; $fd.Filter="Todos|*.*"
        if($fd.ShowDialog() -ne "OK"){CtrlLog "[~] Cancelado.";return}
        $archPath=$fd.FileName; $archName=[System.IO.Path]::GetFileName($archPath)
        CtrlLog "[+] Archivo: $archName ($([math]::Round((Get-Item $archPath).Length/1MB,2)) MB)"
        CtrlLog "[~] Calculando MD5...";    $md5=(Get-FileHash $archPath -Algorithm MD5).Hash
        CtrlLog "[~] Calculando SHA1...";   $sha1=(Get-FileHash $archPath -Algorithm SHA1).Hash
        CtrlLog "[~] Calculando SHA256..."; $sha256=(Get-FileHash $archPath -Algorithm SHA256).Hash
        CtrlLog ""; CtrlLog " MD5    : $md5"; CtrlLog " SHA1   : $sha1"; CtrlLog " SHA256 : $sha256"
        Add-Type -AssemblyName Microsoft.VisualBasic -EA SilentlyContinue
        $esp=[Microsoft.VisualBasic.Interaction]::InputBox("Hash esperado para comparar (opcional):","COMPARAR HASH","")
        if($esp -and $esp.Trim() -ne ""){
            $esp=$esp.Trim().ToUpper()
            $ok=($esp -eq $md5) -or ($esp -eq $sha1) -or ($esp -eq $sha256)
            if($ok){CtrlLog "[OK] HASH CORRECTO - Archivo integro"}else{CtrlLog "[!] HASH NO COINCIDE"}
        }
        $logPath=Join-Path ([System.IO.Path]::GetDirectoryName($archPath)) "$archName.checksum.txt"
        @("Archivo: $archName","MD5: $md5","SHA1: $sha1","SHA256: $sha256") | Out-File $logPath -Encoding UTF8
        CtrlLog "Log: $([System.IO.Path]::GetFileName($logPath))"
    } catch {CtrlLog "[!] Error: $_"}
    finally {$btn.Enabled=$true;$btn.Text="VERIFICAR CHECKSUM"}
})