<#
.SYNOPSIS
  Updates a Racecab disk image: BFF profiles, launchers, settings, published emulators.

.DESCRIPTION
  Compares the disk with the last image version published on GitHub (or on a USB key), shows what is
  new, asks, then updates the files that were never changed on this cabinet.

  What is never touched: live NVRAM and saves with anything of the player in them, BFF licence and
  hardware settings, the panel, the screen resolution, the cabinet's place in a link, IP addresses,
  games and ROMs.

  A file is replaced only when its fingerprint is one of those ever shipped. Any other content was
  changed on this cabinet: the file is kept and listed. Line endings do not count. Nothing is deleted.

  Files built from a template (keisho.ini, Supermodel.ini...) are computed twice by Build-Config in a
  scratch folder, with the old and the new templates. The file in place is replaced only when it is the
  old result. Build-Config is never run on the image itself: it could lay NVRAM again.

  Everything is downloaded and checked (SHA-256) before the first write. The replaced files are copied
  to C:\Racecab\_sauvegardes\update-<date>, with a journal. After an error the script restores them; after
  a power cut, it does so the next time it starts (at the next logon, by a RunOnce entry).

.PARAMETER Check
  Says what would be updated, changes nothing.
.PARAMETER Undo
  Restores the files replaced by the last update. A file changed since then is kept.
.PARAMETER PrepareUsb
  Folder or drive that receives everything an update needs, this script included. Works on any PC.
.PARAMETER Source
  Folder holding racecab-update.json and the archives. Default: the script's own folder when it holds
  them (USB key), GitHub otherwise.
.PARAMETER Panel
  The BFF panel of this cabinet (2VB-UpDn, 4VB-H4...), when it cannot be recognised.
.PARAMETER Yes
  Asks nothing.
.PARAMETER Recover
  Only finishes an interrupted update or undo.
.PARAMETER TestMode
  For the automatic test: no elevation, no write filter check, no program closed or started, no RunOnce.

.PARAMETER --version
  Writes one line, "Update-Image <version> (<32|64>-bit)", and does nothing else (exit code 0). The
  version is the one of the image this copy came with; "dev" for a copy taken from the repository. Any
  other unknown option is an error (exit code 1).

  A copy older than the image it is given (or a "dev" copy) hands over to the copy of that image, which
  then updates everything, itself included.

.NOTES
  Windows PowerShell 5.1. Exit codes: 0 done or nothing to do, 1 error and nothing changed, 2 refused or
  cancelled, 3 failed and restored, 4 failed and not entirely restored.
#>
[CmdletBinding(PositionalBinding = $false)]
param(
    [switch]$Check,
    [switch]$Undo,
    [string]$PrepareUsb,
    [string]$Source,
    [string]$Panel,
    [switch]$Yes,
    [switch]$Recover,
    [string]$Root = 'C:\Racecab',
    [string]$BffDir = 'C:\Users\Racecab\Documents\BackForceFeeder',
    [ValidateSet('', 'en', 'fr')][string]$Lang = '',
    [switch]$NoSelfUpdate,
    [switch]$TestMode,
    # --version, the common form of the image's programs; anything else left here is an error.
    [Parameter(ValueFromRemainingArguments = $true)][string[]]$Rest
)
# Written by New-ImageUpdate.ps1 in the published copies.
$IMAGE_VERSION = 'dev'
if ($Rest) {
    if ($Rest.Count -eq 1 -and $Rest[0] -in '--version', '-version') {
        Write-Output ('Update-Image {0} ({1}-bit)' -f $IMAGE_VERSION, $(if ([Environment]::Is64BitProcess) { 64 } else { 32 }))
        exit 0
    }
    [Console]::Error.WriteLine("unknown option: $($Rest -join ' ')")
    exit 1
}
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$MANIFEST_FORMAT = 1
$MANIFEST_NAME = 'racecab-update.json'
$MANIFEST_URL = "https://github.com/njz3/BFF_gameassets/releases/latest/download/$MANIFEST_NAME"
$URL_ALLOWED = '^https://github\.com/njz3/[\w.-]+/releases/download/[\w.+-]+/[\w.+-]+$'
$SELF_FILES = 'Update-Image.cmd', 'Update-Image.ps1', 'Close-BFF.ps1'
# Refused even if a package lists them.
$PROTECTED = '(?i)^Utils\\(set_cab_id|set_link|set_writedir|set_cab_network_link_cab\d+)\.bat$|^(Saves|Games|_[^\\]*)\\|^Emulators\\(MameRoms|(Mame|Keisho|Supermodel|Flycast)( LINK)?\\(nvram|saves|data))\\|^AttractPlus\\config\\attract\.(cfg|am)$'

