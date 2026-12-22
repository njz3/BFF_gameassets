<#
.SYNOPSIS
  Sets the screen of this cabinet: Windows, the emulators, Dolphin, and the saves of Virtua Racing.
.DESCRIPTION
  Works alone: it needs Utils\SetResolution.exe and Utils\config\Build-Config.ps1, nothing else. The update of the
  image calls this script too.

  The files that change are copied first in C:\Racecab\_sauvegardes\screen-<date>. The log goes into
  C:\Racecab\Saves\UpdateScript.
.PARAMETER Screen
  CRT31_640x480p, LCD_1920x1080p... or a resolution of resolutions.csv, _640x480. Without it, a menu.
.PARAMETER Yes
  Does not ask "Are you sure?".
.PARAMETER Lang
  fr or en. Default: the language of Windows.
.PARAMETER Root
  The folder of the image. Default: the one that holds this script.
.PARAMETER List
  Gives the screens as objects and stops, for the update of the image.
.PARAMETER NoBackup
  No copy of the files: the update of the image makes its own.
.PARAMETER Log
  Another file for the log.
.PARAMETER TestMode
  For the automatic test: neither the display mode nor the programs are touched.
.EXAMPLE
  Config-Video.cmd
  Config-Video.cmd -Screen CRT31_640x480p
.NOTES
  Exit codes: 0 done, 1 failed or done in part, 2 nothing changed.
