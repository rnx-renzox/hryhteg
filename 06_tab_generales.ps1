#==========================================================================
# 06_tab_generales.ps1 - TAB UTILIDADES GENERALES  v7.0  [+G4 PC TOOLS]
#   G0  UTILIDADES GENERALES   - 2 btn (BLOQUEAR OTA, REMOVER ADWARE)
#   G1  INFORMACION Y REINICIO - 2 btn (LEER INFO, REINICIAR)
#   G2  MANEJO DE APPS         - 4 btn (INSTALAR APK, DESINSTALAR APK,
#                                        ADMIN APPS, EXTRAER APPS)
#   G3  PATCHERS               - 2 btn (OEMINFO MDM HONOR, MISC MOTOROLA)
#       Eliminados: EFS SAMSUNG SIM 2, FLASH PARTICION IMG
#==========================================================================

$tabGen=New-Object Windows.Forms.TabPage; $tabGen.Text="UTILIDADES GENERALES"
$tabGen.BackColor=[System.Drawing.Color]::FromArgb(30,30,30); $tabs.TabPages.Add($tabGen)

# ---- Metricas ----
$GX_PAD=6; $GX_LOGX=436; $GX_GW=422; $GX_LOGW=$GX_GW
$GX_BTW=195; $GX_BTH=56; $GX_PPX=14; $GX_PPY=20; $GX_GGX=8; $GX_GGY=8; $GX_GGAP=8

$GX_GH0 = $GX_PPY + 1*($GX_BTH+$GX_GGY) - $GX_GGY + 14   # 1 fila  2 btn
$GX_GH1 = $GX_PPY + 1*($GX_BTH+$GX_GGY) - $GX_GGY + 14   # 1 fila  2 btn
$GX_GH2 = $GX_PPY + 2*($GX_BTH+$GX_GGY) - $GX_GGY + 14   # 2 filas 4 btn
$GX_GH3 = $GX_PPY + 1*($GX_BTH+$GX_GGY) - $GX_GGY + 14   # 1 fila  2 btn
$GX_GH4 = $GX_PPY + 1*($GX_BTH+$GX_GGY) - $GX_GGY + 14   # 1 fila  2 btn  <- G4 PC TOOLS

$GX_Y0=6
$GX_Y1=$GX_Y0+$GX_GH0+$GX_GGAP
$GX_Y2=$GX_Y1+$GX_GH1+$GX_GGAP
$GX_Y3=$GX_Y2+$GX_GH2+$GX_GGAP
$GX_Y4=$GX_Y3+$GX_GH3+$GX_GGAP

$grpG0=New-GBox $tabGen "UTILIDADES GENERALES"   $GX_PAD $GX_Y1 $GX_GW $GX_GH0 "Cyan"
$grpG1=New-GBox $tabGen "INFORMACION Y REINICIO" $GX_PAD $GX_Y0 $GX_GW $GX_GH1 "Cyan"
$grpG2=New-GBox $tabGen "MANEJO DE APPS"         $GX_PAD $GX_Y2 $GX_GW $GX_GH2 "Lime"
$grpG3=New-GBox $tabGen "PATCHERS"               $GX_PAD $GX_Y3 $GX_GW $GX_GH3 "Orange"
$grpG4=New-GBox $tabGen "PC TOOLS"               $GX_PAD $GX_Y4 $GX_GW $GX_GH4 "Magenta"

$GL0=@("BLOQUEAR OTA","REMOVER ADWARE")
$GL1=@("LEER INFO","REINICIAR")
$GL2=@("INSTALAR APK","DESINSTALAR APK","ADMIN APPS","EXTRAER APPS")
$GL3=@("OEMINFO MDM HONOR","MISC MOTOROLA")
$GL4=@("DUPLICAR PANTALLA","CMD PRO")

$btnsG0=Place-Grid $grpG0 $GL0 "Cyan"   2 $GX_BTW $GX_BTH $GX_PPX $GX_PPY $GX_GGX $GX_GGY
$btnsG1=Place-Grid $grpG1 $GL1 "Cyan"   2 $GX_BTW $GX_BTH $GX_PPX $GX_PPY $GX_GGX $GX_GGY
$btnsG2=Place-Grid $grpG2 $GL2 "Lime"   2 $GX_BTW $GX_BTH $GX_PPX $GX_PPY $GX_GGX $GX_GGY
$btnsG3=Place-Grid $grpG3 $GL3 "Orange" 2 $GX_BTW $GX_BTH $GX_PPX $GX_PPY $GX_GGX $GX_GGY
$btnsG4=Place-Grid $grpG4 $GL4 "Magenta" 2 $GX_BTW $GX_BTH $GX_PPX $GX_PPY $GX_GGX $GX_GGY

$btnsG0[0].ForeColor=[System.Drawing.Color]::FromArgb(0,220,180);  $btnsG0[0].FlatAppearance.BorderColor=[System.Drawing.Color]::FromArgb(0,220,180);  $btnsG0[0].Font=New-Object System.Drawing.Font("Segoe UI",7.5,[System.Drawing.FontStyle]::Bold)
$btnsG0[1].ForeColor=[System.Drawing.Color]::FromArgb(255,100,0);  $btnsG0[1].FlatAppearance.BorderColor=[System.Drawing.Color]::FromArgb(255,100,0);  $btnsG0[1].Font=New-Object System.Drawing.Font("Segoe UI",7.5,[System.Drawing.FontStyle]::Bold)
$btnsG1[0].ForeColor=[System.Drawing.Color]::FromArgb(0,220,255);  $btnsG1[0].FlatAppearance.BorderColor=[System.Drawing.Color]::FromArgb(0,220,255);  $btnsG1[0].Font=New-Object System.Drawing.Font("Segoe UI",8,[System.Drawing.FontStyle]::Bold)
$btnsG1[1].ForeColor=[System.Drawing.Color]::FromArgb(100,200,255);$btnsG1[1].FlatAppearance.BorderColor=[System.Drawing.Color]::FromArgb(100,200,255);$btnsG1[1].Font=New-Object System.Drawing.Font("Segoe UI",8,[System.Drawing.FontStyle]::Bold)
$btnsG2[0].ForeColor=[System.Drawing.Color]::FromArgb(80,255,120); $btnsG2[0].FlatAppearance.BorderColor=[System.Drawing.Color]::FromArgb(80,255,120); $btnsG2[0].Font=New-Object System.Drawing.Font("Segoe UI",7.5,[System.Drawing.FontStyle]::Bold)
$btnsG2[1].ForeColor=[System.Drawing.Color]::FromArgb(255,120,80); $btnsG2[1].FlatAppearance.BorderColor=[System.Drawing.Color]::FromArgb(255,120,80); $btnsG2[1].Font=New-Object System.Drawing.Font("Segoe UI",7.5,[System.Drawing.FontStyle]::Bold)
$btnsG2[2].ForeColor=[System.Drawing.Color]::FromArgb(180,255,100);$btnsG2[2].FlatAppearance.BorderColor=[System.Drawing.Color]::FromArgb(180,255,100);$btnsG2[2].Font=New-Object System.Drawing.Font("Segoe UI",7.5,[System.Drawing.FontStyle]::Bold)
$btnsG2[3].ForeColor=[System.Drawing.Color]::FromArgb(255,220,60); $btnsG2[3].FlatAppearance.BorderColor=[System.Drawing.Color]::FromArgb(255,220,60); $btnsG2[3].Font=New-Object System.Drawing.Font("Segoe UI",7.5,[System.Drawing.FontStyle]::Bold)
$btnsG3[0].ForeColor=[System.Drawing.Color]::FromArgb(255,160,40); $btnsG3[0].FlatAppearance.BorderColor=[System.Drawing.Color]::FromArgb(255,160,40); $btnsG3[0].Font=New-Object System.Drawing.Font("Segoe UI",7.5,[System.Drawing.FontStyle]::Bold)
$btnsG3[1].ForeColor=[System.Drawing.Color]::FromArgb(255,200,80); $btnsG3[1].FlatAppearance.BorderColor=[System.Drawing.Color]::FromArgb(255,200,80); $btnsG3[1].Font=New-Object System.Drawing.Font("Segoe UI",7.5,[System.Drawing.FontStyle]::Bold)
$btnsG4[0].ForeColor=[System.Drawing.Color]::FromArgb(220,60,255); $btnsG4[0].FlatAppearance.BorderColor=[System.Drawing.Color]::FromArgb(220,60,255); $btnsG4[0].Font=New-Object System.Drawing.Font("Segoe UI",7,[System.Drawing.FontStyle]::Bold)
$btnsG4[1].ForeColor=[System.Drawing.Color]::FromArgb(255,80,200); $btnsG4[1].FlatAppearance.BorderColor=[System.Drawing.Color]::FromArgb(255,80,200); $btnsG4[1].Font=New-Object System.Drawing.Font("Segoe UI",7,[System.Drawing.FontStyle]::Bold)

$btnEditOem  = $btnsG3[0]
$btnRepairNV = $btnsG3[1]

# ============================================================
# STOP + Log
# ============================================================
$GX_LOGY=6; $GX_LOGH=616; $genStopH=26; $genStopGap=4

$btnGenStop           = New-Object Windows.Forms.Button
$btnGenStop.Text      = "STOP"
$btnGenStop.Location  = New-Object System.Drawing.Point($GX_LOGX,$GX_LOGY)
$btnGenStop.Size      = New-Object System.Drawing.Size($GX_LOGW,$genStopH)
$btnGenStop.FlatStyle = "Flat"
$btnGenStop.ForeColor = [System.Drawing.Color]::White
$btnGenStop.BackColor = [System.Drawing.Color]::FromArgb(55,25,25)
$btnGenStop.FlatAppearance.BorderColor = [System.Drawing.Color]::White
$btnGenStop.Font      = New-Object System.Drawing.Font("Segoe UI",9.5,[System.Drawing.FontStyle]::Bold)
$btnGenStop.Enabled   = $false
$tabGen.Controls.Add($btnGenStop)
$Global:btnGenStop = $btnGenStop

$btnGenStop.Add_Click({
    try {
        if     ($script:GEN_ACTIVE_PATCHER -eq [OemPatcher])      { [OemPatcher]::Cancel      = $true; GenLog "[!] STOP -> OemPatcher" }
        elseif ($script:GEN_ACTIVE_PATCHER -eq [MiscMotoPatcher]) { [MiscMotoPatcher]::Cancel = $true; GenLog "[!] STOP -> MiscMotoPatcher" }
        else   { GenLog "[~] STOP: ningun patcher activo" }
    } catch { GenLog "[!] Error STOP: $_" }
    $btnGenStop.Enabled = $false
})

$genLogRealY = $GX_LOGY + $genStopH + $genStopGap
$genLogRealH = $GX_LOGH - $genStopH - $genStopGap

$Global:logGen           = New-Object Windows.Forms.TextBox
$Global:logGen.Multiline = $true
$Global:logGen.Location  = New-Object System.Drawing.Point($GX_LOGX,$genLogRealY)
$Global:logGen.Size      = New-Object System.Drawing.Size($GX_LOGW,$genLogRealH)
$Global:logGen.BackColor = "Black"; $Global:logGen.ForeColor = "White"
$Global:logGen.BorderStyle="FixedSingle"; $Global:logGen.ScrollBars="Vertical"
$Global:logGen.Font      = New-Object System.Drawing.Font("Consolas",9)
$tabGen.Controls.Add($Global:logGen)

$ctxGen      = New-Object System.Windows.Forms.ContextMenuStrip
$mnuClearGen = $ctxGen.Items.Add("Limpiar Log")
$mnuClearGen.Font     = New-Object System.Drawing.Font("Segoe UI",9,[System.Drawing.FontStyle]::Bold)
$mnuClearGen.ForeColor= [System.Drawing.Color]::OrangeRed
$mnuClearGen.Add_Click({ $Global:logGen.Clear() })
$Global:logGen.ContextMenuStrip = $ctxGen

function GenLog($msg) {
    if (-not $Global:logGen) { return }
    $Global:logGen.AppendText("$msg`r`n")
    $Global:logGen.SelectionStart = $Global:logGen.TextLength
    $Global:logGen.ScrollToCaret()
    [System.Windows.Forms.Application]::DoEvents()
}

function GenDrain($type) {
    $msg = ""
    while ($type::Q.TryDequeue([ref]$msg)) {
        foreach ($line in ($msg -split "`r`n|`n")) {
            if ($line -ne "") { GenLog $line }
        }
    }
}

function GenPatcherDone($btn, $label) {
    $script:GEN_ACTIVE_PATCHER = $null
    $Global:btnGenStop.Enabled  = $false
    $btn.Enabled = $true; $btn.Text = $label
}

$script:GEN_ACTIVE_PATCHER = $null
$script:RNX_TALLER = Join-Path $script:SCRIPT_ROOT "RNXTaller"

