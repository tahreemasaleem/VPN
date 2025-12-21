@echo off
cd /d "%~dp0"
echo Cleaning up VPN project...

mkdir _OLD_VPN_BACKUP

REM Move old Python files
move backend\server.py _OLD_VPN_BACKUP\ >nul 2>&1
move backend\proxy.py _OLD_VPN_BACKUP\ >nul 2>&1
move backend\tunnel.py _OLD_VPN_BACKUP\ >nul 2>&1
move backend\database.py _OLD_VPN_BACKUP\ >nul 2>&1
move backend\networking.py _OLD_VPN_BACKUP\ >nul 2>&1

REM Move old Launchers
move launch_vpn.py _OLD_VPN_BACKUP\ >nul 2>&1
move START_VPN_ADMIN.bat _OLD_VPN_BACKUP\ >nul 2>&1
move START_SERVER.bat _OLD_VPN_BACKUP\ >nul 2>&1
move run_server.py _OLD_VPN_BACKUP\ >nul 2>&1
move test_vpn.py _OLD_VPN_BACKUP\ >nul 2>&1

REM Move GUI/Web stuff
move frontend _OLD_VPN_BACKUP\frontend >nul 2>&1
move myvpn _OLD_VPN_BACKUP\myvpn >nul 2>&1
move docs _OLD_VPN_BACKUP\docs >nul 2>&1

REM Move old DB/Config
move vpn_data.db _OLD_VPN_BACKUP\ >nul 2>&1
move debug_db.py _OLD_VPN_BACKUP\ >nul 2>&1
move PROJECT_STATUS.md _OLD_VPN_BACKUP\ >nul 2>&1

REM Move old helpers
move DIAGNOSE.bat _OLD_VPN_BACKUP\ >nul 2>&1
move FIX_INTERNET.bat _OLD_VPN_BACKUP\ >nul 2>&1
move ALLOW_VPN_TRAFFIC.bat _OLD_VPN_BACKUP\ >nul 2>&1
move set_private.ps1 _OLD_VPN_BACKUP\ >nul 2>&1
move SET_PRIVATE.bat _OLD_VPN_BACKUP\ >nul 2>&1

echo.
echo ==============================================
echo Cleanup Complete!
echo All old files moved to: _OLD_VPN_BACKUP
echo.
echo You can delete that folder if you are sure.
echo ==============================================
pause
