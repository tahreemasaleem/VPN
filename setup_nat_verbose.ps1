# Verbose NAT Setup
# Run via DEBUG_NAT.bat

Write-Host "Checking Windows NAT Capabilities..." -ForegroundColor Cyan

# 1. Enable Routing
Write-Host "1. Enabling IPRouting..."
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" -Name "IPEnableRouter" -Value 1
Set-Service -Name "RemoteAccess" -StartupType Automatic
Start-Service -Name "RemoteAccess"

# 2. Check Existing NAT
Write-Host "2. Current NAT Rules:"
Get-NetNat | Select-Object Name, InternalIPInterfaceAddressPrefix

# 3. Clean Old
$NatName = "VPN_NAT_Network"
Remove-NetNat -Name $NatName -Confirm:$false -ErrorAction SilentlyContinue

# 4. Create New (With ERROR DISPLAY)
Write-Host "3. Creating NAT for 10.0.0.0/24..."
try {
    New-NetNat -Name $NatName -InternalIPInterfaceAddressPrefix "10.0.0.0/24" -ErrorAction Stop
    Write-Host "✅ SUCCESS! NAT Created." -ForegroundColor Green
}
catch {
    Write-Host "❌ FAILED TO CREATE NAT!" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Yellow
    Write-Host ""
    Write-Host "DIAGNOSIS:"
    Write-Host "If the error says 'not supported', you have Windows Home Edition."
    Write-Host "In that case, we MUST use the 'Sharing Tab' method."
}

Write-Host ""
Write-Host "Press Enter to close..."
Read-Host
