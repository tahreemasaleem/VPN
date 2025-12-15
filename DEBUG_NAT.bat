@echo off
cd /d "%~dp0"
echo Requesting Admin to Debug NAT...
powershell -Command "Start-Process powershell -Verb RunAs -ArgumentList '-ExecutionPolicy Bypass -File \"%~dp0setup_nat_verbose.ps1\"'"
