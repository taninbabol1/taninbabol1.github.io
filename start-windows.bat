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

echo.
echo [!] Neither Node.js (v22+) nor Python 3 was found.
echo     Install Python 3 from https://www.python.org/downloads/
echo     (Check "Add Python to PATH" during installation)
echo     or Node.js LTS from https://nodejs.org/
echo.

:end
pause
