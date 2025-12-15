# PowerShell script to allow VPN traffic
# Run via ALLOW_VPN_TRAFFIC.bat

Write-Host "Configuring Firewall for VPN Subnet (10.0.0.0/24)..." -ForegroundColor Cyan

# Remove old rules to be clean
Remove-NetFirewallRule -DisplayName "VPN Internal Traffic" -ErrorAction SilentlyContinue
Remove-NetFirewallRule -DisplayName "VPN Internal Traffic Out" -ErrorAction SilentlyContinue

# Add Inbound Rule (Allow traffic FROM VPN clients)
New-NetFirewallRule -DisplayName "VPN Internal Traffic" -Direction Inbound -RemoteAddress 10.0.0.0/24 -Action Allow
Write-Host " - Inbound Rule Added."

# Add Outbound Rule (Allow traffic TO VPN clients)
New-NetFirewallRule -DisplayName "VPN Internal Traffic Out" -Direction Outbound -RemoteAddress 10.0.0.0/24 -Action Allow
Write-Host " - Outbound Rule Added."

Write-Host ""
Write-Host "✅ SUCCESS! Firewall is now open for VPN." -ForegroundColor Green
Write-Host "Press Enter to close..."
Read-Host