#==========================================================================
# G0 - UTILIDADES GENERALES
#==========================================================================
$btnsG0[0].Add_Click({
    # ============================================================
    # BLOQUEAR OTA - version estable sin contaminacion de scope
    # ============================================================
    $btn = $btnsG0[0]
    $btn.Enabled = $false
    $btn.Text    = "BLOQUEANDO OTA..."
    [System.Windows.Forms.Application]::DoEvents()

    $Global:logGen.Clear()
    GenLog "=============================================="
    GenLog "   OTA BLOCKER  -  RNX TOOL PRO"
    GenLog "   $(Get-Date -Format 'dd/MM/yyyy  HH:mm:ss')"
    GenLog "=============================================="
    GenLog ""

    # Helper de log con timestamp (scriptblock, NO function - no contamina scope global)
    $otaLog = { param($m); GenLog ("[{0}] {1}" -f (Get-Date -Format "HH:mm:ss"), $m) }

    # Helper de bloqueo (scriptblock inline)
    # IMPORTANTE: para Xiaomi/HyperOS NUNCA se usa pm uninstall --user 0
    # porque puede dejar el sistema sin servicios criticos y entrar en bootloop.
    # Solo se usa pm disable-user (reversible) + pm clear (limpia cache).
    # pm suspend solo se aplica a Samsung como fallback adicional.
    $otaBlock = {
        param($pkg, $agr)
        try {
            # Intento 1: disable-user (reversible, seguro en todos los sistemas)
            $r1 = (& adb shell pm disable-user --user 0 $pkg 2>&1) -join ""
            if ($r1 -imatch "disabled|success") {
                # Limpiar cache del paquete deshabilitado
                try { & adb shell pm clear $pkg 2>$null | Out-Null } catch {}
                return "disabled"
            }
            # Intento 2: solo para Samsung (NO Xiaomi/HyperOS) - pm suspend como fallback
            # Para Xiaomi NO se hace pm uninstall porque puede romper el sistema
            if ($agr -eq "samsung_only") {
                $r3 = (& adb shell cmd package suspend $pkg 2>&1) -join ""
                if ($r3 -imatch "suspend|success|done") { return "disabled" }
            }
        } catch {}
        return "failed"
    }

    # -- Listas OTA por marca ------------------------------------------
    $OTA_UNIVERSAL = @(
        "com.android.updater","com.android.ota",
        "com.google.android.modulemetadata","com.google.android.configupdater",
        "com.google.android.gms.update","com.google.android.update"
    )
    $OTA_SAMSUNG = @(
        "com.wssyncmldm","com.sec.android.soagent","com.samsung.sdm",
        "com.samsung.sdm.sdmviewer","com.ws.dm","com.samsung.android.fota",
        "com.samsung.android.fotaclient","com.samsung.android.mdm",
        "com.sec.android.preloadinstaller","com.samsung.android.sm.policy",
        "com.sec.android.systemupdate","com.samsung.android.sdm.policy"
    )
    $OTA_XIAOMI = @(
        "com.android.updater","com.miui.updater","com.miui.fota",
        "com.xiaomi.mipush.sdk","com.miui.systemAdSolution","com.miui.cloudservice",
        "com.miui.analytics","com.xiaomi.xmsf","com.xiaomi.discover","com.miui.msa.global"
    )
    $OTA_OPPO    = @("com.coloros.sau","com.oplus.ota","com.oppo.ota","com.coloros.ota","com.realme.ota","com.coloros.packageinstaller")
    $OTA_MOTOROLA= @("com.motorola.ccc.ota","com.motorola.android.fota","com.motorola.MotoDMClient","com.motorola.targetnotif")
    $OTA_HUAWEI  = @("com.huawei.android.hwouc","com.huawei.android.hwota","com.hihonor.ouc","com.huawei.iconnect")
    $OTA_VIVO    = @("com.vivo.updater","com.vivo.daemonService","com.bbk.updater","com.vivo.pushclient")
    $OTA_ASUS    = @("com.asus.dm","com.asus.fota","com.asus.systemupdate")
    $OTA_SONY    = @("com.sonymobile.updatecenter","com.sonymobile.updater")
    $OTA_ONEPLUS = @("com.oneplus.ota","net.oneplus.odm")

    # -- ETAPA 0: Verificar ADB ----------------------------------------
    & $otaLog "[0/7] Verificando ADB..."
    $adbOK = $false
    try { $adbOK = ((& adb devices 2>$null) -join "" -match "`tdevice") } catch {}
    if (-not $adbOK) {
        & $otaLog "[!] Sin ADB. Conecta el equipo con USB Debugging activado."
        $btn.Enabled = $true; $btn.Text = "BLOQUEAR OTA"; return
    }

    $serial  = ""; $model = ""; $android = ""; $sdkRaw = ""; $oneui = ""; $hyperos = ""
    try { $serial  = (& adb get-serialno 2>$null).Trim() } catch {}
    try { $model   = (& adb shell getprop ro.product.model         2>$null).Trim() } catch {}
    try { $android = (& adb shell getprop ro.build.version.release 2>$null).Trim() } catch {}
    try { $sdkRaw  = (& adb shell getprop ro.build.version.sdk     2>$null).Trim() } catch {}
    try { $oneui   = (& adb shell getprop ro.build.version.oneui   2>$null).Trim() } catch {}
    try { $hyperos = (& adb shell getprop ro.mi.os.version.name    2>$null).Trim() } catch {}

    # Cast seguro del SDK
    $sdk = 0
    if ($sdkRaw -match "^\d+$") { $sdk = [int]$sdkRaw }

    & $otaLog "[+] Modelo: $model  |  Android: $android  (SDK $sdk)"
    if ($oneui)   { & $otaLog "[+] One UI  : $oneui" }
    if ($hyperos) { & $otaLog "[+] HyperOS : $hyperos" }
    GenLog ""

    # -- ETAPA 1: Snapshot ---------------------------------------------
    GenLog "----------------------------------------------"
    & $otaLog "[1/7] Capturando lista de paquetes..."
    $allPkgs = @()
    try { $allPkgs = (& adb shell pm list packages 2>$null) -replace "package:","" } catch {}
    $allPkgs = $allPkgs | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne "" }

    $disabledBefore = 0
    try {
        $disabledBefore = ((& adb shell pm list packages -d 2>$null) -replace "package:","" |
                           ForEach-Object { $_.Trim() } | Where-Object { $_ -ne "" }).Count
    } catch {}
    & $otaLog "[+] Paquetes: $($allPkgs.Count)  |  Ya deshabilitados: $disabledBefore"
    GenLog ""

    # -- ETAPA 2: Detectar fabricante y modo ---------------------------
    GenLog "----------------------------------------------"
    & $otaLog "[2/7] Detectando fabricante..."
    $mfrRaw = ""; $brand = ""
    try { $mfrRaw = (& adb shell getprop ro.product.manufacturer 2>$null).Trim().ToLower() } catch {}
    try { $brand  = (& adb shell getprop ro.product.brand        2>$null).Trim().ToLower() } catch {}

    $useAgressive = $false
    $OTA_BRAND    = @()
    $brandLabel   = "Desconocido"

    if ($mfrRaw -match "samsung") {
        $OTA_BRAND = $OTA_SAMSUNG
        $isOneUI78 = ($oneui -match "^[78]" -or $sdk -ge 35)
        if ($isOneUI78) {
            $brandLabel = "Samsung One UI 7/8 (Android 15/16)"
            & $otaLog "[!] One UI 7/8 / Android 15+ -> bloqueo SDM activado"
        } else { $brandLabel = "Samsung" }
    } elseif ($mfrRaw -match "xiaomi|redmi|poco") {
        $OTA_BRAND    = $OTA_XIAOMI
        $useAgressive = $true
        $hyperVer = ""
        try { $hyperVer = (& adb shell getprop ro.mi.os.version.incremental 2>$null).Trim() } catch {}
        if ($hyperos -imatch "HyperOS" -and $hyperVer -match "^2") {
            $brandLabel = "Xiaomi HyperOS 2 - modo agresivo"
            & $otaLog "[!] HyperOS 2 -> disable + uninstall fallback"
        } elseif ($hyperos -imatch "HyperOS") {
            $brandLabel = "Xiaomi HyperOS 1 - modo agresivo"
        } else { $brandLabel = "Xiaomi/MIUI - modo agresivo" }
    } elseif ($mfrRaw -match "oppo|realme")  { $OTA_BRAND = $OTA_OPPO;     $brandLabel = "OPPO/ColorOS" }
    elseif ($mfrRaw -match "motorola")        { $OTA_BRAND = $OTA_MOTOROLA; $brandLabel = "Motorola" }
    elseif ($mfrRaw -match "huawei|honor")    { $OTA_BRAND = $OTA_HUAWEI;   $brandLabel = "Huawei/Honor" }
    elseif ($mfrRaw -match "vivo")            { $OTA_BRAND = $OTA_VIVO;     $brandLabel = "Vivo/BBK" }
    elseif ($mfrRaw -match "asus")            { $OTA_BRAND = $OTA_ASUS;     $brandLabel = "ASUS" }
    elseif ($mfrRaw -match "sony")            { $OTA_BRAND = $OTA_SONY;     $brandLabel = "Sony" }
    elseif ($mfrRaw -match "oneplus")         { $OTA_BRAND = $OTA_ONEPLUS;  $brandLabel = "OnePlus" }

    if ($brandLabel -eq "Desconocido") {
        if ($brand -match "samsung")               { $OTA_BRAND = $OTA_SAMSUNG; $brandLabel = "Samsung (brand)" }
        elseif ($brand -match "xiaomi|redmi|poco") { $OTA_BRAND = $OTA_XIAOMI;  $useAgressive = $true; $brandLabel = "Xiaomi (brand)" }
    }

    & $otaLog "[+] Fabricante : $mfrRaw  |  Lista: $brandLabel"
    & $otaLog "[+] Modo agresivo: $(if($useAgressive){'SI'}else{'NO'})"

    # Combinar listas sin duplicados - HashSet para O(1) lookup
    $OTA_TARGET = [System.Collections.Generic.List[string]]::new()
    $seen = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
    foreach ($p in ($OTA_UNIVERSAL + $OTA_BRAND)) {
        $p = $p.Trim()
        if ($p -and $seen.Add($p)) { $OTA_TARGET.Add($p) }
    }
    & $otaLog "[+] Total a evaluar: $($OTA_TARGET.Count)"
    GenLog ""

    # -- ETAPA 3: Bloquear paquetes ------------------------------------
    GenLog "----------------------------------------------"
    & $otaLog "[3/7] Bloqueando paquetes OTA..."
    GenLog ""

    $cntFound=0; $cntDisabled=0; $cntUninstalled=0; $cntSkipped=0; $cntNotFound=0; $cntFailed=0

    # HashSet para lookups O(1) - inmune a \r\n residuales de ADB
    $disabledSet = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
    try {
        (& adb shell pm list packages -d 2>$null) -replace "package:","" |
        ForEach-Object { $t = $_.Trim(); if ($t) { $disabledSet.Add($t) | Out-Null } }
    } catch {}

    $allPkgsSet = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
    foreach ($p in $allPkgs) { $allPkgsSet.Add($p) | Out-Null }

    foreach ($pkg in $OTA_TARGET) {
        if (-not $allPkgsSet.Contains($pkg)) {
            & $otaLog "  [--] No encontrado  : $pkg"
            $cntNotFound++; continue
        }
        $cntFound++
        if ($disabledSet.Contains($pkg)) {
            & $otaLog "  [>>] Ya deshabilitado: $pkg"
            $cntSkipped++; continue
        }
        $result = & $otaBlock $pkg "no"
        # Para Samsung: permitir suspend como fallback adicional (no uninstall)
        if ($result -eq "failed" -and ($mfrRaw -match "samsung" -or $brand -match "samsung")) {
            $result = & $otaBlock $pkg "samsung_only"
        }
        switch ($result) {
            "disabled"    { & $otaLog "  [OK] Deshabilitado  : $pkg"; $cntDisabled++ }
            "uninstalled" { & $otaLog "  [OK] Desinstalado   : $pkg  (fallback)"; $cntUninstalled++ }
            "failed"      {
                & $otaLog "  [!!] Fallo          : $pkg"
                $cntFailed++
            }
        }
        [System.Windows.Forms.Application]::DoEvents()
    }
    GenLog ""

    # -- ETAPA 4: Escaneo dinamico -------------------------------------
    GenLog "----------------------------------------------"
    & $otaLog "[4/7] Escaneo dinamico..."
    $dynPattern = "\.ota\.|\.fota\.|\.fotaclient|\.updater$|\.update$|systemupdate|fotaagent|wssync|soagent|\.sdm\.|sdmviewer"
    $dynFound = 0
    foreach ($p in $allPkgs) {
        if (-not $p) { continue }
        if ($p -imatch $dynPattern -and $seen.Add($p)) {
            & $otaLog "  [~~] Detectado dinamico: $p"
            $dynFound++
            if ($disabledSet.Contains($p)) {
                & $otaLog "  [>>] Ya deshabilitado : $p"; $cntSkipped++
            } else {
                $r2 = & $otaBlock $p "no"
                switch ($r2) {
                    "disabled"    { & $otaLog "  [OK] Deshabilitado    : $p"; $cntDisabled++ }
                    "uninstalled" { & $otaLog "  [OK] Desinstalado     : $p"; $cntUninstalled++ }
                    "failed"      { & $otaLog "  [!!] Fallo            : $p"; $cntFailed++ }
                }
            }
            [System.Windows.Forms.Application]::DoEvents()
        }
    }
    if ($dynFound -eq 0) { & $otaLog "[+] Sin paquetes OTA adicionales detectados." }
    GenLog ""

    # -- ETAPA 5: Settings globales ------------------------------------
    GenLog "----------------------------------------------"
    & $otaLog "[5/7] Aplicando settings globales..."
    foreach ($pair in @(
        @("ota_disable_automatic_update","1"), @("auto_update_system","0"),
        @("auto_update_time","0"),             @("auto_update_wifi_only","0"),
        @("package_verifier_enable","0"),      @("verifier_verify_adb_installs","0")
    )) {
        try {
            $r = (& adb shell settings put global $pair[0] $pair[1] 2>&1) -join ""
            if (-not $r) { & $otaLog "  [OK] $($pair[0]) = $($pair[1])" }
            else          { & $otaLog "  [~]  $($pair[0]) -> $r" }
        } catch {}
        [System.Windows.Forms.Application]::DoEvents()
    }

    # Refuerzo Samsung One UI 7/8
    if ($sdk -ge 35 -and ($mfrRaw -match "samsung" -or $brand -match "samsung")) {
        & $otaLog ""; & $otaLog "[~] Refuerzo Samsung One UI 7/8 -- limpiando cache SDM..."
        foreach ($cmd in @("pm clear com.wssyncmldm","pm clear com.sec.android.soagent",
                           "pm clear com.samsung.sdm","pm clear com.sec.android.systemupdate")) {
            try {
                $rc = (& adb shell $cmd 2>&1) -join ""
                & $otaLog "  $(if($rc -imatch 'Success'){'[OK]'}else{'[~]'}) $($cmd -replace 'pm clear ','')"
            } catch {}
            [System.Windows.Forms.Application]::DoEvents()
        }
    }

    # Refuerzo HyperOS - SOLO pm clear (seguro, no afecta servicios del sistema)
    # Se elimino cmd package suspend porque puede dejar el equipo en bootloop
    # en HyperOS 1 y 2 cuando afecta servicios del sistema criticos.
    if ($useAgressive) {
        & $otaLog ""; & $otaLog "[~] Refuerzo HyperOS -- limpiando cache OTA (pm clear)..."
        foreach ($pkg in @("com.android.updater","com.miui.updater","com.miui.fota")) {
            if ($allPkgsSet.Contains($pkg)) {
                try { & adb shell pm clear $pkg 2>$null | Out-Null } catch {}
                & $otaLog "  [OK] cache limpiado: $pkg"
            }
            [System.Windows.Forms.Application]::DoEvents()
        }
    }
    GenLog ""

    # -- ETAPA 6: Verificacion post-bloqueo ----------------------------
    GenLog "----------------------------------------------"
    & $otaLog "[6/7] Verificacion post-bloqueo..."
    $disabledNowSet = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
    try {
        (& adb shell pm list packages -d 2>$null) -replace "package:","" |
        ForEach-Object { $t = $_.Trim(); if ($t) { $disabledNowSet.Add($t) | Out-Null } }
    } catch {}
    $allNowSet = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
    try {
        (& adb shell pm list packages 2>$null) -replace "package:","" |
        ForEach-Object { $t = $_.Trim(); if ($t) { $allNowSet.Add($t) | Out-Null } }
    } catch {}
    $cntVerified=0; $cntStillActive=0
    foreach ($pkg in $OTA_TARGET) {
        if (-not $allPkgsSet.Contains($pkg)) { continue }
        if     ($disabledNowSet.Contains($pkg))  { $cntVerified++ }
        elseif (-not $allNowSet.Contains($pkg))  { $cntVerified++ }
        else { & $otaLog "  [!!] Activo aun: $pkg"; $cntStillActive++ }
    }
    & $otaLog "[+] Verificados OK: $cntVerified  |  Activos aun: $cntStillActive"
    GenLog ""

    # -- ETAPA 7: Estado final -----------------------------------------
    GenLog "----------------------------------------------"
    & $otaLog "[7/7] Estado final..."
    $disabledAfter = $disabledNowSet.Count
    & $otaLog "[+] Deshabilitados antes: $disabledBefore  |  Ahora: $disabledAfter  |  Nuevos: $($disabledAfter - $disabledBefore)"
    GenLog ""

    GenLog "=============================================="
    GenLog "  RESUMEN OTA BLOCKER"
    GenLog "=============================================="
    GenLog "  Dispositivo  : $model  ($serial)"
    GenLog "  Android      : $android  (SDK $sdk)  [$brandLabel]"
    GenLog "  Evaluados         : $($cntFound + $cntNotFound)"
    GenLog "  Deshabilitados OK : $cntDisabled"
    GenLog "  Desinstalados OK  : $cntUninstalled"
    GenLog "  Ya bloqueados     : $cntSkipped"
    GenLog "  No encontrados    : $cntNotFound"
    GenLog "  Fallidos          : $cntFailed"
    GenLog "  Dinamicos extra   : $dynFound"
    GenLog ""
    $totalOK = $cntDisabled + $cntUninstalled
    if ($totalOK -gt 0)                             { GenLog "[OK] $totalOK paquetes OTA bloqueados exitosamente." }
    elseif ($cntSkipped -gt 0 -and $totalOK -eq 0) { GenLog "[OK] Todos los OTA ya estaban bloqueados." }
    else                                             { GenLog "[~]  Sin paquetes OTA activos encontrados." }
    if ($cntFailed -gt 0)      { GenLog "[~]  $cntFailed fallaron (puede requerir root)." }
    if ($cntStillActive -gt 0) { GenLog "[!]  $cntStillActive siguen activos -- usa root para bloqueo total." }
    if ($useAgressive)         { GenLog "[~]  HyperOS: si OTA reaparece tras reinicio, repetir." }
    if ($sdk -ge 35 -and ($mfrRaw -match "samsung" -or $brand -match "samsung")) {
        GenLog "[~]  Samsung: SDM puede reactivarse tras Smart Switch restore."
    }
    GenLog "[~]  Reinicia el dispositivo para aplicar todos los cambios."
    GenLog "=============================================="

    $Global:lblStatus.Text = "  RNX TOOL PRO v2.3  |  OTA BLOQUEADO  |  $model"
    $btn.Enabled = $true
    $btn.Text    = "BLOQUEAR OTA"
})

