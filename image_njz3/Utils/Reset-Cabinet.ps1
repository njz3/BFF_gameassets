<#
.SYNOPSIS
  Remet une borne a zero avant de cloner son disque : NVRAM propres pour la
  cabine choisie, Saves et C:\Temp vides, outils de test arretes.

.DESCRIPTION
  Fait en une fois les etapes 3 et 4 du tutoriel de clonage (IMAGE.md, 2.14)
  et le menage des essais :

    1. verifie : console administrateur, filtre d'ecriture UWF desactive,
       aucun programme lance depuis C:\Racecab (jeu, emulateur, AttractPlus) ;
    2. dit ce qui va etre efface, avec les tailles, et demande confirmation ;
    3. arrete et desactive les taches planifiees qui lancent un programme de
       C:\Temp (la capture d'ecran "BFF - capture"), puis arrete les
       programmes lances depuis C:\Temp (vjoydffb, boucle de capture), et
       ferme le BackForceFeeder ;
    4. vide C:\Racecab\Saves (le dossier lui-meme reste), les statistiques
       d'AttractPlus, et retire les dossiers de travail _a_supprimer-*,
       _sauvegardes et _tests_* de la racine ; efface les journaux et
       fichiers de debug que les jeux TeknoParrot ecrivent en tournant (voir
       JournauxDesJeux) ; garde les licences du BackForceFeeder (*.dat), sauf
       avec -EffacerLicences ; efface les temoins de l'assistant d'etalonnage, ce que faisait
       l'ancien reset_ssd_params.bat ;
    5. Build-Config -cabinet <cabine> -forcenvram (et -linksize s'il est donne) : identite de cabine et
       NVRAM reposees depuis leurs modeles (Supermodel, Keisho, Flycast,
       MAME, et les dossiers "linuxloader LINK" et "windowsloader LINK",
       que leur chargeur lit par --seed-dir saves) ; rien d'autre a
       recopier : chaque emulateur amorce lui-meme son dossier d'ecriture ;
    6. vide C:\Temp ;
    7. pose l'ecran (Config-Video.ps1) : Windows, NVRAM de Virtua
       Racing au format de l'ecran, Build-Config -resolution ;
    8. Build-Config -status, pour verifier.

  Les fichiers sont effaces pour de bon, pas mis a la corbeille. Les scripts
  de test et de pilotage de C:\Temp sont archives dans le depot
  BackForceFeeder, dossier cabinet-harness.

  Restent a la main, apres : l'adresse reseau de Windows,
  la licence et les ControlSets du BackForceFeeder, la corbeille, puis UWF.

  A lancer depuis une console ouverte en administrateur.

.EXAMPLE
  .\Reset-Cabinet.ps1 -Cabine _link_cab1 -Video LCD_1920x1080p -WhatIf
  .\Reset-Cabinet.ps1 -Cabine _link_cab2 -Video LCD_1920x1080p
#>
param(
  # Identite de la cabine, sa place dans un link. Une borne seule : _link_cab1.
  [Parameter(Mandatory = $true)]
  [ValidatePattern('^_link_cab([1-9]|1[0-6])$')]
  [string]$Cabine,
  # Nombre de bornes du link (Build-Config -linksize : 2, 4... 16). Omis : celui en place.
  [ValidateSet(2, 4, 6, 8, 10, 12, 14, 16)]
  [int]$LinkSize,
  # L'ecran a poser en dernier (LCD_1920x1080p, CRT31_640x480p... : Config-Video.ps1).
  # Omis : la resolution en place.
  [string]$Video,
  # Laisser l'ecran : l'appelant le pose lui-meme apres.
  [switch]$SansVideo,
  [string]$Racine = 'C:\Racecab',
  [string]$Temp = 'C:\Temp',
  # Le dossier de configuration du BackForceFeeder
  [string]$DossierBff = 'C:\Users\Racecab\Documents\BackForceFeeder',
  # Effacer aussi les licences du BackForceFeeder (*.dat), propres a cette machine.
  [switch]$EffacerLicences,
  # Ne pas demander de confirmation.
  [switch]$Oui,
  # Dire ce qui serait fait, sans rien changer.
  [switch]$WhatIf
)
$ErrorActionPreference = 'Stop'
$UTILS = Join-Path $Racine 'Utils'
$BUILD = Join-Path $UTILS 'config\Build-Config.ps1'
$SAVES = Join-Path $Racine 'Saves'
$taille = if ($LinkSize) { @('-linksize', [string]$LinkSize) } else { @() }

function Taille([string]$chemin) {
  $o = (Get-ChildItem -LiteralPath $chemin -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum
  if (-not $o) { return '0 Mo' }
  '{0:N1} Mo' -f ($o / 1MB)
}

function LancerBuild([string[]]$arguments) {
  Write-Host "`n--- Build-Config $($arguments -join ' ')"
  & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $BUILD @arguments
  if ($LASTEXITCODE -ne 0) { throw "Build-Config $($arguments -join ' ') a echoue (code $LASTEXITCODE)" }
}

# Vide un dossier sans le supprimer. Un fichier tenu par un programme est
# signale et laisse en place, le reste est efface.
function Vider([string]$chemin, [string]$garde = '') {
  if (-not (Test-Path -LiteralPath $chemin)) { return }
  foreach ($e in Get-ChildItem -LiteralPath $chemin -Force) {
    if ($garde -and $e.Name -eq $garde) { continue }
    try { Remove-Item -LiteralPath $e.FullName -Recurse -Force -ErrorAction Stop }
    catch { Write-Warning "non efface : $($e.FullName) ($($_.Exception.Message))" }
  }
}

# Les journaux et fichiers de debug que les jeux TeknoParrot (et TeknoParrot
# lui-meme : AMDaemon, ip_log, BudgieLoader) ecrivent en tournant : debug.txt
# (2,3 Go pour Daytona Championship USA), *.dmp, *.stackdump, *.log,
# *log.txt, dans les dossiers de jeux qu'un profil TeknoParrot vise, plus les
# deux Daytona Championship USA. Seulement ceux de 2024 et apres : les plus
# vieux sont venus avec le jeu. Jamais ceux qui sont des donnees du jeu ou de
# l'image systeme d'origine : les voitures fantomes de Hummer
# (ghost_car_stage*.log), les err.log de data\model (Dead Heat, Maximum Heat,
# Mario Kart), salidas des Gaelco, var\log, XFree86 et ksyms des jeux Linux.
# Releve du 03/11/2026 : 61 fichiers (3 Go) sur Racecab1, 34 (1 Go) sur Racecab2.
function JournauxDesJeux {
  $jeux = @{}
  $games = Join-Path $Racine 'Games'
  foreach ($tp in Get-ChildItem -LiteralPath (Join-Path $Racine 'Emulators') -Directory -Filter 'Teknoparrot*') {
    foreach ($xml in Get-ChildItem -LiteralPath (Join-Path $tp.FullName 'UserProfiles') -Filter *.xml -ErrorAction SilentlyContinue) {
      try { $chemin = ([xml](Get-Content -LiteralPath $xml.FullName -Raw)).GameProfile.GamePath } catch { $chemin = $null }
      if ($chemin -and $chemin.StartsWith("$games\", [StringComparison]::OrdinalIgnoreCase)) {
        $jeux[(Join-Path $games ($chemin.Substring($games.Length + 1).Split('\')[0]))] = 1
      }
    }
  }
  $jeux[(Join-Path $games 'Daytona Championship USA')] = 1
  $jeux[(Join-Path $games 'Daytona Championship USA New Season Edition')] = 1
  $exclus = '\\ghost_car\\|\\data\\model\\|\\salidas\\|\\var\\log|XFree86|ksyms'
  foreach ($j in $jeux.Keys) {
    if (-not (Test-Path -LiteralPath $j)) { continue }
    Get-ChildItem -LiteralPath $j -Recurse -File -Force -ErrorAction SilentlyContinue | Where-Object {
      ($_.Extension -in '.log', '.dmp', '.stackdump' -or $_.Name -eq 'debug.txt' -or $_.Name -like '*log.txt') -and
      $_.FullName -notmatch $exclus -and $_.LastWriteTime -ge [datetime]'2024-01-01' }
  }
}

# Le BackForceFeeder (WPF, l'ancienne GUI ou la console), par son nom : il ne
# tourne pas depuis C:\Racecab.
function ProcessusBff {
  @(Get-Process -Name 'BackForceFeederWPF', 'BackForceFeederGUI', 'BackForceFeeder' -ErrorAction SilentlyContinue)
}

# Normalement d'abord, de force s'il tourne encore apres 15 s, ou depuis WinRM,
# d'ou sa fenetre n'est pas joignable (voir Close-BFF.ps1).
function FermerBff {
  & powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot 'Close-BFF.ps1') -Forcer
  if ($LASTEXITCODE -ne 0) { throw 'le BackForceFeeder tourne encore : le fermer a la main, aucun fichier n a ete efface' }
}

# ------------------------------------------------------------ 1. verifications
if (-not (Test-Path -LiteralPath $BUILD)) { throw "introuvable : $BUILD" }

$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $admin -and -not $WhatIf) { throw 'lancer ce script dans une console PowerShell en administrateur' }

try {
  $uwf = Get-CimInstance -Namespace root\standardcimv2\embedded -ClassName UWF_Filter -ErrorAction Stop
  if ($uwf.CurrentEnabled -or $uwf.NextEnabled) {
    throw "le filtre d'ecriture UWF est actif (maintenant : $($uwf.CurrentEnabled), au prochain demarrage : $($uwf.NextEnabled)) : le desactiver et redemarrer avant"
  }
} catch [Microsoft.Management.Infrastructure.CimException] {
  # UWF non installe : rien a verifier
}

$racineVue = $Racine.TrimEnd('\') + '\'
$enCours = @(Get-CimInstance Win32_Process | Where-Object { $_.ExecutablePath -and $_.ExecutablePath.StartsWith($racineVue, [StringComparison]::OrdinalIgnoreCase) })
if ($enCours) {
  $liste = ($enCours | ForEach-Object { "  $($_.ProcessId) $($_.ExecutablePath)" }) -join "`n"
  $message = "des programmes tournent depuis $Racine, les fermer avant (AttractPlus : Utils\killAttractModePlus.bat) :`n$liste"
  if ($WhatIf) { Write-Warning $message } else { throw $message }
}

# L'ecran : choisi avant tout changement, pour ne pas s'arreter a mi-chemin.
if (-not $SansVideo) {
  $ecran = Join-Path $UTILS 'Config-Video.ps1'
  if (-not (Test-Path -LiteralPath $ecran)) { throw "introuvable : $ecran" }
  if (-not $Video) {
    $Video = try { ([IO.File]::ReadAllText((Join-Path $Racine 'image-version.json')) | ConvertFrom-Json | ForEach-Object { if ($_.monitor) { $_.monitor } elseif ($_.resolution) { "_$($_.resolution)" } }) } catch { }
    # Une image plus ancienne : la resolution est le nom de ce fichier.
    if (-not $Video) { $Video = Get-ChildItem -LiteralPath $Racine -Filter 'Configured_for*.txt' | Select-Object -First 1 | ForEach-Object { $_.BaseName.Substring(14) } }
    if (-not $Video) { throw 'aucune resolution en place : passer -Video' }
  }
}

# ------------------------------------------------------------ 2. le plan
$taches = @(Get-ScheduledTask -ErrorAction SilentlyContinue | Where-Object {
    ($_.Actions | ForEach-Object { "$($_.Execute) $($_.Arguments)" }) -match [regex]::Escape($Temp.TrimEnd('\') + '\') })
$tempVu = $Temp.TrimEnd('\') + '\'
# jamais ce script ni la console qui l'a lance
$parent = (Get-CimInstance Win32_Process -Filter "ProcessId = $PID").ParentProcessId
$outils = @(Get-CimInstance Win32_Process | Where-Object {
    $_.ProcessId -ne $PID -and $_.ProcessId -ne $parent -and (
      ($_.ExecutablePath -and $_.ExecutablePath.StartsWith($tempVu, [StringComparison]::OrdinalIgnoreCase)) -or
      ($_.Name -match '^(powershell|pwsh|wscript|cscript|cmd)\.exe$' -and $_.CommandLine -and $_.CommandLine.IndexOf($tempVu, [StringComparison]::OrdinalIgnoreCase) -ge 0)) })
$travail = @(Get-ChildItem -LiteralPath $Racine -Directory -Force | Where-Object { $_.Name -match '^(_a_supprimer-.*|_sauvegardes|_tests_.*)$' })
$stats = Join-Path $Racine 'AttractPlus\stats'
$lastRun = Join-Path $Racine 'AttractPlus\last_run.log'
$licences = @(if ($EffacerLicences) { Get-ChildItem -LiteralPath $DossierBff -Filter *.dat -File -ErrorAction SilentlyContinue })
$temoinsAssistant = @('calibration_done', 'calibration_done.flag' | ForEach-Object { Join-Path $UTILS "Assistant_BFF\$_" } | Where-Object { Test-Path -LiteralPath $_ })
$journaux = @(JournauxDesJeux)
$tailleJournaux = '{0:N1} Mo' -f ((($journaux | Measure-Object Length -Sum).Sum) / 1MB)

Write-Host "`n=== Remise a zero de la borne : cabine $Cabine"
Write-Host "`nArreter :"
$bff = @(ProcessusBff)
if (-not $taches -and -not $outils -and -not $bff) { Write-Host '  rien' }
foreach ($p in $bff) { Write-Host "  $($p.Name) ($($p.Id))" }
foreach ($t in $taches) { Write-Host "  tache planifiee '$($t.TaskName)' (arretee puis desactivee)" }
foreach ($p in $outils) { Write-Host "  programme $($p.ProcessId) : $($p.CommandLine)" }
Write-Host "`nEffacer pour de bon :"
Write-Host ("  {0,-48} {1}" -f "$SAVES\*", (Taille $SAVES))
Write-Host ("  {0,-48} {1}" -f "$tempVu*", (Taille $Temp))
Write-Host ("  {0,-48} {1}" -f "$stats\*", (Taille $stats))
foreach ($d in $travail) { Write-Host ("  {0,-48} {1}" -f $d.FullName, (Taille $d.FullName)) }
Write-Host ("  {0,-48} {1}" -f "journaux des jeux TeknoParrot ($($journaux.Count))", $tailleJournaux)
foreach ($f in $licences) { Write-Host "  licence BFF $($f.Name) (propre a cette machine)" }
foreach ($f in $temoinsAssistant) { Write-Host "  $f" }
Write-Host "`nReposer :"
Write-Host "  Build-Config -cabinet $Cabine -forcenvram$(if ($LinkSize) { " -linksize $LinkSize" })"
if (-not $SansVideo) { Write-Host "  ecran $Video" }

if ($WhatIf) {
  LancerBuild (@('-cabinet', $Cabine, '-forcenvram', '-whatif') + $taille)
  Write-Host "`n-WhatIf : rien n'a ete change."
  return
}
if (-not $Oui) {
  $reponse = Read-Host "`nEffacer tout cela ? (o/N)"
  if ($reponse -notmatch '^\s*(o|oui|y|yes)\s*$') { Write-Host 'abandon, rien change'; return }
}

# ------------------------------------------------------------ 3. outils de test
foreach ($t in $taches) {
  Stop-ScheduledTask -InputObject $t -ErrorAction SilentlyContinue
  Disable-ScheduledTask -InputObject $t | Out-Null
  Write-Host "tache '$($t.TaskName)' arretee et desactivee"
}
foreach ($p in $outils) {
  Stop-Process -Id $p.ProcessId -Force -ErrorAction SilentlyContinue
  Write-Host "programme $($p.ProcessId) $($p.Name) arrete"
}

if (ProcessusBff) { FermerBff; Write-Host 'BackForceFeeder ferme' }

# ------------------------------------------------------------ 4. menage
# Les journaux des mises a jour restent.
Vider $SAVES 'UpdateScript'
Vider $stats
if (Test-Path -LiteralPath $lastRun) { Remove-Item -LiteralPath $lastRun -Force }
foreach ($d in $travail) {
  try { Remove-Item -LiteralPath $d.FullName -Recurse -Force -ErrorAction Stop }
  catch { Write-Warning "non efface : $($d.FullName) ($($_.Exception.Message))" }
}
foreach ($f in $journaux) {
  try { Remove-Item -LiteralPath $f.FullName -Force -ErrorAction Stop }
  catch { Write-Warning "non efface : $($f.FullName) ($($_.Exception.Message))" }
}
Write-Host "Saves, statistiques d'AttractPlus, dossiers de travail et journaux des jeux vides"

foreach ($f in @($licences | ForEach-Object FullName) + $temoinsAssistant) {
  try { Remove-Item -LiteralPath $f -Force -ErrorAction Stop; Write-Host "efface : $f" }
  catch { Write-Warning "non efface : $f ($($_.Exception.Message))" }
}

# ------------------------------------------------------------ 5. cabine et NVRAM
LancerBuild (@('-cabinet', $Cabine, '-forcenvram') + $taille)

# ------------------------------------------------------------ 6. C:\Temp
Vider $Temp
Write-Host "$Temp vide"

# ------------------------------------------------------------ 7. resolution
if (-not $SansVideo) {
  Write-Host "`n--- ecran $Video"
  & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $ecran -Screen $Video -Yes -Root $Racine
  if ($LASTEXITCODE -ne 0) { Write-Warning "Config-Video -Screen $Video a rendu le code $LASTEXITCODE" }
}

# ------------------------------------------------------------ 8. verification
LancerBuild @('-status')

Write-Host @"

Remise a zero terminee pour $Cabine. Restent, a la main :
  - adresse reseau de Windows, bornes reliees seulement ;
  - BackForceFeeder : poser maintenant la licence de la machine (son ID
    s'affiche au demarrage de BFF), ControlSets du panneau, etalonnage ;
  - vider la corbeille ;
  - le controle final (IMAGE.md 2.13), puis UWF si la borne doit etre protegee,
    avec $SAVES comme seule exclusion.
"@
