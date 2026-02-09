#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Step 6: Validate Active Directory Setup

.DESCRIPTION
    This script performs comprehensive validation of the AD DS deployment
    and exports documentation for your project report.
    
.NOTES
    Run as Administrator on the Domain Controller.
    Save the output for your project documentation.
#>

Write-Host "============================================" -ForegroundColor Cyan
Write-Host "  STEP 6: VALIDATE AD SETUP" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan

# Create output directory
$outputPath = "C:\ADDocumentation"
if (!(Test-Path $outputPath)) {
    New-Item -Path $outputPath -ItemType Directory -Force | Out-Null
}

# Start transcript for documentation
$transcriptPath = "$outputPath\ValidationReport_$(Get-Date -Format 'yyyyMMdd_HHmmss').txt"
Start-Transcript -Path $transcriptPath

Write-Host "`n" -ForegroundColor Cyan
Write-Host "╔════════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║        ACTIVE DIRECTORY VALIDATION REPORT                      ║" -ForegroundColor Cyan
Write-Host "║        Generated: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')                        ║" -ForegroundColor Cyan
Write-Host "╚════════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan

# ============================================
# SECTION 1: DOMAIN CONTROLLER HEALTH
# ============================================
Write-Host "`n┌────────────────────────────────────────────────────────────────┐" -ForegroundColor Yellow
Write-Host "│  SECTION 1: DOMAIN CONTROLLER HEALTH                           │" -ForegroundColor Yellow
Write-Host "└────────────────────────────────────────────────────────────────┘" -ForegroundColor Yellow

Write-Host "`n[1.1] AD DS Services Status:" -ForegroundColor White
Get-Service ADWS, NTDS, DNS, Netlogon, W32Time | Format-Table Name, Status, StartType -AutoSize

Write-Host "`n[1.2] Domain Information:" -ForegroundColor White
Get-ADDomain | Select-Object Name, DNSRoot, DomainMode, PDCEmulator, InfrastructureMaster | Format-List

Write-Host "`n[1.3] Forest Information:" -ForegroundColor White
Get-ADForest | Select-Object Name, ForestMode, RootDomain, SchemaMaster, DomainNamingMaster | Format-List

Write-Host "`n[1.4] Domain Controller Details:" -ForegroundColor White
Get-ADDomainController | Select-Object Name, IPv4Address, Site, IsGlobalCatalog, OperatingSystem | Format-List

Write-Host "`n[1.5] DNS Resolution Test:" -ForegroundColor White
Write-Host "  Testing corp.local..." -ForegroundColor Gray
Resolve-DnsName corp.local -ErrorAction SilentlyContinue | Format-Table Name, Type, IPAddress -AutoSize

Write-Host "`n[1.6] Critical Shares (SYSVOL, NETLOGON):" -ForegroundColor White
Get-SmbShare | Where-Object { $_.Name -in "SYSVOL", "NETLOGON" } | Format-Table Name, Path, ShareState -AutoSize

Write-Host "`n[1.7] DC Diagnostics Summary:" -ForegroundColor White
dcdiag /q

# ============================================
# SECTION 2: ORGANIZATIONAL STRUCTURE
# ============================================
Write-Host "`n┌────────────────────────────────────────────────────────────────┐" -ForegroundColor Yellow
Write-Host "│  SECTION 2: ORGANIZATIONAL STRUCTURE                           │" -ForegroundColor Yellow
Write-Host "└────────────────────────────────────────────────────────────────┘" -ForegroundColor Yellow

Write-Host "`n[2.1] Organizational Units:" -ForegroundColor White
Get-ADOrganizationalUnit -Filter * | 
    Select-Object Name, @{N='Path';E={($_.DistinguishedName -split ',',2)[1]}} | 
    Sort-Object Path | 
    Format-Table -AutoSize

Write-Host "`n[2.2] Users by Department:" -ForegroundColor White
$departments = @("IT", "HR", "Finance", "Sales")
Write-Host "  ┌─────────────┬───────┐" -ForegroundColor Gray
Write-Host "  │ Department  │ Count │" -ForegroundColor Gray
Write-Host "  ├─────────────┼───────┤" -ForegroundColor Gray
foreach ($dept in $departments) {
    $users = Get-ADUser -Filter * -SearchBase "OU=Users,OU=$dept,OU=Departments,DC=corp,DC=local" -ErrorAction SilentlyContinue
    $count = if ($users) { @($users).Count } else { 0 }
    Write-Host ("  │ {0,-11} │ {1,5} │" -f $dept, $count) -ForegroundColor Gray
}
Write-Host "  └─────────────┴───────┘" -ForegroundColor Gray

