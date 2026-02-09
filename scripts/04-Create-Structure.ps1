#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Step 4: Create Organizational Units, Groups, and Users

.DESCRIPTION
    This script creates the enterprise OU structure, security groups,
    and sample user accounts for the corp.local domain.
    
.NOTES
    Run as Administrator AFTER DC promotion is complete.
    Log in as CORP\azureadmin after the server restarts.
#>

Write-Host "============================================" -ForegroundColor Cyan
Write-Host "  STEP 4: CREATE AD STRUCTURE" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan

# Verify we're on a DC
Write-Host "`n[1/5] Verifying Domain Controller status..." -ForegroundColor Yellow
try {
    $domain = Get-ADDomain
    Write-Host "✅ Connected to domain: $($domain.DNSRoot)" -ForegroundColor Green
} catch {
    Write-Host "❌ Error: This server is not a Domain Controller." -ForegroundColor Red
    Write-Host "Run 03-Promote-DC.ps1 first." -ForegroundColor Yellow
    exit
}

# ============================================
# CREATE ORGANIZATIONAL UNITS
# ============================================
Write-Host "`n[2/5] Creating Organizational Units..." -ForegroundColor Yellow

$OUs = @(
    @{Name="_Admin"; Path="DC=corp,DC=local"; Description="Administrative Accounts"},
    @{Name="_Groups"; Path="DC=corp,DC=local"; Description="Security Groups"},
    @{Name="_Workstations"; Path="DC=corp,DC=local"; Description="Workstation Computers"},
    @{Name="Departments"; Path="DC=corp,DC=local"; Description="Department OUs"}
)

foreach ($ou in $OUs) {
    try {
        New-ADOrganizationalUnit -Name $ou.Name -Path $ou.Path -Description $ou.Description -ProtectedFromAccidentalDeletion $true -ErrorAction Stop
        Write-Host "  ✅ Created OU: $($ou.Name)" -ForegroundColor Green
    } catch [Microsoft.ActiveDirectory.Management.ADIdentityAlreadyExistsException] {
        Write-Host "  ⏭️  OU already exists: $($ou.Name)" -ForegroundColor Gray
    } catch {
        Write-Host "  ❌ Error creating OU $($ou.Name): $_" -ForegroundColor Red
    }
}

# Create department OUs
$departments = @("IT", "HR", "Finance", "Sales")
foreach ($dept in $departments) {
    try {
        New-ADOrganizationalUnit -Name $dept -Path "OU=Departments,DC=corp,DC=local" -ErrorAction Stop
        Write-Host "  ✅ Created OU: Departments/$dept" -ForegroundColor Green
        
        # Create sub-OUs for Users and Computers
        New-ADOrganizationalUnit -Name "Users" -Path "OU=$dept,OU=Departments,DC=corp,DC=local" -ErrorAction Stop
        New-ADOrganizationalUnit -Name "Computers" -Path "OU=$dept,OU=Departments,DC=corp,DC=local" -ErrorAction Stop
        Write-Host "    ✅ Created sub-OUs: Users, Computers" -ForegroundColor Green
    } catch [Microsoft.ActiveDirectory.Management.ADIdentityAlreadyExistsException] {
        Write-Host "  ⏭️  OU already exists: $dept" -ForegroundColor Gray
    } catch {
        Write-Host "  ❌ Error: $_" -ForegroundColor Red
    }
}

# ============================================
# CREATE SECURITY GROUPS
# ============================================
Write-Host "`n[3/5] Creating Security Groups..." -ForegroundColor Yellow

$groupPath = "OU=_Groups,DC=corp,DC=local"

# Global Groups (Department and Role-based)
$globalGroups = @(
    @{Name="GRP_IT_Department"; Description="All IT Department Members"},
    @{Name="GRP_HR_Department"; Description="All HR Department Members"},
    @{Name="GRP_Finance_Department"; Description="All Finance Department Members"},
    @{Name="GRP_Sales_Department"; Description="All Sales Department Members"},
    @{Name="GRP_IT_Admins"; Description="IT Administrators"},
    @{Name="GRP_Help_Desk"; Description="Help Desk Technicians"},
    @{Name="GRP_HR_Managers"; Description="HR Managers"},
    @{Name="GRP_Finance_Managers"; Description="Finance Managers"},
    @{Name="GRP_All_Employees"; Description="All Company Employees"}
)

