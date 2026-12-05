@echo off
title Technika 6.0 - One-Click Database Sync
color 0A
echo ==============================================================================
echo           TECHNIKA 6.0 - ONE-SHOT SYNCHRONIZER (MongoDB -^> Supabase)
echo ==============================================================================
echo.
echo Starting one-time synchronization...
echo.

cd /d "%~dp0"

where node >nul 2>nul
if %errorlevel% neq 0 (
    color 0C
    echo [ERROR] Node.js is not installed or not found in system PATH!
    echo Please install Node.js from https://nodejs.org
    echo.
    pause
    exit /b 1
)

node index.js --run-once

echo.
echo ==============================================================================
if %errorlevel% equ 0 (
    echo [SUCCESS] Synchronization completed successfully!
) else (
    color 0C
    echo [WARNING] Synchronization encountered an issue. Check the logs above.
)
echo ==============================================================================
echo.
pause

