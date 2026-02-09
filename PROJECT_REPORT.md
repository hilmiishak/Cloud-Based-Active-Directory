# Cloud-Based Active Directory Deployment
## Enterprise Identity Management Project Report

---

**Project Title:** Cloud-Based Active Directory Deployment & Identity Management  
**Author:** [Your Full Name]  
**Student ID:** [Your Student ID]  
**Institution:** Universiti Sains Islam Malaysia  
**Date:** February 2026  

---

## Executive Summary

This project demonstrates the design, deployment, and configuration of an enterprise-grade Active Directory infrastructure hosted on Microsoft Azure. The implementation showcases cloud computing skills, Windows Server administration, identity management, and security policy enforcement aligned with industry best practices.

### Key Deliverables

| Deliverable | Status |
|-------------|--------|
| Azure VM Deployment | ✅ Complete |
| AD DS Installation | ✅ Complete |
| Domain Controller Configuration | ✅ Complete |
| OU Structure Design | ✅ Complete |
| User & Group Creation | ✅ Complete |
| RBAC Implementation | ✅ Complete |
| Security Policies | ✅ Complete |
| Validation & Testing | ✅ Complete |

### Technologies Used

- **Cloud Platform:** Microsoft Azure
- **Operating System:** Windows Server 2026 Datacenter
- **Directory Service:** Active Directory Domain Services
- **Scripting:** PowerShell 5.1
- **Security:** Group Policy, RBAC, AGDLP Methodology

---

## 1. Introduction

### 1.1 Project Background

Active Directory is the cornerstone of enterprise identity management, serving as the centralized authentication and authorization platform for Windows-based networks. With organizations increasingly adopting cloud infrastructure, the ability to deploy and manage AD in cloud environments is a critical skill for IT professionals.

### 1.2 Objectives

1. Deploy Windows Server 2026 virtual machine in Microsoft Azure
2. Install and configure Active Directory Domain Services
3. Promote the server to a Domain Controller for a new forest
4. Design and implement an enterprise organizational unit structure
5. Create users, groups, and role-based access controls
6. Configure security policies for password and account protection
7. Validate the deployment and document the results

### 1.3 Scope

This project covers:
- Single-domain, single-site Active Directory deployment
- Cloud-based infrastructure (Azure IaaS)
- Core identity management functions
- Basic security policy implementation

Out of scope:
- Multi-domain forests
- Hybrid identity (Azure AD Connect)
- Advanced Group Policy configurations
- High availability / disaster recovery

---

## 2. Architecture Design

### 2.1 Network Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                        AZURE CLOUD                               │
│  ┌───────────────────────────────────────────────────────────┐  │
│  │            Virtual Network: 172.16.0.0/16                   │  │
│  │                                                           │  │
│  │   ┌─────────────────────────────────────────────────────┐   │  │
│  │   │         Subnet: 172.16.0.0/24                        │   │  │
│  │   │                                                     │   │  │
│  │   │   ┌───────────────────────────────────────────┐     │   │  │
│  │   │   │      DC01 (Windows Server 2026)           │     │   │  │
│  │   │   │      IP: 172.16.0.4                       │     │   │  │
│  │   │   │      Role: Domain Controller              │     │   │  │
│  │   │   │      Domain: corp.local                   │     │   │  │
│  │   │   └───────────────────────────────────────────┘     │   │  │
│  │   │                                                     │   │  │
│  │   └─────────────────────────────────────────────────────┘   │  │
│  │                                                           │  │
│  │   NSG Rules:                                              │  │
│  │   • Allow RDP (3389) from admin IP only                   │  │
│  │   • Allow internal subnet traffic                         │  │
│  │   • Deny all other inbound                                │  │
│  └───────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────┘
```

### 2.2 Active Directory Logical Structure

```
Forest: corp.local
│
└── Domain: corp.local
    │
    ├── OU: _Admin
    │   └── Administrative user accounts
    │
    ├── OU: _Groups
    │   ├── Department groups (Global)
    │   ├── Role-based groups (Global)
    │   └── Resource access groups (Domain Local)
    │
    ├── OU: _Workstations
    │   └── Client computer accounts
    │
    └── OU: Departments
        ├── OU: IT
        │   ├── OU: Users
        │   └── OU: Computers
        ├── OU: HR
        │   ├── OU: Users
        │   └── OU: Computers
        ├── OU: Finance
        │   ├── OU: Users
        │   └── OU: Computers
        └── OU: Sales
            ├── OU: Users
            └── OU: Computers