$btnsG0[1].Add_Click({
    # ============================================================
    # REMOVER ADWARE v2 - escaner permisos, buscador, whitelist, turbo
    # ============================================================
    $btn = $btnsG0[1]
    $btn.Enabled = $false; $btn.Text = "ANALIZANDO..."
    [System.Windows.Forms.Application]::DoEvents()

    $mwLog2 = { param($m); GenLog ("[{0}] {1}" -f (Get-Date -Format "HH:mm:ss"), $m) }

    $adbOK = $false
    try { $adbOK = ((& adb devices 2>$null) -join "" -match "`tdevice") } catch {}
    if (-not $adbOK) {
        GenLog "[!] Sin ADB. Conecta el equipo con USB Debugging activado."
        $btn.Enabled = $true; $btn.Text = "REMOVER ADWARE"; return
    }

    $model  = ""; $serial = ""
    try { $model  = (& adb shell getprop ro.product.model 2>$null).Trim() } catch {}
    try { $serial = (& adb get-serialno 2>$null).Trim() } catch {}

    # ============================================================
    # WHITELIST TOTAL: paquetes que se EXCLUYEN del scanner
    # (nunca aparecen en la lista, ni siquiera para mostrar)
    # ============================================================
    $sysWhitelist = [System.Collections.Generic.HashSet[string]]::new(
        [string[]]@(
            # Android core
            "android","com.android.settings","com.android.systemui","com.android.phone",
            "com.android.server.telecom","com.android.providers.telephony",
            "com.android.providers.contacts","com.android.providers.media",
            "com.android.providers.downloads","com.android.launcher3",
            "com.android.inputmethod.latin","com.android.packageinstaller",
            "com.android.permissioncontroller","com.android.shell",
            "com.android.vpndialogs","com.android.nfc","com.android.bluetooth",
            # Google core (no tocar JAMAS)
            "com.google.android.gms","com.google.android.gsf",
            "com.google.android.googlequicksearchbox","com.google.android.webview",
            "com.google.android.packageinstaller","com.google.android.permissioncontroller",
            "com.google.android.gmscore","com.google.android.syncadapters.contacts",
            "com.google.android.tts","com.google.android.inputmethod.latin"
        ),
        [System.StringComparer]::OrdinalIgnoreCase
    )

    # ============================================================
    # LISTA PROTEGIDA: apps conocidas y legitimas que SE MUESTRAN
    # pero con etiqueta [OK] en verde y NO seleccionadas por defecto.
    # El usuario puede marcarlas manualmente si lo desea.
    # Organizadas por categoria para facil mantenimiento.
    # ============================================================
    $knownSafeList = [System.Collections.Generic.HashSet[string]]::new(
        [string[]]@(
            # --- Google apps de usuario ---
            "com.google.android.youtube","com.google.android.apps.maps",
            "com.google.android.apps.photos","com.google.android.play.games",
            "com.google.android.talk","com.google.android.apps.messaging",
            "com.google.android.dialer","com.google.android.contacts",
            "com.google.android.calendar","com.google.android.keep",
            "com.google.android.apps.docs","com.google.android.apps.drive",
            "com.google.android.apps.youtube.music","com.google.android.gmail",
            "com.google.android.apps.translate","com.google.android.calculator",
            "com.google.android.deskclock","com.google.android.apps.wallpaper",
            "com.google.android.apps.chrome","com.android.chrome",
            # --- Mensajeria ---
            "com.whatsapp","com.whatsapp.w4b",
            "org.telegram.messenger","org.telegram.plus",
            "com.facebook.orca","com.facebook.mlite",
            "com.viber.voip","com.skype.raider","com.discord",
            "com.snapchat.android","com.instagram.android",
            "com.tencent.mm",  # WeChat
            # --- Redes sociales ---
            "com.facebook.katana","com.facebook.lite",
            "com.twitter.android","com.twitter.android.lite",
            "com.linkedin.android","com.pinterest",
            "com.zhiliaoapp.musically",  # TikTok
            "com.ss.android.ugc.trill",  # TikTok alternativo
            # --- Browsers ---
            "com.android.browser","com.sec.android.app.sbrowser",
            "com.mi.globalbrowser","org.mozilla.firefox","org.mozilla.focus",
            "com.opera.browser","com.opera.mini.native",
            "com.brave.browser","com.microsoft.emmx",
            "com.UCMobile.intl","com.uc.browser.en",
            # --- Samsung OEM ---
            "com.samsung.android.contacts","com.samsung.android.messaging",
            "com.samsung.android.dialer","com.samsung.android.app.galaxystore",
            "com.samsung.android.lool","com.samsung.android.mobileservice",
            "com.samsung.android.providers.contacts","com.samsung.android.app.clockpackage",
            "com.samsung.android.app.notes","com.samsung.android.calendar",
            "com.samsung.android.incallui","com.samsung.android.app.smartcapture",
            "com.samsung.android.app.spage","com.samsung.android.app.settings.bixby",
            "com.samsung.android.knox.containeragent","com.samsung.android.gallery3d",
            "com.samsung.android.app.galaxyfinder","com.samsung.android.video",
            "com.samsung.android.music","com.samsung.android.email.provider",
            "com.samsung.android.app.memo","com.samsung.android.kidsinstaller",
            # --- Xiaomi/MIUI OEM ---
            "com.miui.gallery","com.miui.videoplayer","com.miui.player",
            "com.miui.notes","com.miui.calculator","com.miui.clock",
            "com.miui.contacts","com.miui.messaging","com.miui.dialer",
            "com.miui.browser","com.mi.globalbrowser",
            "com.xiaomi.mipicks",  # GetApps
            "com.miui.securitycenter",  # Security app MIUI (OEM)
            # --- OPPO/Realme/OnePlus OEM ---
            "com.coloros.gallery3d","com.oppo.gallery3d",
            "com.heytap.browser","com.realme.community",
            "com.oneplus.gallery","com.oneplus.filemanager",
            # --- Musica y entretenimiento ---
            "com.spotify.music","com.deezer.android",
            "com.amazon.mp3","com.shazam.android",
            "com.netflix.mediaclient","com.primevideo",
            "com.disney.disneyplus","com.hbo.hbonow",
            # --- Productividad y utilidades conocidas ---
            "com.microsoft.office.word","com.microsoft.office.excel",
            "com.microsoft.office.powerpoint","com.microsoft.teams",
            "com.microsoft.launcher","com.microsoft.skydrive",
            "com.adobe.reader","com.adobe.lrmobile",
            "com.dropbox.android","com.box.android",
            "com.evernote","com.todoist","com.trello",
            "com.lastpass.lpandroid","com.dashlane",
            # --- Mapas y transporte ---
            "com.waze","com.ubercab","com.ubercab.eats",
            "com.indriver.app","com.cabify.rider",
            # --- Bancos y pagos (Peru y Latam comunes) ---
            "pe.com.interbank.appinterbank","com.bcp.banca.movil",
            "com.bbva.pe","com.scotiabank.pe",
            "com.yape.app","com.bim.wallet",
            "com.ripley.banco","com.falabella.bancafalabella",
            "pe.bn.movil","com.financiero.banbif",
            # --- Camara y foto ---
            "com.google.android.GoogleCamera","com.sec.android.app.camera",
            "com.mi.camera","com.oneplus.camera","com.coloros.camera",
            "com.adobe.lrmobile","com.snapchat.android",
            # --- Tiendas de apps ---
            "com.android.vending",  # Google Play Store
            "com.amazon.venezia"    # Amazon Appstore
        ),
        [System.StringComparer]::OrdinalIgnoreCase
    )

    # ---- PERMISOS PELIGROSOS con peso de score ----
    $dangerPerms = @{
        "RECORD_AUDIO"=3; "READ_SMS"=3; "RECEIVE_SMS"=3; "SEND_SMS"=2
        "READ_CALL_LOG"=3; "PROCESS_OUTGOING_CALLS"=2
        "ACCESS_FINE_LOCATION"=2; "ACCESS_BACKGROUND_LOCATION"=3
        "CAMERA"=1; "READ_CONTACTS"=1; "WRITE_CONTACTS"=1
        "GET_ACCOUNTS"=1; "READ_PHONE_STATE"=1
        "INSTALL_PACKAGES"=3; "REQUEST_INSTALL_PACKAGES"=2
        "SYSTEM_ALERT_WINDOW"=2; "BIND_ACCESSIBILITY_SERVICE"=3
        "BIND_DEVICE_ADMIN"=3; "RECEIVE_BOOT_COMPLETED"=1
    }

    # ---- FIRMAS Y KEYWORDS conocidas de malware ----
    $autoMark = [System.Collections.Generic.HashSet[string]]::new(
        [string[]]@(
            "com.clean.master","com.cleanmaster.mguard","com.junk.clean","com.boost.speed",
            "com.ram.cleaner","com.super.cleaner","com.phone.cleaner","com.best.cleaner",
            "com.antivirus.clean","com.cm.antivirus","com.qihoo360.mobilesafe",
            "com.shield.antivirus","com.mobile.protect","com.security.shield",
            "com.ufo.vpn","com.thunder.vpn","com.free.vpn","com.turbo.vpn","com.snap.vpn",
            "com.apus.launcher","com.go.launcher.ex","com.android.spy","com.spyphone.app",
            "com.mspy.android","com.phonespector","com.system.update.service",
            "com.flash.player.service","com.superantivirus.security","com.superantivirus.cleaner",
            "com.super.antivirus","com.nq.antivirus","com.nq.mobilesafe","am.mobile.security",
            "com.shieldav.free","com.shield.security.antivirus","com.iclean.phone",
            "com.cleanphone.free","com.power.cleaner","com.virus.remover.cleaner",
            "com.mobiapp.superantivirus"
        ),
        [System.StringComparer]::OrdinalIgnoreCase
    )
    $autoKw = @("cleaner","booster","antivirus","virus","spyware","stalker","flashplayer",
                "systemupdate","superclean","cleanphone","mobilesafe","virusremov",
                "virusscann","mspy","spyphone","keylogger","rootkit","trojan","malware","adware")

    # ---- OBTENER LISTA DE APPS ----
    & $mwLog2 "[~] Obteniendo apps instaladas..."
    [System.Windows.Forms.Application]::DoEvents()

    $pkgLines = @()
    try { $pkgLines = (& adb shell pm list packages -3 -f 2>$null) |
          ForEach-Object { $_.Trim() } | Where-Object { $_ -ne "" } } catch {}

    $appList = [System.Collections.Generic.List[hashtable]]::new()
    foreach ($line in $pkgLines) {
        $pkgName = ""; $apkPath = ""
        if ($line -match "^package:(.+)=([^\s]+)$") {
            $apkPath = $Matches[1].Trim(); $pkgName = $Matches[2].Trim()
        } elseif ($line -match "^package:([^\s]+)$") {
            $pkgName = $Matches[1].Trim()
        }
        if (-not $pkgName) { continue }
        if ($sysWhitelist.Contains($pkgName)) { continue }   # excluir totalmente
        $safe = $knownSafeList.Contains($pkgName)
        $appList.Add(@{ pkg=$pkgName; apk=$apkPath; score=0; isSafe=$safe; permFlags=[System.Collections.Generic.List[string]]::new() })
    }

    if ($appList.Count -eq 0) {
        GenLog "[!] No se encontraron apps de terceros."
        $btn.Enabled = $true; $btn.Text = "REMOVER ADWARE"; return
    }

    # ---- ESCANER DE PERMISOS ----
    & $mwLog2 "[~] Escaneando permisos ($($appList.Count) apps)..."
    $ii = 0
    foreach ($app in $appList) {
        $ii++
        if ($ii % 10 -eq 0) { $btn.Text = "ESCANEANDO... $ii/$($appList.Count)"; [System.Windows.Forms.Application]::DoEvents() }
        $pkg = $app.pkg; $score = 0

        # Apps protegidas: no acumulan score por permisos (son legitimas)
        # Solo marcar si coincide con firma de malware conocida
        if ($app.isSafe) {
            if ($autoMark.Contains($pkg)) { $score += 10 }  # malware conocido que usurpa nombre
            $app.score = $score
            continue
        }

        if ($autoMark.Contains($pkg)) { $score += 10 }
        foreach ($kw in $autoKw) { if ($pkg -imatch $kw) { $score += 5; break } }

        try {
            $permRaw = (& adb shell "dumpsys package $pkg 2>/dev/null | grep 'granted=true'" 2>$null) -join " "
            foreach ($perm in $dangerPerms.Keys) {
                if ($permRaw -imatch $perm) {
                    $score += $dangerPerms[$perm]
                    $app.permFlags.Add($perm) | Out-Null
                }
            }
        } catch {}
        $app.score = $score
    }

    # ---- MAPA pkg->app y lista ordenada ----
    # Orden: malware/sospechosos primero (score desc), luego normales, protegidas al final
    $appMap = @{}
    foreach ($app in $appList) { $appMap[$app.pkg] = $app }
    $allItems = [System.Collections.Generic.List[hashtable]]::new()
    $sorted = $appList | Sort-Object {
        if ($_.isSafe) { -999 } else { $_.score * -1 }
    }
    foreach ($app in $sorted) { $allItems.Add($app) }

    # Colores por categoria
    $colDanger  = [System.Drawing.Color]::FromArgb(255, 80,  80)   # Rojo     score>=10
    $colWarn    = [System.Drawing.Color]::FromArgb(255,160,  40)   # Naranja  score>=5
    $colNeutral = [System.Drawing.Color]::FromArgb(200,200,200)    # Gris claro score>=1
    $colClean   = [System.Drawing.Color]::FromArgb(130,130,130)    # Gris oscuro score=0
    $colSafe    = [System.Drawing.Color]::FromArgb( 80,220,120)    # Verde    protegida
    $colBgDark  = [System.Drawing.Color]::FromArgb( 25, 25, 25)
    $colBgSafe  = [System.Drawing.Color]::FromArgb( 15, 35, 20)   # fondo verde muy oscuro
    $colBgWarn  = [System.Drawing.Color]::FromArgb( 40, 20, 10)
    $colBgDang  = [System.Drawing.Color]::FromArgb( 45, 10, 10)

    $abbrevMap = @{
        "RECORD_AUDIO"="MIC"; "READ_SMS"="SMS_R"; "RECEIVE_SMS"="SMS_IN"; "SEND_SMS"="SMS_W"
        "ACCESS_FINE_LOCATION"="GPS"; "ACCESS_BACKGROUND_LOCATION"="GPS_BG"
        "READ_CALL_LOG"="CALLS"; "BIND_ACCESSIBILITY_SERVICE"="A11Y"
        "BIND_DEVICE_ADMIN"="ADMIN"; "INSTALL_PACKAGES"="INST_PKG"
        "REQUEST_INSTALL_PACKAGES"="REQ_INST"; "SYSTEM_ALERT_WINDOW"="OVERLAY"
        "CAMERA"="CAM"; "READ_CONTACTS"="CONT_R"; "PROCESS_OUTGOING_CALLS"="CALLS_OUT"
        "GET_ACCOUNTS"="ACCTS"; "READ_PHONE_STATE"="PHONE"; "RECEIVE_BOOT_COMPLETED"="BOOT"
        "WRITE_CONTACTS"="CONT_W"
    }

    # Estado de checks persistente entre filtros
    $checkState = @{}

    # ============================================================
    # CONSTRUIR VENTANA
    # ============================================================
    $win = New-Object Windows.Forms.Form
    $win.Text          = "REMOVER ADWARE / MALWARE  -  RNX TOOL PRO  |  $model  ($serial)"
    $win.ClientSize    = New-Object System.Drawing.Size(980, 660)
    $win.BackColor     = [System.Drawing.Color]::FromArgb(18,18,18)
    $win.FormBorderStyle = "FixedSingle"
    $win.StartPosition = "CenterScreen"
    $win.TopMost       = $true

    # ---- Leyenda de colores ----
    $pnlLegend = New-Object Windows.Forms.Panel
    $pnlLegend.Location = New-Object System.Drawing.Point(0,0)
    $pnlLegend.Size = New-Object System.Drawing.Size(980, 22)
    $pnlLegend.BackColor = [System.Drawing.Color]::FromArgb(28,28,28)
    $win.Controls.Add($pnlLegend)

    $mkLbl = {
        param($txt,$x,$col)
        $l = New-Object Windows.Forms.Label
        $l.Text = $txt; $l.Location = New-Object System.Drawing.Point($x,3)
        $l.Size = New-Object System.Drawing.Size(160,16)
        $l.ForeColor = $col; $l.Font = New-Object System.Drawing.Font("Segoe UI",7.5,[System.Drawing.FontStyle]::Bold)
        $pnlLegend.Controls.Add($l)
    }
    & $mkLbl "  [!!] PELIGROSO (score>=10)"   0   $colDanger
    & $mkLbl "  [! ] SOSPECHOSO (score>=5)"  175   $colWarn
    & $mkLbl "  [~]  REVISAR (score 1-4)"    355   $colNeutral
    & $mkLbl "  [  ] SIN RIESGO"             520   $colClean
    & $mkLbl "  [OK] PROTEGIDA / CONOCIDA"   665   $colSafe

    # ---- Barra de busqueda ----
    $lblSearch = New-Object Windows.Forms.Label
    $lblSearch.Text = "Buscar:"; $lblSearch.Location = New-Object System.Drawing.Point(8,28)
    $lblSearch.Size = New-Object System.Drawing.Size(46,22)
    $lblSearch.ForeColor = [System.Drawing.Color]::FromArgb(160,160,160)
    $lblSearch.Font = New-Object System.Drawing.Font("Segoe UI",8)
    $win.Controls.Add($lblSearch)

    $txtSearch = New-Object Windows.Forms.TextBox
    $txtSearch.Location = New-Object System.Drawing.Point(56,26); $txtSearch.Size = New-Object System.Drawing.Size(300,22)
    $txtSearch.BackColor = [System.Drawing.Color]::FromArgb(35,35,35); $txtSearch.ForeColor = [System.Drawing.Color]::White
    $txtSearch.Font = New-Object System.Drawing.Font("Consolas",9); $txtSearch.BorderStyle = "FixedSingle"
    $win.Controls.Add($txtSearch)

    # Filtro rapido por categoria
    $cmbFilter = New-Object Windows.Forms.ComboBox
    $cmbFilter.Location = New-Object System.Drawing.Point(364,26); $cmbFilter.Size = New-Object System.Drawing.Size(140,22)
    $cmbFilter.DropDownStyle = "DropDownList"
    $cmbFilter.BackColor = [System.Drawing.Color]::FromArgb(35,35,35); $cmbFilter.ForeColor = [System.Drawing.Color]::White
    $cmbFilter.Font = New-Object System.Drawing.Font("Segoe UI",8)
    @("Todas","Solo peligrosas","Solo sospechosas","Solo protegidas","Sin riesgo") |
        ForEach-Object { $cmbFilter.Items.Add($_) | Out-Null }
    $cmbFilter.SelectedIndex = 0
    $win.Controls.Add($cmbFilter)

    $lblCount = New-Object Windows.Forms.Label
    $lblCount.Location = New-Object System.Drawing.Point(515,30); $lblCount.Size = New-Object System.Drawing.Size(460,16)
    $lblCount.ForeColor = [System.Drawing.Color]::FromArgb(110,110,110)
    $lblCount.Font = New-Object System.Drawing.Font("Segoe UI",7.5)
    $win.Controls.Add($lblCount)

    # ---- ListView principal con colores ----
    $lv = New-Object Windows.Forms.ListView
    $lv.Location = New-Object System.Drawing.Point(8,54); $lv.Size = New-Object System.Drawing.Size(962,540)
    $lv.View = [System.Windows.Forms.View]::Details
    $lv.FullRowSelect = $true; $lv.CheckBoxes = $true; $lv.GridLines = $false
    $lv.BackColor = [System.Drawing.Color]::FromArgb(22,22,22)
    $lv.ForeColor = [System.Drawing.Color]::White
    $lv.Font = New-Object System.Drawing.Font("Consolas",8.5)
    $lv.BorderStyle = "FixedSingle"
    $lv.HeaderStyle = "Nonclickable"

    $lv.Columns.Add("Estado",  60)  | Out-Null
    $lv.Columns.Add("Paquete", 430) | Out-Null
    $lv.Columns.Add("Score",    52) | Out-Null
    $lv.Columns.Add("Permisos",400) | Out-Null
    $win.Controls.Add($lv)

    # ---- Funcion para obtener color y tag de una app ----
    $script:GetAppStyle = {
        param($app)
        if ($app.isSafe) {
            return @{ tag="[OK]"; fg=$colSafe; bg=$colBgSafe }
        }
        if ($app.score -ge 10) { return @{ tag="[!!]"; fg=$colDanger; bg=$colBgDang } }
        if ($app.score -ge 5)  { return @{ tag="[! ]"; fg=$colWarn;   bg=$colBgWarn } }
        if ($app.score -ge 1)  { return @{ tag="[~ ]"; fg=$colNeutral; bg=$colBgDark } }
        return @{ tag="[  ]"; fg=$colClean; bg=$colBgDark }
    }

    # ---- Poblar ListView ----
    $script:PopulateLV = {
        param($textFilter, $catFilter)
        $lv.Items.Clear()
        $lv.BeginUpdate()
        $shown = 0; $selCount = 0

        foreach ($app in $allItems) {
            # Filtro de texto
            if ($textFilter) {
                $matchPkg   = $app.pkg -imatch [regex]::Escape($textFilter)
                $matchPerms = ($app.permFlags -join " ") -imatch [regex]::Escape($textFilter)
                if (-not ($matchPkg -or $matchPerms)) { continue }
            }
            # Filtro de categoria
            switch ($catFilter) {
                "Solo peligrosas"   { if ($app.isSafe -or $app.score -lt 10) { continue } }
                "Solo sospechosas"  { if ($app.isSafe -or $app.score -lt 5)  { continue } }
                "Solo protegidas"   { if (-not $app.isSafe) { continue } }
                "Sin riesgo"        { if ($app.isSafe -or $app.score -gt 0)  { continue } }
            }

            $style = & $script:GetAppStyle $app
            $permShort = ""
            if ($app.permFlags.Count -gt 0) {
                $flags = $app.permFlags | ForEach-Object { if ($abbrevMap.ContainsKey($_)) { $abbrevMap[$_] } else { $_ } }
                $shown4 = $flags | Select-Object -First 5
                $extra  = if ($app.permFlags.Count -gt 5) { " +$($app.permFlags.Count-5)mas" } else { "" }
                $permShort = ($shown4 -join "  ") + $extra
            }
            $scoreDisp = if ($app.score -gt 0) { "$($app.score)" } else { "-" }

            $lvi = New-Object Windows.Forms.ListViewItem($style.tag)
            $lvi.ForeColor = $style.fg
            $lvi.BackColor = $style.bg
            $lvi.SubItems.Add($app.pkg)   | Out-Null
            $lvi.SubItems.Add($scoreDisp) | Out-Null
            $lvi.SubItems.Add($permShort) | Out-Null
            $lvi.Tag = $app.pkg

            # Estado del check
            $isChecked = if ($checkState.ContainsKey($app.pkg)) {
                $checkState[$app.pkg]
            } else {
                # Por defecto: sospechosas/peligrosas marcadas, protegidas y limpias NO
                $app.score -ge 5 -and -not $app.isSafe
            }
            if (-not $checkState.ContainsKey($app.pkg)) { $checkState[$app.pkg] = $isChecked }
            $lvi.Checked = $isChecked
            if ($isChecked) { $selCount++ }

            $lv.Items.Add($lvi) | Out-Null
            $shown++
        }

        $lv.EndUpdate()
        $highRisk  = ($allItems | Where-Object { -not $_.isSafe -and $_.score -ge 10 }).Count
        $warnCount = ($allItems | Where-Object { -not $_.isSafe -and $_.score -ge 5 -and $_.score -lt 10 }).Count
        $safeCount = ($allItems | Where-Object { $_.isSafe }).Count
        $lblCount.Text = "Total: $($allItems.Count)  |  Mostrando: $shown  |  Marcadas: $selCount  |  [!!]: $highRisk  [! ]: $warnCount  [OK]: $safeCount"
    }

    & $script:PopulateLV "" "Todas"

    $lv.Add_ItemChecked({
        $pkg = $_.Item.Tag
        $checkState[$pkg] = $_.Item.Checked
        $selCount = 0
        foreach ($lvi in $lv.Items) { if ($lvi.Checked) { $selCount++ } }
        $highRisk  = ($allItems | Where-Object { -not $_.isSafe -and $_.score -ge 10 }).Count
        $warnCount = ($allItems | Where-Object { -not $_.isSafe -and $_.score -ge 5 -and $_.score -lt 10 }).Count
        $safeCount = ($allItems | Where-Object { $_.isSafe }).Count
        $lblCount.Text = "Total: $($allItems.Count)  |  Mostrando: $($lv.Items.Count)  |  Marcadas: $selCount  |  [!!]: $highRisk  [! ]: $warnCount  [OK]: $safeCount"
    })

    $txtSearch.Add_TextChanged({ & $script:PopulateLV $txtSearch.Text.Trim() $cmbFilter.SelectedItem })
    $cmbFilter.Add_SelectedIndexChanged({ & $script:PopulateLV $txtSearch.Text.Trim() $cmbFilter.SelectedItem })

    # ---- BOTONES (ahora usan $lv en vez de $clb) ----
    $btnY = 602

    $btnSelAll = New-Object Windows.Forms.Button
    $btnSelAll.Text="MARCAR TODAS"; $btnSelAll.Location=New-Object System.Drawing.Point(8,$btnY)
    $btnSelAll.Size=New-Object System.Drawing.Size(110,28); $btnSelAll.FlatStyle="Flat"
    $btnSelAll.ForeColor=[System.Drawing.Color]::White; $btnSelAll.BackColor=[System.Drawing.Color]::FromArgb(40,40,40)
    $btnSelAll.FlatAppearance.BorderColor=[System.Drawing.Color]::FromArgb(80,80,80)
    $btnSelAll.Font=New-Object System.Drawing.Font("Segoe UI",8,[System.Drawing.FontStyle]::Bold)
    $btnSelAll.Add_Click({
        foreach ($lvi in $lv.Items) {
            $lvi.Checked = $true; $checkState[$lvi.Tag] = $true
        }
    })
    $win.Controls.Add($btnSelAll)

    $btnNone = New-Object Windows.Forms.Button
    $btnNone.Text="DESMARCAR"; $btnNone.Location=New-Object System.Drawing.Point(126,$btnY)
    $btnNone.Size=New-Object System.Drawing.Size(95,28); $btnNone.FlatStyle="Flat"
    $btnNone.ForeColor=[System.Drawing.Color]::White; $btnNone.BackColor=[System.Drawing.Color]::FromArgb(40,40,40)
    $btnNone.FlatAppearance.BorderColor=[System.Drawing.Color]::FromArgb(80,80,80)
    $btnNone.Font=New-Object System.Drawing.Font("Segoe UI",8,[System.Drawing.FontStyle]::Bold)
    $btnNone.Add_Click({
        foreach ($lvi in $lv.Items) {
            $lvi.Checked = $false; $checkState[$lvi.Tag] = $false
        }
    })
    $win.Controls.Add($btnNone)

    $btnOnlySusp = New-Object Windows.Forms.Button
    $btnOnlySusp.Text="SOLO RIESGO"; $btnOnlySusp.Location=New-Object System.Drawing.Point(229,$btnY)
    $btnOnlySusp.Size=New-Object System.Drawing.Size(100,28); $btnOnlySusp.FlatStyle="Flat"
    $btnOnlySusp.ForeColor=[System.Drawing.Color]::Orange; $btnOnlySusp.BackColor=[System.Drawing.Color]::FromArgb(40,30,10)
    $btnOnlySusp.FlatAppearance.BorderColor=[System.Drawing.Color]::Orange
    $btnOnlySusp.Font=New-Object System.Drawing.Font("Segoe UI",8,[System.Drawing.FontStyle]::Bold)
    $btnOnlySusp.Add_Click({
        foreach ($lvi in $lv.Items) {
            $app = $appMap[$lvi.Tag]
            $isSusp = ($app -and -not $app.isSafe -and $app.score -ge 5)
            $lvi.Checked = $isSusp; $checkState[$lvi.Tag] = $isSusp
        }
    })
    $win.Controls.Add($btnOnlySusp)

    # MODO TURBO
    $script:turboMode = $false
    $btnTurbo = New-Object Windows.Forms.Button
    $btnTurbo.Text="!! TURBO !!"; $btnTurbo.Location=New-Object System.Drawing.Point(337,$btnY)
    $btnTurbo.Size=New-Object System.Drawing.Size(105,28); $btnTurbo.FlatStyle="Flat"
    $btnTurbo.ForeColor=[System.Drawing.Color]::Red; $btnTurbo.BackColor=[System.Drawing.Color]::FromArgb(40,10,10)
    $btnTurbo.FlatAppearance.BorderColor=[System.Drawing.Color]::OrangeRed
    $btnTurbo.Font=New-Object System.Drawing.Font("Segoe UI",8,[System.Drawing.FontStyle]::Bold)
    $btnTurbo.Add_Click({
        $targets = @($allItems | Where-Object { $_.score -ge 5 } | Sort-Object { $_.score } -Descending)
        if ($targets.Count -eq 0) {
            [System.Windows.Forms.MessageBox]::Show("No hay apps con score >= 5.","Turbo - sin targets",[System.Windows.Forms.MessageBoxButtons]::OK,[System.Windows.Forms.MessageBoxIcon]::Information) | Out-Null
            return
        }
        # Dialogo propio con lista scrollable
        $td = New-Object Windows.Forms.Form
        $td.Text = "!! TURBO - Confirmar eliminacion !!"; $td.ClientSize = New-Object System.Drawing.Size(560,420)
        $td.BackColor = [System.Drawing.Color]::FromArgb(18,18,18); $td.FormBorderStyle = "FixedDialog"
        $td.StartPosition = "CenterScreen"; $td.TopMost = $true

        $tdLbl = New-Object Windows.Forms.Label
        $tdLbl.Text = "  Se eliminaran $($targets.Count) apps con score >= 5 SIN confirmacion adicional:"
        $tdLbl.Location = New-Object System.Drawing.Point(0,10); $tdLbl.Size = New-Object System.Drawing.Size(560,20)
        $tdLbl.ForeColor = [System.Drawing.Color]::OrangeRed; $tdLbl.Font = New-Object System.Drawing.Font("Segoe UI",9,[System.Drawing.FontStyle]::Bold)
        $td.Controls.Add($tdLbl)

        $tdList = New-Object Windows.Forms.TextBox
        $tdList.Multiline = $true; $tdList.ReadOnly = $true; $tdList.ScrollBars = "Vertical"
        $tdList.Location = New-Object System.Drawing.Point(12,36); $tdList.Size = New-Object System.Drawing.Size(536,320)
        $tdList.BackColor = [System.Drawing.Color]::FromArgb(28,10,10); $tdList.ForeColor = [System.Drawing.Color]::OrangeRed
        $tdList.Font = New-Object System.Drawing.Font("Consolas",8)
        $nl = "`r`n"
        $lines = $targets | ForEach-Object {
            $permShort = if ($_.permFlags.Count -gt 0) { "  [" + (($_.permFlags | Select-Object -First 3) -join ",") + $(if($_.permFlags.Count -gt 3){"+..."}) + "]" } else {""}
            "  score:$($_.score.ToString().PadLeft(3))  $($_.pkg)$permShort"
        }
        $tdList.Text = ($lines -join $nl)
        $td.Controls.Add($tdList)

        $tdWarn = New-Object Windows.Forms.Label
        $tdWarn.Text = "  Esta accion es irreversible. Las apps de sistema se deshabilitaran, las de usuario se eliminaran."
        $tdWarn.Location = New-Object System.Drawing.Point(0,362); $tdWarn.Size = New-Object System.Drawing.Size(560,18)
        $tdWarn.ForeColor = [System.Drawing.Color]::FromArgb(160,80,80); $tdWarn.Font = New-Object System.Drawing.Font("Segoe UI",8)
        $td.Controls.Add($tdWarn)

        $tdOK = New-Object Windows.Forms.Button
        $tdOK.Text = "CONFIRMAR - ELIMINAR $($targets.Count) APPS"
        $tdOK.Location = New-Object System.Drawing.Point(12,385); $tdOK.Size = New-Object System.Drawing.Size(310,28)
        $tdOK.FlatStyle = "Flat"; $tdOK.ForeColor = [System.Drawing.Color]::White
        $tdOK.BackColor = [System.Drawing.Color]::FromArgb(120,20,20)
        $tdOK.FlatAppearance.BorderColor = [System.Drawing.Color]::OrangeRed
        $tdOK.Font = New-Object System.Drawing.Font("Segoe UI",8,[System.Drawing.FontStyle]::Bold)
        $tdOK.DialogResult = [System.Windows.Forms.DialogResult]::OK
        $td.Controls.Add($tdOK)

        $tdCancel = New-Object Windows.Forms.Button
        $tdCancel.Text = "CANCELAR"; $tdCancel.Location = New-Object System.Drawing.Point(334,385)
        $tdCancel.Size = New-Object System.Drawing.Size(214,28); $tdCancel.FlatStyle = "Flat"
        $tdCancel.ForeColor = [System.Drawing.Color]::FromArgb(160,160,160)
        $tdCancel.BackColor = [System.Drawing.Color]::FromArgb(35,35,35)
        $tdCancel.FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(80,80,80)
        $tdCancel.Font = New-Object System.Drawing.Font("Segoe UI",8,[System.Drawing.FontStyle]::Bold)
        $tdCancel.DialogResult = [System.Windows.Forms.DialogResult]::Cancel
        $td.Controls.Add($tdCancel)

        $td.AcceptButton = $tdOK; $td.CancelButton = $tdCancel
        $res = $td.ShowDialog()
        if ($res -ne [System.Windows.Forms.DialogResult]::OK) { return }

        # Excluir protegidas del turbo aunque tengan score (no deberian tenerlo)
        $script:uninstallResult = ($targets | Where-Object { -not $_.isSafe }) | ForEach-Object { $_.pkg }
        $script:turboMode = $true
        $win.DialogResult = [System.Windows.Forms.DialogResult]::OK
        $win.Close()
    })
    $win.Controls.Add($btnTurbo)

    $script:uninstallResult = @()

    $btnUninstall = New-Object Windows.Forms.Button
    $btnUninstall.Text="DESINSTALAR SELECCIONADAS"; $btnUninstall.Location=New-Object System.Drawing.Point(450,$btnY)
    $btnUninstall.Size=New-Object System.Drawing.Size(238,28); $btnUninstall.FlatStyle="Flat"
    $btnUninstall.ForeColor=[System.Drawing.Color]::Lime; $btnUninstall.BackColor=[System.Drawing.Color]::FromArgb(10,40,10)
    $btnUninstall.FlatAppearance.BorderColor=[System.Drawing.Color]::Lime
    $btnUninstall.Font=New-Object System.Drawing.Font("Segoe UI",8,[System.Drawing.FontStyle]::Bold)
    $btnUninstall.Add_Click({
        $selected = @()
        foreach ($lvi in $lv.Items) {
            if ($lvi.Checked) { $selected += $lvi.Tag }
        }
        if ($selected.Count -eq 0) {
            [System.Windows.Forms.MessageBox]::Show("No hay apps seleccionadas.","Sin seleccion",[System.Windows.Forms.MessageBoxButtons]::OK,[System.Windows.Forms.MessageBoxIcon]::Information) | Out-Null
            return
        }
        $confirm = [System.Windows.Forms.MessageBox]::Show(
            "Se desinstalaran $($selected.Count) app(s).`n`nConfirmar?",
            "Confirmar desinstalacion",
            [System.Windows.Forms.MessageBoxButtons]::YesNo,
            [System.Windows.Forms.MessageBoxIcon]::Warning)
        if ($confirm -ne "Yes") { return }
        $script:uninstallResult = $selected
        $win.DialogResult = [System.Windows.Forms.DialogResult]::OK
        $win.Close()
    })
    $win.Controls.Add($btnUninstall)

    $btnClose = New-Object Windows.Forms.Button
    $btnClose.Text="CERRAR"; $btnClose.Location=New-Object System.Drawing.Point(696,$btnY)
    $btnClose.Size=New-Object System.Drawing.Size(110,28); $btnClose.FlatStyle="Flat"
    $btnClose.ForeColor=[System.Drawing.Color]::FromArgb(160,160,160); $btnClose.BackColor=[System.Drawing.Color]::FromArgb(35,35,35)
    $btnClose.FlatAppearance.BorderColor=[System.Drawing.Color]::FromArgb(80,80,80)
    $btnClose.Font=New-Object System.Drawing.Font("Segoe UI",8,[System.Drawing.FontStyle]::Bold)
    $btnClose.Add_Click({ $win.Close() })
    $win.Controls.Add($btnClose)

    $btn.Text = "REMOVER ADWARE"
    $win.ShowDialog() | Out-Null
    $btn.Enabled = $true; $btn.Text = "REMOVER ADWARE"

    if ($script:uninstallResult.Count -eq 0) { return }

    $Global:logGen.Clear()
    GenLog "=============================================="
    GenLog "   DESINSTALACION EN BLOQUE  -  RNX TOOL PRO"
    GenLog "   $(Get-Date -Format 'dd/MM/yyyy  HH:mm:ss')"
    if ($script:turboMode) { GenLog "   !! MODO TURBO !!" }
    GenLog "=============================================="
    GenLog "[~] Apps a procesar: $($script:uninstallResult.Count)"
    GenLog ""

    $cntOK = 0; $cntFail = 0
    foreach ($pkg in $script:uninstallResult) {
        # Seguridad: nunca procesar apps protegidas aunque lleguen aqui
        if ($appMap.ContainsKey($pkg) -and $appMap[$pkg].isSafe) {
            GenLog "[~] Saltando app protegida: $pkg  (marcada como segura)"
            continue
        }
        GenLog "[~] Procesando: $pkg"
        if ($appMap.ContainsKey($pkg) -and $appMap[$pkg].score -gt 0) {
            GenLog "    Score: $($appMap[$pkg].score)  Permisos: $(($appMap[$pkg].permFlags -join ', '))"
        }

        # PRE: forzar parada, revocar permisos peligrosos y limpiar datos
        try { & adb shell am force-stop $pkg 2>$null | Out-Null } catch {}
        try { & adb shell pm revoke $pkg android.permission.SYSTEM_ALERT_WINDOW 2>$null | Out-Null } catch {}
        try { & adb shell cmd appops set $pkg SYSTEM_ALERT_WINDOW deny 2>$null | Out-Null } catch {}
        try { & adb shell pm clear $pkg 2>$null | Out-Null } catch {}

        $removed = $false

        # METODO 1: uninstall --user 0  (desinstala para el usuario actual sin root)
        $r = ""
        try { $r = (& adb shell pm uninstall --user 0 $pkg 2>&1) -join "" } catch {}
        if ($r -imatch "Success|DELETE_SUCCEEDED") {
            GenLog "[OK] Removida (uninstall --user 0) : $pkg"; $cntOK++; $removed = $true
        }

        if (-not $removed) {
            # METODO 2: uninstall sin flag  (algunos fabricantes requieren esto)
            $r2 = ""
            try { $r2 = (& adb shell pm uninstall $pkg 2>&1) -join "" } catch {}
            if ($r2 -imatch "Success|DELETE_SUCCEEDED") {
                GenLog "[OK] Removida (uninstall)          : $pkg"; $cntOK++; $removed = $true
            }
        }

        if (-not $removed) {
            # METODO 3: cmd package uninstall (Android 8+ alternativo)
            $r3 = ""
            try { $r3 = (& adb shell "cmd package uninstall --user 0 $pkg" 2>&1) -join "" } catch {}
            if ($r3 -imatch "Success|DELETE_SUCCEEDED") {
                GenLog "[OK] Removida (cmd package)        : $pkg"; $cntOK++; $removed = $true
            }
        }

        if (-not $removed) {
            # METODO 4: disable-user  (para apps de sistema que no se pueden desinstalar)
            $r4 = ""
            try { $r4 = (& adb shell pm disable-user --user 0 $pkg 2>&1) -join "" } catch {}
            if ($r4 -imatch "disabled|success") {
                GenLog "[OK] Deshabilitada (disable-user)  : $pkg  (app sistema)"; $cntOK++; $removed = $true
            }
        }

        if (-not $removed) {
            # METODO 5: pm hide  (oculta la app aunque no la desinstale - ultimo recurso)
            $r5 = ""
            try { $r5 = (& adb shell pm hide $pkg 2>&1) -join "" } catch {}
            if ($r5 -imatch "hidden|success") {
                GenLog "[OK] Ocultada (pm hide)            : $pkg  (requiere verificar)"; $cntOK++; $removed = $true
            }
        }

        if (-not $removed) {
            # Todos los metodos fallaron - app probablemente protegida por el sistema
            GenLog "[!!] Fallo todos los metodos       : $pkg"
            GenLog "     -> En el equipo: Ajustes > Apps > $pkg > Desinstalar"
            $cntFail++
        }
        [System.Windows.Forms.Application]::DoEvents()
    }

    GenLog ""
    GenLog "=============================================="
    GenLog "  RESUMEN DESINSTALACION"
    GenLog "=============================================="
    GenLog "  Procesadas    : $($script:uninstallResult.Count)"
    GenLog "  Removidas OK  : $cntOK"
    GenLog "  Fallidas      : $cntFail"
    GenLog ""
    if ($cntOK -gt 0) { GenLog "[OK] $cntOK apps eliminadas/deshabilitadas exitosamente." }
    if ($cntFail -gt 0) {
        GenLog "[!]  $cntFail apps fallaron todos los metodos ADB."
        GenLog "[~]  Para esas apps: ve al equipo > Ajustes > Apps > selecciona la app > Desinstalar."
        GenLog "[~]  Si no aparece el boton Desinstalar, la app es del sistema y requiere root."
        GenLog "[~]  Opcion: usa AUTOROOT MAGISK y repite para remover del sistema."
    }
    GenLog "[~]  Reinicia el dispositivo para aplicar todos los cambios."
    GenLog "=============================================="

    $Global:lblStatus.Text = "  RNX TOOL PRO v2.3  |  DESINSTALACION OK: $cntOK  |  $model"
})

