# =====================================================================
# BitLocker Control - GUI (WinForms)
# Windows 10 / 11 | Physical PC & VM
# =====================================================================

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$isAdmin = ([Security.Principal.WindowsPrincipal] `
    [Security.Principal.WindowsIdentity]::GetCurrent()
).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    [System.Windows.Forms.MessageBox]::Show("Run as Administrator.","BitLocker Control")
    exit 1
}

$form = New-Object System.Windows.Forms.Form
$form.Text = "BitLocker Control"
$form.Size = '600,400'

$btnEnable  = New-Object System.Windows.Forms.Button
$btnDisable = New-Object System.Windows.Forms.Button
$btnStatus  = New-Object System.Windows.Forms.Button

$btnEnable.Text  = "Enable BitLocker"
$btnDisable.Text = "Disable BitLocker"
$btnStatus.Text  = "Status"

$btnEnable.Location  = '30,30'
$btnDisable.Location = '30,90'
$btnStatus.Location  = '30,150'

$form.Controls.AddRange(@($btnEnable,$btnDisable,$btnStatus))

$drive = (Get-CimInstance Win32_OperatingSystem).SystemDrive

$btnEnable.Add_Click({
    manage-bde -on $drive -RecoveryPassword | Out-Null
    [System.Windows.Forms.MessageBox]::Show("BitLocker enabled.","Done")
})

$btnDisable.Add_Click({
    manage-bde -off $drive | Out-Null
    [System.Windows.Forms.MessageBox]::Show("BitLocker disabled.","Done")
})

$btnStatus.Add_Click({
    $s = manage-bde -status $drive
    [System.Windows.Forms.MessageBox]::Show(($s -join "`r`n"),"Status")
})

$form.ShowDialog() | Out-Null
