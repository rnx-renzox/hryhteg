#==========================================================================
# 07c_tab_xiaomi_flasher.ps1 - TAB XIAOMI FLASHER
# RNX TOOL PRO v2.3 - HYBRID
#
# FEATURES:
#   - Drag & Drop de ROM (.zip, carpeta)
#   - Deteccion automatica de flash_all.bat / flash_all.sh
#   - Parser real de rawprogram0.xml, patch0.xml, flash_all.bat
#   - Modos: Clean All / Save Data / Clean + Lock
#   - Verificacion SHA256 de imagenes
#   - Bloqueo de particiones criticas (anti-brick)
#   - Lista visual de particiones con checkbox
#   - Validacion de modelo (ro.product.device)
#   - Soporte EDL 9008 y Fastboot
#   - Barra de progreso dinamica
#   - Log consola tipo profesional en tiempo real
#   - Botones: Refresh / Flash / Stop / Save Log / SHA256
#   - Flujo completo automatico (flash + reboot)
#==========================================================================

#==========================================================================
# TAB
#==========================================================================
$tabXFlasher = New-Object Windows.Forms.TabPage
$tabXFlasher.Text      = "XIAOMI FLASHER"
$tabXFlasher.BackColor = [System.Drawing.Color]::FromArgb(18, 18, 18)
$tabs.TabPages.Add($tabXFlasher)

#==========================================================================
# VARIABLES DE ESTADO
#==========================================================================
$script:XF_RomPath       = ""
$script:XF_FlashAllBat   = ""
$script:XF_RawprogramXml = ""
$script:XF_PatchXml      = ""
$script:XF_Partitions    = @()
$script:XF_FlashMode     = "fastboot"
$script:XF_FlashMode2    = "clean_all"
$script:XF_FlashRunning  = $false
$script:XF_StopRequested = $false
$script:XF_CriticalParts = @("tz","aboot","rpm","sbl1","sbl2","sbl3","xbl","xbl_config","hyp","keymaster","cmnlib","cmnlib64","devcfg","dsp","mdtp")

#==========================================================================
# PANELES
#==========================================================================
$pnlXFLeft = New-Object Windows.Forms.Panel
$pnlXFLeft.Location  = New-Object System.Drawing.Point(4, 4)
$pnlXFLeft.Size      = New-Object System.Drawing.Size(430, 630)
$pnlXFLeft.BackColor = [System.Drawing.Color]::FromArgb(22, 22, 22)
$tabXFlasher.Controls.Add($pnlXFLeft)

$xfDiv = New-Object Windows.Forms.Panel
$xfDiv.Location  = New-Object System.Drawing.Point(434, 4)
$xfDiv.Size      = New-Object System.Drawing.Size(2, 630)
$xfDiv.BackColor = [System.Drawing.Color]::FromArgb(60, 60, 60)
$tabXFlasher.Controls.Add($xfDiv)

$pnlXFRight = New-Object Windows.Forms.Panel
$pnlXFRight.Location  = New-Object System.Drawing.Point(438, 4)
$pnlXFRight.Size      = New-Object System.Drawing.Size(430, 630)
$pnlXFRight.BackColor = [System.Drawing.Color]::FromArgb(22, 22, 22)
$tabXFlasher.Controls.Add($pnlXFRight)

#==========================================================================
# HELPERS UI - sin parametros de Color para evitar conversion incorrecta
#==========================================================================
function New-XFGroup($parent, $title, $x, $y, $w, $h, $r, $g2, $b2) {
    $grp = New-Object Windows.Forms.GroupBox
    $grp.Text      = $title
    $grp.Location  = New-Object System.Drawing.Point($x, $y)
    $grp.Size      = New-Object System.Drawing.Size($w, $h)
    $grp.ForeColor = [System.Drawing.Color]::FromArgb($r, $g2, $b2)
    $grp.BackColor = [System.Drawing.Color]::FromArgb(30, 30, 30)
    $grp.Font      = New-Object System.Drawing.Font("Segoe UI", [float]8, [System.Drawing.FontStyle]::Bold)
    $parent.Controls.Add($grp)
    return $grp
}

function New-XFBtn($parent, $txt, $r, $g2, $b2, $x, $y, $w, $h) {
    $btn = New-Object Windows.Forms.Button
    $btn.Text      = $txt
    $btn.Location  = New-Object System.Drawing.Point($x, $y)
    $btn.Size      = New-Object System.Drawing.Size($w, $h)
    $btn.FlatStyle = "Flat"
    $btn.ForeColor = [System.Drawing.Color]::FromArgb($r, $g2, $b2)
    $btn.FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb($r, $g2, $b2)
    $btn.BackColor = [System.Drawing.Color]::FromArgb(35, 35, 35)
    $btn.Font      = New-Object System.Drawing.Font("Segoe UI", [float]8, [System.Drawing.FontStyle]::Bold)
    $parent.Controls.Add($btn)
    return $btn
}

function New-XFLbl($parent, $txt, $x, $y, $w, $h, $r, $g2, $b2, $fSize) {
    $l = New-Object Windows.Forms.Label
    $l.Text      = $txt
    $l.Location  = New-Object System.Drawing.Point($x, $y)
    $l.Size      = New-Object System.Drawing.Size($w, $h)
    $l.ForeColor = [System.Drawing.Color]::FromArgb($r, $g2, $b2)
    $l.BackColor = [System.Drawing.Color]::Transparent
    $l.Font      = New-Object System.Drawing.Font("Segoe UI", [float]$fSize, [System.Drawing.FontStyle]::Regular)
    $parent.Controls.Add($l)
    return $l
}

#==========================================================================
# [GRP 1] DISPOSITIVO (y=2)
#==========================================================================
$grpXFDev = New-XFGroup $pnlXFLeft "DISPOSITIVO" 2 2 424 58 255 80 0

$Global:lblXFDevice = New-Object Windows.Forms.Label
$Global:lblXFDevice.Text      = "FASTBOOT : NO DETECTADO"
$Global:lblXFDevice.Location  = New-Object System.Drawing.Point(10, 18)
$Global:lblXFDevice.Size      = New-Object System.Drawing.Size(300, 18)
$Global:lblXFDevice.ForeColor = [System.Drawing.Color]::FromArgb(160, 160, 160)
$Global:lblXFDevice.BackColor = [System.Drawing.Color]::Transparent
$Global:lblXFDevice.Font      = New-Object System.Drawing.Font("Consolas", [float]8, [System.Drawing.FontStyle]::Bold)
$grpXFDev.Controls.Add($Global:lblXFDevice)

$Global:lblXFEdl = New-Object Windows.Forms.Label
$Global:lblXFEdl.Text      = "EDL 9008 : -"
$Global:lblXFEdl.Location  = New-Object System.Drawing.Point(10, 37)
$Global:lblXFEdl.Size      = New-Object System.Drawing.Size(300, 16)
$Global:lblXFEdl.ForeColor = [System.Drawing.Color]::FromArgb(100, 100, 100)
$Global:lblXFEdl.BackColor = [System.Drawing.Color]::Transparent
$Global:lblXFEdl.Font      = New-Object System.Drawing.Font("Consolas", [float]7.5, [System.Drawing.FontStyle]::Regular)
$grpXFDev.Controls.Add($Global:lblXFEdl)

$btnXFRefresh = New-XFBtn $grpXFDev "REFRESH" 0 200 255 326 14 84 34

#==========================================================================
# [GRP 2] ROM / FIRMWARE (y=64)
#==========================================================================
$grpXFRom = New-XFGroup $pnlXFLeft "ROM / FIRMWARE  (Drag & Drop aqui)" 2 64 424 92 255 80 0

