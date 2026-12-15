:: Change la place de cette borne dans un link, et le nombre de bornes du link.
::
:: Par un double-clic : dit la cabine et le link en place, demande le numero
:: de cette borne (1 a 16, ou 0 pour une borne seule) et le nombre de bornes
:: du link (2, 4, 6... 16), montre ce qui serait fait, puis le fait apres
:: confirmation.
:: En ligne de commande :
::   SetCabinet.bat <cabine> [nombre de bornes]
::   SetCabinet.bat 2          cette borne devient la cabine 2 (link en place)
::   SetCabinet.bat 3 4        cabine 3 d un link a 4 bornes
::   SetCabinet.bat _link_cab1 2
::   SetCabinet.bat 0          borne seule : elle prend la cabine 1, qui joue
::                             aussi en solo (_single n est pas une identite)
::
:: Tout passe par Utils\config\Build-Config.ps1 -cabinet / -linksize (voir
:: son aide : Build-Config.ps1 sans argument). Les modeles link de la cabine
:: sont reposes : les meilleurs temps en link de l ancienne place sont perdus.
:: Le solo n est pas touche. Toutes les bornes d un link doivent avoir le meme
:: nombre de bornes. Le reseau Windows (adresse 192.168.1.(3+N)) se regle a
:: part : SetWindowsNetwork_RunAsAdmin.bat.
@ECHO OFF
SETLOCAL
CD /d "%~dp0"
set "BUILD=%~dp0config\Build-Config.ps1"
set "CAB=%~1"
set "TAILLE=%~2"
set "INTERACTIF="
if "%CAB%"=="" set "INTERACTIF=1"

if defined INTERACTIF (
    echo ============================================
    echo  Place de cette borne dans le link
    echo ============================================
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%BUILD%" -status | findstr /B /C:"cabine en place" /C:"link en place"
    echo.
    set /p CAB="Numero de cette borne (1 a 16, 0 = borne seule) : "
)
if defined INTERACTIF if not "%CAB%"=="0" (
    set /p TAILLE="Nombre de bornes du link (2, 4, 6 ... 16, Entree = celui en place) : "
)
if "%CAB%"=="" goto :aide

:: 3 -> _link_cab3, 0 -> _link_cab1 (borne seule) ; un nom complet est garde
:: tel quel
set "ID=%CAB%"
echo %CAB%| findstr /R "^[0-9][0-9]*$" >nul && set "ID=_link_cab%CAB%"
if "%CAB%"=="0" set "ID=_link_cab1"
if "%CAB%"=="0" echo Borne seule : cabine 1. Le solo ou le link se choisit dans AttractPlus.

set "ARGS=-cabinet %ID%"
if not "%TAILLE%"=="" set "ARGS=%ARGS% -linksize %TAILLE%"

echo.
echo --- Ce qui serait fait : Build-Config %ARGS%
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%BUILD%" %ARGS% -whatif
if errorlevel 1 (
    echo *** Refuse par Build-Config : rien n a ete change ***
    goto :fin
)
if defined INTERACTIF (
    echo.
    set /p OK="Appliquer ? (O/N) : "
)
if defined INTERACTIF if /I not "%OK%"=="O" (
    echo Abandon : rien n a ete change.
    goto :fin
)

echo.
echo --- Build-Config %ARGS%
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%BUILD%" %ARGS%
if errorlevel 1 (
    echo *** Build-Config a echoue : configuration incomplete ***
) else (
    echo.
    echo Fait. Penser a SetWindowsNetwork_RunAsAdmin.bat si l adresse de la borne doit changer.
)
goto :fin

:aide
echo Usage : %~nx0 ^<cabine^> [nombre de bornes]
echo   cabine : 1 a 16 (ou _link_cab1 a _link_cab16), 0 pour une borne seule (cabine 1)
echo   nombre de bornes : 2, 4, 6 ... 16 (omis : celui en place)

:fin
:: Lance par un double-clic : garder la fenetre ouverte
echo %CMDCMDLINE% | find /i "%~nx0" >nul && pause
ENDLOCAL
exit /b
