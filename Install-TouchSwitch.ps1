param([string]$Language = 'auto')
# Surface Touch Switch v2.3.2 - multilingual per-user installer
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'Localization.ps1')
Initialize-STSLocalization -Requested $Language
if ($Language -eq 'auto') { Set-STSSelectedLanguage 'auto' } else { Set-STSSelectedLanguage $Language }
$taskName = 'SurfaceTouchSwitch'
$installDir = Join-Path $env:LOCALAPPDATA 'Programs\SurfaceTouchSwitch'
$sourceDir = $PSScriptRoot
$logDir = Join-Path $env:LOCALAPPDATA 'SurfaceTouchSwitch'
$logPath = Join-Path $logDir 'install.log'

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

function Write-InstallLog([string]$Message) {
    try {
        if (-not (Test-Path -LiteralPath $logDir)) { New-Item -ItemType Directory -Path $logDir -Force | Out-Null }
        Add-Content -LiteralPath $logPath -Encoding UTF8 -Value ("[{0}] {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Message)
    } catch {}
}

try {
    Write-InstallLog "Installer started. Source=$sourceDir"
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = [Security.Principal.WindowsPrincipal]::new($identity)
    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        Write-Host '需要一次性管理員授權，接下來會顯示 Windows UAC。' -ForegroundColor Yellow
        $psExe = Join-Path $PSHOME 'powershell.exe'
        $argLine = '-NoLogo -NoProfile -ExecutionPolicy Bypass -File "' + $PSCommandPath + '" -Language ' + $Language
        $p = Start-Process -FilePath $psExe -ArgumentList $argLine -Verb RunAs -Wait -PassThru -WorkingDirectory $sourceDir
        if ($p.ExitCode -ne 0) { throw "提升權限後的安裝程序失敗，ExitCode=$($p.ExitCode)。記錄：$logPath" }
        exit 0
    }

    foreach ($required in @('TouchSwitch.ps1','Preflight.ps1','SurfaceTouchSwitch-Manager.ps1','Localization.ps1','SurfaceTouchSwitch-Manager.vbs','Install-TouchSwitch.ps1','Uninstall-TouchSwitch.ps1')) {
        $path = Join-Path $sourceDir $required
        if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { throw "安裝來源缺少必要檔案：$required" }
    }
    $assetsSource = Join-Path $sourceDir 'assets'
    if (-not (Test-Path -LiteralPath $assetsSource -PathType Container)) { throw 'Missing assets folder.' }
    if (-not (Test-Path -LiteralPath (Join-Path $sourceDir 'locales') -PathType Container)) { throw 'Missing locale resources folder.' }

    # Stop an existing version before replacing files so the new language and scripts take effect immediately.
    $existingTask = Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue
    if ($null -ne $existingTask) { Stop-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue }
    Stop-ExistingTrayProcess
    Start-Sleep -Milliseconds 900

    Write-Host "建立安裝資料夾：$installDir"
    New-Item -ItemType Directory -Path $installDir -Force | Out-Null
    Write-InstallLog "Install directory created: $installDir"
    Copy-Item -LiteralPath (Join-Path $sourceDir 'TouchSwitch.ps1') -Destination $installDir -Force
    Copy-Item -LiteralPath (Join-Path $sourceDir 'Preflight.ps1') -Destination $installDir -Force
    Copy-Item -LiteralPath (Join-Path $sourceDir 'SurfaceTouchSwitch-Manager.ps1') -Destination $installDir -Force
    Copy-Item -LiteralPath (Join-Path $sourceDir 'Install-TouchSwitch.ps1') -Destination $installDir -Force
    Copy-Item -LiteralPath (Join-Path $sourceDir 'Uninstall-TouchSwitch.ps1') -Destination $installDir -Force
    Copy-Item -LiteralPath (Join-Path $sourceDir 'Localization.ps1') -Destination $installDir -Force
    Copy-Item -LiteralPath (Join-Path $sourceDir 'SurfaceTouchSwitch-Manager.vbs') -Destination $installDir -Force
    $localeDest = Join-Path $installDir 'locales'
    if (Test-Path -LiteralPath $localeDest) { Remove-Item -LiteralPath $localeDest -Recurse -Force }
    Copy-Item -LiteralPath (Join-Path $sourceDir 'locales') -Destination $installDir -Recurse -Force
    $assetsDest = Join-Path $installDir 'assets'
    if (Test-Path -LiteralPath $assetsDest) { Remove-Item -LiteralPath $assetsDest -Recurse -Force }
    Copy-Item -LiteralPath $assetsSource -Destination $installDir -Recurse -Force
    Write-InstallLog 'Application files copied.'

    $psExe = Join-Path $PSHOME 'powershell.exe'
    $scriptPath = Join-Path $installDir 'TouchSwitch.ps1'
    $arguments = '-NoLogo -NoProfile -STA -ExecutionPolicy Bypass -WindowStyle Hidden -File "' + $scriptPath + '"'
    $action = New-ScheduledTaskAction -Execute $psExe -Argument $arguments -WorkingDirectory $installDir
    $trigger = New-ScheduledTaskTrigger -AtLogOn -User $identity.Name
    $taskPrincipal = New-ScheduledTaskPrincipal -UserId $identity.Name -LogonType Interactive -RunLevel Highest
    $settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable -ExecutionTimeLimit (New-TimeSpan -Seconds 0)
    Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger -Principal $taskPrincipal -Settings $settings -Description 'Starts Surface Touch Switch in the notification area when this user signs in.' -Force | Out-Null
    $startMenu = Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs'
    New-Item -ItemType Directory -Path $startMenu -Force | Out-Null
    $shortcutPath = Join-Path $startMenu 'Surface Touch Switch.lnk'
    $wsh = New-Object -ComObject WScript.Shell
    $shortcut = $wsh.CreateShortcut($shortcutPath)
    $shortcut.TargetPath = Join-Path $env:SystemRoot 'System32\wscript.exe'
    $shortcut.Arguments = '"' + (Join-Path $installDir 'SurfaceTouchSwitch-Manager.vbs') + '"'
    $shortcut.WorkingDirectory = $installDir
    $shortcut.Description = 'Surface Touch Switch Manager'
    $shortcut.Save()
    Write-InstallLog 'Scheduled task registered.'

    Start-ScheduledTask -TaskName $taskName
    Write-InstallLog 'Scheduled task start requested.'
    Write-Host ''
    Write-Host 'Installation completed. The app will start automatically at Windows sign-in.' -ForegroundColor Green
    Write-Host "安裝位置：$installDir"
    Write-Host '若要解除安裝，請執行 Uninstall-TouchSwitch.cmd。'
    Write-Host "安裝記錄：$logPath"
    Start-Sleep -Seconds 4
    exit 0
}
catch {
    $message = $_ | Out-String
    Write-InstallLog ('INSTALL FAILED: ' + $message)
    Write-Host ''
    Write-Host '安裝失敗：' -ForegroundColor Red
    Write-Host $message -ForegroundColor Red
    Write-Host "診斷記錄：$logPath"
    Read-Host '按 Enter 結束'
    exit 1
}