Write-Host "`n[2.3] All Domain Users:" -ForegroundColor White
Get-ADUser -Filter * -Properties Title, Department, Enabled | 
    Where-Object { $_.SamAccountName -notlike "*$" -and $_.SamAccountName -ne "Guest" -and $_.SamAccountName -ne "krbtgt" } |
    Select-Object Name, SamAccountName, Title, Department, Enabled | 
    Format-Table -AutoSize

Write-Host "`n[2.4] Security Groups:" -ForegroundColor White
Get-ADGroup -Filter * -SearchBase "OU=_Groups,DC=corp,DC=local" -Properties Description | 
    Select-Object Name, GroupScope, GroupCategory, Description | 
    Format-Table -AutoSize

# ============================================
# SECTION 3: GROUP MEMBERSHIPS
# ============================================
Write-Host "`n┌────────────────────────────────────────────────────────────────┐" -ForegroundColor Yellow
Write-Host "│  SECTION 3: GROUP MEMBERSHIPS (RBAC)                           │" -ForegroundColor Yellow
Write-Host "└────────────────────────────────────────────────────────────────┘" -ForegroundColor Yellow

$keyGroups = @("Domain Admins", "GRP_IT_Admins", "GRP_All_Employees", "DL_ITShare_FullControl")

foreach ($groupName in $keyGroups) {
    Write-Host "`n[Group: $groupName]" -ForegroundColor White
    $members = Get-ADGroupMember -Identity $groupName -ErrorAction SilentlyContinue
    if ($members) {
        foreach ($member in $members) {
            Write-Host "  ├── $($member.Name) ($($member.objectClass))" -ForegroundColor Gray
        }
    } else {
        Write-Host "  └── (No members)" -ForegroundColor Gray
    }
}

# ============================================
# SECTION 4: SECURITY POLICIES
# ============================================
Write-Host "`n┌────────────────────────────────────────────────────────────────┐" -ForegroundColor Yellow
Write-Host "│  SECTION 4: SECURITY POLICIES                                  │" -ForegroundColor Yellow
Write-Host "└────────────────────────────────────────────────────────────────┘" -ForegroundColor Yellow

Write-Host "`n[4.1] Password Policy:" -ForegroundColor White
$policy = Get-ADDefaultDomainPasswordPolicy
Write-Host "  ┌──────────────────────────────┬─────────────────┐" -ForegroundColor Gray
Write-Host "  │ Setting                      │ Value           │" -ForegroundColor Gray
Write-Host "  ├──────────────────────────────┼─────────────────┤" -ForegroundColor Gray
Write-Host ("  │ {0,-28} │ {1,-15} │" -f "Complexity Required", $policy.ComplexityEnabled) -ForegroundColor Gray
Write-Host ("  │ {0,-28} │ {1,-15} │" -f "Minimum Length", "$($policy.MinPasswordLength) chars") -ForegroundColor Gray
Write-Host ("  │ {0,-28} │ {1,-15} │" -f "Password History", "$($policy.PasswordHistoryCount) passwords") -ForegroundColor Gray
Write-Host ("  │ {0,-28} │ {1,-15} │" -f "Max Password Age", "$($policy.MaxPasswordAge.Days) days") -ForegroundColor Gray
Write-Host ("  │ {0,-28} │ {1,-15} │" -f "Min Password Age", "$($policy.MinPasswordAge.Days) day(s)") -ForegroundColor Gray
Write-Host ("  │ {0,-28} │ {1,-15} │" -f "Lockout Threshold", "$($policy.LockoutThreshold) attempts") -ForegroundColor Gray
Write-Host ("  │ {0,-28} │ {1,-15} │" -f "Lockout Duration", "$($policy.LockoutDuration.TotalMinutes) minutes") -ForegroundColor Gray
Write-Host "  └──────────────────────────────┴─────────────────┘" -ForegroundColor Gray

Write-Host "`n[4.2] Group Policy Objects:" -ForegroundColor White
Get-GPO -All | Select-Object DisplayName, GpoStatus, CreationTime | Format-Table -AutoSize

