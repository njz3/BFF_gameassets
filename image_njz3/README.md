Distribution Sega Racer 2022-2026 - njz3

FOR ENGLISH TRANSLATION, PLEASE USE https://www.deepl.com/ or https://translate.google.com/

# A propos

Cette image disque est basée sur un Windows 10 entreprise dont la configuration
a été adaptée aux racecabs.
Elle propose un frontend **AttractMode Plus**, avec la plupart des jeux et
émulateurs pré-configurés pour être jouables immédiatement en mode retour de
force. Tout ce qui concerne les listes de jeux se passe dans
`C:\Racecab\AttractPlus`.
Les dernières versions des émulateurs sont utilisées, en particulier :
- MAME pour les jeux anciens, ou ceux des générations 90/2000 de Namco ou Taito par exemple.
- Keisho et Supermodel pour Sega Model 1, 2 et 3
- Flycast pour Naomi 1/2 et Atomiswave
- hikaruloader pour les jeux Hikaru et Gaelco, et les jeux Naomi en second choix
- Dolphin, dans sa version Triforce, pour les jeux Triforce
- linuxloader pour les jeux d'arcade PC sous Linux (Lindbergh, Namco ES1/N2, Gaelco PC)
- windowsloader pour les jeux d'arcade PC sous Windows (Europa R, Type X, ES3, Ringwide, Ringedge, NU, ALLS, Konami PC, Raw Thrills, Global VR…)

linuxloader et windowsloader, appelés « les deux chargeurs » dans ce document,
remplacent TeknoParrot dans tous les menus. `Emulators\Teknoparrot-latest` reste
sur le disque, hors des menus, pour comparer.

Le retour de force est soit natif à la plateforme ou à l'émulateur (Keisho,
Supermodel, Flycast, hikaruloader, les deux chargeurs), soit généré par le
plugin FFB (MAME seulement). Il a été réglé dans le BackForceFeeder afin de
restituer au plus juste les effets originaux quand c'est possible.
Le mapping des boutons et des axes par défaut est actuellement celui de ma
borne Le Mans à savoir 1 volant, 2 pédales, 1 Start, 2 view buttons, 1 shifter
Up/Down.
Je laisse à chacun le soin de refaire le mapping selon sa borne via mon soft
BackforceFeeder en suivant le nommage déjà pré-établi pour les boutons de
chaque jeu. Il y a des exemples de ControlSets disponibles dans le dossier
```Documents\BackForceFeeder\ControlSets-XXX```

La distribution fonctionne en mode FullHD (1920x1080) sur l'ensemble des jeux.
Elle peut aussi fonctionner en 31 kHz en 640x480p, en 24 kHz à l'aide du
videoamp en 1024x768i ou 1024x384p, ou en 15 kHz avec le videoamp en mode
1280x240p ou 1280x480i (image étirée). Les jeux qui ne connaissent que le 16/9e
gardent alors des bandes noires.


# Configuration Hardware

> **IMPORTANT**
> Au premier démarrage, laissez le temps à Windows de démarrer, puis installez
> vos drivers.

