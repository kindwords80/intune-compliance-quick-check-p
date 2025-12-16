# Intune Compliance Quick Check (PowerShell)

PowerShell-based tool to quickly assess Windows device compliance in enterprise environments.

## What this script checks
- BitLocker encryption status
- Microsoft Defender antivirus and real-time protection
- Windows Firewall profiles (Domain, Private, Public)
- TPM availability and readiness
- Windows OS version and build
- Last boot time and system uptime

## How to run
1. Download or clone the repository
2. Open PowerShell as Administrator
3. Run the script:

```powershell
.\Check-Compliance.ps1
