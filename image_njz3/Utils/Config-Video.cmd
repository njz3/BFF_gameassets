@echo off
:: Sets the screen of this cabinet: a menu, or -Screen CRT31_640x480p. See Config-Video.ps1.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Config-Video.ps1" %*
