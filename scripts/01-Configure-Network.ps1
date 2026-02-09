#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Step 1: Configure Network Settings for Domain Controller

.DESCRIPTION
    This script configures the network settings required before 
    installing Active Directory Domain Services.
    
.NOTES
    Run this script AFTER deploying the Azure VM and connecting via RDP.
    Run as Administrator.
#>

Write-Host "============================================" -ForegroundColor Cyan
Write-Host "  STEP 1: NETWORK CONFIGURATION" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan

# Rename computer (optional but recommended)
Write-Host "`n[1/3] Checking computer name..." -ForegroundColor Yellow
$currentName = $env:COMPUTERNAME
if ($currentName -ne "DC01") {
    Write-Host "Current name: $currentName" -ForegroundColor Gray
    Write-Host "Renaming computer to DC01..." -ForegroundColor Green
    Rename-Computer -NewName "DC01" -Force
    Write-Host "Computer will restart. Run remaining scripts after restart." -ForegroundColor Yellow
    Write-Host "`nPress Enter to restart now, or Ctrl+C to cancel..."
    Read-Host
    Restart-Computer -Force
} else {
    Write-Host "Computer name is already DC01. Continuing..." -ForegroundColor Green
}

# Display current network configuration
Write-Host "`n[2/3] Current Network Configuration:" -ForegroundColor Yellow
Get-NetIPConfiguration | Format-List InterfaceAlias, IPv4Address, DNSServer

# Configure DNS to point to itself
Write-Host "`n[3/3] Configuring DNS settings..." -ForegroundColor Yellow
$adapter = Get-NetAdapter | Where-Object { $_.Status -eq "Up" } | Select-Object -First 1
$adapterAlias = $adapter.Name

Write-Host "Found adapter: $adapterAlias" -ForegroundColor Gray

# Set DNS to point to itself (172.16.0.4) and Google DNS as backup
Set-DnsClientServerAddress -InterfaceAlias $adapterAlias -ServerAddresses "172.16.0.4","8.8.8.8"

Write-Host "`n✅ DNS Configuration Complete!" -ForegroundColor Green
Write-Host "`nVerifying settings:" -ForegroundColor Yellow
Get-DnsClientServerAddress -InterfaceAlias $adapterAlias | Format-Table InterfaceAlias, ServerAddresses

Write-Host "`n============================================" -ForegroundColor Cyan
Write-Host "  NETWORK CONFIGURATION COMPLETE" -ForegroundColor Cyan
Write-Host "  Next: Run 02-Install-ADDS.ps1" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
