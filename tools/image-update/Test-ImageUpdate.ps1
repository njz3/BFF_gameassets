<#
.SYNOPSIS
  Tests New-ImageUpdate.ps1 and Update-Image.ps1 on a small made-up image, in a temporary folder.

.DESCRIPTION
  Makes a repository with two image versions, a disk installed from the first one by the real
  Build-Config.ps1, and archives of a fake emulator; then updates copies of that disk. Uses neither the
  network nor C:\Racecab. Exit code: the number of failed checks.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File tools\image-update\Test-ImageUpdate.ps1
#>
param(
    [string]$Work = (Join-Path ([IO.Path]::GetTempPath()) 'racecab-update-test'),
    [switch]$Keep
)
$ErrorActionPreference = 'Stop'
$source = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$Work = [IO.Path]::GetFullPath($Work)
if (Test-Path -LiteralPath $Work) {
    if (-not (Test-Path -LiteralPath (Join-Path $Work 'test.marker'))) { throw "$Work was not made by this test" }
    Remove-Item -LiteralPath $Work -Recurse -Force
}
[IO.Directory]::CreateDirectory($Work) | Out-Null
[IO.File]::WriteAllText((Join-Path $Work 'test.marker'), '')
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
$failed = 0

function Check([string]$what, $ok) {
    if ($ok) { Write-Host "  ok    $what" -ForegroundColor Green }
    else { Write-Host "  FAIL  $what" -ForegroundColor Red; $script:failed++ }
}
function Put([string]$path, [string]$text) {
    [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($path)) | Out-Null
    [IO.File]::WriteAllText($path, $text.Replace("`r`n", "`n").Replace("`n", "`r`n"))
}
function Get-Text([string]$path) { if (Test-Path -LiteralPath $path) { [IO.File]::ReadAllText($path) } else { '<absent>' } }
function Invoke-Git { & git.exe -C $repo -c core.autocrlf=true -c user.name=test -c user.email=test@example.invalid @args | Out-Null; if ($LASTEXITCODE) { throw "git $args" } }
function Build-Config {
    $ErrorActionPreference = 'Continue'
    $output = & powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$root\Utils\config\Build-Config.ps1" @args -root $root 2>&1 | Out-String
    if ($LASTEXITCODE) { $ErrorActionPreference = 'Stop'; throw "Build-Config: $output" }
}
function New-Archive([string]$path, [hashtable]$files) {
    $zip = [IO.Compression.ZipFile]::Open($path, 'Create')
    foreach ($name in $files.Keys | Where-Object { $_ -ne 'date' }) {
        $entry = $zip.CreateEntry($name)
        $entry.LastWriteTime = [DateTimeOffset]$files['date']
        if ($name -eq 'date') { $entry.Delete(); continue }
        $s = $entry.Open(); $b = [Text.Encoding]::ASCII.GetBytes($files[$name]); $s.Write($b, 0, $b.Length); $s.Dispose()
    }
    $zip.Dispose()
}