Si vous pouvez connecter votre PC à internet, faites Windows Update pour
récupérer vos drivers automatiquement.
Le SSD est prévu pour fonctionner sur un PC avec :
- un processeur intel 4th gen (ou plus récent), ou un AMD Ryzen.
- 4GB de RAM minimum
- une carte graphique type Nvidia 1030 ou plus récent (1050Ti recommandé)
- une souris ou un clavier USB branché en permanence (ceci afin de pouvoir
utiliser la fonction d'émulation de clavier DInput)
- soit un moniteur LCD FullHD pour profiter de l'ensemble des jeux, soit un
moniteur CRT supportant le 1024x768 (31kHz ou 24kHz entrelacé) pour pratiquement
tous les jeux (les jeux 16/9e avec des bandes noires). Le 15kHz en 1280x240p ou
1280x480i en mode "stretch" est possible aussi ; il convient surtout aux jeux
d'origine 4:3 (MAME, Model 1/2/3, Naomi).


# Configuration Windows

## Reseau

- IP: 192.168.1.4 pour cabine 1 (ou 192.168.1.5 ou .6, .7, .. selon la cabine en multi)
- Masque de sous-réseau: 255.255.255.0
- Passerelle : 192.168.1.254 (modifiable selon votre réseau LAN en 192.168.1.1)
- DNS : 8.8.8.8 ou 8.8.4.4 (DNS de Google)
- Broadcast address: 192.168.1.255

Mettre réseau privé et désactiver le Firewall.

![Configuration réseau](Utils/images/networkconfig.png "Configuration réseau")

Elle se règle dans les paramètres réseau de Windows, sur la carte active.

## Softs pré-installés

Le chemin C:\Racecab\Utils est ajouté dans la variable d'environnement PATH du système.
Sont pré-installés :
- Les redistribuables VC Runtime Visual C++ (x86 et x64) en version 2010 (vcr100), 2012 (vcr110), 2013 (vcr120), 2015-2022 (vcr140).
- Dans les composants Windows (ajout/suppression de composants) : DirectX (ajout composants graphiques windows), DirectPlay (ajout legacy componants/DirectPlay), Lecteur Multimedia
- La font BebasNeue.ttf (certains thèmes s'en servent)
- Les utilitaires comme VLC, TightVNC, WinMerge, Putty, Teamviewer, Firefox.
- vJoy 2.2.2.0 (un périphérique, 4 axes dans l'ordre X, Y, Z, Rx, 32 boutons, tous les effets actifs), BFF
- Si vous voulez passer en mode TESTSIGN ON (pour vjoy non signé sous Windows 11 par exemple), utiliser Universal Watermark Disabler
- dk2win3264_8.22.26.exe (driver dongle de licence) pour avoir le mode test dans le jeu Sega Racing Classic
- rapture3dgame_2.7.4_win.exe (driver son 3D) pour Sega Showdown
- wmv9VCMsetup.exe (decoder VM9 pour windows media player) pour Storm Racer G


## Mots de passe et prise en main à distance

Par défaut, Teamviewer et TightVNC (mode serveur) sont préinstallés.
Le mot de passe de session pour l'utilisateur Racecab (admin) est `racecab`
Le mot de passe pour Teamviewer est `Racecab22!`
Le mot de passe pour VNC est `racecab`

> **ATTENTION :** ces trois mots de passe sont les mêmes sur toutes les copies
> de l'image, et ils donnent un accès distant complet à la machine. Si la
> borne est reliée à un réseau qui n'est pas le vôtre, changez-les au premier
> démarrage, ou désactivez TeamViewer et TightVNC si vous ne vous en servez
> pas.


## Démarrage automatique d'un jeu

Par défaut, deux raccourcis sont installés dans le répertoire de démarrage
automatique
```C:\Users\Racecab\AppData\Roaming\Microsoft\Windows\Start Menu\Programs\Startup``` :
- `startAttractModePlus.bat` (qui lance `C:\Racecab\AttractPlus\attractplus.exe`
  après quelques secondes d'attente, le temps que Windows finisse de démarrer) ;
- `BackForceFeederGUI`.

Si vous souhaitez ne pas faire démarrer automatiquement le frontend, mais un
jeu en particulier, supprimez le raccourci `startAttractModePlus.bat` et créez
-en un autre vers l'émulateur ou le jeu que vous souhaitez lancer.

## FFB dans les émulateurs

Seul MAME passe encore par le plugin FFB (`dinput8.dll`, fork njz3), dans
`C:\Racecab\Emulators\Mame` et `C:\Racecab\Emulators\Mame LINK`. Après un
changement ou une réinstallation de vJoy, y remettre vJoy en volant à retour de
force avec `FFBPluginGUI.exe`, puis vérifier qu'un jeu se lance.

Keisho, Supermodel, Flycast, hikaruloader, linuxloader et windowsloader
produisent eux-mêmes leur retour de force et retrouvent vJoy tout seuls : aucun
plugin n'est à installer, ni dans leur dossier ni dans celui des jeux. Un
ancien plugin laissé dans le dossier d'un jeu doublerait les effets.

# Les deux scripts de configuration : résolution et cabine

Deux choses changent d'une borne à l'autre : le **moniteur** et l'**identité
de la machine** dans un link. Chacune a son script, et les deux aboutissent au
même moteur, `Utils\config\Build-Config.ps1`.

| | Changement de résolution | Configuration de cabine |
|---|---|---|
| C'est une propriété du | moniteur | PC de la borne |
| À lancer | `Utils\Config-Video.cmd` | `Utils\config\Build-Config.ps1 -cabinet` |
| Quand | à chaque changement d'écran | une fois, en général au clonage du disque |
| Ce qu'il écrit | de la **configuration**, uniquement | de la configuration **et** les NVRAM |
| Où il note ce qui est en place | `resolution` et `monitor` dans `C:\Racecab\image-version.json` | `Utils\set_cab_id.bat`, et `_cabine.txt` dans chaque dossier NVRAM |

Le choix **solo ou link** n'est ni l'un ni l'autre : c'est le joueur qui le
fait à chaque partie, en prenant la liste Single ou la liste Multi
d'AttractMode Plus.

## Le changement de résolution, pas à pas

Lancer `Utils\Config-Video.cmd` et choisir l'écran ; en ligne de commande,
`Config-Video.cmd -Screen CRT31_640x480p`. Les fichiers changés sont d'abord copiés
dans `_sauvegardes\screen-<date>`. Dans l'ordre :

1. Il prend la **résolution** de l'écran, ici `_640x480`. C'est elle qu'on
   retrouve dans le nom de toutes les variantes de fichiers (`GFX_640x480.ini`…).
2. `SetResolution.exe -w 640 -h 480 -noprompt` — change la résolution de
   Windows.
3. Pose la NVRAM de Virtua Racing au format de l'écran, 4:3 (`vr_4_3`) ou 16:9
   (`vr_16_9`), dans `Mame`, `Mame LINK`, `Keisho` et `Keisho LINK`. C'est le
   seul jeu dont le format d'image est un réglage de son menu de service.
4. Pour toutes les résolutions, il :
   - recopie les variantes des émulateurs restés en dehors du
     moteur : `GFX<RES>.ini` de Dolphin et des deux Triforce ;
   - appelle `Build-Config.ps1 -resolution <RES>` pour tout le reste : Keisho,
     Supermodel, Flycast, MAME, Hikaruloader, linuxloader, windowsloader et le
     format d'image d'AttractMode Plus. Build-Config laisse enfin le témoin
     `C:\Racecab\image-version.json`, avec le moniteur, la cabine et le nombre de bornes.

Ce que fait Build-Config avec `-resolution` : il lit `Utils\config\targets.csv`, une
ligne par fichier à produire, et traite chaque ligne selon son type.

| Type | Ce qu'il fait | Exemples |
|---|---|---|
| `TEMPLATE` | remplit un `.template` : chaque `{{MOT_CLE}}` reçoit sa valeur | `keisho.ini`, `Supermodel.ini`, `emu.cfg` de Flycast |
| `VARIANT` | recopie le fichier tout fait dont le nom porte `{{RES}}` ou `{{CAB}}` | les `cfg{{CAB}}` de `Mame LINK` |
| `LINES` | remplace quelques lignes d'un fichier que son programme réécrit lui-même | `aspect_ratio` d'`attract.cfg` |
| `FOLDER`, `SAVES` | **rien du tout** sur un changement de résolution | les NVRAM |
| `STALE` | efface, dans le dossier d'écriture (`WRITEDIR_ROOT`), les copies de réglages qui diffèrent de l'original régénéré : l'émulateur les refait au lancement suivant | `Saves\linuxloader_*\linuxloader.ini` |

Les valeurs viennent de trois tables de `Utils\config\valeurs\`, la plus
précise l'emportant : `resolutions.csv` (largeur, hauteur, plein écran,
échelle de rendu, format) < `cabinets.csv` < `games.csv` (réglage propre à un
jeu). Un `{{MOT_CLE}}` resté sans valeur **fait échouer** la génération : mieux
vaut une erreur qu'une configuration à trous.

**Changer de résolution ne réinitialise pas les NVRAM.** Les réglages du menu de
service et les meilleurs temps survivent aux changements d'écran. Seule
exception : Virtua Racing, voir le point 3.

Pour voir ce qui serait fait sans rien écrire :

```
powershell -ExecutionPolicy Bypass -File C:\Racecab\Utils\config\Build-Config.ps1 -resolution _640x480 -whatif
```

**Ajouter une résolution**, c'est : une ligne dans `resolutions.csv`, un
`GFX_<RES>.ini` pour Dolphin et les Triforce, et un écran dans `$SCREENS` de `Config-Video.ps1`.

## La configuration de cabine, pas à pas

Build-Config pose la cabine et, avec `-linksize`, le nombre de bornes du link
(`-whatif` montre ce qui serait fait, sans rien écrire) :

```
powershell -ExecutionPolicy Bypass -File C:\Racecab\Utils\config\Build-Config.ps1 -cabinet _link_cab2
```

1. **Il réécrit `Utils\set_cab_id.bat`** : `set CAB_ID=_link_cab2`. C'est la
   seule source de l'identité ; elle ne se déduit **jamais** de l'adresse IP,
   puisque l'image part chez d'autres, sur d'autres réseaux.
2. **Il régénère la configuration** avec la ligne `_link_cab2` de
   `cabinets.csv` : adresse locale, adresse de la borne suivante, ports,
   index de cabine, force du retour de force en link. C'est ce qui produit le
   `keisho.ini` et le `Supermodel.ini` du dossier LINK, et l'`emu.cfg` de
   Flycast LINK. La résolution en place est gardée.
3. **Il repose les NVRAM**, et c'est le seul moment où il le fait. Pour chaque
   cible `FOLDER`, il compare le témoin `_cabine.txt` du dossier vivant à la
   nouvelle cabine. S'ils diffèrent, il recopie le dossier modèle
   (`NVRAM_link_cab2` pour Supermodel, `saves_link_cab2` pour Keisho,
   `nvram_link_cab2` pour MAME) dans le dossier vivant, puis réécrit le témoin.
   Il vide en même temps le sous-dossier correspondant de `C:\Racecab\Saves`,
   que l'émulateur refait au lancement suivant. Les modèles des deux chargeurs
   (cibles `SAVES`) sont posés directement dans `Saves`.

Pourquoi des dossiers modèles plutôt qu'un réglage : le mode link et le numéro
de cabine sont **dans la NVRAM du jeu**, protégés par une somme de contrôle.
Changer un seul octet fait retomber le jeu aux réglages d'usine. Le seul moyen
sûr est une NVRAM réglée par le jeu lui-même, au menu de service, et capturée.

### Ce qui suit la cabine sans passer par Build-Config

- **Le lanceur MAME link** (`Mame LINK\RunMAMELinkGame.cmd`) lit l'identité
  **à chaque lancement** : `CALL set_cab_id.bat`, puis
  `CALL set_cab_network%CAB_ID%.bat`, qui donne `LOCALIP`, `NEXTIP`,
  `LOCALPORT` et `NEXTPORT`. Ses NVRAM, elles, sont posées par Build-Config.
- **linuxloader et windowsloader** : leurs lanceurs link (dans
  `linuxloader LINK` et `windowsloader LINK`) lisent l'identité, les adresses
  et la liste des bornes du link (`Utils\set_link.bat`) à chaque lancement.

### Les identités disponibles

Une ligne par identité dans `Utils\config\valeurs\cabinets.csv`, de `_single`
à `_link_cab16` : la cabine k a l'adresse 192.168.1.(3+k) et l'index k-1.

> **Une borne seule prend `_link_cab1`.** L'identité n'est que la place de la
> borne dans un link : les lanceurs solo ne la lisent pas, et toutes les bornes
> jouent en solo. `_single` est la ligne des dossiers solo ; elle n'a pas de
> modèles link, et Build-Config la refuse comme identité d'une borne.

Les réglages de link sont prêts pour les cabines 1 et 2 de tous les jeux, et
pour les cabines 3 et 4 de Keisho, Supermodel, Flycast, MAME et linuxloader.
Au-delà, le numéro de cabine se règle au menu de service du jeu.

Les bornes forment un **anneau croissant** : chacune émet vers la suivante, la
dernière vers la première. La taille de l'anneau est celle du link,
`Build-Config.ps1 -linksize N` (2, 4, 6… 16 ; 2 par défaut) :

| -linksize 4 | Adresse | Borne suivante | MAME : port local → suivant |
|---|---|---|---|
| `_link_cab1` | 192.168.1.4 | 192.168.1.5 | 15112 → 15113 |
| `_link_cab2` | 192.168.1.5 | 192.168.1.6 | 15113 → 15114 |
| `_link_cab3` | 192.168.1.6 | 192.168.1.7 | 15114 → 15115 |
| `_link_cab4` | 192.168.1.7 | 192.168.1.4 | 15115 → 15112 |

### Changer la taille du link

Sur **chaque** borne du link, la même taille et sa propre identité :

```
powershell -ExecutionPolicy Bypass -File C:\Racecab\Utils\config\Build-Config.ps1 -linksize 4 -cabinet _link_cab3
```

Build-Config écrit alors :
- `Utils\set_link.bat` (`LINK_SIZE`, `LINK_IPS` : les adresses des seules
  bornes du link, la borne 1 en premier ; Daytona USA 3, K.O. Drive ou Sega
  Racing Classic y prennent leur nombre de bornes et attendraient une borne
  absente) ;
- les `Utils\set_cab_network_link_cab1…N.bat` de l'anneau (MAME) ;
- les configurations link (Supermodel, Keisho, Flycast, Hikaruloader, qui
  passe sa carte de communication en `PROGRAM` au-delà de deux bornes) ;
- les modèles de la cabine, et par-dessus leur surcouche `<modèle>_<N>bornes`
  quand elle existe : par exemple `Keisho LINK\saves_link_cab1_4bornes`
  (Super GT 24h et Over Rev en `LINK MAX 4`, qui les bloquerait sur
  « CHECKING NETWORK NOW » à deux bornes), ou
  `Supermodel LINK\NVRAM_link_cab1_4bornes`.

Le témoin `_cabine.txt` porte aussi la taille du link (`_link_cab1 4bornes`) :
changer de taille repose les modèles link, et leurs meilleurs temps sont perdus.
Une cabine hors du link (`-cabinet _link_cab3` avec `-linksize 2`) est refusée
avant toute écriture. Retour à deux bornes : `-linksize 2`.

> Un anneau à quatre est **rompu** dès qu'une des quatre bornes est éteinte.
> Indy 500, notamment, attend que toutes soient allumées.

### Préparer un disque à cloner

**Avant de cloner**, si des réglages ont été faits dans les menus de service,
les figer dans les modèles avec `Build-Config.ps1 -savemodel`. Les parties
jouent dans `C:\Racecab\Saves` : recopier d'abord le fichier réglé de
`Saves\<émulateur>_<identité>\<jeu>\` vers le dossier en place de l'émulateur.

**Sur le disque cloné**, dans une console ouverte en administrateur :

```
powershell -ExecutionPolicy Bypass -File C:\Racecab\Utils\Reset-Cabinet.ps1 -Cabine _link_cab1 -Video LCD_1920x1080p -WhatIf
powershell -ExecutionPolicy Bypass -File C:\Racecab\Utils\Reset-Cabinet.ps1 -Cabine _link_cab1 -Video LCD_1920x1080p
```

Il ferme AttractMode Plus et BFF et dit ce qu'il va effacer (`-WhatIf` s'arrête
là). Après confirmation, il vide `Saves`, les statistiques et les journaux, repose
les NVRAM depuis les modèles et pose l'écran. Les licences de BFF
(`*.dat`) sont gardées, sauf avec `-EffacerLicences`. Restent à faire à la main : l'adresse réseau, la licence
et le calibrage de BFF.

Les autres options de Build-Config : `-forcabinet _link_cabN` prépare les
fichiers d'une **autre** machine sans réécrire `set_cab_id.bat` de celle-ci ; `-forcenvram`
repose les NVRAM même si la cabine n'a pas changé (les meilleurs temps sont
perdus) ; `-status` dit, sans rien écrire, la cabine et la résolution en place
et ce que les NVRAM posées disent vraiment de leur mode. Le détail est dans la
section *Identité de cabine* plus bas.

# Changement de configurations vidéo

L'image standard contient des configurations d'émulateurs pour fonctionner
en mode FullHD 1080 et il est nécessaire de les changer pour changer de mode
vidéo. `Utils\Config-Video.cmd` le fait. Il appelle
`SetResolution.exe -w <largeur> -h <hauteur> -noprompt` pour changer la
résolution de Windows, puis met les configurations d'émulateurs en accord.

## Changer de résolution

Choisir l'écran dans ce menu, ou lancer `Config-Video.cmd -Screen CRT31_1280x960i` : il
enchaîne le changement de résolution de Windows et l'appel à Build-Config.

Pour ne refaire que les configurations, sans changer la résolution de Windows :

```
Build-Config.ps1 -resolution _1280x960           (poser une résolution)
Build-Config.ps1 -resolution _320x240 -whatif    (voir sans écrire)
Build-Config.ps1 -apply                          (régénérer avec ce qui est en place)
```

`Build-Config.ps1` lit `Utils\config\targets.csv` — quelle source produit quel
fichier — et les tables de `Utils\config\valeurs\` (`resolutions.csv`,
`cabinets.csv`, `games.csv`). Dans le nom de la **source**, `{{RES}}` et
`{{CAB}}` disent de quels axes la cible dépend : c'est ce qui permet de
changer de moniteur sans rien toucher à ce qui dépend de la cabine.

Six types de cible (un septième, `XML`, ne sert qu'à `Teknoparrot-latest`) :

| Type | Ce que c'est | Exemple |
|---|---|---|
| `TEMPLATE` | un `.template` à mots-clés `{{AINSI}}` → le fichier produit | `keisho.ini`, `Supermodel.ini`, `emu.cfg` de Flycast |
| `VARIANT` | un fichier déjà écrit, choisi par son nom → recopié | les `cfg{{CAB}}` de `Mame LINK` |
| `FOLDER` | un dossier modèle → recopié dans le dossier vivant | les NVRAM, **et seulement au changement de cabine** |
| `LINES` | quelques lignes d'un fichier que son programme réécrit lui-même → remplacées, le reste gardé | `aspect_ratio` d'`attract.cfg` |
| `SAVES` | un `FOLDER` rangé par jeu, posé directement dans le dossier d'écriture au changement de cabine | `Saves\linuxloader_*`, `Saves\windowsloader_*` |
| `STALE` | les copies de réglages du dossier d'écriture → effacées si elles diffèrent de l'original | `linuxloader.ini`, `emu.cfg`, `Supermodel.ini`, `keisho.ini`, `mame.ini`, `windowsloader.ini` |

Les colonnes de `targets.csv` sont
`TARGET;SOURCE;CAB;TYPE;OPTIONAL;WRITEDIR;TREE`. Pour une cible `FOLDER`,
`WRITEDIR` nomme le sous-dossier du dossier d'écriture (`Saves\<émulateur><CAB_ID>`)
que l'émulateur a amorcé depuis ce dossier vivant : il est vidé quand des NVRAM
sont posées, et l'émulateur le refait au lancement suivant. `TREE = yes` recopie
un modèle rangé par jeu avec ses sous-dossiers (MAME).

Une cible marquée `OPTIONAL` prévient au lieu d'échouer
si sa source manque. Un mot-clé resté sans valeur fait échouer la génération
plutôt que de déposer une configuration à trous.

### Les listes de jeux ne dépendent pas de la résolution

Ni Build-Config ni les scripts de résolution ne touchent aux listes `romlists\*.txt`. Les
deux chargeurs tiennent toutes les résolutions de l'image, les jeux 16/9e gardant des
bandes noires sur un écran 4:3.

### Super-résolution : plein écran sans bordure, étiré

Quatre modes sont des **super-résolutions** : 1024x384, 1280x240, 1280x480 et
1920x240. Le moniteur CRT y affiche une image 4:3 avec des pixels très larges :
le jeu doit donc être **étiré** à toute la largeur. Dans ces quatre modes, tous
les émulateurs passent en **fenêtre plein écran sans bordure** (pas de plein
écran exclusif, pas de changement de mode vidéo), image étirée. Dans les autres
modes, ils restent sans bordure, aux proportions du jeu. Le bureau doit donc
déjà être dans la bonne résolution au lancement : c'est le rôle de
ce menu.

| Émulateur | Réglage en super-résolution | Où |
|---|---|---|
| linuxloader | `DISPLAY_MODE = BORDERLESS_STRETCH` | `linuxloader.ini`, gabarit, colonne `MODE_FENETRE` ; Build-Config efface les copies périmées de `Saves\linuxloader_*` (cible `STALE`), que linuxloader lit à la place de l'original |
| windowsloader | `DISPLAY_MODE = BORDERLESS_STRETCH` | `windowsloader.ini`, gabarit, colonne `MODE_FENETRE` ; copies périmées de `Saves\windowsloader_*` effacées de même |
| Keisho | `display_stretch = true` (avec `borderless_fullscreen = true`) | `keisho.ini`, gabarit, colonne `ETIRER` |
| Supermodel | `Stretch = true` (toujours sans bordure) | `Supermodel.ini`, gabarit, colonne `ETIRER` |
| Flycast | `window:fullscreen=yes` (déjà sans bordure) et `rend.StretchToFill = yes` | `emu.cfg`, gabarit, colonne `FLYCAST_ETIRER` |
| MAME | `keepaspect 0` (déjà étiré par `unevenstretch`) | `mame.ini`, gabarit `Mame\mame.ini.template` (pour Mame et Mame LINK), colonnes `ASPECT` et `MAME_*` |

> **Keisho : `display_stretch`, pas `aspect_mode = stretch`.** `aspect_mode`
> ne garde que 4:3 ou 16:9 ; l'ancienne valeur `stretch` est encore lue, mais un
> `display_stretch = false` réenregistré par une version récente l'écrase.
> Et **`aspect_mode = 16:9`, que l'image pose en HD, n'est pas un format
> d'image** : c'est l'écran large expérimental, qui élargit la 3D. À garder
> seulement si l'on veut cet écran large.

> **Flycast : `rend.StretchToFill`, pas un pourcentage.** `StretchToFill` étire à
> la fenêtre quelle qu'elle soit ; `rend.ScreenStretching`, qu'il faudrait
> recalculer pour chaque résolution, est alors ignoré et laissé à 100.

**Ajouter une super-résolution** : recopier la ligne `_1280x240` de
`resolutions.csv` en changeant le nom, la largeur et la hauteur ; ajouter l'écran
dans `$SCREENS` de `Config-Video.ps1` ; et cloner les variantes de 1280x240 : les `GFX_<RES>.ini` de
Dolphin et des Triforce.

![Scripts de changement de config vidéo](Utils/images/scriptsconfigvideo.png "Scripts de changement de config vidéo")

Liste des résolutions:

- FullHD 1080p/i

Tous les jeux fonctionnent en Full HD.


- LCD 2560x1440p et 3840x2160p (moniteurs haute définition)
- CRT 1280x960p/i (moniteur PC ou Videoamp 31 kHz entrelacé sur VGA natif)
- CRT 1024x768p/i (moniteur PC ou Videoamp 24 kHz entrelacé sur VGA natif)

Tous les jeux ; en 4:3, ceux qui ne connaissent que le 16/9e ont des bandes noires.


- CRT 640x480p (Videoamp 31 kHz progressif)
- CRT 1280x480p (Videoamp 31 kHz progressif stretch)
- CRT 1024x384p (Videoamp 24 kHz progressif stretch)
- CRT 512x384p (Videoamp 24 kHz progressif en activant GPU scaling)
- CRT 1280x240p (Videoamp 15 kHz progressif stretch)
- CRT 1920x240p (Videoamp 15 kHz progressif stretch)
- CRT 1280x480i (Videoamp 15 kHz entrelacé stretch sur VGA natif)
- CRT 320x240p (Videoamp 15 kHz progressif en activant GPU scaling)

> **Note :** les fréquences ci-dessus sont les fréquences **horizontales**, en
> kHz. Chaque ligne correspond à un script du dossier `Utils` : s'il n'y a pas
> de script, la résolution n'est pas prévue par l'image.

Tous les jeux restent au menu, mais ces modes conviennent surtout aux jeux
d'origine 4:3 (MAME, Model 1/2/3, Naomi, Hikaru) : un jeu PC prévu pour la HD y
garde des bandes noires et ses textes y sont petits.

## Super-résolution d'une fenêtre : SuperResScaler

`C:\Racecab\Utils\superres` contient **SuperResScaler** 0.4.7 (source :
github.com/njz3/superres_scaler). Il agrandit à l'écran la
**fenêtre** d'un jeu ou d'un émulateur, à travers un shader, pour l'afficher sur
un CRT en super-résolution (1920x240, 2560x240…) alors que le jeu, lui, tourne
dans sa résolution d'origine.

- **Entrée** : une fenêtre Windows existante, en fenêtré ou sans bordure,
  capturée par Windows.Graphics.Capture. Un plein écran *exclusif* ne se
  capture pas.
- **Sortie** : une surcouche plein écran, toujours au premier plan et
  transparente aux clics : le jeu garde le clavier et la manette.
- Depuis un lanceur :
  `SuperResScaler.exe --process jeu.exe --resolution 1920x240@60 --aspect 4:3 --mode stretch`.
  Il attend la fenêtre (60 s par défaut), la met à l'échelle et se ferme avec
  elle. Codes de sortie : 0 bon, 2 fenêtre introuvable, 3 échec. `--resolution`
  change le mode de l'écran le temps de la session, puis le remet.
  `--list-modes` liste les modes du pilote, `--help` toutes les options.
- Demande le **.NET 8 Desktop Runtime** x64, que BackForceFeeder demande aussi.
  Windows 10 2004 ou plus récent, carte Direct3D 11. Les modes super-résolution doivent exister
  dans le pilote NVIDIA (résolutions personnalisées ou CRU).
- **Deux façons de s'en servir.** Par la ligne de commande ci-dessus, depuis un
  lanceur ; ou en tâche de fond, `SuperResScaler.exe --tray` lancé au démarrage
  de Windows : il surveille les processus et démarre la mise à l'échelle dès
  qu'un jeu d'un **profil** s'ouvre, puis remet la résolution d'origine à sa
  fermeture. Un profil associe des réglages (shader, format, rognage,
  résolution) à un filtre de fenêtres écrit comme ceux de BackForceFeeder
  (nom de processus avec `*`, `?` et `|`, titre facultatif). **Jamais les deux
  à la fois pour un même jeu** : ils viseraient la même fenêtre.
- Lancé sans paramètre, il ouvre son interface : Accueil, Profils, Paramètres.
- **Écritures**, uniquement dans son dossier : `SuperResScaler.log`, et
  `settings.json`, qui contient désormais **les profils** et est réécrit à
  chaque modification dans l'interface. Sous UWF : soit exclure
  `settings.json` pour pouvoir créer des profils sur la borne, soit écrire les
  profils dans le `settings.json` de l'image **avant** d'activer le filtre
  (exemple dans le `README.md` de son dépôt, section Réglages). Le fichier livré n'a aucun
  profil.


## Utiliser des basses résolutions en utilisant le GPU Scaling sur le VideoAmp

Exemple : sortir du 512x384p en utilisant le VideoAmp sur une carte NVidia
1050Ti.
1. Configurer le VideoAmp avec 2 résolutions : la (P)referred en 1024x384p,
la suivante en supplémentaire 512x384p avec exactement le même timing vertical
(même valeur en vertical dans la modeline).
2. Brancher le VideoAmp qui va être détecté comme écran 1024x384p
3. Aller dans le NVidia "Control Panel", ou Intel ou AMD, et dans la page
"Régler la taille et la position", activer le plein écran ou le mode Stretch.
4. Dans les propriétés d'affichage de Windows, sélectionner la résolution
512x384p, et vous aurez automatiquement un plein écran avec scaling par GPU.


# Les lanceurs

## Un lanceur générique par émulateur, et non un .bat par jeu

Chaque émulateur a **un seul lanceur générique**, qui reçoit le nom du jeu en
argument. Lancé sans argument, par un double-clic, il liste les jeux possibles.

| Dossier | Solo | Link |
|---|---|---|
| `Keisho` / `Keisho LINK` | `RunKeishoGame.cmd` | `RunKeishoLinkGame.cmd` |
| `Supermodel` / `Supermodel LINK` | `RunSupermodelGame.cmd` | `RunSupermodelLinkGame.cmd` |
| `Flycast` / `Flycast LINK` | `RunFlycastGame.cmd` | `RunFlycastLinkGame.cmd` |
| `Mame` / `Mame LINK` | `RunMAMEGame.cmd` | `RunMAMELinkGame.cmd` |
| `Hikaruloader` | `RunHikaruloaderGame.cmd` | `RunHikaruloaderLinkGame.cmd` (même dossier) |
| `linuxloader` / `linuxloader LINK` | `RunLinuxLoaderGame.cmd` | `RunLinuxLoaderLinkGame.cmd` |
| `windowsloader` / `windowsloader LINK` | `RunWindowsLoaderGame.cmd` | `RunWindowsLoaderLinkGame.cmd` |
| `Dolphin`, `Triforce` | `RunDolphinGame.cmd`, `RunTriforceGame.cmd` | — |

AttractPlus les appelle toujours de la même façon, définie dans
`AttractPlus\emulators\<Ému>.cfg` :

```
executable   cmd.exe
args         /c start "[name]" /WAIT Run<Ému>Game.cmd [name]
workdir      C:/Racecab/Emulators/<dossier>
```

Les listes Raw ont leur lanceur `Run<Ému>RawGame.cmd` (et `Run<Ému>RawLinkGame.cmd`
pour Keisho, Supermodel et Flycast), identique au normal à part le titre. Elles
existent pour les émulateurs qui envoient à BFF, par le réseau, les commandes
brutes de la carte de pilotage émulée : Keisho, Supermodel, Flycast, Hikaruloader
et linuxloader.

## Le dossier d'écriture : `C:\Racecab\Saves`

Keisho, Supermodel, Flycast, MAME, Hikaruloader et les deux chargeurs reçoivent
de leur lanceur un **dossier d'écriture**, à part du dossier de l'émulateur et de
celui des jeux :

```
C:\Racecab\Saves\<émulateur>_single       en solo
C:\Racecab\Saves\<émulateur>_link_cabN    en link, N étant la cabine de la borne
```

Au premier lancement, l'émulateur y recopie ses réglages et ses NVRAM ; ensuite,
**ce sont ces copies qui servent**. Les meilleurs temps, les réglages des menus de
service, les sauvegardes et les journaux sont donc là. La racine est dans
`Utils\set_writedir.bat` (`WRITEDIR_ROOT=C:\Racecab\Saves`).

Deux conséquences :

- **modifier un réglage** dans le dossier de l'émulateur ne suffit pas : changer
  le gabarit et relancer Build-Config, qui efface les copies périmées (cibles
  `STALE`). Un fichier sans gabarit, comme `controls.ini`, est à recopier aussi
  dans `Saves` ;
- **sous filtre d'écriture (UWF)**, `C:\Racecab\Saves` est la seule exclusion
  que demandent ces émulateurs : `uwfmgr file add-exclusion C:\Racecab\Saves`.

## Le titre de la fenêtre : toujours entre crochets

Tout lanceur pose `TITLE [%ROM%]-<Émulateur>`, et `TITLE [%ROM%_raw]-<Émulateur>`
pour un lanceur Raw. Les étiquettes d'émulateur sont
`Flycast`, `Hikaruloader`, `Keisho`, `LinuxLoader`, `MAME`, `Supermodel`,
`WindowsLoader`, `Triforce` et `Dolphin`, les mêmes en solo et en link. Exemples :
`[daytona]-Keisho`, `[daytona]-MAME`, `[srally2_raw]-Supermodel`.

Le nom de l'émulateur est nécessaire parce que plusieurs noms de jeu sont lancés
par plusieurs émulateurs : `daytona` par Keisho, MAME et Supermodel, `initd` par
Flycast, Hikaruloader et MAME. Avec `[rom]` seul, BFF ne pourrait pas les séparer.

> **Les crochets ne sont pas décoratifs.** C'est à eux que le BackForceFeeder
> reconnaît le jeu pour choisir son profil, et ils évitent qu'un `[id5]` soit
> pris pour le `[id58]` d'un autre jeu. Un lanceur qui écrit `TITLE %ROM%`
> sans crochets empêche BFF d'identifier le jeu.

Corollaire : **le lanceur doit attendre la fin du jeu**, donc ne pas lancer
l'émulateur par `START` sans surveiller ensuite sa fin, comme le fait celui de
Flycast. La console doit vivre aussi longtemps que le jeu, pour qu'AttractPlus
continue de l'attendre et que BFF garde le titre qu'il lit.

## Comment le lanceur sait s'il est en solo ou en link

**Par le dossier** — Keisho, Supermodel, Flycast, MAME, linuxloader,
windowsloader : le dossier `<Ému>` porte la configuration et les NVRAM solo, le dossier `<Ému> LINK` les
siennes pour le link. Le joueur choisit en prenant la liste Single ou la liste
Multi dans AttractPlus, ce qui appelle l'un ou l'autre lanceur. **On peut donc
jouer en solo comme en link depuis n'importe quelle cabine, à tout moment.**

Hikaruloader est le seul à garder un seul dossier : son lanceur link y prend
`link\hikaruloader.ini`, la configuration de la cabine.


# Identité de cabine : solo, link cabine 1, link cabine 2

## Le principe : deux axes qui ne se mélangent pas

- La **résolution** est une propriété du *moniteur*. Elle ne produit que de la
  configuration et se change n'importe quand.
- L'**identité de cabine** est une propriété de la *machine*. Elle est la
  seule à toucher à de l'*état* — les NVRAM, qui gardent les réglages du menu
  de service et les meilleurs temps. On en change une fois, en général au
  moment de cloner le disque.
- **Solo ou link n'est ni l'un ni l'autre** : c'est le choix du joueur à
  chaque lancement, en prenant la liste Single ou la liste Multi.

Changer de résolution ne doit donc **jamais** réinitialiser une NVRAM.

## En pratique

L'identité de cette machine est dans `C:\Racecab\Utils\set_cab_id.bat` :

```bat
set CAB_ID=_link_cab1
```

Pour en changer (`-linksize 4` pour un link de quatre bornes) :

```
C:\Racecab\Utils\config\Build-Config.ps1 -cabinet _link_cab2
```

Le script réécrit `set_cab_id.bat`, régénère les configurations d'émulateurs
et **repose les NVRAM de la nouvelle cabine**. Les identités disponibles sont
les lignes de `Utils\config\valeurs\cabinets.csv` :

```
CAB;LINK_ACTIF;IP_LOCALE;MASQUE;IP_SUIVANTE;PORT_LOCAL;PORT_SUIVANT;INDEX_CABINET;FORCE_FFB;FLYCAST_SERVEUR_LOCAL;FLYCAST_SERVEUR;FLYCAST_NOM;HIKARU_LINK;HIKARU_SUIVANTE
_single;false;;;;1970;1970;0;150;false;;racecab1;NO_LINK;127.0.0.1
_link_cab1;true;192.168.1.4;255.255.255.0;192.168.1.5;1970;1970;0;150;true;;racecab1;MASTER;192.168.1.5
_link_cab2;true;192.168.1.5;255.255.255.0;192.168.1.4;1970;1970;1;150;false;192.168.1.4;racecab2;SLAVE;192.168.1.4
```

`IP_SUIVANTE` et `HIKARU_SUIVANTE` sont recalculées par Build-Config d'après la
taille du link.

Les trois colonnes `FLYCAST_*` règlent le link de Flycast (voir *Jeux Naomi —
Flycast*) : cab1 est le serveur, les autres s'y connectent.

En link les cabines forment un anneau croissant ; à deux bornes, le
suivant de l'une est l'autre. Voir *Changer la taille du link* plus haut pour
fermer l'anneau sur quatre bornes ou plus.

> **L'identité ne se déduit jamais de l'adresse IP.** L'image part chez
> d'autres personnes, sur d'autres réseaux. Seul `set_cab_id.bat` fait foi.

## Les dossiers modèles de NVRAM

Une cible de type `FOLDER` dans `targets.csv` associe un dossier vivant à un
dossier modèle par cabine, par exemple :

```
Emulators\Supermodel\NVRAM;Emulators\Supermodel\NVRAM_single;_single;FOLDER;
Emulators\Supermodel LINK\NVRAM;Emulators\Supermodel LINK\NVRAM{{CAB}};__CAB__;FOLDER;
```

Le dossier vivant porte un témoin `_cabine.txt` qui dit pour quelle cabine il
est posé. **Tant que ce témoin correspond, le dossier n'est pas touché** : un
changement de résolution passe donc sans rien écraser, et les meilleurs temps
sont préservés.

Pour figer les réglages courants dans le modèle — typiquement avant de cloner,
ou après une mise à jour d'émulateur qui change le format des NVRAM :

```
C:\Racecab\Utils\config\Build-Config.ps1 -savemodel
```

Il refuse d'écrire si le témoin du dossier vivant désigne une autre cabine,
pour ne pas enregistrer les réglages d'une cabine sous le nom d'une autre.

Pour repartir des réglages du modèle alors que la cabine n'a pas changé —
**les meilleurs temps sont perdus** :

```
C:\Racecab\Utils\config\Build-Config.ps1 -apply -forcenvram
```

Et pour voir sans rien écrire ce que les NVRAM posées disent vraiment du mode
et de l'identité :

```
C:\Racecab\Utils\config\Build-Config.ps1 -status
```

## Régler l'identité dans le jeu lui-même

Pour la plupart des jeux link, **l'émulateur ne décide pas** qui est maître et
qui est esclave : c'est un réglage du jeu, dans sa NVRAM, à faire une fois par
cabine au menu de service. Voir les sections par émulateur plus bas.


# Pour ajouter un jeu 1P


## Stockage du jeu

Mettre le jeu dans un dossier sous `C:\Racecab\Games` (jeu PC, Windows ou
Linux) ou directement dans `C:\Racecab\Emulators\MameRoms` pour une
ROM (dossier commun à MAME, Keisho, Supermodel, Flycast et Hikaruloader). Un jeu
PC demande aussi sa ligne dans `RunWindowsLoaderGame.cmd` ou
`RunLinuxLoaderGame.cmd`, puis dans la liste `ArcadeLoaders`.


## Le lanceur

Il n'y a pas de `.bat` à écrire par jeu : voir *Les lanceurs* plus haut.

- **ROM** (MAME, Keisho, Supermodel, Flycast, Hikaruloader) : rien à faire,
  l'argument du lanceur est le nom du jeu.
- **Jeu PC** : ajouter une ligne au lanceur du chargeur, sur le modèle des
  autres : le nom court du jeu, puis le chemin complet de son programme.

```bat
if /I "%ROM%"=="SR3"   set "GAME=C:\Racecab\Games\Sega Rally 3 - SEGA Europa R - Original\Rally\Rally.exe"
```

Choisir un nom court, sans espace ni accent, et unique dans l'image : c'est aussi
celui de la romlist, des visuels et du titre que lit BFF.
`windowsloader.exe --list-games` liste les programmes pris en charge.

Vérifier à la main que le jeu se lance :

```
C:\Racecab\Emulators\windowsloader\RunWindowsLoaderGame.cmd SR3
```

Pour un cas vraiment particulier, un lanceur à part reste possible : il doit
poser un titre unique entre crochets, attendre la fin du jeu et finir par `EXIT`
(voir l'annexe A).

## Configuration AttractMode Plus

Tous les émulateurs partagent le même puits de visuels, nommé `Mame` pour des
raisons historiques. Les fichiers portent **exactement le nom de la ROM** tel
qu'il figurera en première colonne de la liste (exemple : `daytonas`).

- L'image de titre (la roue) dans
`C:\Racecab\AttractPlus\Media\Mame\wheel` (exemple : `daytonas.png`)
- La capture d'écran dans
`C:\Racecab\AttractPlus\Media\Mame\snap`
- La vidéo au format mp4 dans
`C:\Racecab\AttractPlus\Media\Mame\video`
- Le flyer et le marquee, facultatifs, dans les dossiers `flyer` et `marquee`
du même répertoire

Les visuels des menus d'affichage, eux, sont dans
`C:\Racecab\AttractPlus\menu-art`.

Ajouter ensuite une ligne dans la liste du jeu, par exemple
`C:\Racecab\AttractPlus\romlists\Supermodel.txt`. Le format est un CSV à
**21 colonnes séparées par des points-virgules**, dont l'en-tête est rappelé
en première ligne du fichier :

```
#Name;Title;Emulator;CloneOf;Year;Manufacturer;Category;Players;Rotation;Control;Status;DisplayCount;DisplayType;AltRomname;AltTitle;Extra;Buttons;Series;Language;Region;Rating
daytona2;Daytona USA 2 Battle On The Edge;Supermodel;;;;Nascar;;;;;;;;;;;;;;
```

Seules trois colonnes sont indispensables : `Name` (le nom de la ROM, qui sert
aussi à nommer les visuels), `Title` (ce qui s'affiche) et `Emulator` (le nom
d'un fichier de `C:\Racecab\AttractPlus\emulators`). La colonne 14,
`AltRomname`, sert aux jeux lancés par un script dédié.

> **Note :** AttractMode Plus ne lit que le `.txt`. Certaines listes ont aussi un
> `.csv` au contenu identique, pour un tableur : modifiez alors les deux.

Le choix de l'émulateur se fait dans la troisième colonne : c'est le nom
d'un fichier de `C:\Racecab\AttractPlus\emulators`, qui décrit à son tour
quoi lancer. Par exemple `Supermodel.cfg` :

```
executable              cmd.exe
args                    /c start "[name]" /WAIT RunSupermodelGame.cmd [name]
workdir                 C:/Racecab/Emulators/Supermodel
rompath                 C:/Racecab/Emulators/MameRoms
romext                  .zip
```

`[name]` est remplacé par la première colonne de la liste, `[AltRomname]` par
la quatorzième. Pour un jeu qui a besoin d'un traitement particulier, utilisez
l'émulateur `RunAltRomname` et mettez le chemin de votre script en colonne 14.

> **ATTENTION**
pour retirer temporairement un jeu, mettez un `#` en début de sa ligne dans la
romlist. AttractMode Plus ignore les lignes commentées.

Une fois la ligne ajoutée, lancez AttractMode Plus et vérifiez que le jeu
apparaît dans la bonne liste et se lance. Si la liste ne change pas, c'est
qu'AttractMode Plus garde un cache : supprimez le contenu de
`C:\Racecab\AttractPlus\cache`.

Les affichages eux-mêmes — quel menu montre quelle liste — sont décrits dans
`C:\Racecab\AttractPlus\config\displays.cfg`, un bloc `display` par entrée
de menu. **Un affichage qui pointe vers une romlist absente ouvre une liste
vide** : si vous supprimez une liste, supprimez aussi son bloc.

## Configuration BackForceFeeder

Ajouter un nouveau control set en dupliquant un existant, de préférence un jeu du
même émulateur. Le début du nom dit l'émulateur : `MAME-`, `Keisho-`,
`Supermodel-`, `Flycast-`, `HL-` (hikaruloader), `LinL-` (linuxloader), `WinL-`
(windowsloader).

Le BFF reconnaît le jeu au titre de la console de son lanceur. Dans la détection
du control set, indiquer `conhost|cmd` comme programme et `*[nom]-<Émulateur>*`
comme titre de fenêtre, par exemple `*[SR3]-WindowsLoader*`.

Lancer le jeu et vérifier que le BFF bascule vers le control set (vous devez
avoir coché l'autodetection dans App&Hardware pour que cela marche).

# Pour ajouter un jeu MULTI

Procéder exactement comme en 1P, mais dans les listes et avec les émulateurs
du mode link, dont le nom se termine par `Multi`.

Le lanceur link est `Run<Ému>LinkGame.cmd`, dans le dossier `<Ému> LINK` de
l'émulateur (dans `Hikaruloader` pour Hikaruloader). Un jeu PC demande aussi sa
ligne dans ce lanceur.

En résumé :

1) Les visuels sont les mêmes qu'en 1P, dans
`C:\Racecab\AttractPlus\Media\Mame` : rien à ajouter si le jeu existe déjà
en solo.

2) Ajouter la ligne du jeu dans la liste MULTI correspondante, par exemple
`C:\Racecab\AttractPlus\romlists\SupermodelMulti.txt`, en
mettant dans la colonne `Emulator` le nom de l'émulateur link, par exemple
`SupermodelMulti`.

3) Vérifier que l'affichage correspondant existe dans
`C:\Racecab\AttractPlus\config\displays.cfg`.

4) Rien à ajouter dans le BFF si le jeu existe en solo : le titre de la console
est le même en link, donc le control set aussi.

5) Faire au menu de service les réglages de link du jeu (numéro de cabine, maître
ou esclave) sur chaque borne, puis les figer dans les modèles (voir *Préparer un
disque à cloner*).

