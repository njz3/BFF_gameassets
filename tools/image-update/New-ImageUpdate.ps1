<#
.SYNOPSIS
  Builds the files of an image update, to attach to a release of BFF_gameassets. Publishes nothing.

.DESCRIPTION
  Takes the image from a commit, never from the working folder, and writes in -Out:

    racecab-update.json          the list of versions the cabinets read
    racecab-files-<version>.zip  profiles, launchers, settings: each content once (objects\<sha256>), and
                                   files.tsv        kind, path, sha256, fingerprint, emulator
                                   known.tsv        kind, path, every fingerprint ever shipped
                                   oldprofiles.txt  BFF profiles that the image no longer has
    racecab-updater.zip          Update-Image alone, for the disks that do not have it yet

  Kinds: I image file, P BFF profile, S copy kept by a game in the write folder, E emulator program.

  An emulator enters the update only when the archive named in image-update.json is published on GitHub
  with the same content as the local one. Otherwise it is held back, with the image files that go with
  its version.

  known-emulators.tsv remembers the programs of every version shipped so far, so that they stay known
  when their archives are gone. It is completed at each run: commit it.

.EXAMPLE
  .\New-ImageUpdate.ps1 -ReleasesDir D:\releases -Out D:\out
#>
param(
    [Parameter(Mandatory = $true)][string]$ReleasesDir,
    [Parameter(Mandatory = $true)][string]$Out,
    [string]$Commit = 'HEAD',
    # Default: the date of the commit. A second release on the same day: 2026.12.17.1
    [string]$Version,
    # Defaults: this repository, and the two files beside this script.
    [string]$Repo,
    [string]$Config,
    [string]$KnownEmulators,
    # For the automatic test: takes every archive as published.
    [switch]$Offline
)
$ErrorActionPreference = 'Stop'
# Windows PowerShell 5.1 leaves $PSScriptRoot empty in the defaults of the parameters.
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
if (-not $Repo) { $Repo = (Resolve-Path (Join-Path $here '..\..')).Path }
if (-not $Config) { $Config = Join-Path $here 'image-update.json' }
if (-not $KnownEmulators) { $KnownEmulators = Join-Path $here 'known-emulators.tsv' }
$ProgressPreference = 'SilentlyContinue'
$utf8 = New-Object Text.UTF8Encoding $false
[Console]::OutputEncoding = $utf8
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem

function Invoke-Git {
    $output = & git -C $Repo -c core.quotepath=off @args
    if ($LASTEXITCODE -ne 0) { throw "git $args failed" }
    $output
}
function Get-Sha256([byte[]]$bytes) {
    $sha = [Security.Cryptography.SHA256]::Create()
    try { [BitConverter]::ToString($sha.ComputeHash($bytes)).Replace('-', '').ToLowerInvariant() } finally { $sha.Dispose() }
}
function Read-Bytes($entry) {
    $memory = New-Object IO.MemoryStream
    $stream = $entry.Open()
    try { $stream.CopyTo($memory) } finally { $stream.Dispose() }
    , $memory.ToArray()
}
# Same fingerprint as Update-Image.ps1: the git name of the content, with LF line endings.
Add-Type -TypeDefinition @'
using System;
using System.Security.Cryptography;
using System.Text;
public static class Fingerprint {
  public static string Of(byte[] b, bool lf) {
    var r = new byte[b.Length]; int n = 0;
    for (int i = 0; i < b.Length; i++)
      if (!lf || b[i] != 13 || i + 1 >= b.Length || b[i + 1] != 10) r[n++] = b[i];
    using (var sha = SHA1.Create()) {
      var head = Encoding.ASCII.GetBytes("blob " + n + "\0");
      sha.TransformBlock(head, 0, head.Length, null, 0);
      sha.TransformFinalBlock(r, 0, n);
      return BitConverter.ToString(sha.Hash).Replace("-", "").ToLowerInvariant().Substring(0, 16);
    }
  }
}
'@

$settings = [IO.File]::ReadAllText($Config) | ConvertFrom-Json
$hash = (Invoke-Git rev-parse "$Commit^{commit}").Trim()
$date = (Invoke-Git show -s --format=%cs $hash).Trim()
if (-not $Version) { $Version = $date.Replace('-', '.') }
[void][version]$Version
$Out = [IO.Path]::GetFullPath($Out)
[IO.Directory]::CreateDirectory($Out) | Out-Null