#==========================================================================
# G1 - INFORMACION Y REINICIO
#==========================================================================
$btnsG1[0].Add_Click({
    $btn=$btnsG1[0]; $btn.Enabled=$false; $btn.Text="LEYENDO..."
    [System.Windows.Forms.Application]::DoEvents()
    if ($Global:logGen) { $Global:logGen.Clear() }
    GenLog "[*] Iniciando lectura profunda..."
    if (-not (Check-ADB)) { $btn.Enabled=$true; $btn.Text="LEER INFO"; return }
    try {
        function SafeShellGen { param($cmd)
            $r = & adb shell $cmd 2>$null
            if ($null -eq $r) { return "" }
            if ($r -is [array]) { return ($r -join " ").Trim() }
            return $r.ToString().Trim()
        }
        function SafeAdbGen { param($cmd)
            $parts = $cmd -split " "
            $r = & adb @parts 2>$null
            if ($null -eq $r) { return "" }
            if ($r -is [array]) { return ($r -join " ").Trim() }
            return $r.ToString().Trim()
        }

        $brand    = (SafeShellGen "getprop ro.product.brand").ToUpper()
        $model    = SafeShellGen "getprop ro.product.model"
        $deviceId = (SafeShellGen "getprop ro.product.device").ToUpper()
        $modDevId = (SafeShellGen "getprop ro.product.mod_device").ToUpper()
        $devId    = if ($modDevId -ne "" -and $modDevId -ne $deviceId) { $modDevId } else { $deviceId }
        $modelFull = if ($devId -ne "" -and $devId -ne $model.ToUpper()) { "$model [$devId]" } else { $model }

        $android = SafeShellGen "getprop ro.build.version.release"
        $sdk     = SafeShellGen "getprop ro.build.version.sdk"
        $patch   = SafeShellGen "getprop ro.build.version.security_patch"
        $build   = SafeShellGen "getprop ro.build.display.id"
        $serial  = SafeAdbGen "get-serialno"
        $bootldr = SafeShellGen "getprop ro.boot.bootloader"
        $cpu     = Get-TechnicalCPU
        $frp1    = SafeShellGen "getprop ro.frp.pst"
        $oemLk   = SafeShellGen "getprop ro.boot.flash.locked"
        $root    = Detect-Root

        $ufsNode = SafeShellGen "ls /sys/class/ufs 2>/dev/null"
        $ufsDev  = SafeShellGen "ls /dev/block/sda 2>/dev/null"
        $ufsHost = SafeShellGen "ls /sys/bus/platform/drivers/ufshcd 2>/dev/null"
        $ufsType = SafeShellGen "getprop ro.boot.storage_type"
        $isUFS   = ($ufsNode -ne "" -or $ufsDev -ne "" -or $ufsHost -ne "" -or ($ufsType -imatch "ufs"))
        $storage = if ($isUFS) { "UFS" } else { "eMMC" }

        $memRaw = SafeShellGen "cat /proc/meminfo"
        $ramMB  = if ($memRaw -match "MemTotal:\s+(\d+)") { "$([math]::Round([int]$Matches[1]/1024)) MB" } else { "N/A" }

        $bat    = SafeShellGen "dumpsys battery"
        $batLvl = if ($bat -match "level: (\d+)") { "$($Matches[1])%" } else { "N/A" }
        $batSt  = if ($bat -match "status: (\d+)") { switch([int]$Matches[1]){2{"CARGANDO"}3{"DESCARGANDO"}5{"LLENA"}default{"N/A"}} } else { "N/A" }

        $imeiRaw = SafeShellGen "service call iphonesubinfo 1"
        $imei    = "UNKNOWN"
        if ($imeiRaw -match "[0-9]{15}") { $imei = $Matches[0] }
        elseif ($imeiRaw -match "Result: Parcel") {
            $digits = ($imeiRaw -replace "[^0-9]","")
            if ($digits.Length -ge 15) { $imei = $digits.Substring(0,15) }
        }

        $frpStr  = if ($frp1 -and $frp1 -ne "") { "PRESENT" } else { "NOT SET" }
        $oemStr  = if ($oemLk -eq "1") { "LOCKED" } else { "UNLOCKED" }
        $rootStr = if ($root -ne "NO ROOT") { "SI" } else { "NO" }

        GenLog ""; GenLog "=============================================="
        GenLog " INFO COMPLETA - $brand $modelFull"
        GenLog "=============================================="
        GenLog " MARCA   : $brand"
        GenLog " MODELO  : $modelFull"
        GenLog " ANDROID : $android  (SDK $sdk)"
        GenLog " PARCHE  : $patch"
        GenLog " BUILD   : $build"
        GenLog " BOOTLDR : $bootldr"
        GenLog " CPU     : $cpu"
        GenLog " RAM     : $ramMB"
        GenLog " STORAGE : $storage"
        GenLog " SERIAL  : $serial"
        GenLog " IMEI    : $imei"
        GenLog ""
        GenLog " ROOT    : $rootStr"
        GenLog " FRP     : $frpStr"
        GenLog " OEM     : $oemStr"
        GenLog " BATERIA : $batLvl  ($batSt)"
        GenLog ""

        if ($brand -match "SAMSUNG") {
            GenLog " --- SAMSUNG ---"
            $cscProp = SafeShellGen "getprop ro.csc.sales_code"
            if ($cscProp -eq "") { $cscProp = SafeShellGen "getprop ro.csc.country.code" }
            if ($cscProp -eq "") { $cscProp = SafeShellGen "getprop ro.product.csc" }
            if ($cscProp -ne "") { GenLog " CSC        : $cscProp - $(Get-CSCDecoded $cscProp)" }
            $kg   = SafeShellGen "getprop ro.boot.kg_state"
            $knox = SafeShellGen "getprop ro.boot.warranty_bit"
            if ($kg   -ne "") { GenLog " KG STATE   : $kg" }
            if ($knox -ne "") { GenLog " WARRANTY   : $knox" }
            GenLog " BINARIO    : $(Get-BinaryFromBuild $bootldr)"
            GenLog ""
        }
        GenLog "[OK] LECTURA COMPLETADA"

        try {
            $Global:lblDisp.Text    = "DISPOSITIVO : $brand"
            $Global:lblModel.Text   = "MODELO      : $modelFull"
            $Global:lblSerial.Text  = "SERIAL      : $serial"
            $Global:lblCPU.Text     = "CPU         : $cpu"
            $Global:lblStorage.Text = "STORAGE     : $storage"
            $Global:lblFRP.Text     = "FRP         : $frpStr"
            $Global:lblFRP.ForeColor = if ($frp1 -and $frp1 -ne "") { [System.Drawing.Color]::Red } else { [System.Drawing.Color]::Lime }
            $Global:lblRoot.Text    = "ROOT        : $rootStr"
            $Global:lblRoot.ForeColor = if ($root -ne "NO ROOT") { [System.Drawing.Color]::Lime } else { [System.Drawing.Color]::Red }
        } catch {}
    } catch { GenLog "[!] Error: $_" }
    $btn.Enabled=$true; $btn.Text="LEER INFO"
})