> **Note :** l'identité de cabine (cabine 1, cabine 2, …) ne se choisit pas
> dans la liste mais avec `Utils\config\Build-Config.ps1 -cabinet`, et le joueur
> choisit solo ou link en prenant la liste Single ou la liste Multi.


# Modifier/ré-ordonner la liste de jeux

L'ordre d'affichage est celui des lignes dans la romlist : pour réordonner,
déplacez les lignes dans le fichier ; pour cacher un jeu, mettez un `#` en
début de ligne.

Les listes sont dans `C:\Racecab\AttractPlus\romlists`, une par affichage :
`Keisho.txt`, `Supermodel.txt`, `Flycast.txt`, `Hikaruloader.txt`, `MAME3D.txt`,
`MAME2D.txt`, `ArcadeLoaders.txt` (les jeux PC des deux chargeurs), `Other.txt`,
`Bike3D.txt`, `Bike2D.txt`, et leur équivalent `...Multi.txt` pour le mode link.

| Menu | Entrées |
|---|---|
| Main | Single, Multi, Bike Main, arrêt et redémarrage du PC |
| Single | Sega Model 1-2-3 (Keisho, Supermodel), Sega Naomi (Flycast, Hikaru loader), Arcade PC loaders, MAME 3D, MAME 2D, Other, Raw versions |
| Multi | Sega Model 1-2-3, Naomi, Arcade PC loaders multi, MAME, Other, Raw Multi |
| Bike Main | les motos, en solo et en multi ; elles ne sont pas dans les menus des voitures |

Faites une sauvegarde avant d'éditer.


# Configuration du BackForceFeeder

Le logiciel BackForceFeeder est pré-installé et possède une configuration par
défaut pour la plupart des jeux en mode shifter Up/Down et 2x View Buttons.

Le logiciel nécessite un fichier de licence (`license-XXXXXX.dat`), propre à
chaque PC, pour être activé. Il est fourni
sur demande par email à `bff.register@gmail.com` en indiquant votre ID de
machine et en joignant un don paypal à la même adresse email (un minimum de 20€
par machine est demandé).

Le fichier de licence est à placer dans le répertoire :
`C:\Users\Racecab\Documents\BackForceFeeder`

## Fichiers de configuration

Les configurations sont stockées dans le répertoire :
`C:\Users\Racecab\Documents\BackForceFeeder`

Le sous-dossier ControlSets contient en particulier les configurations pour
chaque jeu. Vous ne pouvez pas éditer à la main ces fichiers si le logiciel
fonctionne, il faut d'abord le fermer pour pouvoir modifier les fichiers.

## Configuration de vos boutons/axes

Pour configurer les contrôles pour votre propre panel/cablage, le mieux est
de ne changer que le mapping des boutons par type d'émulateur (MAME, Keisho,
Supermodel, chargeurs), puis d'utiliser la page "Explorer" de ControlSet pour
copier-coller uniquement le mapping des entrées brutes, et/ou le calibrage
des axes vers plusieurs ControlSets simultanément.

