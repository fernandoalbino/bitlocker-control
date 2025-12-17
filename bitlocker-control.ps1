# =====================================================================
# BitLocker Control - Unified CLI/TUI (FINAL)
# Windows 10 / 11 | Physical PC & VM
#
# DESIGN DECISION:
# - CLI/TUI only (no GUI)
# - Fully compatible with `irm <url> | iex`
# - Explicit control, automation-friendly, VM-safe
# =====================================================================

[CmdletBinding()]
param(
    [string]$Mode,
    [switch]$Force
)

# ---------------------------
# Admin check
# ---------------------------
$isAdmin = ([Security.Principal.WindowsPrincipal] `
    [Security.Principal.WindowsIdentity]::GetCurrent()
).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    Write-Host "[ERROR] Run this script as Administrator." -ForegroundColor Red
    exit 1
}

# ---------------------------
# Logging
# ---------------------------
$BaseDir = Join-Path $env:ProgramData "BitLocker-Control"
$LogDir  = Join-Path $BaseDir "logs"
New-Item -ItemType Directory -Path $LogDir -Force | Out-Null
$Stamp   = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
$LogFile = Join-Path $LogDir "bitlocker-control-$Stamp.log"

function Log {
    param([string]$Msg,[string]$Lvl="INFO")
    $ts = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    Add-Content -Path $LogFile -Value "[$ts][$Lvl] $Msg"
    $c = @{INFO="Cyan";OK="Green";WARN="Yellow";ERROR="Red"}[$Lvl]
    Write-Host "[$Lvl] $Msg" -ForegroundColor $c
}

# ---------------------------
# Helpers
# ---------------------------
function Get-SystemDrive {
    try { (Get-CimInstance Win32_OperatingSystem).SystemDrive }
    catch { $env:SystemDrive }
}

function Confirm {
    param([string]$Text)
    if ($Force) { Log "Confirmation bypassed (-Force)." "WARN"; return $true }
    Write-Host ""
    Write-Host "ACTION: $Text" -ForegroundColor Yellow
    $ans = Read-Host "Type YES to continue"
    if ($ans -ne "YES") {
        Log "Aborted by user." "WARN"
        return $false
    }
    return $true
}

$Drive = Get-SystemDrive
Log "Detected system drive: $Drive"

# ---------------------------
# Core actions
# ---------------------------
function Enable-BL {
    if (-not (Confirm "ENABLE BitLocker on $Drive (new recovery key will be generated)")) { return }
    $rkDir = "$env:ProgramData\BitLocker-Recovery"
    New-Item -ItemType Directory -Path $rkDir -Force | Out-Null
    manage-bde -on $Drive -RecoveryPassword | Out-Null
    manage-bde -protectors -get $Drive > "$rkDir\recovery-key-$Stamp.txt"
    Log "BitLocker enabled. Recovery key exported." "OK"
}

function Disable-BL {
    if (-not (Confirm "DISABLE BitLocker / Device Encryption on $Drive")) { return }
    manage-bde -off $Drive | Out-Null
    manage-bde -protectors -delete $Drive -type all | Out-Null
    reg add "HKLM\SYSTEM\CurrentControlSet\Control\BitLocker" /v PreventDeviceEncryption /t REG_DWORD /d 1 /f | Out-Null
    Log "BitLocker disabled and auto-encryption blocked." "OK"
}

function Status-BL {
    manage-bde -status $Drive
}

# ---------------------------
# Mode handling (CLI automation)
# ---------------------------
$valid = @("enable","disable","status","test")

if ($Mode -and ($valid -notcontains $Mode)) {
    Log "Invalid mode '$Mode'. Valid: $($valid -join ', ')" "ERROR"
    exit 1
}

if ($Mode) {
    switch ($Mode) {
        "enable"  { Enable-BL }
        "disable" { Disable-BL }
        "status"  { Status-BL }
        "test"    { Enable-BL; Start-Sleep 3; Disable-BL }
    }
    exit 0
}

# ---------------------------
# Interactive menu (FINAL)
# ---------------------------
$running = $true

while ($running) {
    Clear-Host
    Write-Host "=====================================" -ForegroundColor Cyan
    Write-Host "      BitLocker Control (CLI)" -ForegroundColor Cyan
    Write-Host "=====================================" -ForegroundColor Cyan
    Write-Host "System drive: $Drive"
    Write-Host ""
    Write-Host "1) Enable BitLocker"
    Write-Host "2) Disable BitLocker"
    Write-Host "3) Test (Enable -> Disable)"
    Write-Host "4) Status"
    Write-Host "0) Exit"
    $c = Read-Host "Select"

    switch ($c) {
        "1" { Enable-BL; Read-Host "ENTER to continue" }
        "2" { Disable-BL; Read-Host "ENTER to continue" }
        "3" { Enable-BL; Start-Sleep 3; Disable-BL; Read-Host "ENTER to continue" }
        "4" { Status-BL; Read-Host "ENTER to continue" }
        "0" {
            Log "Exit selected by user."
            $running = $false
        }
    }
}

exit 0
