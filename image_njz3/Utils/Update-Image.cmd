@echo off
:: Updates the image of this cabinet, or undoes the last update. See Update-Image.ps1.
:: The command and the exit stay on one line: the update may replace this file while it runs.
:: "call" reads the exit code of PowerShell once it has ended, not when the line is read.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Update-Image.ps1" %* & call exit /b %%errorlevel%%
