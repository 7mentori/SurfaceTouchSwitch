# Surface Touch Switch v2.1.2 - robust per-user uninstaller
$ErrorActionPreference = 'Stop'
$taskName = 'SurfaceTouchSwitch'
$installDir = Join-Path $env:LOCALAPPDATA 'Programs\SurfaceTouchSwitch'
$logDir = Join-Path $env:LOCALAPPDATA 'SurfaceTouchSwitch'
$logPath = Join-Path $logDir 'uninstall.log'

function Write-UninstallLog([string]$Message) {
    try {
        if (-not (Test-Path -LiteralPath $logDir)) {
            New-Item -ItemType Directory -Path $logDir -Force | Out-Null
        }
        Add-Content -LiteralPath $logPath -Encoding UTF8 -Value ("[{0}] {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Message)
    } catch {}
}

try {
    Write-UninstallLog 'Uninstaller started.'
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = [Security.Principal.WindowsPrincipal]::new($identity)

    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        Write-Host '需要管理員授權以移除自動啟動工作，接下來會顯示 Windows UAC。' -ForegroundColor Yellow
        $psExe = Join-Path $PSHOME 'powershell.exe'
        $argLine = '-NoLogo -NoProfile -ExecutionPolicy Bypass -File "' + $PSCommandPath + '"'
        $p = Start-Process -FilePath $psExe -ArgumentList $argLine -Verb RunAs -Wait -PassThru
        if ($p.ExitCode -ne 0) { throw "提升權限後的解除安裝程序失敗，ExitCode=$($p.ExitCode)。記錄：$logPath" }
        exit 0
    }

    $task = Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue
    if ($null -ne $task) {
        Write-UninstallLog 'Stopping and unregistering scheduled task.'
        Stop-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue
        Unregister-ScheduledTask -TaskName $taskName -Confirm:$false
    } else {
        Write-UninstallLog 'Scheduled task not found.'
    }

    Start-Sleep -Milliseconds 1200
    $shortcutPath = Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs\Surface Touch Switch.lnk'
    if (Test-Path -LiteralPath $shortcutPath) { Remove-Item -LiteralPath $shortcutPath -Force -ErrorAction SilentlyContinue }
    if (Test-Path -LiteralPath $installDir) {
        Remove-Item -LiteralPath $installDir -Recurse -Force
        Write-UninstallLog "Removed install directory: $installDir"
    } else {
        Write-UninstallLog 'Install directory not found.'
    }

    Write-Host ''
    Write-Host 'Surface Touch Switch 已解除安裝。' -ForegroundColor Green
    Write-Host '自動啟動工作與程式檔案已移除。'
    Write-Host '診斷記錄保留於：' $logPath
    Write-UninstallLog 'Uninstall completed.'
    Start-Sleep -Seconds 3
    exit 0
}
catch {
    $message = $_ | Out-String
    Write-UninstallLog ('UNINSTALL FAILED: ' + $message)
    Write-Host ''
    Write-Host '解除安裝失敗：' -ForegroundColor Red
    Write-Host $message -ForegroundColor Red
    Write-Host "診斷記錄：$logPath"
    Read-Host '按 Enter 結束'
    exit 1
}
