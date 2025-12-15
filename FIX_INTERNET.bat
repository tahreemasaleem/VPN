@echo off
cd /d "%~dp0"
echo ===================================================
echo  FIXING VPN INTERNET SHARING
echo ===================================================
echo.
echo Requesting Admin privileges...

powershell -Command "Start-Process powershell -Verb RunAs -ArgumentList '-ExecutionPolicy Bypass -File \"%~dp0setup_nat.ps1\"'"

echo.
echo Script launched in new window.
echo Once that closes, RESTART your VPN Server!
echo.
pause
