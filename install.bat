@echo off
title Scrap Mechanic - Turkish Language Pack

where powershell >nul 2>&1
if errorlevel 1 (
    echo.
    echo   PowerShell was not found on this system.
    echo   It ships with Windows 7 and newer. If you are on an older
    echo   version, copy the contents of the "files" folder manually.
    echo   See README.md for the exact paths.
    echo.
    pause
    exit /b 1
)

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\install.ps1"
exit /b %errorlevel%
