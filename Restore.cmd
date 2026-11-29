@echo off
chcp 65001 >nul
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Restore.ps1" %*
if errorlevel 1 (echo Failed. See the error above.) else (echo Completed.)
pause
