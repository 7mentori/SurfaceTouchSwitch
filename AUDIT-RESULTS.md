# Audit results — Surface Touch Switch 2.0.3

## Source/API review

- Startup uses Windows PowerShell 5.1 in STA mode, checks elevation, then restarts through UAC when required.
- Device operations use the built-in PnpDevice module (`Get-PnpDevice`, `Disable-PnpDevice`, `Enable-PnpDevice`) against explicit device instance IDs.
- State verification uses PnP Problem Code 22 for disabled devices and requires `Status = OK` for enabled devices.
- Disabling is ordered HID touchscreen first, then Intel Precise Touch controller. Enabling is ordered controller first, then HID touchscreen.
- State changes are polled, final states are re-read, and changed devices are best-effort rolled back on failure.
- The tray icon is driven by re-read PnP status, not by the requested target state.

## v2.0.0 findings corrected in v2.0.3

1. The previous discovery logic chose either the Present-only inventory or the full inventory. If any touch device remained present, a disabled/hidden HID touchscreen child could be omitted. The new logic uses the union of present candidates and devices explicitly reported disabled (Problem 22).
2. The previous state aggregation treated both Missing and Unknown child states as disabled whenever the Intel controller was disabled. The new status display only treats a genuinely Missing child as implicitly disabled; Unknown remains uncertain. To preserve recovery, an Unknown/Missing child is accepted as initially disabled only on the explicit Enable path when its parent controller is confirmed disabled; after re-enabling the parent, the child must reappear as Enabled or Disabled before the operation continues.
3. The previous touchscreen name match was broad. The new logic restricts selection to standard touchscreen names in HIDClass.
4. The read-only diagnostic now reports Parent, ContainerId, Manufacturer, HardwareIds, and IsPresent to help identify the internal Surface digitizer and detect external HID touchscreens.

## Checks performed in this environment

- ZIP archive integrity: passed (`unzip -t`).
- Script delimiter/string structural scan: passed for both PowerShell scripts.
- Logic-level tests: passed for present-device selection, disabled hidden-child inclusion, stale non-present enabled-device exclusion, HID/controller operation order, and conservative Missing-vs-Unknown handling.
- ICO file validation: all three icons open correctly and contain 16–256 px variants.
- File inventory: launcher, main script, read-only diagnostic, documentation, and all icon assets are present.

## Not performed

This environment is Linux and has no Windows PowerShell 5.1 runtime, WinForms desktop session, or Surface Pro 7 hardware. Therefore no claim is made that the PowerShell parser, UAC prompt, NotifyIcon events, PnP cmdlets, or physical touchscreen behavior have been run on the target machine. The first Surface test remains necessary.

## Known limitations

- Disabling the Intel Precise Touch controller can also disable Surface Pen, Surface Dial, and Windows Touch Keyboard functionality; Microsoft documents this as a Surface touch limitation.
- An external HID touchscreen exposing the same standard friendly name may also be selected. Disconnect external touch displays for the first test.
- PnP status confirmation is not proof of physical touch input state; verify with finger input on the display.

## 2.0.3 啟動診斷修正
- 啟動器不再直接隱藏所有失敗訊息：先以可見 PowerShell 執行 Parser::ParseFile 與 PnpDevice cmdlet preflight；失敗時停留並顯示錯誤。
- 主程式加入啟動階段日誌，路徑為 `%LOCALAPPDATA%\SurfaceTouchSwitch\startup.log`。
- 注意：此修正版仍需在 Windows PowerShell 5.1 / Surface Pro 7 上做實際執行驗證。

## 2.0.3 啟動器根因修正
- 根因：2.0.2 使用 `-Command` 並假設尾隨 `%SCRIPT%` 會成為 `$args[0]`；Windows PowerShell 將其併入命令列解析，`$args[0]` 為空，Parser::ParseFile 因而回報 FileReadError。
- 修正：獨立 `Preflight.ps1` 並以 `-File` 傳入 `%SCRIPT%`，避免命令列參數歧義。
- 已檢查 CMD 引號與參數傳遞結構；仍需 Windows PowerShell 5.1 實機執行確認。