#>
param([string]$Screen, [switch]$Yes, [ValidateSet('', 'fr', 'en')][string]$Lang, [string]$Root, [switch]$List, [switch]$NoBackup, [string]$Log, [switch]$TestMode)
$ErrorActionPreference = 'Stop'
if (-not $Root) { $Root = Split-Path $PSScriptRoot }
$Root = $Root.TrimEnd('\')
if (-not $Lang) { $Lang = if ((Get-UICulture).TwoLetterISOLanguageName -eq 'fr') { 'fr' } else { 'en' } }
$utf8 = New-Object Text.UTF8Encoding $false
$TEXTS = @{
    ask     = 'Which screen?', 'Quel écran ?'
    keys    = 'Arrows and Enter, or the number. Esc: quit.', 'Flèches et Entrée, ou le numéro. Échap : quitter.'
    typed   = 'Number (Enter: quit)', 'Numéro (Entrée : quitter)'
    now     = '{0}   <- in place', '{0}   <- en place'
    bad     = 'Unknown screen: {0}. Possible: {1}', 'Écran inconnu : {0}. Possibles : {1}'
    noTable = 'Not found: {0}', 'Introuvable : {0}'
    uwf     = 'The Windows write filter (UWF) is on: the change would vanish at the next restart. Turn it off, restart, then come back.', 'Le filtre d''écriture de Windows (UWF) est actif : le changement disparaîtrait au prochain redémarrage. Le désactiver, redémarrer, puis revenir.'
    running = 'Quit these programs first:', 'Quitter d''abord ces programmes :'
    warn    = 'The screen settings of the emulators are written again, your own changes in these files included.', 'Les réglages d''écran des émulateurs sont réécrits, y compris vos propres modifications dans ces fichiers.'
    sure    = 'Are you sure? (y/N)', 'Êtes-vous sûr ? (o/N)'
    none    = 'Nothing changed.', 'Rien n''est changé.'
    attract = 'AttractPlus is closed, it starts again at the end.', 'AttractPlus est fermé, il redémarre à la fin.'
    backup  = 'Copy of the files before the change: {0}', 'Copie des fichiers avant le changement : {0}'
    doing   = 'Setting: {0}', 'Réglage : {0}'
    noMode  = 'Windows stays on its present display mode: the graphics card does not offer {0} on the screen connected now. The emulators are set for it: once the right screen is connected, choose it again here.', 'Windows garde son mode actuel : la carte graphique ne propose pas {0} sur l''écran branché. Les émulateurs sont réglés pour lui : une fois le bon écran branché, le choisir de nouveau ici.'
    refused = 'Windows did not take the display mode {0} (code {1} of SetResolution). The emulators are set for it.', 'Windows n''a pas pris le mode d''écran {0} (code {1} de SetResolution). Les émulateurs sont réglés pour lui.'
    build   = 'The settings of the emulators are not complete, see the log.', 'Les réglages des émulateurs sont incomplets, voir le journal.'
    done    = 'Done: {0}', 'Fait : {0}'
    error   = 'Stopped: {0}', 'Arrêt : {0}'
    log     = 'Log: {0}', 'Journal : {0}'
    close   = 'Enter to close', 'Entrée pour fermer'
}
function T([string]$name) { $t = $TEXTS[$name][[int]($Lang -eq 'fr')]; if ($args.Count) { $t -f $args } else { $t } }

$logFile = if ($Log) { $Log } else { Join-Path $Root ('Saves\UpdateScript\screen-{0:yyyyMMdd-HHmmss}.log' -f (Get-Date)) }
# A log that cannot be written never stops the change.
function Write-Log([string]$text) {
    try {
        [IO.Directory]::CreateDirectory((Split-Path $logFile)) | Out-Null
        [IO.File]::AppendAllText($logFile, "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss.fff')  $text`r`n", $utf8)
    } catch { }
}
function Say([string]$text, [string]$color = 'Gray') { Write-Host $text -ForegroundColor $color; Write-Log $text }

# name (the display modes of the monitor), resolution of Build-Config, format of the saves of Virtua Racing.
$SCREENS = @(
    @('LCD_1920x1080p', '_1920x1080', '16_9'), @('LCD_2560x1440p', '_2560x1440', '16_9'), @('LCD_3840x2160p', '_3840x2160', '16_9'),
    @('CRT15_320x240p', '_320x240', '4_3'), @('CRT15_1280x240p', '_1280x240', '4_3'), @('CRT15_1920x240p', '_1920x240', '4_3'), @('CRT15_1280x480i', '_1280x480', '4_3'),
    @('CRT24_512x384p', '_512x384', '4_3'), @('CRT24_1024x384p', '_1024x384', '4_3'), @('CRT24_1024x768i', '_1024x768', '4_3'),
    @('CRT31_640x480p', '_640x480', '4_3'), @('CRT31_1280x480p', '_1280x480', '4_3'), @('CRT31_1280x960i', '_1280x960', '4_3'), @('CRTHD_1920x1080i', '_1920x1080', '16_9'))
function Get-Screens {
    $file = Join-Path $Root 'Utils\config\valeurs\resolutions.csv'
    if (-not (Test-Path -LiteralPath $file)) { throw (T noTable $file) }
    $known = @([IO.File]::ReadAllLines($file) | Where-Object { $_ -match '^_' } | ForEach-Object { $_.Split(';')[0] })
    foreach ($s in $SCREENS) {
        if ($known -notcontains $s[1]) { continue }
        $m = [regex]::Match($s[0], '^(CRT|LCD)(\w*?)_(\d+)x(\d+)([pi])$').Groups
        $rate = $m[2].Value
        $kind = $m[1].Value + $(if ($rate -match '^\d+$') { " $rate kHz" } elseif ($rate) { " $rate" })
        [pscustomobject]@{ Name = $s[0]; Res = $s[1]; Width = [int]$m[3].Value; Height = [int]$m[4].Value; Format = $s[2]; Label = "$kind  $($m[3].Value)x$($m[4].Value)$($m[5].Value)" }
    }
}
if ($List) { Get-Screens; exit 0 }
# The number of the chosen line, -1 for none.
function Read-Choice([string[]]$items, [int]$choice) {
    Write-Host "`n$(T ask)" -ForegroundColor Cyan
    if ($TestMode -or [Console]::IsInputRedirected -or [Console]::IsOutputRedirected -or $Host.Name -ne 'ConsoleHost' -or [Console]::WindowHeight -lt $items.Count + 5) {
        for ($i = 0; $i -lt $items.Count; $i++) { Write-Host ('  {0,2}  {1}' -f ($i + 1), $items[$i]) }
        $typed = if ($TestMode) { "$env:RACECAB_TEST_ANSWERS" } else { (Read-Host (T typed)).Trim() }
        if ($typed -match '^\d{1,2}$' -and [int]$typed -ge 1 -and [int]$typed -le $items.Count) { return [int]$typed - 1 }
        return -1
    }
    Write-Host (T keys) -ForegroundColor DarkGray
    # Room first: writing the last line may scroll the window.
    $items | ForEach-Object { Write-Host '' }
    $top = [Console]::CursorTop - $items.Count; $number = ''; $seen = [Console]::CursorVisible
    [Console]::CursorVisible = $false
    try {
        while ($true) {
            for ($i = 0; $i -lt $items.Count; $i++) {
                [Console]::SetCursorPosition(0, $top + $i)
                $line = '  {0,2}  {1}' -f ($i + 1), $items[$i]
                $line = $line.PadRight([Math]::Max($line.Length, [Math]::Min(60, [Console]::WindowWidth - 1)))
                if ($i -eq $choice) { Write-Host $line -NoNewline -ForegroundColor Black -BackgroundColor Yellow } else { Write-Host $line -NoNewline -ForegroundColor Gray }
            }
            $key = [Console]::ReadKey($true)
            if ($key.KeyChar -match '^\d$') {
                $number = if ([int]"$number$($key.KeyChar)" -in 1..$items.Count) { "$number$($key.KeyChar)" } else { "$($key.KeyChar)" }
                if ([int]$number -in 1..$items.Count) { $choice = [int]$number - 1 }
                continue
            }
            $number = ''
            switch ($key.Key) {
                'UpArrow' { $choice = ($choice + $items.Count - 1) % $items.Count }
                'DownArrow' { $choice = ($choice + 1) % $items.Count }
                'Home' { $choice = 0 }
                'End' { $choice = $items.Count - 1 }
            }
            if ($key.Key -eq 'Escape') { return -1 }
            if ($key.Key -eq 'Enter') { return $choice }
        }
    } finally { [Console]::SetCursorPosition(0, $top + $items.Count - 1); Write-Host ''; [Console]::CursorVisible = $seen }
}
function Get-Setting([string]$file, [string]$name) {
    $f = Join-Path $Root "Utils\$file"
    if (-not (Test-Path -LiteralPath $f)) { return '' }
    $m = [regex]::Matches([IO.File]::ReadAllText($f), "(?im)^[ \t]*set[ \t]+$name[ \t]*=[ \t]*([^\r\n]*?)[ \t]*\r?`$")
    if ($m.Count) { $m[$m.Count - 1].Groups[1].Value.TrimEnd('\') } else { '' }
}
# Every file that Build-Config or this script may write or remove for a screen.
function Get-ChangedFiles([string]$write) {
    $cab = Get-Setting 'set_cab_id.bat' 'CAB_ID'
    $paths = @("$Root\image-version.json", "$Root\Configured_for*.txt", "$Root\Utils\set_link.bat", "$Root\Utils\set_cab_network_link_cab*.bat",
        "$Root\Emulators\Teknoparrot*\UserProfiles\*.xml", "$Root\Emulators\Mame*\nvram\vr\*", "$Root\Emulators\Keisho*\saves\vr.*",
        "$Root\Emulators\Dolphin\dolphin\User\Config\GFX.ini", "$Root\Emulators\Triforce\*\User\Config\GFX.ini")
    if ($write) { $paths += "$write\mame_single\nvram\vr\*" }
    foreach ($t in [IO.File]::ReadAllLines((Join-Path $Root 'Utils\config\targets.csv')) | Where-Object { $_.Trim() -and -not $_.StartsWith('#') } | ConvertFrom-Csv -Delimiter ';') {
        $target = $t.TARGET.Replace('{{CAB}}', $cab)
        if ($t.TYPE -in 'TEMPLATE', 'VARIANT', 'LINES') { $paths += "$Root\$target" } elseif ($t.TYPE -eq 'STALE' -and $write) { $paths += "$write\$target" }
    }
    Get-Item -Path $paths -Force -ErrorAction SilentlyContinue | Where-Object { -not $_.PSIsContainer } | ForEach-Object { $_.FullName } | Sort-Object -Unique
}

$code = 0; $attract = $false; $asked = -not $Screen
try {
    Write-Log "Config-Video  root $Root, screen '$Screen', Windows $([Environment]::OSVersion.Version), user is administrator: $(([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator))"
    foreach ($f in 'Utils\config\Build-Config.ps1', 'Utils\config\targets.csv') { if (-not (Test-Path -LiteralPath "$Root\$f")) { throw (T noTable "$Root\$f") } }
    $possible = @(Get-Screens)
    # The monitor is only known since image-version.json notes it.
    $place = @(Get-ChildItem -LiteralPath $Root -Filter 'Configured_for*.txt' | ForEach-Object { $_.BaseName.Substring(14) })[0]; $monitor = ''
    try { $noted = [IO.File]::ReadAllText("$Root\image-version.json") | ConvertFrom-Json; if ($noted.resolution) { $place = "_$($noted.resolution)"; $monitor = "$($noted.monitor)" } } catch { }
    Write-Log "in place: $place, monitor '$monitor'"
    $isPlace = { param($s) $s.Res -eq $place -and (-not $monitor -or $s.Name -eq $monitor) }
    $wanted = $null
    if ($Screen) {
        $name = $Screen -replace '^Set' -replace '\.bat$'
        $wanted = @($possible | Where-Object { $_.Name -eq $name -or $_.Res -eq $name })[0]
        if (-not $wanted) { Say (T bad $Screen (($possible | ForEach-Object { $_.Name }) -join ', ')) Red; $code = 2 }
    } else {
        $first = @(0..($possible.Count - 1) | Where-Object { & $isPlace $possible[$_] }) + 0
        $n = Read-Choice @($possible | ForEach-Object { if (& $isPlace $_) { T now $_.Label } else { $_.Label } }) $first[0]
        if ($n -ge 0) { $wanted = $possible[$n] } else { Say (T none); $code = 2 }
    }
    if ($wanted -and -not $TestMode) {
        $uwf = try { Get-CimInstance -Namespace root\standardcimv2\embedded -ClassName UWF_Filter -ErrorAction Stop } catch { Write-Log "write filter: $($_.Exception.Message)" }
        $games = @(Get-CimInstance Win32_Process | Where-Object { $p = $_.ExecutablePath; $p -and ($p.StartsWith("$Root\Emulators\", [StringComparison]::OrdinalIgnoreCase) -or $p.StartsWith("$Root\Games\", [StringComparison]::OrdinalIgnoreCase)) })
        if ($uwf -and $uwf.CurrentEnabled) { Say (T uwf) Red; $code = 2; $wanted = $null }
        elseif ($games) { Say ((T running) + "`n" + (($games | ForEach-Object { "  $($_.ExecutablePath)" }) -join "`n")) Red; $code = 2; $wanted = $null }
    }
    if ($wanted -and -not $Yes) {
        Write-Host "`n$($wanted.Label)" -ForegroundColor White
        Say (T warn) Red
        $sure = if ($TestMode) { "$env:RACECAB_TEST_SURE" } else { Read-Host (T sure) }
        Write-Log "answer: $sure"
        if ($sure -notmatch '^\s*[yYoO]') { Say (T none); $code = 2; $wanted = $null }
    }
    if ($wanted) {
        if (-not $TestMode) {
            # By its process: Escape in AttractPlus would switch the PC off. It writes its settings when it ends.
            $front = @(Get-Process -Name 'attractplus', 'attractplus-console' -ErrorAction SilentlyContinue)
            if ($front) { $attract = $true; Say (T attract); $front | Stop-Process -Force; $front | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue }
        }
        $write = Get-Setting 'set_writedir.bat' 'WRITEDIR_ROOT'
        $backup = Join-Path $Root ('_sauvegardes\screen-{0:yyyyMMdd-HHmmss}' -f (Get-Date))
        foreach ($f in $(if (-not $NoBackup) { Get-ChangedFiles $write })) {
            # Another drive, or outside the image: its letter becomes a folder.
            $to = Join-Path $backup $(if ($f.StartsWith("$Root\", [StringComparison]::OrdinalIgnoreCase)) { $f.Substring($Root.Length + 1) } else { "_$($f.Replace(':', ''))" })
            [IO.Directory]::CreateDirectory((Split-Path $to)) | Out-Null
            Copy-Item -LiteralPath $f -Destination $to -Force; Write-Log "copied  $f"
        }
        if (-not $NoBackup) { Say (T backup $backup) }

        Say (T doing $wanted.Label) White
        if ($TestMode) { Write-Host "test: screen $($wanted.Width)x$($wanted.Height)"; $mode = [int]$env:RACECAB_TEST_SCREEN }
        else {
            $out = & "$Root\Utils\SetResolution.exe" -w $wanted.Width -h $wanted.Height -noprompt | Out-String; $mode = $LASTEXITCODE
            Write-Log "SetResolution $($wanted.Width)x$($wanted.Height) -> $mode`r`n$out"
        }
        foreach ($c in @('Mame\nvram\vr_{0}', 'Mame\nvram\vr'), @('Mame LINK\nvram\vr_{0}', 'Mame LINK\nvram\vr'), @('Keisho\saves\vr_{0}', 'Keisho\saves'), @('Keisho LINK\saves\vr_{0}', 'Keisho LINK\saves')) {
            $from = Join-Path $Root "Emulators\$($c[0] -f $wanted.Format)"; $to = Join-Path $Root "Emulators\$($c[1])"
            if (-not (Test-Path -LiteralPath $from)) { Write-Log "no $from"; continue }
            [IO.Directory]::CreateDirectory($to) | Out-Null
            foreach ($f in Get-ChildItem -LiteralPath $from -File -Force) { Copy-Item -LiteralPath $f.FullName -Destination $to -Force; Write-Log "$($f.FullName) -> $to" }
        }
        # MAME reads its copy in the write folder first.
        if ($write) { $f = "$write\mame_single\nvram\vr"; if (Test-Path -LiteralPath $f) { Remove-Item -LiteralPath $f -Recurse -Force; Write-Log "removed $f" } }
        # Its warnings go to the error stream: they do not stop this script.
        $ErrorActionPreference = 'Continue'
        if ($TestMode -and $env:RACECAB_TEST_TOOLS -eq '0') { Write-Host "test: Build-Config -resolution $($wanted.Res)"; $lines = @(); $built = 0 }
        else {
            # An older Build-Config does not know -monitor.
            $more = if ([IO.File]::ReadAllText("$Root\Utils\config\Build-Config.ps1") -match '\[string\]\$monitor\b') { @('-monitor', $wanted.Name) } else { @() }
            $lines = & powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$Root\Utils\config\Build-Config.ps1" -resolution $wanted.Res -root $Root @more 2>&1; $built = $LASTEXITCODE
        }
        $ErrorActionPreference = 'Stop'
        foreach ($l in $lines) { Write-Log "  $l" }
        Write-Log "Build-Config -resolution $($wanted.Res) -> $built"
        foreach ($d in 'Dolphin\dolphin', 'Triforce\dolphin_tri_FZero', 'Triforce\dolphin_tri_MKAGP') {
            $from = Join-Path $Root "Emulators\$d\User\Config\GFX$($wanted.Res).ini"
            if (Test-Path -LiteralPath $from) { Copy-Item -LiteralPath $from -Destination (Join-Path (Split-Path $from) 'GFX.ini') -Force; Write-Log "$from -> GFX.ini" }
        }
        # 0 to 2: done; 5: no such mode in the driver.
        if ($built) { Say (T build) Red; $code = 1 } else { Say (T done $wanted.Label) Green }
        if ($mode -eq 5) { Say (T noMode $wanted.Label) Yellow; $code = 1 } elseif ($mode -notin 0, 1, 2) { Say (T refused $wanted.Label $mode) Yellow; $code = 1 }
    }
} catch {
    Say (T error $_.Exception.Message) Red; Write-Log "$($_.InvocationInfo.PositionMessage)"; $code = 1
}
Write-Log "end, exit code $code"
if (-not $Log) { Write-Host (T log $logFile) -ForegroundColor DarkGray }
if ($asked -and -not $TestMode) { Read-Host "`n$(T close)" | Out-Null }
$start = Join-Path $Root 'Utils\startAttractModePlus.bat'
if ($attract -and (Test-Path -LiteralPath $start)) { & explorer.exe $start }
exit $code
