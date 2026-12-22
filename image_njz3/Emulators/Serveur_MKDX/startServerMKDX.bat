cd /d "%~dp0"
start serveurmariokart.exe /B /MIN
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0SendKeysCab.ps1" 1