```

---

## 3. Implementation

### 3.1 Azure Infrastructure Setup

**Resource Group:** rg-activedirectory-lab

| Resource | Configuration |
|----------|---------------|
| Virtual Network | vnet-ad-lab (172.16.0.0/16) |
| Subnet | snet-domain-controllers (172.16.0.0/24) |
| Network Security Group | nsg-dc01 |
| Public IP | pip-dc01 (for RDP access) |
| Virtual Machine | DC01 (Standard_B2s) |

**Evidence:** [Reference screenshots 1.1 - 1.7]

### 3.2 Windows Server Configuration

| Setting | Value |
|---------|-------|
| Computer Name | DC01 |
| Private IP | 172.16.0.4 (Static) |
| Primary DNS | 172.16.0.4 (Self) |
| Secondary DNS | 8.8.8.8 |

**Commands Used:**
```powershell
Rename-Computer -NewName "DC01" -Restart
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses "172.16.0.4","8.8.8.8"
```

### 3.3 AD DS Installation

**Role Installation:**
```powershell
Install-WindowsFeature -Name AD-Domain-Services -IncludeManagementTools
```

**Evidence:** [Reference screenshots 2.1 - 2.5]

### 3.4 Domain Controller Promotion

**Promotion Command:**
```powershell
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

**Evidence:** [Reference screenshots 3.1 - 3.7]

### 3.5 Organizational Unit Structure

| OU Path | Purpose |
|---------|---------|
| OU=_Admin,DC=corp,DC=local | Administrative accounts |
| OU=_Groups,DC=corp,DC=local | Security groups |
| OU=_Workstations,DC=corp,DC=local | Computer accounts |
| OU=Departments,DC=corp,DC=local | Departmental hierarchy |

**Sub-OUs created for each department:** IT, HR, Finance, Sales  
**Each department contains:** Users OU, Computers OU

### 3.6 Users Created

| User | Department | Title | Groups |
|------|------------|-------|--------|
| john.smith | IT | IT Administrator | GRP_IT_Admins, GRP_IT_Department |
| sarah.johnson | IT | Help Desk Technician | GRP_Help_Desk, GRP_IT_Department |
| emily.davis | HR | HR Manager | GRP_HR_Managers, GRP_HR_Department |
| michael.brown | HR | HR Specialist | GRP_HR_Department |
| david.wilson | Finance | Finance Manager | GRP_Finance_Managers, GRP_Finance_Department |
| lisa.anderson | Sales | Sales Manager | GRP_Sales_Managers, GRP_Sales_Department |
| admin.jsmith | IT | Domain Administrator | Domain Admins, GRP_IT_Admins |

### 3.7 Security Groups Created

**Global Groups (Role-Based):**
| Group Name | Description | Members |
|------------|-------------|---------|
| GRP_IT_Admins | IT Administrators | john.smith, admin.jsmith |
| GRP_Help_Desk | Help Desk Staff | sarah.johnson |
| GRP_HR_Managers | HR Management | emily.davis |
| GRP_Finance_Managers | Finance Management | david.wilson |
| GRP_All_Employees | All Staff | All users |

**Domain Local Groups (Resource Access):**
| Group Name | Permission | Nested Group |
|------------|------------|--------------|
| DL_Share_IT_FullControl | Full Control | GRP_IT_Admins |
| DL_Share_HR_FullControl | Full Control | GRP_HR_Managers |
| DL_Share_Finance_FullControl | Full Control | GRP_Finance_Managers |
| DL_Share_Public_ReadOnly | Read Only | GRP_All_Employees |

---

## 4. Security Configuration

### 4.1 Password Policy

| Setting | Value | Justification |
|---------|-------|---------------|
| Minimum Length | 14 characters | NIST 800-63 recommendation |
| Complexity | Enabled | Prevents dictionary attacks |
| History | 24 passwords | Prevents password reuse |
| Maximum Age | 90 days | Limits credential exposure |
| Minimum Age | 1 day | Prevents rapid cycling |

### 4.2 Account Lockout Policy

| Setting | Value | Justification |
|---------|-------|---------------|
| Lockout Threshold | 5 attempts | Stops brute force attacks |
| Lockout Duration | 30 minutes | Balance security/usability |
| Reset Counter | 30 minutes | Reasonable observation window |

### 4.3 Additional Security Measures

- Interactive logon: Don't display last username
- Machine inactivity limit: 900 seconds (15 minutes)
- LAN Manager hash storage: Disabled
- Administrator account: Renamed

---

## 5. Validation Results

### 5.1 Service Health

| Service | Status |
|---------|--------|
| NTDS (AD DS) | ✅ Running |
| ADWS (AD Web Services) | ✅ Running |
| DNS Server | ✅ Running |
| Netlogon | ✅ Running |
| W32Time | ✅ Running |

### 5.2 DCDiag Results