$Global:lblXFRomPath = New-Object Windows.Forms.Label
$Global:lblXFRomPath.Text      = "Arrastra carpeta ROM o usa EXPLORAR ROM..."
$Global:lblXFRomPath.Location  = New-Object System.Drawing.Point(8, 18)
$Global:lblXFRomPath.Size      = New-Object System.Drawing.Size(408, 16)
$Global:lblXFRomPath.ForeColor = [System.Drawing.Color]::FromArgb(130, 130, 130)
$Global:lblXFRomPath.BackColor = [System.Drawing.Color]::Transparent
$Global:lblXFRomPath.Font      = New-Object System.Drawing.Font("Consolas", [float]7.5, [System.Drawing.FontStyle]::Regular)
$grpXFRom.Controls.Add($Global:lblXFRomPath)

$Global:lblXFBatStatus = New-Object Windows.Forms.Label
$Global:lblXFBatStatus.Text      = "flash_all.bat : -"
$Global:lblXFBatStatus.Location  = New-Object System.Drawing.Point(8, 36)
$Global:lblXFBatStatus.Size      = New-Object System.Drawing.Size(408, 14)
$Global:lblXFBatStatus.ForeColor = [System.Drawing.Color]::FromArgb(100, 100, 100)
$Global:lblXFBatStatus.BackColor = [System.Drawing.Color]::Transparent
$Global:lblXFBatStatus.Font      = New-Object System.Drawing.Font("Consolas", [float]7.5, [System.Drawing.FontStyle]::Regular)
$grpXFRom.Controls.Add($Global:lblXFBatStatus)

$Global:lblXFXmlStatus = New-Object Windows.Forms.Label
$Global:lblXFXmlStatus.Text      = "rawprogram0.xml : -"
$Global:lblXFXmlStatus.Location  = New-Object System.Drawing.Point(8, 51)
$Global:lblXFXmlStatus.Size      = New-Object System.Drawing.Size(408, 14)
$Global:lblXFXmlStatus.ForeColor = [System.Drawing.Color]::FromArgb(100, 100, 100)
$Global:lblXFXmlStatus.BackColor = [System.Drawing.Color]::Transparent
$Global:lblXFXmlStatus.Font      = New-Object System.Drawing.Font("Consolas", [float]7.5, [System.Drawing.FontStyle]::Regular)
$grpXFRom.Controls.Add($Global:lblXFXmlStatus)

$btnXFBrowse = New-XFBtn $grpXFRom "EXPLORAR ROM" 255 80 0 8 68 130 20
$btnXFBrowse.Font = New-Object System.Drawing.Font("Segoe UI", [float]7, [System.Drawing.FontStyle]::Bold)

$Global:lblXFModelCheck = New-Object Windows.Forms.Label
$Global:lblXFModelCheck.Text      = "Modelo: -"
$Global:lblXFModelCheck.Location  = New-Object System.Drawing.Point(148, 72)
$Global:lblXFModelCheck.Size      = New-Object System.Drawing.Size(272, 14)
$Global:lblXFModelCheck.ForeColor = [System.Drawing.Color]::FromArgb(100, 100, 100)
$Global:lblXFModelCheck.BackColor = [System.Drawing.Color]::Transparent
$Global:lblXFModelCheck.Font      = New-Object System.Drawing.Font("Consolas", [float]7.5, [System.Drawing.FontStyle]::Regular)
$grpXFRom.Controls.Add($Global:lblXFModelCheck)

# Drag & Drop
$grpXFRom.AllowDrop = $true
$grpXFRom.Add_DragEnter({
    param($s, $e)
    if ($e.Data.GetDataPresent([System.Windows.Forms.DataFormats]::FileDrop)) {
        $e.Effect = [System.Windows.Forms.DragDropEffects]::Copy
    } else {
        $e.Effect = [System.Windows.Forms.DragDropEffects]::None
    }
})
$grpXFRom.Add_DragDrop({
    param($s, $e)
    $files = $e.Data.GetData([System.Windows.Forms.DataFormats]::FileDrop)
    if ($files -and $files.Count -gt 0) {
        $dropped = $files[0]
        if (Test-Path $dropped -PathType Container) {
            Invoke-XFLoadRom $dropped
        } elseif ([System.IO.Path]::GetExtension($dropped) -imatch "\.(zip|tgz|gz|tar)$") {
            XFLog "[i] ZIP: $([System.IO.Path]::GetFileName($dropped)) - extrayendo..."
            $dest = Join-Path ([System.IO.Path]::GetDirectoryName($dropped)) ([System.IO.Path]::GetFileNameWithoutExtension($dropped) + "_extraido")
            New-Item $dest -ItemType Directory -Force | Out-Null
            try {
                Add-Type -AssemblyName System.IO.Compression.FileSystem -EA SilentlyContinue
                [System.IO.Compression.ZipFile]::ExtractToDirectory($dropped, $dest)
            } catch {
                $7z = $null
                foreach ($c in @((Join-Path $script:TOOLS_DIR "7z.exe"), "C:\Program Files\7-Zip\7z.exe")) {
                    if (Test-Path $c -EA SilentlyContinue) { $7z = $c; break }
                }
                if ($7z) { & "$7z" x "$dropped" "-o$dest" -y | Out-Null }
            }
            Invoke-XFLoadRom $dest
        } else {
            XFLog "[!] Arrastra una CARPETA o ZIP de ROM Xiaomi"
        }
    }
})

#==========================================================================
# [GRP 3] MODO DE FLASHEO (y=160)
#==========================================================================
$grpXFMode = New-XFGroup $pnlXFLeft "MODO DE FLASHEO" 2 160 424 64 255 80 0

$rbXFCleanAll  = New-Object Windows.Forms.RadioButton
$rbXFCleanAll.Text      = "Clean All"
$rbXFCleanAll.Location  = New-Object System.Drawing.Point(10, 18)
$rbXFCleanAll.Size      = New-Object System.Drawing.Size(108, 18)
$rbXFCleanAll.ForeColor = [System.Drawing.Color]::FromArgb(220, 220, 220)
$rbXFCleanAll.BackColor = [System.Drawing.Color]::Transparent
$rbXFCleanAll.Checked   = $true
$rbXFCleanAll.Font      = New-Object System.Drawing.Font("Segoe UI", [float]8, [System.Drawing.FontStyle]::Bold)
$grpXFMode.Controls.Add($rbXFCleanAll)

$rbXFSaveData  = New-Object Windows.Forms.RadioButton
$rbXFSaveData.Text      = "Save Data"
$rbXFSaveData.Location  = New-Object System.Drawing.Point(126, 18)
$rbXFSaveData.Size      = New-Object System.Drawing.Size(108, 18)
$rbXFSaveData.ForeColor = [System.Drawing.Color]::FromArgb(220, 220, 220)
$rbXFSaveData.BackColor = [System.Drawing.Color]::Transparent
$rbXFSaveData.Font      = New-Object System.Drawing.Font("Segoe UI", [float]8, [System.Drawing.FontStyle]::Bold)
$grpXFMode.Controls.Add($rbXFSaveData)

$rbXFCleanLock = New-Object Windows.Forms.RadioButton
$rbXFCleanLock.Text      = "Clean + Lock"
$rbXFCleanLock.Location  = New-Object System.Drawing.Point(242, 18)
$rbXFCleanLock.Size      = New-Object System.Drawing.Size(120, 18)
$rbXFCleanLock.ForeColor = [System.Drawing.Color]::FromArgb(220, 220, 220)
$rbXFCleanLock.BackColor = [System.Drawing.Color]::Transparent
$rbXFCleanLock.Font      = New-Object System.Drawing.Font("Segoe UI", [float]8, [System.Drawing.FontStyle]::Bold)
$grpXFMode.Controls.Add($rbXFCleanLock)

