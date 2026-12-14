@ECHO OFF
CONSOLESTATE /Min

:: Ferme BFF normalement, pour qu il arrete la carte et enregistre ses reglages
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Close-BFF.ps1"
CALL killAttractModePlus.bat
shutdown /s /t 1
