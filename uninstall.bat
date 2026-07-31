@echo off
title Scrap Mechanic - Turkish Language Pack (Uninstall)

where powershell >nul 2>&1
if errorlevel 1 (
    echo.
    echo   PowerShell was not found on this system.
    echo   Restore the original files through Steam instead:
    echo   right-click the game - Properties - Installed Files -
    echo   Verify integrity of game files.
    echo.
    pause
    exit /b 1
)

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\uninstall.ps1"
exit /b %errorlevel%
