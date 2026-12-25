[CmdletBinding()]
param(
    [string]$VaultPath = "",
    [ValidateSet("Weekly", "Daily")]
    [string]$Frequency = "Weekly",
    [string]$DayOfWeek = "Sunday",
    [string]$Time = "09:00",
    [string]$TaskName = "Karsa-AutoUpdate",
    [switch]$Unregister
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if ($Unregister) {
    $existing = Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue
    if ($existing) {
        Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false
        Write-Host "[OK] Scheduled task '$TaskName' removed." -ForegroundColor Green
    } else {
        Write-Host "[INFO] Scheduled task '$TaskName' not found." -ForegroundColor Gray
    }
    exit 0
}

if (-not $VaultPath) {
    $VaultPath = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
}
$resolvedVault = (Resolve-Path -LiteralPath $VaultPath).Path
$updaterScript = Join-Path $resolvedVault "5. Sistem\3. Otomasi\Update-KarsaSkills.ps1"
if (-not (Test-Path -LiteralPath $updaterScript)) {
    Write-Error "Update-KarsaSkills.ps1 not found at $updaterScript"
    exit 1
}

$argList = "-NoProfile -NonInteractive -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$updaterScript`" -VaultPath `"$resolvedVault`""
$action = New-ScheduledTaskAction -Execute "powershell.exe" -Argument $argList -WorkingDirectory $resolvedVault

if ($Frequency -eq "Daily") {
    $trigger = New-ScheduledTaskTrigger -Daily -At $Time
} else {
    $trigger = New-ScheduledTaskTrigger -Weekly -DaysOfWeek $DayOfWeek -At $Time
}

$settings = New-ScheduledTaskSettingsSet `
    -AllowStartIfOnBatteries `
    -DontStopIfGoingOnBatteries `
    -StartWhenAvailable `
    -ExecutionTimeLimit (New-TimeSpan -Minutes 15) `
    -MultipleInstances IgnoreNew

Register-ScheduledTask `
    -TaskName $TaskName `
    -Action $action `
    -Trigger $trigger `
    -Settings $settings `
    -Description "Karsa automatic upstream skills, reference docs, and companion CLI updater." `
    -Force | Out-Null

$task = Get-ScheduledTask -TaskName $TaskName
Write-Host "[PASS] Scheduled Task '$TaskName' registered (State=$($task.State), $Frequency @ $Time)." -ForegroundColor Green
exit 0
