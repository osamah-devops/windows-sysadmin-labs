# Windows System Administration Labs (PowerShell)

![Labs](https://img.shields.io/badge/labs-12-blue) ![Focus](https://img.shields.io/badge/focus-production%20patterns-success) ![License](https://img.shields.io/badge/license-MIT-green)

> Production Windows administration with PowerShell — local and Active Directory identity, SMB/NTFS, services and scheduled tasks, firewall, event-log monitoring, reusable modules and remoting across servers.

*Administer Windows and Active Directory environments. Each lab is a realistic scenario you work end to end. Labs only — no book or course material.*

## Skills demonstrated

- PowerShell for admins: objects, pipeline, filtering, providers
- Identity: local users/groups and Active Directory (OUs, users, groups) via RSAT
- File services: SMB shares and NTFS/share permission modeling
- Services, scheduled tasks, Defender Firewall and registry management
- Event-log querying/monitoring and software management (winget/PSGallery)
- Reusable script modules (.psm1/.psd1) and PowerShell Remoting (WinRM)

## Tech & tools

`Windows Server` `PowerShell` `Active Directory` `WinRM` `SMB/NTFS` `NetSecurity`

## Labs (12)

| # | Lab | Focus |
| --- | --- | --- |
| 01 | [`lab-01-powershell-fundamentals`](lab-01-powershell-fundamentals/) | PowerShell Fundamentals for Admins |
| 02 | [`lab-02-local-users-groups`](lab-02-local-users-groups/) | Local Users & Groups + Password Policy |
| 03 | [`lab-03-active-directory-basics`](lab-03-active-directory-basics/) | Active Directory Basics |
| 04 | [`lab-04-smb-shares-ntfs`](lab-04-smb-shares-ntfs/) | SMB File Shares & NTFS Permissions |
| 05 | [`lab-05-services-scheduled-tasks`](lab-05-services-scheduled-tasks/) | Services & Scheduled Tasks |
| 06 | [`lab-06-networking-firewall`](lab-06-networking-firewall/) | Windows Networking & Defender Firewall |
| 07 | [`lab-07-registry-management`](lab-07-registry-management/) | Registry Management |
| 08 | [`lab-08-event-logs-monitoring`](lab-08-event-logs-monitoring/) | Event Logs & Monitoring |
| 09 | [`lab-09-software-management`](lab-09-software-management/) | Software Management |
| 10 | [`lab-10-local-group-policy`](lab-10-local-group-policy/) | Local Security Policy Baseline |
| 11 | [`lab-11-script-module`](lab-11-script-module/) | Reusable Functions & a Script Module |
| 12 | [`lab-12-powershell-remoting`](lab-12-powershell-remoting/) | PowerShell Remoting (WinRM) |

## How to use

Each lab folder is self-contained with its own `README.md` (scenario, steps, verification and skills). Clone and work any lab independently:

```bash
git clone https://github.com/osamah-devops/windows-sysadmin-labs.git
cd windows-sysadmin-labs/lab-01-powershell-fundamentals
```

## About

Built by **Osamah Neamah** — DevOps & Cloud Engineer. More work at [github.com/osamah-devops](https://github.com/osamah-devops).
