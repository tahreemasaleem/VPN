@echo off
cd /d "%~dp0"
echo ===================================================
echo  VPN CONNECTION DIAGNOSTIC TOOL v2
echo ===================================================
echo.
echo 1. Checking IP Configuration...
ipconfig | findstr "IPv4"
echo.
echo 2. Checking UDP Port 51820 Listener...
netstat -an | findstr "51820"
echo.
echo 3. Checking Firewall Rules...
powershell -Command "Get-NetFirewallRule -DisplayName 'VPN Server' -ErrorAction SilentlyContinue | Format-Table DisplayName, Enabled, Profile, Direction, Action"
echo.
echo 4. Checking Network Profile (Private/Public)...
powershell -Command "Get-NetConnectionProfile"
echo.
echo ===================================================
echo DIAGNOSIS STEPS:
echo 1. Is IPv4 Address SAME as in Client's launch_vpn.py?
echo 2. Is UDP 0.0.0.0:51820 showing in section 2?
echo 3. Is Firewall Rule 'Enabled' and Profile 'Any'?
echo 4. Is your Network Profile 'Public'? (Public blocks more!)
echo.
if "%1"=="" pause