```
Directory Server Diagnosis

Performing initial setup:
   Done gathering initial info.

Doing initial required tests
   Testing server: Default-First-Site-Name\DC01
      Starting test: Connectivity
         ......................... DC01 passed test Connectivity

Doing primary tests
   Testing server: Default-First-Site-Name\DC01
      Starting test: Advertising
         ......................... DC01 passed test Advertising
      Starting test: FrsEvent
         ......................... DC01 passed test FrsEvent
      Starting test: DFSREvent
         ......................... DC01 passed test DFSREvent
      Starting test: SysVolCheck
         ......................... DC01 passed test SysVolCheck
      Starting test: KccEvent
         ......................... DC01 passed test KccEvent
      Starting test: KnowsOfRoleHolders
         ......................... DC01 passed test KnowsOfRoleHolders
      Starting test: MachineAccount
         ......................... DC01 passed test MachineAccount
      Starting test: NCSecDesc
         ......................... DC01 passed test NCSecDesc
      Starting test: NetLogons
         ......................... DC01 passed test NetLogons
      Starting test: ObjectsReplicated
         ......................... DC01 passed test ObjectsReplicated
      Starting test: Replications
         ......................... DC01 passed test Replications
      Starting test: RidManager
         ......................... DC01 passed test RidManager
      Starting test: Services
         ......................... DC01 passed test Services
      Starting test: SystemLog
         ......................... DC01 passed test SystemLog
      Starting test: VerifyReferences
         ......................... DC01 passed test VerifyReferences
```

### 5.3 DNS Verification

| Record | Status |
|--------|--------|
| corp.local (A) | ✅ Resolves to 172.16.0.4 |
| DC01.corp.local (A) | ✅ Resolves to 172.16.0.4 |
| _ldap._tcp.corp.local (SRV) | ✅ Points to DC01 |
| _kerberos._tcp.corp.local (SRV) | ✅ Points to DC01 |
| _gc._tcp.corp.local (SRV) | ✅ Points to DC01 |

### 5.4 Authentication Test

User authentication validated successfully for all created accounts.

---

## 6. Challenges and Solutions

| Challenge | Root Cause | Solution |
|-----------|------------|----------|
| DC promotion failed initially | DNS pointing to external server | Configured DNS to 172.16.0.4 before promotion |
| Cannot RDP after NSG change | NSG rule too restrictive | Added rule allowing RDP from specific IP |
| User couldn't log in | Account created but disabled | Set -Enabled $true during creation |

---

## 7. Lessons Learned

1. **Pre-requisites Matter:** Static IP and proper DNS configuration are essential before AD DS installation

2. **AGDLP Best Practice:** Using the Account→Global→Domain Local→Permission model simplifies access management

3. **Security by Default:** Implementing strong password policies from the start prevents security debt

4. **Documentation is Critical:** Thorough documentation enables troubleshooting and knowledge transfer

5. **PowerShell Automation:** Scripts ensure consistent, repeatable deployments and reduce human error

---

## 8. Skills Demonstrated

| Skill Category | Specific Skills |
|----------------|-----------------|
| Cloud Computing | Azure VM deployment, Virtual Networking, NSG configuration |
| Windows Server | Installation, Configuration, Role management |
| Active Directory | Forest/Domain creation, OU design, User/Group management |
| Security | Password policies, Account lockout, RBAC implementation |
| Scripting | PowerShell automation, Bulk operations |
| Documentation | Technical writing, Process documentation |

---

## 9. Future Improvements

1. **Redundancy:** Add a second Domain Controller for high availability
2. **Hybrid Identity:** Implement Azure AD Connect for cloud integration
3. **Advanced GPO:** Configure detailed security baselines
4. **Monitoring:** Set up Azure Monitor for DC health alerts
5. **Backup:** Implement Azure Backup for AD recovery scenarios

---

## 10. Conclusion

This project successfully achieved all defined objectives. The deployed Active Directory infrastructure demonstrates enterprise-grade identity management practices including:

- Cloud-based infrastructure deployment
- Proper organizational structure design
- Role-based access control implementation
- Security policy enforcement

The skills and knowledge gained from this project are directly applicable to real-world enterprise environments and prepare the foundation for more advanced identity and access management scenarios.

---

## Appendices

### Appendix A: PowerShell Scripts
Located in `/scripts` folder:
- 01-Configure-Network.ps1
- 02-Install-ADDS.ps1
- 03-Promote-DC.ps1
- 04-Create-Structure.ps1
- 05-Configure-Security.ps1
- 06-Validate-Setup.ps1

### Appendix B: Exported Data
Located in `/exports` folder:
- Users.csv
- Groups.csv
- OUs.csv
- GroupMemberships.csv
- GPOReport.html
- DCDiag_Report.txt

### Appendix C: Screenshots
Located in `/screenshots` folder, organized by implementation phase.

---

**End of Report**
