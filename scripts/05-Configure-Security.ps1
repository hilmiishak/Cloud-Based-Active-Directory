#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Step 5: Configure Security Policies

.DESCRIPTION
    This script configures password policy, account lockout policy,
    creates file shares with RBAC, and sets up a custom GPO.
    
.NOTES
    Run as Administrator on the Domain Controller.
#>

Write-Host "============================================" -ForegroundColor Cyan
Write-Host "  STEP 5: CONFIGURE SECURITY POLICIES" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan

# ============================================
# CONFIGURE PASSWORD POLICY
# ============================================
Write-Host "`n[1/4] Configuring Password Policy..." -ForegroundColor Yellow

Write-Host "  Current Password Policy:" -ForegroundColor Gray
Get-ADDefaultDomainPasswordPolicy | Format-List ComplexityEnabled, MinPasswordLength, PasswordHistoryCount, MaxPasswordAge

Write-Host "  Applying enterprise password policy..." -ForegroundColor Yellow

Set-ADDefaultDomainPasswordPolicy -Identity "corp.local" `
    -ComplexityEnabled $true `
    -MinPasswordLength 14 `
    -PasswordHistoryCount 24 `
    -MaxPasswordAge "90.00:00:00" `
    -MinPasswordAge "1.00:00:00" `
    -LockoutThreshold 5 `
    -LockoutDuration "00:30:00" `
    -LockoutObservationWindow "00:30:00" `
    -ReversibleEncryptionEnabled $false

Write-Host "  ✅ Password Policy Updated!" -ForegroundColor Green

Write-Host "`n  New Password Policy Settings:" -ForegroundColor Yellow
$policy = Get-ADDefaultDomainPasswordPolicy
Write-Host "  ├── Complexity Required: $($policy.ComplexityEnabled)" -ForegroundColor Gray
Write-Host "  ├── Minimum Length: $($policy.MinPasswordLength) characters" -ForegroundColor Gray
Write-Host "  ├── Password History: $($policy.PasswordHistoryCount) passwords" -ForegroundColor Gray
Write-Host "  ├── Max Password Age: $($policy.MaxPasswordAge.Days) days" -ForegroundColor Gray
Write-Host "  ├── Lockout Threshold: $($policy.LockoutThreshold) attempts" -ForegroundColor Gray
Write-Host "  └── Lockout Duration: $($policy.LockoutDuration.TotalMinutes) minutes" -ForegroundColor Gray

# ============================================
# CREATE FILE SHARES WITH RBAC
# ============================================
Write-Host "`n[2/4] Creating File Shares with RBAC..." -ForegroundColor Yellow

# Create folder structure
$folders = @("C:\Shares", "C:\Shares\IT", "C:\Shares\HR", "C:\Shares\Finance", "C:\Shares\Public")
foreach ($folder in $folders) {
    if (!(Test-Path $folder)) {
        New-Item -Path $folder -ItemType Directory -Force | Out-Null
        Write-Host "  ✅ Created folder: $folder" -ForegroundColor Green
    } else {
        Write-Host "  ⏭️  Folder exists: $folder" -ForegroundColor Gray
    }
}

# Create and configure shares
$shares = @(
    @{Name="IT$"; Path="C:\Shares\IT"; FullAccess="CORP\DL_ITShare_FullControl"; ReadAccess="CORP\DL_ITShare_ReadOnly"},
    @{Name="HR$"; Path="C:\Shares\HR"; FullAccess="CORP\DL_HRShare_FullControl"; ReadAccess="CORP\DL_HRShare_ReadOnly"},
    @{Name="Finance$"; Path="C:\Shares\Finance"; FullAccess="CORP\DL_FinanceShare_FullControl"; ReadAccess=$null},
    @{Name="Public"; Path="C:\Shares\Public"; FullAccess=$null; ReadAccess="CORP\DL_PublicShare_ReadOnly"}
)

foreach ($share in $shares) {
    try {
        # Remove existing share if exists
        Remove-SmbShare -Name $share.Name -Force -ErrorAction SilentlyContinue
        
        # Create new share with appropriate permissions
        if ($share.FullAccess -and $share.ReadAccess) {
            New-SmbShare -Name $share.Name -Path $share.Path -FullAccess $share.FullAccess -ReadAccess $share.ReadAccess -ErrorAction Stop | Out-Null
        } elseif ($share.FullAccess) {
            New-SmbShare -Name $share.Name -Path $share.Path -FullAccess $share.FullAccess -ErrorAction Stop | Out-Null
        } elseif ($share.ReadAccess) {
            New-SmbShare -Name $share.Name -Path $share.Path -ReadAccess $share.ReadAccess -ErrorAction Stop | Out-Null
        }
        Write-Host "  ✅ Created share: \\DC01\$($share.Name)" -ForegroundColor Green
    } catch {
        Write-Host "  ⚠️  Warning for share $($share.Name): $_" -ForegroundColor Yellow
    }
}

Write-Host "`n  Share Permissions Summary:" -ForegroundColor Yellow
Get-SmbShare | Where-Object { $_.Path -like "C:\Shares*" } | ForEach-Object {
    Write-Host "  \\DC01\$($_.Name)" -ForegroundColor Cyan
    Get-SmbShareAccess -Name $_.Name | ForEach-Object {
        Write-Host "    ├── $($_.AccountName): $($_.AccessRight)" -ForegroundColor Gray
    }
}

# ============================================
# CREATE CUSTOM GPO
# ============================================
Write-Host "`n[3/4] Creating Custom Security GPO..." -ForegroundColor Yellow

$gpoName = "Enhanced Security Policy"

try {
    # Check if GPO exists
    $existingGPO = Get-GPO -Name $gpoName -ErrorAction SilentlyContinue
    
    if ($existingGPO) {
        Write-Host "  ⏭️  GPO already exists: $gpoName" -ForegroundColor Gray
    } else {
        # Create new GPO
        $gpo = New-GPO -Name $gpoName -Comment "Enhanced security settings for corp.local"
        
        # Link GPO to domain
        New-GPLink -Name $gpoName -Target "DC=corp,DC=local" -ErrorAction SilentlyContinue | Out-Null
        
        Write-Host "  ✅ Created and linked GPO: $gpoName" -ForegroundColor Green
    }
    
    Write-Host "`n  Note: Additional GPO settings should be configured via GUI:" -ForegroundColor Yellow
    Write-Host "  1. Open Group Policy Management (gpmc.msc)" -ForegroundColor Gray
    Write-Host "  2. Edit 'Enhanced Security Policy'" -ForegroundColor Gray
    Write-Host "  3. Configure settings under:" -ForegroundColor Gray
    Write-Host "     Computer Config > Policies > Windows Settings > Security Settings" -ForegroundColor Gray
    
} catch {
    Write-Host "  ❌ Error creating GPO: $_" -ForegroundColor Red
}

# ============================================
# FORCE GROUP POLICY UPDATE
# ============================================
Write-Host "`n[4/4] Applying Group Policy..." -ForegroundColor Yellow

gpupdate /force

Write-Host "`n============================================" -ForegroundColor Cyan
Write-Host "  SECURITY CONFIGURATION COMPLETE" -ForegroundColor Cyan
Write-Host "  Next: Run 06-Validate-Setup.ps1" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
