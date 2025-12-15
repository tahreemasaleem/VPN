@echo off
cd /d "%~dp0"
echo Setting Network to PRIVATE...
powershell -Command "Start-Process powershell -Verb RunAs -ArgumentList '-ExecutionPolicy Bypass -File \"%~dp0set_private.ps1\"'"
pause