Des ensembles de jeux de paramètres ont été créés pour différents panels.
Le dossier `C:\Users\Racecab\Documents\BackForceFeeder\` contient plusieurs
sous dossiers dont le nom commence par `ControlSets-XXX`.
Après avoir fermé le BackForceFeeder, vous pouvez remplacer le dossier
`ControlSets` par une copie du dossier `ControlSets-XXX` qui correspond à votre
panel.
Vous pouvez ensuite relancer le BackForceFeeder et faire le calibrage des axes
sur l'ensemble de paramètres `Default` et le dupliquer sur tous les autres ensemble
de paramètres.


# Notes - FAQ

## Correspondance des boutons et des axes

Tous les émulateurs et les deux chargeurs partagent la même convention (les
`cfg` par jeu de MAME, `Supermodel.ini`, `keisho.ini`, les `mappings` de Flycast,
les `controls.ini` des chargeurs) :

| Entrée vJoy | Rôle |
|:--|:--|
| bouton 1 | **pièce** (coin) |
| bouton 2 | **test** |
| bouton 3 | **service** |
| bouton 4 | **départ** (start) |
| boutons 5 à 8 | vues 1 à 4, ou autres boutons du jeu (frein à main, nitro…) |
| bouton 9 | rapport supérieur (levier vers le haut) |
| bouton 10 | rapport inférieur (levier vers le bas) |
| boutons 11 à 16 | autres boutons du jeu (musique sur le 12…) |
| bouton 17 | point mort |
| bouton 18 | marche arrière |
| boutons 19 à 24 | rapports 1 à 6 d'une grille en H |
| axe X | volant, 0,5 au centre |
| axe Y | accélérateur, 0,5 au repos, 0 à fond |
| axe Z | frein, 0,5 au repos, 0 à fond |

Les boutons vJoy se comptent à partir de 1, comme dans le BFF. Les `controls.ini`
des chargeurs les comptent à partir de 0 : le bouton 1 y est `JOY0_BUTTON_0`.

> **ATTENTION :** les boutons 2 et 3 ouvrent le menu de réglage du jeu.

## Un jeu qui plante peut bloquer les suivants

Quand un jeu plante, Windows ouvre une boîte d'erreur au premier plan. Tant
qu'elle n'est pas fermée, le jeu peut rester en mémoire et garder la main sur
l'affichage ; les jeux lancés ensuite échouent alors sans message visible.

Fermez les boîtes une par une (bouton OK), vérifiez qu'il ne reste pas de
processus de jeu, et remettez au besoin la résolution par
`Utils\Config-Video.cmd`. Le journal de l'émulateur, dans `C:\Racecab\Saves`, dit souvent
ce qui s'est passé.

## Jeux Model 2 — Keisho

### `link_cabinet_index` ne règle pas le link

Le champ `link_cabinet_index` de `keisho.ini` n'est qu'un marqueur : il apparaît
dans l'interface graphique et dans le journal, et n'atteint ni la carte de
communication ni le jeu. Build-Config y écrit `0` pour la cabine 1, `1` pour la
cabine 2.

### D'où vient réellement MASTER / SLAVE

Du **réglage du jeu, dans sa NVRAM**, pas de l'émulateur. L'ID est ensuite
négocié sur l'anneau : le maître est l'ID 1, chaque esclave incrémente la
trame d'assignation qui passe.

Conséquence directe : **deux NVRAM identiques donnent deux maîtres.** Chacun
prend alors la trame de l'autre pour la sienne revenue, conclut « id 1 sur 1 »,
et le jeu reste indéfiniment sur `NETWORK CHECKING`.

### Régler la cabine 2 en esclave (menu de service)

C'est déjà fait dans les modèles de l'image. Pour un nouveau jeu, sur la cabine 2 :

1. Lancer le jeu depuis le dossier `Keisho LINK`.
2. Bouton **TEST** (bouton 2 du panneau) → `TEST MODE`.
3. Descendre sur `GAME SYSTEM`, valider avec **START**.
4. Sur la ligne `LINK ID`, changer la valeur jusqu'à `SLAVE`
   (le cycle est MASTER → SINGLE → SLAVE).
5. Ligne `CAR NUMBER` : mettre `2`.
6. `EXIT` de `GAME SYSTEM`, puis `EXIT` du `TEST MODE` — **c'est à ce moment
   que la backup RAM est écrite**.
7. Quitter l'émulateur proprement (Échap). Un processus tué de force perd le
   réglage.

Les touches du menu sont rappelées en bas de l'écran : `GREEN` curseur haut,
`RED` curseur bas, `YELLOW` valeur suivante, `BLUE` valeur précédente,
`START` valider.

### La NVRAM porte le nom du SET CHARGÉ, pas celui du raccourci

`<set>.nv` et `<set>.eeprom`. La liste Multi lance par exemple `daytonas`
(Daytona USA Saturn Ads), donc le fichier est `daytonas.nv` — et **pas**
`daytona.nv`, qui appartient à un autre set. Se tromper de fichier fait croire
à une configuration en place alors que le jeu démarre aux valeurs d'usine.
Même piège que pour Supermodel.

### Keisho réécrit son `.ini` en quittant

L'émulateur persiste ses réglages dans `keisho.ini` à la fermeture. Un
fichier produit par `Build-Config.ps1` peut donc être réécrit par l'émulateur
avec ses propres valeurs. **Régénérer la configuration quand l'émulateur est
fermé**, et vérifier après coup si le réglage compte.

### Le dossier de ROMs : `rom_dir`, et rien d'autre

**C'est `rom_dir` de `keisho.ini` qui décide**, et il vaut `..\MameRoms`.
Le `rompath` déclaré dans `AttractPlus\emulators\Keisho.cfg` ne sert qu'au
balayage des listes de jeux par AttractPlus : **il n'a aucun effet au
lancement**, puisque le lanceur passe seulement `--game <rom>` et laisse
l'émulateur résoudre le chemin.

Deux conséquences utiles :

- un jeu peut charger **sans que son archive existe à son nom**, si un set
  mergé la contient : `daytonas` n'a pas de `daytonas.zip` dans `MameRoms`,
  il est chargé depuis `daytona.zip`, un set mergé de 68 fichiers. C'est le
  même piège que pour les NVRAM — regarder le set, pas le raccourci ;
- **les ROMs sont reconnues par leur CRC32, pas par leur nom.** Un préfixe
  `mpr` au lieu de `epr`, un suffixe `.28`/`.29` croisé ou une lettre de
  révision en moins ne gênent pas. Inutile donc de conclure d'une liste de
  noms qu'un romset est incomplet : seul le log le dit.

### Diagnostiquer un jeu qui ne démarre pas

Lancer `keisho.exe --game <rom> --log-level debug` depuis le dossier de
l'émulateur et lire la sortie. Keisho **n'ouvre jamais de boîte de dialogue** :
il écrit des lignes `[ERROR] …` (ROM manquante, avec son CRC32 et sa région) et
quitte avec le code 1. Une boîte « Fatal Error » visible à l'écran vient donc
d'autre chose, en général d'un jeu lancé avant.

## Jeux Model 3 — Supermodel

Supermodel permet d'utiliser un shifter Up/Down pour les jeux à 4 vitesses,
ainsi il n'est pas nécessaire d'activer une émulation de séquence pour émuler
un shifter H4 depuis un Up/Down. Les paramètres sont "InputGearShiftUp" et
"InputGearShiftDown". Mais il reste tout à fait possible d'utiliser une
séquence ou directement un shifter H4 via le decodeur du BFF.

### Configuration par gabarits

Comme Keisho et Flycast, Supermodel n'a qu'un gabarit,
`Supermodel\Config\Supermodel.ini.template`, partagé par `Supermodel`
(identité `_single`) et `Supermodel LINK` (cabine de la machine). Tous les
réglages y sont ; les lanceurs ne passent que le dossier d'écriture et le jeu :
`supermodel.exe -write-dir="…" ../MameRoms/<jeu>.zip -game=<jeu>`.

| Clés de `[ Global ]` | Valeur |
|---|---|
| `Network`, `PortIn`, `PortOut`, `AddressOut` | `cabinets.csv` : `LINK_ACTIF`, `PORT_LOCAL`, `PORT_SUIVANT`, `IP_SUIVANTE` |
| `XResolution`, `YResolution` | `resolutions.csv` : `LARGEUR`, `HAUTEUR` |
| `Stretch` | `resolutions.csv` : `ETIRER` (super-résolution) |
| `WideScreen`, `WideBackground` | `resolutions.csv` : `SUPERMODEL_LARGE` (16:9) |
| `UpscaleMode` | `resolutions.csv` : `SUPERMODEL_UPSCALE` (2 en 16:9, 0 sinon) |
| `FullScreen`, `BorderlessFullScreen`, `InputSystem`, `ForceFeedback`, `Outputs = "net"` (port 8000, vers BFF) | fixes |

Un réglage enregistré par le menu Tab de Supermodel ne survit pas au passage
suivant de Build-Config : le reporter dans le gabarit.

### Carte réseau SIMULÉE, jamais émulée

Dans `Config\Supermodel.ini`, le link doit utiliser **`SimulateNet = true`**.
L'émulation réelle de la netboard (`-emulate-netboard`, le 68000) est encore
boguée et ne s'apparie pas. Chaque instance écoute sur `PortIn` et se connecte
à `AddressOut:PortOut`, en 1970 des deux côtés.

### Les NVRAM ne se patchent pas

Une **somme de contrôle** protège l'enregistrement de réglages dans la NVRAM :
modifier un seul octet, même un zéro de bourrage sans aucun sens, fait
retomber le jeu aux valeurs d'usine (cabine 1, maître, solo).

La bascule de mode et d'ID se fait donc **en choisissant le dossier de NVRAM**
(`NVRAM_link_cab1`, `NVRAM_link_cab2`, `NVRAM_single`), jamais en écrivant
dans les fichiers. La table `Utils\config\nvram-link-offsets.csv` documente où
sont ces champs, **en lecture seule**.

**Ne jamais prendre `NVRAM` comme source** : les parties y réécrivent leurs
réglages et leurs temps. Toute recopie part des dossiers de variantes
(`NVRAM_single`, `NVRAM_link_cabN`), que Build-Config pose dans `NVRAM`.

### La NVRAM porte le nom du set chargé

Un zip à plusieurs jeux charge le set qui porte son nom : `scud.zip` charge
`scud`. Une exception : `harley.zip` ne contient que `harleya`, sa NVRAM est donc
`harleya.nv`.
Seul `Supermodel.log` dit la vérité. Configurer le mauvais set revient à ne
rien configurer.

### Quitter proprement

**Échap** est la seule sortie qui écrit la NVRAM. Un processus tué de force
perd les changements du menu de service.

### L'écran de synchronisation passe AVANT le menu de service

Pour configurer un jeu link, il faut le démarrer en solo : sinon il attend son
partenaire et l'on n'atteint jamais le menu. Recopier ensuite la NVRAM réglée
dans le modèle de la cabine, `Supermodel LINK\NVRAM_link_cabN`.

### Le dossier d'écriture (`-write-dir`)

Les lanceurs passent `-write-dir=C:\Racecab\Saves\supermodel_single`, ou
`supermodel_link_cabN` en link, dès que `Utils\set_writedir.bat` donne une racine
(`WRITEDIR_ROOT`, actif sur l'image). Rien n'est alors écrit dans le dossier de
l'émulateur, ni dans celui des ROMs, ni dans `%APPDATA%` ou `%TEMP%` :

- les réglages dans `<WRITE_DIR>\Config\Supermodel.ini` ;
- les fichiers de chaque jeu dans `<WRITE_DIR>\<romset>\`, avec `NVRAM\`,
  `Saves\` pour les états, les captures et les vidages de débogage ;
- le journal dans `<WRITE_DIR>\Supermodel.log`.

Il y a un dossier par identité, parce que la NVRAM **et** le `Supermodel.ini`
portent tous les deux l'identité de cabine.

**Le dossier d'écriture gagne.** Il est lu en premier : dès que
`<WRITE_DIR>\<romset>\NVRAM\<romset>.nv` existe, la NVRAM en place dans le dossier
de l'émulateur n'a plus d'effet sur ce jeu. C'est pourquoi Build-Config vide le
sous-dossier de `Saves` quand il pose des NVRAM, et y efface le `Supermodel.ini`
périmé (cible `STALE`). Au lancement suivant, Supermodel l'amorce lui-même depuis
son dossier. Le sous-dossier porte le nom du set **chargé**.

#### Lire le journal pour savoir ce qui a servi

| Ligne de `<WRITE_DIR>\Supermodel.log` | Ce qu'elle dit |
|---|---|
| `Write directory: ... (settings: ...)` | en tête : le dossier d'écriture est bien pris, et quel `.ini` sert |
| `Loaded NVRAM from '...'` | **chemin absolu avec des `/`** → la NVRAM vient du dossier d'écriture ; **chemin relatif** (`NVRAM/daytona2.nv`) → elle vient du dossier de l'émulateur |
| `Saved NVRAM to '...'` | où elle a été écrite à la sortie |

Attention au cas muet : **si aucun fichier n'est trouvé, aucune ligne n'est
écrite**, et le jeu démarre sur une NVRAM vierge, donc cabine 1, maître, solo.
Une absence de ligne `Loaded NVRAM from` n'est donc pas un détail.


## Jeux Naomi — Flycast

**Configuration.** Un seul gabarit, `Flycast\emu.cfg.template`, pour les deux
dossiers, comme celui de Keisho : le solo le remplit avec l'identité
`_single`, Flycast LINK avec la cabine de la machine. Ce qui dépend de la
cabine vient de `cabinets.csv`, section `[network]` d'`emu.cfg` :

| Clé d'`emu.cfg` | Colonne de `cabinets.csv` | single | cab1 | cab2 à cab4 |
|---|---|---|---|---|
| `Enable`, `EmulateBBA` | `LINK_ACTIF` | false | true | true |
| `ActAsServer` | `FLYCAST_SERVEUR_LOCAL` | false | true | false |
| `server` | `FLYCAST_SERVEUR` | (vide) | (vide) | 192.168.1.4 |
| `ISPUsername` | `FLYCAST_NOM` | racecab1 | racecab1 | racecab2 à 4 |

Flycast lit `true`/`false` comme `yes`/`no`. Le rendu de la résolution vient
des colonnes `FLYCAST_*` de `resolutions.csv` :

| Colonne | Clé d'`emu.cfg` | Exemples (640x480 / 1280x240 / 1920x1080) |
|---|---|---|
| `FLYCAST_RENDU` | `rend.Resolution` (lignes de rendu) | 480 / 480 / 960 |
| `FLYCAST_VRES` | `rend.VideoRoutingVRes` | 480 / 480 / 720 |
| `FLYCAST_ETIRER` | `rend.StretchToFill` | no / yes / no |
| `FLYCAST_LARGE` | `rend.WideScreen` | no / no / yes |

Le rendu est **dans `emu.cfg` et pas sur la ligne de commande** : les jeux à
plusieurs cartes (F355 Twin, F355 Twin 2, Sega Driving Simulator) relancent
eux-mêmes d'autres Flycast avec leurs seules options, qui ne lisent que
`emu.cfg`.

**Ligne de commande.** Les lanceurs `RunFlycast*.cmd` forcent le plein écran à
chaque lancement et passent le dossier d'écriture :
`flycast.exe -config window:fullscreen=yes --write-dir "…" <jeu>`. Une valeur
passée en `-config` n'est jamais enregistrée : un plein écran décoché dans le menu de
Flycast revient au lancement suivant. La sortie réseau que lit BFF
(`NetworkOutput = yes`, section `[network]`) est **toujours activée dans
`emu.cfg`**, par son gabarit.

> **Les options avant le jeu.** Flycast prend le premier argument qui n'est
> pas une option pour le jeu et **ignore tout ce qui suit**.

**NVRAM.** Le solo a son modèle, `Flycast\data_single\` (les `.nvmem`,
`.nvmem2` et `.eeprom`), reposé dans `data\` par Build-Config comme
`NVRAM_single` pour Supermodel ; les sauvegardes d'état, le cache des shaders
et les cartes VMU de `data\` n'y sont pas et ne sont jamais touchés. Les
modèles du link sont dans `Flycast LINK\data_link_cab1\` à `data_link_cab4\`.

**Link.** La cabine 1 est le serveur, les autres s'y connectent. Deux cas
particuliers :

- **Maximum Speed** (Atomiswave) se relie par le câble de combat de la carte :
  le lanceur link ajoute pour lui `-config network:BattleCable=yes` ;
- **Initial D 3** ne se relie pas de façon fiable : si les bornes ne démarrent pas
  presque au même instant, le jeu reste bloqué à la vérification du réseau.

## Jeux Hikaru, Gaelco et Naomi — Hikaruloader

Hikaruloader fait tourner Sega Nascar et Star Wars Racer Arcade (Hikaru) et les
jeux Gaelco (Smash Drive, ATV Track…), dans les menus Other et Bike Main. Il
propose aussi les jeux Naomi, en second choix à côté de Flycast.

Le solo et le link partagent le dossier `Hikaruloader`. `hikaruloader.ini` est
produit par Build-Config depuis son gabarit ; celui du link, propre à la cabine,
est dans `link\`. Les bornes forment un anneau TCP sur le port 1970, la cabine 1
étant le maître. Star Wars Racer Arcade veut en plus un numéro de siège différent
par borne (SEAT NUMBER, au menu de test) : `nvram_link_cab2\` porte celui de la
cabine 2.

## Jeux MAME

Le link passe par la ligne de commande, avec les adresses de la cabine lues à
chaque lancement :

```bat
CALL set_cab_id.bat
CALL set_cab_network%CAB_ID%.bat
mame.exe %GAME% -writedir C:\Racecab\Saves\mame_link_cabN ^
  -comm_localport %LOCALPORT% -comm_remoteport %NEXTPORT% ^
  -comm_localhost %LOCALIP% -comm_remotehost %NEXTIP%