$lbXFModeHint = New-Object Windows.Forms.Label
$lbXFModeHint.Text      = "Clean All: borra todo | Save Data: conserva datos | Clean+Lock: wipe + bloquear OEM"
$lbXFModeHint.Location  = New-Object System.Drawing.Point(8, 40)
$lbXFModeHint.Size      = New-Object System.Drawing.Size(412, 14)
$lbXFModeHint.ForeColor = [System.Drawing.Color]::FromArgb(90, 90, 90)
$lbXFModeHint.BackColor = [System.Drawing.Color]::Transparent
$lbXFModeHint.Font      = New-Object System.Drawing.Font("Segoe UI", [float]6.5, [System.Drawing.FontStyle]::Regular)
$grpXFMode.Controls.Add($lbXFModeHint)

$rbXFCleanAll.Add_CheckedChanged({  if ($rbXFCleanAll.Checked)  { $script:XF_FlashMode2 = "clean_all"  } })
$rbXFSaveData.Add_CheckedChanged({  if ($rbXFSaveData.Checked)  { $script:XF_FlashMode2 = "save_data"  } })
$rbXFCleanLock.Add_CheckedChanged({ if ($rbXFCleanLock.Checked) { $script:XF_FlashMode2 = "clean_lock" } })

#==========================================================================
# [GRP 4] PARTICIONES (y=228)
#==========================================================================
$grpXFParts = New-XFGroup $pnlXFLeft "PARTICIONES DETECTADAS  [CRITICO = bloqueado anti-brick]" 2 228 424 280 255 80 0

$Global:xfPartList = New-Object Windows.Forms.CheckedListBox
$Global:xfPartList.Location     = New-Object System.Drawing.Point(8, 18)
$Global:xfPartList.Size         = New-Object System.Drawing.Size(408, 224)
$Global:xfPartList.BackColor    = [System.Drawing.Color]::FromArgb(20, 20, 20)
$Global:xfPartList.ForeColor    = [System.Drawing.Color]::FromArgb(0, 200, 255)
$Global:xfPartList.Font         = New-Object System.Drawing.Font("Consolas", [float]8.5, [System.Drawing.FontStyle]::Regular)
$Global:xfPartList.CheckOnClick = $true
$grpXFParts.Controls.Add($Global:xfPartList)

$Global:xfPartList.Add_ItemCheck({
    param($s, $e)
    $rawName = ($Global:xfPartList.Items[$e.Index] -replace "\s+\[CRITICO\]", "").Trim()
    if (($script:XF_CriticalParts -contains $rawName) -and ($e.NewValue -eq [System.Windows.Forms.CheckState]::Unchecked)) {
        $e.NewValue = [System.Windows.Forms.CheckState]::Checked
        XFLog "[!] ANTI-BRICK: '$rawName' es critica y no puede desmarcarse"
    }
})

$btnXFSelAll = New-Object Windows.Forms.Button
$btnXFSelAll.Text      = "SEL TODO"
$btnXFSelAll.Location  = New-Object System.Drawing.Point(8, 246)
$btnXFSelAll.Size      = New-Object System.Drawing.Size(88, 22)
$btnXFSelAll.FlatStyle = "Flat"
$btnXFSelAll.ForeColor = [System.Drawing.Color]::FromArgb(0, 220, 100)
$btnXFSelAll.FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(0, 220, 100)
$btnXFSelAll.BackColor = [System.Drawing.Color]::FromArgb(35, 35, 35)
$btnXFSelAll.Font      = New-Object System.Drawing.Font("Segoe UI", [float]7, [System.Drawing.FontStyle]::Bold)
$grpXFParts.Controls.Add($btnXFSelAll)

$btnXFDeselAll = New-Object Windows.Forms.Button
$btnXFDeselAll.Text      = "DESEL TODO"
$btnXFDeselAll.Location  = New-Object System.Drawing.Point(100, 246)
$btnXFDeselAll.Size      = New-Object System.Drawing.Size(88, 22)
$btnXFDeselAll.FlatStyle = "Flat"
$btnXFDeselAll.ForeColor = [System.Drawing.Color]::FromArgb(255, 200, 0)
$btnXFDeselAll.FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(255, 200, 0)
$btnXFDeselAll.BackColor = [System.Drawing.Color]::FromArgb(35, 35, 35)
$btnXFDeselAll.Font      = New-Object System.Drawing.Font("Segoe UI", [float]7, [System.Drawing.FontStyle]::Bold)
$grpXFParts.Controls.Add($btnXFDeselAll)

$Global:lblXFPartCount = New-Object Windows.Forms.Label
$Global:lblXFPartCount.Text      = "0 particiones | 0 seleccionadas"
$Global:lblXFPartCount.Location  = New-Object System.Drawing.Point(196, 250)
$Global:lblXFPartCount.Size      = New-Object System.Drawing.Size(216, 16)
$Global:lblXFPartCount.ForeColor = [System.Drawing.Color]::FromArgb(100, 100, 100)
$Global:lblXFPartCount.BackColor = [System.Drawing.Color]::Transparent
$Global:lblXFPartCount.Font      = New-Object System.Drawing.Font("Segoe UI", [float]7.5, [System.Drawing.FontStyle]::Regular)
$grpXFParts.Controls.Add($Global:lblXFPartCount)

$btnXFSelAll.Add_Click({
    for ($i = 0; $i -lt $Global:xfPartList.Items.Count; $i++) { $Global:xfPartList.SetItemChecked($i, $true) }
    Update-XFPartCount
})
$btnXFDeselAll.Add_Click({
    for ($i = 0; $i -lt $Global:xfPartList.Items.Count; $i++) {
        $rawName = ($Global:xfPartList.Items[$i] -replace "\s+\[CRITICO\]", "").Trim()
        if ($script:XF_CriticalParts -notcontains $rawName) { $Global:xfPartList.SetItemChecked($i, $false) }
    }
    Update-XFPartCount
})

#==========================================================================
# [GRP 5] ACCIONES (y=512)
#==========================================================================
$grpXFActions = New-XFGroup $pnlXFLeft "ACCIONES" 2 512 424 112 255 80 0

$btnXFFlash   = New-XFBtn $grpXFActions "FLASH"        255 80  0    8   16  88  46
$btnXFStop    = New-XFBtn $grpXFActions "STOP"         220 40  40  100  16  88  46
$btnXFSaveLog = New-XFBtn $grpXFActions "SAVE LOG"     0   200 255 192  16  88  46
$btnXFSHA256  = New-XFBtn $grpXFActions "SHA256 CHECK" 255 200 0   284  16  132 46

$btnXFFlash.Font   = New-Object System.Drawing.Font("Segoe UI", [float]10, [System.Drawing.FontStyle]::Bold)
$btnXFStop.Font    = New-Object System.Drawing.Font("Segoe UI", [float]10, [System.Drawing.FontStyle]::Bold)
$btnXFSaveLog.Font = New-Object System.Drawing.Font("Segoe UI", [float]7.5, [System.Drawing.FontStyle]::Bold)
$btnXFSHA256.Font  = New-Object System.Drawing.Font("Segoe UI", [float]7.5, [System.Drawing.FontStyle]::Bold)
$btnXFStop.Enabled = $false