# ------------------------------------------------------------------ the repository, version 1
$repo = Join-Path $Work 'repo'; $image = Join-Path $repo 'image_njz3'; $panels = Join-Path $repo 'ControlSets'
[IO.Directory]::CreateDirectory($repo) | Out-Null
Invoke-Git init -q
foreach ($f in 'Update-Image.cmd', 'Update-Image.ps1', 'Close-BFF.ps1', 'set_cab_id.bat') { [IO.Directory]::CreateDirectory("$image\Utils") | Out-Null; Copy-Item "$source\image_njz3\Utils\$f" "$image\Utils\" }
Copy-Item "$source\image_njz3\Utils\config" "$image\Utils\" -Recurse
# Only the targets of the emulators of this small image.
$targets = "$image\Utils\config\targets.csv"
[IO.File]::WriteAllLines($targets, @([IO.File]::ReadAllLines($targets) | Where-Object { $_ -match '^TARGET;|^[^#]*windowsloader|^Emulators\\Keisho\\(keisho\.ini|saves);|^keisho_single\\keisho\.ini;' }))
foreach ($d in 'windowsloader', 'windowsloader LINK', 'Keisho') { [IO.Directory]::CreateDirectory("$image\Emulators\$d") | Out-Null }
Copy-Item "$source\image_njz3\Emulators\windowsloader\windowsloader.ini.template" "$image\Emulators\windowsloader\"
Copy-Item "$source\image_njz3\Emulators\Keisho\keisho.ini.template" "$image\Emulators\Keisho\"
foreach ($d in 'windowsloader', 'windowsloader LINK') {
    Put "$image\Emulators\$d\controls.ini" "coin = 1`ngear = 9`n"
    Put "$image\Emulators\$d\lang\en.po" "text 1`n"
}
Put "$image\Emulators\windowsloader\RunGame.cmd" "@echo off`necho launcher 1`n"
Put "$image\Emulators\windowsloader\saves_single\blast\cal.bin" "bad calibration`n"
Put "$image\Emulators\windowsloader\saves_single\other\cal.bin" "other 1`n"
Put "$image\Emulators\windowsloader LINK\saves_link_cab1\blast\cal.bin" "link calibration`n"
Put "$image\Emulators\Keisho\saves_single\game.nv" "shipped nvram`n"
Put "$image\Emulators\Keisho\saves\game.nv" "shipped nvram`n"
Put "$image\AttractPlus\romlists\Single.txt" "list 1`n"
Put "$image\README.md" "Image`n`n# Change log`n`n---`n2026-01-01:`n- First.`n"
foreach ($p in 'A', 'B') {
    foreach ($g in "MAME-Cruis'n USA", 'Keisho-Daytona', 'Old name') {
        Put "$panels\ControlSets-$p\$g\FFBParams.json" "{ `"Gain`": 1 }"
        Put "$panels\ControlSets-$p\$g\Axes.json" "{ `"Axes`": 1 }"
        Put "$panels\ControlSets-$p\$g\InputMappings.json" "{ `"Panel`": `"$p`" }"
    }
}
Invoke-Git add -A
Invoke-Git commit -q -m v1

$archives = Join-Path $Work 'archives'
[IO.Directory]::CreateDirectory($archives) | Out-Null
New-Archive "$archives\windowsloader-1.zip" @{ 'windowsloader.exe' = 'exe 1'; 'windowsloader64.dll' = 'dll 1'; 'lang/en.po' = "text 1`n"; 'date' = '2026-01-01' }
New-Archive "$archives\windowsloader-2.zip" @{ 'windowsloader.exe' = 'exe 2'; 'windowsloader64.dll' = 'dll 2'; 'lang/en.po' = "text 2`n"; 'GAMES.md' = 'new file'; 'date' = '2026-02-01' }
New-Archive "$archives\windowsloader-3.zip" @{ 'windowsloader.exe' = 'exe 3'; 'windowsloader64.dll' = 'dll 3'; 'lang/en.po' = "text 3`n"; 'date' = '2026-03-01' }

# ------------------------------------------------------------------ the disk, installed from version 1
$disk = Join-Path $Work 'disk'; $root = Join-Path $Work 'run\Racecab'; $bff = Join-Path $Work 'run\BackForceFeeder'
Copy-Item $image "$disk\Racecab" -Recurse
Copy-Item $panels "$disk\BackForceFeeder" -Recurse
Copy-Item "$panels\ControlSets-B" "$disk\BackForceFeeder\ControlSets" -Recurse
foreach ($f in 'Update-Image.cmd', 'Update-Image.ps1') { Remove-Item "$disk\Racecab\Utils\$f" }
Put "$disk\BackForceFeeder\license-123.dat" 'licence'
Put "$disk\BackForceFeeder\Config\HardwareCfg.json" 'COM7'
Put "$disk\Racecab\Utils\set_writedir.bat" "set WRITEDIR_ROOT=$root\Saves`n"
foreach ($d in 'windowsloader', 'windowsloader LINK') {
    Put "$disk\Racecab\Emulators\$d\windowsloader.exe" 'exe 1'
    Put "$disk\Racecab\Emulators\$d\windowsloader64.dll" 'dll 1'
}
Copy-Item $disk "$Work\run" -Recurse
Build-Config -resolution _1024x768 -cabinet _link_cab1 -linksize 2
# What playing leaves in the write folder.
Copy-Item "$root\Emulators\windowsloader\windowsloader.ini" "$root\Saves\windowsloader_single\"
Copy-Item "$root\Emulators\windowsloader\controls.ini" "$root\Saves\windowsloader_single\"
Put "$root\Saves\windowsloader_single\other\cal.bin" "best times of the player"
Put "$root\Saves\keisho_single\game.nv" "best times of the player"
Remove-Item $disk -Recurse -Force
Copy-Item "$Work\run" $disk -Recurse

