@echo off
cd /d "%~dp0"
echo ===================================================
echo  ALLOWING VPN TRAFFIC THROUGH FIREWALL
echo ===================================================
echo.
echo Requesting Admin Privileges...

powershell -Command "Start-Process powershell -Verb RunAs -ArgumentList '-ExecutionPolicy Bypass -File \"%~dp0allow_traffic.ps1\"'"

echo.
echo Script launched in new window.
echo 1. Wait for the Green Success message in the blue window.
echo 2. Then RESTART your VPN Server!
echo.
pause
