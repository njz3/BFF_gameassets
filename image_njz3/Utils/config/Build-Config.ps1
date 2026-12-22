<#
.SYNOPSIS
  Builds the emulators' configuration of a Racecab cabinet from ONE template per file and a few tables
  of values, for a screen resolution, a cabinet identity and a link size.

.DESCRIPTION
  Build-Config.ps1 writes every configuration file that depends on the screen, on the cabinet's place
  in a link, or on the number of linked cabinets, and lays the settings models (NVRAM, game settings)
  of the cabinet. It replaces one hand-made copy per combination: each file has ONE template, and the
  values come from tables.

  Called with no action (or with -help), it only prints this help.

  THREE AXES THAT DO NOT MIX
  ==========================

    Resolution  (-resolution)  a property of the SCREEN. It only produces CONFIGURATION: change it as
                               often as you like (LCD Full HD, CRT 640x480, super-resolution...),
                               nothing is reset, no NVRAM is touched, no best time is lost.
    Cabinet     (-cabinet)     a property of the MACHINE: its place in a link, _link_cab1 to
                               _link_cab16. It also touches STATE: the NVRAM and settings models of
                               the link variants (cabinet number, MAIN/SUB, PCB ID...).
    Link size   (-linksize)    how many cabinets play together (2, 4, 6... 16). It sets the ring
                               (each cabinet sends to the next one, the last one to the first one),
                               the list of addresses the link launchers read, and the models for
                               more than two cabinets. It also touches STATE, like -cabinet.

  Playing solo or linked is NOT an axis: the player picks the Single or the Multi list in
  AttractPlus at each game, and every cabinet, whatever its identity, also plays solo. The solo
  launchers never read the identity.

  The values in place are remembered:
    resolution  C:\Racecab\image-version.json      ("resolution", and "monitor"; written by this script)
    cabinet     C:\Racecab\Utils\set_cab_id.bat      (set CAB_ID=_link_cabN, rewritten by -cabinet)
    link size   C:\Racecab\Utils\set_link.bat        (SET LINK_SIZE=<N>, written by this script)
  An omitted axis keeps the value in place.

  THE RULE THAT MATTERS: STATE IS ONLY LAID WHEN IT REALLY CHANGES
  ================================================================

  A FOLDER or SAVES target (see TARGETS) carries state: the NVRAM keep the service-menu settings AND
  the best times. Such a target is only laid again when the cabinet or the link size really changed,
  never on a resolution change. The live folder carries a witness file, _cabine.txt, saying for which
  cabinet (and link size, when it is not 2: "_link_cab3 4bornes") it was laid. As long as it matches,
  the folder is left alone. -forcenvram lays it again anyway.

  Why this is not negotiable: the mode and cabinet number are NOT patchable in a Supermodel NVRAM.
  Model 3 games check a checksum on their settings record; changing one byte, even a padding zero,
  sends the game back to factory settings. The only safe way is the model folder captured from the
  service menu, and it must never be overwritten by accident.

  THE TABLES (Utils\config\valeurs\)
  ==================================

    resolutions.csv  one line per screen mode, RES = the resolution of a screen of Config-Video.ps1
                     (_1920x1080, _640x480...). Columns: window mode of the loaders (MODE_FENETRE),
                     aspect ratios (ASPECT_CHARGEURS, ASPECT_AP), Flycast rendering (FLYCAST_*),
                     MAME's Virtua Racing view (MAME_VR_VUE), widths and heights...
    cabinets.csv     one line per identity: _single, then _link_cab1.._link_cab16. Columns: LINK_ACTIF,
                     IP_LOCALE (cabinet k = 192.168.1.(3+k)), MASQUE, PORT_LOCAL / PORT_SUIVANT,
                     INDEX_CABINET (k-1), FORCE_FFB, Flycast's server and name (FLYCAST_*), Hikaruloader's
                     COMMUNICATION MODE (HIKARU_LINK: MASTER once per ring, SLAVE elsewhere). IP_SUIVANTE
                     and HIKARU_SUIVANTE of a link cabinet are computed from -linksize (the next cabinet
                     of the ring): their column only serves _single.
    games.csv        per-game values, with -rom only.
    teknoparrot.csv  the resolution fields of each TeknoParrot profile (XML targets).

  Order of the values, the most precise one wins:   resolutions.csv  <  cabinets.csv  <  games.csv
  Computed values, added to every template: LINK_SIZE (the number of linked cabinets), LINK_IPS (the
  addresses of the link's cabinets, cabinet 1 first, comma-separated), HIKARU_COMM (SIMULATED for 2
  cabinets, PROGRAM above: Hikaruloader's simulated comm board links two cabinets at most).

  A {{KEYWORD}} left in an output is an error (no table gives it): better fail than lay a configuration
  with holes.

  TARGETS (Utils\config\targets.csv)
  ==================================

  One line per produced file or folder: TARGET;SOURCE;CAB;TYPE;OPTIONAL;WRITEDIR;TREE
    TARGET    the file or folder produced, relative to -root (C:\Racecab); for STALE and SAVES,
              relative to the write folder (WRITEDIR_ROOT of Utils\set_writedir.bat, C:\Racecab\Saves).
    SOURCE    the template, variant, table or model folder, relative to -root. {{RES}} and {{CAB}} in
              it say which axes the target depends on.
    CAB       _single for a solo target or one that does not depend on the cabinet; __CAB__ for "the
              cabinet of this machine" (or of -forcabinet).
    TYPE      TEMPLATE  a template with {{KEYWORDS}} -> the produced file (UTF-8 without BOM)
              VARIANT   a ready file chosen by its name ({{RES}}, {{CAB}}) -> copied
              FOLDER    a model folder -> copied into the live folder the emulator reads (state)
              SAVES     a model folder -> copied into the emulator's WRITE folder itself (state): for
                        linuxloader and windowsloader, which read a game's settings in their write folder
                        first, then in the game's own folder (shared by solo and every cabinet). The
                        model is arranged as the write folder (<game>\<drive>\<full path>); its files are
                        laid over what is there, nothing else is deleted.
              LINES     a few lines of a file that its program rewrites itself (attract.cfg): replaced or
                        added, the rest kept
              STALE     the copies an emulator keeps of a file in its write folder: deleted when they
                        differ from the SOURCE (just regenerated above), the emulator copies it again
              XML       the resolution fields of the TeknoParrot profiles, from teknoparrot.csv
    OPTIONAL  yes = a missing SOURCE warns and the target is skipped, instead of failing (a variant not
              made for a test resolution, a cabinet without a model yet).
    WRITEDIR  for a FOLDER: the write folder the emulator seeded from this live folder; it is emptied
              when the folder is laid again, so the emulator copies the new NVRAM.
    TREE      yes = a FOLDER arranged per game, copied with its subfolders (and emptied first).

  An emulator whose folder is missing on this machine is skipped with a warning. A target whose SOURCE
  is missing fails, unless OPTIONAL.

  MODELS FOR MORE THAN TWO CABINETS
  =================================

  The model of a link cabinet (NVRAM_link_cabN, saves_link_cabN, nvram_link_cabN, data_link_cabN...) is
  the one of a link of two cabinets for cab1 and cab2, and of the smallest link that holds the cabinet
  for the others. What changes with the link size (a TOTAL MACHINE / LINK MAX setting...) goes in an
  overlay folder <model>_<N>bornes (e.g. Keisho LINK\saves_link_cab1_4bornes), laid over the model when
  -linksize is N. Only the files that differ go there.

  FILES WRITTEN BESIDE THE TARGETS
  ================================

    Utils\set_link.bat                  LINK_SIZE=<N>, LINK_IPS=<ip1>,<ip2>,..., LINK_IP1..LINK_IP<N>:
                                        read by the link launchers (windowsloader, linuxloader).
    Utils\set_cab_network_link_cabK.bat for K = 1..N: LOCALIP, NEXTIP (the next cabinet of the ring),
                                        LOCALPORT / NEXTPORT (15111+K, for MAME's comm ports).
    Utils\set_cab_id.bat                set CAB_ID=..., with -cabinet only (edited in place).
    C:\Racecab\image-version.json      "resolution" in place, its "monitor" when it is known, "cab_id" and
                                        "cab_count". The rest of the file belongs to the image update. The two
                                        .bat files above decide: this only repeats them.
  They are generated: do not edit them by hand, run this script.

  PREPARING A DISK TO CLONE
  =========================

    1. lay the wanted identity and link size:     -cabinet _link_cab1 -linksize 2
    2. start the games, make their settings in their service menu
    3. freeze those settings into the models:      -savemodel
  Step 3 copies the live FOLDER targets TO the model of the cabinet in place (not the SAVES targets,
  whose models are chosen file by file and made by hand, without scores or counters). Do it also after
  an emulator update that changes the NVRAM format: let the game migrate them, then save. A model of a
  link of more than two cabinets is never saved automatically: make its <model>_<N>bornes overlay by
  hand. Utils\Reset-Cabinet.ps1 then empties Saves and calls
  -cabinet <id> -forcenvram: every model is laid again, as on a new disk.

.PARAMETER resolution
  The screen mode to apply: a RES of resolutions.csv (_1920x1080, _640x480, _1024x384...). Omitted: the
  one in place (image-version.json). Normally given by Config-Video.ps1 (menu, or -Screen),
  which also switches Windows to that mode. Configuration only, never state.
  Old name: -res.

.PARAMETER monitor
  With -resolution: the monitor it is for (CRT24_1024x384p, LCD_1920x1080p...), only to be noted in
  image-version.json. Omitted: the one noted stays when it has that resolution.

.PARAMETER cabinet
  Changes the identity of THIS machine: _link_cab1 to _link_cab16 (_link_cab1 for a cabinet alone: it
  plays solo as well; _single, the solo folders' line, is refused). Rewrites set_cab_id.bat,
  then lays everything again, the link models included (state: the link best times of the old identity
  are lost). Rare, usually when a disk is cloned. The cabinet number must not exceed -linksize.
  Old name: -cabine.

.PARAMETER forcabinet
  Prepares the files of ANOTHER identity without touching set_cab_id.bat (to look at, with -whatif, or
  to prepare an image for another machine). Old name: -pourcabine.

.PARAMETER linksize
  How many cabinets play together in a link: 2, 4, 6, 8, 10, 12, 14 or 16. Sets the ring, the addresses
  given to the link launchers (only the cabinets of the link: a game such as Daytona USA 3, K.O. Drive
  or Sega Racing Classic takes its number of cabinets from that list and would wait for an absent one),
  Hikaruloader's comm board, and the <model>_<N>bornes overlays. Omitted: the one in place (2 when
  set_link.bat is missing). Old name: -bornes.

.PARAMETER apply
  Applies the configuration again with every axis in place (resolution, cabinet, link size): for after
  a change of a template, a table or targets.csv. Equivalent to giving the values in place explicitly.

.PARAMETER savemodel
  Copies the live FOLDER targets TO the model of the cabinet in place, to freeze settings before a
  clone. Checks everything before writing anything. Not for SAVES targets, nor for a link of more than
  two cabinets (make those models by hand). Old name: -enregistrermodele.

.PARAMETER forcenvram
  Lays the FOLDER and SAVES targets again even if the cabinet and link size did not change. Only to
  start again from the models: the best times are lost. Old name: -forcernvram.

.PARAMETER status
  Writes nothing: says the resolution, cabinet and link size in place, for which cabinet each FOLDER /
  SAVES target was laid, and reads back in the laid Supermodel NVRAM what they really say about the
  link mode and the cabinet number (nvram-link-offsets.csv). Old name: -etat.

.PARAMETER rom
  Adds the values of that game's line of games.csv (for a per-game template).

.PARAMETER root
  The image's root folder. Default C:\Racecab. Old name: -racine.

.PARAMETER whatif
  Says what would be written, laid or deleted, without writing anything.

.PARAMETER help
  Prints this help (also printed when no action is given).

.EXAMPLE
  .\Build-Config.ps1
  .\Build-Config.ps1 -help
  Get-Help .\Build-Config.ps1 -Full
  Prints this help. Nothing is written.

.EXAMPLE
  .\Build-Config.ps1 -status
  What is in place: resolution, cabinet, link size, the witness of each model folder, and what the
  Supermodel NVRAM really hold.

.EXAMPLE
  .\Build-Config.ps1 -resolution _640x480 -whatif
  .\Build-Config.ps1 -resolution _640x480
  Switches the configuration to a 31 kHz CRT in 640x480 (look first, then do). Usually run by
  Config-Video.ps1 -Screen CRT31_640x480p, which also changes the Windows display mode.

.EXAMPLE
  .\Build-Config.ps1 -apply
  After editing a template (for example Emulators\windowsloader\windowsloader.ini.template) or
  targets.csv: writes everything again with the resolution, cabinet and link size in place. Models are
  kept (their witness matches).

.EXAMPLE
  .\Build-Config.ps1 -cabinet _link_cab2
  This machine becomes cabinet 2 of a link of two (the link size in place). Its link models are laid.

.EXAMPLE
  .\Build-Config.ps1 -linksize 4 -cabinet _link_cab3
  This machine becomes cabinet 3 of a link of four: the ring is .4 -> .5 -> .6 -> .7 -> .4, the link
  launchers get the four addresses, Hikaruloader switches to its PROGRAM comm board, and the cab3
  models (with their _4bornes overlays) are laid. Run -linksize 4 on the three other cabinets too
  (cab1 and cab2 get their own _4bornes overlays).

.EXAMPLE
  .\Build-Config.ps1 -linksize 2
  Back to a link of two on cab1 or cab2: the ring closes on cabinet 2 again and the link models are laid
  again without their 4-cabinet overlays.

.EXAMPLE
  .\Build-Config.ps1 -forcabinet _link_cab4 -linksize 4 -whatif
  Shows what cabinet 4 of a link of four would get, without changing this machine.

.EXAMPLE
  .\Build-Config.ps1 -savemodel -whatif
  .\Build-Config.ps1 -savemodel
  After making service-menu settings (free play, link ID...) on this cabinet: freezes the live FOLDER
  targets into its models, so a cloned disk starts with them.

.EXAMPLE
  .\Build-Config.ps1 -apply -forcenvram
  Lays every model again (FOLDER and SAVES), as Reset-Cabinet does before a clone. The best times are
  lost.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File C:\Racecab\Utils\config\Build-Config.ps1 -status
  The same from a cmd console or a .bat file.

.NOTES
  Laid on the cabinets in C:\Racecab\Utils\config\, with targets.csv and valeurs\. Source: the
  gameassets repository, image_njz3\Utils\config\. The tracking notes of the image (IMAGE.md) describe
  the history of each target.
#>
[CmdletBinding(PositionalBinding = $false)]
param(
    [Alias('res')][string]$resolution,
    [Alias('moniteur')][string]$monitor,
    [Alias('cabine')][string]$cabinet,
    [Alias('pourcabine')][string]$forcabinet,
    [Alias('bornes')][ValidateSet(2, 4, 6, 8, 10, 12, 14, 16)][int]$linksize,
    [switch]$apply,
    [Alias('enregistrermodele')][switch]$savemodel,
    [Alias('forcernvram')][switch]$forcenvram,
    [Alias('etat')][switch]$status,
    [string]$rom,
    [Alias('racine')][string]$root = 'C:\Racecab',
    [switch]$whatif,
    [switch]$help
)
# No action (or -help): the help only, nothing written.
$actions = 'resolution', 'cabinet', 'forcabinet', 'linksize', 'apply', 'savemodel', 'forcenvram', 'status'
if ($Help -or -not ($actions | Where-Object { $PSBoundParameters.ContainsKey($_) })) {
    Get-Help -Name $MyInvocation.MyCommand.Path -Full | Out-String -Width 120 | Write-Output
    return
}
# The rest of the script keeps its French names for these values.
$Res = $Resolution; $Cabine = $Cabinet; $PourCabine = $ForCabinet; $Bornes = $LinkSize
$EnregistrerModele = $SaveModel; $ForcerNvram = $ForceNvram; $Etat = $Status; $Racine = $Root
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$TEMOIN = '_cabine.txt'

# Les commentaires sont retires AVANT la conversion : sinon la premiere ligne
# du fichier, commentaire compris, servirait d'en-tete de colonnes.
function LireCsv([string]$chemin) {
    if (-not (Test-Path -LiteralPath $chemin)) { throw "table absente : $chemin" }
    $l = @(Get-Content -LiteralPath $chemin | Where-Object { $_.Trim() -and -not $_.TrimStart().StartsWith('#') })
    if ($l.Count -lt 2) { return @() }
    $l | ConvertFrom-Csv -Delimiter ';'
}
function Lire($nom) { LireCsv (Join-Path $here "valeurs\$nom") }

function Ajouter($table, $ligne, $saufColonne) {
    foreach ($p in $ligne.PSObject.Properties) {
        if ($p.Name -eq $saufColonne) { continue }
        if ($null -eq $p.Value) { $table[$p.Name] = '' } else { $table[$p.Name] = $p.Value }
    }
}

$SetCabId = Join-Path $Racine 'Utils\set_cab_id.bat'

function LireCabId {
    if (-not (Test-Path -LiteralPath $SetCabId)) { throw "set_cab_id.bat introuvable : $SetCabId" }
    $m = Select-String -LiteralPath $SetCabId -Pattern '(?i)^\s*set\s+CAB_ID\s*=\s*(\S+)' | Select-Object -First 1
    if (-not $m) { throw "CAB_ID absent de $SetCabId" }
    $m.Matches[0].Groups[1].Value
}

function EcrireCabId([string]$valeur) {
    # Edition en place : on ne touche ni aux fins de ligne ni aux commentaires.
    $t = [IO.File]::ReadAllText($SetCabId)
    $motif = '(?m)^(\s*set\s+CAB_ID\s*=\s*)\S+[^\r\n]*'
    # Tester la presence, pas un changement : reposer la meme cabine est permis.
    if (-not [regex]::IsMatch($t, $motif)) { throw "set CAB_ID introuvable dans $SetCabId" }
    $neuf = [regex]::Replace($t, $motif, "`${1}$valeur")
    if (-not $WhatIf) { [IO.File]::WriteAllText($SetCabId, $neuf) }
}

# --- la resolution en place, quand on ne la precise pas --------------------
# image-version.json, a la racine : "resolution", "monitor", "cab_id" et "cab_count", a cote de ce que la
# mise a jour de l'image y note. Une image plus ancienne avait un fichier Configured_for<RES>.txt : il est lu
# quand le json ne dit rien, et retire a la premiere ecriture.
$FICHE = Join-Path $Racine 'image-version.json'
function LireFiche {
    if (Test-Path -LiteralPath $FICHE) {
        try { $o = [IO.File]::ReadAllText($FICHE) | ConvertFrom-Json; if ($o -is [Management.Automation.PSCustomObject]) { return $o } } catch { }
        Write-Warning "illisible, refait : $FICHE"
    }
    New-Object PSObject
}
function LireResEnPlace {
    $res = (LireFiche).resolution
    if ($res) { return "_$res" }
    $t = Get-ChildItem -LiteralPath $Racine -Filter 'Configured_for*.txt' -ErrorAction SilentlyContinue |
         Select-Object -First 1
    if ($t -and $t.BaseName -match '^Configured_for(.+)$') { return $Matches[1] }
    $null
}

# --- le dossier d'ecriture des emulateurs, quand il est actif ---------------
# Utils\set_writedir.bat porte WRITEDIR_ROOT, vide quand il est inactif. Lu
# pour les cibles STALE : les copies qu'un emulateur y garde de ses reglages.
function LireWriteDir {
    $f = Join-Path $Racine 'Utils\set_writedir.bat'
    if (-not (Test-Path -LiteralPath $f)) { return '' }
    $m = Select-String -LiteralPath $f -Pattern '(?i)^\s*set\s+WRITEDIR_ROOT\s*=\s*(.*?)\s*$' | Select-Object -Last 1
    if ($m) { $m.Matches[0].Groups[1].Value } else { '' }
}

function EcrireEnPlace([string]$res, [string]$cab, [int]$bornes) {
    if ($WhatIf) { return }
    $o = LireFiche
    $ecran = if ($Monitor) { $Monitor } elseif ($o.monitor -match ([regex]::Escape($res) + '[pi]$')) { $o.monitor } else { '' }
    $valeurs = [ordered]@{ monitor = $ecran; resolution = $res.TrimStart('_'); cab_id = (NumeroCabine $cab); cab_count = $bornes }
    foreach ($n in $valeurs.Keys) { $o | Add-Member -NotePropertyName $n -NotePropertyValue $valeurs[$n] -Force }
    # A cote puis a sa place : une coupure ne laisse pas un fichier a moitie ecrit.
    [IO.File]::WriteAllText("$FICHE.neuf", ($o | ConvertTo-Json -Depth 6), (New-Object Text.UTF8Encoding $false))
    Move-Item -LiteralPath "$FICHE.neuf" -Destination $FICHE -Force
    Get-ChildItem -LiteralPath $Racine -Filter 'Configured_for*.txt' -ErrorAction SilentlyContinue |
        Remove-Item -Force
}

# --- quelle cabine, quelle resolution -------------------------------------
if ($Cabine -and $PourCabine) { throw '-Cabine et -PourCabine s excluent' }
# _single n'est que la ligne des dossiers solo : des cibles link n'ont pas de
# modele _single. Refuse ici, avant toute ecriture.
if ('_single' -in $Cabine, $PourCabine) {
    throw '_single n est pas une identite de borne : une borne seule prend _link_cab1. Rien n a ete change.'
}

$cabAvant = LireCabId
if ($Cabine) {
    # set_cab_id.bat n'est reecrit qu'apres les verifications (la cabine dans
    # cabinets.csv, et dans le link : voir plus bas)
    $Cab = $Cabine
} elseif ($PourCabine) {
    $Cab = $PourCabine
} else {
    $Cab = $cabAvant
}

if (-not $Res) {
    $Res = LireResEnPlace
    if (-not $Res) {
        throw 'aucune resolution en place (image-version.json) : precisez -resolution'
    }
}

$r = Lire 'resolutions.csv' | Where-Object { $_.RES -eq $Res }
if (-not $r) { throw "resolution inconnue : $Res" }
if ($Monitor -and $Monitor -notmatch ('^(LCD|CRT)\w*' + [regex]::Escape($Res) + '[pi]$')) { throw "$Monitor n est pas un ecran de resolution $Res" }

# --- la taille du link ------------------------------------------------------
# Utils\set_link.bat la garde (LINK_SIZE) avec les adresses des bornes du
# link (LINK_IPS), lues par les lanceurs link. Les bornes forment un anneau :
# la borne k emet vers la k+1, la derniere vers la premiere. Les adresses
# viennent de cabinets.csv (IP_LOCALE).
$SetLink = Join-Path $Racine 'Utils\set_link.bat'
function LireBornes {
    if (-not (Test-Path -LiteralPath $SetLink)) { return 2 }
    $m = Select-String -LiteralPath $SetLink -Pattern '(?i)^\s*set\s+LINK_SIZE\s*=\s*(\d+)' | Select-Object -First 1
    if ($m) { [int]$m.Matches[0].Groups[1].Value } else { 2 }
}
$bornesAvant = LireBornes
if (-not $Bornes) { $Bornes = $bornesAvant }
$lignesCab = @(Lire 'cabinets.csv')
function NumeroCabine([string]$cab) { if ($cab -match '^_link_cab(\d+)$') { [int]$Matches[1] } else { 0 } }
function IpCabine([int]$k) {
    $l = $lignesCab | Where-Object { $_.CAB -eq "_link_cab$k" }
    if (-not $l -or -not $l.IP_LOCALE) { throw "cabinets.csv : pas d adresse pour _link_cab$k (link a $Bornes bornes)" }
    $l.IP_LOCALE
}
$ipsLink = @(1..$Bornes | ForEach-Object { IpCabine $_ })
# Le temoin d'une cible qui depend de la cabine dit aussi la taille du link,
# sauf a deux bornes (les temoins d'avant le 25/11/2026 restent valables).
function TemoinPour([string]$cab) {
    if ((NumeroCabine $cab) -and $Bornes -ne 2) { "$cab $($Bornes)bornes" } else { $cab }
}

function ValeursPour([string]$cab) {
    $v = @{}
    Ajouter $v $r 'RES'
    $c = $lignesCab | Where-Object { $_.CAB -eq $cab }
    if (-not $c) { throw "cabinet inconnu : $cab" }
    Ajouter $v $c 'CAB'
    # L'anneau suit la taille du link : la borne suivante de la derniere est
    # la premiere. Une cabine hors du link (cab3 dans un link a 2) n'a pas de
    # place : on le refuse plutot que de deposer un anneau faux.
    $k = NumeroCabine $cab
    if ($k) {
        if ($k -gt $Bornes) { throw "la cabine $cab n est pas dans un link a $Bornes bornes : passer -linksize" }
        $suivante = $ipsLink[$k % $Bornes]
        $v['IP_SUIVANTE'] = $suivante
        $v['HIKARU_SUIVANTE'] = $suivante
    }
    # hikaruloader : la carte de communication simulee relie deux bornes au
    # plus ; au-dela, l'emulation du programme de la carte (PROGRAM).
    $v['HIKARU_COMM'] = if ($Bornes -le 2) { 'SIMULATED' } else { 'PROGRAM' }
    $v['LINK_SIZE'] = [string]$Bornes
    $v['LINK_IPS'] = $ipsLink -join ','
    if ($Rom) {
        $j = Lire 'games.csv' | Where-Object { $_.ROM -eq $Rom }
        if ($j) { Ajouter $v $j 'ROM' }
    }
    $v
}

# --- ecrire un champ dans un profil TeknoParrot -------------------------
# Les profils sont reguliers : <FieldName>X</FieldName> suivi immediatement
# de <FieldValue>Y</FieldValue>. On remplace la valeur sans rien reformater,
# et SEULEMENT pour les champs nommes dans valeurs\teknoparrot.csv : des
# champs comme ShadowMapWidth ou SpecularWidth portent eux aussi des valeurs
# de resolution et casseraient le rendu si on les ecrasait.
function EcrireChampXml([string]$texte, [string]$champ, [string]$valeur) {
    if (-not $champ) { return $texte }
    $motif = '(<FieldName>' + [regex]::Escape($champ) + '</FieldName>\s*<FieldValue>)[^<]*(</FieldValue>)'
    [regex]::Replace($texte, $motif, { param($m) $m.Groups[1].Value + $valeur + $m.Groups[2].Value })
}

# Les deux mots-cles de NOM de fichier, qui disent de quels axes une
# VARIANT ou un FOLDER depend. Ils ne vivent que dans les chemins.
function ResoudreChemin([string]$modele, [string]$cab) {
    $modele.Replace('{{RES}}', $Res).Replace('{{CAB}}', $cab)
}

# TREE : un FOLDER range par jeu (linuxloader), recopie avec ses
# sous-dossiers. Ailleurs, un sous-dossier du modele est une remise.
function Arborescent($t) {
    $t.TYPE -eq 'SAVES' -or ($t.PSObject.Properties['TREE'] -and $t.TREE -match '(?i)^\s*(yes|oui|true|1)\s*$')
}

# SAVES : un FOLDER dont le dossier vivant est le dossier d'ecriture lui-meme
# (TARGET relative a WRITEDIR_ROOT, {{CAB}} permis). Pour linuxloader et
# windowsloader : le jeu lit ses reglages dans le dossier d'ecriture de la
# variante, a defaut dans son propre dossier, commun au solo et aux cabines.
# Les modeles (partie gratuite, etalonnage, et en link ce qui est propre a une
# cabine : numero de cabine, MAIN/SUB, PCB-ID) vivent dans le dossier de
# l'emulateur (saves_single, <emulateur> LINK\saves_link_cabN) et sont poses
# dans le dossier d'ecriture, ranges par jeu avec leurs sous-dossiers, par-
# dessus ce qui y est (le dossier n'est pas vide avant). Sans dossier
# d'ecriture, rien a faire.
function SortieSaves($t, [string]$cab) {
    $ecr = LireWriteDir
    if (-not $ecr) { return $null }
    Join-Path $ecr (ResoudreChemin $t.TARGET $cab)
}

$cibles = LireCsv (Join-Path $here 'targets.csv')

# --- relire ce qu'une NVRAM Supermodel dit vraiment -----------------------
# Le 93C46 est un composant 16 bits que Supermodel range en mots
# little-endian : l'octet LOGIQUE i est l'octet PHYSIQUE i^1. Les offsets de
# nvram-link-offsets.csv sont logiques et relatifs au bloc, car les offsets
# de FICHIER changent d'un build de Supermodel a l'autre (sa version et le
# chemin source du bloc, de longueur variable, sont en clair dans l'en-tete).
function Bloc93C46([string]$fichier) {
    $o = [IO.File]::ReadAllBytes($fichier)
    if ($o.Length -lt 16) { return $null }
    $i = [BitConverter]::ToUInt32($o, 0)
    while ($i + 12 -le $o.Length) {
        $total = [BitConverter]::ToUInt32($o, $i)
        $ln = [BitConverter]::ToUInt32($o, $i + 4)
        $lc = [BitConverter]::ToUInt32($o, $i + 8)
        if ($total -le 12 -or $i + $total -gt $o.Length) { break }
        $nom = [Text.Encoding]::ASCII.GetString($o, $i + 12, [Math]::Max(0, $ln - 1))
        if ($nom -eq '93C46') { return $o[($i + 12 + $ln + $lc)..($i + $total - 1)] }
        $i += $total
    }
    $null
}

if ($Etat) {
    "cabine en place     : $Cab"
    "resolution en place : $Res"
    "link en place       : $Bornes bornes ($($ipsLink -join ', '))"
    $table = $null
    $csvOff = Join-Path $here 'nvram-link-offsets.csv'
    if (Test-Path -LiteralPath $csvOff) { $table = LireCsv $csvOff }
    foreach ($t in $cibles) {
        if ($t.TYPE -notin 'FOLDER', 'SAVES') { continue }
        $vivant = if ($t.TYPE -eq 'SAVES') { SortieSaves $t $Cab } else { Join-Path $Racine $t.TARGET }
        $nom = ResoudreChemin $t.TARGET $Cab
        if (-not $vivant) { ''; "$nom : pas de dossier d ecriture"; continue }
        $pose = Join-Path $vivant $TEMOIN
        $poseCab = if (Test-Path -LiteralPath $pose) { (Get-Content -LiteralPath $pose -Raw).Trim() } else { '(aucun temoin)' }
        ''
        "$nom : pose pour $poseCab"
        if (-not $table) { continue }
        foreach ($f in (Get-ChildItem -LiteralPath $vivant -File -Filter '*.nv' -ErrorAction SilentlyContinue)) {
            $champs = @($table | Where-Object {
                $_.JEU -eq $f.BaseName -and $_.OFFSET -and $_.SENS -notmatch 'somme de controle' })
            if (-not $champs) { continue }
            $b = Bloc93C46 $f.FullName
            if (-not $b) { continue }
            $dit = foreach ($c in $champs) {
                $o = [Convert]::ToInt32($c.OFFSET, 16)
                '{0:X2} = {1}' -f $b[$o -bxor 1], $c.SENS
            }
            "   {0,-16} {1}" -f $f.BaseName, ($dit -join ' | ')
        }
    }
    return
}

# --- figer les reglages courants dans les modeles --------------------------
if ($EnregistrerModele) {
    "enregistrement des modeles pour la cabine $Cab"
    # Deux passes : on verifie TOUT avant d'ecrire quoi que ce soit. Sinon un
    # refus sur la deuxieme cible laisserait la premiere deja ecrasee.
    $aFaire = @()
    foreach ($t in $cibles) {
        # Un modele SAVES ne garde que des reglages choisis fichier par
        # fichier : l'enregistrer depuis le dossier d'ecriture y mettrait les
        # scores, les compteurs et les journaux. Il se refait a la main.
        if ($t.TYPE -eq 'SAVES') {
            Write-Warning "$($t.TARGET) (SAVES) : modele a refaire a la main ($(ResoudreChemin $t.SOURCE $Cab)), pas enregistre"
            continue
        }
        if ($t.TYPE -ne 'FOLDER') { continue }
        $cabCible = if ($t.CAB -eq '__CAB__') { $Cab } else { $t.CAB }
        $vivant = Join-Path $Racine $t.TARGET
        if (-not (Test-Path -LiteralPath $vivant)) {
            Write-Warning "dossier vivant absent : $vivant"
            continue
        }
        # Avec un dossier d'ecriture, ce que les parties ont change est la-bas
        # (<emulateur>_<identite>\<jeu>\...), pas dans le dossier en place :
        # l'enregistrer d'ici figerait l'etat d'avant le dossier d'ecriture.
        if ($t.WRITEDIR -and (LireWriteDir)) {
            Write-Warning "$($t.TARGET) : les parties ecrivent dans $(LireWriteDir)\$(ResoudreChemin $t.WRITEDIR $cabCible), le modele est pris dans le dossier en place"
        }
        $pose = Join-Path $vivant $TEMOIN
        $poseCab = if (Test-Path -LiteralPath $pose) { (Get-Content -LiteralPath $pose -Raw).Trim() } else { '' }
        if ($poseCab -and $poseCab -ne (TemoinPour $cabCible)) {
            throw "$vivant contient la cabine $poseCab, pas $(TemoinPour $cabCible) : enregistrer l ecraserait avec les reglages d une autre cabine"
        }
        # Le modele de base est celui d'un link a deux bornes ; ce qui change
        # avec plus de bornes va dans une surcouche <modele>_<N>bornes, faite a
        # la main (seuls les fichiers qui different).
        if ((NumeroCabine $cabCible) -and $Bornes -ne 2) {
            Write-Warning "$($t.TARGET) : link a $Bornes bornes, modele a refaire a la main dans $(ResoudreChemin $t.SOURCE $cabCible)_$($Bornes)bornes, pas enregistre"
            continue
        }
        $aFaire += [pscustomobject]@{
            Cible    = $t.TARGET
            Vivant   = $vivant
            Modele   = Join-Path $Racine (ResoudreChemin $t.SOURCE $cabCible)
            NomCourt = ResoudreChemin $t.SOURCE $cabCible
            # Avec ses sous-dossiers pour une cible TREE, a plat sinon, comme a
            # la pose.
            Fichiers = @(Get-ChildItem -LiteralPath $vivant -File -Recurse:(Arborescent $t) | Where-Object { $_.Name -ne $TEMOIN })
        }
    }
    foreach ($a in $aFaire) {
        if ($WhatIf) {
            "[essai] {0} -> {1}  ({2} fichier(s))" -f $a.Cible, $a.NomCourt, $a.Fichiers.Count
        } else {
            New-Item -ItemType Directory -Force -Path $a.Modele | Out-Null
            foreach ($f in $a.Fichiers) {
                $dest = Join-Path $a.Modele $f.FullName.Substring($a.Vivant.TrimEnd('\').Length + 1)
                New-Item -ItemType Directory -Force -Path (Split-Path -Parent $dest) | Out-Null
                Copy-Item -LiteralPath $f.FullName -Destination $dest -Force
            }
            "enregistre {0} fichier(s) : {1} -> {2}" -f $a.Fichiers.Count, $a.Cible, $a.NomCourt
        }
    }
    return
}

# --- les cibles ------------------------------------------------------------
$changementDeCabine = ($Cabine -and $Cabine -ne $cabAvant)
if ($changementDeCabine) { "cabine : $cabAvant -> $Cabine" }
if ($Bornes -ne $bornesAvant) { "link : $bornesAvant -> $Bornes bornes" }
if ((NumeroCabine $Cab) -gt $Bornes) { throw "la cabine $Cab n est pas dans un link a $Bornes bornes : passer -linksize" }
if (-not ($lignesCab | Where-Object { $_.CAB -eq $Cab })) { throw "cabinet inconnu : $Cab (cabinets.csv)" }
if ($Cabine) { EcrireCabId $Cabine }

# La taille du link et les adresses de ses bornes, pour les lanceurs link
# (windowsloader, linuxloader : la liste entiere, la borne 1 en premier), et
# le voisin de chaque borne dans l'anneau pour MAME (adresse et port : les
# ports suivent le numero de la borne, 15112 pour la 1).
$entete = ":: GENERE par Utils\config\Build-Config.ps1 (-Bornes) : ne pas modifier a la main."
$link = @($entete,":: Taille du link et adresses de ses bornes, la borne 1 en premier.",
          "SET LINK_SIZE=$Bornes", "SET LINK_IPS=$($ipsLink -join ',')") +
        @(1..$Bornes | ForEach-Object { "SET LINK_IP$_=$($ipsLink[$_ - 1])" })
$fichiersLink = [ordered]@{ $SetLink = $link }
foreach ($k in 1..$Bornes) {
    $n = $k % $Bornes + 1
    $fichiersLink[(Join-Path $Racine "Utils\set_cab_network_link_cab$k.bat")] = @(
        $entete, ":: Borne $k d un link a $Bornes bornes : elle emet vers la borne $n.",
        "SET LOCALIP=$($ipsLink[$k - 1])", "SET NEXTIP=$($ipsLink[$n - 1])",
        "SET LOCALPORT=$(15111 + $k)", "SET NEXTPORT=$(15111 + $n)")
}
foreach ($f in $fichiersLink.Keys) {
    if ($WhatIf) { "[essai] {0}" -f $f.Substring($Racine.Length + 1) }
    else {
        [IO.File]::WriteAllText($f, (($fichiersLink[$f] -join "`r`n") + "`r`n"), [Text.Encoding]::ASCII)
        "ecrit    {0}  ({1} bornes)" -f $f.Substring($Racine.Length + 1), $Bornes
    }
}

foreach ($t in $cibles) {

    # La colonne CAB d'une cible vaut une identite fixe (_single pour un
    # dossier solo), ou __CAB__ pour "celle de cette machine".
    $cabCible = if ($t.CAB -eq '__CAB__') { $Cab } else { $t.CAB }
    $type = if ($t.TYPE) { $t.TYPE } else { 'TEMPLATE' }
    $sortie = Join-Path $Racine $t.TARGET
    $source = Join-Path $Racine (ResoudreChemin $t.SOURCE $cabCible)
    if ($type -eq 'SAVES') {
        # le nom affiche : la variante de cette cabine, pas le {{CAB}} du tableau
        $t = $t.PSObject.Copy(); $t.TARGET = ResoudreChemin $t.TARGET $cabCible
        $sortie = SortieSaves $t $cabCible
        if (-not $sortie) { "garde    {0}  (pas de dossier d ecriture)" -f $t.TARGET; continue }
    }

    # Un emulateur peut ne pas etre installe sur cette machine : on passe,
    # sans echouer. En revanche, si son dossier existe et que sa source
    # manque, c'est une vraie incoherence et on echoue (voir plus bas).
    # Une cible XML ne designe pas un fichier mais une table de profils :
    # pas de dossier parent a verifier. Pour SAVES, c'est le dossier de
    # l'emulateur, celui du modele, qui dit s'il est installe.
    $dossierCible = if ($type -eq 'SAVES') { Split-Path -Parent $source } else { Split-Path -Parent $sortie }
    if ($type -notin 'XML', 'STALE' -and -not (Test-Path -LiteralPath $dossierCible)) {
        Write-Warning "$($t.TARGET) : $dossierCible absent, emulateur non installe - cible ignoree"
        continue
    }

    # OPTIONAL : une source absente previent au lieu d'echouer. Reserve aux
    # cas ou l'absence est legitime - typiquement une resolution de mise au
    # point qui n'a pas sa variante de liste de jeux.
    $facultatif = $t.PSObject.Properties['OPTIONAL'] -and
                  $t.OPTIONAL -match '(?i)^\s*(yes|oui|true|1)\s*$'
    if ($facultatif -and -not (Test-Path -LiteralPath $source)) {
        Write-Warning "$($t.TARGET) : $(ResoudreChemin $t.SOURCE $cabCible) absent, cible facultative - laissee en l etat"
        continue
    }

    switch ($type) {

        'TEMPLATE' {
            if (-not (Test-Path -LiteralPath $source)) { throw "template absent : $source" }
            $v = ValeursPour $cabCible
            $texte = [IO.File]::ReadAllText($source, [Text.Encoding]::UTF8)
            foreach ($k in $v.Keys) { $texte = $texte.Replace("{{$k}}", [string]$v[$k]) }
            $restants = [regex]::Matches($texte, '\{\{([A-Z_0-9]+)\}\}') |
                        ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique
            if ($restants) { throw "$($t.TARGET) : mot(s)-cle(s) sans valeur : $($restants -join ', ')" }
            if ($WhatIf) {
                "[essai] {0}  (res {1}, cabine {2}) -> {3:N0} octets" -f $t.TARGET, $Res, $cabCible, $texte.Length
            } else {
                $dir = Split-Path $sortie
                if (-not (Test-Path -LiteralPath $dir)) { throw "dossier absent : $dir" }
                [IO.File]::WriteAllText($sortie, $texte, (New-Object Text.UTF8Encoding $false))
                "ecrit    {0}  (res {1}, cabine {2})" -f $t.TARGET, $Res, $cabCible
            }
        }

        'VARIANT' {
            if (-not (Test-Path -LiteralPath $source)) { throw "variante absente : $source" }
            if ($WhatIf) {
                "[essai] {0} <- {1}" -f $t.TARGET, (ResoudreChemin $t.SOURCE $cabCible)
            } else {
                Copy-Item -LiteralPath $source -Destination $sortie -Force
                "copie    {0} <- {1}" -f $t.TARGET, (Split-Path -Leaf $source)
            }
        }

        { $_ -in 'FOLDER', 'SAVES' } {
            # De l'ETAT, pas de la configuration : on ne repose que si la
            # cabine en place differe. Un changement de resolution passe donc
            # ici sans rien toucher, et les meilleurs temps sont preserves.
            if (-not (Test-Path -LiteralPath $source)) { throw "dossier modele absent : $source" }
            $pose = Join-Path $sortie $TEMOIN
            $poseCab = if (Test-Path -LiteralPath $pose) { (Get-Content -LiteralPath $pose -Raw).Trim() } else { '' }
            # Le temoin dit la cabine, et la taille du link pour une cible qui
            # depend de la cabine : changer l'une ou l'autre repose le modele.
            $temoinVoulu = TemoinPour $cabCible
            # Pas de break ici : dans un switch imbrique dans une boucle, il
            # est ambigu. Un simple if/else, et la boucle continue.
            if ($poseCab -eq $temoinVoulu -and -not $ForcerNvram) {
                "garde    {0}  (deja en {1}, rien touche)" -f $t.TARGET, $temoinVoulu
            } else {
            $raison = if ($ForcerNvram) { 'force' } elseif ($poseCab) { "etait en $poseCab" } else { 'aucun temoin' }
            # Un dossier modele est recopie TEL QUEL : une sauvegarde laissee
            # dedans finirait dans le dossier vivant. On les laisse de cote et
            # on le dit, plutot que de les deposer en silence. Une cible TREE
            # est rangee par jeu : recopiee avec ses sous-dossiers, et videe
            # avant, pour qu'un jeu absent du modele n'y reste pas. Un modele
            # SAVES est choisi fichier par fichier, copies de secours des jeux
            # comprises (Settings.bak de H2 Overdrive...) : tout est recopie.
            $recursif = Arborescent $t
            $tous = @(Get-ChildItem -LiteralPath $source -File -Recurse:$recursif | Where-Object { $_.Name -ne $TEMOIN })
            $fichiers = if ($type -eq 'SAVES') { $tous } else { @($tous | Where-Object { $_.Name -notmatch '(?i)\.(bak|old|tmp)$|\.avant-|\.capture-|~$' }) }
            foreach ($x in ($tous | Where-Object { $fichiers -notcontains $_ })) {
                Write-Warning "$($t.TARGET) : $($x.Name) ressemble a une sauvegarde, non recopie (rangez-le dans un sous-dossier)"
            }
            # La surcouche d'un link a plus de deux bornes : <modele>_<N>bornes,
            # posee par-dessus le modele de base (seuls les fichiers qui
            # different, comme les saves_link_cabN_4bornes de Keisho).
            $surcouche = $null
            if ((NumeroCabine $cabCible) -and $Bornes -ne 2) {
                $s = "$($source.TrimEnd('\'))_$($Bornes)bornes"
                if (Test-Path -LiteralPath $s) { $surcouche = $s }
            }
            $fichiersSur = if ($surcouche) { @(Get-ChildItem -LiteralPath $surcouche -File -Recurse:$recursif | Where-Object { $_.Name -ne $TEMOIN }) } else { @() }
            # Un .nv present dans le vivant mais absent du modele garderait
            # l'identite de l'ancienne cabine : il faut le signaler.
            if (Test-Path -LiteralPath $sortie) {
                $noms = $fichiers | ForEach-Object { $_.Name }
                $orphelins = @(Get-ChildItem -LiteralPath $sortie -File -Filter '*.nv' |
                               Where-Object { $noms -notcontains $_.Name })
                foreach ($o in $orphelins) {
                    Write-Warning "$($t.TARGET)\$($o.Name) n est pas dans le modele : il garde l identite de l ancienne cabine"
                }
            }
            # WRITEDIR : le dossier d'ecriture que l'emulateur a amorce depuis
            # ce dossier vivant. Il garde les NVRAM d'avant : on le vide, et
            # l'emulateur le refait depuis les NVRAM posees ici au lancement
            # suivant. Le meme mecanisme que STALE, pour l'etat.
            $ecriture = LireWriteDir
            $aVider = if ($t.WRITEDIR -and $ecriture) { Join-Path $ecriture (ResoudreChemin $t.WRITEDIR $cabCible) } else { $null }
            if ($WhatIf) {
                "[essai] {0} <- {1}  ({2} fichier(s), {3})" -f $t.TARGET, (ResoudreChemin $t.SOURCE $cabCible), $fichiers.Count, $raison
                if ($surcouche) { "[essai]          + {0} ({1} fichier(s))" -f $surcouche.Substring($Racine.Length + 1), $fichiersSur.Count }
                if ($aVider -and (Test-Path -LiteralPath $aVider)) { "[essai] vide     $aVider" }
            } else {
                # SAVES : le dossier d'ecriture garde aussi l'etat des jeux sans
                # modele (meilleurs temps, et leurs propres reglages) ; on ne
                # fait qu'y reposer les fichiers du modele, par-dessus.
                if ($recursif -and $type -ne 'SAVES' -and (Test-Path -LiteralPath $sortie)) { Remove-Item -LiteralPath $sortie -Recurse -Force }
                New-Item -ItemType Directory -Force -Path $sortie | Out-Null
                foreach ($f in $fichiers) {
                    $dest = Join-Path $sortie $f.FullName.Substring($source.TrimEnd('\').Length + 1)
                    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $dest) | Out-Null
                    Copy-Item -LiteralPath $f.FullName -Destination $dest -Force
                }
                foreach ($f in $fichiersSur) {
                    $dest = Join-Path $sortie $f.FullName.Substring($surcouche.Length + 1)
                    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $dest) | Out-Null
                    Copy-Item -LiteralPath $f.FullName -Destination $dest -Force
                }
                Set-Content -LiteralPath $pose -Value $temoinVoulu -Encoding ASCII
                "pose     {0} <- {1}  ({2} fichier(s), {3})" -f $t.TARGET, (ResoudreChemin $t.SOURCE $cabCible), $fichiers.Count, $raison
                if ($surcouche) { "         + {0} ({1} fichier(s))" -f $surcouche.Substring($Racine.Length + 1), $fichiersSur.Count }
                if ($aVider -and (Test-Path -LiteralPath $aVider)) {
                    Remove-Item -LiteralPath $aVider -Recurse -Force
                    "vide     $aVider  (l emulateur le refait depuis $($t.TARGET))"
                }
            }
            }
        }

        'XML' {
            # La SOURCE est une table, un profil par ligne : quel fichier, et
            # sous quels noms de champs sa resolution se regle. Voir
            # valeurs\teknoparrot.csv pour le pourquoi de cette table.
            if (-not (Test-Path -LiteralPath $source)) { throw "table absente : $source" }
            $v = ValeursPour $cabCible
            $faits = 0; $absents = 0; $inchanges = 0
            foreach ($g in (LireCsv $source)) {
                $xml = Join-Path $Racine ('Emulators\{0}\UserProfiles\{1}.xml' -f $g.DOSSIER, $g.PROFIL)
                if (-not (Test-Path -LiteralPath $xml)) { $absents++; continue }
                $octets = [IO.File]::ReadAllBytes($xml)
                $bom = $octets.Length -ge 3 -and $octets[0] -eq 0xEF -and $octets[1] -eq 0xBB -and $octets[2] -eq 0xBF
                $debut = if ($bom) { 3 } else { 0 }
                $texte = [Text.Encoding]::UTF8.GetString($octets, $debut, $octets.Length - $debut)
                $avant = $texte
                $texte = EcrireChampXml $texte $g.CHAMP_LARGEUR $v['LARGEUR']
                $texte = EcrireChampXml $texte $g.CHAMP_HAUTEUR $v['HAUTEUR']
                # Le booleen de resolution personnalisee, quand le profil en a
                # un : sans lui, la largeur et la hauteur restent lettre morte.
                if ($g.CHAMP_ACTIVER) { $texte = EcrireChampXml $texte $g.CHAMP_ACTIVER '1' }
                if ($texte -eq $avant) { $inchanges++; continue }
                if (-not $WhatIf) {
                    # Patcher en place supprime le recours a l'original : on en
                    # garde une copie au tout premier passage.
                    $origine = "$xml.origine"
                    if (-not (Test-Path -LiteralPath $origine)) { Copy-Item -LiteralPath $xml $origine }
                    [IO.File]::WriteAllText($xml, $texte, (New-Object Text.UTF8Encoding $bom))
                }
                $faits++
            }
            $prefixe = if ($WhatIf) { '[essai] ' } else { '' }
            "{0}profils  {1} regle(s) a {2}x{3}, {4} deja bon(s), {5} absent(s)" -f
                $prefixe, $faits, $v['LARGEUR'], $v['HAUTEUR'], $inchanges, $absents
        }

        'STALE' {
            # La TARGET, relative au dossier d'ecriture (jokers permis), designe
            # les copies que l'emulateur y a faites de la SOURCE et qu'il lit a
            # la place de l'original (linuxloader : linuxloader.ini, recopie
            # au premier lancement). La SOURCE vient d'etre regeneree par une
            # cible plus haut : une copie qui en differe est effacee, et
            # l'emulateur la refait depuis l'original au lancement suivant.
            # Une copie identique reste. Sans dossier d'ecriture, rien a faire.
            $ecriture = LireWriteDir
            if (-not $ecriture) {
                "garde    {0}  (pas de dossier d ecriture)" -f $t.TARGET
            } elseif ($WhatIf -and -not (Test-Path -LiteralPath $source)) {
                # Un original qu'une cible TEMPLATE plus haut ecrirait pour la
                # premiere fois (un dossier LINK neuf) : -whatif ne l'a pas ecrit.
                "[essai] efface {0}  (original pas encore ecrit : {1})" -f $t.TARGET, $source
            } else {
                if (-not (Test-Path -LiteralPath $source)) { throw "original absent : $source" }
                # Un fichier binaire (une NVRAM, qui contient des octets nuls)
                # se compare octet par octet : relu comme du texte, deux
                # contenus differents pourraient sembler egaux.
                $octets = [IO.File]::ReadAllBytes($source)
                $binaire = $octets -contains [byte]0
                $original = if ($binaire) { [Convert]::ToBase64String($octets) } else { [IO.File]::ReadAllText($source) -replace "`r`n", "`n" }
                $copies = @(Get-ChildItem -Path (Join-Path $ecriture $t.TARGET) -File -ErrorAction SilentlyContinue)
                $effacees = @($copies | Where-Object {
                    $lu = if ($binaire) { [Convert]::ToBase64String([IO.File]::ReadAllBytes($_.FullName)) } else { [IO.File]::ReadAllText($_.FullName) -replace "`r`n", "`n" }
                    $lu -ne $original })
                if (-not $WhatIf) { foreach ($c in $effacees) { Remove-Item -LiteralPath $c.FullName -Force } }
                $noms = ($effacees | ForEach-Object { Split-Path -Leaf (Split-Path -Parent $_.FullName) }) -join ', '
                "{0}{1}  ({2} copie(s) dans {3}, {4} {5}{6})" -f $(if ($WhatIf) { '[essai] efface ' } else { 'efface   ' }),
                    $t.TARGET, $copies.Count, $ecriture, $effacees.Count, $(if ($WhatIf) { 'a effacer' } else { 'effacee(s)' }),
                    $(if ($noms) { " : $noms" } else { '' })
            }
        }

        'LINES' {
            # Quelques lignes seulement d'un fichier que son programme reecrit
            # lui-meme (attract.cfg, refait par AttractPlus quand on change un
            # reglage dans son menu) : un template complet ecraserait ces
            # reglages a chaque bascule. La SOURCE, a mots-cles comme un
            # template, donne les lignes a poser : une ligne non indentee nomme
            # la section ou elles vont, une ligne indentee est une entree dont
            # le premier mot est la cle. L'entree de meme cle est remplacee
            # dans sa section, ou ajoutee a la fin de la section si elle n'y
            # est pas ; tout le reste du fichier est garde tel quel.
            if (-not (Test-Path -LiteralPath $source)) { throw "lignes absentes : $source" }
            if (-not (Test-Path -LiteralPath $sortie)) { throw "fichier a modifier absent : $sortie" }
            $v = ValeursPour $cabCible
            $modele = [IO.File]::ReadAllText($source, [Text.Encoding]::UTF8)
            foreach ($k in $v.Keys) { $modele = $modele.Replace("{{$k}}", [string]$v[$k]) }
            $restants = [regex]::Matches($modele, '\{\{([A-Z_0-9]+)\}\}') |
                        ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique
            if ($restants) { throw "$($t.TARGET) : mot(s)-cle(s) sans valeur : $($restants -join ', ')" }
            $octets = [IO.File]::ReadAllBytes($sortie)
            $bom = $octets.Length -ge 3 -and $octets[0] -eq 0xEF -and $octets[1] -eq 0xBB -and $octets[2] -eq 0xBF
            $debut = if ($bom) { 3 } else { 0 }
            $texte = [Text.Encoding]::UTF8.GetString($octets, $debut, $octets.Length - $debut)
            $fin = if ($texte -match "`r`n") { "`r`n" } else { "`n" }
            $l = [Collections.Generic.List[string]]($texte -split "`r?`n")
            $section = $null; $poses = @()
            foreach ($m in ($modele -split "`r?`n")) {
                if (-not $m.Trim() -or $m.TrimStart().StartsWith('#')) { continue }
                if ($m -notmatch '^\s') { $section = $m.Trim(); continue }
                if (-not $section) { throw "$($t.SOURCE) : entree hors section : $m" }
                $cle = ($m.Trim() -split '\s+')[0]
                $i = $l.IndexOf($section)
                if ($i -lt 0) { throw "$($t.TARGET) : section '$section' absente" }
                # La section court jusqu'a la prochaine ligne non indentee et non vide.
                $j = $i + 1
                while ($j -lt $l.Count -and ($l[$j] -match '^\s' -or -not $l[$j].Trim())) { $j++ }
                $trouve = -1
                for ($n = $i + 1; $n -lt $j; $n++) { if ($l[$n].Trim() -and ($l[$n].Trim() -split '\s+')[0] -eq $cle) { $trouve = $n; break } }
                if ($trouve -ge 0) { $l[$trouve] = $m }
                else {
                    # Apres la derniere entree de la section, avant ses lignes vides.
                    $p = $j; while ($p -gt $i + 1 -and -not $l[$p - 1].Trim()) { $p-- }
                    $l.Insert($p, $m)
                }
                $poses += $m.Trim() -replace '\s+', ' '
            }
            $neuf = $l -join $fin
            if ($neuf -eq $texte) {
                "garde    {0}  (deja : {1})" -f $t.TARGET, ($poses -join ' ; ')
            } elseif ($WhatIf) {
                "[essai] {0}  <- {1}" -f $t.TARGET, ($poses -join ' ; ')
            } else {
                [IO.File]::WriteAllText($sortie, $neuf, (New-Object Text.UTF8Encoding $bom))
                "regle    {0}  <- {1}" -f $t.TARGET, ($poses -join ' ; ')
            }
        }

        default { throw "$($t.TARGET) : TYPE inconnu '$type'" }
    }
}

EcrireEnPlace $Res $(if ($Cabine) { $Cabine } else { $cabAvant }) $Bornes
if (-not $WhatIf) { "resolution en place : $Res   cabine : $Cab" }
