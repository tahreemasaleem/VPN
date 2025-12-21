@echo off
cd /d "%~dp0"
title VPN Client Setup

echo ==========================================
echo      VPN CLIENT ENVIRONMENT SETUP
echo ==========================================
echo.
echo This script will create a new Python environment
echo and install necessary libraries.
echo.

REM Check for Python
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Python is NOT installed!
    echo Please install Python from https://www.python.org/downloads/
    echo Make sure to check "Add Python to PATH" during installation.
    pause
    exit /b
)

echo [1/3] Creating virtual environment (venv)...
if exist "venv" (
    echo       Found existing venv, recreating...
    rmdir /s /q venv
)
python -m venv venv

echo [2/3] Upgrading pip...
venv\Scripts\python -m pip install --upgrade pip

echo [3/3] Installing dependencies (scapy, pycryptodome)...
venv\Scripts\pip install scapy pycryptodome

echo.
echo ==========================================
echo           SETUP COMPLETE!
echo ==========================================
echo.
echo You can now use RUN_CLIENT_ADMIN.bat safely.
pause