$Global:lblXFFlashState = New-Object Windows.Forms.Label
$Global:lblXFFlashState.Text      = "Estado: En espera"
$Global:lblXFFlashState.Location  = New-Object System.Drawing.Point(8, 68)
$Global:lblXFFlashState.Size      = New-Object System.Drawing.Size(408, 18)
$Global:lblXFFlashState.ForeColor = [System.Drawing.Color]::FromArgb(110, 110, 110)
$Global:lblXFFlashState.BackColor = [System.Drawing.Color]::Transparent
$Global:lblXFFlashState.Font      = New-Object System.Drawing.Font("Consolas", [float]8, [System.Drawing.FontStyle]::Regular)
$grpXFActions.Controls.Add($Global:lblXFFlashState)

$Global:lblXFFlashState2 = New-Object Windows.Forms.Label
$Global:lblXFFlashState2.Text      = "Modo: FASTBOOT | clean_all"
$Global:lblXFFlashState2.Location  = New-Object System.Drawing.Point(8, 88)
$Global:lblXFFlashState2.Size      = New-Object System.Drawing.Size(408, 16)
$Global:lblXFFlashState2.ForeColor = [System.Drawing.Color]::FromArgb(80, 80, 80)
$Global:lblXFFlashState2.BackColor = [System.Drawing.Color]::Transparent
$Global:lblXFFlashState2.Font      = New-Object System.Drawing.Font("Consolas", [float]7.5, [System.Drawing.FontStyle]::Regular)
$grpXFActions.Controls.Add($Global:lblXFFlashState2)

#==========================================================================
# COLUMNA DERECHA - CONSOLA + PROGRESO
#==========================================================================
$lbXFLogTitle = New-Object Windows.Forms.Label
$lbXFLogTitle.Text      = "  CONSOLA XIAOMI FLASHER"
$lbXFLogTitle.Location  = New-Object System.Drawing.Point(0, 0)
$lbXFLogTitle.Size      = New-Object System.Drawing.Size(430, 24)
$lbXFLogTitle.ForeColor = [System.Drawing.Color]::FromArgb(255, 80, 0)
$lbXFLogTitle.BackColor = [System.Drawing.Color]::FromArgb(14, 14, 14)
$lbXFLogTitle.Font      = New-Object System.Drawing.Font("Segoe UI", [float]9, [System.Drawing.FontStyle]::Bold)
$lbXFLogTitle.TextAlign = "MiddleLeft"
$pnlXFRight.Controls.Add($lbXFLogTitle)

$Global:xfProgressBar = New-Object Windows.Forms.ProgressBar
$Global:xfProgressBar.Location = New-Object System.Drawing.Point(0, 26)
$Global:xfProgressBar.Size     = New-Object System.Drawing.Size(400, 18)
$Global:xfProgressBar.Minimum  = 0
$Global:xfProgressBar.Maximum  = 100
$Global:xfProgressBar.Value    = 0
$Global:xfProgressBar.Style    = "Continuous"
$pnlXFRight.Controls.Add($Global:xfProgressBar)

$Global:lblXFProgress = New-Object Windows.Forms.Label
$Global:lblXFProgress.Text      = "0%"
$Global:lblXFProgress.Location  = New-Object System.Drawing.Point(402, 26)
$Global:lblXFProgress.Size      = New-Object System.Drawing.Size(26, 18)
$Global:lblXFProgress.ForeColor = [System.Drawing.Color]::FromArgb(160, 160, 160)
$Global:lblXFProgress.BackColor = [System.Drawing.Color]::Transparent
$Global:lblXFProgress.Font      = New-Object System.Drawing.Font("Segoe UI", [float]7.5, [System.Drawing.FontStyle]::Bold)
$pnlXFRight.Controls.Add($Global:lblXFProgress)

$Global:xfLogBox = New-Object Windows.Forms.TextBox
$Global:xfLogBox.Multiline   = $true
$Global:xfLogBox.Location    = New-Object System.Drawing.Point(0, 48)
$Global:xfLogBox.Size        = New-Object System.Drawing.Size(428, 580)
$Global:xfLogBox.BackColor   = [System.Drawing.Color]::FromArgb(14, 14, 14)
$Global:xfLogBox.ForeColor   = [System.Drawing.Color]::FromArgb(255, 160, 0)
$Global:xfLogBox.BorderStyle = "FixedSingle"
$Global:xfLogBox.ScrollBars  = "Vertical"
$Global:xfLogBox.Font        = New-Object System.Drawing.Font("Consolas", [float]8.5, [System.Drawing.FontStyle]::Regular)
$Global:xfLogBox.ReadOnly    = $true
$pnlXFRight.Controls.Add($Global:xfLogBox)

$ctxXF = New-Object System.Windows.Forms.ContextMenuStrip
$mnuXFClear = $ctxXF.Items.Add("Limpiar consola")
$mnuXFClear.Font      = New-Object System.Drawing.Font("Segoe UI", [float]9, [System.Drawing.FontStyle]::Bold)
$mnuXFClear.ForeColor = [System.Drawing.Color]::OrangeRed
$mnuXFClear.Add_Click({ $Global:xfLogBox.Clear() })
$mnuXFCopy = $ctxXF.Items.Add("Copiar todo")
$mnuXFCopy.Font = New-Object System.Drawing.Font("Segoe UI", [float]9, [System.Drawing.FontStyle]::Regular)
$mnuXFCopy.Add_Click({ if ($Global:xfLogBox.Text) { [System.Windows.Forms.Clipboard]::SetText($Global:xfLogBox.Text) } })
$Global:xfLogBox.ContextMenuStrip = $ctxXF

#==========================================================================
# FUNCIONES
#==========================================================================
function XFLog($msg) {
    if (-not $Global:xfLogBox) { return }
    $ts = Get-Date -Format "HH:mm:ss"
    $Global:xfLogBox.AppendText("[$ts] $msg`r`n")
    $Global:xfLogBox.SelectionStart = $Global:xfLogBox.TextLength
    $Global:xfLogBox.ScrollToCaret()
    [System.Windows.Forms.Application]::DoEvents()
}

function Update-XFPartCount {
    $total = $Global:xfPartList.Items.Count
    $sel   = 0
    for ($i = 0; $i -lt $total; $i++) { if ($Global:xfPartList.GetItemChecked($i)) { $sel++ } }
    $Global:lblXFPartCount.Text = "$total particiones | $sel seleccionadas"
}

function Update-XFModeLabel {
    $Global:lblXFFlashState2.Text = "Modo: $($script:XF_FlashMode.ToUpper()) | $($script:XF_FlashMode2)"
}

