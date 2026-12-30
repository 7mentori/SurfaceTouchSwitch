# Read-only diagnostic. Does not enable or disable any device.
$ErrorActionPreference = 'Stop'
Import-Module PnpDevice -ErrorAction Stop

$computer = Get-CimInstance -ClassName Win32_ComputerSystem
$os = Get-CimInstance -ClassName Win32_OperatingSystem
$allDevices = @(Get-PnpDevice -ErrorAction Stop)
$presentIds = @{}
foreach ($device in @(Get-PnpDevice -PresentOnly -ErrorAction Stop)) {
    if (-not [string]::IsNullOrWhiteSpace($device.InstanceId)) {
        $presentIds[[string]$device.InstanceId] = $true
    }
}

$pattern = '(?i)(HID[- ]compliant touch screen|Surface touch screen device|Touchscreen|觸控螢幕|觸控屏|Intel\(R\)\s+Precise\s+Touch\s+Device|HID[- ]compliant pen|Surface Pen)'
$targets = @($allDevices | Where-Object {
    -not [string]::IsNullOrWhiteSpace($_.FriendlyName) -and $_.FriendlyName -match $pattern
} | Sort-Object FriendlyName, InstanceId)

Write-Host '=== Computer ===' -ForegroundColor Cyan
[pscustomobject]@{
    Manufacturer = $computer.Manufacturer
    Model = $computer.Model
    Windows = $os.Caption
    WindowsVersion = $os.Version
    PowerShell = $PSVersionTable.PSVersion.ToString()
    IsAdministrator = ([Security.Principal.WindowsPrincipal]::new([Security.Principal.WindowsIdentity]::GetCurrent())).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
} | Format-List

Write-Host '=== Touch / Pen PnP devices (read-only) ===' -ForegroundColor Cyan
$details = foreach ($device in $targets) {
    $propertyMap = @{}
    foreach ($keyName in @(
        'DEVPKEY_Device_Parent',
        'DEVPKEY_Device_HardwareIds',
        'DEVPKEY_Device_ContainerId',
        'DEVPKEY_Device_Manufacturer'
    )) {
        try {
            $property = Get-PnpDeviceProperty -InstanceId $device.InstanceId -KeyName $keyName -ErrorAction Stop
            if ($null -ne $property) { $propertyMap[$keyName] = $property.Data }
        }
        catch { }
    }

    $hardwareIds = $propertyMap['DEVPKEY_Device_HardwareIds']
    if ($null -ne $hardwareIds) { $hardwareIds = (@($hardwareIds) -join '; ') }

    [pscustomobject]@{
        FriendlyName = $device.FriendlyName
        Class = $device.Class
        Status = $device.Status
        Problem = $device.Problem
        IsPresent = $presentIds.ContainsKey([string]$device.InstanceId)
        InstanceId = $device.InstanceId
        Parent = $propertyMap['DEVPKEY_Device_Parent']
        ContainerId = $propertyMap['DEVPKEY_Device_ContainerId']
        Manufacturer = $propertyMap['DEVPKEY_Device_Manufacturer']
        HardwareIds = $hardwareIds
    }
}
$details | Format-List

Write-Host '=== Notes ===' -ForegroundColor Yellow
Write-Host 'Problem = 22 means the PnP device is disabled. IsPresent=False means it is not currently enumerated as present.'
Write-Host 'Parent, ContainerId and HardwareIds help distinguish the built-in Surface digitizer from any external HID touchscreen.'
Write-Host 'This report does not prove that physical touch input is blocked.'
Write-Host 'No settings or device states were changed.'