# ------------------------------------------------------------------ the repository, version 2
Put "$image\Emulators\windowsloader\RunGame.cmd" "@echo off`necho launcher 2`n"
Put "$image\Emulators\windowsloader\saves_single\blast\cal.bin" "good calibration`n"
Put "$image\Emulators\windowsloader\saves_single\other\cal.bin" "other 2`n"
Put "$image\Emulators\Keisho\saves\game.nv" "repository copy of live nvram`n"
Put "$image\Emulators\Keisho\saves_single\game.nv" "new model`n"
Put "$image\AttractPlus\romlists\Single.txt" "list 2`n"
Put "$image\AttractPlus\romlists\New.txt" "new list`n"
foreach ($d in 'windowsloader', 'windowsloader LINK') {
    Put "$image\Emulators\$d\controls.ini" "coin = 1`ngear = 10`n"
    Put "$image\Emulators\$d\lang\en.po" "text 2`n"
}
foreach ($f in "$image\Emulators\windowsloader\windowsloader.ini.template", "$image\Emulators\Keisho\keisho.ini.template") { [IO.File]::AppendAllText($f, "; added in version 2, width {{LARGEUR}}`r`n") }
Put "$image\README.md" "Image`n`n# Change log`n`n---`n2026-02-01:`n- Second, with ``code``.`n`n---`n2026-01-01:`n- First.`n"
foreach ($p in 'A', 'B') {
    Put "$panels\ControlSets-$p\MAME-Cruis'n USA\FFBParams.json" "{ `"Gain`": 2 }"
    Put "$panels\ControlSets-$p\Keisho-Daytona\FFBParams.json" "{ `"Gain`": 2 }"
    Remove-Item "$panels\ControlSets-$p\Old name" -Recurse
    foreach ($f in 'FFBParams', 'Axes', 'InputMappings') { Put "$panels\ControlSets-$p\New name\$f.json" "{ `"$p`": `"$f`" }" }
}
Invoke-Git add -A
Invoke-Git commit -q -m v2

$config = Join-Path $Work 'config.json'
Put $config (@{
        repository = 'njz3/test'; notYet = @('MAME')
        exclude    = @(([IO.File]::ReadAllText("$PSScriptRoot\image-update.json") | ConvertFrom-Json).exclude)
        copies     = @(([IO.File]::ReadAllText("$PSScriptRoot\image-update.json") | ConvertFrom-Json).copies)
        components = @(@{ name = 'windowsloader'; version = '2'; repository = 'njz3/test'; archive = 'windowsloader-2.zip'; shipped = '^windowsloader-\d+\.zip$'
                exe = 'windowsloader.exe'; include = '.'; destinations = @('Emulators\windowsloader', 'Emulators\windowsloader LINK') })
    } | ConvertTo-Json -Depth 5)
function Build([string]$version, [string]$to) {
    & "$PSScriptRoot\New-ImageUpdate.ps1" -ReleasesDir $archives -Out $to -Version $version -Repo $repo -Config $config -KnownEmulators "$Work\known.tsv" -Offline | Out-Null
    Copy-Item "$archives\windowsloader-2.zip" $to
}
$update = Join-Path $Work 'update'
Build '2026.2.1' $update

# ------------------------------------------------------------------ helpers of the scenarios
function Reset-Disk {
    if (Test-Path "$Work\run") { Remove-Item "$Work\run" -Recurse -Force }
    Copy-Item $disk "$Work\run" -Recurse
    Remove-Item Env:RACECAB_TEST_* -ErrorAction SilentlyContinue
}
function Snapshot {
    $s = @{}
    foreach ($f in Get-ChildItem "$Work\run" -Recurse -File -Force | Where-Object { $_.FullName -notlike "$root\_sauvegardes\*" }) { $s[$f.FullName] = (Get-FileHash -LiteralPath $f.FullName).Hash }
    foreach ($d in Get-ChildItem "$Work\run" -Recurse -Directory -Force | Where-Object { $_.FullName -notlike "$root\_sauvegardes*" }) { $s[$d.FullName] = 'folder' }
    $s
}
function Get-Differences($a, $b) {
    @(@($a.Keys) + @($b.Keys) | Sort-Object -Unique | Where-Object { $a[$_] -ne $b[$_] } | ForEach-Object { $_.Substring($Work.Length + 5) })
}
$updater = Join-Path $Work 'updater'
[IO.Compression.ZipFile]::ExtractToDirectory("$update\racecab-updater.zip", $updater)
function Run([string]$from = $update, [string[]]$more = @(), [string]$script = "$updater\Update-Image.cmd") {
    $ErrorActionPreference = 'Continue'
    $script:text = & $script -TestMode -Yes -Lang en -Root $root -BffDir $bff -Source $from @more 2>&1 | Out-String
    $script:code = $LASTEXITCODE
}
$ini = "$root\Emulators\windowsloader\windowsloader.ini"

