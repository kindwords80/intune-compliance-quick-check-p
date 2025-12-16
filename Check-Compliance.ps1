param(
  [string]$OutputPath = ".\output\compliance_report.csv"
)

function Get-SafeDate($dt) {
  if ($null -eq $dt) { return $null }
  return (Get-Date $dt -Format "yyyy-MM-dd HH:mm:ss")
}

# Ensure output folder exists
$dir = Split-Path -Parent $OutputPath
if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null }

$os = Get-CimInstance Win32_OperatingSystem
$lastBoot = $os.LastBootUpTime
$uptime = (New-TimeSpan -Start $lastBoot -End (Get-Date))

# BitLocker
$bitlocker = "Unknown"
try {
  $bl = Get-BitLockerVolume -MountPoint $env:SystemDrive -ErrorAction Stop
  $bitlocker = $bl.ProtectionStatus  # 0 Off, 1 On
} catch { }

# Defender (if available)
$defStatus = "Unknown"
$defRealTime = "Unknown"
try {
  $mp = Get-MpComputerStatus -ErrorAction Stop
  $defStatus = if ($mp.AntivirusEnabled) { "Enabled" } else { "Disabled" }
  $defRealTime = if ($mp.RealTimeProtectionEnabled) { "Enabled" } else { "Disabled" }
} catch { }

# Firewall
$fwDomain = "Unknown"; $fwPrivate = "Unknown"; $fwPublic = "Unknown"
try {
  $profiles = Get-NetFirewallProfile -ErrorAction Stop
  $fwDomain  = ($profiles | Where-Object Name -eq "Domain").Enabled
  $fwPrivate = ($profiles | Where-Object Name -eq "Private").Enabled
  $fwPublic  = ($profiles | Where-Object Name -eq "Public").Enabled
} catch { }

# TPM
$tpmPresent = "Unknown"; $tpmReady = "Unknown"
try {
  $tpm = Get-Tpm -ErrorAction Stop
  $tpmPresent = $tpm.TpmPresent
  $tpmReady = $tpm.TpmReady
} catch { }

$result = [PSCustomObject]@{
  Timestamp            = (Get-Date -Format "yyyy-MM-dd HH:mm:ss")
  ComputerName         = $env:COMPUTERNAME
  LoggedOnUser         = $env:USERNAME
  OS_Caption           = $os.Caption
  OS_Version           = $os.Version
  OS_BuildNumber       = $os.BuildNumber
  LastBootTime         = (Get-SafeDate $lastBoot)
  Uptime_Days          = [Math]::Round($uptime.TotalDays, 2)
  BitLocker_Protection = $bitlocker
  Defender_Antivirus   = $defStatus
  Defender_RealTime    = $defRealTime
  Firewall_Domain      = $fwDomain
  Firewall_Private     = $fwPrivate
  Firewall_Public      = $fwPublic
  TPM_Present          = $tpmPresent
  TPM_Ready            = $tpmReady
}

Write-Host "=== Intune Compliance Quick Check ==="
$result | Format-List

# Export CSV (append-safe)
if (-not (Test-Path $OutputPath)) {
  $result | Export-Csv -Path $OutputPath -NoTypeInformation
} else {
  $result | Export-Csv -Path $OutputPath -NoTypeInformation -Append
}

Write-Host "`nSaved: $OutputPath"