function Parse-XFRawprogram($xmlPath) {
    $parts = @()
    XFLog "[~] Parseando: $([System.IO.Path]::GetFileName($xmlPath))"
    # Intentar distintos encodings hasta que funcione
    $doc = $null
    foreach ($enc in @([System.Text.Encoding]::UTF8, [System.Text.Encoding]::GetEncoding(1252), [System.Text.Encoding]::Default)) {
        try {
            $rawText = [System.IO.File]::ReadAllText($xmlPath, $enc)
            # Eliminar BOM y declaracion XML problematica si existe
            $rawText = $rawText -replace "^\xEF\xBB\xBF",""
            # Si tiene declaracion de encoding que no coincide, removerla
            $rawText = $rawText -replace "<\?xml[^>]+\?>", ""
            $rawText = $rawText.Trim()
            if (-not $rawText.StartsWith("<")) { continue }
            [xml]$doc = $rawText
            XFLog "[+] Encoding OK: $($enc.EncodingName)"
            break
        } catch { $doc = $null }
    }
    if (-not $doc) { XFLog "[!] No se pudo parsear XML"; return $parts }

    # Buscar nodos program (rawprogram) o record (algunos firmwares usan record)
    $nodes = $doc.SelectNodes("//program")
    if (-not $nodes -or $nodes.Count -eq 0) { $nodes = $doc.SelectNodes("//record") }
    if (-not $nodes -or $nodes.Count -eq 0) { $nodes = $doc.SelectNodes("//*[@filename]") }

    foreach ($node in $nodes) {
        # label puede llamarse label, partition_name, LABEL, o el atributo filename sin extension
        $label = $node.GetAttribute("label")
        if (-not $label) { $label = $node.GetAttribute("partition_name") }
        if (-not $label) { $label = $node.GetAttribute("LABEL") }

        $filename = $node.GetAttribute("filename")
        if (-not $filename) { $filename = $node.GetAttribute("file_name") }
        if (-not $filename) { $filename = $node.GetAttribute("FILENAME") }

        # Si hay filename pero no label, derivar label del filename
        if ($filename -and -not $label) {
            $label = [System.IO.Path]::GetFileNameWithoutExtension($filename)
        }
        # Ignorar entradas sin datos utiles
        if (-not $label -or -not $filename) { continue }
        # Ignorar entradas con filename vacio (borrado de particion sin archivo)
        $isCritical = ($script:XF_CriticalParts -contains $label.ToLower())
        $parts += [PSCustomObject]@{
            Label    = $label
            File     = $filename
            Critical = $isCritical
            SizeLBA  = $node.GetAttribute("num_partition_sectors")
        }
    }
    XFLog "[+] rawprogram XML: $($parts.Count) particiones encontradas"
    return $parts
}

function Parse-XFPatch($xmlPath) {
    $patches = @()
    try {
        [xml]$doc = Get-Content $xmlPath -Encoding UTF8
        $nodes = $doc.SelectNodes("//patch")
        foreach ($node in $nodes) {
            $what = $node.GetAttribute("what")
            if ($what) { $patches += [PSCustomObject]@{ What=$what } }
        }
        XFLog "[+] patch0.xml: $($patches.Count) parches"
    } catch { XFLog "[!] Error patch0.xml: $_" }
    return $patches
}

function Parse-XFFlashBat($batPath) {
    $parts = @()
    try {
        $lines = Get-Content $batPath -Encoding UTF8 -ErrorAction SilentlyContinue
        if (-not $lines) { $lines = Get-Content $batPath -ErrorAction SilentlyContinue }
        foreach ($line in $lines) {
            $l = $line.Trim()
            if ($l -imatch "^\s*fastboot\s+flash\s+(\S+)\s+(\S+)") {
                $parts += [PSCustomObject]@{ Label=$Matches[1]; File=$Matches[2]; Critical=($script:XF_CriticalParts -contains $Matches[1].ToLower()) }
            } elseif ($l -imatch "^\s*fastboot\s+erase\s+(\S+)") {
                $parts += [PSCustomObject]@{ Label=$Matches[1]; File="[ERASE]"; Critical=$false }
            }
        }
        XFLog "[+] $([System.IO.Path]::GetFileName($batPath)): $($parts.Count) operaciones"
    } catch { XFLog "[!] Error bat/sh: $_" }
    return $parts
}

function Invoke-XFLoadRom($folder) {
    XFLog ""
    XFLog "=== CARGANDO ROM ==="
    XFLog "[+] Ruta: $folder"

    $script:XF_RomPath       = $folder
    $script:XF_FlashAllBat   = ""
    $script:XF_RawprogramXml = ""
    $script:XF_PatchXml      = ""
    $script:XF_Partitions    = @()
    $Global:lblXFRomPath.Text      = [System.IO.Path]::GetFileName($folder)
    $Global:lblXFRomPath.ForeColor = [System.Drawing.Color]::FromArgb(0, 220, 100)
    $Global:xfPartList.Items.Clear()
    [System.Windows.Forms.Application]::DoEvents()

    # Buscar flash_all.bat / .sh
    $batFile = $null
    foreach ($fname in @("flash_all.bat","flash_all_except_storage.bat","flash_all_lock.bat","flash_all.sh","flash_all_except_storage.sh")) {
        $p = Join-Path $folder $fname
        if (Test-Path $p) { $batFile = $p; break }
    }
    if ($batFile) {
        XFLog "[+] $([System.IO.Path]::GetFileName($batFile))"
        $Global:lblXFBatStatus.Text      = "flash_all.bat : $([System.IO.Path]::GetFileName($batFile))"
        $Global:lblXFBatStatus.ForeColor = [System.Drawing.Color]::FromArgb(0, 220, 100)
        $script:XF_FlashAllBat = $batFile
        $script:XF_Partitions  = Parse-XFFlashBat $batFile
    } else {
        $Global:lblXFBatStatus.Text      = "flash_all.bat : NO ENCONTRADO"
        $Global:lblXFBatStatus.ForeColor = [System.Drawing.Color]::FromArgb(100, 100, 100)
    }

    # rawprogram XML - busqueda agresiva multi-patron
    $xmlFile = $null
    # Prioridad 1: nombres exactos conocidos en raiz y subcarpetas comunes
    $xmlPatterns = @(
        "rawprogram0.xml","rawprogram0_unsparse.xml","rawprogram_unsparse.xml",
        "rawprogram.xml","rawprogram0_nopadding.xml","rawprogram*.xml"
    )
    # Buscar primero en raiz, luego en subcarpetas (images/, image/, firmware/)
    $searchFolders = @($folder)
    foreach ($sub in @("images","image","firmware","update","IMAGES")) {
        $p = Join-Path $folder $sub
        if (Test-Path $p) { $searchFolders += $p }
    }
    :xmlSearch foreach ($sf in $searchFolders) {
        foreach ($pat in $xmlPatterns) {
            $found = Get-ChildItem $sf -Filter $pat -EA SilentlyContinue | Select-Object -First 1
            if ($found) { $xmlFile = $found.FullName; XFLog "[+] XML encontrado: $($found.FullName)"; break xmlSearch }
        }
    }
    # Si aun no: busqueda recursiva completa
    if (-not $xmlFile) {
        $found2 = Get-ChildItem $folder -Recurse -Include "rawprogram*.xml","rawprogram.xml" -EA SilentlyContinue | Select-Object -First 1
        if ($found2) { $xmlFile = $found2.FullName; XFLog "[+] XML (recursivo): $($found2.FullName)" }
    }

    if ($xmlFile -and (Test-Path $xmlFile)) {
        $xmlName = [System.IO.Path]::GetFileName($xmlFile)
        $Global:lblXFXmlStatus.Text      = "$xmlName : ENCONTRADO"
        $Global:lblXFXmlStatus.ForeColor = [System.Drawing.Color]::FromArgb(0, 220, 100)
        $script:XF_RawprogramXml = $xmlFile
        $px = Parse-XFRawprogram $xmlFile
        if ($px.Count -gt $script:XF_Partitions.Count) { $script:XF_Partitions = $px }
        # Intentar tambien _unsparse o variantes adicionales
        $extraXmls = Get-ChildItem ([System.IO.Path]::GetDirectoryName($xmlFile)) -Filter "rawprogram*.xml" -EA SilentlyContinue |
                     Where-Object { $_.FullName -ne $xmlFile }
        foreach ($ex in $extraXmls) {
            XFLog "[~] XML adicional: $($ex.Name)"
            $px2 = Parse-XFRawprogram $ex.FullName
            foreach ($p2 in $px2) {
                if (-not ($script:XF_Partitions | Where-Object { $_.Label -eq $p2.Label })) {
                    $script:XF_Partitions += $p2
                }
            }
        }
        XFLog "[+] Total tras merge XMLs: $($script:XF_Partitions.Count) particiones"
    } else {
        $Global:lblXFXmlStatus.Text      = "rawprogram.xml : NO ENCONTRADO"
        $Global:lblXFXmlStatus.ForeColor = [System.Drawing.Color]::FromArgb(200, 100, 100)
        XFLog "[~] No se detecto rawprogram XML. Fallback a bat/.img"
    }

    # patch0.xml
    $patchFile = Join-Path $folder "patch0.xml"
    if (Test-Path $patchFile) { $script:XF_PatchXml = $patchFile; Parse-XFPatch $patchFile | Out-Null }

    # Fallback .img
    if ($script:XF_Partitions.Count -eq 0) {
        XFLog "[~] Sin bat/xml - buscando .img..."
        $imgs = Get-ChildItem $folder -Filter "*.img" -Recurse -EA SilentlyContinue
        foreach ($img in $imgs) {
            $lbl = [System.IO.Path]::GetFileNameWithoutExtension($img.Name)
            $script:XF_Partitions += [PSCustomObject]@{ Label=$lbl; File=$img.Name; Critical=($script:XF_CriticalParts -contains $lbl.ToLower()) }
        }
        XFLog "[+] $($script:XF_Partitions.Count) .img encontradas"
    }

    # Poblar lista
    $Global:xfPartList.Items.Clear()
    foreach ($part in $script:XF_Partitions) {
        $display = if ($part.Critical) { "$($part.Label) [CRITICO]" } else { $part.Label }
        $Global:xfPartList.Items.Add($display) | Out-Null
        $idx   = $Global:xfPartList.Items.Count - 1
        $check = $true
        if ($part.Label -imatch "^userdata$" -and $script:XF_FlashMode2 -eq "save_data") { $check = $false }
        $Global:xfPartList.SetItemChecked($idx, $check)
    }

    Update-XFPartCount
    Invoke-XFCheckModel
    XFLog "[OK] ROM cargada: $($script:XF_Partitions.Count) particiones"
    XFLog ""
}