Write-Host "`n1. Normal update"
Reset-Disk
$before = Snapshot
Run -more '-Check'
Check '-Check succeeds' ($code -eq 0)
Check '-Check changes nothing' (-not (Get-Differences $before (Snapshot)))
Run
Check 'succeeds' ($code -eq 0)
Check 'says what is new' ($text -match 'Second, with code')
Check 'panel recognised' ($text -match 'recognised: ControlSets-B')
Check 'launcher replaced, CRLF' ((Get-Text "$root\Emulators\windowsloader\RunGame.cmd") -eq "@echo off`r`necho launcher 2`r`n")
Check 'new list added' ((Get-Text "$root\AttractPlus\romlists\New.txt") -match 'new list')
Check 'emulator replaced, solo and link' ((Get-Text "$root\Emulators\windowsloader\windowsloader.exe") -eq 'exe 2' -and (Get-Text "$root\Emulators\windowsloader LINK\windowsloader64.dll") -eq 'dll 2')
Check 'new file of the emulator added' ((Get-Text "$root\Emulators\windowsloader LINK\GAMES.md") -eq 'new file')
Check 'active profile replaced' ((Get-Text "$bff\ControlSets\MAME-Cruis'n USA\FFBParams.json") -match '2')
Check 'profiles of the other panels replaced' ((Get-Text "$bff\ControlSets-A\Keisho-Daytona\FFBParams.json") -match '2')
Check 'new profile added, for the right panel' ((Get-Text "$bff\ControlSets\New name\Axes.json") -match '"B"')
Check 'old profile left and listed' ((Test-Path "$bff\ControlSets\Old name") -and $text -match '1 BFF profile\(s\)' -and $text -match 'Old name')
Check 'settings built from the new template, at the resolution in place' ((Get-Text $ini) -match 'added in version 2, width 1024')
Check 'copy of the settings in Saves follows' ((Get-Text "$root\Saves\windowsloader_single\windowsloader.ini") -eq (Get-Text $ini))
Check 'controls in Saves follow' ((Get-Text "$root\Saves\windowsloader_single\controls.ini") -match 'gear = 10')
Check 'shipped bad calibration corrected in Saves' ((Get-Text "$root\Saves\windowsloader_single\blast\cal.bin") -match 'good')
Check 'played save kept' ((Get-Text "$root\Saves\windowsloader_single\other\cal.bin") -match 'best times')
$after = Snapshot
$own = 'Racecab\Emulators\Keisho\saves\game.nv', 'Racecab\Saves\keisho_single\game.nv', 'Racecab\Utils\set_cab_id.bat', 'Racecab\Utils\set_link.bat', 'Racecab\Utils\set_writedir.bat', 'Racecab\Configured_for_1024x768.txt', 'BackForceFeeder\license-123.dat', 'BackForceFeeder\Config\HardwareCfg.json'
Check 'NVRAM, licence, cabinet, resolution, hardware untouched' (-not (Get-Differences $before $after | Where-Object { $own -contains $_ }))
Check 'nothing deleted' (-not ($before.Keys | Where-Object { -not $after.ContainsKey($_) }))
Check 'installs itself' (Test-Path "$root\Utils\Update-Image.ps1")
Check 'version noted' ((Get-Text "$root\image-version.json") -match '2026\.2\.1')
Check 'work folder removed' (-not (Test-Path "$root\_update"))
Run
Check 'second run: up to date' ($code -eq 0 -and $text -match 'up to date' -and -not (Get-Differences $after (Snapshot)))
Check 'every file in place is as Build-Config would make it' $(Build-Config -apply; -not (Get-Differences $after (Snapshot)))

