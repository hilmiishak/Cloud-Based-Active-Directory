#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Step 2: Install Active Directory Domain Services Role

.DESCRIPTION
    This script installs the AD DS role and management tools.
    Run after network configuration is complete.
    
.NOTES
    Run as Administrator.
#>

Write-Host "============================================" -ForegroundColor Cyan
Write-Host "  STEP 2: INSTALL AD DS ROLE" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan

# Check if AD DS is already installed
Write-Host "`n[1/2] Checking if AD DS is already installed..." -ForegroundColor Yellow
$addsFeature = Get-WindowsFeature -Name AD-Domain-Services

if ($addsFeature.Installed) {
    Write-Host "AD DS is already installed." -ForegroundColor Green
} else {
    Write-Host "Installing AD DS role and management tools..." -ForegroundColor Yellow
    Write-Host "This may take several minutes..." -ForegroundColor Gray
    
    Install-WindowsFeature -Name AD-Domain-Services -IncludeManagementTools -Verbose
    
    Write-Host "`n✅ AD DS Role Installed Successfully!" -ForegroundColor Green
}

# Verify installation
Write-Host "`n[2/2] Verifying installation..." -ForegroundColor Yellow
Get-WindowsFeature AD-Domain-Services, RSAT-AD-Tools, RSAT-ADDS | 
    Format-Table Name, DisplayName, InstallState

Write-Host "`n============================================" -ForegroundColor Cyan
Write-Host "  AD DS INSTALLATION COMPLETE" -ForegroundColor Cyan
Write-Host "  Next: Run 03-Promote-DC.ps1" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
