# Shared localization loader for Windows PowerShell 5.1
$script:STSRegistryPath = 'Software\SurfaceTouchSwitch'
$script:STSLocalesPath = Join-Path $PSScriptRoot 'locales'
function Get-STSDetectedLanguage {
    # Prefer the Windows display-language override when the user explicitly set one.
    # CurrentUICulture is the reliable fallback for normal Windows installations.
    $culture = $null
    try {
        $override = Get-WinUILanguageOverride -ErrorAction Stop
        if ($null -ne $override -and -not [string]::IsNullOrWhiteSpace([string]$override)) {
            $culture = [string]$override
        }
    } catch {}
    if ([string]::IsNullOrWhiteSpace($culture)) {
        try { $culture = [System.Globalization.CultureInfo]::CurrentUICulture.Name } catch { $culture = 'en-US' }
    }
    try {
        $culture = ([string]$culture).Trim()
        $available = @('zh-TW','en-US','zh-CN','ja-JP','ko-KR','de-DE','fr-FR','es-ES')
        if ($available -contains $culture) { return $culture }
        $prefix = $culture.Split('-')[0].ToLowerInvariant()
        switch ($prefix) {
            'zh' { if ($culture -match 'Hans|CN|SG') { return 'zh-CN' }; return 'zh-TW' }
            'ja' { return 'ja-JP' }
            'ko' { return 'ko-KR' }
            'de' { return 'de-DE' }
            'fr' { return 'fr-FR' }
            'es' { return 'es-ES' }
            default { return 'en-US' }
        }
    } catch { return 'en-US' }
}
function Get-STSSelectedLanguage {
    param([string]$Requested = '')
    if (-not [string]::IsNullOrWhiteSpace($Requested) -and $Requested -ne 'auto') { return $Requested }
    try {
        $value = (Get-ItemProperty -Path ('HKCU:\' + $script:STSRegistryPath) -Name Language -ErrorAction Stop).Language
        if (-not [string]::IsNullOrWhiteSpace([string]$value) -and $value -ne 'auto') { return [string]$value }
    } catch {}
    return Get-STSDetectedLanguage
}
function Set-STSSelectedLanguage {
    param([string]$Language)
    if ([string]::IsNullOrWhiteSpace($Language)) { $Language = 'auto' }
    $key = [Microsoft.Win32.Registry]::CurrentUser.CreateSubKey($script:STSRegistryPath)
    try { $key.SetValue('Language', $Language, [Microsoft.Win32.RegistryValueKind]::String); $key.Flush() }
    finally { $key.Dispose() }
}
function Initialize-STSLocalization {
    param([string]$Requested = '')
    $script:STSCurrentLanguage = Get-STSSelectedLanguage -Requested $Requested
    $file = Join-Path $script:STSLocalesPath ($script:STSCurrentLanguage + '.json')
    if (-not (Test-Path -LiteralPath $file)) {
        $script:STSCurrentLanguage = 'en-US'
        $file = Join-Path $script:STSLocalesPath 'en-US.json'
    }
    $script:STSStrings = Get-Content -LiteralPath $file -Raw -Encoding UTF8 | ConvertFrom-Json
}
function Get-STSString {
    param([string]$Key)
    if ($null -ne $script:STSStrings -and $script:STSStrings.PSObject.Properties.Name -contains $Key) { return [string]$script:STSStrings.$Key }
    return $Key
}
function Get-STSAvailableLanguages {
    return @([pscustomobject]@{Code='auto';Name=(Get-STSString 'auto')},[pscustomobject]@{Code='zh-TW';Name='繁體中文'},[pscustomobject]@{Code='en-US';Name='English'},[pscustomobject]@{Code='zh-CN';Name='简体中文'},[pscustomobject]@{Code='ja-JP';Name='日本語'},[pscustomobject]@{Code='ko-KR';Name='한국어'},[pscustomobject]@{Code='de-DE';Name='Deutsch'},[pscustomobject]@{Code='fr-FR';Name='Français'},[pscustomobject]@{Code='es-ES';Name='Español'})
}