Write-Host "`n2. Files changed by the user"
Reset-Disk
Put "$bff\ControlSets\MAME-Cruis'n USA\FFBParams.json" '{ "Gain": 0.5 }'
Put "$root\Emulators\windowsloader\RunGame.cmd" 'my launcher'
[IO.File]::AppendAllText($ini, "; mine`r`n")
Put "$root\Saves\windowsloader_single\controls.ini" 'my controls'
[IO.File]::WriteAllText("$root\AttractPlus\romlists\Single.txt", "list 1`n")
$before = Snapshot
Run
$changed = Get-Differences $before (Snapshot)
Check 'succeeds' ($code -eq 0)
$mine = "BackForceFeeder\ControlSets\MAME-Cruis'n USA\FFBParams.json", 'Racecab\Emulators\windowsloader\RunGame.cmd', 'Racecab\Emulators\windowsloader\windowsloader.ini', 'Racecab\Saves\windowsloader_single\controls.ini'
Check 'changed files kept' (-not ($changed | Where-Object { $mine -contains $_ }))
Check 'and listed' ($text -match '3 file\(s\) changed' -and $text -match 'RunGame\.cmd' -and $text -match 'FFBParams\.json' -and $text -match 'windowsloader\.ini')
Check 'the other files updated' ($changed -contains 'BackForceFeeder\ControlSets\Keisho-Daytona\FFBParams.json' -and $changed -contains 'Racecab\Emulators\Keisho\keisho.ini')
Check 'other line endings are not a change' ((Get-Text "$root\AttractPlus\romlists\Single.txt") -match 'list 2')
Reset-Disk
Put "$root\Emulators\windowsloader\windowsloader.exe" 'exe from elsewhere'
$before = Snapshot
Run
$changed = Get-Differences $before (Snapshot)
Check 'emulator of unknown version kept whole, solo and link' ($code -eq 0 -and $text -match 'never shipped' -and -not ($changed | Where-Object { $_ -match 'windowsloader64\.dll|windowsloader\.exe|en\.po' }))

Write-Host "`n3. Damaged archives"
foreach ($name in 'racecab-files-2026.2.1.zip', 'windowsloader-2.zip') {
    Reset-Disk
    $bad = Join-Path $Work 'bad'
    if (Test-Path $bad) { Remove-Item $bad -Recurse -Force }
    Copy-Item $update $bad -Recurse
    $bytes = [IO.File]::ReadAllBytes("$bad\$name"); $bytes[[int]($bytes.Length / 2)] = $bytes[[int]($bytes.Length / 2)] -bxor 1; [IO.File]::WriteAllBytes("$bad\$name", $bytes)
    $before = Snapshot
    Run $bad
    Check "$name refused, nothing changed" ($code -eq 1 -and $text -match 'SHA-256' -and -not (Get-Differences $before (Snapshot)))
}

Write-Host "`n4. Cut in the middle"
Reset-Disk
Run
$count = @([IO.File]::ReadAllLines((Get-ChildItem "$root\_sauvegardes\update-*\ops.tsv").FullName)).Count
foreach ($at in 0, 1, [int]($count / 2), ($count - 1)) {
    Reset-Disk
    $before = Snapshot
    $env:RACECAB_TEST_CUT_AT = "$at"
    Run
    Remove-Item Env:RACECAB_TEST_CUT_AT
    $half = Get-Differences $before (Snapshot)
    # From the copy kept beside the backup, as the RunOnce entry does.
    Run -more '-Recover' -script (Get-ChildItem "$root\_sauvegardes\update-*\Update-Image.cmd").FullName
    Check "killed at file $at of $count, then everything back" ($half -and $code -eq 0 -and -not (Get-Differences $before (Snapshot)))
}
Run
Check 'the update then succeeds' ($code -eq 0 -and (Get-Text "$root\image-version.json") -match '2026\.2\.1')
Reset-Disk
$before = Snapshot
$env:RACECAB_TEST_FAIL_AT = "$([int]($count / 2))"
Run
Check 'error in the middle: back by itself' ($code -eq 3 -and -not (Get-Differences $before (Snapshot)))
Reset-Disk
$before = Snapshot
$held = [IO.File]::Open("$root\Emulators\windowsloader LINK\windowsloader64.dll", 'Open', 'Read', 'Read')
try { Run } finally { $held.Dispose() }
Check 'file in use: back by itself' ($code -eq 3 -and -not (Get-Differences $before (Snapshot)))