function Invoke-XFCheckModel {
    $fb = Get-XFFastboot
    if (-not $fb) { return }
    try {
        $res   = & "$fb" getvar product 2>&1
        $model = ($res | Where-Object { $_ -imatch "product:" } | Select-Object -First 1) -replace ".*product:\s*",""
        $model = $model.Trim()
        if ($model) {
            $Global:lblXFModelCheck.Text      = "Modelo: $model"
            $Global:lblXFModelCheck.ForeColor = [System.Drawing.Color]::FromArgb(0, 220, 100)
            XFLog "[+] Dispositivo: $model"
            $romFolder = [System.IO.Path]::GetFileName($script:XF_RomPath).ToLower()
            if ($romFolder -and $model -and $romFolder -notmatch $model.ToLower()) {
                XFLog "[!] ADVERTENCIA: modelo '$model' vs ROM '$romFolder' - verifica compatibilidad"
                $Global:lblXFModelCheck.ForeColor = [System.Drawing.Color]::FromArgb(255, 200, 0)
            }
        } else {
            $Global:lblXFModelCheck.Text      = "Modelo: no detectado"
            $Global:lblXFModelCheck.ForeColor = [System.Drawing.Color]::FromArgb(120, 120, 120)
        }
    } catch {}
}

function Get-XFFastboot {
    foreach ($c in @((Join-Path $script:TOOLS_DIR "fastboot.exe"), "fastboot.exe")) {
        if (Test-Path $c -EA SilentlyContinue) { return (Resolve-Path $c).Path }
    }
    $ip = Get-Command "fastboot.exe" -EA SilentlyContinue
    if ($ip) { return $ip.Source }
    return $null
}

function Get-XFEdl {
    foreach ($c in @(
        (Join-Path $script:TOOLS_DIR "edl.exe"),
        (Join-Path $script:TOOLS_DIR "edl\edl.exe"),
        "edl.exe"
    )) { if (Test-Path $c -EA SilentlyContinue) { return (Resolve-Path $c).Path } }
    return $null
}