$btnsG1[1].Add_Click({
    $adbOk=[bool]((& adb devices 2>$null)|Where-Object{$_ -match "\t(device|recovery|sideload)"})
    $fbOk =[bool]((& fastboot devices 2>$null)|Where-Object{$_.Trim()})
    if (-not $adbOk -and -not $fbOk) { GenLog ""; GenLog "[!] Sin dispositivo ADB ni Fastboot."; return }

    $ctx=New-Object System.Windows.Forms.ContextMenuStrip
    $ctx.BackColor=[System.Drawing.Color]::FromArgb(28,28,28)
    $ctx.ForeColor=[System.Drawing.Color]::Cyan
    $ctx.Font=New-Object System.Drawing.Font("Segoe UI",9,[System.Drawing.FontStyle]::Bold)

    if ($adbOk) {
        $i1=$ctx.Items.Add("  ADB  ->  Sistema");     $i1.ForeColor=[System.Drawing.Color]::Cyan
        $i1.Add_Click({ GenLog "[*] ADB reboot sistema...";   & adb reboot 2>$null;            GenLog "[OK] Enviado." })
        $i2=$ctx.Items.Add("  ADB  ->  Recovery");    $i2.ForeColor=[System.Drawing.Color]::Orange
        $i2.Add_Click({ GenLog "[*] ADB reboot recovery...";  & adb reboot recovery 2>$null;   GenLog "[OK] Enviado." })
        $i3=$ctx.Items.Add("  ADB  ->  Fastboot");    $i3.ForeColor=[System.Drawing.Color]::Lime
        $i3.Add_Click({ GenLog "[*] ADB reboot fastboot...";  & adb reboot bootloader 2>$null; GenLog "[OK] Enviado." })
        $i4=$ctx.Items.Add("  ADB  ->  Download");    $i4.ForeColor=[System.Drawing.Color]::Magenta
        $i4.Add_Click({ GenLog "[*] ADB reboot download...";  & adb reboot download 2>$null;   GenLog "[OK] Enviado." })
        $i5=$ctx.Items.Add("  ADB  ->  Sideload");    $i5.ForeColor=[System.Drawing.Color]::FromArgb(255,200,0)
        $i5.Add_Click({ GenLog "[*] ADB reboot sideload...";  & adb reboot sideload 2>$null;   GenLog "[OK] Enviado." })
    }
    if ($fbOk) {
        if ($adbOk) { $ctx.Items.Add("-") | Out-Null }
        $i6=$ctx.Items.Add("  FB   ->  Sistema");     $i6.ForeColor=[System.Drawing.Color]::Cyan
        $i6.Add_Click({ GenLog "[*] Fastboot reboot...";           & fastboot reboot 2>$null;            GenLog "[OK] Enviado." })
        $i7=$ctx.Items.Add("  FB   ->  Recovery");    $i7.ForeColor=[System.Drawing.Color]::Orange
        $i7.Add_Click({ GenLog "[*] Fastboot reboot recovery...";  & fastboot reboot recovery 2>$null;   GenLog "[OK] Enviado." })
        $i8=$ctx.Items.Add("  FB   ->  Bootloader");  $i8.ForeColor=[System.Drawing.Color]::Lime
        $i8.Add_Click({ GenLog "[*] Fastboot reboot bootloader...";& fastboot reboot bootloader 2>$null; GenLog "[OK] Enviado." })
    }
    $ctx.Show($btnsG1[1].PointToScreen([System.Drawing.Point]::new(0,$btnsG1[1].Height)))
})

#==========================================================================
# G2 - MANEJO DE APPS
#==========================================================================

# ---- INSTALAR APK ----
$btnsG2[0].Add_Click({
    $btn=$btnsG2[0]; $btn.Enabled=$false; $btn.Text="ABRIENDO..."
    [System.Windows.Forms.Application]::DoEvents()
    GenLog ""; GenLog "=== INSTALAR APK ==="
    if (-not (Check-ADB)) { GenLog "[!] Sin ADB."; $btn.Enabled=$true; $btn.Text="INSTALAR APK"; return }

    $frmInst=New-Object System.Windows.Forms.Form; $frmInst.Text="INSTALAR APK  |  RNX TOOL PRO"
    $frmInst.ClientSize=New-Object System.Drawing.Size(620,480); $frmInst.BackColor=[System.Drawing.Color]::FromArgb(18,18,28)
    $frmInst.FormBorderStyle="FixedDialog"; $frmInst.StartPosition="CenterScreen"; $frmInst.TopMost=$true

    $lbHI=New-Object Windows.Forms.Label; $lbHI.Text="  INSTALAR APK - Opciones avanzadas"
    $lbHI.Location=New-Object System.Drawing.Point(0,0); $lbHI.Size=New-Object System.Drawing.Size(620,34)
    $lbHI.BackColor=[System.Drawing.Color]::FromArgb(0,140,60); $lbHI.ForeColor=[System.Drawing.Color]::White
    $lbHI.Font=New-Object System.Drawing.Font("Segoe UI",10,[System.Drawing.FontStyle]::Bold); $lbHI.TextAlign="MiddleLeft"; $frmInst.Controls.Add($lbHI)

    $chkReplace=New-Object Windows.Forms.CheckBox; $chkReplace.Text="Reemplazar si ya existe (-r)"; $chkReplace.Checked=$true
    $chkReplace.Location=New-Object System.Drawing.Point(14,44); $chkReplace.Size=New-Object System.Drawing.Size(300,22)
    $chkReplace.ForeColor=[System.Drawing.Color]::White; $chkReplace.Font=New-Object System.Drawing.Font("Segoe UI",9); $frmInst.Controls.Add($chkReplace)

    $chkGrant=New-Object Windows.Forms.CheckBox; $chkGrant.Text="Otorgar permisos en instalacion (-g)"
    $chkGrant.Location=New-Object System.Drawing.Point(14,68); $chkGrant.Size=New-Object System.Drawing.Size(300,22)
    $chkGrant.ForeColor=[System.Drawing.Color]::White; $chkGrant.Font=New-Object System.Drawing.Font("Segoe UI",9); $frmInst.Controls.Add($chkGrant)

    $chkTest=New-Object Windows.Forms.CheckBox; $chkTest.Text="Permitir APKs de prueba (-t)"
    $chkTest.Location=New-Object System.Drawing.Point(14,92); $chkTest.Size=New-Object System.Drawing.Size(300,22)
    $chkTest.ForeColor=[System.Drawing.Color]::White; $chkTest.Font=New-Object System.Drawing.Font("Segoe UI",9); $frmInst.Controls.Add($chkTest)

    $chkDown=New-Object Windows.Forms.CheckBox; $chkDown.Text="Permitir degradar version (--allow-version-downgrade)"
    $chkDown.Location=New-Object System.Drawing.Point(14,116); $chkDown.Size=New-Object System.Drawing.Size(400,22)
    $chkDown.ForeColor=[System.Drawing.Color]::White; $chkDown.Font=New-Object System.Drawing.Font("Segoe UI",9); $frmInst.Controls.Add($chkDown)

    $lbAPKs=New-Object Windows.Forms.Label; $lbAPKs.Text="APKs a instalar:"
    $lbAPKs.Location=New-Object System.Drawing.Point(14,148); $lbAPKs.Size=New-Object System.Drawing.Size(200,18)
    $lbAPKs.ForeColor=[System.Drawing.Color]::Cyan; $lbAPKs.Font=New-Object System.Drawing.Font("Segoe UI",8.5,[System.Drawing.FontStyle]::Bold); $frmInst.Controls.Add($lbAPKs)

    $lbxAPK=New-Object Windows.Forms.ListBox; $lbxAPK.SelectionMode="MultiExtended"
    $lbxAPK.Location=New-Object System.Drawing.Point(14,168); $lbxAPK.Size=New-Object System.Drawing.Size(480,190)
    $lbxAPK.BackColor=[System.Drawing.Color]::FromArgb(20,20,35); $lbxAPK.ForeColor=[System.Drawing.Color]::Lime
    $lbxAPK.Font=New-Object System.Drawing.Font("Consolas",8.5); $frmInst.Controls.Add($lbxAPK)
    $script:apkPaths=@{}

    $btnAdd=New-Object Windows.Forms.Button; $btnAdd.Text="+ AGREGAR"
    $btnAdd.Location=New-Object System.Drawing.Point(502,168); $btnAdd.Size=New-Object System.Drawing.Size(104,38)
    $btnAdd.FlatStyle="Flat"; $btnAdd.ForeColor=[System.Drawing.Color]::Lime
    $btnAdd.FlatAppearance.BorderColor=[System.Drawing.Color]::Lime; $btnAdd.BackColor=[System.Drawing.Color]::FromArgb(10,40,15)
    $btnAdd.Font=New-Object System.Drawing.Font("Segoe UI",8,[System.Drawing.FontStyle]::Bold); $frmInst.Controls.Add($btnAdd)
    $btnAdd.Add_Click({
        $fd=New-Object System.Windows.Forms.OpenFileDialog; $fd.Filter="APK (*.apk)|*.apk|Todos|*.*"; $fd.Multiselect=$true; $fd.Title="Selecciona APKs"
        if ($fd.ShowDialog() -ne "OK") { return }
        foreach ($f in $fd.FileNames) {
            $lbl="$([System.IO.Path]::GetFileName($f))  [$([math]::Round((Get-Item $f).Length/1MB,2)) MB]"
            if (-not $script:apkPaths.ContainsKey($lbl)) { $script:apkPaths[$lbl]=$f; $lbxAPK.Items.Add($lbl)|Out-Null }
        }
    })

    $btnDel=New-Object Windows.Forms.Button; $btnDel.Text="- QUITAR"
    $btnDel.Location=New-Object System.Drawing.Point(502,214); $btnDel.Size=New-Object System.Drawing.Size(104,38)
    $btnDel.FlatStyle="Flat"; $btnDel.ForeColor=[System.Drawing.Color]::OrangeRed
    $btnDel.FlatAppearance.BorderColor=[System.Drawing.Color]::OrangeRed; $btnDel.BackColor=[System.Drawing.Color]::FromArgb(40,10,10)
    $btnDel.Font=New-Object System.Drawing.Font("Segoe UI",8,[System.Drawing.FontStyle]::Bold); $frmInst.Controls.Add($btnDel)
    $btnDel.Add_Click({ $sel=@($lbxAPK.SelectedItems); foreach($s in $sel){$script:apkPaths.Remove($s);$lbxAPK.Items.Remove($s)} })

    $barI=New-Object Windows.Forms.ProgressBar; $barI.Location=New-Object System.Drawing.Point(14,368); $barI.Size=New-Object System.Drawing.Size(592,18)
    $barI.Minimum=0; $barI.Maximum=100; $barI.Value=0; $frmInst.Controls.Add($barI)

    $lbISt=New-Object Windows.Forms.Label; $lbISt.Text="Agrega APKs y pulsa INSTALAR"
    $lbISt.Location=New-Object System.Drawing.Point(14,390); $lbISt.Size=New-Object System.Drawing.Size(592,18)
    $lbISt.ForeColor=[System.Drawing.Color]::FromArgb(140,140,160); $lbISt.Font=New-Object System.Drawing.Font("Consolas",8); $frmInst.Controls.Add($lbISt)

    $btnInstAll=New-Object Windows.Forms.Button; $btnInstAll.Text="INSTALAR TODOS"
    $btnInstAll.Location=New-Object System.Drawing.Point(14,416); $btnInstAll.Size=New-Object System.Drawing.Size(280,40)
    $btnInstAll.FlatStyle="Flat"; $btnInstAll.ForeColor=[System.Drawing.Color]::Lime
    $btnInstAll.FlatAppearance.BorderColor=[System.Drawing.Color]::Lime; $btnInstAll.BackColor=[System.Drawing.Color]::FromArgb(10,40,15)
    $btnInstAll.Font=New-Object System.Drawing.Font("Segoe UI",9,[System.Drawing.FontStyle]::Bold); $frmInst.Controls.Add($btnInstAll)
    $btnInstAll.Add_Click({
        if ($lbxAPK.Items.Count -eq 0) { [System.Windows.Forms.MessageBox]::Show("Agrega al menos un APK.","Aviso","OK","Warning")|Out-Null; return }
        $flags=@(); if($chkReplace.Checked){$flags+="-r"}; if($chkGrant.Checked){$flags+="-g"}
        if($chkTest.Checked){$flags+="-t"}; if($chkDown.Checked){$flags+="--allow-version-downgrade"}
        $btnInstAll.Enabled=$false; $barI.Value=0; $ok=0; $fail=0; $total=$lbxAPK.Items.Count
        GenLog ""; GenLog "[~] Instalando $total APK(s). Flags: $($flags -join ' ')"
        for ($i=0;$i -lt $lbxAPK.Items.Count;$i++) {
            $lbl=$lbxAPK.Items[$i]; $path=$script:apkPaths[$lbl]
            $lbISt.Text="[$($i+1)/$total] $([System.IO.Path]::GetFileName($path))"; [System.Windows.Forms.Application]::DoEvents()
            $rc=(& adb install @flags "$path" 2>&1) -join ""
            if ($rc -imatch "Success") { GenLog " [OK] $([System.IO.Path]::GetFileName($path))"; $ok++ }
            else { $m=if($rc -match "INSTALL_FAILED_([A-Z_]+)"){$Matches[1]}else{$rc.Trim()}; GenLog " [!] $([System.IO.Path]::GetFileName($path)): $m"; $fail++ }
            $barI.Value=[int](($i+1)/$total*100)
        }
        $lbISt.Text="Listo: $ok instalados / $fail fallidos"; GenLog "[+] $ok OK / $fail fallidos"
        $btnInstAll.Enabled=$true
    })

    $btnCerInst=New-Object Windows.Forms.Button; $btnCerInst.Text="CERRAR"
    $btnCerInst.Location=New-Object System.Drawing.Point(320,416); $btnCerInst.Size=New-Object System.Drawing.Size(286,40)
    $btnCerInst.FlatStyle="Flat"; $btnCerInst.ForeColor=[System.Drawing.Color]::Gray
    $btnCerInst.FlatAppearance.BorderColor=[System.Drawing.Color]::FromArgb(70,70,70); $btnCerInst.BackColor=[System.Drawing.Color]::FromArgb(28,28,28)
    $btnCerInst.Font=New-Object System.Drawing.Font("Segoe UI",9,[System.Drawing.FontStyle]::Bold); $frmInst.Controls.Add($btnCerInst)
    $btnCerInst.Add_Click({ $frmInst.Close() })

    $frmInst.Add_FormClosed({ $btn.Enabled=$true; $btn.Text="INSTALAR APK" })
    $frmInst.ShowDialog() | Out-Null
})

