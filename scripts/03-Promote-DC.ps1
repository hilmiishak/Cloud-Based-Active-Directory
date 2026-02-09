#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Step 3: Promote Server to Domain Controller

.DESCRIPTION
    This script creates a new Active Directory forest and promotes
    the server to a Domain Controller for corp.local.
    
.NOTES
    Run as Administrator.
    The server will restart automatically after promotion.
    SAVE THE DSRM PASSWORD - you'll need it for recovery scenarios.
#>

Write-Host "============================================" -ForegroundColor Cyan
Write-Host "  STEP 3: PROMOTE TO DOMAIN CONTROLLER" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan

# Check if already a DC
Write-Host "`n[1/3] Checking current status..." -ForegroundColor Yellow
try {
    $domain = Get-ADDomain -ErrorAction Stop
    Write-Host "This server is already a Domain Controller for: $($domain.DNSRoot)" -ForegroundColor Green
    Write-Host "Skipping promotion. Run 04-Create-Structure.ps1 next." -ForegroundColor Yellow
    exit
} catch {
    Write-Host "Server is not yet a Domain Controller. Proceeding with promotion..." -ForegroundColor Gray
}

# Import the ADDSDeployment module
Write-Host "`n[2/3] Importing ADDSDeployment module..." -ForegroundColor Yellow
Import-Module ADDSDeployment

# Prompt for DSRM password
Write-Host "`n[3/3] Configure DSRM Password" -ForegroundColor Yellow
Write-Host "============================================" -ForegroundColor Yellow
Write-Host "The Directory Services Restore Mode (DSRM) password is used for" -ForegroundColor Gray
Write-Host "recovering Active Directory in case of failure." -ForegroundColor Gray
Write-Host "IMPORTANT: Save this password securely!" -ForegroundColor Red
Write-Host "============================================" -ForegroundColor Yellow

$dsrmPassword = Read-Host -AsSecureString -Prompt "Enter DSRM Password (min 8 chars, complex)"

Write-Host "`nDomain Configuration:" -ForegroundColor Yellow
Write-Host "  Domain Name: corp.local" -ForegroundColor Gray
Write-Host "  NetBIOS Name: CORP" -ForegroundColor Gray
Write-Host "  Forest Level: Windows Server 2016" -ForegroundColor Gray
Write-Host "  Domain Level: Windows Server 2016" -ForegroundColor Gray
Write-Host "  DNS Server: Yes" -ForegroundColor Gray
Write-Host "  Global Catalog: Yes" -ForegroundColor Gray

Write-Host "`n⚠️  The server will RESTART automatically after promotion!" -ForegroundColor Yellow
$confirm = Read-Host "Type 'YES' to proceed with DC promotion"

if ($confirm -ne "YES") {
    Write-Host "Promotion cancelled." -ForegroundColor Red
    exit
}

Write-Host "`nStarting domain controller promotion..." -ForegroundColor Yellow
Write-Host "This process takes 10-15 minutes. Please wait..." -ForegroundColor Gray

# Promote to Domain Controller
Install-ADDSForest `
    -DomainName "corp.local" `
    -DomainNetbiosName "CORP" `
    -ForestMode "WinThreshold" `
    -DomainMode "WinThreshold" `
    -InstallDns:$true `
    -CreateDnsDelegation:$false `
    -DatabasePath "C:\Windows\NTDS" `
    -LogPath "C:\Windows\NTDS" `
    -SysvolPath "C:\Windows\SYSVOL" `
    -SafeModeAdministratorPassword $dsrmPassword `
    -NoRebootOnCompletion:$false `
    -Force:$true

# This line won't execute because the server restarts
Write-Host "`n✅ Promotion Complete! Server restarting..." -ForegroundColor Green