foreach ($group in $globalGroups) {
    try {
        New-ADGroup -Name $group.Name -GroupScope Global -GroupCategory Security -Path $groupPath -Description $group.Description -ErrorAction Stop
        Write-Host "  ✅ Created Global Group: $($group.Name)" -ForegroundColor Green
    } catch [Microsoft.ActiveDirectory.Management.ADIdentityAlreadyExistsException] {
        Write-Host "  ⏭️  Group already exists: $($group.Name)" -ForegroundColor Gray
    } catch {
        Write-Host "  ❌ Error: $_" -ForegroundColor Red
    }
}

# Domain Local Groups (for RBAC permissions)
$dlGroups = @(
    @{Name="DL_ITShare_FullControl"; Description="Full Control on IT Share"},
    @{Name="DL_ITShare_ReadOnly"; Description="Read Only on IT Share"},
    @{Name="DL_HRShare_FullControl"; Description="Full Control on HR Share"},
    @{Name="DL_HRShare_ReadOnly"; Description="Read Only on HR Share"},
    @{Name="DL_FinanceShare_FullControl"; Description="Full Control on Finance Share"},
    @{Name="DL_PublicShare_ReadOnly"; Description="Read Only on Public Share"}
)

foreach ($group in $dlGroups) {
    try {
        New-ADGroup -Name $group.Name -GroupScope DomainLocal -GroupCategory Security -Path $groupPath -Description $group.Description -ErrorAction Stop
        Write-Host "  ✅ Created Domain Local Group: $($group.Name)" -ForegroundColor Green
    } catch [Microsoft.ActiveDirectory.Management.ADIdentityAlreadyExistsException] {
        Write-Host "  ⏭️  Group already exists: $($group.Name)" -ForegroundColor Gray
    } catch {
        Write-Host "  ❌ Error: $_" -ForegroundColor Red
    }
}

# ============================================
# CREATE USER ACCOUNTS
# ============================================
Write-Host "`n[4/5] Creating User Accounts..." -ForegroundColor Yellow

$defaultPassword = ConvertTo-SecureString "Welcome123!" -AsPlainText -Force

$users = @(
    @{
        Name="John Smith"; GivenName="John"; Surname="Smith"
        SamAccountName="john.smith"; Title="IT Administrator"; Department="IT"
        Path="OU=Users,OU=IT,OU=Departments,DC=corp,DC=local"
    },
    @{
        Name="Sarah Johnson"; GivenName="Sarah"; Surname="Johnson"
        SamAccountName="sarah.johnson"; Title="Help Desk Technician"; Department="IT"
        Path="OU=Users,OU=IT,OU=Departments,DC=corp,DC=local"
    },
    @{
        Name="Emily Davis"; GivenName="Emily"; Surname="Davis"
        SamAccountName="emily.davis"; Title="HR Manager"; Department="HR"
        Path="OU=Users,OU=HR,OU=Departments,DC=corp,DC=local"
    },
    @{
        Name="Michael Brown"; GivenName="Michael"; Surname="Brown"
        SamAccountName="michael.brown"; Title="HR Specialist"; Department="HR"
        Path="OU=Users,OU=HR,OU=Departments,DC=corp,DC=local"
    },
    @{
        Name="David Wilson"; GivenName="David"; Surname="Wilson"
        SamAccountName="david.wilson"; Title="Finance Manager"; Department="Finance"
        Path="OU=Users,OU=Finance,OU=Departments,DC=corp,DC=local"
    },
    @{
        Name="Lisa Anderson"; GivenName="Lisa"; Surname="Anderson"
        SamAccountName="lisa.anderson"; Title="Sales Manager"; Department="Sales"
        Path="OU=Users,OU=Sales,OU=Departments,DC=corp,DC=local"
    }
)

foreach ($user in $users) {
    try {
        New-ADUser `
            -Name $user.Name `
            -GivenName $user.GivenName `
            -Surname $user.Surname `
            -SamAccountName $user.SamAccountName `
            -UserPrincipalName "$($user.SamAccountName)@corp.local" `
            -Path $user.Path `
            -AccountPassword $defaultPassword `
            -ChangePasswordAtLogon $true `
            -Enabled $true `
            -Title $user.Title `
            -Department $user.Department `
            -ErrorAction Stop
        Write-Host "  ✅ Created User: $($user.Name) ($($user.Department))" -ForegroundColor Green
    } catch [Microsoft.ActiveDirectory.Management.ADIdentityAlreadyExistsException] {
        Write-Host "  ⏭️  User already exists: $($user.Name)" -ForegroundColor Gray
    } catch {
        Write-Host "  ❌ Error: $_" -ForegroundColor Red
    }
}

