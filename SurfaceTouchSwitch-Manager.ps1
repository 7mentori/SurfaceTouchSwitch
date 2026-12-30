# Surface Touch Switch Manager - Windows PowerShell 5.1
. (Join-Path $PSScriptRoot 'Localization.ps1')
Initialize-STSLocalization
function Stop-ExistingTrayProcess {
    try {
        $currentProcessId = $PID
        Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" -ErrorAction SilentlyContinue |
            Where-Object {
                $_.ProcessId -ne $currentProcessId -and
                $_.CommandLine -match '(?i)(?:^|\s)-File\s+"?[^"]*\\TouchSwitch\.ps1"?(?:\s|$)'
            } |
            ForEach-Object {
                Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue
            }
    } catch {
        # Scheduled-task stop is still attempted by the caller.
    }
}
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()
$installDir = Join-Path $env:LOCALAPPDATA 'Programs\SurfaceTouchSwitch'
$taskName = 'SurfaceTouchSwitch'
$selected = Get-STSSelectedLanguage
$form = New-Object System.Windows.Forms.Form
$form.Text = Get-STSString 'manager_title'
$form.Size = New-Object System.Drawing.Size(500,340)
$form.StartPosition = 'CenterScreen'
$form.FormBorderStyle = 'FixedDialog'
$form.MaximizeBox = $false
$form.Font = New-Object System.Drawing.Font('Segoe UI',9)
$header = New-Object System.Windows.Forms.Label
$header.Text = 'Surface Touch Switch'
$header.Font = New-Object System.Drawing.Font('Segoe UI Semibold',16)
$header.Location = New-Object System.Drawing.Point(22,15)
$header.AutoSize = $true
$form.Controls.Add($header)
$status = New-Object System.Windows.Forms.Label
$status.Location = New-Object System.Drawing.Point(24,55)
$status.Size = New-Object System.Drawing.Size(445,28)
$form.Controls.Add($status)
$path = New-Object System.Windows.Forms.Label
$path.Location = New-Object System.Drawing.Point(24,84)
$path.Size = New-Object System.Drawing.Size(445,38)
$path.Text = (Get-STSString 'install_path') + "`r`n$installDir"
$form.Controls.Add($path)
$langLabel = New-Object System.Windows.Forms.Label
$langLabel.Location = New-Object System.Drawing.Point(24,132)
$langLabel.Size = New-Object System.Drawing.Size(110,24)
$langLabel.Text = Get-STSString 'language'
$form.Controls.Add($langLabel)
$langBox = New-Object System.Windows.Forms.ComboBox
$langBox.Location = New-Object System.Drawing.Point(140,128)
$langBox.Size = New-Object System.Drawing.Size(210,26)
$langBox.DropDownStyle = 'DropDownList'
$languages = @(Get-STSAvailableLanguages)
foreach ($item in $languages) { [void]$langBox.Items.Add($item.Name) }
$codes = @($languages | ForEach-Object { $_.Code })
$idx = [array]::IndexOf($codes, $selected); if ($idx -lt 0) { $idx = 0 }
$langBox.SelectedIndex = $idx
$form.Controls.Add($langBox)
$installButton = New-Object System.Windows.Forms.Button
$installButton.Text = Get-STSString 'install_update'; $installButton.Location = New-Object System.Drawing.Point(24,180); $installButton.Size = New-Object System.Drawing.Size(205,38)
$removeButton = New-Object System.Windows.Forms.Button
$removeButton.Text = Get-STSString 'uninstall'; $removeButton.Location = New-Object System.Drawing.Point(245,180); $removeButton.Size = New-Object System.Drawing.Size(205,38)
$runButton = New-Object System.Windows.Forms.Button
$runButton.Text = Get-STSString 'run'; $runButton.Location = New-Object System.Drawing.Point(24,228); $runButton.Size = New-Object System.Drawing.Size(205,38)
$stopButton = New-Object System.Windows.Forms.Button
$stopButton.Text = Get-STSString 'stop'; $stopButton.Location = New-Object System.Drawing.Point(245,228); $stopButton.Size = New-Object System.Drawing.Size(205,38)
$applyButton = New-Object System.Windows.Forms.Button
$applyButton.Text = Get-STSString 'save_language'; $applyButton.Location = New-Object System.Drawing.Point(365,126); $applyButton.Size = New-Object System.Drawing.Size(105,28)
function Refresh-ManagerStatus {
    $t = Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue
    $ok = (Test-Path (Join-Path $installDir 'TouchSwitch.ps1')) -and ($null -ne $t)
    $status.Text = if ($ok) { Get-STSString 'status_installed' } else { Get-STSString 'status_missing' }
    $installButton.Enabled = $true; $removeButton.Enabled = $ok; $runButton.Enabled = $ok; $stopButton.Enabled = $ok
}
function Invoke-ElevatedScript([string]$ScriptPath,[string]$ExtraArgs='') {
    if (-not (Test-Path -LiteralPath $ScriptPath)) { [System.Windows.Forms.MessageBox]::Show(((Get-STSString 'not_found') + $ScriptPath),'Surface Touch Switch') | Out-Null; return }
    $ps = Join-Path $PSHOME 'powershell.exe'
    $args = '-NoLogo -NoProfile -ExecutionPolicy Bypass -File "' + $ScriptPath + '" ' + $ExtraArgs
    $p = Start-Process -FilePath $ps -ArgumentList $args -Verb RunAs -Wait -PassThru
    if ($p.ExitCode -ne 0) { [System.Windows.Forms.MessageBox]::Show(((Get-STSString 'operation_failed') + ' ' + $p.ExitCode),'Surface Touch Switch') | Out-Null }
    Refresh-ManagerStatus
}
$installButton.Add_Click({
    $code = $codes[$langBox.SelectedIndex]
    Invoke-ElevatedScript (Join-Path $PSScriptRoot 'Install-TouchSwitch.ps1') ('-Language ' + $code)
})
$removeButton.Add_Click({
    $answer = [System.Windows.Forms.MessageBox]::Show((Get-STSString 'confirm_remove'),'Surface Touch Switch','YesNo','Question')
    if ($answer -eq 'Yes') { Invoke-ElevatedScript (Join-Path $PSScriptRoot 'Uninstall-TouchSwitch.ps1') }
})
$runButton.Add_Click({
    $exe = Join-Path $PSHOME 'powershell.exe'; $script = Join-Path $installDir 'TouchSwitch.ps1'
    Start-Process $exe -ArgumentList ('-NoLogo -NoProfile -STA -ExecutionPolicy Bypass -WindowStyle Hidden -File "'+$script+'"')
})
$stopButton.Add_Click({
    Stop-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue
    Stop-ExistingTrayProcess
})
$applyButton.Add_Click({
    $code = $codes[$langBox.SelectedIndex]
    try {
        Set-STSSelectedLanguage $code

        # Restart the tray process so its notifications/menu use the new locale.
        if (Test-Path (Join-Path $installDir 'TouchSwitch.ps1')) {
            Stop-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue
            Stop-ExistingTrayProcess
            Start-ScheduledTask -TaskName $taskName -ErrorAction Stop
        }

        # Reload the selected locale for the confirmation dialog, then reopen
        # this manager from the installed copy (or the portable copy on first run).
        Initialize-STSLocalization -Requested $code
        [System.Windows.Forms.MessageBox]::Show((Get-STSString 'language_saved'),'Surface Touch Switch','OK','Information') | Out-Null

        $managerPath = Join-Path $installDir 'SurfaceTouchSwitch-Manager.ps1'
        if (-not (Test-Path -LiteralPath $managerPath)) { $managerPath = $PSCommandPath }
        if ([string]::IsNullOrWhiteSpace($managerPath) -or -not (Test-Path -LiteralPath $managerPath)) {
            throw 'The manager script could not be located for restart.'
        }
        $psExe = Join-Path $PSHOME 'powershell.exe'
        $restartArgs = '-NoLogo -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "' + $managerPath + '"'
        Start-Process -FilePath $psExe -ArgumentList $restartArgs | Out-Null
        $form.Close()
    }
    catch {
        [System.Windows.Forms.MessageBox]::Show(((Get-STSString 'operation_failed') + ' ' + $_.Exception.Message),'Surface Touch Switch','OK','Error') | Out-Null
    }
})
$form.Controls.AddRange(@($installButton,$removeButton,$runButton,$stopButton,$applyButton))
Refresh-ManagerStatus
[void]$form.ShowDialog()
