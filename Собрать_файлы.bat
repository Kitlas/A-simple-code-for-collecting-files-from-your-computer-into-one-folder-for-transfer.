@echo off
setlocal
cd /d "%~dp0"
title File Backup
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0collect_files.ps1"
endlocal
