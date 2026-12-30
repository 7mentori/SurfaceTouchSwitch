param(
    [Parameter(Mandatory = $true)]
    [string]$TargetScript
)

$ErrorActionPreference = 'Stop'
$logDir = Join-Path $env:LOCALAPPDATA 'SurfaceTouchSwitch'
$log = Join-Path $logDir 'startup.log'

function Write-Log {
    param([string]$Message)
    try {
        if (-not (Test-Path -LiteralPath $logDir)) {
            New-Item -ItemType Directory -Path $logDir -Force | Out-Null
        }
        Add-Content -LiteralPath $log -Encoding UTF8 -Value ("[{0}] [Preflight] {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss.fff'), $Message)
    } catch {}
}

try {
    Write-Host 'Checking main script path...'
    Write-Log ("Preflight started. TargetScript=" + $TargetScript)
    if ([string]::IsNullOrWhiteSpace($TargetScript) -or -not (Test-Path -LiteralPath $TargetScript -PathType Leaf)) {
        throw "找不到主程式腳本：$TargetScript"
    }

    Write-Host 'Parsing PowerShell script...'
    $tokens = $null
    $parseErrors = $null
    [void][System.Management.Automation.Language.Parser]::ParseFile(
        (Resolve-Path -LiteralPath $TargetScript).Path,
        [ref]$tokens,
        [ref]$parseErrors
    )
    if ($parseErrors.Count -gt 0) {
        $parseErrors | Format-List Message,Extent
        throw 'PowerShell 語法檢查失敗。'
    }

    Write-Host 'Checking PnpDevice commands...'
    Import-Module PnpDevice -ErrorAction Stop
    $required = @('Get-PnpDevice', 'Enable-PnpDevice', 'Disable-PnpDevice')
    foreach ($name in $required) {
        if (-not (Get-Command $name -ErrorAction SilentlyContinue)) {
            throw "找不到必要指令：$name"
        }
    }

    Write-Host 'PowerShell syntax and PnP command preflight: OK' -ForegroundColor Green
    Write-Log 'Preflight passed: script parsed; PnpDevice commands found.'
    exit 0
}
catch {
    Write-Host ''
    Write-Host ('PREFLIGHT ERROR: ' + $_.Exception.Message) -ForegroundColor Red
    Write-Log ('Preflight FAILED: ' + ($_ | Out-String))
    exit 10
}
