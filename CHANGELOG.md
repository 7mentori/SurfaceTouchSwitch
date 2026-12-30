# Changelog

## v3.0.0

- Distribute one portable Windows x64 executable with embedded icons and eight languages. No PowerShell or VBS is needed at runtime.
- Identify touchscreen HID collections by hardware usage as well as localized device names. Recheck device state after switching and attempt rollback on failure.
- Show one confirmation after a successful switch. Right-click for Enable, Disable, Start with Windows, or Exit.
- Make sign-in startup optional. To update a previously enabled startup copy, turn it off and back on from the new executable.

## v2.3.2
- Fixed an installer self-termination issue. Process cleanup now targets only PowerShell processes whose `-File` argument points to `TouchSwitch.ps1`, and explicitly excludes the current process.
- Applied the same precise process matching to the Manager Stop and language-apply restart actions.
- Retained the multilingual installation and language-selection behavior introduced in v2.3.0/v2.3.1.

## v2.3.1
- Fixed the Manager language Apply action: after saving the selected language, the Manager relaunches and displays its interface in the chosen language immediately.
- When the tray app is installed, applying a language restarts it with the newly selected locale.
- Improved automatic language detection by preferring the Windows UI language override, then falling back to the current UI culture.
- Language selection remains saved for subsequent Manager launches, and Install/Update passes the selected language to the installer.

## v2.3.0 - Multilingual release
- Added automatic Windows UI language detection with English fallback.
- Added manual language selection during installation and persistent language preference.
- Added language setting in the GUI Manager; applying a new language restarts the tray app.
- Localized tray menu, state text, progress/success/error notifications, and first-run controller warning.
- Added English, Traditional Chinese, Simplified Chinese, Japanese, Korean, German, French, and Spanish locale resources.
- Added multilingual README files and MIT License.
- Kept PnP matching, device transition order, rollback, verification, and tray interaction logic unchanged.
- The installed Manager includes its installer/uninstaller scripts and launcher, and a Start Menu shortcut is created for later settings changes.

## 2.0.3
- 修正觸控裝置偵測：同時考慮目前存在的裝置，以及 Windows 明確回報 Problem Code 22 的停用裝置，避免只要還有其他觸控裝置存在就漏掉隱藏的子裝置。
- 將觸控螢幕名稱比對改為較嚴格的 HID 名稱與 HIDClass 篩選，減少誤選其他裝置的風險。
- 狀態顯示不再把 Unknown 一律當成 Disabled；若控制器已確認停用，允許啟用流程暫時容忍 HID 子裝置 Missing/Unknown，但必須等子裝置重新列舉且回報 Enabled/Disabled 才繼續。
- 擴充唯讀診斷，新增 IsPresent、Parent、ContainerId、Manufacturer、HardwareIds，方便確認 Surface 內建觸控裝置與外接裝置的差異。
- 首次確認視窗補充外接觸控螢幕可能受到影響的提醒。

## 2.0.0
- 移除不保證即時生效的 TouchGate 登錄切換方式。
- 改用 Windows PnPDevice 裝置啟用／停用命令。
- 依 Surface Pro 7 案例同時辨識 Intel(R) Precise Touch Device 與一個或多個 HID touchscreen 裝置。
- 依 PnP Problem Code 22 回讀狀態；加入混合狀態圖示與切換後驗證。
- 加入 UAC 提權、單一執行個體、失敗時盡力回復、唯讀診斷腳本。
- 對 Intel 控制器可能影響 Surface Pen 的風險加上首次啟動提示。
- 加入首次實機測試清單，明確區分 PnP 狀態檢查與實際面板觸控測試。

## 2.0.3
- 修正啟動器診斷不足：啟動前先在可見視窗解析 PowerShell 腳本並確認 PnpDevice 指令存在。
- 加入啟動階段紀錄至 `%LOCALAPPDATA%\SurfaceTouchSwitch\startup.log`，記錄 UAC、模組載入、裝置偵測及系統匣初始化階段。

## 2.0.3
- 修正 2.0.2 啟動器的根本錯誤：`powershell.exe -Command` 不會以預期方式將尾隨的腳本路徑放入 `$args[0]`，導致 Parser::ParseFile 收到空路徑。
- 將前置檢查獨立為 `Preflight.ps1`，由 `powershell.exe -File` 明確傳入主程式路徑。
- 前置檢查結果及失敗原因寫入 startup.log。

## v2.1.0 - 2026-12-30
- Added one-time elevated installer and uninstaller.
- Installs the tested v2.0.3 tray app under the current user's LocalAppData Programs folder.
- Registers a per-user AtLogOn scheduled task with highest privileges, so touchscreen PnP control can start at sign-in without repeated UAC prompts.
- The underlying v2.0.3 touchscreen control logic is unchanged.

## v2.1.1
- Fixed installer launch/elevation: removed fragile nested CMD/PowerShell argument-array quoting.
- Installer now self-elevates with a quoted `-File` path, waits for the elevated process, and reports its exit code.
- Added install.log and explicit source-file validation/error reporting.


## v2.1.2
- 修正解除安裝 CMD 的巢狀引號與參數傳遞問題：改為直接以 `-File` 執行 PowerShell 腳本。
- 解除安裝腳本自行處理 UAC 提權，並新增 `%LOCALAPPDATA%\\SurfaceTouchSwitch\\uninstall.log` 診斷記錄。


## v2.2.0
- 新增 GUI 管理介面（安裝／解除安裝／啟動／停止）。
- 安裝時將管理介面一併複製至固定安裝位置。
- 切換觸控時顯示進度提示並暫時停用選單項目，降低重複操作。


## v2.2.1
- 修正 VBS 啟動器編碼：改為 Windows Script Host 可正確辨識的 UTF-16 LE BOM，避免 UTF-8 BOM 被當成非法字元而出現 800A0408。
- 增加管理介面 PowerShell 檔案存在檢查及清楚的錯誤提示。
