@echo off
cd /d "%~dp0"
title VPN Client Launcher

REM Auto-detect Python
set PYTHON_EXE=
if exist "venv\bin\python.exe" set PYTHON_EXE=venv\bin\python.exe
if not defined PYTHON_EXE if exist "venv\Scripts\python.exe" set PYTHON_EXE=venv\Scripts\python.exe
if not defined PYTHON_EXE set PYTHON_EXE=python

echo Launching VPN Client...
echo ---------------------------------------------------
powershell -Command "Start-Process cmd -Verb RunAs -ArgumentList '/k', '%PYTHON_EXE%', 'backend/vpn_client.py'"
