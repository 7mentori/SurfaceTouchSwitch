# Surface Touch Switch

[繁體中文](README.zh-TW.md) · [简体中文](README.zh-CN.md) · [日本語](README.ja-JP.md) · [한국어](README.ko-KR.md) · [Deutsch](README.de-DE.md) · [Français](README.fr-FR.md) · [Español](README.es-ES.md)

A lightweight Windows system-tray touchscreen toggle designed and tested primarily for Surface Pro 7. It uses Windows PnP device enable/disable commands and does not modify the `TouchGate` registry value.

## Features
- Left-click the tray icon to toggle touchscreen state; right-click for explicit enable/disable, status refresh, and exit.
- Tray icon and notifications reflect the verified Windows PnP state.
- Optional full Surface controller mode for Surface Pro 7 configurations that require `Intel(R) Precise Touch Device` to be toggled with the HID touchscreen.
- GUI manager for install, uninstall, start, stop, and language selection.
- Starts automatically at user sign-in through Task Scheduler.
- Language is detected from Windows on first launch; the installer lets you choose manually. The choice is saved and can be changed later in the manager.

## Supported languages
English, Traditional Chinese, Simplified Chinese, Japanese, Korean, German, French, and Spanish. Missing or unsupported Windows languages fall back to English.

## Install
1. Download and extract the release ZIP to any folder.
2. Double-click `SurfaceTouchSwitch-Manager.vbs`.
3. Select a language in the manager (Automatic follows the Windows display language) and click **Install / Update**. Existing installations can be updated in place.
4. Approve the Windows UAC prompt. The app is installed under `%LOCALAPPDATA%\Programs\SurfaceTouchSwitch` and starts at sign-in.
5. The extracted folder can be deleted after installation. A **Surface Touch Switch** shortcut is added to the Start Menu; open it to change the language later and click **Apply language**.

## Use
- Left-click the tray icon: toggle touchscreen.
- Right-click: enable, disable, refresh status, or exit.
- The app shows a “switching” notification while Windows re-enumerates devices. Avoid repeated clicks during this period.

## Compatibility and safety notes
- Windows 10 (version 2004 or later) or Windows 11; Windows PowerShell 5.1; PnpDevice module; Windows Forms.
- Administrator permission is required for PnP device changes.
- On some Surface Pro 7 driver configurations, disabling the full touch controller can also affect Surface Pen, Surface Dial, or the touch keyboard. This is a hardware/driver limitation, not something the app can guarantee to avoid. The app displays a first-run confirmation before using full controller mode.
- External HID touchscreens with matching device names may also be affected. Disconnect unrelated external touchscreens before first testing.
- The app does not automatically re-enable touch when it exits. Re-enable touch from the tray menu before exiting if necessary.

## Uninstall
Open the manager and click **Uninstall**, then approve UAC. The scheduled task and installed program files are removed; diagnostic logs remain under `%LOCALAPPDATA%\SurfaceTouchSwitch`.

## Project structure
- `TouchSwitch.ps1` — PnP control and tray application.
- `SurfaceTouchSwitch-Manager.ps1` — GUI manager and language settings.
- `Localization.ps1` and `locales/*.json` — language detection and translation resources.
- `Install-TouchSwitch.ps1` / `Uninstall-TouchSwitch.ps1` — installation lifecycle.
- `assets/` — tray icons.

## Validation
The package can be statically inspected and ZIP integrity checked in the development environment. Actual Windows PowerShell 5.1, UAC, Task Scheduler, toast notification, and Surface Pro 7 hardware behavior must be verified on a Windows device. Please report your Windows version, selected language, and relevant log when filing an issue.

## Contributing
Translation improvements are welcome. Add or update a locale JSON file using the existing keys, preserve UTF-8 encoding, and test the manager and tray notifications on Windows. Please do not change PnP matching or device transition logic as part of a translation-only change.

## License
MIT License. See [LICENSE](LICENSE).
