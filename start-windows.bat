@echo off
setlocal
cd /d "%~dp0"
title PS4 Exploit Host (TANIN)

where node >nul 2>nul
if %errorlevel%==0 (
    node -e "process.exit(Number(process.versions.node.split('.')[0]) >= 22 ? 0 : 1)" >nul 2>nul
    if %errorlevel%==0 (
        node server.ts
        goto :end
    )
)

where py >nul 2>nul
if %errorlevel%==0 (
    py -3 server.py
    goto :end
)

where python >nul 2>nul
if %errorlevel%==0 (
    python server.py
    goto :end
)

where powershell >nul 2>nul
if %errorlevel%==0 (
    powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\server.ps1"
    goto :end
)

echo.
echo [!] Could not start local server (Node.js, Python 3, or PowerShell not found).
echo.

:end
pause