# ------------------------------------------------------------------ the image at this commit
# git archive converts line endings like a Windows checkout, whatever the state of the working folder.
$imageZip = Join-Path $Out 'image.tmp.zip'
& git -C $Repo -c core.autocrlf=true archive --format=zip -o $imageZip $hash image_njz3 ControlSets
if ($LASTEXITCODE -ne 0) { throw 'git archive failed' }
$content = @{}   # path in the repository -> bytes
$zip = [IO.Compression.ZipFile]::OpenRead($imageZip)
try {
    foreach ($entry in $zip.Entries) {
        if (-not $entry.FullName.EndsWith('/')) { $content[$entry.FullName.Replace('/', '\')] = Read-Bytes $entry }
    }
} finally { $zip.Dispose() }
Remove-Item -LiteralPath $imageZip

# The updater says which image it came with (--version), and knows from it when to hand over to a newer copy.
$updater = 'image_njz3\Utils\Update-Image.ps1'
$text = $utf8.GetString($content[$updater])
$mark = "`$IMAGE_VERSION = 'dev'"
if (([regex]::Matches($text, [regex]::Escape($mark))).Count -ne 1) { throw "$mark not found once in $updater" }
$content[$updater] = $utf8.GetBytes($text.Replace($mark, "`$IMAGE_VERSION = '$Version'"))

# Every content each path ever had: ":100644 100644 <old> <new> M<tab>path"
$history = @{}
foreach ($line in Invoke-Git log --raw --no-abbrev --no-renames --format= $hash -- image_njz3 ControlSets) {
    if (-not $line.StartsWith(':')) { continue }
    $parts = $line.Split("`t")
    $blob = $parts[0].Split(' ')[3]
    if ($blob -match '^0+$') { continue }
    $path = $parts[1].Replace('/', '\')
    if (-not $history.ContainsKey($path)) { $history[$path] = New-Object Collections.Generic.HashSet[string] }
    [void]$history[$path].Add($blob.Substring(0, 16))
}

# ------------------------------------------------------------------ the files that are not delivered
$table = $utf8.GetString($content['image_njz3\Utils\config\targets.csv']) -split "`r?`n" |
    Where-Object { $_.Trim() -and -not $_.StartsWith('#') } | ConvertFrom-Csv -Delimiter ';'
$produced = @{}
foreach ($t in $table | Where-Object { $_.TYPE -in 'TEMPLATE', 'VARIANT', 'LINES' }) { $produced[$t.TARGET] = $true }
$live = @($table | Where-Object { $_.TYPE -eq 'FOLDER' } | ForEach-Object { $_.TARGET + '\' })
function Test-Delivered([string]$path) {
    if ($produced[$path]) { return $false }
    foreach ($folder in $live) { if ($path.StartsWith($folder, [StringComparison]::OrdinalIgnoreCase)) { return $false } }
    foreach ($pattern in $settings.exclude) { if ($path -match $pattern) { return $false } }
    $true
}

# ------------------------------------------------------------------ the emulators
$emulators = @{}   # "component\file" -> fingerprints
if (Test-Path -LiteralPath $KnownEmulators) {
    foreach ($line in [IO.File]::ReadAllLines($KnownEmulators)) {
        $path, $ids = $line.Split("`t")
        $emulators[$path] = New-Object Collections.Generic.HashSet[string]
        foreach ($i in $ids.Split(',')) { [void]$emulators[$path].Add($i) }
    }
}
$components = @(); $held = @(); $group = @{}   # image path -> component it goes with
foreach ($c in $settings.components) {
    $archive = Join-Path $ReleasesDir $c.archive
    if (-not (Test-Path -LiteralPath $archive)) { throw "$($c.name): archive not found: $archive" }
    $limit = $null
    $files = @($archive) + @(Get-ChildItem -LiteralPath $ReleasesDir -File | Where-Object { $_.Name -match $c.shipped -and $_.Name -ne $c.archive } | ForEach-Object { $_.FullName })
    foreach ($f in $files) {
        $zip = [IO.Compression.ZipFile]::OpenRead($f)
        try {
            $exe = $zip.Entries | Where-Object { $_.Name -eq $c.exe } | Select-Object -First 1
            if (-not $exe) { throw "$($c.name): no $($c.exe) in $f" }
            $strip = $exe.FullName.Substring(0, $exe.FullName.Length - $exe.Name.Length).Replace('/', '\')
            # The version of the image comes first; a later build was never shipped.
            if (-not $limit) { $limit = $exe.LastWriteTime } elseif ($exe.LastWriteTime -gt $limit) { continue }
            foreach ($entry in $zip.Entries) {
                $path = $entry.FullName.Replace('/', '\')
                if ($path.EndsWith('\') -or -not $path.StartsWith($strip)) { continue }
                $path = $path.Substring($strip.Length)
                if ($f -eq $archive) { foreach ($d in $c.destinations) { $group["$d\$path"] = $c.name } }
                if ($path -notmatch $c.include) { continue }
                $id = [Fingerprint]::Of((Read-Bytes $entry), $true)
                $key = "$($c.name)\$path"
                if (-not $emulators.ContainsKey($key)) { $emulators[$key] = New-Object Collections.Generic.HashSet[string] }
                [void]$emulators[$key].Add($id)
                if ($f -eq $archive -and $path -eq $c.exe) { $exeId = $id; $archiveStrip = $strip }
            }
        } finally { $zip.Dispose() }
    }

    $size = (Get-Item -LiteralPath $archive).Length
    $sha = (Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash.ToLowerInvariant()
    $url = $null
    if ($Offline) { $url = "https://github.com/$($c.repository)/releases/download/test/$($c.archive)" }
    else {
        $releases = Invoke-RestMethod -Uri "https://api.github.com/repos/$($c.repository)/releases?per_page=50" -Headers @{ 'User-Agent' = 'image-update' }
        $asset = $releases | Where-Object { -not $_.draft } | ForEach-Object { $_.assets } | Where-Object { $_.name -eq $c.archive } | Select-Object -First 1
        if (-not $asset) { Write-Warning "$($c.name): $($c.archive) is not published, held back" }
        elseif ($asset.size -ne $size -or ($asset.digest -and $asset.digest -ne "sha256:$sha")) { Write-Warning "$($c.name): the published $($c.archive) differs from the local one, held back" }
        else { $url = $asset.browser_download_url }
    }
    if (-not $url) { $held += $c.name; continue }
    $components += [ordered]@{
        name = $c.name; version = $c.version; file = $c.archive; url = $url; size = $size; sha256 = $sha
        exe = $c.exe; id = $exeId; strip = $archiveStrip; include = $c.include; destinations = @($c.destinations)
    }
}
$lines = $emulators.Keys | Sort-Object | ForEach-Object { "$_`t$(($emulators[$_] | Sort-Object) -join ',')" }
[IO.File]::WriteAllText($KnownEmulators, (($lines -join "`n") + "`n"), $utf8)

# ------------------------------------------------------------------ the lists
$files = New-Object Collections.Generic.List[string]
$known = New-Object Collections.Generic.List[string]
$objects = @{}
function Add-File([string]$kind, [string]$path, [string]$source, [string]$with) {
    $bytes = $content[$source]
    $sha = Get-Sha256 $bytes
    $objects[$sha] = $bytes
    $files.Add(($kind, $path, $sha, [Fingerprint]::Of($bytes, $true), $with) -join "`t")
    $known.Add(($kind, $path, (@($history[$source] | Sort-Object) -join ',')) -join "`t")
}
$withheld = 0
foreach ($source in $content.Keys | Sort-Object) {
    # The eight panels only: the cabinets get nothing else of ControlSets (a profile made for one cabinet...).
    if ($source.StartsWith('ControlSets\')) { if ($source -like 'ControlSets\ControlSets-*\*') { Add-File 'P' $source.Substring(12) $source '' }; continue }
    $path = $source.Substring(11)
    if (-not (Test-Delivered $path)) { continue }
    $with = [string]$group[$path]
    if ($held -contains $with) { $withheld++; continue }
    Add-File 'I' $path $source $with

    # The copies of it that the games keep in the write folder.
    foreach ($t in $table | Where-Object { $_.TYPE -eq 'SAVES' }) {
        $model = '^' + [regex]::Escape($t.SOURCE).Replace('\{\{CAB}}', '(?<cab>_link_cab\d+)') + '\\(?<rest>.+)$'
        if ($path -match $model) { Add-File 'S' ($t.TARGET.Replace('{{CAB}}', [string]$Matches.cab) + '\' + $Matches.rest) $source '' }
    }
    foreach ($copy in $settings.copies | Where-Object { $_.source -eq $path }) { Add-File 'S' $copy.target $source $with }
}
foreach ($key in $emulators.Keys) { $known.Add("E`t$key`t$($emulators[$key] -join ',')") }

$now = @{}
foreach ($p in $content.Keys) { if ($p -match '^ControlSets\\(ControlSets-[^\\]+\\[^\\]+)\\') { $now[$Matches[1]] = $true } }
$oldProfiles = @($history.Keys | Where-Object { $_ -match '^ControlSets\\(ControlSets-[^\\]+\\[^\\]+)\\' } | ForEach-Object { $Matches[1] } |
    Sort-Object -Unique | Where-Object { -not $now[$_] })

# ------------------------------------------------------------------ the archives
function Add-Entry($zip, [string]$name, [byte[]]$bytes) {
    $stream = $zip.CreateEntry($name, [IO.Compression.CompressionLevel]::Optimal).Open()
    try { $stream.Write($bytes, 0, $bytes.Length) } finally { $stream.Dispose() }
}
function New-Zip([string]$path) {
    if (Test-Path -LiteralPath $path) { Remove-Item -LiteralPath $path }
    [IO.Compression.ZipFile]::Open($path, [IO.Compression.ZipArchiveMode]::Create)
}
$payload = Join-Path $Out "racecab-files-$Version.zip"
$zip = New-Zip $payload
try {
    Add-Entry $zip 'files.tsv' $utf8.GetBytes($files -join "`n")
    Add-Entry $zip 'known.tsv' $utf8.GetBytes($known -join "`n")
    Add-Entry $zip 'oldprofiles.txt' $utf8.GetBytes($oldProfiles -join "`n")
    foreach ($sha in $objects.Keys | Sort-Object) { Add-Entry $zip "objects/$sha" $objects[$sha] }
} finally { $zip.Dispose() }

$zip = New-Zip (Join-Path $Out 'racecab-updater.zip')
try { foreach ($f in 'Update-Image.cmd', 'Update-Image.ps1', 'Close-BFF.ps1') { Add-Entry $zip $f $content["image_njz3\Utils\$f"] } }
finally { $zip.Dispose() }

# The change log of the image: "2026-12-16:" then "- line" entries, the latest first.
$changes = @(); $entry = $null
$readme = $utf8.GetString($content['image_njz3\README.md'])
foreach ($line in ($readme.Substring($readme.IndexOf('# Change log')) -split "`r?`n")) {
    if ($line -match '^(\d{4}-\d{2}-\d{2}):') {
        if ($changes.Count -ge 6) { break }
        $entry = [ordered]@{ date = $Matches[1]; lines = @() }; $changes += $entry
    } elseif ($entry -and $line -match '^- (.+)') { $entry.lines += $Matches[1] -replace '`', '' }
}

$manifest = [ordered]@{
    format = 1; version = $Version; date = $date; commit = $hash
    files = [ordered]@{
        name = Split-Path -Leaf $payload
        url = "https://github.com/$($settings.repository)/releases/download/image-$Version/$(Split-Path -Leaf $payload)"
        size = (Get-Item -LiteralPath $payload).Length
        sha256 = (Get-FileHash -LiteralPath $payload -Algorithm SHA256).Hash.ToLowerInvariant()
    }
    components = $components; held = @($held + @($settings.notYet)); changes = $changes
}
[IO.File]::WriteAllText((Join-Path $Out 'racecab-update.json'), ($manifest | ConvertTo-Json -Depth 6), $utf8)

Write-Host ("Image $Version ($($hash.Substring(0, 7))): {0} files, {1} contents, {2:N1} MB" -f $files.Count, $objects.Count, ($manifest.files.size / 1MB))
Write-Host "Emulators: $(($components | ForEach-Object { "$($_.name) $($_.version)" }) -join ', ')"
if ($held) { Write-Host "Held back: $($held -join ', ') ($withheld image files with them)" -ForegroundColor Yellow }
Write-Host "To publish, once checked:"
Write-Host "  gh release create image-$Version -R $($settings.repository) --target $hash --title `"Image $Version`" `"$Out\racecab-update.json`" `"$payload`" `"$Out\racecab-updater.zip`""
