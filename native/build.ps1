param([switch]$Probe)
$ErrorActionPreference='Stop'
Push-Location $PSScriptRoot
try {
    $compiler=Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
    New-Item -ItemType Directory -Force bin\dev3,bin\beta3 | Out-Null
    $options=@('/nologo','/platform:x64','/optimize+','/codepage:65001','/warnaserror+',
        '/r:System.Web.Extensions.dll','/r:Microsoft.CSharp.dll',
        '/win32icon:..\assets\touch-enabled.ico')
    foreach($item in Get-ChildItem ..\locales\*.json,..\assets\*.ico){
        $options+="/resource:$($item.FullName),$($item.Name)"
    }
    & $compiler @options /target:exe /main:Tests /out:bin\dev3\Tests.exe Tests.cs App.cs Devices.cs Installer.cs
    if($LASTEXITCODE){throw 'Test compilation failed'}
    & .\bin\dev3\Tests.exe
    if($LASTEXITCODE){throw 'Tests failed'}
    $options+=@('/target:winexe','/win32manifest:app.manifest')
    & $compiler @options /out:bin\beta3\SurfaceTouchSwitch.exe App.cs Devices.cs Installer.cs
    if($LASTEXITCODE){throw 'App compilation failed'}
    & $compiler @options /define:SETUP /resource:bin\beta3\SurfaceTouchSwitch.exe,payload /out:bin\dev3\Setup.exe App.cs Devices.cs Installer.cs
    if($LASTEXITCODE){throw 'Setup compilation failed'}
    & .\bin\dev3\Tests.exe verify
    if($LASTEXITCODE){throw 'Payload mismatch'}
    if($Probe){
        & .\bin\dev3\Tests.exe probe
        if($LASTEXITCODE){throw 'Read-only probe failed'}
    }
} finally { Pop-Location }