```

Build-Config pose `nvram_link_cabN` dans `Mame LINK\nvram` au changement de
cabine, comme pour Keisho. MAME écrit dans `Saves\mame_link_cabN` et relit
d'abord ce dossier ; à défaut, il lit `Mame LINK\nvram`. Les ports sont
**croisés** (15112/15113) par `set_cab_network_link_cab*.bat`, à la différence de
Supermodel qui utilise le même port des deux côtés ; les deux émulateurs ne
tournant jamais en même temps, il n'y a pas de conflit.

Power Drift Link, Midnight Run, Winding Heat et GTI Club ont leur numéro de borne
dans un interrupteur DIP, donc dans leur `cfg` et non dans leur NVRAM :
Build-Config pose celui de la cabine depuis `cfg_link_cabN`.

## Jeux PC : dossiers et matériel particuliers

Les jeux PC sont lancés par linuxloader et windowsloader (plus bas). Ceux-ci
demandent un emplacement ou un matériel précis.

### Raw Thrills PC Based

Les sept jeux Raw Thrills `rawart` vivent dans `C:\Racecab\Games`, sous le nom de
dossier d'origine. Ils étaient à la racine de `C:\` avant le 21/12/2026 : lancés
par TeknoParrot, ils donnaient ailleurs une erreur de CRC ou une image qui
scintille. windowsloader n'a pas cette contrainte. Les sept dossiers, avec leur
nom exact :

| Dossier dans `C:\Racecab\Games` | Jeu | Taille |
|---|---|---|
| `rawart FnF` | Fast & Furious | 636 Mo |
| `rawart FnFDrift` | Fast & Furious Drift | 1 320 Mo |
| `rawart FnFSuperbikes` | Fast & Furious SuperBikes | 684 Mo |
| `rawart FnFSuperbikes2` | Fast & Furious SuperBikes 2 | 4 364 Mo |
| `rawart FnFSuperCars` | Fast & Furious SuperCars | 3 077 Mo |
| `rawart NickToons` | Nicktoons Nitro | 623 Mo |
| `rawart Winter X Games Snocross - Raw Thrills PC Based` | Winter X Games Snocross | 4 236 Mo |

Dans chacun, le programme du jeu s'appelle `sdaemon.exe` : ce n'est pas un
programme commun, chaque jeu a le sien.

Batman, Cars (Disney Pixar), Dirty Drivin' et H2 Overdrive tiennent dans le
dossier `Games` normal. Cruis'n Blast aussi ; c'est un jeu Linux, lancé par
linuxloader.

Ces dossiers n'ont pas besoin d'exclusion UWF : windowsloader redirige ce que
les jeux écrivent vers `C:\Racecab\Saves`.

### GRID

GRID vit dans `C:\Racecab\Games\Sega Grid\Grid` (environ 7 Go ; à la racine de C:,
dans `C:\Sega`, avant le 21/12/2026). `Sega Grid` contient aussi `shell` et
`ShellData`, la coquille de lancement Sega : le jeu les cherche dans `c:\sega`,
et windowsloader redirige ce chemin vers le dossier au-dessus de `Grid`. Qui
copie GRID doit prendre les trois.

### Sega Racing Classic

Dans `C:\Racecab\Games\Sega Racing Classic` (à la racine de C: avant le 21/12/2026). Son mode test demande le pilote de
clé DK2 (`dk2win3264_8.22.26.exe`).

### Daytona USA 3 en link : la webcam

Le link ne fonctionne __*que si une webcam USB compatible*__ est branchée sur
chaque borne (certaines Logitech conviennent). Les adresses et le numéro de
cabine viennent du lanceur link : aucun fichier du jeu n'est à modifier.

## Jeux Linux — linuxloader

`linuxloader` lance directement les jeux Lindbergh, Namco ES1/N2 et Gaelco PC,
sans interface intermédiaire, et émule leur matériel (carte d'entrées JVS, carte
de pilotage, lecteurs de cartes).

Il vit dans `C:\Racecab\Emulators\linuxloader` (solo et Raw) et
`linuxloader LINK` (link) : `linuxloader.exe`, son dossier `ll-deps`,
`linuxloader.ini`, `controls.ini` et les lanceurs. Dans AttractMode Plus, ses jeux
sont dans « Arcade PC loaders », « Arcade PC loaders multi » et, pour les versions
Raw, « Linux loader Raw ».

### Le chemin du jeu, pas un nom de set

Contrairement à Supermodel ou MAME, `linuxloader` prend en argument le
**chemin complet du binaire** du jeu, pas un nom de set. La traduction se
fait dans le lanceur, une ligne par jeu, et tous les chemins pointent dans
`C:\Racecab\Games`. Pour ajouter un jeu, il suffit d'ajouter sa ligne au
lanceur et son entrée dans la liste.

Les noms courts (`DeadHeat`, `ID4Exp`, `ID5`, `or2spdlx`, `segartv`, `TokyoCop`,
`WMMT3`, `WMMT3DXP`, `RingRiders`…) sont ceux que les profils BFF reconnaissent
dans le titre de la console : ne pas les changer.

> **Le titre que BFF lit est celui de la CONSOLE du lanceur**, pas celui de
> la fenêtre du jeu. Le jeu, lui, impose son propre titre — Sega Race TV
> affiche « SEGA Race TV [srtv] ». C'est bien `[segartv]`, posé par le
> lanceur et porté par la console, qui désigne le profil. Dans le
> détecteur de processus du profil BFF, mettre `conhost|cmd`.

### Les parenthèses dans un chemin cassent un lanceur .bat

Piège général, pas propre à ce chargeur. `cmd` développe les variables en
**analysant** un bloc entre parenthèses, avant de l'exécuter :

```bat
if not exist "%GAME%" (
    echo Binaire introuvable : %GAME%
    exit /b 3
)
```

Si `%GAME%` contient une parenthèse — `Initial D 4 Export (Fr Traduction)`,
`Mario Kart Arcade GP DX (V1.10 - Mod FR 1h)`, `Crazy Ride (V1.9.0)` — la
parenthèse ferme le bloc et le lanceur meurt sur « `-` était inattendu »,
**même quand le fichier existe** : l'erreur est à l'analyse, pas à
l'exécution. Il faut écrire `echo ... "%GAME%"`, avec les guillemets.

### Les commandes : `controls.ini`

`controls.ini` suit la convention de l'image (*Correspondance des boutons et des
axes*, plus haut) :

| Panneau | vJoy | `controls.ini` |
|---|---|---|
| pièce, test, service, départ | boutons 1 à 4 | `JOY0_BUTTON_0` à `_3` |
| vue (`ViewChange`) | bouton 5 | `JOY0_BUTTON_4` |
| nitro (`Boost`) | bouton 7 | `JOY0_BUTTON_6` |
| rapport supérieur, inférieur | boutons 9 et 10 | `JOY0_BUTTON_8` et `_9` |
| musique (`MusicChange`), sirène des Gaelco | bouton 12 | `JOY0_BUTTON_11` |
| volant | axe X | `JOY0_AXIS_0` |
| accélérateur | axe Y, vers le minimum | `JOY0_AXIS_1_NEGATIVE_SIDE` |
| frein | axe Z, vers le minimum | `JOY0_AXIS_2_NEGATIVE_SIDE` |

À savoir avant de le modifier :

- un jeu de course ne lit que les sections `[Common]` et `[Driving]` ;
- `_NEGATIVE_SIDE` convient à une pédale au repos au centre de l'axe. Ne pas le
  confondre avec `_NEGATIVE_HALF`, qui combine deux gâchettes ;
- ne pas lier le volant ni les pédales au clavier : une action numérique écrit la
  même voie que l'axe ;
- un axe ne porte que quelques liaisons, les suivantes sont rejetées ;
- recopier le fichier modifié dans `C:\Racecab\Saves\linuxloader_single\`.

Dans le menu de test des jeux Gaelco, la vue monte, la musique descend, le
départ entre.

### OutRun 2 SP SDX : un retour de force plus complet

Avec une borne réglée en STANDARD, le jeu n'envoie presque que ses chocs : le
volant paraît mou. linuxloader peut calculer la force d'après la voiture (poids
du volant selon la vitesse, dérapage, bordures, moteur, chocs). Pour l'activer,
ajouter à la fin de `C:\Racecab\Saves\linuxloader_single\linuxloader.ini` :

```ini
[Game.outrun2-rev-a]
FFB_PHYSICS = true
```

Ne pas l'activer avec une vraie carte moteur Sega pilotée en direct (listes
Raw) : elle n'en reçoit rien, et le centrage du volant au démarrage est écourté.

### Sorties réseau toujours actives

`OUTPUTS_NETWORK = true` dans `linuxloader.ini`, comme `Outputs = "net"` dans le
`Supermodel.ini` : le chargeur envoie toujours les octets de la carte de pilotage
émulée à BFF, en TCP sur le port 8000, en plus des
effets ressentis par le volant. C'est **BFF** qui choisit lequel des deux il
utilise, d'après le profil que lui désigne le titre de la console. Les
réglages sont donc les mêmes en mode normal et en mode brut, et le seul
écart entre les deux lanceurs est le `_raw` du titre.

### Fenêtre sans bordure

`DISPLAY_MODE = BORDERLESS` dans `linuxloader.ini` (`BORDERLESS_STRETCH` en
super-résolution) : une fenêtre sans bordure à la résolution du bureau.
Contrairement au plein écran exclusif, elle **ne se réduit pas** quand une autre fenêtre prend le
focus — un plein écran exclusif réduit, le jeu continue sans recevoir les
entrées — et elle ne change pas le mode de l'écran.

### Le bouton Test ne quitte pas le jeu

Le processus lancé par AttractMode Plus est un **superviseur** : il lance le jeu dans un processus enfant, et quand le jeu
quitte sur Test il lance le menu de test, puis relance le jeu. Il ne rend la
main qu'à la vraie fin. `start /WAIT` attend donc jusqu'au bout, et le
front-end ne revient pas prématurément. On voit **deux** `linuxloader.exe`
par partie : le superviseur, sans fenêtre, et le jeu.

### Le menu de réglages est sur Tab

Tab ouvre les réglages et met le jeu en pause ; Tab referme. C'est la même touche
que pour Flycast, windowsloader et Supermodel. Pour une borne publique, mettre
dans le gabarit `linuxloader.ini.template`, section `[Launcher]`, puis relancer
Build-Config :

```ini
SETTINGS_MENU = false
```

Tab ne fait alors plus rien et la touche va au jeu.

### Le dossier d'écriture

`C:\Racecab\Saves\linuxloader_single` en solo, `linuxloader_link_cabN` en link.
Chaque jeu y a son sous-dossier, par exemple `srtv\eeprom.bin` et `sram.bin` pour
Sega Race TV. Les réglages de départ des jeux sont des modèles,
`linuxloader\saves_single` et `linuxloader LINK\saves_link_cabN`, posés par
Build-Config.

### À savoir, jeu par jeu

- **Sega Race TV** : laisser `SRTV_IPADDRESS` vide dans `linuxloader.ini`.
  Une adresse qui n'est pas celle du PC fait quitter le jeu vers 42 s, sans
  message.
- **R-Tuned** a une boîte manuelle : passer la première au départ (bouton 9).
- **Nirin** : une partie coûte deux pièces ; pas de moteur de guidon.
- **Initial D 4 et 5** : la carte du joueur est lue à travers le dossier
  d'écriture, sans copie manuelle des `.crd`.

## Jeux Windows — windowsloader

Même idée pour les jeux d'arcade **Windows** : Sega Europa R, Ringwide, Ringedge,
NU et ALLS, Taito Type X, Namco ES3, Konami PC, UNIS, Raw Thrills, Global VR…
`windowsloader` lance le jeu lui-même avec son matériel émulé.

Il vit dans `C:\Racecab\Emulators\windowsloader` (solo) et `windowsloader LINK`
(link) : `windowsloader.exe`, `windowsloader32.dll`, `windowsloader64.exe`,
`windowsloader64.dll`, `wl_avsboot.exe`, `lang\`, `controls.ini`,
`windowsloader.ini` et les lanceurs. Dans AttractMode Plus, ses jeux sont dans
« Arcade PC loaders » et « Arcade PC loaders multi ».

- **Toujours `windowsloader.exe`**, même pour un jeu 64 bits : il passe la
  main à `windowsloader64.exe` tout seul.
- **Fenêtre sans bordure** : `windowsloader.ini`, produit par Build-Config, pose
  `DISPLAY_MODE = BORDERLESS` (`BORDERLESS_STRETCH` en super-résolution). Elle ne
  se réduit pas quand elle perd le focus et ne change pas le mode de l'écran.
- Le jeu est lancé dans son propre dossier ; le dossier courant n'importe
  pas. Le lanceur attend la fin du jeu, donc `start /WAIT` fonctionne.
- Le menu de service s'ouvre dans le même processus, **sauf** pour Sonic
  (`gametest.exe`), K.O. Drive (`TestMode.exe -t`) et Ford Racing
  (`GameShell.exe`), qui ont un programme de test séparé.
- **Tab** ouvre le menu de réglages, qui se désactive comme celui de linuxloader
  (`SETTINGS_MENU = false`) ; **Échap** quitte le jeu.

### Les commandes : `controls.ini`

Même convention que linuxloader, avec en plus les quatre boutons de vue (5 à 8)
et les rapports 1 à 6 d'une grille en H (19 à 24). Une section
`[Driving.<jeu>]` remplace, pour ce jeu seulement, les lignes de `[Driving]`
qu'elle reprend.

### Le dossier d'écriture

Les lanceurs passent `--write-dir C:\Racecab\Saves\windowsloader_single`, ou
`windowsloader_link_cabN` en link. `windowsloader.ini` et `controls.ini` y sont
recopiés au premier lancement, et ce sont ces copies qui servent ensuite. Ce que
chaque jeu écrit (`wl_sram.bin`, `wl_eeprom.bin`, lecteurs `D:`, `E:` et `Y:`) va
dans `<dossier>\<jeu>\`. Les réglages de départ (partie gratuite, étalonnage,
numéro de cabine) sont des modèles, `windowsloader\saves_single` et
`windowsloader LINK\saves_link_cabN`, posés par Build-Config.

### Les sorties réseau

`OUTPUTS_NETWORK = true` (TCP 8000 vers BFF) : lampes, vitesse, rapport… Les
profils `WinL-*` s'en servent pour les lampes du panneau. Le retour de force, lui,
part directement au volant : il n'y a pas de liste Raw pour windowsloader.

### À savoir, jeu par jeu

- **Retour de force à activer dans le jeu** (menu de test, déjà fait sur
  l'image) : Mario Kart DX 1.18 (« ハンドル反力の使用 » → ON), Mario Kart DX 1.10 (« Reaction force » → ON),
  Wangan Midnight 5 (ゲーム設定 → ステアリング反力の使用 → ON), Wangan
  Midnight 5 DX+ (« STEERING POWER » → ON).
- **Chase HQ 2 et Virtua RLimit demandent un étalonnage** (« PLEASE
  CALIBRATE »), déjà fait dans les modèles. Chase HQ 2 (`rtb.dat`, `rtc.dat`) :
  volant motorisé (tenir à gauche, puis à droite, chaque étape dure environ
  8 s), puis accélérateur et frein. Virtua RLimit (`expdat`, `extdat`) :
  accélérateur et frein seulement, le curseur se déplace avec les vitesses. Puis
  « SAVE AND EXIT ».
- **Mario Kart DX en link** : toutes les bornes doivent lancer la même version du
  jeu, et chacune avoir un numéro de carte différent, au menu de test (基板ID en
  1.18, Board ID en 1.10). C'est déjà fait dans les modèles des cabines 1 et 2.


# Change log

---
2026-12-26:
- windowsloader 20261226-1, linuxloader 20261226-34.
- BackForceFeeder profiles, panels with four view buttons: the siren of Tokyo Cop, the music of Cruis'n Blast, the special keys of Wasteland Racers, the fireworks of Let's Go Safari, the turn signals of Sega Driving Simulator, the triggers and thumb buttons of Hydra and Vapor TRX are on a button; in Batman, fire is on View 2 and the handbrake on View 3.
- Cruis'n Exotica, panels with four view buttons: View 1 = previous view, View 2 = next view, View 4 = radio.
- Battle Gear 4 Pro, panels with four view buttons and no handbrake: the handbrake on View 2 works at each press, no longer one press in two.
- Sega Race TV: sharper screen effects; ASPECT_RATIO 16:9 or 21:9 in linuxloader.ini shows a wider race (4:3 as before by default).
- Initial D 8: the volumes of the music, of the engines and of the other sounds are set apart from the windowsloader menu (Tab).
- Games with an online server: the KEYCHIP number can be typed in the windowsloader menu, beside the card number.

---
2026-12-25:
- BackForceFeeder profiles: on the panels with two view buttons, with one, and with one and a handbrake, more games have their nitro, turbo, music, siren or handbrake on a button; a view button never alternates with something else. What each button does: annexe B, at the end.
- BackForceFeeder profiles: new panel ControlSets-4VB+HandBrake-H4 (four view buttons, H shifter with four gears, handbrake on input 12).
- windowsloader: in Batman, fire and handbrake are on two different buttons (vJoy 7 and 6).
- BackForceFeeder profiles: on the Delo panel, the shifter is read on its own contacts (up 24, down 23) instead of inputs 9 and 10.
- windowsloader 20261224-1, linuxloader 20261225-33, Flycast 2.7-425.
- Flycast: no more crash now and then at the start of a game, nor when Faster Than Speed is left at once.
- Initial D 5, linked: the in-store battle can be chosen again.
- Initial D 4 and 5: the shifter moves in the menus (pulled = down, pushed = up); the in-store battle no longer needs a keyboard.
- Hummer Extreme, linked: cabinet 2 no longer stops at "Error 1011 CALIBRATION SETTING".
- MAME, linked: the AT/MT button of Midnight Run and Winding Heat works again; the coin key of GTI Club and the test key of Power Drift work next to their buttons.
- MAME, linked: free play in Ace Driver, Victory Lap, Ridge Racer 2, Midnight Run, Winding Heat, GTI Club and, on cabinet 1, F1 Super Lap. Both Winning Run and Power Drift still ask for a coin.

---
2026-12-24:
- Initial D 8: free play from the very first start on a fresh save; it asked for coins until the second one.

---
2026-12-23:
- Reset-Cabinet.ps1 asks yes or no before it erases, instead of the name of the cabinet.

---
2026-12-22:
- windowsloader 20261222-2 of 2026-12-22, Supermodel 0.4-20261221-git-dc6f51c, linuxloader 20261222-32, AttractPlus 3683ecb, BackForceFeeder 0.9.0.286.
- AttractPlus: no more black screen in place of the menu after a game.
- windowsloader: the force feedback no longer crashes Need for Speed Heat Takedown; no force is sent to the wheel once a game has ended.
- Need for Speed Heat Takedown (Adrenaline) added: in C:\Racecab\Games, in the Arcade PC loaders list, at 1280x720, in free play. No Start button: the accelerator starts the game; Boost is on vJoy 7 and vJoy 5 (View 1, for the panels with two view buttons). Game and attract sound at 20.
- Utils\Config-Video.cmd sets the screen, from a menu. It replaces SetCRT*.bat and SetLCD*.bat. SetCabinet.bat (use Build-Config.ps1 -cabinet), SetWindowsNetwork_RunAsAdmin.bat, Disable-Nagle.ps1, reset_ssd_params.bat (use Reset-Cabinet.ps1) and ffbplugin_off are removed as well.
- image-version.json notes the monitor, the resolution, the number of the cabinet and the number of cabinets. It replaces Configured_for_*.txt.
- GRID with TeknoParrot: its solo and link settings are found again since the game is in C:\Racecab\Games\Sega Grid.
- No VBS script any more: the launchers close a program with taskkill, and Serveur_MKDX types with SendKeysCab.ps1. killProcess.vbs is removed.
- windowsloader: fewer frozen pictures in Need for Speed Heat Takedown.
- linuxloader: stronger vibration and dampers in the Sega servo board games (Initial D 4 and 5, Race TV, Hummer Extreme), as on a cabinet.
- linuxloader: a game stuck while opening the wheel (black screen) is ended after 15 s and started once more.
- linuxloader: vertical sync on for every game; Dead Heat's centring spring at 200 %, its test menu moves with the shifter.
- Aqua Jet moved from the Other list to Bike 3D.
- BackForceFeeder profiles: the force settings of the reference cabinet in the eight panels, with a damping for the games whose wheel swings (Sega Rally 3, Wacky Races, Sega Racing Classic, Dirty Drivin', Cruis'n Blast, Initial D 4 and 5, OutRun 2, Battle Gear, Road Fighters 3D, Frenzy Express). BackForceFeeder 0.9.0.280 or later. They were set on a direct drive motor: with a belt, lower Damper_Bv if the wheel feels heavy.
- windowsloader: Sega Rally 3's own damper off, its BackForceFeeder profile damps the wheel.
- BackForceFeeder profiles: the linuxloader games and Sega World Driver Championship now read the network outputs, in the eight panels; their lamps stayed off before.
- MAME: Battle Gear 1 shifts on vJoy 9 and 10 and changes view on vJoy 5, like Battle Gear 2.

---
2026-12-21:
- windowsloader 20261221-1 of 2026-12-21.
- windowsloader: Sega Rally 3 with the Revo circuits no longer closes when an Alpine 2 circuit loads.
- Dirty Drivin': the car no longer drives by itself (Auto Gas off) and the sound is on, alone and linked.
- linuxloader: OutRun 2 SP SDX, Hummer Extreme and Initial D 4 Export start with their test menu settings already made (OutRun 2 as a standard cabinet). A cabinet that already played them keeps its own.
- GRID, Sega Racing Classic and the seven Raw Thrills games (rawart ...) moved from the root of C: to C:\Racecab\Games (C:\Sega is now C:\Racecab\Games\Sega Grid). The windowsloader launchers, the Teknoparrot-latest profiles and the saves kept by windowsloader follow; free play and calibration are kept.
- MAME: Battle Gear 2 gets its nvram (free play, AFSS wheel); it no longer stops on RANKING DATA LOST. mame3d 0.289-3028-gf81d747 and its FFBPlugin.ini keys for Battle Gear.

---
2026-12-20:
- windowsloader 20261220-3, linuxloader 20261220-29, mame3d 0.289-3019-g4b3018a, Keisho v0.9.63-86, Supermodel 0.4-20261219-git-5c4407a, Hikaruloader 0.8.25, Flycast 2.7-423 of 2026-12-20.
- windowsloader: when a cabinet leaves a linked Wacky Races or Chase H.Q. 2, the other one goes on racing without a pause.
- Flycast: Club Kart 2003 moves again: its EEPROM is the factory one again (a game setting kept the kart on the start line); Flycast sets free play itself.
- windowsloader: The Fast and the Furious, Drift and SuperCars send their lamps and can be drawn in 16:9 at the screen's resolution (ASPECT_RATIO, ORIGINAL by default); the game list has a settings window.
- linuxloader: Tuning Race also links with LINK = AUTO.
- linuxloader: Hummer Extreme holds the wheel where the game asks (FFB_CENTRING_SPRING, 100 by default, 0 removes it).
- MAME: the four gears of a gate shifter (vJoy 19 to 22) work in Daytona USA, Sega Rally Championship, Cruis'n USA, Cruis'n World, Cruis'n Exotica and Off Road Challenge; these cfg files need this version of mame3d. Battle Gear and Battle Gear 2 start again: Battle Gear reaches a race; Battle Gear 2 first looks for its network for about a minute.
- linuxloader: in a linked Tuning Race, when the other cabinet leaves, the wheel is let go during the 5 s pause, and Escape pressed during the pause still quits.
- Hikaruloader: the Club Kart card page is drawn on Intel graphics cards (it was empty); on these cards its menus are slower.
- Supermodel: ENHANCED force feedback for Sega Rally 2, Sega Rally, Scud Race and Dirt Devils, off by default: tick it in the settings menu (Tab), Force feedback page. The other games' force does not change. It can be strong: start with a reduced force. Leave the wheel free while Daytona USA or Sega Rally starts, their board looks for its stops.
- Free play set in every linuxloader game, alone and linked: Tuning Race, Ring Riders, Tokyo Cop, Dead Heat Riders, Maximum Heat 3D, Nirin, Wangan Midnight Maximum Tune 3 and 3DX+, Cruis'n Blast.
- Hikaruloader: Club Kart, Club Kart 2003, King of Route 66, Crazy Taxi and F355 Challenge Deluxe are in free play.
- Cruis'n Blast: the steering was reversed, its calibration files are corrected.
- Sonic & SEGA All-Stars Racing, K.O. Drive, Let's Go Safari: the Test button opens the game's test program instead of closing the game.
- Lamps: Nirin, Maximum Heat 3D's 2D/3D button, Cruis'n Blast, Battle Gear 4's Hazard and Start. Most lamps are also sent by name (LampStart, LampView1...).
- BackForceFeeder, 52 profiles of windowsloader and linuxloader games, all panels: the panel's Start, View 1 to 4 and leader lamps follow the game's lamps by name. They followed their number, different from one game to the next: Sega Racing Classic lit the wrong lamps, and Start of Sonic & SEGA All-Stars Racing, K.O. Drive or Initial D could drive the coin meter. No game lamp goes to the coin meter any more.
- Ring Riders: the View button changes the view again and the brake pedal lights its lamp.
- Road Fighters 3D: the wheel's force is progressive, it was always at its maximum. It stays strong and can make a free wheel swing.
- Winter X Games SnoCross: the test menu's Wheel Test turns the wheel, at full strength: keep your hands off.
- Ford Racing: the car pictures are whole above 640x480.
- windowsloader: now and then a game started with neither wheel nor buttons, the controller being read while it was opened. Not seen again in 297 starts.
- GRID and DiRT Showdown: the calibration saved in the write folder is read.
- Batman: the picture fills the screen on displays without a 1360x768 mode, whatever VIRTUAL_DISPLAY says.
- D1GP Arcade: the wheel finds its centre when the game starts, and the shocks have their shape (checked with a simulated wheel only).

---
2026-12-18:
- Keisho v0.9.63-83, Supermodel 0.4-20261218-git-2a4e987, linuxloader 20261217-24, windowsloader 20261217-2, Flycast 2.7-406, Hikaruloader 0.8.22.
- Every emulator answers `--version` with one line: its name, version and edition; the version is the second word.
- Flycast follows the official Flycast of 12/12; F355 starts from any folder.
- Hikaruloader ends with an exit code that tells the error (0 when all went well).
- linuxloader refuses an unknown command line option (exit code 1).
- Supermodel linked, Model 1 and 2: a cabinet closed or started again no longer stops the other one, and the link comes back, also for Indy 500, Touring Car and Super GT 24h. A slave frozen for more than 30 s while the master was off starts again when the master comes back.

---
2026-12-16:
- Keisho v0.9.63-82, Supermodel 0.4-20261216-git-ad8983f, linuxloader 20261216-23, windowsloader 20261216-3.
- Batman no longer changes Windows' general volume. Wacky Races links again right after a game played alone.
- Supermodel linked: Daytona USA Saturn Ads, Super GT 24h, Sega Rally, Virtua Racing, Indy 500, Over Rev and Touring Car added. All its linked games, Model 1, 2 and 3, are in one list, SupermodelMulti. Indy 500, Touring Car, Super GT 24h and Virtua Racing: if one cabinet was closed, start the game again on both.
- AttractPlus: the game lists are the same at every resolution: their 24 copies by resolution (`ArcadeLoaders_*`, `Bike3D_*`) are removed, and Build-Config no longer writes any list.
- AttractPlus: 15 game lists that no menu opened are removed with their displays (Model2*, Model3*, Naomi, LinuxLoader*, WindowsLoader*, TeknoParrot*); their games are in the other lists, but for the MAME entries of Daytona USA Saturn Ads and GTX.
- Daytona USA linked (Supermodel): a cabinet closed or started again alone no longer stops the other one, and the link comes back by itself.
- OutRun 2: the test menu no longer resets the game's settings. Linked, a cabinet that leaves no longer freezes the other one, which starts the game again by itself; press Escape twice if the first press comes during that restart.
- Sega World Drivers Championship: the wheel's four colour buttons work again (View1 red, View2 blue, View3 yellow, View4 green).
- windowsloader has no default ALL.Net server any more: Initial D Zero, Initial D 8 and SWDC stay offline unless `TITLE_HOST` is set in `windowsloader.ini.template`.

---
2026-12-13:
- windowsloader and linuxloader replace Teknoparrot in every menu (Windows and Linux PC arcade games, single and link). Teknoparrot-latest stays on the disk, out of the menus, for comparison.
- Keisho replaces the former Model 2 emulator. Hikaruloader replaces Demul (Hikaru, Gaelco, and Naomi as a second choice). The separate MAME for the Namco link is gone: the main MAME does it.
- AttractMode Plus replaces Hyperspin. New menus: Sega Model 1-2-3, Sega Naomi, Arcade PC loaders, separate bike menus, Raw (drive board) versions.
- One generic launcher per emulator; they write in `C:\Racecab\Saves` (a single UWF exclusion).
- One configuration tool, Build-Config.ps1, behind the resolution scripts (SetXXX.bat) and the cabinet script (SetCabinet.bat); links from 2 to 16 cabinets.
- Every game is in the menus at every resolution.

---
2025-08-08:
- Update MAME and romset to 0.279, update Teknoparrot 1.0.0.1727, model2 to v1.1c from Sailorsat (many thanks to her invaluable contributions).

---
2025-04-22:
- Update BFF to 0.8.0.49 (support for Sega Servoboard). Update Teknoparrot 1.0.0.1606, Supermodel 2025-04-22, flycast master 2025-04-15.

---
2024-11-28:
- Update Teknoparrot
- Fix OutRun2 SP DX not working with latest Teknoparrot
- Add files for 3840x2160 resolution
- Fix WackyRace brake pedal
- Removed directories for Supermodel with FFB plugin
- Add CrazyRide (1P)

---
2024-11-08:
- Update BFF 0.7.0.159, MAME 0.271 (no nag), MAME FFB plugin, Supermodel
- Fix flycast FFB: removed FFB plugin

---
2024-08-09:
- Update BFF 0.7.0.144, TP 1340, MAME 0.268 (no nag), MAME FFB plugin, Supermodel
- Add Wasteland Racers

---
2024-06-14:
- Update BFF 0.7.0.135, TP 1269, MAME 0.266 (no nag), MAME FFB plugin, Supermodel
- Update Demul for Hikaru (Nascar and SWPR)

---
2024-05-02:
- Update BFF 0.7.0.129, TP 1250, MAME 0.265
- Fix MKDX/WMMT6/IDZv2TP not exiting with Start+VR1 due to being launched as administrator (not required anymore)
- Fix KO Drive
- Fix Flycast stretch not working for F355 as it uses the parameters in emu.cfg file (copy files when video is configured)
- Add Win10 English language pack

---
2024-04-05:
- Fix Initial D Zero v2.30
- Add TP Serial (ex Patreon) games

---
2024-03-19:
- add more games for 1024x384p (DJ Goliath)
- update BFF and Videoamp
- add raverace to Multi
- add _nativeFFB
- fix FFB Plugin opengl32.dll for supermodel

---
2024-03-08:
- fix Daytona USA 3/NSE Link mode
- fix MAME nvram for Link mode for f1lap, radr, orunner
- add m2lagfix for Model 2 Link mode

---
2024-02-02:
- fix OR2 force feedback
- add scripts in Utils/ to easily change all configurations options for CRT or LCD mode

---
2024-01-04:
- fix disk structure for Raw Thrills Games (rawart)

# Annexe A - Quitter un jeu

On quitte un jeu avec la touche Échap : soit par la règle clavier du profil du
jeu dans le BackForceFeeder (maintenir des boutons du panneau), soit avec un
vrai clavier. Sur une borne en accès public, la règle BFF est désactivée et
seul un vrai clavier permet de quitter. Tous les émulateurs et chargeurs de
l'image quittent par Échap.

Un jeu lancé en administrateur ne reçoit pas les touches simulées par le BFF,
qui ne tourne pas en administrateur : seul un vrai clavier le quitte.

Les jeux multi-cartes de Flycast (F355 Challenge 1 et 2) ouvrent une fenêtre
par carte : `RunFlycastGame.cmd` ferme toutes les fenêtres de flycast dès que
l'une d'elles est fermée, si bien qu'un seul Échap suffit.

Les lanceurs (.bat ou .cmd) appelés par AttractMode Plus doivent finir par
EXIT : AttractMode Plus les lance par `cmd /K`, qui garde la console ouverte
sinon, et reste alors bloqué sur un écran noir après la fin du jeu.

# Annexe B - Les boutons de chaque jeu, panneau par panneau

Ce que fait chaque bouton dans les jeux qui ont plus que des vues et des
vitesses. Dans les autres jeux, chaque bouton de vue choisit une vue, Start
lance la partie et le levier passe les vitesses.

Comment lire les tableaux :

- **A → B → C** : une séquence, un appui par fonction, puis retour à A.
- **A + B** : les deux en même temps, tant que le bouton est tenu. Avec
  « Départ + nitro », Start lance la partie, puis donne le nitro en course.
- **Départ ; et aussi A → B** : Start lance la partie et avance aussi dans la
  séquence.
- **Vue suivante, vue précédente** : avance ou recule d'une vue, sans boucle.
- **Sans bouton** : ce que ce panneau ne permet pas dans ce jeu.

## Deux boutons de vue

Profils : `ControlSets-2VB-UpDn`.

| Jeu | Vue 1 | Vue 2 | Start | Levier | Sans bouton |
|:--|:--|:--|:--|:--|:--|
| Battle Gear 4 Tuned et Pro | Vue | Frein à main | Départ | Vitesses | - |
| Valve Limit R, NASCAR Racing, NASCAR Team Racing | Vue | Frein à main | Départ + nitro | Vitesses | - |
| Need for Speed Underground | Vue | Nitro | Départ et remise en piste | Vitesses | Frein à main |
| DiRT Showdown | Vue | Turbo | Départ | aucune | - |
| R-Tuned | Vue | Turbo | Départ | Vitesses | - |
| Maximum Heat | Vue | Nitro | Départ | Vitesses | - |
| Dead Heat, Dead Heat Riders | Vue | Nitro | Départ | Vitesses | - |
| Wangan Midnight Maximum Tune 3 | Vue | Réponse aux défis | Départ | Vitesses | - |
| Wangan Midnight Maximum Tune 5 et 6 | Vue | Réponse aux défis | Départ | Vitesses | - |
| Cars | Retournement | Saut | Départ | aucune | - |
| Wacky Races | Vue | Objet | Départ | aucune | - |
| Batman | Vue | Tir | Départ | aucune | Frein à main |
| Sonic & SEGA All-Stars Racing | aucune | Objet | Départ | aucune | - |
| Mario Kart Arcade GP DX | Bouton Mario | Objet | Départ | Bas : objet | - |
| GTI Club Supermini Festa | aucune | Bouton d’action | Départ | Vitesses | - |
| Let's Go Safari | Vue | Parcours 3 → parcours 4 → parcours 2 → parcours 1 | Feu d’artifice | Vitesses | - |
| Tokyo Cop (linuxloader) | Vue | Sirène | Départ et klaxon | aucune | - |
| Cruis'n Blast | Vue | Musique | Départ et turbo | aucune | - |
| Fast and Furious Super Bikes 2 | Vue | Musique | Départ | Vitesses | - |
| Fast and Furious, Super Bikes, SuperCars | Vue | Frein à main | Départ | Vitesses | - |
| Winter X Games SnoCross | Vue | Boules de neige | Départ et nitro | aucune | - |
| Chase H.Q. 2 | Nitro | Nitro du levier | Départ | Vitesses | - |
| Sega World Drivers Championship | Vue | Jaune → vert → bleu → rouge | Départ | Vitesses | - |
| Wasteland Racers 2071 | Vue | Touche spéciale 1 → touche spéciale 2 → touche spéciale 3 → touche spéciale 4 | Départ et turbo | Haut : vitesse ; bas : turbo | - |
| Frenzy Express | Choix à droite | aucune | Départ | aucune | - |
| Sega Rally (MAME) | Vue | Frein à main | Départ | Vitesses | - |
| GTI Club (MAME) | Boîte auto/manuelle | Frein à main | Départ et vue | Vitesses | - |
| Indy 500, Over Rev, Sega Touring Car (MAME) | Zoom avant | Zoom arrière | Départ | Vitesses | - |
| Hydra | Turbo | Gâchette gauche + gâchette droite | Pouce gauche + pouce droit | Manche avant / arrière | - |
| Vapor TRX | Vue gauche → vue droite | Gâchette gauche + gâchette droite | Pouce gauche + pouce droit | Manche avant / arrière | - |
| Spy Hunter | Missiles | Huile → fumée | Départ et camion d’armes | Haut : vitesse ; bas : mitrailleuse | - |
| Spy Hunter 2 | Mitrailleuse | Missiles → huile → fumée | Départ et camion d’armes | Vitesses | - |
| Thrash Rally, Neo Drift Out | Bouton C | Bouton D | Départ | Vitesses | - |
| Road Riot 4WD | Tir gauche | Tir droit | Départ | aucune | - |
| Road Fighter | Bouton 1 | Bouton 2 | Départ | aucune | - |
| Rally Bike | Bouton 1 | Bouton 2 | Départ | aucune | - |
| Stadium Cross | Attaque | Cabrage | Départ | aucune | - |
| Chequered Flag | Bouton 2 | Vitesse | Départ | aucune | - |
| Motor Raid | Coup de pied | Coup de poing | Départ | aucune | - |
| Maximum Speed | Rapport haut | Rapport bas | Départ et vue | Haut : rapport haut ; bas : rapport bas | - |
| F-Zero AX | Vue 1 → vue 2 → vue 3 → vue 4 | Turbo | Départ | Monter / descendre | Palette gauche, palette droite |
| Mario Kart Arcade GP 1 et 2 | Objet | Annuler | Départ | Haut : objet | - |
| The King of Route 66 | Vue | Klaxon | Départ + essuie-glace | Vitesses | - |
| OutRunners | Musique du DJ | Musique suivante | Départ | Vitesses | Musique précédente |
| Cool Riders | Musique précédente | Musique suivante | Départ | Vitesses | - |
| Harley-Davidson & L.A. Riders | Vue | Frein arrière | Départ + musique | Vitesses | - |
| Chase Bombers | Nitro | Bouton 5 | Départ | Haut : vitesse | - |
| Driver's Edge | Turbo | Dépanneuse → klaxon → ventilateur | Démarreur | Vitesses | - |
| Roads Edge, Xtreme Rally | Vue 1 → vue 2 | Musique 1 → musique 2 → musique 3 → musique 4 | Départ | Vitesses | - |
| Cruis'n Exotica | Vue 1 → vue 2 → vue 3 → vue 4 | Radio | Départ | Vitesses | - |
| Sega Driving Simulator, Tokyo Bus Guide | Vue | Clignotant gauche → clignotant droit | Départ ; et aussi annonce → portes → klaxon | Vitesses | - |
| ATV Track | Frein gauche | Frein droit | Départ | aucune | - |
| Daytona USA (Keisho et Supermodel) | Vue précédente | Vue suivante | Départ | Vitesses | - |
| Sega Rally (Keisho et Supermodel) | Vue | Frein à main | Départ | Vitesses | - |
| Sega Touring Car, Super GT 24h (Keisho et Supermodel) | Zoom avant | Zoom arrière | Départ | Vitesses | - |
| Sega Rally 2 (Keisho et Supermodel) | Vue | Frein à main | Départ | Vitesses | - |
| Sega Rally 3 | Vue | Frein à main | Départ | Vitesses | - |
| D1GP Arcade | Vue | Frein à main | Départ | Vitesses | - |
| Thrill Drive | aucune | Frein à main | Départ | Vitesses | - |
| Daytona Championship USA | Vue précédente | Vue suivante | Départ | Vitesses | - |

## Un seul bouton de vue, sans frein à main

Profils : `ControlSets-1VB-UpDn` et `ControlSets-1VB+H4`.

| Jeu | Vue | Start | Levier | Sans bouton |
|:--|:--|:--|:--|:--|
| Battle Gear 4 Tuned et Pro | Vue | Départ + frein à main | Vitesses | - |
| Valve Limit R, NASCAR Racing, NASCAR Team Racing | Vue | Départ + nitro | Vitesses | Frein à main |
| Need for Speed Underground | Nitro | Départ et remise en piste | Vitesses | Vue, frein à main |
| DiRT Showdown | Vue | Départ + turbo | aucune | - |
| R-Tuned | Vue | Départ + turbo | Vitesses | - |
| Maximum Heat | Vue | Départ + nitro | Vitesses | - |
| Dead Heat, Dead Heat Riders | Vue | Départ + nitro | Vitesses | - |
| Wangan Midnight Maximum Tune 3 | Vue | Départ + réponse aux défis | Vitesses | - |
| Wangan Midnight Maximum Tune 5 et 6 | Vue | Départ + réponse aux défis | Vitesses | - |
| Cars | Saut | Départ + retournement | aucune | - |
| Wacky Races | Vue | Départ | Objet (haut ou bas) | - |
| Batman | Vue | Départ + tir | aucune | Frein à main |
| Sonic & SEGA All-Stars Racing | Objet | Départ | aucune | - |
| Mario Kart Arcade GP DX | Bouton Mario | Départ + objet | Bas : objet | - |
| GTI Club Supermini Festa | Bouton d’action | Départ | Vitesses | - |
| Let's Go Safari | Vue | Parcours 3 → parcours 4 → parcours 2 → parcours 1 | Vitesses | Feu d’artifice |
| Tokyo Cop (linuxloader) | Vue | Départ et klaxon + sirène | aucune | - |
| Cruis'n Blast | Vue | Départ et turbo | aucune | Musique |
| Fast and Furious Super Bikes 2 | Vue | Départ + musique | Vitesses | - |
| Fast and Furious, Super Bikes, SuperCars | Vue | Départ + frein à main | Vitesses | - |
| Winter X Games SnoCross | Vue | Départ et nitro | Boules de neige (haut ou bas) | - |
| Chase H.Q. 2 | Nitro | Départ + nitro du levier | Vitesses | - |
| Sega World Drivers Championship | Vue | Départ | Vitesses | Jaune, vert, bleu, rouge |
| Wasteland Racers 2071 | Vue | Départ et turbo | Haut : vitesse ; bas : turbo | Touche spéciale 1, touche spéciale 2, touche spéciale 3, touche spéciale 4 |
| Frenzy Express | Choix à droite | Départ | aucune | - |
| Sega Rally (MAME) | Vue | Départ + frein à main | Vitesses | - |
| GTI Club (MAME) | Frein à main | Départ et vue | Vitesses | Boîte auto/manuelle |
| Indy 500, Over Rev, Sega Touring Car (MAME) | Zoom avant → zoom arrière | Départ | Vitesses | - |
| Hydra | Gâchette gauche + gâchette droite + pouce gauche + pouce droit | Turbo | Manche avant / arrière | - |
| Vapor TRX | Vue gauche → vue droite | Gâchette gauche + gâchette droite + pouce gauche + pouce droit | Manche avant / arrière | - |
| Spy Hunter | Missiles → huile → fumée | Départ et camion d’armes | Haut : vitesse ; bas : mitrailleuse | - |
| Spy Hunter 2 | Mitrailleuse | Départ et camion d’armes ; et aussi missiles → huile → fumée | Vitesses | - |
| Thrash Rally, Neo Drift Out | Bouton C | Départ + bouton D | Vitesses | - |
| Road Riot 4WD | Tir gauche + tir droit | Départ | aucune | - |
| Road Fighter | Bouton 1 | Départ + bouton 2 | aucune | - |
| Rally Bike | Bouton 1 | Départ + bouton 2 | aucune | - |
| Stadium Cross | Attaque | Départ + cabrage | aucune | - |
| Chequered Flag | Bouton 2 | Départ | Vitesse (haut ou bas) | - |
| Motor Raid | Coup de pied | Départ + coup de poing | aucune | - |
| Maximum Speed | Rapport haut | Départ et vue | Haut : rapport haut ; bas : rapport bas | - |
| F-Zero AX | Vue 1 → vue 2 → vue 3 → vue 4 | Départ + turbo | Monter / descendre | Palette gauche, palette droite |
| Mario Kart Arcade GP 1 et 2 | Objet | Départ | Haut : objet ; bas : annuler | - |
| The King of Route 66 | Vue | Départ + klaxon | Vitesses | Essuie-glace |
| OutRunners | Musique suivante | Départ | Vitesses | Musique du DJ, musique précédente |
| Cool Riders | Musique suivante | Départ | Vitesses | Musique précédente |
| Harley-Davidson & L.A. Riders | Vue | Départ + frein arrière | Vitesses | Musique |
| Chase Bombers | Nitro | Départ + bouton 5 | Haut : vitesse | - |
| Driver's Edge | Turbo | Démarreur ; et aussi dépanneuse → klaxon → ventilateur | Vitesses | - |
| Roads Edge, Xtreme Rally | Vue 1 → vue 2 | Départ ; et aussi musique 1 → musique 2 → musique 3 → musique 4 | Vitesses | - |
| Cruis'n Exotica | Vue 1 → vue 2 → vue 3 → vue 4 | Départ + radio | Vitesses | - |
| Sega Driving Simulator, Tokyo Bus Guide | Vue | Départ ; et aussi annonce → portes → clignotant gauche → clignotant droit → klaxon | Vitesses | - |
| ATV Track | Frein gauche + frein droit | Départ | aucune | - |
| Daytona USA (Keisho et Supermodel) | Vue 1 → vue 2 → vue 3 → vue 4 | Départ | Vitesses | - |
| Sega Rally (Keisho et Supermodel) | Vue | Départ | Vitesses | Frein à main |
| Sega Touring Car, Super GT 24h (Keisho et Supermodel) | Zoom avant → zoom arrière | Départ | Vitesses | - |
| Sega Rally 2 (Keisho et Supermodel) | Vue | Départ + frein à main | Vitesses | - |
| Sega Rally 3 | Vue | Départ + frein à main | Vitesses | - |
| D1GP Arcade | Vue | Départ + frein à main | Vitesses | - |
| Thrill Drive | Frein à main | Départ | Vitesses | - |
| Daytona Championship USA | Vue 1 → vue 2 → vue 3 → vue 4 | Départ | Vitesses | - |

## Un bouton de vue et un frein à main

Profils : `ControlSets-1VB+HandBrake-UpDn`, `-H4` et `-DeloH4UpDn`.

| Jeu | Vue | Frein à main | Start | Levier | Sans bouton |
|:--|:--|:--|:--|:--|:--|
| Battle Gear 4 Tuned et Pro | Vue | Frein à main | Départ | Vitesses | - |
| Valve Limit R, NASCAR Racing, NASCAR Team Racing | Vue | Frein à main | Départ + nitro | Vitesses | - |
| Need for Speed Underground | Vue | Nitro | Départ et remise en piste | Vitesses | Frein à main |
| DiRT Showdown | Vue | Turbo | Départ | aucune | - |
| R-Tuned | Vue | Turbo | Départ | Vitesses | - |
| Maximum Heat | Vue | Nitro | Départ | Vitesses | - |
| Dead Heat, Dead Heat Riders | Vue | Nitro | Départ | Vitesses | - |
| Wangan Midnight Maximum Tune 3 | Vue | Réponse aux défis | Départ | Vitesses | - |
| Wangan Midnight Maximum Tune 5 et 6 | Vue | Réponse aux défis | Départ | Vitesses | - |
| Cars | Retournement | Saut | Départ | aucune | - |
| Wacky Races | Vue | Objet | Départ | aucune | - |
| Batman | Vue | Frein à main | Départ + tir | aucune | - |
| Sonic & SEGA All-Stars Racing | aucune | Objet | Départ | aucune | - |
| Mario Kart Arcade GP DX | Bouton Mario | Objet | Départ | Bas : objet | - |
| GTI Club Supermini Festa | aucune | Bouton d’action | Départ | Vitesses | - |
| Let's Go Safari | Vue | Parcours 3 → parcours 4 → parcours 2 → parcours 1 | Feu d’artifice | Vitesses | - |
| Tokyo Cop (linuxloader) | Vue | Sirène | Départ et klaxon | aucune | - |
| Cruis'n Blast | Vue | Musique | Départ et turbo | aucune | - |
| Fast and Furious Super Bikes 2 | Vue | Musique | Départ | Vitesses | - |
| Fast and Furious, Super Bikes, SuperCars | Vue | Frein à main | Départ | Vitesses | - |
| Winter X Games SnoCross | Vue | Boules de neige | Départ et nitro | aucune | - |
| Chase H.Q. 2 | Nitro | Nitro du levier | Départ | Vitesses | - |
| Sega World Drivers Championship | Vue | Jaune → vert → bleu → rouge | Départ | Vitesses | - |
| Wasteland Racers 2071 | Vue | Touche spéciale 1 → touche spéciale 2 → touche spéciale 3 → touche spéciale 4 | Départ et turbo | Haut : vitesse ; bas : turbo | - |
| Frenzy Express | Choix à droite | aucune | Départ | aucune | - |
| Sega Rally (MAME) | Vue | Frein à main | Départ | Vitesses | - |
| GTI Club (MAME) | Boîte auto/manuelle | Frein à main | Départ et vue | Vitesses | - |
| Indy 500, Over Rev, Sega Touring Car (MAME) | Zoom avant | Zoom arrière | Départ | Vitesses | - |
| Hydra | Gâchette gauche + gâchette droite | Turbo | Pouce gauche + pouce droit | Manche avant / arrière | - |
| Vapor TRX | Vue gauche → vue droite | Gâchette gauche + gâchette droite | Pouce gauche + pouce droit | Manche avant / arrière | - |
| Spy Hunter | Missiles | Huile → fumée | Départ et camion d’armes | Haut : vitesse ; bas : mitrailleuse | - |
| Spy Hunter 2 | Mitrailleuse | Missiles → huile → fumée | Départ et camion d’armes | Vitesses | - |
| Thrash Rally, Neo Drift Out | Bouton C | Bouton D | Départ | Vitesses | - |
| Road Riot 4WD | Tir gauche | Tir droit | Départ | aucune | - |
| Road Fighter | Bouton 1 | Bouton 2 | Départ | aucune | - |
| Rally Bike | Bouton 1 | Bouton 2 | Départ | aucune | - |
| Stadium Cross | Attaque | Cabrage | Départ | aucune | - |
| Chequered Flag | Bouton 2 | Vitesse | Départ | aucune | - |
| Motor Raid | Coup de pied | Coup de poing | Départ | aucune | - |
| Maximum Speed | Rapport haut | Rapport bas | Départ et vue | Haut : rapport haut ; bas : rapport bas | - |
| F-Zero AX | Vue 1 → vue 2 → vue 3 → vue 4 | Turbo | Départ | Monter / descendre | Palette gauche, palette droite |
| Mario Kart Arcade GP 1 et 2 | Objet | Annuler | Départ | Haut : objet | - |
| The King of Route 66 | Vue | Klaxon | Départ + essuie-glace | Vitesses | - |
| OutRunners | Musique du DJ | Musique suivante | Départ | Vitesses | Musique précédente |
| Cool Riders | Musique précédente | Musique suivante | Départ | Vitesses | - |
| Harley-Davidson & L.A. Riders | Vue | Frein arrière | Départ + musique | Vitesses | - |
| Chase Bombers | Nitro | Bouton 5 | Départ | Haut : vitesse | - |
| Driver's Edge | Turbo | Dépanneuse → klaxon → ventilateur | Démarreur | Vitesses | - |
| Roads Edge, Xtreme Rally | Vue 1 → vue 2 | Musique 1 → musique 2 → musique 3 → musique 4 | Départ | Vitesses | - |
| Cruis'n Exotica | Vue 1 → vue 2 → vue 3 → vue 4 | Radio | Départ | Vitesses | - |
| Sega Driving Simulator, Tokyo Bus Guide | Vue | Clignotant gauche → clignotant droit | Départ ; et aussi annonce → portes → klaxon | Vitesses | - |
| ATV Track | Frein gauche | Frein droit | Départ | aucune | - |
| Daytona USA (Keisho et Supermodel) | Vue 1 → vue 2 → vue 3 → vue 4 | Vue 2 | Départ | Vitesses | - |
| Sega Rally (Keisho et Supermodel) | Vue | Frein à main | Départ | Vitesses | - |
| Sega Touring Car, Super GT 24h (Keisho et Supermodel) | Zoom avant → zoom arrière | Zoom arrière | Départ | Vitesses | - |
| Sega Rally 2 (Keisho et Supermodel) | Vue | Frein à main | Départ | Vitesses | - |
| Sega Rally 3 | Vue | Frein à main | Départ | Vitesses | - |
| D1GP Arcade | Vue | Frein à main | Départ | Vitesses | - |
| Thrill Drive | aucune | Frein à main | Départ | Vitesses | - |
| Daytona Championship USA | Vue 1 → vue 2 → vue 3 → vue 4 | Vue 2 | Départ | Vitesses | - |

## Quatre boutons de vue

Profils : `ControlSets-4VB-UpDn` et `ControlSets-4VB-H4`.

| Jeu | Vue 1 | Vue 2 | Vue 3 | Vue 4 | Start | Levier | Sans bouton |
|:--|:--|:--|:--|:--|:--|:--|:--|
| Battle Gear 4 Tuned et Pro | Vue | Frein à main | aucune | aucune | Départ | Vitesses | - |
| Valve Limit R, NASCAR Racing, NASCAR Team Racing | Vue | Frein à main | Nitro | aucune | Départ | Vitesses | - |
| Need for Speed Underground | Vue | Frein à main | Nitro | aucune | Départ et remise en piste | Vitesses | - |
| DiRT Showdown | Vue | aucune | Turbo | aucune | Départ | aucune | - |
| R-Tuned | Vue | aucune | Turbo | aucune | Départ | Vitesses | - |
| Maximum Heat | Vue | aucune | Nitro | aucune | Départ | Vitesses | - |
| Dead Heat, Dead Heat Riders | Vue | aucune | Nitro | aucune | Départ | Vitesses | - |
| Wangan Midnight Maximum Tune 3 | Vue | aucune | Réponse aux défis | aucune | Départ | Vitesses | - |
| Wangan Midnight Maximum Tune 5 et 6 | Vue | Réponse aux défis | aucune | aucune | Départ | Vitesses | - |
| Cars | aucune | Saut | Retournement | aucune | Départ | aucune | - |
| Wacky Races | Vue | Objet | aucune | aucune | Départ | aucune | - |
| Batman | Vue | Tir | Frein à main | aucune | Départ | aucune | - |
| Sonic & SEGA All-Stars Racing | aucune | Objet | aucune | aucune | Départ | aucune | - |
| Mario Kart Arcade GP DX | aucune | Objet | Bouton Mario | aucune | Départ | Bas : objet | - |
| GTI Club Supermini Festa | aucune | Bouton d’action | aucune | aucune | Départ | Vitesses | - |
| Let's Go Safari | Vue | Parcours 3 → parcours 4 → parcours 2 → parcours 1 | Parcours 3 → parcours 4 → parcours 2 → parcours 1 | aucune | Feu d’artifice | Vitesses | - |
| Tokyo Cop (linuxloader) | Vue | Sirène | aucune | aucune | Départ et klaxon | aucune | - |
| Cruis'n Blast | Vue | Musique | aucune | aucune | Départ et turbo | aucune | - |
| Fast and Furious Super Bikes 2 | Vue | aucune | Musique | aucune | Départ | Vitesses | - |
| Fast and Furious, Super Bikes, SuperCars | Vue | Frein à main | aucune | aucune | Départ | Vitesses | - |
| Winter X Games SnoCross | Vue | Boules de neige | aucune | aucune | Départ et nitro | aucune | - |
| Chase H.Q. 2 | Nitro | Nitro du levier | aucune | aucune | Départ | Vitesses | - |
| Sega World Drivers Championship | Vue | aucune | Jaune → vert → bleu → rouge | Jaune → vert → bleu → rouge | Départ | Vitesses | - |
| Wasteland Racers 2071 | Vue | Touche spéciale 1 → touche spéciale 2 → touche spéciale 3 → touche spéciale 4 | aucune | aucune | Départ et turbo | Haut : vitesse ; bas : turbo | - |
| Frenzy Express | Choix à droite | aucune | aucune | aucune | Départ | aucune | - |
| Sega Rally (MAME) | Vue | Frein à main | aucune | aucune | Départ | Vitesses | - |
| GTI Club (MAME) | Boîte auto/manuelle | Frein à main | aucune | aucune | Départ et vue | Vitesses | - |
| Indy 500, Over Rev, Sega Touring Car (MAME) | Zoom avant | Zoom arrière | aucune | aucune | Départ | Vitesses | - |
| Hydra | Turbo | Gâchette gauche + gâchette droite | Pouce gauche | Pouce droit | aucune | Manche avant / arrière | - |
| Vapor TRX | Vue gauche | Vue droite | Gâchette gauche | Gâchette droite | Pouce gauche + pouce droit | Manche avant / arrière | - |
| Spy Hunter | Missiles | Huile | Fumée | Mitrailleuse | Départ et camion d’armes | Haut : vitesse ; bas : mitrailleuse | - |
| Spy Hunter 2 | Missiles | Huile | Fumée | Mitrailleuse | Départ et camion d’armes | Vitesses | - |
| Thrash Rally, Neo Drift Out | aucune | aucune | Bouton C | Bouton D | Départ | Vitesses | - |
| Road Riot 4WD | Tir gauche | Tir droit | aucune | aucune | Départ | aucune | - |
| Road Fighter | Bouton 1 | Bouton 2 | aucune | aucune | Départ | aucune | - |
| Rally Bike | Bouton 1 | Bouton 2 | aucune | aucune | Départ | aucune | - |
| Stadium Cross | Attaque | Cabrage | aucune | aucune | Départ | aucune | - |
| Chequered Flag | Bouton 2 | Vitesse | aucune | aucune | Départ | aucune | - |
| Motor Raid | Coup de pied | Coup de poing | aucune | aucune | Départ | aucune | - |
| Maximum Speed | Rapport haut | Rapport bas | aucune | aucune | Départ et vue | Haut : rapport haut ; bas : rapport bas | - |
| F-Zero AX | Vue 1 → vue 2 → vue 3 → vue 4 | Turbo | Palette gauche | Palette droite | Départ | Monter / descendre | - |
| Mario Kart Arcade GP 1 et 2 | Objet | Annuler | aucune | aucune | Départ | Haut : objet | - |
| The King of Route 66 | Vue | Klaxon | Essuie-glace | aucune | Départ | Vitesses | - |
| OutRunners | Musique du DJ | Musique précédente | Musique suivante | aucune | Départ | Vitesses | - |
| Cool Riders | Musique précédente | Musique suivante | aucune | aucune | Départ | Vitesses | - |
| Harley-Davidson & L.A. Riders | Vue | Frein arrière | Musique | aucune | Départ | Vitesses | - |
| Chase Bombers | Nitro | Bouton 5 | aucune | aucune | Départ | Haut : vitesse | - |
| Driver's Edge | Turbo | Ventilateur | Dépanneuse | Klaxon | Démarreur | Vitesses | - |
| Roads Edge, Xtreme Rally | Vue 1 | Vue 2 | Musique 1 → musique 2 → musique 3 → musique 4 | Musique 1 → musique 2 → musique 3 → musique 4 | Départ | Vitesses | - |
| Cruis'n Exotica | Vue précédente | Vue suivante | aucune | Radio | Départ | Vitesses | - |
| Sega Driving Simulator, Tokyo Bus Guide | Vue | Annonce → portes → klaxon | Clignotant gauche | Clignotant droit | Départ | Vitesses | - |
| ATV Track | Frein gauche | Frein droit | aucune | aucune | Départ | aucune | - |
| Daytona USA (Keisho et Supermodel) | Vue 1 | Vue 2 | Vue 3 | Vue 4 | Départ | Vitesses | - |
| Sega Rally (Keisho et Supermodel) | Vue | Frein à main | aucune | aucune | Départ | Vitesses | - |
| Sega Touring Car, Super GT 24h (Keisho et Supermodel) | Zoom avant | Zoom arrière | aucune | aucune | Départ | Vitesses | - |
| Sega Rally 2 (Keisho et Supermodel) | Vue | Frein à main | aucune | aucune | Départ | Vitesses | - |
| Sega Rally 3 | Vue | Frein à main | aucune | aucune | Départ | Vitesses | - |
| D1GP Arcade | Vue | Frein à main | aucune | aucune | Départ | Vitesses | - |
| Thrill Drive | aucune | Frein à main | aucune | aucune | Départ | Vitesses | - |
| Daytona Championship USA | Vue 1 | Vue 2 | Vue 3 | Vue 4 | Départ | Vitesses | - |

## Quatre boutons de vue, frein à main et levier en H

Profils : `ControlSets-4VB+HandBrake-H4`.

| Jeu | Vue 1 | Vue 2 | Vue 3 | Vue 4 | Frein à main | Start | Levier | Sans bouton |
|:--|:--|:--|:--|:--|:--|:--|:--|:--|
| Battle Gear 4 Tuned et Pro | Vue | aucune | aucune | aucune | Frein à main | Départ | Vitesses | - |
| Valve Limit R, NASCAR Racing, NASCAR Team Racing | Vue | Nitro | aucune | aucune | Frein à main | Départ | Vitesses | - |
| Need for Speed Underground | Vue | Nitro | aucune | aucune | Frein à main | Départ et remise en piste | Vitesses | - |
| DiRT Showdown | Vue | Turbo | aucune | aucune | aucune | Départ | aucune | - |
| R-Tuned | Vue | Turbo | aucune | aucune | aucune | Départ | Vitesses | - |
| Maximum Heat | Vue | Nitro | aucune | aucune | aucune | Départ | Vitesses | - |
| Dead Heat, Dead Heat Riders | Vue | Nitro | aucune | aucune | aucune | Départ | Vitesses | - |
| Wangan Midnight Maximum Tune 3 | Vue | Réponse aux défis | aucune | aucune | aucune | Départ | Vitesses | - |
| Wangan Midnight Maximum Tune 5 et 6 | Vue | Réponse aux défis | aucune | aucune | aucune | Départ | Vitesses | - |
| Cars | aucune | Saut | Retournement | aucune | aucune | Départ | aucune | - |
| Wacky Races | Vue | Objet | aucune | aucune | aucune | Départ | aucune | - |
| Batman | Vue | Tir | aucune | aucune | Frein à main | Départ | aucune | - |
| Sonic & SEGA All-Stars Racing | aucune | Objet | aucune | aucune | aucune | Départ | aucune | - |
| Mario Kart Arcade GP DX | aucune | Objet | Bouton Mario | aucune | aucune | Départ | Bas : objet | - |
| GTI Club Supermini Festa | aucune | Bouton d’action | aucune | aucune | aucune | Départ | Vitesses | - |
| Let's Go Safari | Vue | Parcours 3 → parcours 4 → parcours 2 → parcours 1 | Parcours 3 → parcours 4 → parcours 2 → parcours 1 | aucune | aucune | Feu d’artifice | Vitesses | - |
| Tokyo Cop (linuxloader) | Vue | Sirène | aucune | aucune | aucune | Départ et klaxon | aucune | - |
| Cruis'n Blast | Vue | Musique | aucune | aucune | aucune | Départ et turbo | aucune | - |
| Fast and Furious Super Bikes 2 | Vue | Musique | aucune | aucune | aucune | Départ | Vitesses | - |
| Fast and Furious, Super Bikes, SuperCars | Vue | aucune | aucune | aucune | Frein à main | Départ | Vitesses | - |
| Winter X Games SnoCross | Vue | Boules de neige | aucune | aucune | aucune | Départ et nitro | aucune | - |
| Chase H.Q. 2 | Nitro | Nitro du levier | aucune | aucune | aucune | Départ | Vitesses | - |
| Sega World Drivers Championship | Vue | aucune | Jaune → vert → bleu → rouge | Jaune → vert → bleu → rouge | aucune | Départ | Vitesses | - |
| Wasteland Racers 2071 | Vue | Touche spéciale 1 → touche spéciale 2 → touche spéciale 3 → touche spéciale 4 | aucune | aucune | aucune | Départ et turbo | Haut : vitesse ; bas : turbo | - |
| Frenzy Express | Choix à droite | aucune | aucune | aucune | aucune | Départ | aucune | - |
| Sega Rally (MAME) | Vue | aucune | aucune | aucune | Frein à main | Départ | Vitesses | - |
| GTI Club (MAME) | Boîte auto/manuelle | aucune | aucune | aucune | Frein à main | Départ et vue | Vitesses | - |
| Indy 500, Over Rev, Sega Touring Car (MAME) | Zoom avant | Zoom arrière | aucune | aucune | aucune | Départ | Vitesses | - |
| Hydra | Turbo | Gâchette gauche + gâchette droite | Pouce gauche | Pouce droit | aucune | aucune | Manche avant / arrière | - |
| Vapor TRX | Vue gauche | Vue droite | Gâchette gauche | Gâchette droite | aucune | Pouce gauche + pouce droit | Manche avant / arrière | - |
| Spy Hunter | Missiles | Huile | Fumée | Mitrailleuse | aucune | Départ et camion d’armes | Haut : vitesse ; bas : mitrailleuse | - |
| Spy Hunter 2 | Missiles | Huile | Fumée | Mitrailleuse | aucune | Départ et camion d’armes | Vitesses | - |
| Thrash Rally, Neo Drift Out | aucune | aucune | Bouton C | Bouton D | aucune | Départ | Vitesses | - |
| Road Riot 4WD | Tir gauche | Tir droit | aucune | aucune | aucune | Départ | aucune | - |
| Road Fighter | Bouton 1 | Bouton 2 | aucune | aucune | aucune | Départ | aucune | - |
| Rally Bike | Bouton 1 | Bouton 2 | aucune | aucune | aucune | Départ | aucune | - |
| Stadium Cross | Attaque | Cabrage | aucune | aucune | aucune | Départ | aucune | - |
| Chequered Flag | Bouton 2 | Vitesse | aucune | aucune | aucune | Départ | aucune | - |
| Motor Raid | Coup de pied | Coup de poing | aucune | aucune | aucune | Départ | aucune | - |
| Maximum Speed | Rapport haut | Rapport bas | aucune | aucune | aucune | Départ et vue | Haut : rapport haut ; bas : rapport bas | - |
| F-Zero AX | Vue 1 → vue 2 → vue 3 → vue 4 | Turbo | Palette gauche | Palette droite | aucune | Départ | Monter / descendre | - |
| Mario Kart Arcade GP 1 et 2 | Objet | Annuler | aucune | aucune | aucune | Départ | Haut : objet | - |
| The King of Route 66 | Vue | Klaxon | Essuie-glace | aucune | aucune | Départ | Vitesses | - |
| OutRunners | Musique du DJ | Musique précédente | Musique suivante | aucune | aucune | Départ | Vitesses | - |
| Cool Riders | Musique précédente | Musique suivante | aucune | aucune | aucune | Départ | Vitesses | - |
| Harley-Davidson & L.A. Riders | Vue | Musique | aucune | aucune | Frein arrière | Départ | Vitesses | - |
| Chase Bombers | Nitro | Bouton 5 | aucune | aucune | aucune | Départ | Haut : vitesse | - |
| Driver's Edge | Turbo | Ventilateur | Dépanneuse | Klaxon | aucune | Démarreur | Vitesses | - |
| Roads Edge, Xtreme Rally | Vue 1 | Vue 2 | Musique 1 → musique 2 → musique 3 → musique 4 | Musique 1 → musique 2 → musique 3 → musique 4 | aucune | Départ | Vitesses | - |
| Cruis'n Exotica | Vue précédente | Vue suivante | aucune | Radio | aucune | Départ | Vitesses | - |
| Sega Driving Simulator, Tokyo Bus Guide | Vue | Annonce → portes → klaxon | Clignotant gauche | Clignotant droit | aucune | Départ | Vitesses | - |
| ATV Track | Frein gauche | Frein droit | aucune | aucune | aucune | Départ | aucune | - |
| Daytona USA (Keisho et Supermodel) | Vue 1 | Vue 2 | Vue 3 | Vue 4 | aucune | Départ | Vitesses | - |
| Sega Rally (Keisho et Supermodel) | Vue | aucune | aucune | aucune | Frein à main | Départ | Vitesses | - |
| Sega Touring Car, Super GT 24h (Keisho et Supermodel) | Zoom avant | Zoom arrière | aucune | aucune | aucune | Départ | Vitesses | - |
| Sega Rally 2 (Keisho et Supermodel) | Vue | aucune | aucune | aucune | Frein à main | Départ | Vitesses | - |
| Sega Rally 3 | Vue | aucune | aucune | aucune | Frein à main | Départ | Vitesses | - |
| D1GP Arcade | Vue | aucune | aucune | aucune | Frein à main | Départ | Vitesses | - |
| Thrill Drive | aucune | aucune | aucune | aucune | Frein à main | Départ | Vitesses | - |
| Daytona Championship USA | Vue 1 | Vue 2 | Vue 3 | Vue 4 | aucune | Départ | Vitesses | - |