# ============================================
# SECTION 5: FILE SHARES
# ============================================
Write-Host "`n┌────────────────────────────────────────────────────────────────┐" -ForegroundColor Yellow
Write-Host "│  SECTION 5: FILE SHARES & PERMISSIONS                          │" -ForegroundColor Yellow
Write-Host "└────────────────────────────────────────────────────────────────┘" -ForegroundColor Yellow

$customShares = Get-SmbShare | Where-Object { $_.Path -like "C:\Shares*" }

foreach ($share in $customShares) {
    Write-Host "`n[Share: \\DC01\$($share.Name)]" -ForegroundColor White
    Write-Host "  Path: $($share.Path)" -ForegroundColor Gray
    Write-Host "  Permissions:" -ForegroundColor Gray
    Get-SmbShareAccess -Name $share.Name | ForEach-Object {
        Write-Host "    ├── $($_.AccountName): $($_.AccessRight)" -ForegroundColor Gray
    }
}

# ============================================
# EXPORT DOCUMENTATION
# ============================================
Write-Host "`n┌────────────────────────────────────────────────────────────────┐" -ForegroundColor Yellow
Write-Host "│  EXPORTING DOCUMENTATION                                       │" -ForegroundColor Yellow
Write-Host "└────────────────────────────────────────────────────────────────┘" -ForegroundColor Yellow

# Export Users
Get-ADUser -Filter * -Properties * | 
    Where-Object { $_.SamAccountName -notlike "*$" -and $_.SamAccountName -ne "Guest" -and $_.SamAccountName -ne "krbtgt" } |
    Select-Object Name, SamAccountName, UserPrincipalName, Title, Department, Enabled, WhenCreated |
    Export-Csv -Path "$outputPath\Users.csv" -NoTypeInformation
Write-Host "  ✅ Exported: Users.csv" -ForegroundColor Green

# Export Groups
Get-ADGroup -Filter * -Properties Description, WhenCreated | 
    Select-Object Name, GroupScope, GroupCategory, Description, WhenCreated |
    Export-Csv -Path "$outputPath\Groups.csv" -NoTypeInformation
Write-Host "  ✅ Exported: Groups.csv" -ForegroundColor Green

# Export OUs
Get-ADOrganizationalUnit -Filter * -Properties Description, WhenCreated |
    Select-Object Name, DistinguishedName, Description, WhenCreated |
    Export-Csv -Path "$outputPath\OUs.csv" -NoTypeInformation
Write-Host "  ✅ Exported: OUs.csv" -ForegroundColor Green

# Export Group Memberships
$groups = Get-ADGroup -Filter * -SearchBase "OU=_Groups,DC=corp,DC=local" -ErrorAction SilentlyContinue
$memberships = foreach ($group in $groups) {
    $members = Get-ADGroupMember -Identity $group.Name -ErrorAction SilentlyContinue
    foreach ($member in $members) {
        [PSCustomObject]@{
            GroupName = $group.Name
            MemberName = $member.Name
            MemberType = $member.objectClass
            MemberSamAccountName = $member.SamAccountName
        }
    }
}
$memberships | Export-Csv -Path "$outputPath\GroupMemberships.csv" -NoTypeInformation
Write-Host "  ✅ Exported: GroupMemberships.csv" -ForegroundColor Green

# Export GPO Report
Get-GPOReport -All -ReportType Html -Path "$outputPath\GPOReport.html"
Write-Host "  ✅ Exported: GPOReport.html" -ForegroundColor Green

# ============================================
# SUMMARY
# ============================================
Write-Host "`n╔════════════════════════════════════════════════════════════════╗" -ForegroundColor Green
Write-Host "║                    VALIDATION COMPLETE                          ║" -ForegroundColor Green
Write-Host "╚════════════════════════════════════════════════════════════════╝" -ForegroundColor Green

Write-Host "`n📁 Documentation exported to: $outputPath" -ForegroundColor Cyan
Write-Host "`n📄 Files created:" -ForegroundColor Yellow
Get-ChildItem $outputPath | ForEach-Object {
    Write-Host "   ├── $($_.Name)" -ForegroundColor Gray
}

Write-Host "`n🎉 Congratulations! Your Active Directory deployment is complete!" -ForegroundColor Green
Write-Host "   Use the exported files and this validation report for your project documentation." -ForegroundColor Gray

Stop-Transcript

Write-Host "`n📝 Full validation transcript saved to:" -ForegroundColor Yellow
Write-Host "   $transcriptPath" -ForegroundColor Gray
Write-Host "`n"