# ---- DESINSTALAR APK ----
$btnsG2[1].Add_Click({
    $btn=$btnsG2[1]; $btn.Enabled=$false; $btn.Text="ABRIENDO..."
    [System.Windows.Forms.Application]::DoEvents()
    GenLog ""; GenLog "=== DESINSTALAR APK ==="
    if (-not (Check-ADB)) { GenLog "[!] Sin ADB."; $btn.Enabled=$true; $btn.Text="DESINSTALAR APK"; return }

    $frmDes=New-Object System.Windows.Forms.Form; $frmDes.Text="DESINSTALAR APK  |  RNX TOOL PRO"
    $frmDes.ClientSize=New-Object System.Drawing.Size(620,500); $frmDes.BackColor=[System.Drawing.Color]::FromArgb(18,18,28)
    $frmDes.FormBorderStyle="FixedDialog"; $frmDes.StartPosition="CenterScreen"; $frmDes.TopMost=$true

    $lbHD=New-Object Windows.Forms.Label; $lbHD.Text="  DESINSTALAR APK - Opciones avanzadas"
    $lbHD.Location=New-Object System.Drawing.Point(0,0); $lbHD.Size=New-Object System.Drawing.Size(620,34)
    $lbHD.BackColor=[System.Drawing.Color]::FromArgb(160,40,0); $lbHD.ForeColor=[System.Drawing.Color]::White
    $lbHD.Font=New-Object System.Drawing.Font("Segoe UI",10,[System.Drawing.FontStyle]::Bold); $lbHD.TextAlign="MiddleLeft"; $frmDes.Controls.Add($lbHD)

    $chkKeep=New-Object Windows.Forms.CheckBox; $chkKeep.Text="Conservar datos (-k)"
    $chkKeep.Location=New-Object System.Drawing.Point(14,44); $chkKeep.Size=New-Object System.Drawing.Size(280,22)
    $chkKeep.ForeColor=[System.Drawing.Color]::White; $chkKeep.Font=New-Object System.Drawing.Font("Segoe UI",9); $frmDes.Controls.Add($chkKeep)

    $chkU0=New-Object Windows.Forms.CheckBox; $chkU0.Text="Solo usuario actual (--user 0)"
    $chkU0.Location=New-Object System.Drawing.Point(14,68); $chkU0.Size=New-Object System.Drawing.Size(280,22)
    $chkU0.ForeColor=[System.Drawing.Color]::White; $chkU0.Font=New-Object System.Drawing.Font("Segoe UI",9); $frmDes.Controls.Add($chkU0)

    $lbSrch=New-Object Windows.Forms.Label; $lbSrch.Text="Buscar:"
    $lbSrch.Location=New-Object System.Drawing.Point(14,104); $lbSrch.Size=New-Object System.Drawing.Size(60,22)
    $lbSrch.ForeColor=[System.Drawing.Color]::Cyan; $lbSrch.Font=New-Object System.Drawing.Font("Segoe UI",8.5,[System.Drawing.FontStyle]::Bold); $frmDes.Controls.Add($lbSrch)

    $txSrch=New-Object Windows.Forms.TextBox; $txSrch.Location=New-Object System.Drawing.Point(80,102); $txSrch.Size=New-Object System.Drawing.Size(340,24)
    $txSrch.BackColor=[System.Drawing.Color]::FromArgb(28,28,45); $txSrch.ForeColor=[System.Drawing.Color]::White
    $txSrch.BorderStyle="FixedSingle"; $txSrch.Font=New-Object System.Drawing.Font("Consolas",9); $frmDes.Controls.Add($txSrch)

    $btnBusD=New-Object Windows.Forms.Button; $btnBusD.Text="BUSCAR"
    $btnBusD.Location=New-Object System.Drawing.Point(428,100); $btnBusD.Size=New-Object System.Drawing.Size(170,28)
    $btnBusD.FlatStyle="Flat"; $btnBusD.ForeColor=[System.Drawing.Color]::Cyan
    $btnBusD.FlatAppearance.BorderColor=[System.Drawing.Color]::Cyan; $btnBusD.BackColor=[System.Drawing.Color]::FromArgb(10,30,45)
    $btnBusD.Font=New-Object System.Drawing.Font("Segoe UI",8,[System.Drawing.FontStyle]::Bold); $frmDes.Controls.Add($btnBusD)

    $lbxPkgs=New-Object Windows.Forms.ListBox; $lbxPkgs.SelectionMode="MultiExtended"
    $lbxPkgs.Location=New-Object System.Drawing.Point(14,136); $lbxPkgs.Size=New-Object System.Drawing.Size(592,240)
    $lbxPkgs.BackColor=[System.Drawing.Color]::FromArgb(20,20,35); $lbxPkgs.ForeColor=[System.Drawing.Color]::OrangeRed
    $lbxPkgs.Font=New-Object System.Drawing.Font("Consolas",8.5); $frmDes.Controls.Add($lbxPkgs)

    $lbDSt=New-Object Windows.Forms.Label; $lbDSt.Text="Busca un paquete o deja vacio para ver todos"
    $lbDSt.Location=New-Object System.Drawing.Point(14,382); $lbDSt.Size=New-Object System.Drawing.Size(592,18)
    $lbDSt.ForeColor=[System.Drawing.Color]::FromArgb(140,140,160); $lbDSt.Font=New-Object System.Drawing.Font("Consolas",8); $frmDes.Controls.Add($lbDSt)

    $btnBusD.Add_Click({
        $lbxPkgs.Items.Clear(); $lbDSt.Text="Buscando..."; [System.Windows.Forms.Application]::DoEvents()
        $filtroD=$txSrch.Text.Trim()
        $rawD=(& adb shell pm list packages 2>$null)|Where-Object{$_ -match "^package:"}
        $pkgsD=$rawD|ForEach-Object{$_ -replace "^package:",""} | Sort-Object
        if ($filtroD) { $pkgsD=$pkgsD|Where-Object{$_ -imatch $filtroD} }
        foreach ($p in $pkgsD) { $lbxPkgs.Items.Add($p.Trim())|Out-Null }
        $lbDSt.Text="$($lbxPkgs.Items.Count) paquetes"
    })

    $btnDesInst=New-Object Windows.Forms.Button; $btnDesInst.Text="DESINSTALAR SELECCIONADOS"
    $btnDesInst.Location=New-Object System.Drawing.Point(14,408); $btnDesInst.Size=New-Object System.Drawing.Size(380,42)
    $btnDesInst.FlatStyle="Flat"; $btnDesInst.ForeColor=[System.Drawing.Color]::OrangeRed
    $btnDesInst.FlatAppearance.BorderColor=[System.Drawing.Color]::OrangeRed; $btnDesInst.BackColor=[System.Drawing.Color]::FromArgb(40,10,10)
    $btnDesInst.Font=New-Object System.Drawing.Font("Segoe UI",9,[System.Drawing.FontStyle]::Bold); $frmDes.Controls.Add($btnDesInst)
    $btnDesInst.Add_Click({
        $sel=@($lbxPkgs.SelectedItems)
        if ($sel.Count -eq 0) { [System.Windows.Forms.MessageBox]::Show("Selecciona al menos un paquete.","Aviso","OK","Warning")|Out-Null; return }
        $conf=[System.Windows.Forms.MessageBox]::Show("Desinstalar $($sel.Count) paquete(s)?`n`n$($sel -join "`n")","CONFIRMAR","YesNo","Warning")
        if ($conf -ne "Yes") { return }
        $flags3=@(); if($chkKeep.Checked){$flags3+="-k"}; if($chkU0.Checked){$flags3+="--user","0"}
        $ok=0; $fail=0
        foreach ($pkg in $sel) {
            $lbDSt.Text="Desinstalando: $pkg"; [System.Windows.Forms.Application]::DoEvents()
            $rc=(& adb shell pm uninstall @flags3 $pkg 2>&1)-join""
            if ($rc -imatch "Success") { GenLog " [OK] $pkg"; $ok++; $lbxPkgs.Items.Remove($pkg) }
            else { GenLog " [!] ${pkg}: $($rc.Trim())"; $fail++ }
        }
        $lbDSt.Text="Listo: $ok OK / $fail fallidos"; GenLog "[+] $ok OK / $fail fallidos"
    })

    $btnCerDes=New-Object Windows.Forms.Button; $btnCerDes.Text="CERRAR"
    $btnCerDes.Location=New-Object System.Drawing.Point(406,408); $btnCerDes.Size=New-Object System.Drawing.Size(200,42)
    $btnCerDes.FlatStyle="Flat"; $btnCerDes.ForeColor=[System.Drawing.Color]::Gray
    $btnCerDes.FlatAppearance.BorderColor=[System.Drawing.Color]::FromArgb(70,70,70); $btnCerDes.BackColor=[System.Drawing.Color]::FromArgb(28,28,28)
    $btnCerDes.Font=New-Object System.Drawing.Font("Segoe UI",9,[System.Drawing.FontStyle]::Bold); $frmDes.Controls.Add($btnCerDes)
    $btnCerDes.Add_Click({ $frmDes.Close() })

    $frmDes.Add_FormClosed({ $btn.Enabled=$true; $btn.Text="DESINSTALAR APK" })
    $frmDes.ShowDialog() | Out-Null
})

# ---- ADMIN APPS ----
$btnsG2[2].Add_Click({
    $btn=$btnsG2[2]; $btn.Enabled=$false; $btn.Text="CARGANDO..."
    [System.Windows.Forms.Application]::DoEvents()
    GenLog ""; GenLog "=== ADMIN APPS ==="
    if (-not (Check-ADB)) { GenLog "[!] Sin ADB."; $btn.Enabled=$true; $btn.Text="ADMIN APPS"; return }

    $frmAA=New-Object System.Windows.Forms.Form; $frmAA.Text="ADMINISTRADOR DE APPS  |  RNX TOOL PRO"
    $frmAA.ClientSize=New-Object System.Drawing.Size(820,570); $frmAA.BackColor=[System.Drawing.Color]::FromArgb(18,18,28)
    $frmAA.FormBorderStyle="Sizable"; $frmAA.StartPosition="CenterScreen"; $frmAA.TopMost=$true

    $lbHAA=New-Object Windows.Forms.Label; $lbHAA.Text="  ADMINISTRADOR DE APPS"
    $lbHAA.Location=New-Object System.Drawing.Point(0,0); $lbHAA.Size=New-Object System.Drawing.Size(820,34)
    $lbHAA.BackColor=[System.Drawing.Color]::FromArgb(20,60,20); $lbHAA.ForeColor=[System.Drawing.Color]::Lime
    $lbHAA.Font=New-Object System.Drawing.Font("Segoe UI",10,[System.Drawing.FontStyle]::Bold); $lbHAA.TextAlign="MiddleLeft"; $frmAA.Controls.Add($lbHAA)

    $pnlTopAA=New-Object Windows.Forms.Panel; $pnlTopAA.Location=New-Object System.Drawing.Point(0,34); $pnlTopAA.Size=New-Object System.Drawing.Size(820,40)
    $pnlTopAA.BackColor=[System.Drawing.Color]::FromArgb(25,25,35); $frmAA.Controls.Add($pnlTopAA)

    $txFAA=New-Object Windows.Forms.TextBox; $txFAA.Location=New-Object System.Drawing.Point(8,9); $txFAA.Size=New-Object System.Drawing.Size(240,22)
    $txFAA.BackColor=[System.Drawing.Color]::FromArgb(35,35,50); $txFAA.ForeColor=[System.Drawing.Color]::White
    $txFAA.BorderStyle="FixedSingle"; $txFAA.Font=New-Object System.Drawing.Font("Segoe UI",9); $pnlTopAA.Controls.Add($txFAA)

    $cbTipoAA=New-Object Windows.Forms.ComboBox; $cbTipoAA.Location=New-Object System.Drawing.Point(256,9); $cbTipoAA.Size=New-Object System.Drawing.Size(150,22)
    $cbTipoAA.DropDownStyle="DropDownList"; $cbTipoAA.BackColor=[System.Drawing.Color]::FromArgb(35,35,50); $cbTipoAA.ForeColor=[System.Drawing.Color]::White
    $cbTipoAA.Font=New-Object System.Drawing.Font("Segoe UI",9)
    @("Todas","Solo usuario","Solo sistema","Deshabilitadas")|ForEach-Object{$cbTipoAA.Items.Add($_)|Out-Null}
    $cbTipoAA.SelectedIndex=0; $pnlTopAA.Controls.Add($cbTipoAA)

    $btnRefAA=New-Object Windows.Forms.Button; $btnRefAA.Text="ACTUALIZAR"
    $btnRefAA.Location=New-Object System.Drawing.Point(414,7); $btnRefAA.Size=New-Object System.Drawing.Size(110,26)
    $btnRefAA.FlatStyle="Flat"; $btnRefAA.ForeColor=[System.Drawing.Color]::Lime
    $btnRefAA.FlatAppearance.BorderColor=[System.Drawing.Color]::Lime; $btnRefAA.BackColor=[System.Drawing.Color]::FromArgb(10,35,10)
    $btnRefAA.Font=New-Object System.Drawing.Font("Segoe UI",8,[System.Drawing.FontStyle]::Bold); $pnlTopAA.Controls.Add($btnRefAA)

    $lbCntAA=New-Object Windows.Forms.Label; $lbCntAA.Location=New-Object System.Drawing.Point(534,11); $lbCntAA.Size=New-Object System.Drawing.Size(260,18)
    $lbCntAA.ForeColor=[System.Drawing.Color]::FromArgb(120,120,140); $lbCntAA.Font=New-Object System.Drawing.Font("Segoe UI",8.5); $pnlTopAA.Controls.Add($lbCntAA)

    $gridAA=New-Object System.Windows.Forms.DataGridView
    $gridAA.Location=New-Object System.Drawing.Point(0,74); $gridAA.Size=New-Object System.Drawing.Size(820,400)
    $gridAA.BackgroundColor=[System.Drawing.Color]::FromArgb(20,20,30); $gridAA.ForeColor=[System.Drawing.Color]::White
    $gridAA.GridColor=[System.Drawing.Color]::FromArgb(45,45,55)
    $gridAA.ColumnHeadersDefaultCellStyle.BackColor=[System.Drawing.Color]::FromArgb(35,35,50)
    $gridAA.ColumnHeadersDefaultCellStyle.ForeColor=[System.Drawing.Color]::Lime
    $gridAA.ColumnHeadersDefaultCellStyle.Font=New-Object System.Drawing.Font("Segoe UI",8.5,[System.Drawing.FontStyle]::Bold)
    $gridAA.DefaultCellStyle.BackColor=[System.Drawing.Color]::FromArgb(22,22,34)
    $gridAA.DefaultCellStyle.ForeColor=[System.Drawing.Color]::White
    $gridAA.DefaultCellStyle.SelectionBackColor=[System.Drawing.Color]::FromArgb(0,80,40)
    $gridAA.DefaultCellStyle.Font=New-Object System.Drawing.Font("Consolas",8.5)
    $gridAA.SelectionMode="FullRowSelect"; $gridAA.MultiSelect=$true; $gridAA.ReadOnly=$true
    $gridAA.AllowUserToAddRows=$false; $gridAA.RowHeadersVisible=$false
    $gridAA.AutoSizeColumnsMode="Fill"; $gridAA.Anchor="Top,Left,Right,Bottom"
    $frmAA.Controls.Add($gridAA)

    $pnlBotAA=New-Object Windows.Forms.Panel; $pnlBotAA.Location=New-Object System.Drawing.Point(0,476); $pnlBotAA.Size=New-Object System.Drawing.Size(820,60)
    $pnlBotAA.BackColor=[System.Drawing.Color]::FromArgb(25,25,35); $frmAA.Controls.Add($pnlBotAA)

    function MkBA($t,$c,$x){
        $b=New-Object Windows.Forms.Button; $b.Text=$t
        $b.Location=New-Object System.Drawing.Point($x,12); $b.Size=New-Object System.Drawing.Size(150,36)
        $b.FlatStyle="Flat"; $b.ForeColor=$c; $b.FlatAppearance.BorderColor=$c
        $b.BackColor=[System.Drawing.Color]::FromArgb(28,28,28)
        $b.Font=New-Object System.Drawing.Font("Segoe UI",7.5,[System.Drawing.FontStyle]::Bold)
        $pnlBotAA.Controls.Add($b); return $b
    }
    $btnCC2  = MkBA "LIMPIAR CACHE"   ([System.Drawing.Color]::Cyan)       6
    $btnCD2  = MkBA "LIMPIAR DATOS"   ([System.Drawing.Color]::Orange)   164
    $btnDis2 = MkBA "DESHABILITAR"    ([System.Drawing.Color]::OrangeRed) 322
    $btnEn2  = MkBA "HABILITAR"       ([System.Drawing.Color]::Lime)      480
    $btnCerAA= MkBA "CERRAR"          ([System.Drawing.Color]::Gray)      638

    function LoadApps2 {
        $gridAA.Rows.Clear(); $gridAA.Columns.Clear()
        foreach ($col in @("Paquete","Tipo","Estado")) { $gridAA.Columns.Add($col,$col)|Out-Null }
        $filtroAA=$txFAA.Text.Trim()
        $tipoAA=$cbTipoAA.SelectedItem.ToString()
        $lbCntAA.Text="Cargando..."; [System.Windows.Forms.Application]::DoEvents()

        # Obtener todas las listas de una sola vez (rapido, sin du -sh por app)
        $rawAll  =(& adb shell pm list packages    2>$null)|Where-Object{$_ -match "^package:"}|ForEach-Object{$_ -replace "^package:",""}
        $rawSys  =(& adb shell pm list packages -s 2>$null)|Where-Object{$_ -match "^package:"}|ForEach-Object{$_ -replace "^package:",""}
        $rawDis  =(& adb shell pm list packages -d 2>$null)|Where-Object{$_ -match "^package:"}|ForEach-Object{$_ -replace "^package:",""}

        $setSys = [System.Collections.Generic.HashSet[string]]($rawSys | ForEach-Object { $_.Trim() })
        $setDis = [System.Collections.Generic.HashSet[string]]($rawDis | ForEach-Object { $_.Trim() })

        $pkgsAA = switch ($tipoAA) {
            "Solo usuario"     { $rawAll | Where-Object { -not $setSys.Contains($_.Trim()) } }
            "Solo sistema"     { $rawAll | Where-Object { $setSys.Contains($_.Trim()) } }
            "Deshabilitadas"   { $rawAll | Where-Object { $setDis.Contains($_.Trim()) } }
            default            { $rawAll }
        }
        $pkgsAA = $pkgsAA | ForEach-Object { $_.Trim() } | Sort-Object
        if ($filtroAA -and $filtroAA -ne "") { $pkgsAA = $pkgsAA | Where-Object { $_ -imatch $filtroAA } }

        foreach ($p in $pkgsAA) {
            $tp=if($setSys.Contains($p)){"Sistema"}else{"Usuario"}
            $st=if($setDis.Contains($p)){"Deshabilitada"}else{"Activa"}
            $gridAA.Rows.Add($p,$tp,$st)|Out-Null
            $row=$gridAA.Rows[$gridAA.Rows.Count-1]
            if ($st -eq "Deshabilitada") { $row.DefaultCellStyle.ForeColor=[System.Drawing.Color]::FromArgb(120,120,120) }
            elseif ($tp -eq "Sistema")   { $row.DefaultCellStyle.ForeColor=[System.Drawing.Color]::FromArgb(255,200,100) }
        }
        $lbCntAA.Text="$($pkgsAA.Count) apps"
    }

    $btnRefAA.Add_Click({ LoadApps2 })
    # TextChanged dispararia en cada tecla pulsada cargando todo el grid - solo buscar al presionar Enter o pulsar ACTUALIZAR
    $txFAA.Add_KeyDown({ if ($_.KeyCode -eq [System.Windows.Forms.Keys]::Return) { LoadApps2 } })
    $cbTipoAA.Add_SelectedIndexChanged({ LoadApps2 })

    $btnCC2.Add_Click({
        foreach ($row in @($gridAA.SelectedRows)) {
            $pkg=$row.Cells[0].Value; $rc=(& adb shell pm clear $pkg 2>&1)-join""
            if($rc -imatch "Success"){GenLog " [OK] Cache limpiada: ${pkg}"}else{GenLog " [!] ${pkg}: $rc"}
        }
    })
    $btnCD2.Add_Click({
        $sel4=@($gridAA.SelectedRows|ForEach-Object{$_.Cells[0].Value}); if($sel4.Count -eq 0){return}
        $c3=[System.Windows.Forms.MessageBox]::Show("Limpiar DATOS de $($sel4.Count) app(s)?`nSe borran configuracion y datos.","CONFIRMAR","YesNo","Warning")
        if($c3 -ne "Yes"){return}
        foreach($pkg in $sel4){$rc=(& adb shell pm clear $pkg 2>&1)-join"";if($rc -imatch "Success"){GenLog " [OK] Datos: ${pkg}"}else{GenLog " [!] ${pkg}: $rc"}}
    })
    $btnDis2.Add_Click({
        foreach($row in @($gridAA.SelectedRows)){$pkg=$row.Cells[0].Value;(& adb shell pm disable-user --user 0 $pkg 2>&1)|Out-Null;GenLog " [~] Deshabilitado: $pkg"}
        LoadApps2
    })
    $btnEn2.Add_Click({
        foreach($row in @($gridAA.SelectedRows)){$pkg=$row.Cells[0].Value;(& adb shell pm enable $pkg 2>&1)|Out-Null;GenLog " [~] Habilitado: $pkg"}
        LoadApps2
    })
    $btnCerAA.Add_Click({ $frmAA.Close() })

    LoadApps2
    $frmAA.Add_FormClosed({ $btn.Enabled=$true; $btn.Text="ADMIN APPS" })
    $frmAA.ShowDialog() | Out-Null
})

# ---- EXTRAER APPS ----
$btnsG2[3].Add_Click({
    $btn=$btnsG2[3]; $btn.Enabled=$false; $btn.Text="ABRIENDO..."
    [System.Windows.Forms.Application]::DoEvents()
    GenLog ""; GenLog "=== EXTRAER APPS ==="
    if (-not (Check-ADB)) { GenLog "[!] Sin ADB."; $btn.Enabled=$true; $btn.Text="EXTRAER APPS"; return }

    $frmExtr=New-Object System.Windows.Forms.Form; $frmExtr.Text="EXTRAER APPS  |  RNX TOOL PRO"
    $frmExtr.ClientSize=New-Object System.Drawing.Size(660,520); $frmExtr.BackColor=[System.Drawing.Color]::FromArgb(18,18,28)
    $frmExtr.FormBorderStyle="FixedDialog"; $frmExtr.StartPosition="CenterScreen"; $frmExtr.TopMost=$true

    $lbHE=New-Object Windows.Forms.Label; $lbHE.Text="  EXTRAER APPS (APK) DEL DISPOSITIVO"
    $lbHE.Location=New-Object System.Drawing.Point(0,0); $lbHE.Size=New-Object System.Drawing.Size(660,34)
    $lbHE.BackColor=[System.Drawing.Color]::FromArgb(80,60,0); $lbHE.ForeColor=[System.Drawing.Color]::White
    $lbHE.Font=New-Object System.Drawing.Font("Segoe UI",10,[System.Drawing.FontStyle]::Bold); $lbHE.TextAlign="MiddleLeft"; $frmExtr.Controls.Add($lbHE)

    $txFE=New-Object Windows.Forms.TextBox; $txFE.Location=New-Object System.Drawing.Point(14,44); $txFE.Size=New-Object System.Drawing.Size(330,24)
    $txFE.BackColor=[System.Drawing.Color]::FromArgb(28,28,45); $txFE.ForeColor=[System.Drawing.Color]::White
    $txFE.BorderStyle="FixedSingle"; $txFE.Font=New-Object System.Drawing.Font("Consolas",9); $txFE.Text="Buscar paquete..."; $frmExtr.Controls.Add($txFE)
    $txFE.Add_GotFocus({if($txFE.Text -eq "Buscar paquete..."){$txFE.Text=""}})

    $btnBusE=New-Object Windows.Forms.Button; $btnBusE.Text="BUSCAR"
    $btnBusE.Location=New-Object System.Drawing.Point(352,42); $btnBusE.Size=New-Object System.Drawing.Size(140,28)
    $btnBusE.FlatStyle="Flat"; $btnBusE.ForeColor=[System.Drawing.Color]::FromArgb(255,200,60)
    $btnBusE.FlatAppearance.BorderColor=[System.Drawing.Color]::FromArgb(255,200,60); $btnBusE.BackColor=[System.Drawing.Color]::FromArgb(40,32,0)
    $btnBusE.Font=New-Object System.Drawing.Font("Segoe UI",8,[System.Drawing.FontStyle]::Bold); $frmExtr.Controls.Add($btnBusE)

    $lbCntE=New-Object Windows.Forms.Label; $lbCntE.Location=New-Object System.Drawing.Point(500,46); $lbCntE.Size=New-Object System.Drawing.Size(150,18)
    $lbCntE.ForeColor=[System.Drawing.Color]::FromArgb(120,120,140); $lbCntE.Font=New-Object System.Drawing.Font("Segoe UI",8); $frmExtr.Controls.Add($lbCntE)

    $lbxE=New-Object Windows.Forms.ListBox; $lbxE.SelectionMode="MultiExtended"
    $lbxE.Location=New-Object System.Drawing.Point(14,78); $lbxE.Size=New-Object System.Drawing.Size(632,290)
    $lbxE.BackColor=[System.Drawing.Color]::FromArgb(20,20,35); $lbxE.ForeColor=[System.Drawing.Color]::FromArgb(255,200,60)
    $lbxE.Font=New-Object System.Drawing.Font("Consolas",8.5); $frmExtr.Controls.Add($lbxE)
    $script:pkgMap2=@{}

    $btnBusE.Add_Click({
        $lbxE.Items.Clear(); $script:pkgMap2.Clear(); $lbCntE.Text="Cargando..."; [System.Windows.Forms.Application]::DoEvents()
        $fE=$txFE.Text.Trim(); if($fE -eq "Buscar paquete..."){$fE=""}
        $rawE2=(& adb shell pm list packages -f 2>$null)|Where-Object{$_ -match "^package:"}
        foreach ($line in $rawE2) {
            if ($line -match "^package:(.+)=(.+)$") {
                $apkP=$Matches[1]; $pkgN=$Matches[2].Trim()
                if ($fE -and $pkgN -notmatch [regex]::Escape($fE)) { continue }
                $script:pkgMap2[$pkgN]=$apkP; $lbxE.Items.Add($pkgN)|Out-Null
            }
        }
        $lbCntE.Text="$($lbxE.Items.Count) apps"
    })

    $lbDstE=New-Object Windows.Forms.Label; $lbDstE.Text="Destino:"
    $lbDstE.Location=New-Object System.Drawing.Point(14,380); $lbDstE.Size=New-Object System.Drawing.Size(70,22)
    $lbDstE.ForeColor=[System.Drawing.Color]::Cyan; $lbDstE.Font=New-Object System.Drawing.Font("Segoe UI",8.5,[System.Drawing.FontStyle]::Bold); $frmExtr.Controls.Add($lbDstE)

    $txDstE=New-Object Windows.Forms.TextBox; $txDstE.Location=New-Object System.Drawing.Point(90,378); $txDstE.Size=New-Object System.Drawing.Size(440,24)
    $txDstE.BackColor=[System.Drawing.Color]::FromArgb(28,28,45); $txDstE.ForeColor=[System.Drawing.Color]::White
    $txDstE.BorderStyle="FixedSingle"; $txDstE.Font=New-Object System.Drawing.Font("Consolas",8.5)
    $txDstE.Text=Join-Path $env:USERPROFILE "Desktop\APKs_Extraidos"; $frmExtr.Controls.Add($txDstE)

    $btnDotE=New-Object Windows.Forms.Button; $btnDotE.Text="..."
    $btnDotE.Location=New-Object System.Drawing.Point(538,376); $btnDotE.Size=New-Object System.Drawing.Size(40,28)
    $btnDotE.FlatStyle="Flat"; $btnDotE.ForeColor=[System.Drawing.Color]::White; $btnDotE.BackColor=[System.Drawing.Color]::FromArgb(35,35,50)
    $btnDotE.FlatAppearance.BorderColor=[System.Drawing.Color]::FromArgb(80,80,100); $frmExtr.Controls.Add($btnDotE)
    $btnDotE.Add_Click({ $fbE=New-Object System.Windows.Forms.FolderBrowserDialog; if($fbE.ShowDialog() -eq "OK"){$txDstE.Text=$fbE.SelectedPath} })

    $barE=New-Object Windows.Forms.ProgressBar; $barE.Location=New-Object System.Drawing.Point(14,412); $barE.Size=New-Object System.Drawing.Size(632,18)
    $barE.Minimum=0; $barE.Maximum=100; $barE.Value=0; $frmExtr.Controls.Add($barE)

    $lbStE=New-Object Windows.Forms.Label; $lbStE.Text="Selecciona apps y pulsa EXTRAER"
    $lbStE.Location=New-Object System.Drawing.Point(14,434); $lbStE.Size=New-Object System.Drawing.Size(632,18)
    $lbStE.ForeColor=[System.Drawing.Color]::FromArgb(140,140,160); $lbStE.Font=New-Object System.Drawing.Font("Consolas",8); $frmExtr.Controls.Add($lbStE)

    $btnExtr=New-Object Windows.Forms.Button; $btnExtr.Text="EXTRAER SELECCIONADOS"
    $btnExtr.Location=New-Object System.Drawing.Point(14,458); $btnExtr.Size=New-Object System.Drawing.Size(380,42)
    $btnExtr.FlatStyle="Flat"; $btnExtr.ForeColor=[System.Drawing.Color]::FromArgb(255,200,60)
    $btnExtr.FlatAppearance.BorderColor=[System.Drawing.Color]::FromArgb(255,200,60); $btnExtr.BackColor=[System.Drawing.Color]::FromArgb(40,32,0)
    $btnExtr.Font=New-Object System.Drawing.Font("Segoe UI",9,[System.Drawing.FontStyle]::Bold); $frmExtr.Controls.Add($btnExtr)
    $btnExtr.Add_Click({
        $sel5=@($lbxE.SelectedItems); if($sel5.Count -eq 0){[System.Windows.Forms.MessageBox]::Show("Selecciona al menos una app.","Aviso","OK","Warning")|Out-Null;return}
        $dst=$txDstE.Text.Trim(); if(-not $dst){$dst=Join-Path $env:USERPROFILE "Desktop\APKs_Extraidos"}
        New-Item $dst -ItemType Directory -Force|Out-Null
        $btnExtr.Enabled=$false; $barE.Value=0; $ok=0; $fail=0; $tot=$sel5.Count
        GenLog ""; GenLog "[~] Extrayendo $tot apps a: $dst"
        for($i5=0;$i5 -lt $sel5.Count;$i5++){
            $pkg5=$sel5[$i5]; $apkS=$script:pkgMap2[$pkg5]
            $lbStE.Text="[$($i5+1)/$tot] $pkg5"; [System.Windows.Forms.Application]::DoEvents()
            $dstF=Join-Path $dst "$pkg5.apk"
            $rc5=(& adb pull "$apkS" "$dstF" 2>&1)-join""
            if(Test-Path $dstF){GenLog " [OK] ${pkg5}";$ok++}else{GenLog " [!] ${pkg5}: $($rc5.Trim())";$fail++}
            $barE.Value=[int](($i5+1)/$tot*100)
        }
        $lbStE.Text="Listo: $ok extraidos / $fail fallidos"
        GenLog "[+] $ok OK / $fail fallidos | Destino: $dst"
        $btnExtr.Enabled=$true
        $ab2=[System.Windows.Forms.MessageBox]::Show("$ok APK(s) extraidos.`n`nAbrir carpeta?","EXTRAER APPS","YesNo","Information")
        if($ab2 -eq "Yes"){Start-Process explorer.exe $dst}
    })

    $btnCerE=New-Object Windows.Forms.Button; $btnCerE.Text="CERRAR"
    $btnCerE.Location=New-Object System.Drawing.Point(406,458); $btnCerE.Size=New-Object System.Drawing.Size(240,42)
    $btnCerE.FlatStyle="Flat"; $btnCerE.ForeColor=[System.Drawing.Color]::Gray
    $btnCerE.FlatAppearance.BorderColor=[System.Drawing.Color]::FromArgb(70,70,70); $btnCerE.BackColor=[System.Drawing.Color]::FromArgb(28,28,28)
    $btnCerE.Font=New-Object System.Drawing.Font("Segoe UI",9,[System.Drawing.FontStyle]::Bold); $frmExtr.Controls.Add($btnCerE)
    $btnCerE.Add_Click({ $frmExtr.Close() })

    $frmExtr.Add_FormClosed({ $btn.Enabled=$true; $btn.Text="EXTRAER APPS" })
    $frmExtr.ShowDialog() | Out-Null
})

#==========================================================================
# G3 - PATCHERS
#==========================================================================

# ---- OEMINFO MDM HONOR ----
$btnEditOem.Add_Click({
    $btn=$btnEditOem
    $fd=New-Object System.Windows.Forms.OpenFileDialog; $fd.Filter="OEMINFO Files (*.img;*.bin)|*.img;*.bin|Todos|*.*"
    if ($fd.ShowDialog() -ne "OK") { return }
    GenLog ""; GenLog "[*] ===== OEMINFO MDM HONOR ====="
    GenLog "[*] Archivo: $([System.IO.Path]::GetFileName($fd.FileName))"
    $btn.Enabled=$false; $btn.Text="PROCESANDO..."
    $stamp=Get-Date -Format "dd-MM-yyyy_HH-mm-ss"
    $backDir=[System.IO.Path]::Combine($script:SCRIPT_ROOT,"BACKUPS","OEMINFO_MDM_HONOR",$stamp)
    [OemPatcher]::Cancel=$false; [OemPatcher]::Run($fd.FileName,$backDir)
    $script:GEN_ACTIVE_PATCHER=[OemPatcher]; $Global:btnGenStop.Enabled=$true
    $Global:_oemTimer=New-Object System.Windows.Forms.Timer; $Global:_oemTimer.Interval=350
    $Global:_oemTimer.Add_Tick({
        GenDrain ([OemPatcher])
        if ([OemPatcher]::Done) { $Global:_oemTimer.Stop(); $Global:_oemTimer.Dispose(); GenPatcherDone $btn "OEMINFO MDM HONOR" }
    }); $Global:_oemTimer.Start()
})

# ---- MISC MOTOROLA ----
$btnRepairNV.Add_Click({
    $btn=$btnRepairNV; $btn.Enabled=$false; $btn.Text="PROCESANDO..."
    [System.Windows.Forms.Application]::DoEvents()
    try {
        GenLog ""; GenLog "[*] === MISC MOTOROLA ==="
        $fd=New-Object System.Windows.Forms.OpenFileDialog; $fd.Filter="Misc Image (*.img;*.bin)|*.img;*.bin|Todos|*.*"; $fd.Title="Selecciona misc.img"
        if ($fd.ShowDialog() -ne "OK") { GenLog "[~] Cancelado."; $btn.Enabled=$true; $btn.Text="MISC MOTOROLA"; return }
        GenLog "[+] Archivo: $([System.IO.Path]::GetFileName($fd.FileName))"
        $stamp=Get-Date -Format "dd-MM-yyyy_HH-mm-ss"
        $bDir=[System.IO.Path]::Combine($script:SCRIPT_ROOT,"BACKUPS","MISC_MOTOROLA",$stamp)
        [MiscMotoPatcher]::Cancel=$false; [MiscMotoPatcher]::Run($fd.FileName,$bDir)
        $script:GEN_ACTIVE_PATCHER=[MiscMotoPatcher]; $Global:btnGenStop.Enabled=$true
        $Global:_mTimer=New-Object System.Windows.Forms.Timer; $Global:_mTimer.Interval=350
        $Global:_mTimer.Add_Tick({
            GenDrain ([MiscMotoPatcher])
            if ([MiscMotoPatcher]::Done) { $Global:_mTimer.Stop(); $Global:_mTimer.Dispose(); GenPatcherDone $btn "MISC MOTOROLA" }
        }); $Global:_mTimer.Start()
    } catch { GenLog "[!] Error: $_"; $btn.Enabled=$true; $btn.Text="MISC MOTOROLA" }
})
#==========================================================================
# G4 - PC TOOLS
#==========================================================================

# ============================================================
# G4[0] - DUPLICAR PANTALLA (scrcpy PRO)
# Requiere: tools\scrcpy\scrcpy.exe  (o tools\scrcpy.exe)
# ============================================================
$btnsG4[0].Add_Click({
    $btn = $btnsG4[0]; $btn.Enabled = $false; $btn.Text = "ABRIENDO..."
    [System.Windows.Forms.Application]::DoEvents()
    GenLog ""; GenLog "=== DUPLICAR PANTALLA (scrcpy PRO) ==="

    # ---------- Localizar scrcpy ----------
    function Find-Scrcpy {
        $candidates = @(
            (Join-Path $script:TOOLS_DIR "scrcpy\scrcpy.exe"),
            (Join-Path $script:TOOLS_DIR "scrcpy.exe"),
            (Join-Path $script:SCRIPT_ROOT "scrcpy\scrcpy.exe"),
            (Join-Path $script:SCRIPT_ROOT "scrcpy.exe"),
            "scrcpy.exe"
        )
        foreach ($c in $candidates) {
            if (Test-Path $c -EA SilentlyContinue) { return (Resolve-Path $c).Path }
        }
        try { $gc = Get-Command "scrcpy" -EA SilentlyContinue; if ($gc) { return $gc.Source } } catch {}
        return $null
    }

    $scrcpyExe = Find-Scrcpy
    if (-not $scrcpyExe) {
        GenLog "[!] scrcpy.exe no encontrado."
        GenLog "[~] Coloca scrcpy.exe en: tools\scrcpy\  o  tools\"
        [System.Windows.Forms.MessageBox]::Show(
            "scrcpy.exe no encontrado.`n`nColoca scrcpy.exe (y sus DLLs) en:`n$($script:TOOLS_DIR)\scrcpy\`n`nDescarga: https://github.com/Genymobile/scrcpy/releases",
            "scrcpy no encontrado", "OK", "Warning") | Out-Null
        $btn.Enabled = $true; $btn.Text = "DUPLICAR PANTALLA"; return
    }
    GenLog "[+] scrcpy: $scrcpyExe"

    # ---------- Detectar dispositivos ADB ----------
    function Get-ADBDeviceList {
        $lines = (& adb devices 2>$null) | Select-Object -Skip 1 |
                 Where-Object { $_ -match "\t(device|recovery)" }
        $list = @()
        foreach ($l in $lines) {
            $serial = ($l -split "\t")[0].Trim()
            $state  = ($l -split "\t")[1].Trim()
            # Intentar leer modelo
            $model = (& adb -s $serial shell "getprop ro.product.model" 2>$null).Trim()
            if (-not $model) { $model = $serial }
            $list += [PSCustomObject]@{ Serial=$serial; State=$state; Label="$model  [$serial]" }
        }
        return $list
    }

    # ---------- FORM PRINCIPAL ----------
    $frmSrc = New-Object System.Windows.Forms.Form
    $frmSrc.Text = "DUPLICAR PANTALLA  |  RNX TOOL PRO"
    $frmSrc.ClientSize = New-Object System.Drawing.Size(560, 420)
    $frmSrc.BackColor = [System.Drawing.Color]::FromArgb(18,18,28)
    $frmSrc.FormBorderStyle = "FixedDialog"
    $frmSrc.StartPosition = "CenterScreen"
    $frmSrc.TopMost = $true

    # Header
    $lbHS = New-Object Windows.Forms.Label
    $lbHS.Text = "  DUPLICAR PANTALLA  -  scrcpy PRO"
    $lbHS.Location = New-Object System.Drawing.Point(0,0)
    $lbHS.Size = New-Object System.Drawing.Size(560,34)
    $lbHS.BackColor = [System.Drawing.Color]::FromArgb(100,0,160)
    $lbHS.ForeColor = [System.Drawing.Color]::White
    $lbHS.Font = New-Object System.Drawing.Font("Segoe UI",10,[System.Drawing.FontStyle]::Bold)
    $lbHS.TextAlign = "MiddleLeft"
    $frmSrc.Controls.Add($lbHS)

    # --- Dispositivo ---
    $grpDev = New-Object Windows.Forms.GroupBox
    $grpDev.Text = "DISPOSITIVO"; $grpDev.Location = New-Object System.Drawing.Point(10,42)
    $grpDev.Size = New-Object System.Drawing.Size(536,64)
    $grpDev.ForeColor = [System.Drawing.Color]::Cyan
    $grpDev.Font = New-Object System.Drawing.Font("Segoe UI",8,[System.Drawing.FontStyle]::Bold)
    $frmSrc.Controls.Add($grpDev)

    $cbDevSrc = New-Object Windows.Forms.ComboBox
    $cbDevSrc.Location = New-Object System.Drawing.Point(10,22)
    $cbDevSrc.Size = New-Object System.Drawing.Size(400,24)
    $cbDevSrc.DropDownStyle = "DropDownList"
    $cbDevSrc.BackColor = [System.Drawing.Color]::FromArgb(28,28,45)
    $cbDevSrc.ForeColor = [System.Drawing.Color]::White
    $cbDevSrc.Font = New-Object System.Drawing.Font("Consolas",9)
    $grpDev.Controls.Add($cbDevSrc)

    $btnRefDev = New-Object Windows.Forms.Button
    $btnRefDev.Text = "REFRESH"
    $btnRefDev.Location = New-Object System.Drawing.Point(418,20)
    $btnRefDev.Size = New-Object System.Drawing.Size(108,28)
    $btnRefDev.FlatStyle = "Flat"
    $btnRefDev.ForeColor = [System.Drawing.Color]::Cyan
    $btnRefDev.FlatAppearance.BorderColor = [System.Drawing.Color]::Cyan
    $btnRefDev.BackColor = [System.Drawing.Color]::FromArgb(10,30,45)
    $btnRefDev.Font = New-Object System.Drawing.Font("Segoe UI",8,[System.Drawing.FontStyle]::Bold)
    $grpDev.Controls.Add($btnRefDev)

    $script:srcDevList = @()
    $refreshDevsSrc = {
        $cbDevSrc.Items.Clear(); $script:srcDevList = Get-ADBDeviceList
        if ($script:srcDevList.Count -eq 0) {
            $cbDevSrc.Items.Add("No hay dispositivos ADB") | Out-Null; $cbDevSrc.SelectedIndex = 0
        } else {
            foreach ($d in $script:srcDevList) { $cbDevSrc.Items.Add($d.Label) | Out-Null }
            $cbDevSrc.SelectedIndex = 0
        }
    }
    $btnRefDev.Add_Click($refreshDevsSrc)

    # --- Modo de conexion ---
    $grpMode = New-Object Windows.Forms.GroupBox
    $grpMode.Text = "MODO DE CONEXION"
    $grpMode.Location = New-Object System.Drawing.Point(10,114)
    $grpMode.Size = New-Object System.Drawing.Size(536,56)
    $grpMode.ForeColor = [System.Drawing.Color]::Magenta
    $grpMode.Font = New-Object System.Drawing.Font("Segoe UI",8,[System.Drawing.FontStyle]::Bold)
    $frmSrc.Controls.Add($grpMode)

    $rbUSB = New-Object Windows.Forms.RadioButton
    $rbUSB.Text = "USB (cable directo)"; $rbUSB.Location = New-Object System.Drawing.Point(10,22)
    $rbUSB.Size = New-Object System.Drawing.Size(200,22); $rbUSB.Checked = $true
    $rbUSB.ForeColor = [System.Drawing.Color]::White
    $rbUSB.Font = New-Object System.Drawing.Font("Segoe UI",9,[System.Drawing.FontStyle]::Bold)
    $grpMode.Controls.Add($rbUSB)

    $rbWifi = New-Object Windows.Forms.RadioButton
    $rbWifi.Text = "WIRELESS / WiFi"; $rbWifi.Location = New-Object System.Drawing.Point(230,22)
    $rbWifi.Size = New-Object System.Drawing.Size(180,22)
    $rbWifi.ForeColor = [System.Drawing.Color]::FromArgb(0,220,255)
    $rbWifi.Font = New-Object System.Drawing.Font("Segoe UI",9,[System.Drawing.FontStyle]::Bold)
    $grpMode.Controls.Add($rbWifi)

    # --- Panel WiFi ---
    $pnlWifi = New-Object Windows.Forms.Panel
    $pnlWifi.Location = New-Object System.Drawing.Point(10,178)
    $pnlWifi.Size = New-Object System.Drawing.Size(536,54)
    $pnlWifi.BackColor = [System.Drawing.Color]::FromArgb(22,22,38)
    $pnlWifi.Visible = $false
    $frmSrc.Controls.Add($pnlWifi)

    $lbWIP = New-Object Windows.Forms.Label; $lbWIP.Text = "IP del dispositivo:"
    $lbWIP.Location = New-Object System.Drawing.Point(0,6); $lbWIP.Size = New-Object System.Drawing.Size(140,20)
    $lbWIP.ForeColor = [System.Drawing.Color]::FromArgb(0,220,255)
    $lbWIP.Font = New-Object System.Drawing.Font("Segoe UI",8.5,[System.Drawing.FontStyle]::Bold)
    $pnlWifi.Controls.Add($lbWIP)

    $txIP = New-Object Windows.Forms.TextBox
    $txIP.Location = New-Object System.Drawing.Point(145,4); $txIP.Size = New-Object System.Drawing.Size(160,24)
    $txIP.BackColor = [System.Drawing.Color]::FromArgb(28,28,45); $txIP.ForeColor = [System.Drawing.Color]::White
    $txIP.BorderStyle = "FixedSingle"; $txIP.Font = New-Object System.Drawing.Font("Consolas",10)
    $txIP.Text = "192.168.1."
    $pnlWifi.Controls.Add($txIP)

    $btnConnWifi = New-Object Windows.Forms.Button
    $btnConnWifi.Text = "CONECTAR ADB WiFi"
    $btnConnWifi.Location = New-Object System.Drawing.Point(316,2); $btnConnWifi.Size = New-Object System.Drawing.Size(152,28)
    $btnConnWifi.FlatStyle = "Flat"; $btnConnWifi.ForeColor = [System.Drawing.Color]::FromArgb(0,220,255)
    $btnConnWifi.FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(0,220,255)
    $btnConnWifi.BackColor = [System.Drawing.Color]::FromArgb(10,30,45)
    $btnConnWifi.Font = New-Object System.Drawing.Font("Segoe UI",7.5,[System.Drawing.FontStyle]::Bold)
    $pnlWifi.Controls.Add($btnConnWifi)

    $lbWifiSt = New-Object Windows.Forms.Label; $lbWifiSt.Text = ""
    $lbWifiSt.Location = New-Object System.Drawing.Point(0,32); $lbWifiSt.Size = New-Object System.Drawing.Size(536,18)
    $lbWifiSt.ForeColor = [System.Drawing.Color]::FromArgb(0,200,180)
    $lbWifiSt.Font = New-Object System.Drawing.Font("Consolas",8)
    $pnlWifi.Controls.Add($lbWifiSt)

    $btnConnWifi.Add_Click({
        $ip = $txIP.Text.Trim()
        if (-not ($ip -match "\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3}")) {
            $lbWifiSt.Text = "[!] IP invalida"; $lbWifiSt.ForeColor = [System.Drawing.Color]::Red; return
        }
        $lbWifiSt.Text = "Activando tcpip 5555..."; [System.Windows.Forms.Application]::DoEvents()
        & adb tcpip 5555 2>$null | Out-Null
        Start-Sleep -Milliseconds 1200
        $lbWifiSt.Text = "Conectando a ${ip}:5555..."; [System.Windows.Forms.Application]::DoEvents()
        $r = (& adb connect "${ip}:5555" 2>$null) -join ""
        if ($r -imatch "connected") {
            $lbWifiSt.Text = "[OK] $r"; $lbWifiSt.ForeColor = [System.Drawing.Color]::Lime
            Start-Sleep -Milliseconds 800; & $refreshDevsSrc
        } else {
            $lbWifiSt.Text = "[!] $r"; $lbWifiSt.ForeColor = [System.Drawing.Color]::Red
        }
    })

    $rbWifi.Add_CheckedChanged({ $pnlWifi.Visible = $rbWifi.Checked })
    $rbUSB.Add_CheckedChanged({  $pnlWifi.Visible = $rbWifi.Checked })

    # --- Opciones de calidad ---
    $grpOpt = New-Object Windows.Forms.GroupBox
    $grpOpt.Text = "CALIDAD Y PANTALLA"
    $grpOpt.Location = New-Object System.Drawing.Point(10,240)
    $grpOpt.Size = New-Object System.Drawing.Size(536,96)
    $grpOpt.ForeColor = [System.Drawing.Color]::Orange
    $grpOpt.Font = New-Object System.Drawing.Font("Segoe UI",8,[System.Drawing.FontStyle]::Bold)
    $frmSrc.Controls.Add($grpOpt)

    # Bitrate
    $lbBR = New-Object Windows.Forms.Label; $lbBR.Text = "Bitrate:  8 Mbps"
    $lbBR.Location = New-Object System.Drawing.Point(10,18); $lbBR.Size = New-Object System.Drawing.Size(120,18)
    $lbBR.ForeColor = [System.Drawing.Color]::White
    $lbBR.Font = New-Object System.Drawing.Font("Segoe UI",8.5,[System.Drawing.FontStyle]::Bold)
    $grpOpt.Controls.Add($lbBR)

    $trBR = New-Object Windows.Forms.TrackBar
    $trBR.Minimum = 1; $trBR.Maximum = 20; $trBR.Value = 8; $trBR.TickFrequency = 1
    $trBR.Location = New-Object System.Drawing.Point(134,14); $trBR.Size = New-Object System.Drawing.Size(240,28)
    $trBR.BackColor = [System.Drawing.Color]::FromArgb(28,28,40)
    $grpOpt.Controls.Add($trBR)
    $trBR.Add_ValueChanged({ $lbBR.Text = "Bitrate:  $($trBR.Value) Mbps" })

    $lbMinBR = New-Object Windows.Forms.Label; $lbMinBR.Text = "1"
    $lbMinBR.Location = New-Object System.Drawing.Point(134,40); $lbMinBR.Size = New-Object System.Drawing.Size(20,14)
    $lbMinBR.ForeColor = [System.Drawing.Color]::FromArgb(100,100,100)
    $lbMinBR.Font = New-Object System.Drawing.Font("Segoe UI",7)
    $grpOpt.Controls.Add($lbMinBR)
    $lbMaxBR = New-Object Windows.Forms.Label; $lbMaxBR.Text = "20 Mbps"
    $lbMaxBR.Location = New-Object System.Drawing.Point(360,40); $lbMaxBR.Size = New-Object System.Drawing.Size(60,14)
    $lbMaxBR.ForeColor = [System.Drawing.Color]::FromArgb(100,100,100)
    $lbMaxBR.Font = New-Object System.Drawing.Font("Segoe UI",7)
    $grpOpt.Controls.Add($lbMaxBR)

    # Resolucion
    $lbRes = New-Object Windows.Forms.Label; $lbRes.Text = "Resolución:"
    $lbRes.Location = New-Object System.Drawing.Point(10,58); $lbRes.Size = New-Object System.Drawing.Size(90,20)
    $lbRes.ForeColor = [System.Drawing.Color]::White
    $lbRes.Font = New-Object System.Drawing.Font("Segoe UI",8.5,[System.Drawing.FontStyle]::Bold)
    $grpOpt.Controls.Add($lbRes)

    $cbRes = New-Object Windows.Forms.ComboBox
    $cbRes.DropDownStyle = "DropDownList"
    $cbRes.Location = New-Object System.Drawing.Point(105,56); $cbRes.Size = New-Object System.Drawing.Size(130,24)
    $cbRes.BackColor = [System.Drawing.Color]::FromArgb(28,28,45); $cbRes.ForeColor = [System.Drawing.Color]::White
    $cbRes.Font = New-Object System.Drawing.Font("Consolas",9)
    @("Max (nativa)","1440","1080","720","480") | ForEach-Object { $cbRes.Items.Add($_) | Out-Null }
    $cbRes.SelectedIndex = 0
    $grpOpt.Controls.Add($cbRes)

    # Extras
    $chkNoAudio = New-Object Windows.Forms.CheckBox; $chkNoAudio.Text = "Sin audio"
    $chkNoAudio.Location = New-Object System.Drawing.Point(260,58); $chkNoAudio.Size = New-Object System.Drawing.Size(100,22)
    $chkNoAudio.ForeColor = [System.Drawing.Color]::White; $chkNoAudio.Font = New-Object System.Drawing.Font("Segoe UI",8.5)
    $grpOpt.Controls.Add($chkNoAudio)

    $chkStayAwake = New-Object Windows.Forms.CheckBox; $chkStayAwake.Text = "Stay awake"
    $chkStayAwake.Location = New-Object System.Drawing.Point(368,58); $chkStayAwake.Size = New-Object System.Drawing.Size(120,22)
    $chkStayAwake.Checked = $true
    $chkStayAwake.ForeColor = [System.Drawing.Color]::White; $chkStayAwake.Font = New-Object System.Drawing.Font("Segoe UI",8.5)
    $grpOpt.Controls.Add($chkStayAwake)

    # --- Botones accion ---
    $btnLanzar = New-Object Windows.Forms.Button
    $btnLanzar.Text = "INICIAR MIRROR"
    $btnLanzar.Location = New-Object System.Drawing.Point(10,348); $btnLanzar.Size = New-Object System.Drawing.Size(260,48)
    $btnLanzar.FlatStyle = "Flat"; $btnLanzar.ForeColor = [System.Drawing.Color]::FromArgb(220,60,255)
    $btnLanzar.FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(220,60,255)
    $btnLanzar.BackColor = [System.Drawing.Color]::FromArgb(35,10,45)
    $btnLanzar.Font = New-Object System.Drawing.Font("Segoe UI",11,[System.Drawing.FontStyle]::Bold)
    $frmSrc.Controls.Add($btnLanzar)

    $btnCerSrc = New-Object Windows.Forms.Button
    $btnCerSrc.Text = "CERRAR"
    $btnCerSrc.Location = New-Object System.Drawing.Point(288,348); $btnCerSrc.Size = New-Object System.Drawing.Size(258,48)
    $btnCerSrc.FlatStyle = "Flat"; $btnCerSrc.ForeColor = [System.Drawing.Color]::Gray
    $btnCerSrc.FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(70,70,70)
    $btnCerSrc.BackColor = [System.Drawing.Color]::FromArgb(28,28,28)
    $btnCerSrc.Font = New-Object System.Drawing.Font("Segoe UI",10,[System.Drawing.FontStyle]::Bold)
    $frmSrc.Controls.Add($btnCerSrc)
    $btnCerSrc.Add_Click({ $frmSrc.Close() })

    $btnLanzar.Add_Click({
        $idx = $cbDevSrc.SelectedIndex
        $devs = $script:srcDevList
        $serial = if ($devs -and $idx -ge 0 -and $idx -lt $devs.Count) { $devs[$idx].Serial } else { "" }

        # Construir argumentos scrcpy
        $args2 = @()
        if ($serial) { $args2 += "-s"; $args2 += $serial }
        $args2 += "--video-bit-rate"
        $args2 += "$($trBR.Value)M"
        if ($cbRes.SelectedItem -ne "Max (nativa)") {
            $args2 += "--max-size"; $args2 += $cbRes.SelectedItem.ToString()
        }
        if ($chkNoAudio.Checked)   { $args2 += "--no-audio" }
        if ($chkStayAwake.Checked) { $args2 += "--stay-awake" }

        $cmdLine = '"' + $scrcpyExe + '" ' + ($args2 -join " ")
        GenLog "[+] Lanzando: $cmdLine"
        try {
            Start-Process -FilePath $scrcpyExe -ArgumentList $args2 -WorkingDirectory ([System.IO.Path]::GetDirectoryName($scrcpyExe))
            GenLog "[OK] scrcpy iniciado."
        } catch {
            GenLog "[!] Error al lanzar scrcpy: $_"
            [System.Windows.Forms.MessageBox]::Show("Error al lanzar scrcpy:`n$_","Error","OK","Error") | Out-Null
        }
    })

    & $refreshDevsSrc
    $frmSrc.Add_FormClosed({ $btn.Enabled=$true; $btn.Text="DUPLICAR PANTALLA" })
    $frmSrc.ShowDialog() | Out-Null
})


# ============================================================
# G4[1] - CMD PRO (terminal avanzada integrada)
# ============================================================
$btnsG4[1].Add_Click({
    $btn = $btnsG4[1]; $btn.Enabled = $false; $btn.Text = "ABRIENDO..."
    [System.Windows.Forms.Application]::DoEvents()
    GenLog ""; GenLog "=== CMD PRO ==="

    $frmCmd = New-Object System.Windows.Forms.Form
    $frmCmd.Text = "CMD PRO  |  RNX TOOL PRO"
    $frmCmd.ClientSize = New-Object System.Drawing.Size(900, 620)
    $frmCmd.BackColor = [System.Drawing.Color]::FromArgb(10,10,10)
    $frmCmd.FormBorderStyle = "Sizable"
    $frmCmd.StartPosition = "CenterScreen"

    # Header bar
    $lbCH = New-Object Windows.Forms.Label
    $lbCH.Text = "  CMD PRO  -  Terminal integrada"
    $lbCH.Location = New-Object System.Drawing.Point(0,0)
    $lbCH.Size = New-Object System.Drawing.Size(900,30)
    $lbCH.BackColor = [System.Drawing.Color]::FromArgb(30,0,50)
    $lbCH.ForeColor = [System.Drawing.Color]::FromArgb(255,80,200)
    $lbCH.Font = New-Object System.Drawing.Font("Segoe UI",9.5,[System.Drawing.FontStyle]::Bold)
    $lbCH.TextAlign = "MiddleLeft"
    $frmCmd.Controls.Add($lbCH)

    # Panel botones rapidos
    $pnlQB = New-Object Windows.Forms.Panel
    $pnlQB.Location = New-Object System.Drawing.Point(0,30)
    $pnlQB.Size = New-Object System.Drawing.Size(900,36)
    $pnlQB.BackColor = [System.Drawing.Color]::FromArgb(18,18,28)
    $frmCmd.Controls.Add($pnlQB)

    function New-QB($t,$cmd,$x,$clr) {
        $b = New-Object Windows.Forms.Button; $b.Text = $t
        $b.Location = New-Object System.Drawing.Point($x,4); $b.Size = New-Object System.Drawing.Size(110,28)
        $b.FlatStyle = "Flat"; $b.ForeColor = $clr; $b.FlatAppearance.BorderColor = $clr
        $b.BackColor = [System.Drawing.Color]::FromArgb(25,25,35)
        $b.Font = New-Object System.Drawing.Font("Consolas",7.5,[System.Drawing.FontStyle]::Bold)
        $b.Tag = $cmd; $pnlQB.Controls.Add($b); return $b
    }

    $qb1 = New-QB "adb devices"    "adb devices"                  4    ([System.Drawing.Color]::Cyan)
    $qb2 = New-QB "fb devices"     "fastboot devices"             118  ([System.Drawing.Color]::Orange)
    $qb3 = New-QB "adb logcat"     "adb logcat -v threadtime"     232  ([System.Drawing.Color]::Lime)
    $qb4 = New-QB "adb shell"      "adb shell"                    346  ([System.Drawing.Color]::FromArgb(255,200,0))
    $qb5 = New-QB "adb reboot"     "adb reboot"                   460  ([System.Drawing.Color]::FromArgb(255,100,0))
    $qb6 = New-QB "cls"            "cls"                          574  ([System.Drawing.Color]::FromArgb(150,150,150))
    $qb7 = New-QB "fb getvar all"  "fastboot getvar all"          688  ([System.Drawing.Color]::FromArgb(200,100,255))

    # Output console
    $txtOut = New-Object Windows.Forms.RichTextBox
    $txtOut.Location = New-Object System.Drawing.Point(0,66)
    $txtOut.Size = New-Object System.Drawing.Size(900,494)
    $txtOut.BackColor = [System.Drawing.Color]::FromArgb(12,12,12)
    $txtOut.ForeColor = [System.Drawing.Color]::FromArgb(200,200,200)
    $txtOut.Font = New-Object System.Drawing.Font("Consolas",9.5)
    $txtOut.ReadOnly = $true
    $txtOut.BorderStyle = "None"
    $txtOut.ScrollBars = "ForcedVertical"
    $txtOut.Anchor = "Top,Left,Right,Bottom"
    $frmCmd.Controls.Add($txtOut)

    # Input line
    $pnlIn = New-Object Windows.Forms.Panel
    $pnlIn.Location = New-Object System.Drawing.Point(0,560)
    $pnlIn.Size = New-Object System.Drawing.Size(900,60)
    $pnlIn.BackColor = [System.Drawing.Color]::FromArgb(18,18,28)
    $pnlIn.Anchor = "Bottom,Left,Right"
    $frmCmd.Controls.Add($pnlIn)

    $lbPrompt = New-Object Windows.Forms.Label; $lbPrompt.Text = ">"
    $lbPrompt.Location = New-Object System.Drawing.Point(6,18); $lbPrompt.Size = New-Object System.Drawing.Size(16,24)
    $lbPrompt.ForeColor = [System.Drawing.Color]::FromArgb(255,80,200)
    $lbPrompt.Font = New-Object System.Drawing.Font("Consolas",12,[System.Drawing.FontStyle]::Bold)
    $pnlIn.Controls.Add($lbPrompt)

    $txCmd = New-Object Windows.Forms.TextBox
    $txCmd.Location = New-Object System.Drawing.Point(26,16); $txCmd.Size = New-Object System.Drawing.Size(778,28)
    $txCmd.BackColor = [System.Drawing.Color]::FromArgb(20,20,35); $txCmd.ForeColor = [System.Drawing.Color]::White
    $txCmd.BorderStyle = "FixedSingle"; $txCmd.Font = New-Object System.Drawing.Font("Consolas",10)
    $pnlIn.Controls.Add($txCmd)

    $btnRun = New-Object Windows.Forms.Button
    $btnRun.Text = "RUN"
    $btnRun.Location = New-Object System.Drawing.Point(812,14); $btnRun.Size = New-Object System.Drawing.Size(80,32)
    $btnRun.FlatStyle = "Flat"; $btnRun.ForeColor = [System.Drawing.Color]::FromArgb(255,80,200)
    $btnRun.FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(255,80,200)
    $btnRun.BackColor = [System.Drawing.Color]::FromArgb(30,0,50)
    $btnRun.Font = New-Object System.Drawing.Font("Segoe UI",9,[System.Drawing.FontStyle]::Bold)
    $pnlIn.Controls.Add($btnRun)

    # Historial de comandos
    $script:cmdHistory = [System.Collections.Generic.List[string]]::new()
    $script:cmdHistIdx = -1

    function CmdLog($msg,$clr) {
        $txtOut.SelectionStart = $txtOut.TextLength
        $txtOut.SelectionColor = $clr
        $txtOut.AppendText("$msg`r`n")
        $txtOut.SelectionStart = $txtOut.TextLength
        $txtOut.ScrollToCaret()
        [System.Windows.Forms.Application]::DoEvents()
    }

    # Definir ejecutor como scriptblock en scope de script para acceso desde closures
    $script:_cmdProExec = {
        param($cmdStr, $txtOutRef, $txCmdRef, $CmdLogRef)
        $cmdStr = $cmdStr.Trim()
        if (-not $cmdStr) { return }
        $script:cmdHistory.Insert(0,$cmdStr); $script:cmdHistIdx = -1
        if ($cmdStr -eq "cls") { $txtOutRef.Clear(); $txCmdRef.Clear(); return }
        & $CmdLogRef "> $cmdStr" ([System.Drawing.Color]::FromArgb(255,80,200))
        $txCmdRef.Clear(); [System.Windows.Forms.Application]::DoEvents()
        try {
            $psi = New-Object System.Diagnostics.ProcessStartInfo
            $psi.FileName = "cmd.exe"
            $psi.Arguments = "/c $cmdStr"
            $psi.UseShellExecute = $false
            $psi.RedirectStandardOutput = $true
            $psi.RedirectStandardError  = $true
            $psi.CreateNoWindow = $true
            $psi.StandardOutputEncoding = [System.Text.Encoding]::UTF8
            $psi.StandardErrorEncoding  = [System.Text.Encoding]::UTF8
            $p = New-Object System.Diagnostics.Process; $p.StartInfo = $psi
            $p.Start() | Out-Null
            $stdout = $p.StandardOutput.ReadToEnd()
            $stderr = $p.StandardError.ReadToEnd()
            $p.WaitForExit()
            if ($stdout.Trim()) {
                foreach ($line in ($stdout -split "`r`n|`n")) {
                    & $CmdLogRef $line ([System.Drawing.Color]::FromArgb(200,200,200))
                }
            }
            if ($stderr.Trim()) {
                foreach ($line in ($stderr -split "`r`n|`n")) {
                    & $CmdLogRef $line ([System.Drawing.Color]::FromArgb(255,120,80))
                }
            }
            & $CmdLogRef "" ([System.Drawing.Color]::Gray)
        } catch { & $CmdLogRef "[!] Error: $_" ([System.Drawing.Color]::Red) }
    }
    # Wrapper local (accesible en este scope directamente)
    function Exec-Cmd($cmdStr) {
        & $script:_cmdProExec $cmdStr $txtOut $txCmd ${function:CmdLog}
    }

    $btnRun.Add_Click({ Exec-Cmd $txCmd.Text })

    $txCmd.Add_KeyDown({
        if ($_.KeyCode -eq [System.Windows.Forms.Keys]::Return) {
            Exec-Cmd $txCmd.Text; $_.SuppressKeyPress = $true
        } elseif ($_.KeyCode -eq [System.Windows.Forms.Keys]::Up) {
            if ($script:cmdHistory.Count -gt 0) {
                $script:cmdHistIdx = [Math]::Min($script:cmdHistIdx+1, $script:cmdHistory.Count-1)
                $txCmd.Text = $script:cmdHistory[$script:cmdHistIdx]; $txCmd.SelectionStart=$txCmd.TextLength
            }
            $_.SuppressKeyPress = $true
        } elseif ($_.KeyCode -eq [System.Windows.Forms.Keys]::Down) {
            if ($script:cmdHistIdx -gt 0) {
                $script:cmdHistIdx--; $txCmd.Text = $script:cmdHistory[$script:cmdHistIdx]; $txCmd.SelectionStart=$txCmd.TextLength
            } elseif ($script:cmdHistIdx -eq 0) {
                $script:cmdHistIdx = -1; $txCmd.Clear()
            }
            $_.SuppressKeyPress = $true
        }
    })

    # Fix closure: cada boton captura su propio comando via GetNewClosure
    foreach ($qb in @($qb1,$qb2,$qb3,$qb4,$qb5,$qb6,$qb7)) {
        $qb.Add_Click({
            $c = $this.Tag
            $txCmd.Text = $c
            Exec-Cmd $c
        }.GetNewClosure())
    }

    CmdLog "RNX CMD PRO  -  Herramienta de terminal integrada" ([System.Drawing.Color]::FromArgb(255,80,200))
    CmdLog "Flechas UP/DOWN para historial  |  Botones rapidos arriba" ([System.Drawing.Color]::FromArgb(100,100,120))
    CmdLog "" ([System.Drawing.Color]::Gray)

    $frmCmd.Add_FormClosed({ $btn.Enabled=$true; $btn.Text="CMD PRO" })
    $frmCmd.ShowDialog() | Out-Null
})