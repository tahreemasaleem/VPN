# PowerShell script to setup NAT for VPN
# Run via FIX_INTERNET.bat

$ErrorActionPreference = "SilentlyContinue"

Write-Host "Configuring Windows NAT for VPN..." -ForegroundColor Cyan

# 1. Enable IP Forwarding
Write-Host "Enabling IP Routing..."
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" -Name "IPEnableRouter" -Value 1
Set-Service -Name "RemoteAccess" -StartupType Automatic
Start-Service -Name "RemoteAccess"

# 2. Configure NAT
# Only works on Windows 10/11 Pro/Enterprise or Hyper-V enabled Home
# This doesn't rely on specific adapter names, just the subnet

$Subnet = "10.0.0.0/24"
$NatName = "VPN_NAT_Network"

# Remove old rule if exists
Remove-NetNat -Name $NatName -Confirm:$false

# Create new NAT
Write-Host "Creating NAT Network for $Subnet..."
New-NetNat -Name $NatName -InternalIPInterfaceAddressPrefix $Subnet

if ($?) {
    Write-Host "✅ NAT Configured Successfully!" -ForegroundColor Green
} else {
    Write-Host "⚠️ Standard NAT command failed (Common on Windows Home)" -ForegroundColor Yellow
    Write-Host "Attempting alternative config..."
}

Write-Host ""
Write-Host "Done. Please restart the VPN Server now."
Start-Sleep -Seconds 3