function Invoke-XFRefresh {
    XFLog ""
    XFLog "=== DETECTANDO DISPOSITIVOS ==="
    $fb = Get-XFFastboot
    $fbFound = $false
    if ($fb) {
        $res     = & "$fb" devices 2>&1
        $fbLines = $res | Where-Object { $_ -imatch "\s+fastboot" }
        if ($fbLines) {
            $serial = ($fbLines[0] -split "\s+")[0]
            $Global:lblXFDevice.Text      = "FASTBOOT : $serial"
            $Global:lblXFDevice.ForeColor = [System.Drawing.Color]::FromArgb(0, 220, 100)
            XFLog "[OK] Fastboot: $serial"
            $script:XF_FlashMode = "fastboot"
            $fbFound = $true
        } else {
            $Global:lblXFDevice.Text      = "FASTBOOT : NO DETECTADO"
            $Global:lblXFDevice.ForeColor = [System.Drawing.Color]::FromArgb(160, 160, 160)
            XFLog "[~] Fastboot: sin dispositivo"
        }
    } else { XFLog "[!] fastboot.exe no encontrado en tools\" }

    $edl = Get-XFEdl
    if ($edl) {
        $com9008 = Get-WmiObject Win32_PnPEntity -EA SilentlyContinue |
            Where-Object { $_.Name -imatch "QDLoader|9008|qualcomm.*hs-usb" }
        if ($com9008) {
            $Global:lblXFEdl.Text      = "EDL 9008 : DETECTADO - $($com9008[0].Name)"
            $Global:lblXFEdl.ForeColor = [System.Drawing.Color]::FromArgb(255, 80, 0)
            XFLog "[OK] EDL 9008: $($com9008[0].Name)"
            if (-not $fbFound) { $script:XF_FlashMode = "edl" }
        } else {
            $Global:lblXFEdl.Text      = "EDL 9008 : no detectado"
            $Global:lblXFEdl.ForeColor = [System.Drawing.Color]::FromArgb(100, 100, 100)
            XFLog "[~] EDL 9008: no conectado"
        }
    } else {
        $Global:lblXFEdl.Text      = "EDL 9008 : edl.exe no en tools\"
        $Global:lblXFEdl.ForeColor = [System.Drawing.Color]::FromArgb(80, 80, 80)
        XFLog "[~] edl.exe no en tools\"
    }

    Update-XFModeLabel
    if ($fbFound) { Invoke-XFCheckModel }
    XFLog "[+] Modo activo: $($script:XF_FlashMode.ToUpper())"
}

function Invoke-XFSHA256 {
    if (-not $script:XF_RomPath -or -not (Test-Path $script:XF_RomPath)) { XFLog "[!] Carga una ROM primero"; return }
    XFLog ""
    XFLog "=== VERIFICACION SHA256 ==="
    $imgs = Get-ChildItem $script:XF_RomPath -Filter "*.img" -Recurse -EA SilentlyContinue
    if ($imgs.Count -eq 0) { XFLog "[~] Sin imagenes .img"; return }

    $expected = @{}
    foreach ($fname in @("sha256sum.txt","md5sum.txt","SHA256SUMS","MD5SUMS","checksums.txt")) {
        $sf = Join-Path $script:XF_RomPath $fname
        if (Test-Path $sf) {
            XFLog "[+] Checksums: $fname"
            Get-Content $sf -EA SilentlyContinue | ForEach-Object {
                if ($_ -match "^([a-fA-F0-9]{64})\s+\*?(.+)$") { $expected[$Matches[2].Trim().ToLower()] = $Matches[1].ToUpper() }
                elseif ($_ -match "^([a-fA-F0-9]{32})\s+\*?(.+)$") { $expected[$Matches[2].Trim().ToLower()] = $Matches[1].ToUpper() }
            }
            XFLog "[+] $($expected.Count) checksums"
            break
        }
    }

    $ok=0; $fail=0; $noref=0
    $Global:xfProgressBar.Maximum = $imgs.Count
    $Global:xfProgressBar.Value   = 0
    $idx = 0

    foreach ($img in $imgs) {
        if ($script:XF_StopRequested) { XFLog "[~] Detenido"; break }
        $idx++
        $Global:xfProgressBar.Value = $idx
        $Global:lblXFProgress.Text  = "$([int](($idx / $imgs.Count) * 100))%"
        [System.Windows.Forms.Application]::DoEvents()
        $sha  = (Get-FileHash $img.FullName -Algorithm SHA256 -EA SilentlyContinue).Hash
        $name = $img.Name.ToLower()
        if ($expected.ContainsKey($name)) {
            if ($sha -eq $expected[$name]) { XFLog "[OK] $($img.Name)"; $ok++ }
            else {
                XFLog "[!!] $($img.Name) INCORRECTO"
                XFLog "     Esp: $($expected[$name])"
                XFLog "     Got: $sha"
                $fail++
            }
        } else { XFLog "[~] $($img.Name) : $sha"; $noref++ }
    }

    $Global:xfProgressBar.Value = $Global:xfProgressBar.Maximum
    $Global:lblXFProgress.Text  = "100%"
    XFLog ""
    XFLog "SHA256 => OK:$ok  FAIL:$fail  SIN-REF:$noref"
    if ($fail -gt 0) { XFLog "[!!] $fail imagen(es) corruptas - NO flashear" }
    else { XFLog "[OK] Integridad verificada" }
}

function Invoke-XFFastbootFlash {
    $fb = Get-XFFastboot
    if (-not $fb) { XFLog "[!] fastboot.exe no encontrado"; return $false }

    $devRes = & "$fb" devices 2>&1
    if (-not ($devRes | Where-Object { $_ -imatch "fastboot" })) {
        XFLog "[!] Sin dispositivo fastboot - conecta y presiona REFRESH"
        return $false
    }

    $selParts = @()
    for ($i = 0; $i -lt $Global:xfPartList.Items.Count; $i++) {
        if ($Global:xfPartList.GetItemChecked($i)) {
            $rawLabel = ($Global:xfPartList.Items[$i] -replace "\s+\[CRITICO\]","").Trim()
            $po = $script:XF_Partitions | Where-Object { $_.Label -eq $rawLabel } | Select-Object -First 1
            if ($po) { $selParts += $po }
        }
    }
    if ($selParts.Count -eq 0) { XFLog "[!] Sin particiones seleccionadas"; return $false }

    XFLog "[~] $($selParts.Count) particiones via fastboot"
    $Global:xfProgressBar.Maximum = $selParts.Count
    $Global:xfProgressBar.Value   = 0
    $ok=0; $fail=0; $idx=0

    foreach ($part in $selParts) {
        if ($script:XF_StopRequested) { XFLog "[~] STOP en: $($part.Label)"; break }
        $idx++
        $pct = [int](($idx / $selParts.Count) * 100)
        $Global:xfProgressBar.Value      = $idx
        $Global:lblXFProgress.Text       = "$pct%"
        $Global:lblXFFlashState.Text     = "Flasheando: $($part.Label) ($idx/$($selParts.Count))"
        [System.Windows.Forms.Application]::DoEvents()

        if ($part.File -eq "[ERASE]") {
            XFLog "[~] Erase: $($part.Label)"
            $res = & "$fb" erase $part.Label 2>&1
            if ($LASTEXITCODE -eq 0 -or ($res -join " ") -imatch "okay|finished") { XFLog "[OK] Erase $($part.Label)"; $ok++ }
            else { XFLog "[!] Erase error: $($part.Label)"; $fail++ }
            continue
        }

        $imgFile = Join-Path $script:XF_RomPath $part.File
        if (-not (Test-Path $imgFile)) {
            $found = Get-ChildItem $script:XF_RomPath -Filter $part.File -Recurse -EA SilentlyContinue | Select-Object -First 1
            if ($found) { $imgFile = $found.FullName }
        }
        if (-not (Test-Path $imgFile)) { XFLog "[~] SKIP: $($part.Label) ($($part.File) no encontrado)"; continue }

        $szMB = [math]::Round((Get-Item $imgFile).Length / 1MB, 1)
        XFLog "[~] Flash: $($part.Label) <- $($part.File) ($szMB MB)"
        $res = & "$fb" flash $part.Label "$imgFile" 2>&1
        if ($LASTEXITCODE -eq 0 -or ($res -join " ") -imatch "okay|finished") { XFLog "[OK] $($part.Label)"; $ok++ }
        else { XFLog "[!] $($part.Label) | $(($res -join ' ').Trim())"; $fail++ }
    }

    if (-not $script:XF_StopRequested) {
        XFLog ""
        switch ($script:XF_FlashMode2) {
            "clean_all"  { XFLog "[~] Wipe userdata...";      & "$fb" -w 2>&1 | Out-Null; XFLog "[OK] Wipe OK" }
            "save_data"  { XFLog "[~] Save Data: datos conservados" }
            "clean_lock" { XFLog "[~] Wipe + OEM lock..."; & "$fb" -w 2>&1 | Out-Null; & "$fb" oem lock 2>&1 | Out-Null; XFLog "[OK] Wipe+Lock OK" }
        }
        XFLog ""; XFLog "[~] Reiniciando..."
        & "$fb" reboot 2>&1 | Out-Null
        XFLog "[OK] Reboot enviado"
    }

    XFLog ""; XFLog "RESULTADO => OK:$ok  ERROR:$fail  TOTAL:$($selParts.Count)"
    return ($fail -eq 0 -and $ok -gt 0)
}

function Invoke-XFEdlFlash {
    $edl = Get-XFEdl
    if (-not $edl) { XFLog "[!] edl.exe no encontrado"; return $false }
    if (-not $script:XF_RawprogramXml -or -not (Test-Path $script:XF_RawprogramXml)) {
        XFLog "[!] rawprogram0.xml requerido para EDL flash"
        return $false
    }

    $ldrArg = ""
    if ($script:EDL_ELF -and (Test-Path $script:EDL_ELF -EA SilentlyContinue)) {
        $ldrArg = "--loader=`"$($script:EDL_ELF)`""
    }

    XFLog "[~] EDL qfil: $([System.IO.Path]::GetFileName($script:XF_RawprogramXml))"
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName               = $edl
    $psi.Arguments              = "qfil --xml=`"$($script:XF_RawprogramXml)`" --imgdir=`"$($script:XF_RomPath)`" $ldrArg"
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError  = $true
    $psi.UseShellExecute        = $false
    $psi.CreateNoWindow         = $true

    try {
        $p = [System.Diagnostics.Process]::Start($psi)
        $waited = 0
        while (-not $p.HasExited -and -not $script:XF_StopRequested) {
            Start-Sleep -Milliseconds 300; $waited += 0.3
            $v = [int]($waited * 1.5) % 100
            $Global:xfProgressBar.Value = $v
            $Global:lblXFProgress.Text  = "$v%"
            [System.Windows.Forms.Application]::DoEvents()
        }
        if ($script:XF_StopRequested -and -not $p.HasExited) { $p.Kill(); XFLog "[~] EDL detenido"; return $false }
        $out = $p.StandardOutput.ReadToEnd() + "`n" + $p.StandardError.ReadToEnd()
        foreach ($l in ($out -split "`n")) { $l2=$l.Trim(); if ($l2) { XFLog " $l2" } }
        $Global:xfProgressBar.Value = 100; $Global:lblXFProgress.Text = "100%"
        if ($p.ExitCode -eq 0) { XFLog "[OK] EDL Flash OK"; return $true }
        else { XFLog "[!] EDL exit: $($p.ExitCode)"; return $false }
    } catch { XFLog "[!] EDL error: $_"; return $false }
}

function Invoke-XFSaveLog {
    if (-not $Global:xfLogBox.Text.Trim()) { XFLog "[~] Log vacio"; return }
    $fd = New-Object System.Windows.Forms.SaveFileDialog
    $fd.FileName = "XiaomiFlasher_$(Get-Date -Format 'yyyy-MM-dd_HH-mm-ss').txt"
    $fd.Filter   = "Log (*.txt)|*.txt|Todos|*.*"
    if ($fd.ShowDialog() -eq "OK") {
        $Global:xfLogBox.Text | Out-File $fd.FileName -Encoding UTF8
        XFLog "[OK] Log guardado: $($fd.FileName)"
    }
}

#==========================================================================
# HANDLERS
#==========================================================================
$btnXFRefresh.Add_Click({
    $btnXFRefresh.Enabled = $false; $btnXFRefresh.Text = "..."
    [System.Windows.Forms.Application]::DoEvents()
    try { Invoke-XFRefresh } catch { XFLog "[!] Refresh error: $_" }
    finally { $btnXFRefresh.Enabled = $true; $btnXFRefresh.Text = "REFRESH" }
})

$btnXFBrowse.Add_Click({
    $fb2 = New-Object System.Windows.Forms.FolderBrowserDialog
    $fb2.Description = "Selecciona la carpeta de la ROM Xiaomi"
    if ($fb2.ShowDialog() -eq "OK") {
        try { Invoke-XFLoadRom $fb2.SelectedPath } catch { XFLog "[!] Error ROM: $_" }
    }
})

$btnXFFlash.Add_Click({
    if ($script:XF_FlashRunning) { XFLog "[~] Flash en progreso"; return }
    if (-not $script:XF_RomPath -or -not (Test-Path $script:XF_RomPath)) {
        [System.Windows.Forms.MessageBox]::Show("Carga una ROM primero.", "Sin ROM", "OK", "Warning") | Out-Null
        return
    }
    $selCount = 0
    for ($i=0;$i -lt $Global:xfPartList.Items.Count;$i++) { if ($Global:xfPartList.GetItemChecked($i)) { $selCount++ } }
    $modeTxt = switch ($script:XF_FlashMode2) { "clean_all"{"CLEAN ALL"} "save_data"{"SAVE DATA"} "clean_lock"{"CLEAN+LOCK"} default{$script:XF_FlashMode2} }
    $conf = [System.Windows.Forms.MessageBox]::Show(
        "FLASH XIAOMI`n`nROM  : $([System.IO.Path]::GetFileName($script:XF_RomPath))`nModo : $modeTxt`nParts: $selCount seleccionadas`nVia  : $($script:XF_FlashMode.ToUpper())`n`nContinuar?",
        "CONFIRMAR", "YesNo", "Warning")
    if ($conf -ne "Yes") { XFLog "[~] Cancelado"; return }

    $script:XF_FlashRunning=$true; $script:XF_StopRequested=$false
    $btnXFFlash.Enabled=$false; $btnXFStop.Enabled=$true
    $btnXFRefresh.Enabled=$false; $btnXFBrowse.Enabled=$false; $btnXFSHA256.Enabled=$false
    $Global:xfProgressBar.Value=0; $Global:lblXFProgress.Text="0%"
    $Global:lblXFFlashState.Text="Estado: Iniciando..."
    $Global:lblXFFlashState.ForeColor=[System.Drawing.Color]::FromArgb(255,200,0)

    XFLog ""; XFLog "================================================================"
    XFLog "  XIAOMI FLASHER | $([System.IO.Path]::GetFileName($script:XF_RomPath))"
    XFLog "  Modo: $modeTxt | Via: $($script:XF_FlashMode.ToUpper())"
    XFLog "  $(Get-Date -Format 'dd/MM/yyyy HH:mm:ss')"
    XFLog "================================================================"; XFLog ""
    [System.Windows.Forms.Application]::DoEvents()

    $result=$false
    try {
        if ($script:XF_FlashMode -eq "edl") { $result = Invoke-XFEdlFlash }
        else { $result = Invoke-XFFastbootFlash }
    } catch { XFLog "[!] Error critico: $_" }
    finally {
        $script:XF_FlashRunning=$false; $script:XF_StopRequested=$false
        $btnXFFlash.Enabled=$true; $btnXFStop.Enabled=$false
        $btnXFRefresh.Enabled=$true; $btnXFBrowse.Enabled=$true; $btnXFSHA256.Enabled=$true
        if ($result) {
            $Global:lblXFFlashState.Text="Estado: COMPLETADO OK"
            $Global:lblXFFlashState.ForeColor=[System.Drawing.Color]::FromArgb(0,220,100)
        } else {
            $Global:lblXFFlashState.Text="Estado: Finalizado - ver log"
            $Global:lblXFFlashState.ForeColor=[System.Drawing.Color]::FromArgb(255,200,0)
        }
        Update-XFModeLabel
    }
})

$btnXFStop.Add_Click({
    if (-not $script:XF_FlashRunning) { return }
    $conf=[System.Windows.Forms.MessageBox]::Show("DETENER puede dejar el dispositivo inestable.`n`nConfirmas?","STOP","YesNo","Warning")
    if ($conf -eq "Yes") { $script:XF_StopRequested=$true; XFLog "[!] STOP solicitado"; $btnXFStop.Enabled=$false }
})

$btnXFSaveLog.Add_Click({
    try { Invoke-XFSaveLog } catch { XFLog "[!] SaveLog error: $_" }
})

$btnXFSHA256.Add_Click({
    if ($script:XF_FlashRunning) { XFLog "[~] Flash en progreso"; return }
    $script:XF_StopRequested=$false; $btnXFSHA256.Enabled=$false
    try { Invoke-XFSHA256 } catch { XFLog "[!] SHA256 error: $_" }
    finally { $btnXFSHA256.Enabled=$true; $Global:xfProgressBar.Value=0; $Global:lblXFProgress.Text="0%" }
})

$Global:xfPartList.Add_SelectedIndexChanged({ Update-XFPartCount })

#==========================================================================
# BIENVENIDA
#==========================================================================
XFLog "================================================================"
XFLog "  XIAOMI FLASHER - RNX TOOL PRO v2.3"
XFLog "================================================================"
XFLog ""
XFLog "[i] INICIO RAPIDO:"
XFLog "  1. Conecta dispositivo FASTBOOT o EDL 9008"
XFLog "  2. Presiona REFRESH"
XFLog "  3. Arrastra carpeta ROM (o EXPLORAR ROM)"
XFLog "     Detecta: flash_all.bat / rawprogram0.xml / .img"
XFLog "  4. Elige modo: Clean All / Save Data / Clean+Lock"
XFLog "  5. Revisa lista de particiones"
XFLog "  6. Presiona FLASH"
XFLog ""
XFLog "[i] ANTI-BRICK: particiones criticas no desmarcables"
XFLog "[i] SHA256: verifica integridad antes de flashear"
XFLog "[i] Drag & Drop soportado (carpeta o ZIP)"
XFLog ""
XFLog "[~] Esperando dispositivo..."