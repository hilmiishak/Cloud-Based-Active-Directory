# Cloud-Based Active Directory Deployment & Identity Management

> **Enterprise-grade Active Directory infrastructure deployed on Microsoft Azure, demonstrating real-world IT administration and security skills.**

![Azure](https://img.shields.io/badge/Azure-Cloud-0078D4?style=flat&logo=microsoftazure)
![Windows Server](https://img.shields.io/badge/Windows_Server-2026-0078D6?style=flat&logo=windows)
![Active Directory](https://img.shields.io/badge/Active_Directory-Domain_Services-green?style=flat)
![PowerShell](https://img.shields.io/badge/PowerShell-Automation-5391FE?style=flat&logo=powershell)

---

## 🎯 Quick Summary (TL;DR for Recruiters)

| What I Built | Technologies Used |
|--------------|-------------------|
| Domain Controller in Azure Cloud | Microsoft Azure, Windows Server 2026 |
| Enterprise OU structure (4 departments) | Active Directory Domain Services |
| 7 users + 16 security groups | PowerShell Automation |
| RBAC with AGDLP best practices | Group Policy Management |
| Password & Account Lockout Policies | Security Compliance |

### Key Screenshots Preview

| Azure Infrastructure | Active Directory | Security Policies |
|:-------------------:|:----------------:|:-----------------:|
| ![Azure Setup](screenshots/01-azure-setup/04-vm-deployment-complete.png) | ![AD Structure](screenshots/04-users-groups-ous/Active%20Directory%20Users%20and%20Computers%20showing%20OU%20structure.png) | ![GPO](screenshots/06-validation/Password%20Policy%20settings%20in%20Group%20Policy%20Editor.png) |

---

## 📋 Project Overview

**Project Type:** Enterprise Identity Infrastructure  
**Skill Level:** Beginner-Friendly with Enterprise Practices  
**Estimated Time:** 4-6 hours  
**Cloud Platform:** Microsoft Azure (Free Tier Eligible)

### What You'll Build
A fully functional Active Directory environment in the cloud, demonstrating:
- Cloud infrastructure deployment
- Windows Server administration
- Identity and Access Management (IAM)
- Security policy implementation
- Enterprise documentation practices

### Skills Demonstrated (Resume Keywords)
- Microsoft Azure / Cloud Computing
- Windows Server 2026
- Active Directory Domain Services (AD DS)
- Identity & Access Management (IAM)
- Role-Based Access Control (RBAC)
- Group Policy Management
- PowerShell Administration
- Security Compliance

---

## 🏗️ Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                        AZURE CLOUD                               │
│  ┌───────────────────────────────────────────────────────────┐  │
│  │                 Virtual Network (172.16.0.0/16)             │  │
│  │  ┌─────────────────────────────────────────────────────┐  │  │
│  │  │              Subnet (172.16.0.0/24)                 │  │  │
│  │  │                                                     │  │  │
│  │  │   ┌─────────────────────────────────────────────┐   │  │  │
│  │  │   │     Windows Server 2026 VM                  │   │  │  │
│  │  │   │     ─────────────────────────               │   │  │  │
│  │  │   │     Role: Domain Controller                 │   │  │  │
│  │  │   │     IP: 172.16.0.4 (Static)                 │   │  │  │
│  │  │   │     Domain: corp.local                      │   │  │  │
│  │  │   │                                             │   │  │  │
│  │  │   │     Services:                               │   │  │  │
│  │  │   │     ├── AD DS                               │   │  │  │
│  │  │   │     ├── DNS                                 │   │  │  │
│  │  │   │     └── Group Policy                        │   │  │  │
│  │  │   └─────────────────────────────────────────────┘   │  │  │
│  │  │                                                     │  │  │
│  │  └─────────────────────────────────────────────────────┘  │  │
│  │                                                           │  │
│  │  Network Security Group (NSG)                             │  │
│  │  ├── Allow RDP (3389) from Your IP                        │  │
│  │  └── Deny All Other Inbound                               │  │
│  └───────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────┘
```

---

## 📝 Prerequisites

### Required Accounts
- [ ] Microsoft Azure Account (Free tier: $200 credit for 30 days)
- [ ] Microsoft Account (for Azure sign-up)

### Required Knowledge
- Basic Windows navigation
- Understanding of IP addressing
- Familiarity with command line

### Cost Estimate
| Resource | Size | Monthly Cost |
|----------|------|--------------|
| Windows Server VM | Standard_B2s | ~$30-40 |
| Storage | 128GB SSD | ~$10 |
| Public IP | Static | ~$3 |
| **Total** | | **~$45/month** |

> 💡 **Tip:** Use Azure's $200 free credit or shut down VM when not in use to minimize costs.

---

## Step 1: Deploy Windows Server VM in Azure

### 🎯 Why This Step Matters
The Domain Controller is the brain of your Active Directory infrastructure. Deploying it in the cloud demonstrates your ability to work with modern infrastructure and provides 24/7 availability.

### 1.1 Create Azure Account

1. Go to [portal.azure.com](https://portal.azure.com)
2. Click "Start Free" or sign in
3. Complete verification (phone + credit card for verification only)

> 📸 **Screenshot:** Azure Portal Dashboard after login

![Azure Portal Dashboard](screenshots/01-azure-setup/01-azure-portal-dashboard.png)

### 1.2 Create Resource Group

**Why:** Resource Groups organize related Azure resources together for easier management and billing. Every Azure resource must belong to a Resource Group — this applies to all account types including free/student accounts.

**GUI Steps:**
1. Search "Resource groups" in the top search bar
2. Click "+ Create"
3. Configure:
   - **Subscription:** Select your subscription (e.g., "Azure for Students" if using education account, or "Azure subscription 1" for free trial)
   - **Resource group:** `rg-activedirectory-lab`
   - **Region:** Choose closest to you (e.g., Southeast Asia)
4. Click "Review + create" → "Create"

> 💡 **Student Account Note:** Azure for Students gives you **$100 credit** (no credit card required). All steps in this guide work the same — just select "Azure for Students" wherever it asks for a subscription.

> 📸 **Screenshot:** Resource Group creation confirmation

![Resource Group Created](screenshots/01-azure-setup/02-resource-group-created.png)

### 1.3 Create Virtual Network

**Why:** A Virtual Network provides isolated, secure networking for your infrastructure.

**GUI Steps:**
1. Search "Virtual networks" → Click "+ Create"
2. **Basics tab:**
   - Resource group: `rg-activedirectory-lab`
   - Name: `vnet-ad-lab`
   - Region: Same as resource group
3. **IP Addresses tab:**
   - Address space: `172.16.0.0/16`
   - Add subnet:
     - Name: `snet-domain-controllers`
     - Address range: `172.16.0.0/24`
4. Click "Review + create" → "Create"

> 📸 **Screenshot:** Virtual Network overview showing address space

![Virtual Network Configuration](screenshots/01-azure-setup/03-virtual-network-configuration.png)

### 1.4 Create Windows Server Virtual Machine

**Why:** This VM will become your Domain Controller - the central authentication server.

**GUI Steps:**
1. Search "Virtual machines" → Click "+ Create" → "Azure virtual machine"

2. **Basics tab:**
   | Setting | Value |
   |---------|-------|
   | Resource group | `rg-activedirectory-lab` |
   | Virtual machine name | `dc01` |
   | Region | Same as VNet |
   | Availability options | No infrastructure redundancy required |
   | Security type | Standard |
   | Image | Windows Server 2026 Datacenter: Azure Edition - x64 Gen2 |
   | Size | Standard_B2s (2 vcpus, 4 GiB memory) |
   | Username | `azureadmin` |
   | Password | Complex password (save this!) |
   | Public inbound ports | Allow selected ports |
   | Select inbound ports | RDP (3389) |

3. **Disks tab:**
   - OS disk type: Standard SSD

4. **Networking tab:**
   | Setting | Value |
   |---------|-------|
   | Virtual network | `vnet-ad-lab` |
   | Subnet | `snet-domain-controllers` |
   | Public IP | Create new → Name: `pip-dc01` |
   | NIC network security group | Basic |
   | Public inbound ports | Allow RDP |

5. Click "Review + create" → "Create"
6. Wait for deployment (5-10 minutes)

> 📸 **Screenshot:** VM deployment complete notification

![VM Deployment Complete](screenshots/01-azure-setup/04-vm-deployment-complete.png)

### 1.5 Configure Static Private IP

**Why:** Domain Controllers MUST have static IPs because they're DNS servers. Changing IPs would break all domain lookups.

**GUI Steps:**
1. Go to your VM `dc01`
2. Click "Networking" → "Network settings"
3. Click on the Network Interface name
4. Click "IP configurations" in left menu
5. Click on `ipconfig1`
6. Change "Allocation" from Dynamic to **Static**
7. Set IP address: `172.16.0.4`
8. Click "Save"

> 📸 **Screenshot:** Static IP configuration

![Static IP Configuration](screenshots/01-azure-setup/05-static-ip-configuration.png)

### 1.6 Connect to VM via RDP

**GUI Steps:**
1. Go to VM `dc01` → Click "Connect" → "Connect"
2. Download RDP file
3. Open RDP file, enter credentials
4. Accept certificate warning

> 📸 **Screenshot:** Successful RDP connection to Windows Server

![RDP Connection Successful](screenshots/01-azure-setup/06-rdp-connection-successful.png)

### ⚠️ Common Mistakes to Avoid

| Mistake | Why It's Bad | How to Avoid |
|---------|--------------|--------------|
| Using Dynamic IP | AD/DNS will break when IP changes | Always set Static IP first |
| Wrong VM size | Too small = poor performance | Use at least B2s (4GB RAM) |
| Weak password | Security vulnerability | Use 12+ chars with complexity |
| Wrong region | High latency, compliance issues | Choose region closest to you |

---

## Step 2: Install Active Directory Domain Services

### 🎯 Why This Step Matters
AD DS is the core service that provides authentication and directory services. Without it, you cannot create a domain or manage identities centrally.

### 2.1 Configure Server (Pre-requisites)

**Connect to your VM via RDP first.**

**PowerShell (Run as Administrator):**

```powershell
# Set the computer name (optional but recommended)
Rename-Computer -NewName "DC01" -Restart
```

After restart, reconnect via RDP.

```powershell
# Verify network settings
Get-NetIPConfiguration

# Set DNS to point to itself (will be DNS server after AD install)
# First, get the interface alias
Get-NetAdapter

# Set DNS (replace InterfaceAlias if different)
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses "172.16.0.4","8.8.8.8"

# Verify
Get-DnsClientServerAddress
```

> 📸 **Screenshot:** PowerShell output showing network configuration

![Network Configuration PowerShell](screenshots/02-adds-installation/01-network-configuration-powershell.png)

### 2.2 Install AD DS Role

**Option A: PowerShell (Recommended for Resume)**

```powershell
# Install AD DS role and management tools
Install-WindowsFeature -Name AD-Domain-Services -IncludeManagementTools

# Verify installation
Get-WindowsFeature AD-Domain-Services
```

**Option B: GUI (Server Manager)**

1. Open **Server Manager** (starts automatically)
2. Click "Manage" → "Add Roles and Features"
3. Click Next until "Server Roles"
4. Check ✅ **Active Directory Domain Services**
5. Click "Add Features" when prompted
6. Click Next → Next → Install
7. Wait for installation to complete

> 📸 **Screenshot:** "Feature installation succeeded" message

![AD DS Role Installation Complete](screenshots/02-adds-installation/02-adds-role-installation-complete.png)

### ⚠️ Common Mistakes to Avoid

| Mistake | Why It's Bad | How to Avoid |
|---------|--------------|--------------|
| Not setting static IP first | AD promotion will fail or cause issues | Always configure static IP before AD |
| Skipping DNS configuration | Name resolution will fail | Point DNS to self (the DC) |
| Not using Run as Admin | Installation will fail | Always run PowerShell as Administrator |

---

## Step 3: Promote Server to Domain Controller

### 🎯 Why This Step Matters
Promotion transforms a regular Windows Server into a Domain Controller, creating the forest and domain structure. This is where your "corp.local" domain comes to life.

### 3.1 Domain Configuration Planning

Before promotion, plan your domain structure:

| Component | Value | Notes |
|-----------|-------|-------|
| Forest Name | `corp.local` | Root domain |
| NetBIOS Name | `CORP` | Legacy compatibility |
| Forest/Domain Level | Windows Server 2016 | Balance of features/compatibility |
| DSRM Password | Complex password | For recovery mode - SAVE THIS! |

### 3.2 Promote to Domain Controller

**Option A: PowerShell (Recommended)**

```powershell
# Import the ADDSDeployment module
Import-Module ADDSDeployment

# Create new forest and promote to DC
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
    -NoRebootOnCompletion:$false `
    -Force:$true
```

You'll be prompted for the SafeModeAdministratorPassword (DSRM password). Enter a strong password and **save it securely**.

**Option B: GUI (Server Manager)**

1. In Server Manager, click the ⚠️ flag notification
2. Click "Promote this server to a domain controller"
3. Select "Add a new forest"
4. Root domain name: `corp.local`
5. Click Next
6. **Domain Controller Options:**
   - Forest functional level: Windows Server 2016
   - Domain functional level: Windows Server 2016
   - ✅ Domain Name System (DNS) server
   - ✅ Global Catalog (GC)
   - Set DSRM password (SAVE THIS!)
7. Click Next through remaining screens (accept defaults)
8. Click "Install"

**The server will restart automatically.**

> 📸 **Screenshot:** "This server was successfully configured as a domain controller"

![DC Promotion Successful](screenshots/03-dc-promotion/01-dc-promotion-successful.png)

### 3.3 Post-Promotion Verification

After restart, log in as `CORP\azureadmin`:

```powershell
# Verify AD DS is running
Get-Service ADWS, NTDS, DNS

# Verify domain
Get-ADDomain

# Verify forest
Get-ADForest

# Verify DNS is working
Resolve-DnsName corp.local

# Check DC health
dcdiag /v
```

> 📸 **Screenshot:** Output of Get-ADDomain showing corp.local

![Get-ADDomain Output](screenshots/03-dc-promotion/02-get-addomain-output.png)

### ⚠️ Common Mistakes to Avoid

| Mistake | Why It's Bad | How to Avoid |
|---------|--------------|--------------|
| Forgetting DSRM password | Cannot recover AD in emergencies | Document it securely |
| Using .com or public domain | Name conflicts with internet | Use .local or internal TLD |
| Wrong functional level | Limits features or compatibility | Use Server 2016 for balance |
| Not waiting for reboot | Promotion incomplete | Let it finish automatically |

---

## Step 4: Create Users, Groups, and Organizational Units

### 🎯 Why This Step Matters
OUs provide logical organization. Users are identity objects. Groups enable efficient permission management. This structure mirrors real enterprise environments.

### 4.1 Organizational Unit (OU) Structure

**Why OUs Matter:**
- Organize objects logically (by department, location, function)
- Apply Group Policies to specific OUs
- Delegate administration to specific OUs
- Mirror organizational hierarchy

**Enterprise OU Structure:**

```
corp.local (Domain)
├── _Admin (Administrative accounts)
├── _Groups (Security and Distribution groups)
├── _Workstations (Computer accounts)
└── Departments
    ├── IT
    │   ├── Users
    │   └── Computers
    ├── HR
    │   ├── Users
    │   └── Computers
    ├── Finance
    │   ├── Users
    │   └── Computers
    └── Sales
        ├── Users
        └── Computers
```

**PowerShell - Create OU Structure:**

```powershell
# Create top-level OUs
New-ADOrganizationalUnit -Name "_Admin" -Path "DC=corp,DC=local" -ProtectedFromAccidentalDeletion $true
New-ADOrganizationalUnit -Name "_Groups" -Path "DC=corp,DC=local" -ProtectedFromAccidentalDeletion $true
New-ADOrganizationalUnit -Name "_Workstations" -Path "DC=corp,DC=local" -ProtectedFromAccidentalDeletion $true
New-ADOrganizationalUnit -Name "Departments" -Path "DC=corp,DC=local" -ProtectedFromAccidentalDeletion $true

# Create department OUs
$departments = @("IT", "HR", "Finance", "Sales")
foreach ($dept in $departments) {
    New-ADOrganizationalUnit -Name $dept -Path "OU=Departments,DC=corp,DC=local"
    New-ADOrganizationalUnit -Name "Users" -Path "OU=$dept,OU=Departments,DC=corp,DC=local"
    New-ADOrganizationalUnit -Name "Computers" -Path "OU=$dept,OU=Departments,DC=corp,DC=local"
}

# Verify OU structure
Get-ADOrganizationalUnit -Filter * | Select-Object Name, DistinguishedName | Format-Table -AutoSize
```

> 📸 **Screenshot:** Active Directory Users and Computers showing OU structure

![OU Structure](screenshots/04-users-groups-ous/Active%20Directory%20Users%20and%20Computers%20showing%20OU%20structure.png)

### 4.2 Create Security Groups

**Why Groups Matter:**
- Assign permissions once to group, not individual users
- Easy to add/remove access by group membership
- Audit access by reviewing group membership
- Scale efficiently as organization grows

**PowerShell - Create Groups:**

```powershell
# Create department groups in _Groups OU
$groupPath = "OU=_Groups,DC=corp,DC=local"

# Department Groups (for department-wide access)
New-ADGroup -Name "GRP_IT_Department" -GroupScope Global -GroupCategory Security -Path $groupPath
New-ADGroup -Name "GRP_HR_Department" -GroupScope Global -GroupCategory Security -Path $groupPath
New-ADGroup -Name "GRP_Finance_Department" -GroupScope Global -GroupCategory Security -Path $groupPath
New-ADGroup -Name "GRP_Sales_Department" -GroupScope Global -GroupCategory Security -Path $groupPath

# Role-based groups (for specific access)
New-ADGroup -Name "GRP_IT_Admins" -GroupScope Global -GroupCategory Security -Path $groupPath
New-ADGroup -Name "GRP_Help_Desk" -GroupScope Global -GroupCategory Security -Path $groupPath
New-ADGroup -Name "GRP_HR_Managers" -GroupScope Global -GroupCategory Security -Path $groupPath
New-ADGroup -Name "GRP_Finance_Managers" -GroupScope Global -GroupCategory Security -Path $groupPath
New-ADGroup -Name "GRP_All_Employees" -GroupScope Global -GroupCategory Security -Path $groupPath

# Verify groups
Get-ADGroup -Filter * -SearchBase "OU=_Groups,DC=corp,DC=local" | Select-Object Name, GroupScope | Format-Table
```

> 📸 **Screenshot:** List of created security groups

![Security Groups Created](screenshots/04-users-groups-ous/List%20of%20created%20security%20groups.png)

### 4.3 Create User Accounts

**Enterprise Naming Convention:**
- Username: firstname.lastname (e.g., john.smith)
- Display Name: John Smith
- Email: john.smith@corp.local

**PowerShell - Create Users:**

```powershell
# Create sample users for each department

# Set default password for all users (they'll change on first login)
$defaultPassword = ConvertTo-SecureString "Welcome123!" -AsPlainText -Force

# IT Department Users
New-ADUser -Name "John Smith" `
    -GivenName "John" `
    -Surname "Smith" `
    -SamAccountName "john.smith" `
    -UserPrincipalName "john.smith@corp.local" `
    -Path "OU=Users,OU=IT,OU=Departments,DC=corp,DC=local" `
    -AccountPassword $defaultPassword `
    -ChangePasswordAtLogon $true `
    -Enabled $true `
    -Title "IT Administrator" `
    -Department "IT"

New-ADUser -Name "Sarah Johnson" `
    -GivenName "Sarah" `
    -Surname "Johnson" `
    -SamAccountName "sarah.johnson" `
    -UserPrincipalName "sarah.johnson@corp.local" `
    -Path "OU=Users,OU=IT,OU=Departments,DC=corp,DC=local" `
    -AccountPassword $defaultPassword `
    -ChangePasswordAtLogon $true `
    -Enabled $true `
    -Title "Help Desk Technician" `
    -Department "IT"

# HR Department Users
New-ADUser -Name "Emily Davis" `
    -GivenName "Emily" `
    -Surname "Davis" `
    -SamAccountName "emily.davis" `
    -UserPrincipalName "emily.davis@corp.local" `
    -Path "OU=Users,OU=HR,OU=Departments,DC=corp,DC=local" `
    -AccountPassword $defaultPassword `
    -ChangePasswordAtLogon $true `
    -Enabled $true `
    -Title "HR Manager" `
    -Department "HR"

New-ADUser -Name "Michael Brown" `
    -GivenName "Michael" `
    -Surname "Brown" `
    -SamAccountName "michael.brown" `
    -UserPrincipalName "michael.brown@corp.local" `
    -Path "OU=Users,OU=HR,OU=Departments,DC=corp,DC=local" `
    -AccountPassword $defaultPassword `
    -ChangePasswordAtLogon $true `
    -Enabled $true `
    -Title "HR Specialist" `
    -Department "HR"

# Finance Department Users
New-ADUser -Name "David Wilson" `
    -GivenName "David" `
    -Surname "Wilson" `
    -SamAccountName "david.wilson" `
    -UserPrincipalName "david.wilson@corp.local" `
    -Path "OU=Users,OU=Finance,OU=Departments,DC=corp,DC=local" `
    -AccountPassword $defaultPassword `
    -ChangePasswordAtLogon $true `
    -Enabled $true `
    -Title "Finance Manager" `
    -Department "Finance"

# Sales Department Users
New-ADUser -Name "Lisa Anderson" `
    -GivenName "Lisa" `
    -Surname "Anderson" `
    -SamAccountName "lisa.anderson" `
    -UserPrincipalName "lisa.anderson@corp.local" `
    -Path "OU=Users,OU=Sales,OU=Departments,DC=corp,DC=local" `
    -AccountPassword $defaultPassword `
    -ChangePasswordAtLogon $true `
    -Enabled $true `
    -Title "Sales Manager" `
    -Department "Sales"

# Admin Account (in _Admin OU)
New-ADUser -Name "Admin John Smith" `
    -GivenName "John" `
    -Surname "Smith" `
    -SamAccountName "admin.jsmith" `
    -UserPrincipalName "admin.jsmith@corp.local" `
    -Path "OU=_Admin,DC=corp,DC=local" `
    -AccountPassword (ConvertTo-SecureString "AdminP@ss2024!" -AsPlainText -Force) `
    -ChangePasswordAtLogon $false `
    -Enabled $true `
    -Title "Domain Administrator" `
    -Department "IT"

# Verify users
Get-ADUser -Filter * -SearchBase "OU=Departments,DC=corp,DC=local" -Properties Title, Department | 
    Select-Object Name, SamAccountName, Title, Department | Format-Table -AutoSize
```

> 📸 **Screenshot:** List of created users with their departments

![Users Created](screenshots/04-users-groups-ous/List%20of%20created%20users%20with%20their%20departments.png)

### 4.4 Add Users to Groups

```powershell
# Add users to department groups
Add-ADGroupMember -Identity "GRP_IT_Department" -Members "john.smith", "sarah.johnson"
Add-ADGroupMember -Identity "GRP_HR_Department" -Members "emily.davis", "michael.brown"
Add-ADGroupMember -Identity "GRP_Finance_Department" -Members "david.wilson"
Add-ADGroupMember -Identity "GRP_Sales_Department" -Members "lisa.anderson"

# Add users to role-based groups
Add-ADGroupMember -Identity "GRP_IT_Admins" -Members "john.smith", "admin.jsmith"
Add-ADGroupMember -Identity "GRP_Help_Desk" -Members "sarah.johnson"
Add-ADGroupMember -Identity "GRP_HR_Managers" -Members "emily.davis"
Add-ADGroupMember -Identity "GRP_Finance_Managers" -Members "david.wilson"

# Add all users to All Employees group
Add-ADGroupMember -Identity "GRP_All_Employees" -Members "john.smith", "sarah.johnson", "emily.davis", "michael.brown", "david.wilson", "lisa.anderson"

# Verify group membership
Get-ADGroupMember -Identity "GRP_IT_Department" | Select-Object Name, SamAccountName
Get-ADGroupMember -Identity "GRP_All_Employees" | Select-Object Name, SamAccountName
```

> 📸 **Screenshot:** Group membership verification output

![Group Membership Verification](screenshots/04-users-groups-ous/Group%20membership%20verification%20output.png)

### ⚠️ Common Mistakes to Avoid

| Mistake | Why It's Bad | How to Avoid |
|---------|--------------|--------------|
| Putting all users in default OU | Can't apply targeted GPOs | Create departmental OUs |
| Not using security groups | Permission management nightmare | Always use groups for access |
| Weak naming conventions | Confusion, inconsistency | Establish and document standards |
| Creating users in domain root | Hard to manage, messy | Always specify OU path |

---

## Step 5: Apply Role-Based Access Control (RBAC)

### 🎯 Why This Step Matters
RBAC ensures users only have access to what they need (Principle of Least Privilege). This is a fundamental security practice in every enterprise.

### 5.1 RBAC Strategy

**Group Nesting Strategy (Best Practice: AGDLP)**
- **A**ccounts → **G**lobal Groups → **D**omain **L**ocal Groups → **P**ermissions

```
User Account (john.smith)
    └── Global Group (GRP_IT_Admins)
            └── Domain Local Group (DL_ServerAdmins)
                    └── Permission (Full Control on Servers Share)
```

### 5.2 Create Domain Local Groups for Permissions

```powershell
$groupPath = "OU=_Groups,DC=corp,DC=local"

# Create Domain Local groups for specific resource access
New-ADGroup -Name "DL_ITShare_FullControl" -GroupScope DomainLocal -GroupCategory Security -Path $groupPath
New-ADGroup -Name "DL_ITShare_ReadOnly" -GroupScope DomainLocal -GroupCategory Security -Path $groupPath
New-ADGroup -Name "DL_HRShare_FullControl" -GroupScope DomainLocal -GroupCategory Security -Path $groupPath
New-ADGroup -Name "DL_HRShare_ReadOnly" -GroupScope DomainLocal -GroupCategory Security -Path $groupPath
New-ADGroup -Name "DL_FinanceShare_FullControl" -GroupScope DomainLocal -GroupCategory Security -Path $groupPath
New-ADGroup -Name "DL_FinanceShare_ReadOnly" -GroupScope DomainLocal -GroupCategory Security -Path $groupPath
New-ADGroup -Name "DL_PublicShare_ReadOnly" -GroupScope DomainLocal -GroupCategory Security -Path $groupPath

# Nest Global Groups into Domain Local Groups
Add-ADGroupMember -Identity "DL_ITShare_FullControl" -Members "GRP_IT_Admins"
Add-ADGroupMember -Identity "DL_ITShare_ReadOnly" -Members "GRP_Help_Desk"
Add-ADGroupMember -Identity "DL_HRShare_FullControl" -Members "GRP_HR_Managers"
Add-ADGroupMember -Identity "DL_HRShare_ReadOnly" -Members "GRP_HR_Department"
Add-ADGroupMember -Identity "DL_FinanceShare_FullControl" -Members "GRP_Finance_Managers"
Add-ADGroupMember -Identity "DL_PublicShare_ReadOnly" -Members "GRP_All_Employees"
```

### 5.3 Create Shared Folders (Demonstration)

```powershell
# Create folder structure
New-Item -Path "C:\Shares" -ItemType Directory -Force
New-Item -Path "C:\Shares\IT" -ItemType Directory -Force
New-Item -Path "C:\Shares\HR" -ItemType Directory -Force
New-Item -Path "C:\Shares\Finance" -ItemType Directory -Force
New-Item -Path "C:\Shares\Public" -ItemType Directory -Force

# Share the folders
New-SmbShare -Name "IT$" -Path "C:\Shares\IT" -FullAccess "DL_ITShare_FullControl" -ReadAccess "DL_ITShare_ReadOnly"
New-SmbShare -Name "HR$" -Path "C:\Shares\HR" -FullAccess "DL_HRShare_FullControl" -ReadAccess "DL_HRShare_ReadOnly"
New-SmbShare -Name "Finance$" -Path "C:\Shares\Finance" -FullAccess "DL_FinanceShare_FullControl"
New-SmbShare -Name "Public" -Path "C:\Shares\Public" -ReadAccess "DL_PublicShare_ReadOnly"

# Verify shares
Get-SmbShare | Where-Object { $_.Path -like "C:\Shares*" } | Format-Table Name, Path
Get-SmbShareAccess -Name "IT$" | Format-Table AccountName, AccessControlType, AccessRight
```

> 📸 **Screenshot:** Share permissions showing RBAC groups

![Share Permissions RBAC](screenshots/05-security-policies/Share%20permissions%20showing%20RBAC%20groups.png)

### 5.4 Add IT Admins to Built-in Administrative Groups

```powershell
# Add IT Admins to Server Administrators (for this DC)
Add-ADGroupMember -Identity "Administrators" -Members "admin.jsmith"

# Add admin account to Domain Admins (use sparingly!)
Add-ADGroupMember -Identity "Domain Admins" -Members "admin.jsmith"

# Verify
Get-ADGroupMember -Identity "Domain Admins" | Select-Object Name
```

### 5.5 RBAC Matrix (Documentation)

| Group | IT Share | HR Share | Finance Share | Public Share | Domain Admin |
|-------|----------|----------|---------------|--------------|--------------|
| GRP_IT_Admins | Full Control | Read | Read | Read | ✅ |
| GRP_Help_Desk | Read | - | - | Read | - |
| GRP_HR_Managers | - | Full Control | - | Read | - |
| GRP_HR_Department | - | Read | - | Read | - |
| GRP_Finance_Managers | - | - | Full Control | Read | - |
| GRP_All_Employees | - | - | - | Read | - |

---

## Step 6: Configure Security Policies

### 🎯 Why This Step Matters
Security policies enforce organizational standards, protect against attacks, and meet compliance requirements. Password and lockout policies are fundamental to any secure environment.

### 6.1 Password Policy Configuration

**Access Group Policy Management:**

```powershell
# Open Group Policy Management
gpmc.msc
```

**Or via GUI:**
1. Server Manager → Tools → Group Policy Management

**Edit Default Domain Policy:**

1. Expand Forest → Domains → corp.local
2. Right-click "Default Domain Policy" → Edit
3. Navigate to: Computer Configuration → Policies → Windows Settings → Security Settings → Account Policies → Password Policy

**Recommended Settings:**

| Setting | Value | Why |
|---------|-------|-----|
| Enforce password history | 24 passwords | Prevent password reuse |
| Maximum password age | 90 days | Force regular changes |
| Minimum password age | 1 day | Prevent rapid cycling |
| Minimum password length | 14 characters | Stronger passwords |
| Password must meet complexity | Enabled | Requires mixed characters |
| Store passwords using reversible encryption | Disabled | Security best practice |

**PowerShell Alternative:**

```powershell
# View current password policy
Get-ADDefaultDomainPasswordPolicy

# Set password policy
Set-ADDefaultDomainPasswordPolicy -Identity "corp.local" `
    -ComplexityEnabled $true `
    -MinPasswordLength 14 `
    -PasswordHistoryCount 24 `
    -MaxPasswordAge "90.00:00:00" `
    -MinPasswordAge "1.00:00:00" `
    -LockoutThreshold 5 `
    -LockoutDuration "00:30:00" `
    -LockoutObservationWindow "00:30:00"

# Verify changes
Get-ADDefaultDomainPasswordPolicy
```

> 📸 **Screenshot:** Password Policy settings in Group Policy Editor

![Password Policy Settings](screenshots/06-validation/Password%20Policy%20settings%20in%20Group%20Policy%20Editor.png)

### 6.2 Account Lockout Policy

**Navigate to:** Computer Configuration → Policies → Windows Settings → Security Settings → Account Policies → Account Lockout Policy

| Setting | Value | Why |
|---------|-------|-----|
| Account lockout threshold | 5 invalid attempts | Prevent brute force attacks |
| Account lockout duration | 30 minutes | Balance security and usability |
| Reset account lockout counter | 30 minutes | Time window for attempts |

> 📸 **Screenshot:** Account Lockout Policy settings

![Account Lockout Policy](screenshots/06-validation/Account%20Lockout%20Policy%20settings.png)

### 6.3 Create a Custom GPO for Enhanced Security

```powershell
# Create new GPO for security settings
New-GPO -Name "Enhanced Security Policy" | New-GPLink -Target "DC=corp,DC=local"

# Configure using GUI after creation
gpmc.msc
```

**In Group Policy Management:**
1. Right-click "Enhanced Security Policy" → Edit
2. Configure these additional settings:

**Computer Configuration → Policies → Windows Settings → Security Settings → Local Policies → Security Options:**

| Setting | Value |
|---------|-------|
| Interactive logon: Don't display last signed-in | Enabled |
| Interactive logon: Don't display username at sign-in | Enabled |
| Interactive logon: Machine inactivity limit | 900 seconds |

> 📸 **Screenshot:** Custom GPO linked to domain

![Custom GPO Linked](screenshots/06-validation/Custom%20GPO%20linked%20to%20domain.png)

### 6.4 Apply and Verify Group Policy

```powershell
# Force Group Policy update
gpupdate /force

# Verify policy application
gpresult /r

# View detailed policy results
gpresult /h C:\GPReport.html
Start-Process C:\GPReport.html
```

> 📸 **Screenshot:** GPResult showing applied policies

![GPResult Applied Policies](screenshots/06-validation/GPResult%20showing%20applied%20policies(1).png)

### ⚠️ Common Mistakes to Avoid

| Mistake | Why It's Bad | How to Avoid |
|---------|--------------|--------------|
| Weak password requirements | Easy to crack | Enforce 14+ characters |
| No lockout policy | Brute force attacks | Set 5 attempts max |
| Too short lockout duration | Frustrates users | 30 minutes is reasonable |
| Not testing policies | May lock out admins | Test in lab first |

---

## Step 7: Validate Setup and Document Results

### 🎯 Why This Step Matters
Validation ensures everything works correctly. Documentation proves your work and demonstrates professional practices to employers.

### 7.1 Validation Checklist

Run these commands and document the results:

```powershell
# ============================================
# ACTIVE DIRECTORY VALIDATION SCRIPT
# Run this on DC01 to validate your setup
# ============================================

Write-Host "=== DOMAIN CONTROLLER HEALTH ===" -ForegroundColor Cyan

# 1. Verify AD DS Services
Write-Host "`n[1] AD DS Services Status:" -ForegroundColor Yellow
Get-Service ADWS, NTDS, DNS, Netlogon, W32Time | Format-Table Name, Status, StartType

# 2. Domain Information
Write-Host "`n[2] Domain Information:" -ForegroundColor Yellow
Get-ADDomain | Select-Object Name, DomainMode, PDCEmulator, InfrastructureMaster

# 3. Forest Information
Write-Host "`n[3] Forest Information:" -ForegroundColor Yellow
Get-ADForest | Select-Object Name, ForestMode, RootDomain, SchemaMaster

# 4. Domain Controller Diagnostics
Write-Host "`n[4] DC Diagnostics (Summary):" -ForegroundColor Yellow
dcdiag /s:DC01 /q

# 5. DNS Verification
Write-Host "`n[5] DNS Resolution Test:" -ForegroundColor Yellow
Resolve-DnsName corp.local
Resolve-DnsName DC01.corp.local

# 6. SYSVOL and NETLOGON Shares
Write-Host "`n[6] Critical Shares:" -ForegroundColor Yellow
Get-SmbShare | Where-Object { $_.Name -in "SYSVOL", "NETLOGON" } | Format-Table Name, Path, ShareState

# ============================================

Write-Host "`n=== ORGANIZATIONAL STRUCTURE ===" -ForegroundColor Cyan

# 7. OU Structure
Write-Host "`n[7] Organizational Units:" -ForegroundColor Yellow
Get-ADOrganizationalUnit -Filter * | Select-Object Name, DistinguishedName | Format-Table

# 8. User Count by OU
Write-Host "`n[8] Users by Department:" -ForegroundColor Yellow
$departments = @("IT", "HR", "Finance", "Sales")
foreach ($dept in $departments) {
    $count = (Get-ADUser -Filter * -SearchBase "OU=Users,OU=$dept,OU=Departments,DC=corp,DC=local" -ErrorAction SilentlyContinue).Count
    Write-Host "  $dept : $count users"
}

# 9. All Users List
Write-Host "`n[9] All Domain Users:" -ForegroundColor Yellow
Get-ADUser -Filter * -Properties Title, Department, Enabled | 
    Select-Object Name, SamAccountName, Title, Department, Enabled | Format-Table

# 10. All Groups
Write-Host "`n[10] Security Groups:" -ForegroundColor Yellow
Get-ADGroup -Filter * -SearchBase "OU=_Groups,DC=corp,DC=local" | 
    Select-Object Name, GroupScope, GroupCategory | Format-Table

# ============================================

Write-Host "`n=== SECURITY POLICIES ===" -ForegroundColor Cyan

# 11. Password Policy
Write-Host "`n[11] Password Policy:" -ForegroundColor Yellow
Get-ADDefaultDomainPasswordPolicy | Format-List ComplexityEnabled, MinPasswordLength, PasswordHistoryCount, MaxPasswordAge, LockoutThreshold, LockoutDuration

# 12. Group Policy Objects
Write-Host "`n[12] Linked GPOs:" -ForegroundColor Yellow
Get-GPO -All | Select-Object DisplayName, GpoStatus, CreationTime | Format-Table

# ============================================

Write-Host "`n=== RBAC VERIFICATION ===" -ForegroundColor Cyan

# 13. Group Memberships
Write-Host "`n[13] Key Group Memberships:" -ForegroundColor Yellow
$groups = @("Domain Admins", "GRP_IT_Admins", "GRP_All_Employees")
foreach ($group in $groups) {
    Write-Host "  $group :" -ForegroundColor Green
    Get-ADGroupMember -Identity $group -ErrorAction SilentlyContinue | ForEach-Object { Write-Host "    - $($_.Name)" }
}

# 14. Share Permissions
Write-Host "`n[14] File Share Permissions:" -ForegroundColor Yellow
$shares = @("IT$", "HR$", "Finance$", "Public")
foreach ($share in $shares) {
    Write-Host "  Share: $share" -ForegroundColor Green
    Get-SmbShareAccess -Name $share -ErrorAction SilentlyContinue | Format-Table AccountName, AccessRight -AutoSize
}

Write-Host "`n=== VALIDATION COMPLETE ===" -ForegroundColor Cyan
Write-Host "Save this output for your documentation!" -ForegroundColor Yellow
```

> 📸 **Screenshot:** Full validation script output

![Domain Controller Health 1](screenshots/06-validation/Domain%20Control%20Health_1.png)
![Domain Controller Health 2](screenshots/06-validation/Domain%20Control%20Health_2.png)
![Users by Department](screenshots/06-validation/Users%20by%20Department.png)
![All Domain Users](screenshots/06-validation/All%20Domain%20Users.png)
![Security Groups](screenshots/06-validation/Security%20Groups.png)
![Security Policies](screenshots/06-validation/SECURITY%20POLICIES.png)
![Key Group Memberships](screenshots/06-validation/Key%20Group%20Memberships.png)
![File Share Permissions](screenshots/06-validation/File%20Share%20Permissions.png)

### 7.2 Test User Authentication

```powershell
# Test user authentication (run from a command prompt)
runas /user:CORP\john.smith cmd

# Or test specific credentials
$cred = Get-Credential -UserName "CORP\john.smith" -Message "Test Authentication"
Get-ADUser -Identity "john.smith" -Credential $cred
```

### 7.3 Export Configuration for Documentation

```powershell
# Create documentation folder
New-Item -Path "C:\ADDocumentation" -ItemType Directory -Force

# Export users to CSV
Get-ADUser -Filter * -Properties * | 
    Select-Object Name, SamAccountName, UserPrincipalName, Title, Department, Enabled, WhenCreated |
    Export-Csv -Path "C:\ADDocumentation\Users.csv" -NoTypeInformation

# Export groups to CSV
Get-ADGroup -Filter * -Properties * | 
    Select-Object Name, GroupScope, GroupCategory, Description, WhenCreated |
    Export-Csv -Path "C:\ADDocumentation\Groups.csv" -NoTypeInformation

# Export OUs to CSV
Get-ADOrganizationalUnit -Filter * -Properties * |
    Select-Object Name, DistinguishedName, WhenCreated |
    Export-Csv -Path "C:\ADDocumentation\OUs.csv" -NoTypeInformation

# Export group memberships
$groups = Get-ADGroup -Filter * -SearchBase "OU=_Groups,DC=corp,DC=local"
$memberships = foreach ($group in $groups) {
    $members = Get-ADGroupMember -Identity $group.Name -ErrorAction SilentlyContinue
    foreach ($member in $members) {
        [PSCustomObject]@{
            GroupName = $group.Name
            MemberName = $member.Name
            MemberType = $member.objectClass
        }
    }
}
$memberships | Export-Csv -Path "C:\ADDocumentation\GroupMemberships.csv" -NoTypeInformation

# Generate GP Report
Get-GPOReport -All -ReportType Html -Path "C:\ADDocumentation\GPOReport.html"

Write-Host "Documentation exported to C:\ADDocumentation\" -ForegroundColor Green
Get-ChildItem C:\ADDocumentation
```

### 7.4 Documentation Template

Create a professional report with these sections:

```markdown
# Active Directory Deployment Report
## Project: Cloud-Based Identity Management Lab

### Executive Summary
- Deployed Windows Server 2026 Domain Controller in Azure
- Configured corp.local domain with enterprise OU structure
- Implemented RBAC with security groups
- Applied security policies meeting enterprise standards

### Environment Details
| Component | Value |
|-----------|-------|
| Cloud Provider | Microsoft Azure |
| VM Name | DC01 |
| OS | Windows Server 2026 Datacenter |
| Domain Name | corp.local |
| IP Address | 172.16.0.4 |

### Users Created
[Include Users.csv data]

### Groups Created
[Include Groups.csv data]

### Security Policies Applied
- Password length: 14 characters minimum
- Password history: 24 passwords remembered
- Account lockout: 5 attempts, 30-minute lockout
- Complexity: Required

### Validation Results
[Include validation script output]

### Lessons Learned
1. Always configure static IP before AD installation
2. Document DSRM password securely
3. Use security groups for all permission assignments

### Skills Demonstrated
- Azure VM deployment and networking
- Windows Server administration
- Active Directory Domain Services
- Group Policy management
- PowerShell automation
- Security policy implementation
```

---

## 📸 Required Screenshots Checklist

All required screenshots have been captured and embedded in this documentation:

- [x] Azure Portal - Resource Group created
- [x] Azure Portal - Virtual Network configuration
- [x] Azure Portal - VM deployment complete
- [x] Azure Portal - Static IP configuration
- [x] RDP - Successful connection to server
- [x] Server Manager - AD DS role installation complete
- [x] DC Promotion - Successful promotion message
- [x] PowerShell - Get-ADDomain output
- [x] ADUC - OU structure view
- [x] ADUC - Users in departmental OUs
- [x] ADUC - Security groups created
- [x] PowerShell - Group membership verification
- [x] GPO Editor - Password Policy settings
- [x] GPO Editor - Account Lockout settings
- [x] PowerShell - Full validation script output (multiple screenshots)

---

## 🎓 Resume Entry Template

```
Cloud-Based Active Directory Deployment | Personal Project | [Month Year]
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
• Designed and deployed enterprise Active Directory infrastructure on Microsoft Azure
• Configured Windows Server 2026 as Domain Controller for corp.local domain
• Implemented RBAC using security groups following AGDLP best practices
• Created organizational unit structure mirroring enterprise hierarchy
• Applied Group Policy for password complexity (14 char) and account lockout policies
• Automated user provisioning and group management using PowerShell scripts
• Documented deployment process following enterprise change management practices

Technologies: Azure, Windows Server 2026, Active Directory, DNS, Group Policy, PowerShell
```

---

## 🧹 Cleanup (When Done)

To avoid ongoing charges:

```powershell
# Option 1: Stop VM (keeps resources, no compute charges)
# In Azure Portal: VM → Stop

# Option 2: Delete everything (complete cleanup)
# In Azure Portal: Resource Groups → rg-activedirectory-lab → Delete resource group
```

---

## 🔗 Additional Resources

- [Microsoft Learn: AD DS](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/)
- [Azure Free Account](https://azure.microsoft.com/free/)
- [Group Policy Best Practices](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices/)

---

**Congratulations!** 🎉 You've built an enterprise-grade Active Directory environment in the cloud. This project demonstrates real-world skills that employers look for in IT infrastructure and identity management roles.
