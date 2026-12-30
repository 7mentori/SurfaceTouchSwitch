#requires -Version 5.1
# Surface Touch Switch v2.0.3
# Real device control via Windows PnP device enable/disable APIs.
# Windows PowerShell 5.1 + WinForms; no third-party packages required.

$ErrorActionPreference = 'Stop'

$script:Targets = @()
$script:Mutex = $null
$script:HasMutex = $false
$script:NotifyIcon = $null
$script:Timer = $null
$script:ContextMenu = $null
$script:StateItem = $null
$script:EnableItem = $null
$script:DisableItem = $null
$script:OnIcon = $null
$script:OffIcon = $null
$script:MixedIcon = $null
$script:IsBusy = $false
$script:LastClickUtc = [DateTime]::MinValue
$script:ConfigPath = 'Software\SurfaceTouchSwitch'
$script:IncludeIntelController = $false
$script:ControllerFound = $false
$script:StartupLog = Join-Path $env:LOCALAPPDATA 'SurfaceTouchSwitch\startup.log'
$script:StartupStage = 'Script entered'

function Write-StartupLog {
    param([string]$Message)
    try {
        $folder = Split-Path -Parent $script:StartupLog
        if (-not (Test-Path -LiteralPath $folder)) {
            New-Item -ItemType Directory -Path $folder -Force | Out-Null
        }
        Add-Content -LiteralPath $script:StartupLog -Encoding UTF8 -Value ("[{0}] [{1}] {2}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss.fff'), $script:StartupStage, $Message)
    }
    catch { }
}

Write-StartupLog 'PowerShell process entered script.'
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
Write-StartupLog 'WinForms and Drawing assemblies loaded.' 
Add-Type -AssemblyName System.Drawing
. (Join-Path $PSScriptRoot 'Localization.ps1')
Initialize-STSLocalization

function Show-Message {
    param(
        [string]$Message,
        [string]$Title = 'Surface Touch Switch',
        [System.Windows.Forms.MessageBoxIcon]$Icon = [System.Windows.Forms.MessageBoxIcon]::Information
    )
    [System.Windows.Forms.MessageBox]::Show(
        $Message,
        $Title,
        [System.Windows.Forms.MessageBoxButtons]::OK,
        $Icon
    ) | Out-Null
}

function Test-IsAdministrator {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = [Security.Principal.WindowsPrincipal]::new($identity)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Start-ElevatedCopy {
    $powershellExe = Join-Path $PSHOME 'powershell.exe'
    $quotedScript = '"' + $PSCommandPath.Replace('"', '""') + '"'
    $argumentLine = '-NoLogo -NoProfile -STA -ExecutionPolicy Bypass -WindowStyle Hidden -File ' + $quotedScript
    Start-Process -FilePath $powershellExe -ArgumentList $argumentLine -Verb RunAs -WorkingDirectory $PSScriptRoot | Out-Null
}

function Get-PresentPnpDevices {
    try {
        return @(Get-PnpDevice -PresentOnly -ErrorAction Stop)
    }
    catch {
        # Older PnPDevice module builds may not accept -PresentOnly.
        return @(Get-PnpDevice -ErrorAction Stop)
    }
}

function Find-TouchTargets {
    $presentDevices = @(Get-PresentPnpDevices)
    $allDevices = @(Get-PnpDevice -ErrorAction Stop)

    # Restrict matching to the standard Windows HID touchscreen names. A broad
    # substring such as "touchscreen" can accidentally match unrelated devices.
    $touchPattern = '(?i)^(HID[- ]compliant touch screen|Surface touch screen device|Touchscreen|觸控螢幕|觸控屏)(?:\s*\(\d+\))?$'
    $intelPattern = '(?i)^Intel\(R\)\s+Precise\s+Touch\s+Device$'

    # Build a presence set, then retain all currently-present candidates plus
    # non-present devices that Windows explicitly reports as disabled (Problem 22).
    # This avoids missing a HID child hidden by a disabled parent controller while
    # avoiding most stale, non-present historical device entries.
    $presentIds = @{}
    foreach ($device in $presentDevices) {
        if (-not [string]::IsNullOrWhiteSpace($device.InstanceId)) {
            $presentIds[[string]$device.InstanceId] = $true
        }
    }

    $touchDevices = @($allDevices | Where-Object {
        $id = [string]$_.InstanceId
        $nameMatches = (-not [string]::IsNullOrWhiteSpace($_.FriendlyName)) -and ($_.FriendlyName -match $touchPattern)
        $classMatches = ([string]$_.Class -eq 'HIDClass')
        $isPresent = $presentIds.ContainsKey($id)
        $isDisabled = $false
        if ($null -ne $_.Problem) { try { $isDisabled = ([int]$_.Problem -eq 22) } catch { $isDisabled = $false } }
        $nameMatches -and $classMatches -and ($isPresent -or $isDisabled)
    })

    $intelDevices = @($allDevices | Where-Object {
        $id = [string]$_.InstanceId
        $nameMatches = (-not [string]::IsNullOrWhiteSpace($_.FriendlyName)) -and ($_.FriendlyName -match $intelPattern)
        $isPresent = $presentIds.ContainsKey($id)
        $isDisabled = $false
        if ($null -ne $_.Problem) { try { $isDisabled = ([int]$_.Problem -eq 22) } catch { $isDisabled = $false } }
        $nameMatches -and ($isPresent -or $isDisabled)
    })

    $script:ControllerFound = ($intelDevices.Count -gt 0)

    $list = New-Object System.Collections.ArrayList
    $seen = @{}

    foreach ($device in $touchDevices) {
        if ([string]::IsNullOrWhiteSpace($device.InstanceId)) { continue }
        $id = [string]$device.InstanceId
        if (-not $seen.ContainsKey($id)) {
            $seen[$id] = $true
            [void]$list.Add([pscustomobject]@{
                InstanceId = $id
                FriendlyName = [string]$device.FriendlyName
                Class = [string]$device.Class
                Role = 'TouchScreen'
            })
        }
    }

    if ($script:IncludeIntelController) {
        foreach ($device in $intelDevices) {
            if ([string]::IsNullOrWhiteSpace($device.InstanceId)) { continue }
            $id = [string]$device.InstanceId
            if (-not $seen.ContainsKey($id)) {
                $seen[$id] = $true
                [void]$list.Add([pscustomobject]@{
                    InstanceId = $id
                    FriendlyName = [string]$device.FriendlyName
                    Class = [string]$device.Class
                    Role = 'Controller'
                })
            }
        }
    }

    if ($list.Count -eq 0) {
        throw (Get-STSString 'no_devices')
    }

    return @($list.ToArray())
}

function Get-OnePnpDevice {
    param([Parameter(Mandatory = $true)][string]$InstanceId)
    $matches = @(Get-PnpDevice -InstanceId $InstanceId -ErrorAction SilentlyContinue)
    if ($matches.Count -eq 0) { return $null }
    return $matches[0]
}

function Get-DeviceState {
    param([Parameter(Mandatory = $true)][string]$InstanceId)

    $device = Get-OnePnpDevice -InstanceId $InstanceId
    if ($null -eq $device) { return 'Missing' }

    $problemCode = -1
    if ($null -ne $device.Problem) {
        try { $problemCode = [int]$device.Problem } catch { $problemCode = -1 }
    }

    # CM_PROB_DISABLED = 22. This is the actual PnP disabled state.
    if ($problemCode -eq 22) { return 'Disabled' }
    if (($device.Status -eq 'OK') -and ($problemCode -eq 0 -or $problemCode -eq -1)) {
        return 'Enabled'
    }
    return 'Unknown'
}

function Get-StateMap {
    $map = @{}
    foreach ($target in $script:Targets) {
        $map[$target.InstanceId] = Get-DeviceState -InstanceId $target.InstanceId
    }

    $controllerDisabled = $false
    foreach ($target in $script:Targets) {
        if ($target.Role -eq 'Controller' -and $map[$target.InstanceId] -eq 'Disabled') {
            $controllerDisabled = $true
            break
        }
    }

    # Some PnP stacks hide a child collection after its parent controller is disabled.
    # Treat a missing touchscreen child as disabled only when the controller is confirmed off.
    if ($controllerDisabled) {
        foreach ($target in $script:Targets) {
            if ($target.Role -eq 'TouchScreen' -and $map[$target.InstanceId] -eq 'Missing') {
                $map[$target.InstanceId] = 'Disabled'
            }
        }
    }
    return $map
}

function Get-OverallTouchState {
    $map = Get-StateMap
    $values = @($map.Values)
    if ($values.Count -eq 0) { return 'Unknown' }
    if (@($values | Where-Object { $_ -eq 'Unknown' -or $_ -eq 'Missing' }).Count -gt 0) {
        return 'Mixed'
    }
    if (@($values | Where-Object { $_ -eq 'Enabled' }).Count -eq $values.Count) { return 'Enabled' }
    if (@($values | Where-Object { $_ -eq 'Disabled' }).Count -eq $values.Count) { return 'Disabled' }
    return 'Mixed'
}

function Invoke-PnpStateChange {
    param(
        [Parameter(Mandatory = $true)]$Target,
        [Parameter(Mandatory = $true)][bool]$Enable
    )

    if ($Enable) {
        Enable-PnpDevice -InstanceId $Target.InstanceId -Confirm:$false -ErrorAction Stop | Out-Null
    }
    else {
        Disable-PnpDevice -InstanceId $Target.InstanceId -Confirm:$false -ErrorAction Stop | Out-Null
    }
}

function Wait-ForDeviceState {
    param(
        [Parameter(Mandatory = $true)]$Target,
        [Parameter(Mandatory = $true)][bool]$Enabled,
        [int]$TimeoutMilliseconds = 8000
    )

    $watch = [Diagnostics.Stopwatch]::StartNew()
    do {
        $state = Get-DeviceState -InstanceId $Target.InstanceId
        if ($Enabled -and $state -eq 'Enabled') { return $true }
        if (-not $Enabled -and $state -eq 'Disabled') { return $true }
        Start-Sleep -Milliseconds 250
    } while ($watch.ElapsedMilliseconds -lt $TimeoutMilliseconds)
    return $false
}

function Wait-ForDeviceReappearance {
    param(
        [Parameter(Mandatory = $true)]$Target,
        [int]$TimeoutMilliseconds = 10000
    )

    $watch = [Diagnostics.Stopwatch]::StartNew()
    do {
        $state = Get-DeviceState -InstanceId $Target.InstanceId
        if ($state -eq 'Enabled' -or $state -eq 'Disabled') { return $state }
        Start-Sleep -Milliseconds 250
    } while ($watch.ElapsedMilliseconds -lt $TimeoutMilliseconds)
    return 'Missing'
}

function Set-AllTouchDevices {
    param([Parameter(Mandatory = $true)][bool]$Enabled)

    if ($script:IsBusy) { return }
    $script:IsBusy = $true
    $changed = New-Object System.Collections.ArrayList
    $before = @{}

    try {
        $currentMap = Get-StateMap
        $controllerDisabledAtStart = $false
        foreach ($target in $script:Targets) {
            if ($target.Role -eq 'Controller' -and $currentMap[$target.InstanceId] -eq 'Disabled') {
                $controllerDisabledAtStart = $true
                break
            }
        }

        foreach ($target in $script:Targets) {
            $state = $currentMap[$target.InstanceId]
            if ($state -eq 'Unknown' -or $state -eq 'Missing') {
                # When the parent controller is confirmed disabled, a HID child
                # can be temporarily hidden or report Unknown. Permit only the
                # recovery (enable) path; after enabling the parent we still wait
                # for that child to reappear as Enabled/Disabled before proceeding.
                if ($Enabled -and $controllerDisabledAtStart -and $target.Role -eq 'TouchScreen') {
                    $before[$target.InstanceId] = 'Disabled'
                    continue
                }
                throw ('無法確認裝置狀態：' + $target.FriendlyName + "`r`n" + $target.InstanceId)
            }
            $before[$target.InstanceId] = $state
        }

        # Disable the HID touchscreen collections first, then the Surface controller.
        # Enable in the opposite order so the child collections can enumerate again.
        if ($Enabled) {
            $ordered = @($script:Targets | Sort-Object @{ Expression = { if ($_.Role -eq 'Controller') { 0 } else { 1 } } })
        }
        else {
            $ordered = @($script:Targets | Sort-Object @{ Expression = { if ($_.Role -eq 'TouchScreen') { 0 } else { 1 } } })
        }

        foreach ($target in $ordered) {
            $desiredState = if ($Enabled) { 'Enabled' } else { 'Disabled' }
            if ($before[$target.InstanceId] -eq $desiredState) { continue }

            if ($Enabled -and $target.Role -eq 'TouchScreen') {
                # A disabled parent can make its HID child disappear. Re-enable the
                # parent first, then wait for Windows to enumerate the child again.
                $reappearedState = Wait-ForDeviceReappearance -Target $target -TimeoutMilliseconds 10000
                if ($reappearedState -eq 'Enabled') { continue }
                if ($reappearedState -eq 'Missing') {
                    throw ((Get-STSString 'reenumerate_failed') + $target.FriendlyName)
                }
            }

            # Record before invoking the PnP command so a partial driver transition
            # is still included in the rollback path if the command reports an error.
            [void]$changed.Add($target)
            Invoke-PnpStateChange -Target $target -Enable $Enabled

            if (-not (Wait-ForDeviceState -Target $target -Enabled $Enabled)) {
                throw ('Windows 沒有在預期時間內切換裝置：' + $target.FriendlyName)
            }

            # Give the parent controller time to re-enumerate child collections.
            if ($Enabled -and $target.Role -eq 'Controller') {
                Start-Sleep -Milliseconds 900
            }
        }

        $finalMap = Get-StateMap
        foreach ($target in $script:Targets) {
            $state = $finalMap[$target.InstanceId]
            if ($Enabled -and $state -ne 'Enabled') {
                throw ('裝置啟用後驗證失敗：' + $target.FriendlyName + '（' + $state + '）')
            }
            if (-not $Enabled -and $state -ne 'Disabled') {
                throw ('裝置停用後驗證失敗：' + $target.FriendlyName + '（' + $state + '）')
            }
        }

        Update-TrayState
        if ($null -ne $script:NotifyIcon) {
            $script:NotifyIcon.BalloonTipTitle = 'Surface Touch Switch'
            if ($Enabled) {
                $script:NotifyIcon.BalloonTipText = Get-STSString 'enabled'
            }
            else {
                $script:NotifyIcon.BalloonTipText = Get-STSString 'disabled'
            }
            $script:NotifyIcon.BalloonTipIcon = [System.Windows.Forms.ToolTipIcon]::Info
            $script:NotifyIcon.ShowBalloonTip(2200)
        }
    }
    catch {
        $errorText = $_.Exception.Message

        # Best-effort rollback: restore every device changed in this operation.
        for ($i = $changed.Count - 1; $i -ge 0; $i--) {
            $target = $changed[$i]
            try {
                $wasEnabled = ($before[$target.InstanceId] -eq 'Enabled')
                Invoke-PnpStateChange -Target $target -Enable $wasEnabled
                [void](Wait-ForDeviceState -Target $target -Enabled $wasEnabled -TimeoutMilliseconds 4000)
            }
            catch { }
        }

        if ($null -ne $script:NotifyIcon) {
            $script:NotifyIcon.BalloonTipTitle = 'Surface Touch Switch - ' + (Get-STSString 'failed')
            $script:NotifyIcon.BalloonTipText = $errorText
            $script:NotifyIcon.BalloonTipIcon = [System.Windows.Forms.ToolTipIcon]::Error
            $script:NotifyIcon.ShowBalloonTip(5000)
        }
    }
    finally {
        $script:IsBusy = $false
        Update-TrayState
    }
}

function Invoke-ToggleTouch {
    $now = [DateTime]::UtcNow
    if (($now - $script:LastClickUtc).TotalMilliseconds -lt 350) { return }
    $script:LastClickUtc = $now

    try {
        if ($null -ne $script:NotifyIcon) {
            $script:NotifyIcon.BalloonTipTitle = 'Surface Touch Switch'
            $script:NotifyIcon.BalloonTipText = Get-STSString 'busy'
            $script:NotifyIcon.BalloonTipIcon = [System.Windows.Forms.ToolTipIcon]::Info
            $script:NotifyIcon.ShowBalloonTip(2500)
            [System.Windows.Forms.Application]::DoEvents()
        }
        $script:EnableItem.Enabled = $false
        $script:DisableItem.Enabled = $false
        $state = Get-OverallTouchState
        if ($state -eq 'Enabled') {
            Set-AllTouchDevices -Enabled $false
        }
        else {
            # Mixed/partial state is normalized to ON to avoid leaving touch half-disabled.
            Set-AllTouchDevices -Enabled $true
        }
    }
    catch {
        if ($null -ne $script:NotifyIcon) {
            $script:NotifyIcon.BalloonTipTitle = 'Surface Touch Switch - ' + (Get-STSString 'error')
            $script:NotifyIcon.BalloonTipText = $_.Exception.Message
            $script:NotifyIcon.BalloonTipIcon = [System.Windows.Forms.ToolTipIcon]::Error
            $script:NotifyIcon.ShowBalloonTip(5000)
        }
    }
}

function Update-TrayState {
    if ($null -eq $script:NotifyIcon) { return }
    try {
        $state = Get-OverallTouchState
        switch ($state) {
            'Enabled' {
                $script:NotifyIcon.Icon = $script:OnIcon
                $script:NotifyIcon.Text = (Get-STSString 'tray_on')
                $script:StateItem.Text = (Get-STSString 'state_on')
                $script:EnableItem.Enabled = $false
                $script:DisableItem.Enabled = $true
            }
            'Disabled' {
                $script:NotifyIcon.Icon = $script:OffIcon
                $script:NotifyIcon.Text = (Get-STSString 'tray_off')
                $script:StateItem.Text = (Get-STSString 'state_off')
                $script:EnableItem.Enabled = $true
                $script:DisableItem.Enabled = $false
            }
            default {
                $script:NotifyIcon.Icon = $script:MixedIcon
                $script:NotifyIcon.Text = (Get-STSString 'tray_mixed')
                $script:StateItem.Text = (Get-STSString 'state_mixed')
                $script:EnableItem.Enabled = $true
                $script:DisableItem.Enabled = $true
            }
        }
    }
    catch {
        $script:NotifyIcon.Icon = $script:MixedIcon
        $script:NotifyIcon.Text = (Get-STSString 'tray_error')
        $script:StateItem.Text = (Get-STSString 'state_error')
        $script:EnableItem.Enabled = $true
        $script:DisableItem.Enabled = $true
    }
}

function Show-FirstRunControllerWarning {
    if (-not $script:ControllerFound -or -not $script:IncludeIntelController) { return }

    $key = $null
    try {
        $key = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey($script:ConfigPath, $false)
        $accepted = $null
        if ($null -ne $key) { $accepted = $key.GetValue('FullSurfaceControllerModeAccepted', $null) }
    }
    finally {
        if ($null -ne $key) { $key.Dispose() }
    }

    if ($null -ne $accepted -and [int]$accepted -eq 1) { return }

    $message = Get-STSString 'compat_body'
    $choice = [System.Windows.Forms.MessageBox]::Show(
        $message,
        (Get-STSString 'compat_title'),
        [System.Windows.Forms.MessageBoxButtons]::YesNo,
        [System.Windows.Forms.MessageBoxIcon]::Warning
    )
    if ($choice -ne [System.Windows.Forms.DialogResult]::Yes) {
        throw [System.OperationCanceledException]::new('使用者取消啟動。')
    }

    $writeKey = $null
    try {
        $writeKey = [Microsoft.Win32.Registry]::CurrentUser.CreateSubKey($script:ConfigPath)
        $writeKey.SetValue('FullSurfaceControllerModeAccepted', 1, [Microsoft.Win32.RegistryValueKind]::DWord)
        $writeKey.Flush()
    }
    finally {
        if ($null -ne $writeKey) { $writeKey.Dispose() }
    }
}

try {
    if ($PSVersionTable.PSVersion.Major -lt 5 -or ($PSVersionTable.PSVersion.Major -eq 5 -and $PSVersionTable.PSVersion.Minor -lt 1)) {
        throw (Get-STSString 'need_ps51')
    }
    $script:StartupStage = 'Privilege check'
    Write-StartupLog ('PowerShell=' + $PSVersionTable.PSVersion.ToString() + '; Is64BitProcess=' + [Environment]::Is64BitProcess)
    if (-not (Test-IsAdministrator)) {
        Write-StartupLog 'Not elevated; requesting UAC elevation.'
        Start-ElevatedCopy
        exit
    }
    if ([Threading.Thread]::CurrentThread.ApartmentState -ne [Threading.ApartmentState]::STA) {
        throw (Get-STSString 'need_sta')
    }

    $script:StartupStage = 'Load PnpDevice module'
    Write-StartupLog 'Importing PnpDevice module.'
    Import-Module PnpDevice -ErrorAction Stop
    foreach ($commandName in @('Get-PnpDevice', 'Disable-PnpDevice', 'Enable-PnpDevice')) {
        if (-not (Get-Command $commandName -ErrorAction SilentlyContinue)) {
            throw ((Get-STSString 'pnp_missing') + $commandName)
        }
    }

    # Detect the Surface-specific controller only when it is present or Windows
    # explicitly marks it disabled. Do not adopt stale, non-present history entries.
    $initialDevices = @(Get-PnpDevice -ErrorAction Stop)
    $initialPresent = @(Get-PresentPnpDevices)
    $initialPresentIds = @{}
    foreach ($device in $initialPresent) {
        if (-not [string]::IsNullOrWhiteSpace($device.InstanceId)) {
            $initialPresentIds[[string]$device.InstanceId] = $true
        }
    }
    $script:ControllerFound = @($initialDevices | Where-Object {
        $id = [string]$_.InstanceId
        $nameMatches = (-not [string]::IsNullOrWhiteSpace($_.FriendlyName)) -and ($_.FriendlyName -match '(?i)^Intel\(R\)\s+Precise\s+Touch\s+Device$')
        $isPresent = $initialPresentIds.ContainsKey($id)
        $isDisabled = $false
        if ($null -ne $_.Problem) { try { $isDisabled = ([int]$_.Problem -eq 22) } catch { $isDisabled = $false } }
        $nameMatches -and ($isPresent -or $isDisabled)
    }).Count -gt 0
    $script:IncludeIntelController = $script:ControllerFound

    if ($script:ControllerFound) {
        Show-FirstRunControllerWarning
    }

    $script:StartupStage = 'Detect touch devices'
    $script:Targets = Find-TouchTargets
    Write-StartupLog ('Detected targets: ' + $script:Targets.Count)

    # Single-instance guard.
    $script:Mutex = [System.Threading.Mutex]::new($false, 'Local\SurfaceTouchSwitch.PnP.Singleton')
    try {
        $script:HasMutex = $script:Mutex.WaitOne(0)
    }
    catch [System.Threading.AbandonedMutexException] {
        $script:HasMutex = $true
    }
    if (-not $script:HasMutex) { exit }

    $assetFolder = Join-Path $PSScriptRoot 'assets'
    $onPath = Join-Path $assetFolder 'touch-enabled.ico'
    $offPath = Join-Path $assetFolder 'touch-disabled.ico'
    $mixedPath = Join-Path $assetFolder 'touch-mixed.ico'
    foreach ($path in @($onPath, $offPath, $mixedPath)) {
        if (-not (Test-Path -LiteralPath $path)) { throw ((Get-STSString 'icon_missing') + $path) }
    }

    $script:OnIcon = [System.Drawing.Icon]::new($onPath)
    $script:OffIcon = [System.Drawing.Icon]::new($offPath)
    $script:MixedIcon = [System.Drawing.Icon]::new($mixedPath)

    [System.Windows.Forms.Application]::EnableVisualStyles()
    [System.Windows.Forms.Application]::SetCompatibleTextRenderingDefault($false)

    $script:ContextMenu = New-Object System.Windows.Forms.ContextMenuStrip
    $script:StateItem = [System.Windows.Forms.ToolStripMenuItem]::new((Get-STSString 'state_reading'))
    $script:StateItem.Enabled = $false
    $script:EnableItem = [System.Windows.Forms.ToolStripMenuItem]::new((Get-STSString 'touch_on'))
    $script:DisableItem = [System.Windows.Forms.ToolStripMenuItem]::new((Get-STSString 'touch_off'))
    $refreshItem = [System.Windows.Forms.ToolStripMenuItem]::new((Get-STSString 'refresh'))
    $exitItem = [System.Windows.Forms.ToolStripMenuItem]::new((Get-STSString 'exit'))

    [void]$script:ContextMenu.Items.Add($script:StateItem)
    [void]$script:ContextMenu.Items.Add([System.Windows.Forms.ToolStripSeparator]::new())
    [void]$script:ContextMenu.Items.Add($script:EnableItem)
    [void]$script:ContextMenu.Items.Add($script:DisableItem)
    [void]$script:ContextMenu.Items.Add([System.Windows.Forms.ToolStripSeparator]::new())
    [void]$script:ContextMenu.Items.Add($refreshItem)
    [void]$script:ContextMenu.Items.Add($exitItem)

    $script:StartupStage = 'Create system tray icon'
    $script:NotifyIcon = New-Object System.Windows.Forms.NotifyIcon
    $script:NotifyIcon.ContextMenuStrip = $script:ContextMenu
    $script:NotifyIcon.Visible = $true
    $script:NotifyIcon.add_MouseClick({
        param($sender, $eventArgs)
        if ($eventArgs.Button -eq [System.Windows.Forms.MouseButtons]::Left) {
            Invoke-ToggleTouch
        }
    })

    $script:EnableItem.add_Click({ Set-AllTouchDevices -Enabled $true })
    $script:DisableItem.add_Click({ Set-AllTouchDevices -Enabled $false })
    $refreshItem.add_Click({ Update-TrayState })
    $exitItem.add_Click({
        if ($null -ne $script:Timer) { $script:Timer.Stop() }
        if ($null -ne $script:NotifyIcon) { $script:NotifyIcon.Visible = $false }
        if ($null -ne $script:AppContext) { $script:AppContext.ExitThread() }
    })
    $script:ContextMenu.add_Opening({ Update-TrayState })

    $script:Timer = New-Object System.Windows.Forms.Timer
    $script:Timer.Interval = 2000
    $script:Timer.add_Tick({ Update-TrayState })
    $script:Timer.Start()

    $script:AppContext = New-Object System.Windows.Forms.ApplicationContext
    Update-TrayState
    Write-StartupLog 'Tray icon initialized; entering WinForms message loop.'
    $script:StartupStage = 'WinForms message loop'
    [System.Windows.Forms.Application]::Run($script:AppContext)
    Write-StartupLog 'WinForms message loop exited.'
}
catch {
    Write-StartupLog ('FATAL: ' + ($_ | Out-String))
    if ($_.Exception -isnot [System.OperationCanceledException]) {
        Show-Message -Message ((Get-STSString 'startup_error') + "`r`n" + $_.Exception.Message) -Icon ([System.Windows.Forms.MessageBoxIcon]::Error)
    }
}
finally {
    try {
        if ($null -ne $script:Timer) { $script:Timer.Stop(); $script:Timer.Dispose() }
        if ($null -ne $script:NotifyIcon) { $script:NotifyIcon.Visible = $false; $script:NotifyIcon.Dispose() }
        if ($null -ne $script:ContextMenu) { $script:ContextMenu.Dispose() }
        if ($null -ne $script:OnIcon) { $script:OnIcon.Dispose() }
        if ($null -ne $script:OffIcon) { $script:OffIcon.Dispose() }
        if ($null -ne $script:MixedIcon) { $script:MixedIcon.Dispose() }
        if ($script:HasMutex -and $null -ne $script:Mutex) { $script:Mutex.ReleaseMutex() }
        if ($null -ne $script:Mutex) { $script:Mutex.Dispose() }
    }
    catch { }
}
