# Set Network Profile to Private
# Run via SET_PRIVATE.bat

$Profile = Get-NetConnectionProfile | Where-Object { $_.NetworkCategory -eq "Public" }

if ($Profile) {
    Write-Host "Found Public Network: $($Profile.Name)" -ForegroundColor Yellow
    Write-Host "Switching to PRIVATE..."
    
    $Profile | Set-NetConnectionProfile -NetworkCategory Private
    
    Write-Host "✅ Network is now Private." -ForegroundColor Green
}
else {
    Write-Host "✅ Network is already Private (or Domain)." -ForegroundColor Green
}

Write-Host "Press Enter to close..."
Read-Host