Write-Host "`n5. Undo"
$selfFiles = 'Racecab\Utils\Update-Image.cmd', 'Racecab\Utils\Update-Image.ps1'
Reset-Disk
$before = Snapshot
Run
Run -more '-Undo'
Check 'everything back, but the updater' ($code -eq 0 -and -not (Get-Differences $before (Snapshot) | Where-Object { $selfFiles -notcontains $_ }) -and (Test-Path "$root\Utils\Update-Image.ps1"))
Run -more '-Undo'
Check 'nothing more to undo' ($code -eq 0 -and $text -match 'No update to undo')
Run
Check 'updates again' ($code -eq 0 -and (Get-Text "$root\Emulators\windowsloader\windowsloader.exe") -eq 'exe 2')
Put "$root\Emulators\windowsloader\RunGame.cmd" 'changed after the update'
$folder = Get-ChildItem "$root\_sauvegardes" -Directory | Sort-Object Name | Select-Object -Last 1
[IO.File]::WriteAllText("$($folder.FullName)\state.txt", 'undoing')
Run -more '-Recover'
Check 'interrupted undo goes on, later change kept' ($code -eq 0 -and (Get-Text "$root\Emulators\windowsloader\RunGame.cmd") -eq 'changed after the update' -and (Get-Text "$root\Emulators\windowsloader\windowsloader.exe") -eq 'exe 1')

Write-Host "`n6. USB key, self-update, refusals"
Reset-Disk
$key = Join-Path $Work 'key'
Run -more '-PrepareUsb', $key
Check 'key prepared' ($code -eq 0 -and (Test-Path "$key\racecab-update.json") -and (Test-Path "$key\windowsloader-2.zip"))
$ErrorActionPreference = 'Continue'
$text = & "$key\Update-Image.cmd" -TestMode -Yes -Lang fr -Root $root -BffDir $bff 2>&1 | Out-String; $code = $LASTEXITCODE
$ErrorActionPreference = 'Stop'
Check 'update from the key, in French' ($code -eq 0 -and $text -match 'Image mise' -and (Get-Text "$root\Emulators\windowsloader\windowsloader.exe") -eq 'exe 2')

Put "$image\AttractPlus\romlists\Single.txt" "list 3`n"
Invoke-Git add -A
Invoke-Git commit -q -m v3
Build '2026.3.1' "$Work\update3"
Run "$Work\update3" -script "$root\Utils\Update-Image.cmd"
Check 'a newer updater takes over and installs itself' ($code -eq 0 -and $text -match 'Update-Image 2026\.2\.1 is older than the image: the copy of the image \(2026\.3\.1\) takes over' -and (Get-Text "$root\AttractPlus\romlists\Single.txt") -match 'list 3')
$version = & "$root\Utils\Update-Image.cmd" --version 2>&1 | Out-String
Check '--version gives the installed image version' ($LASTEXITCODE -eq 0 -and $version.Trim() -eq "Update-Image 2026.3.1 ($(if ([Environment]::Is64BitOperatingSystem) { 64 } else { 32 })-bit)")
$ErrorActionPreference = 'Continue'
$version = & "$root\Utils\Update-Image.cmd" --bogus 2>&1 | Out-String
$ErrorActionPreference = 'Stop'
Check 'an unknown option is an error' ($LASTEXITCODE -eq 1 -and $version -match 'unknown option')
$before = Snapshot
Run
Check 'an older update is refused' ($code -eq 0 -and $text -match 'newer than the published' -and -not (Get-Differences $before (Snapshot)))
Run -more '-Panel', 'Z' -from "$Work\update3"
Check 'unknown panel refused' ($code -eq 2)

Write-Host ''
if ($failed) { Write-Host "$failed check(s) failed. Last output:`n$text" -ForegroundColor Red } else { Write-Host 'All checks passed.' -ForegroundColor Green }
if (-not $Keep -and -not $failed) { Remove-Item -LiteralPath $Work -Recurse -Force }
exit $failed