$Root = [IO.Path]::GetFullPath($Root).TrimEnd('\')
$BffDir = [IO.Path]::GetFullPath($BffDir).TrimEnd('\')
$BACKUPS = Join-Path $Root '_sauvegardes'
$WORK = Join-Path $Root '_update'
$STATE_FILE = Join-Path $Root 'image-version.json'
$LOG = Join-Path $BACKUPS 'update.log'
$utf8 = New-Object Text.UTF8Encoding $false

# ------------------------------------------------------------------ messages
if (-not $Lang) { $Lang = if ((Get-UICulture).TwoLetterISOLanguageName -eq 'fr') { 'fr' } else { 'en' } }
$TEXTS = @{
    title       = 'Racecab image update', "Mise à jour de l'image Racecab"
    menu        = "1  Update (Internet or this USB key)`n2  See what would be updated`n3  Undo the last update`n4  Prepare a USB key`n0  Quit", "1  Mettre à jour (Internet ou cette clé USB)`n2  Voir ce qui serait mis à jour`n3  Annuler la dernière mise à jour`n4  Préparer une clé USB`n0  Quitter"
    choice      = 'Your choice', 'Votre choix'
    usbAsk      = 'Drive or folder of the key (for example E:\)', 'Lecteur ou dossier de la clé (par exemple E:\)'
    noRoot      = '{0} is not a Racecab image this script can update (Utils\config\Build-Config.ps1 is missing).', "{0} n'est pas une image Racecab que ce script sait mettre à jour (Utils\config\Build-Config.ps1 absent)."
    uwf         = "The Windows write filter (UWF) is on: the update would vanish at the next restart.`nTurn it off, restart the cabinet, update, then turn it on again. Nothing was changed.", "Le filtre d'écriture de Windows (UWF) est actif : la mise à jour disparaîtrait au redémarrage.`nLe désactiver, redémarrer la borne, mettre à jour, puis le réactiver. Rien n'a été changé."
    busy        = 'Another update is already running.', 'Une autre mise à jour est déjà en cours.'
    running     = 'Quit the game first. Programs running from {0}:', "Quitter d'abord le jeu. Programmes lancés depuis {0} :"
    bffOpen     = 'BackForceFeeder does not close. Close it yourself, then start again. Nothing was changed.', "Le BackForceFeeder ne se ferme pas. Le fermer à la main, puis recommencer. Rien n'a été changé."
    noManifest  = "The list of versions cannot be read: {0}`nWithout Internet, prepare a USB key on another PC.", "La liste des versions est illisible : {0}`nSans Internet, préparer une clé USB sur un autre PC."
    tooNew      = 'This update needs a newer Update-Image. Download racecab-updater.zip again.', 'Cette mise à jour demande un Update-Image plus récent. Retélécharger racecab-updater.zip.'
    ownVersion  = 'Update-Image {0}', 'Update-Image {0}'
    selfUpdate  = 'Update-Image {0} is older than the image: the copy of the image ({1}) takes over.', "Update-Image {0} est plus ancien que l'image : la copie de l'image ({1}) prend la suite."
    versions    = 'Image on this disk: {0}    Published: {1}', 'Image de ce disque : {0}    Publiée : {1}'
    unknown     = 'unknown', 'inconnue'
    upToDate    = 'This cabinet is up to date.', 'Cette borne est à jour.'
    newerDisk   = 'The image on this disk is newer than the published one: nothing to do.', "L'image de ce disque est plus récente que celle publiée : rien à faire."
    news        = 'What is new:', 'Nouveautés :'
    comparing   = 'Comparing the files...', 'Comparaison des fichiers...'
    planFiles   = '{0} file(s) to replace, {1} to add', '{0} fichier(s) à remplacer, {1} à ajouter'
    planEmu     = 'Emulator {0}: new version {1}', 'Émulateur {0} : nouvelle version {1}'
    emuOwn      = 'Emulator {0}: the version in place was never shipped with the image, kept', "Émulateur {0} : la version en place n'a jamais été livrée avec l'image, gardée"
    held        = 'Not part of this update yet: {0}', 'Pas encore dans cette mise à jour : {0}'
    kept        = '{0} file(s) changed on this cabinet, kept as they are:', '{0} fichier(s) modifié(s) sur cette borne, gardé(s) tels quels :'
    more        = '  ... and {0} more, listed in {1}', '  ... et {0} autres, dans {1}'
    oldProfiles = '{0} BFF profile(s) that the image no longer has, left in place:', "{0} profil(s) BFF que l'image n'a plus, laissé(s) en place :"
    panelFound  = 'BFF panel recognised: {0}', 'Panneau BFF reconnu : {0}'
    panelAsk    = 'Which panel does this cabinet have? (Enter: leave its active profiles alone)', 'Quel est le panneau de cette borne ? (Entrée : ne pas toucher à ses profils actifs)'
    panelNone   = 'BFF panel not recognised: the active profiles are left alone. Use -Panel to name it.', 'Panneau BFF non reconnu : les profils actifs ne sont pas touchés. Le donner par -Panel.'
    panelBad    = 'Unknown panel: {0}', 'Panneau inconnu : {0}'
    noRender    = 'The settings built from templates could not be computed, they are left alone (see {0}).', "Les réglages tirés des gabarits n'ont pas pu être calculés, ils ne sont pas touchés (voir {0})."
    confirm     = 'AttractPlus and BackForceFeeder will be closed. Update now? (Y/N)', 'AttractPlus et le BackForceFeeder vont être fermés. Mettre à jour maintenant ? (O/N)'
    cancelled   = 'Cancelled, nothing was changed.', "Abandon, rien n'a été changé."
    checkOnly   = 'Nothing was changed.', "Rien n'a été changé."
    download    = 'Downloading {0} ({1:N1} MB)...', 'Téléchargement de {0} ({1:N1} Mo)...'
    badHash     = '{0}: the file is damaged or is not the published one (SHA-256 differs). Nothing was changed.', "{0} : fichier abîmé, ou différent de celui publié (SHA-256 différent). Rien n'a été changé."
    space       = 'Not enough free space on {0}: {1:N0} MB needed. Nothing was changed.', "Pas assez de place sur {0} : il faut {1:N0} Mo. Rien n'a été changé."
    applying    = 'Backing up and updating. Do not switch the cabinet off...', 'Sauvegarde et mise à jour. Ne pas éteindre la borne...'
    failed      = 'The update failed: {0}', 'La mise à jour a échoué : {0}'
    restored    = 'The previous files are back in place.', "Les fichiers d'avant sont remis en place."
    notRestored = "{0} file(s) could not be put back. Restart the cabinet and start this script again.`nThe copies are in {1}", "{0} fichier(s) n'ont pas pu être remis. Redémarrer la borne et relancer ce script.`nLes copies sont dans {1}"
    interrupted = 'The last operation was interrupted: restoring the previous files.', "La dernière opération a été interrompue : remise en place des fichiers d'avant."
    done        = 'Image updated to {0}.', 'Image mise à jour en {0}.'
    linked      = 'Linked cabinets must all have the same version: do the same on the other ones.', 'Des bornes reliées doivent toutes avoir la même version : faire pareil sur les autres.'
    undoNone    = 'No update to undo.', 'Aucune mise à jour à annuler.'
    undoAsk     = 'Undo the update {0} -> {1} of {2}? AttractPlus and BackForceFeeder will be closed. (Y/N)', 'Annuler la mise à jour {0} -> {1} du {2} ? AttractPlus et le BackForceFeeder vont être fermés. (O/N)'
    undoDone    = 'The last update is undone.', 'La dernière mise à jour est annulée.'
    undoKept    = '{0} file(s) changed since the update, kept as they are:', '{0} fichier(s) modifié(s) depuis la mise à jour, gardé(s) tels quels :'
    usbDone     = 'The key is ready. On the cabinet, start Update-Image.cmd from {0}', 'La clé est prête. Sur la borne, lancer Update-Image.cmd depuis {0}'
    restart     = 'BackForceFeeder will start again: the wheel will move. Keep clear of it, then press Enter', 'Le BackForceFeeder va redémarrer : le volant va bouger. Ne pas le tenir, puis appuyer sur Entrée'
    error       = 'Error: {0}', 'Erreur : {0}'
    close       = 'Press Enter to close', 'Appuyer sur Entrée pour fermer'
}
function T([string]$key) {
    $text = $TEXTS[$key][[int]($Lang -eq 'fr')]
    if ($args.Count) { $text -f $args } else { $text }
}
function Write-Log([string]$text) {
    if (-not (Test-Path -LiteralPath $BACKUPS)) { return }
    [IO.File]::AppendAllText($LOG, ('{0:yyyy-MM-dd HH:mm:ss}  {1}{2}' -f (Get-Date), $text, "`r`n"), $utf8)
}
function Say([string]$text, [string]$color = 'Gray') { Write-Host $text -ForegroundColor $color }

# An expected stop: its message is for the user, its code for the caller.
function Stop-Update([int]$exitCode, [string]$message) {
    $e = New-Object Exception $message
    $e.Data['code'] = $exitCode
    throw $e
}
function Confirm-User([string]$question) {
    if ($Yes) { return $true }
    (Read-Host $question) -match '^\s*[oOyY]'
}
function Show-List($items, [int]$max = 15) {
    $items | Select-Object -First $max | ForEach-Object { Say "  $_" }
    if ($items.Count -gt $max) { Say (T more ($items.Count - $max) $LOG) }
}

# ------------------------------------------------------------------ files
if (-not ('RacecabFiles' -as [type])) {
    Add-Type -TypeDefinition @'
using System;
using System.IO;
using System.Runtime.InteropServices;
using System.Security.Cryptography;
using System.Text;
public static class RacecabFiles {
  [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
  static extern bool MoveFileEx(string from, string to, int flags);

  static string Hex(byte[] h) { return BitConverter.ToString(h).Replace("-", "").ToLowerInvariant(); }

  static byte[] WithoutCr(byte[] b) {
    var r = new byte[b.Length]; int n = 0;
    for (int i = 0; i < b.Length; i++)
      if (b[i] != 13 || i + 1 >= b.Length || b[i + 1] != 10) r[n++] = b[i];
    Array.Resize(ref r, n);
    return r;
  }

  // The name git gives to this content: the history of the repository is thus the list of what was shipped.
  static string GitId(byte[] b) {
    using (var sha = SHA1.Create()) {
      var head = Encoding.ASCII.GetBytes("blob " + b.Length + "\0");
      sha.TransformBlock(head, 0, head.Length, null, 0);
      sha.TransformFinalBlock(b, 0, b.Length);
      return Hex(sha.Hash).Substring(0, 16);
    }
  }

  // Two fingerprints: the content with LF line endings, and as it is.
  public static string[] Ids(string path) {
    var b = File.ReadAllBytes(path);
    return new[] { GitId(WithoutCr(b)), GitId(b) };
  }

  public static string Sha256(string path) {
    using (var f = new FileStream(path, FileMode.Open, FileAccess.Read, FileShare.ReadWrite))
    using (var sha = SHA256.Create()) return Hex(sha.ComputeHash(f));
  }

  public static bool SameText(string a, string b) { return Ids(a)[0] == Ids(b)[0]; }

  // On the disk itself when it returns, not only in the cache: a power cut must not leave an empty file.
  public static void CopyToDisk(string from, string to) {
    using (var i = new FileStream(from, FileMode.Open, FileAccess.Read, FileShare.ReadWrite))
    using (var o = new FileStream(to, FileMode.Create, FileAccess.Write)) { i.CopyTo(o); o.Flush(true); }
  }

  public static void WriteToDisk(string to, string text) {
    var b = new UTF8Encoding(false).GetBytes(text);
    using (var o = new FileStream(to + ".new", FileMode.Create, FileAccess.Write)) { o.Write(b, 0, b.Length); o.Flush(true); }
    Move(to + ".new", to);
  }

  // Replaces in one step: the target is the old file or the new one, never a part of it.
  public static void Move(string from, string to) {
    if (File.Exists(to)) {
      var a = File.GetAttributes(to);
      if ((a & FileAttributes.ReadOnly) != 0) File.SetAttributes(to, a & ~FileAttributes.ReadOnly);
    }
    if (!MoveFileEx(from, to, 1 | 8)) throw new System.ComponentModel.Win32Exception();
  }
}
'@
}
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem

# A path coming from a package, joined to its folder: never out of it.
function Join-Safe([string]$base, [string]$relative) {
    if (-not $relative -or $relative -match '(^|\\)\.\.(\\|$)|[:*?"<>|/]|^\\') { throw "unsafe path in the package: $relative" }
    $base.TrimEnd('\') + '\' + $relative
}
function Install-File([string]$from, [string]$target) {
    [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($target)) | Out-Null
    $temporary = "$target.racecab-new"
    [RacecabFiles]::CopyToDisk($from, $temporary)
    [RacecabFiles]::Move($temporary, $target)
}

# ------------------------------------------------------------------ the cabinet
function Test-Admin {
    ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}
function Assert-Writable {
    if ($TestMode) { return }
    try { $uwf = Get-CimInstance -Namespace root\standardcimv2\embedded -ClassName UWF_Filter -ErrorAction Stop }
    catch [Microsoft.Management.Infrastructure.CimException] { return }  # UWF not installed
    if ($uwf.CurrentEnabled) { Stop-Update 2 (T uwf) }
}

# Closes what would write the files again or keep them open. Never by exclusion: by name only.
$closed = @{ Attract = $false; Bff = $null }
function Close-Programs {
    if ($TestMode) { return }
    $own = $Root + '\'
    $games = @(Get-CimInstance Win32_Process | Where-Object {
            $_.ExecutablePath -and $_.ExecutablePath.StartsWith($own, [StringComparison]::OrdinalIgnoreCase) -and
            $_.Name -notlike 'attractplus*.exe' })
    if ($games) {
        Stop-Update 2 ((T running $Root) + "`n" + (($games | ForEach-Object { "  $($_.ExecutablePath)" }) -join "`n"))
    }
    # By its process: Escape in AttractPlus would switch the PC off.
    $attract = @(Get-Process -Name 'attractplus', 'attractplus-console' -ErrorAction SilentlyContinue)
    if ($attract) {
        $closed.Attract = $true
        $attract | Stop-Process -Force
        $attract | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
    }
    $bff = @(Get-Process -Name 'BackForceFeederWPF', 'BackForceFeederGUI', 'BackForceFeeder' -ErrorAction SilentlyContinue)
    if ($bff) {
        $path = $bff[0].Path
        $closer = @($PSScriptRoot, (Join-Path $Root 'Utils') | ForEach-Object { Join-Path $_ 'Close-BFF.ps1' } | Where-Object { Test-Path -LiteralPath $_ })
        if ($closer) { & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $closer[0] }
        if (-not $closer -or $LASTEXITCODE -ne 0) { Stop-Update 2 (T bffOpen) }
        $closed.Bff = $path
    }
}
# Through explorer: started from here, they would run as administrator.
function Restart-Programs {
    if ($TestMode) { return }
    if ($closed.Bff) {
        if (-not $Yes) { Read-Host (T restart) | Out-Null }
        & explorer.exe $closed.Bff
    }
    $start = Join-Path $Root 'Utils\startAttractModePlus.bat'
    if ($closed.Attract -and (Test-Path -LiteralPath $start)) { & explorer.exe $start }
}

# ------------------------------------------------------------------ the journal
# One folder per update: state.txt, info.json, ops.tsv, dirs.txt, files\<n>. States:
#   applying, restoring   interrupted: put every file back
#   undoing               interrupted: go on undoing
#   done                  can be undone
#   restored, undone      nothing left to do
$RUNONCE = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\RunOnce'
function Get-State([string]$folder) {
    $file = Join-Path $folder 'state.txt'
    if (Test-Path -LiteralPath $file) { [IO.File]::ReadAllText($file).Trim() } else { '' }
}
function Set-State([string]$folder, [string]$state) {
    [RacecabFiles]::WriteToDisk((Join-Path $folder 'state.txt'), $state)
    Write-Log "$(Split-Path -Leaf $folder): $state"
    if ($TestMode) { return }
    if ($state -in 'applying', 'restoring', 'undoing') {
        if (-not (Test-Path $RUNONCE)) { New-Item -Path $RUNONCE -Force | Out-Null }
        Set-ItemProperty -Path $RUNONCE -Name 'RacecabImageUpdate' -Value ('cmd.exe /c ""{0}" -Recover"' -f (Join-Path $folder 'Update-Image.cmd'))
    } else {
        Remove-ItemProperty -Path $RUNONCE -Name 'RacecabImageUpdate' -ErrorAction SilentlyContinue
    }
}
function Get-Backup([string[]]$states) {
    if (-not (Test-Path -LiteralPath $BACKUPS)) { return }
    Get-ChildItem -LiteralPath $BACKUPS -Directory -Filter 'update-*' | Sort-Object Name -Descending |
        Where-Object { (Get-State $_.FullName) -in $states } | Select-Object -First 1 -ExpandProperty FullName
}

# Puts the files of an update back. -Everything after an interruption; otherwise (undo) a file changed
# since the update is kept, and the updater stays.
function Restore-Backup([string]$folder, [switch]$Everything) {
    $result = @{ Changed = @(); Failed = @() }
    $lines = [IO.File]::ReadAllLines((Join-Path $folder 'ops.tsv'))
    [array]::Reverse($lines)
    foreach ($line in $lines) {
        $number, $action, $target, $oldSha, $newSha, $self = $line.Split("`t")
        try {
            if ($self -eq '1' -and -not $Everything) { continue }
            $leftover = "$target.racecab-new"
            if (Test-Path -LiteralPath $leftover) { Remove-Item -LiteralPath $leftover -Force }
            $current = if (Test-Path -LiteralPath $target) { [RacecabFiles]::Sha256($target) } else { '' }
            if ($current -eq $oldSha) { continue }
            if ($current -ne $newSha -and (-not $Everything -or $action -eq 'add')) { $result.Changed += $target; continue }
            if ($action -eq 'add') { Remove-Item -LiteralPath $target -Force }
            else { Install-File (Join-Path $folder "files\$number") $target }
        } catch {
            $result.Failed += $target
            Write-Log "not restored: $target ($($_.Exception.Message))"
        }
    }
    foreach ($d in [IO.File]::ReadAllLines((Join-Path $folder 'dirs.txt')) | Sort-Object Length -Descending) {
        if ((Test-Path -LiteralPath $d) -and -not [IO.Directory]::GetFileSystemEntries($d).Length) { [IO.Directory]::Delete($d) }
    }
    $result
}
function Complete-Restore([string]$folder, [string]$state) {
    Set-State $folder $(if ($state -eq 'undone') { 'undoing' } else { 'restoring' })
    $result = Restore-Backup $folder -Everything:($state -eq 'restored')
    if ($result.Failed) { Stop-Update 4 (T notRestored $result.Failed.Count $folder) }
    Set-State $folder $state
    $result
}

function Invoke-Update($ops, $info) {
    $folder = Join-Path $BACKUPS ('update-{0:yyyyMMdd-HHmmss}' -f (Get-Date))
    [IO.Directory]::CreateDirectory((Join-Path $folder 'files')) | Out-Null
    # The script that repairs after a power cut must not depend on files being replaced.
    foreach ($f in $SELF_FILES) {
        $mine = Join-Path $PSScriptRoot $f
        if (Test-Path -LiteralPath $mine) { [RacecabFiles]::CopyToDisk($mine, (Join-Path $folder $f)) }
    }
    $lines = New-Object Collections.Generic.List[string]
    $dirs = New-Object Collections.Generic.HashSet[string]
    $n = 0
    foreach ($op in $ops) {
        $n++
        $oldSha = ''
        if ($op.Action -eq 'replace') {
            $copy = Join-Path $folder "files\$n"
            [RacecabFiles]::CopyToDisk($op.Target, $copy)
            $oldSha = [RacecabFiles]::Sha256($copy)
        }
        $d = [IO.Path]::GetDirectoryName($op.Target)
        while ($d -and -not (Test-Path -LiteralPath $d)) { [void]$dirs.Add($d); $d = [IO.Path]::GetDirectoryName($d) }
        $lines.Add(($n, $op.Action, $op.Target, $oldSha, $op.Sha, [int]$op.Self) -join "`t")
    }
    Write-Log ("files:`r`n" + (($ops | ForEach-Object { "  $($_.Action)  $($_.Target)" }) -join "`r`n"))
    [RacecabFiles]::WriteToDisk((Join-Path $folder 'ops.tsv'), ($lines -join "`r`n"))
    [RacecabFiles]::WriteToDisk((Join-Path $folder 'dirs.txt'), (@($dirs) -join "`r`n"))
    [RacecabFiles]::WriteToDisk((Join-Path $folder 'info.json'), ($info | ConvertTo-Json))
    Set-State $folder 'applying'
    try {
        $n = 0
        foreach ($op in $ops) {
            if ($TestMode -and $env:RACECAB_TEST_CUT_AT -eq "$n") { [Diagnostics.Process]::GetCurrentProcess().Kill() }
            if ($TestMode -and $env:RACECAB_TEST_FAIL_AT -eq "$n") { throw 'test failure' }
            Install-File (Join-Path $WORK "stage\$($op.Sha)") $op.Target
            $n++
        }
        foreach ($op in $ops) {
            if ([RacecabFiles]::Sha256($op.Target) -ne $op.Sha) { throw "not written as expected: $($op.Target)" }
        }
        Set-State $folder 'done'
    } catch {
        $why = $_.Exception.Message
        Write-Log "failed: $why"
        Say (T failed $why) Red
        Complete-Restore $folder 'restored' | Out-Null
        Stop-Update 3 (T restored)
    }
}

# ------------------------------------------------------------------ the package
function Get-Archive([string]$name, [string]$url, [long]$size, [string]$sha, [string]$folder) {
    if ($name -notmatch '^[\w.+-]+$') { throw "unsafe file name: $name" }
    [IO.Directory]::CreateDirectory($folder) | Out-Null
    $file = Join-Path $folder $name
    if ((Test-Path -LiteralPath $file) -and [RacecabFiles]::Sha256($file) -eq $sha) { return $file }
    $onKey = if ($Source) { Join-Path $Source $name } else { '' }
    if ($onKey -and (Test-Path -LiteralPath $onKey)) {
        Copy-Item -LiteralPath $onKey -Destination $file -Force
    } else {
        if ($url -notmatch $URL_ALLOWED) { throw "address refused: $url" }
        Say (T download $name ($size / 1MB))
        for ($try = 1; ; $try++) {
            try { Invoke-WebRequest -Uri $url -OutFile $file -UseBasicParsing -TimeoutSec 60; break }
            catch { if ($try -ge 3) { throw }; Start-Sleep -Seconds (3 * $try) }
        }
    }
    if ([RacecabFiles]::Sha256($file) -ne $sha) {
        Remove-Item -LiteralPath $file -Force
        Stop-Update 1 (T badHash $name)
    }
    $file
}
function Get-Manifest {
    try {
        if ($Source) { $text = [IO.File]::ReadAllText((Join-Path $Source $MANIFEST_NAME), [Text.Encoding]::UTF8) }
        else {
            $temporary = [IO.Path]::GetTempFileName()
            try {
                Invoke-WebRequest -Uri $MANIFEST_URL -OutFile $temporary -UseBasicParsing -TimeoutSec 30
                $text = [IO.File]::ReadAllText($temporary, [Text.Encoding]::UTF8)
            } finally { Remove-Item -LiteralPath $temporary -Force -ErrorAction SilentlyContinue }
        }
        $m = $text | ConvertFrom-Json
        $m | Add-Member -NotePropertyName Text -NotePropertyValue $text
        [void][version]$m.version
    } catch { Stop-Update 1 (T noManifest $_.Exception.Message) }
    if ($m.format -gt $MANIFEST_FORMAT) { Stop-Update 1 (T tooNew) }
    $m
}

# Puts a zip entry in stage\<sha256>, where the update takes every file. Returns its SHA-256.
function Save-Entry($entry, [string]$expected) {
    $stage = Join-Path $WORK 'stage'
    if ($expected -and (Test-Path -LiteralPath (Join-Path $stage $expected))) { return $expected }
    if (-not $entry) { throw "missing from the package: $expected" }
    [IO.Directory]::CreateDirectory($stage) | Out-Null
    $temporary = Join-Path $stage 'entry.tmp'
    [IO.Compression.ZipFileExtensions]::ExtractToFile($entry, $temporary, $true)
    $sha = [RacecabFiles]::Sha256($temporary)
    if ($expected -and $sha -ne $expected) { throw "damaged in the package: $($entry.FullName)" }
    [RacecabFiles]::Move($temporary, (Join-Path $stage $sha))
    $sha
}
function Save-Stage([string]$file) {
    $sha = [RacecabFiles]::Sha256($file)
    [IO.Directory]::CreateDirectory((Join-Path $WORK 'stage')) | Out-Null
    Copy-Item -LiteralPath $file -Destination (Join-Path $WORK "stage\$sha") -Force
    $sha
}
function Read-Entry($zip, [string]$name) {
    $reader = New-Object IO.StreamReader ($zip.GetEntry($name).Open()), $utf8
    try { , @($reader.ReadToEnd() -split "`r?`n" | Where-Object { $_ }) } finally { $reader.Dispose() }
}
function Open-Package($manifest, [string]$archive) {
    $zip = [IO.Compression.ZipFile]::OpenRead($archive)
    $files = foreach ($line in (Read-Entry $zip 'files.tsv')) {
        $c = $line.Split("`t")
        [pscustomobject]@{ Kind = $c[0]; Path = $c[1]; Sha = $c[2]; Id = $c[3]; Group = $c[4] }
    }
    $known = @{}
    foreach ($line in (Read-Entry $zip 'known.tsv')) {
        $c = $line.Split("`t")
        $known["$($c[0])|$($c[1])"] = $c[2]
    }
    @{ Manifest = $manifest; Zip = $zip; Files = @($files); Known = $known; OldProfiles = (Read-Entry $zip 'oldprofiles.txt') }
}
function Get-SelfRows($package) {
    $package.Files | Where-Object { $_.Kind -eq 'I' -and $_.Path -like 'Utils\*' -and $SELF_FILES -contains $_.Path.Substring(6) }
}

# same: already this content. shipped: a content of an earlier image. changed: anything else.
function Compare-File([string]$file, [string]$id, [string]$known) {
    if (-not (Test-Path -LiteralPath $file)) { return 'absent' }
    $ids = [RacecabFiles]::Ids($file)
    if ($ids -contains $id) { return 'same' }
    foreach ($i in $ids) { if ($known.Contains($i)) { return 'shipped' } }
    'changed'
}

# ------------------------------------------------------------------ the panel
function Get-DiskState {
    if (Test-Path -LiteralPath $STATE_FILE) {
        try { return [IO.File]::ReadAllText($STATE_FILE) | ConvertFrom-Json } catch { Write-Log "unreadable: $STATE_FILE" }
    }
    [pscustomobject]@{ version = ''; date = ''; panel = '' }
}
# The active ControlSets folder does not say which panel it is. The files that differ between the panels do.
function Find-Panel($package) {
    $active = Join-Path $BffDir 'ControlSets'
    $rows = @($package.Files | Where-Object { $_.Kind -eq 'P' })
    $panels = @($rows | ForEach-Object { $_.Path.Split('\')[0] } | Sort-Object -Unique)
    if ($Panel) {
        $wanted = 'ControlSets-' + ($Panel -replace '^ControlSets-', '')
        if ($panels -notcontains $wanted) { Stop-Update 2 (T panelBad $Panel) }
        return $wanted
    }
    $byFile = @{}
    foreach ($row in $rows) {
        $name = $row.Path.Substring($row.Path.IndexOf('\') + 1)
        if (-not $byFile.ContainsKey($name)) { $byFile[$name] = New-Object Collections.Generic.List[object] }
        $byFile[$name].Add($row)
    }
    $score = @{}
    foreach ($p in $panels) { $score[$p] = 0 }
    foreach ($name in $byFile.Keys) {
        if (@($byFile[$name] | ForEach-Object { $_.Id } | Sort-Object -Unique).Count -lt 2) { continue }
        $file = Join-Safe $active $name
        if (-not (Test-Path -LiteralPath $file)) { continue }
        $ids = [RacecabFiles]::Ids($file)
        foreach ($row in $byFile[$name]) {
            $k = [string]$package.Known["P|$($row.Path)"]
            if ($ids -contains $row.Id -or $k.Contains($ids[0]) -or $k.Contains($ids[1])) { $score[$row.Path.Split('\')[0]]++ }
        }
    }
    $best = @($score.GetEnumerator() | Sort-Object Value -Descending)
    Write-Log "panels: $(($best | ForEach-Object { "$($_.Key)=$($_.Value)" }) -join ' ')"
    if ($best -and $best[0].Value -gt 0 -and ($best.Count -eq 1 -or $best[0].Value -gt $best[1].Value)) { return $best[0].Key }
    $previous = (Get-DiskState).panel
    if ($previous -and $panels -contains $previous) { return $previous }
    if ($Yes -or $Check) { return '' }
    for ($i = 0; $i -lt $panels.Count; $i++) { Say "  $($i + 1)  $($panels[$i])" }
    $answer = Read-Host (T panelAsk)
    if ($answer -match '^\d{1,3}$' -and [int]$answer -ge 1 -and [int]$answer -le $panels.Count) { return $panels[[int]$answer - 1] }
    ''
}

# ------------------------------------------------------------------ the settings built from templates
# Runs Build-Config in a scratch folder. $resolve gives the file holding the content of an image path.
function Invoke-Render([scriptblock]$resolve, [string[]]$configFiles, [string]$mirror) {
    if (Test-Path -LiteralPath $mirror) { Remove-Item -LiteralPath $mirror -Recurse -Force }
    $put = {
        param($relative)
        $origin = & $resolve $relative
        if (-not $origin) { return }
        $to = Join-Safe $mirror $relative
        [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($to)) | Out-Null
        Copy-Item -LiteralPath $origin -Destination $to -Force
    }
    foreach ($f in $configFiles) { & $put $f }
    foreach ($f in 'Utils\set_cab_id.bat', 'Utils\set_link.bat') { & $put $f }
    $witness = @(Get-ChildItem -LiteralPath $Root -Filter 'Configured_for*.txt')
    if ($witness.Count -ne 1) { throw "$($witness.Count) resolution witness files in $Root" }
    & $put $witness[0].Name
    $resolution = $witness[0].BaseName.Substring('Configured_for'.Length)
    $cabinet = [regex]::Match([IO.File]::ReadAllText((Join-Path $Root 'Utils\set_cab_id.bat')), '(?im)^\s*set\s+CAB_ID\s*=\s*(\S+)').Groups[1].Value

    $table = Join-Path $mirror 'Utils\config\targets.csv'
    $lines = @([IO.File]::ReadAllLines($table) | Where-Object { $_.Trim() -and -not $_.StartsWith('#') })
    $keep = @($lines[0]); $targets = @(); $stale = @()
    foreach ($line in $lines | Select-Object -Skip 1) {
        $column = $line.Split(';')
        $target = $column[0]; $type = $column[3]
        if ($type -eq 'STALE') { $stale += [pscustomobject]@{ Target = $target; From = $column[1] }; continue }
        if ($type -notin 'TEMPLATE', 'VARIANT') { continue }
        $folder = [IO.Path]::GetDirectoryName($target)
        if (-not (Test-Path -LiteralPath (Join-Path $Root $folder))) { continue }
        $c = if ($column[2] -eq '__CAB__') { $cabinet } else { $column[2] }
        $origin = $column[1].Replace('{{CAB}}', $c).Replace('{{RES}}', $resolution)
        & $put $origin
        [IO.Directory]::CreateDirectory((Join-Path $mirror $folder)) | Out-Null
        $keep += $line; $targets += $target
    }
    [IO.File]::WriteAllLines($table, $keep, $utf8)
    # Native errors are text here, not exceptions: the exit code decides.
    $ErrorActionPreference = 'Continue'
    $output = & powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $mirror 'Utils\config\Build-Config.ps1') -apply -root $mirror 2>&1 | Out-String
    $ErrorActionPreference = 'Stop'
    if ($LASTEXITCODE -ne 0) { throw "Build-Config failed ($LASTEXITCODE): $output" }
    @{ Targets = $targets; Stale = $stale }
}
function Add-Rendered($plan, [string]$writeDir) {
    $byPath = @{}
    foreach ($op in $plan.Ops) {
        if ($op.Target.StartsWith("$Root\", [StringComparison]::OrdinalIgnoreCase)) { $byPath[$op.Target.Substring($Root.Length + 1)] = $op.Sha }
    }
    if (-not ($byPath.Keys | Where-Object { $_ -match '(?i)^Utils\\config\\|\.template$|\\cfg_link_cab\d+\\' })) { return }
    $inPlace = { param($r) $f = Join-Path $Root $r; if (Test-Path -LiteralPath $f) { $f } }
    $updated = { param($r) if ($byPath.ContainsKey($r)) { Join-Path $WORK "stage\$($byPath[$r])" } else { & $inPlace $r } }
    $config = @(Get-ChildItem -LiteralPath (Join-Path $Root 'Utils\config') -Recurse -File | ForEach-Object { $_.FullName.Substring($Root.Length + 1) })
    $configNew = @($config + @($byPath.Keys | Where-Object { $_ -like 'Utils\config\*' }) | Sort-Object -Unique)
    $old = Join-Path $WORK 'render-old'; $new = Join-Path $WORK 'render-new'
    try {
        [void](Invoke-Render $inPlace $config $old)
        $render = Invoke-Render $updated $configNew $new
    } catch {
        Write-Log "render: $($_.Exception.Message)"
        $plan.Warnings += (T noRender $LOG)
        return
    }
    foreach ($target in $render.Targets) {
        $after = Join-Path $new $target; $before = Join-Path $old $target; $file = Join-Path $Root $target
        if (-not (Test-Path -LiteralPath $after)) { continue }
        $hasBefore = Test-Path -LiteralPath $before
        if ($hasBefore -and [RacecabFiles]::SameText($before, $after)) { continue }
        if (-not (Test-Path -LiteralPath $file)) { Add-Op $plan 'add' $file (Save-Stage $after); continue }
        if ([RacecabFiles]::SameText($file, $after)) { continue }
        if (-not $hasBefore -or -not [RacecabFiles]::SameText($file, $before)) { $plan.Kept += $file; continue }
        $sha = Save-Stage $after
        Add-Op $plan 'replace' $file $sha
        # The copies the emulator made of it in its write folder, which it reads instead.
        if (-not $writeDir) { continue }
        foreach ($s in $render.Stale | Where-Object { $_.From -eq $target }) {
            foreach ($copy in Get-ChildItem -Path (Join-Path $writeDir $s.Target) -File -ErrorAction SilentlyContinue) {
                if ([RacecabFiles]::SameText($copy.FullName, $after)) { continue }
                if ([RacecabFiles]::SameText($copy.FullName, $file)) { Add-Op $plan 'replace' $copy.FullName $sha }
                else { $plan.Kept += $copy.FullName }
            }
        }
    }
}

# ------------------------------------------------------------------ the plan
function Add-Op($plan, [string]$action, [string]$target, [string]$sha, [bool]$self = $false) {
    $plan.Ops.Add([pscustomobject]@{ Action = $action; Target = $target; Sha = $sha; Self = $self })
}
# $archives: component name -> checked archive. Without it, the emulators are only announced.
function Get-Plan($package, [string]$panelName, $archives) {
    $plan = @{ Ops = New-Object Collections.Generic.List[object]; Kept = @(); Components = @(); Own = @(); OldProfiles = @(); Warnings = @() }
    $taken = @{}   # image paths that the package itself gives, before the emulator archives
    $usable = @{ '' = $true }
    $writeDir = ''
    $f = Join-Path $Root 'Utils\set_writedir.bat'
    if (Test-Path -LiteralPath $f) {
        $m = [regex]::Matches([IO.File]::ReadAllText($f), '(?im)^[ \t]*set[ \t]+WRITEDIR_ROOT[ \t]*=[ \t]*([^\r\n]*?)[ \t]*\r?$')
        if ($m.Count) { $writeDir = $m[$m.Count - 1].Groups[1].Value }
    }

    foreach ($c in $package.Manifest.components) {
        $there = @($c.destinations | Where-Object { Test-Path -LiteralPath (Join-Safe (Join-Safe $Root $_) $c.exe) })
        if (-not $there) { continue }
        $status = @($there | ForEach-Object { Compare-File (Join-Safe (Join-Safe $Root $_) $c.exe) $c.id $package.Known["E|$($c.name)\$($c.exe)"] })
        if ($status -contains 'changed') { $plan.Own += $c.name; continue }
        $usable[$c.name] = $true
        if ($status -contains 'shipped') { $plan.Components += [pscustomobject]@{ Info = $c; Destinations = $there } }
    }

    # A component is refused as a whole when one of its programs is not a shipped one: never a mix of versions.
    $emulatorOps = @{}
    if ($archives) {
        foreach ($c in @($plan.Components)) {
            $list = @(); $kept = @(); $own = $false
            $zip = [IO.Compression.ZipFile]::OpenRead($archives[$c.Info.name])
            try {
                foreach ($entry in $zip.Entries) {
                    $relative = $entry.FullName.Replace('/', '\')
                    if ($relative.EndsWith('\') -or -not $relative.StartsWith($c.Info.strip)) { continue }
                    $relative = $relative.Substring($c.Info.strip.Length)
                    if ($relative -notmatch $c.Info.include) { continue }
                    $sha = Save-Entry $entry
                    $id = [RacecabFiles]::Ids((Join-Path $WORK "stage\$sha"))[0]
                    foreach ($d in $c.Destinations) {
                        $path = "$d\$relative"
                        switch (Compare-File (Join-Safe $Root $path) $id $package.Known["E|$($c.Info.name)\$relative"]) {
                            'absent' { $list += , @('add', $path, $sha) }
                            'shipped' { $list += , @('replace', $path, $sha) }
                            'changed' { if ($relative -match '\.(exe|dll)$') { $own = $true } else { $kept += $path } }
                        }
                    }
                }
            } finally { $zip.Dispose() }
            if ($own) {
                $plan.Own += $c.Info.name; $usable.Remove($c.Info.name)
                $plan.Components = @($plan.Components | Where-Object { $_ -ne $c })
            } else { $emulatorOps[$c.Info.name] = @{ Ops = $list; Kept = $kept } }
        }
    }

    foreach ($row in $package.Files) {
        $targets = @()
        if ($row.Kind -eq 'I') {
            $taken[$row.Path] = $true
            if (-not $usable[$row.Group]) { continue }
            if ($row.Path -match $PROTECTED) { throw "protected path in the package: $($row.Path)" }
            # An emulator that is not on this disk is not installed by halves.
            if ($row.Path -match '^Emulators\\[^\\]+' -and -not (Test-Path -LiteralPath (Join-Path $Root $Matches[0]))) { continue }
            $targets = @(Join-Safe $Root $row.Path)
        } elseif ($row.Kind -eq 'P') {
            if ($row.Path -notmatch '^ControlSets-[^\\]+\\') { throw "not a profile: $($row.Path)" }
            $targets = @(Join-Safe $BffDir $row.Path)
            if ($panelName -and $row.Path.StartsWith("$panelName\")) {
                $targets += Join-Safe (Join-Path $BffDir 'ControlSets') $row.Path.Substring($panelName.Length + 1)
            }
        } elseif ($row.Kind -eq 'S') {
            # Settings the games already copied: corrected where they are, never created.
            if (-not $writeDir -or -not $usable[$row.Group]) { continue }
            if ($row.Path -match '(^|\\)\.\.(\\|$)|[:?"<>|/]|^\\') { throw "unsafe path in the package: $($row.Path)" }
            $pattern = Join-Path $writeDir $row.Path
            if ($pattern.Contains('*')) { $targets = @(Get-ChildItem -Path $pattern -File -ErrorAction SilentlyContinue | ForEach-Object { $_.FullName }) }
            elseif (Test-Path -LiteralPath $pattern) { $targets = @($pattern) }
        }
        foreach ($target in $targets) {
            $self = $row.Kind -eq 'I' -and $SELF_FILES -contains (Split-Path -Leaf $row.Path)
            # The updater is the image's tool, not a setting: a copy that differs is an older one, replaced.
            $known = $package.Known["$($row.Kind)|$($row.Path)"]
            if ($self -and (Test-Path -LiteralPath $target)) { $known = [RacecabFiles]::Ids($target) -join ',' }
            switch (Compare-File $target $row.Id $known) {
                'absent' { Add-Op $plan 'add' $target $row.Sha $self }
                'shipped' { Add-Op $plan 'replace' $target $row.Sha $self }
                # A game writes in its saves: a changed one is normal, not worth a line.
                'changed' { if ($row.Kind -ne 'S') { $plan.Kept += $target } }
            }
        }
    }
    foreach ($op in $plan.Ops) { [void](Save-Entry $package.Zip.GetEntry("objects/$($op.Sha)") $op.Sha) }
    Add-Rendered $plan $writeDir
    foreach ($e in $emulatorOps.Values) {
        foreach ($o in $e.Ops) { if (-not $taken[$o[1]]) { Add-Op $plan $o[0] (Join-Safe $Root $o[1]) $o[2] } }
        foreach ($k in $e.Kept) { if (-not $taken[$k]) { $plan.Kept += Join-Path $Root $k } }
    }
    if ($panelName) {
        $prefix = "$panelName\"
        $plan.OldProfiles = @($package.OldProfiles | Where-Object { $_.StartsWith($prefix) } | ForEach-Object { $_.Substring($prefix.Length) } |
            Where-Object { Test-Path -LiteralPath (Join-Path $BffDir "ControlSets\$_") })
    }
    $plan
}
function Show-Left($package, $plan) {
    foreach ($n in $plan.Own) { Say (T emuOwn $n) Yellow }
    if ($package.Manifest.held) { Say (T held ($package.Manifest.held -join ', ')) }
    foreach ($w in $plan.Warnings) { Say $w Yellow }
    if ($plan.Kept) {
        Write-Log ("kept:`r`n  " + ($plan.Kept -join "`r`n  "))
        Say (T kept $plan.Kept.Count) Yellow; Show-List $plan.Kept
    }
    if ($plan.OldProfiles) {
        Write-Log ("old profiles left:`r`n  " + ($plan.OldProfiles -join "`r`n  "))
        Say (T oldProfiles $plan.OldProfiles.Count) Yellow; Show-List $plan.OldProfiles
    }
}

# ------------------------------------------------------------------ the actions
function Start-UsbKey {
    $key = [IO.Path]::GetFullPath($PrepareUsb)
    [IO.Directory]::CreateDirectory($key) | Out-Null
    $manifest = Get-Manifest
    $payload = Get-Archive $manifest.files.name $manifest.files.url $manifest.files.size $manifest.files.sha256 $key
    foreach ($c in $manifest.components) { [void](Get-Archive $c.file $c.url $c.size $c.sha256 $key) }
    $package = Open-Package $manifest $payload
    try {
        foreach ($row in Get-SelfRows $package) {
            $to = Join-Path $key $row.Path.Substring(6)
            [IO.Compression.ZipFileExtensions]::ExtractToFile($package.Zip.GetEntry("objects/$($row.Sha)"), $to, $true)
            if ([RacecabFiles]::Sha256($to) -ne $row.Sha) { throw "damaged: $to" }
        }
    } finally { $package.Zip.Dispose() }
    # Last: a key is complete only when it holds the list of versions.
    [IO.File]::WriteAllText((Join-Path $key $MANIFEST_NAME), $manifest.Text, $utf8)
    Say (T usbDone $key) Green
}

function Start-Undo {
    $folder = Get-Backup 'done'
    if (-not $folder) { Say (T undoNone); return }
    $info = [IO.File]::ReadAllText((Join-Path $folder 'info.json')) | ConvertFrom-Json
    $from = if ($info.from) { $info.from } else { T unknown }
    if (-not (Confirm-User (T undoAsk $from $info.to $info.date))) { Stop-Update 2 (T cancelled) }
    Close-Programs
    $result = Complete-Restore $folder 'undone'
    Say (T undoDone) Green
    if ($result.Changed) { Say (T undoKept $result.Changed.Count) Yellow; Show-List $result.Changed }
    Say (T linked)
}

function Start-Update {
    $manifest = Get-Manifest
    $disk = Get-DiskState
    Say (T versions $(if ($disk.version) { $disk.version } else { T unknown }) $manifest.version) White
    if ($disk.version -and [version]$disk.version -gt [version]$manifest.version) { Say (T newerDisk) Green; return }

    $downloads = Join-Path $WORK 'download'
    $payload = Get-Archive $manifest.files.name $manifest.files.url $manifest.files.size $manifest.files.sha256 $downloads
    $package = Open-Package $manifest $payload
    try {
        # The copy of the image does the update: it knows what this image needs, this one may not.
        $older = $IMAGE_VERSION -eq 'dev' -or [version]$IMAGE_VERSION -lt [version]$manifest.version
        if ($older -and -not $NoSelfUpdate) {
            Say (T selfUpdate $IMAGE_VERSION $manifest.version)
            $folder = Join-Path $WORK 'updater'
            [IO.Directory]::CreateDirectory($folder) | Out-Null
            foreach ($row in Get-SelfRows $package) {
                [void](Save-Entry $package.Zip.GetEntry("objects/$($row.Sha)") $row.Sha)
                Copy-Item -LiteralPath (Join-Path $WORK "stage\$($row.Sha)") -Destination (Join-Path $folder $row.Path.Substring(6)) -Force
            }
            $script:relay = Join-Path $folder 'Update-Image.ps1'
            return
        }

        $recent = @($manifest.changes | Where-Object { $disk.date -and $_.date -gt $disk.date })
        if (-not $recent) { $recent = @($manifest.changes | Select-Object -First 1) }
        if ($disk.version -ne $manifest.version -and $recent) {
            Say ("`n" + (T news)) White
            foreach ($c in $recent) { Say "  $($c.date)" White; foreach ($l in $c.lines) { Say "  - $l" } }
        }

        Say ("`n" + (T comparing))
        $panelName = Find-Panel $package
        if ($panelName) { Say (T panelFound $panelName) } else { Say (T panelNone) Yellow }
        $plan = Get-Plan $package $panelName $null
        $replaced = @($plan.Ops | Where-Object { $_.Action -eq 'replace' }).Count
        Say ("`n" + (T planFiles $replaced ($plan.Ops.Count - $replaced))) White
        foreach ($c in $plan.Components) { Say (T planEmu $c.Info.name $c.Info.version) White }
        Show-Left $package $plan
        if ($disk.version -eq $manifest.version -and -not $plan.Ops.Count -and -not $plan.Components) { Say (T upToDate) Green; return }
        if ($Check) { Say (T checkOnly); return }

        $size = [long]200MB
        foreach ($c in $plan.Components) { $size += 6 * $c.Info.size }
        foreach ($op in $plan.Ops) { $size += 2 * (Get-Item -LiteralPath (Join-Path $WORK "stage\$($op.Sha)")).Length }
        $drive = New-Object IO.DriveInfo ([IO.Path]::GetPathRoot($Root))
        if ($drive.AvailableFreeSpace -lt $size) { Stop-Update 1 (T space $drive.Name ($size / 1MB)) }

        if (-not (Confirm-User ("`n" + (T confirm)))) { Stop-Update 2 (T cancelled) }
        $archives = @{}
        foreach ($c in $plan.Components) { $archives[$c.Info.name] = Get-Archive $c.Info.file $c.Info.url $c.Info.size $c.Info.sha256 $downloads }

        Close-Programs
        # BFF writes its profiles when it closes: compare again, now that nothing writes any more.
        $plan = Get-Plan $package $panelName $archives
        $now = Get-Date -Format 'yyyy-MM-dd HH:mm'
        $file = Join-Path $WORK 'image-version.json'
        [IO.File]::WriteAllText($file, ([ordered]@{ version = $manifest.version; date = $manifest.date; commit = $manifest.commit; panel = $panelName; updated = $now } | ConvertTo-Json), $utf8)
        Add-Op $plan $(if (Test-Path -LiteralPath $STATE_FILE) { 'replace' } else { 'add' }) $STATE_FILE (Save-Stage $file)
        Say ("`n" + (T applying)) White
        Invoke-Update $plan.Ops ([ordered]@{ from = $disk.version; to = $manifest.version; date = $now })
        Say (T done $manifest.version) Green
        Show-Left $package $plan
        Say ("`n" + (T linked)) White
    } finally { $package.Zip.Dispose() }
}

# ------------------------------------------------------------------ main
$interactive = -not $Yes -and -not $TestMode
$relay = ''; $lock = $null; $code = 0
try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    if (-not $Source -and (Test-Path -LiteralPath (Join-Path $PSScriptRoot $MANIFEST_NAME))) { $Source = $PSScriptRoot }
    Say "`n=== $(T title) ===" Cyan
    Say "$(T ownVersion $IMAGE_VERSION)`n"
    if ($interactive -and -not ($Check -or $Undo -or $Recover -or $PrepareUsb -or $PSBoundParameters.ContainsKey('Source') -or $NoSelfUpdate)) {
        Say (T menu)
        switch ((Read-Host "`n$(T choice)").Trim()) {
            '1' { }
            '2' { $Check = $true }
            '3' { $Undo = $true }
            '4' { $PrepareUsb = Read-Host (T usbAsk); if (-not $PrepareUsb) { exit 2 } }
            default { exit 2 }
        }
    }
    if ($PrepareUsb) { Start-UsbKey }
    else {
        if (-not (Test-Path -LiteralPath (Join-Path $Root 'Utils\config\Build-Config.ps1'))) { Stop-Update 2 (T noRoot $Root) }
        if (-not $TestMode -and -not (Test-Admin)) {
            # A path ending with a backslash would swallow the closing quote.
            $quote = { param($p) '"' + $(if ($p.EndsWith('\')) { "$p." } else { $p }) + '"' }
            # -Source, even empty, also says that the menu was already answered.
            $again = "-NoProfile -ExecutionPolicy Bypass -File $(& $quote $PSCommandPath) -Lang $Lang -Root $(& $quote $Root) -BffDir $(& $quote $BffDir) -Source $(& $quote $Source)"
            foreach ($s in 'Check', 'Undo', 'Yes', 'Recover', 'NoSelfUpdate') { if (Get-Variable $s -ValueOnly) { $again += " -$s" } }
            if ($Panel) { $again += " -Panel $(& $quote $Panel)" }
            $p = Start-Process powershell.exe -ArgumentList $again -Verb RunAs -Wait -PassThru
            exit $p.ExitCode
        }
        $mutex = New-Object Threading.Mutex $false, 'Global\RacecabImageUpdate'
        $free = try { $mutex.WaitOne(0) } catch [Threading.AbandonedMutexException] { $true }
        if (-not $free) { Stop-Update 2 (T busy) }
        $lock = $mutex
        Assert-Writable
        [IO.Directory]::CreateDirectory($BACKUPS) | Out-Null

        # An interrupted operation comes first, whatever was asked.
        while ($pending = Get-Backup 'applying', 'restoring', 'undoing') {
            Say (T interrupted) Yellow
            Close-Programs
            [void](Complete-Restore $pending $(if ((Get-State $pending) -eq 'undoing') { 'undone' } else { 'restored' }))
            Say (T restored) Green
        }
        if ($Recover) { }
        elseif ($Undo) { Start-Undo }
        else { Start-Update }
    }
} catch {
    $stop = $_
    $expected = $stop.Exception.Data -and $stop.Exception.Data.Contains('code')
    $code = if ($expected) { $stop.Exception.Data['code'] } else { 1 }
    Write-Log "stop ($code): $($stop.Exception.Message) $($stop.InvocationInfo.PositionMessage)"
    Say ("`n" + $(if ($expected) { $stop.Exception.Message } else { T error $stop.Exception.Message })) Red
} finally {
    if ($lock) { $lock.ReleaseMutex(); $lock.Dispose() }
}

if ($relay) {
    $next = @{ Lang = $Lang; Root = $Root; BffDir = $BffDir; NoSelfUpdate = $true; Check = $Check; Yes = $Yes; TestMode = $TestMode; Panel = $Panel }
    if ($Source) { $next.Source = $Source }
    & $relay @next
    exit $LASTEXITCODE
}
Restart-Programs
if (-not $PrepareUsb -and $code -ne 4 -and (Test-Path -LiteralPath $WORK)) { Remove-Item -LiteralPath $WORK -Recurse -Force -ErrorAction SilentlyContinue }
if ($interactive) { Read-Host "`n$(T close)" | Out-Null }
exit $code