# Create Admin Account
try {
    New-ADUser `
        -Name "Admin John Smith" `
        -GivenName "John" `
        -Surname "Smith" `
        -SamAccountName "admin.jsmith" `
        -UserPrincipalName "admin.jsmith@corp.local" `
        -Path "OU=_Admin,DC=corp,DC=local" `
        -AccountPassword (ConvertTo-SecureString "AdminP@ss2024!" -AsPlainText -Force) `
        -ChangePasswordAtLogon $false `
        -Enabled $true `
        -Title "Domain Administrator" `
        -Department "IT" `
        -ErrorAction Stop
    Write-Host "  ✅ Created Admin User: admin.jsmith" -ForegroundColor Green
} catch [Microsoft.ActiveDirectory.Management.ADIdentityAlreadyExistsException] {
    Write-Host "  ⏭️  Admin user already exists: admin.jsmith" -ForegroundColor Gray
} catch {
    Write-Host "  ❌ Error: $_" -ForegroundColor Red
}

# ============================================
# CONFIGURE GROUP MEMBERSHIPS
# ============================================
Write-Host "`n[5/5] Configuring Group Memberships..." -ForegroundColor Yellow

# Department Groups
$groupMemberships = @(
    @{Group="GRP_IT_Department"; Members=@("john.smith", "sarah.johnson")},
    @{Group="GRP_HR_Department"; Members=@("emily.davis", "michael.brown")},
    @{Group="GRP_Finance_Department"; Members=@("david.wilson")},
    @{Group="GRP_Sales_Department"; Members=@("lisa.anderson")},
    @{Group="GRP_IT_Admins"; Members=@("john.smith", "admin.jsmith")},
    @{Group="GRP_Help_Desk"; Members=@("sarah.johnson")},
    @{Group="GRP_HR_Managers"; Members=@("emily.davis")},
    @{Group="GRP_Finance_Managers"; Members=@("david.wilson")},
    @{Group="GRP_All_Employees"; Members=@("john.smith", "sarah.johnson", "emily.davis", "michael.brown", "david.wilson", "lisa.anderson")}
)

foreach ($membership in $groupMemberships) {
    try {
        Add-ADGroupMember -Identity $membership.Group -Members $membership.Members -ErrorAction SilentlyContinue
        Write-Host "  ✅ Added members to: $($membership.Group)" -ForegroundColor Green
    } catch {
        Write-Host "  ⚠️  Warning for $($membership.Group): $_" -ForegroundColor Yellow
    }
}

# RBAC: Nest Global Groups into Domain Local Groups
$rbacNesting = @(
    @{DLGroup="DL_ITShare_FullControl"; GlobalGroup="GRP_IT_Admins"},
    @{DLGroup="DL_ITShare_ReadOnly"; GlobalGroup="GRP_Help_Desk"},
    @{DLGroup="DL_HRShare_FullControl"; GlobalGroup="GRP_HR_Managers"},
    @{DLGroup="DL_HRShare_ReadOnly"; GlobalGroup="GRP_HR_Department"},
    @{DLGroup="DL_FinanceShare_FullControl"; GlobalGroup="GRP_Finance_Managers"},
    @{DLGroup="DL_PublicShare_ReadOnly"; GlobalGroup="GRP_All_Employees"}
)

foreach ($nesting in $rbacNesting) {
    try {
        Add-ADGroupMember -Identity $nesting.DLGroup -Members $nesting.GlobalGroup -ErrorAction SilentlyContinue
        Write-Host "  ✅ Nested $($nesting.GlobalGroup) → $($nesting.DLGroup)" -ForegroundColor Green
    } catch {
        Write-Host "  ⚠️  Warning: $_" -ForegroundColor Yellow
    }
}

# Add admin to Domain Admins
try {
    Add-ADGroupMember -Identity "Domain Admins" -Members "admin.jsmith" -ErrorAction SilentlyContinue
    Write-Host "  ✅ Added admin.jsmith to Domain Admins" -ForegroundColor Green
} catch {
    Write-Host "  ⚠️  admin.jsmith may already be in Domain Admins" -ForegroundColor Yellow
}

Write-Host "`n============================================" -ForegroundColor Cyan
Write-Host "  AD STRUCTURE CREATION COMPLETE" -ForegroundColor Cyan
Write-Host "  Next: Run 05-Configure-Security.ps1" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
