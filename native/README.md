# Surface Touch Switch 3.0.0-beta.3

本目錄是 C# WinForms 測試版。上層的 PowerShell 與 VBS 仍是 v2.3.2。兩版共用系統匣單一執行個體鎖，不能同時操作。

## 不移除 v2 的試用方式

1. 接上鍵盤與觸控板或滑鼠。確認可用其他方式操作電腦，再從 v2 的系統匣右鍵選單結束程式。
2. 雙擊 bin\beta3\SurfaceTouchSwitch.exe，同意 UAC。首次遇到 Intel 控制器會詢問是否允許完整控制器模式。按否會結束程式。啟動不會自行開關觸控。
3. 核對圖示與目前狀態。左鍵切換。右鍵選單為「啟用」、「禁用」、「跟隨開機啟動」、「離開」。驗證成功後只通知一次，無須等通知消失。介面沿用既有語言偏好，預設跟隨 Windows，支援八種語言。切換可能影響手寫筆、Dial、觸控鍵盤及符合名稱的外接觸控螢幕。
4. 驗證兩個方向的實際觸控，特別是停用後結束再開啟的情境。請在結束前恢復想保留的狀態，結束和解除安裝都不會自動還原。
5. 要回 v2，先結束 v3，再從開始功能表的 v2 管理工具啟動舊版。未勾選開機啟動時，試用不會新增登入排程。若觸控未恢復，可用滑鼠在裝置管理員依序啟用 Intel(R) Precise Touch Device 及 HID-compliant touch screen。

## 跟隨開機啟動

免安裝版只需一個 x64 EXE。勾選後程式會在 Program Files 下該帳號的 SurfaceTouchSwitch3 目錄內保留 Startup 副本，讓登入排程從受保護的位置啟動。取消勾選會移除 v3 排程，保留副本。更換免安裝版時，如要更新登入使用的副本，從新版取消勾選再勾回。若 v2 排程仍啟用，程式會先詢問是否停用它。日後取消 v3 自動啟動不會自動恢復 v2 排程。

## 安裝與移除（另供開發測試）

適用 Windows 10 2004 以上或 Windows 11 x64，需 .NET Framework 4.8，請以有管理員權限的同一帳號操作。兩個 EXE 均未數位簽章。

確認試用正常後，先結束免安裝版。若已安裝 v2，請先保留其安裝包，再用 v2 管理工具解除安裝。Setup.exe 偵測到原安裝目錄的 v2 管理工具會停止安裝，不會自行移除 v2。

雙擊 bin\dev3\Setup.exe，選擇介面語言後安裝。安裝到 Program Files 下以使用者 SID 區分的目錄，新增目前帳號的登入排程、開始功能表管理捷徑及 Windows 設定中的解除安裝項目。管理工具可啟動、停止程式及套用語言。移除後若執行檔仍遭 Windows 鎖定，將於重新開機時清除。保留 HKCU\Software\SurfaceTouchSwitch3 偏好及 %LOCALAPPDATA%\SurfaceTouchSwitch\v3.log 錯誤紀錄。

## 從專案根目錄建置

    powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\native\build.ps1 -Probe

使用 Windows 內建的 .NET Framework x64 C# 編譯器。建置時直接嵌入上層 locales 與 assets。執行時使用 cfgmgr32 讀取狀態及系統 PnPUtil 變更裝置，無須 PowerShell 或 VBS。Tests.exe 是開發測試程式，不需散布。-Probe 只讀取實機裝置，不執行切換。

## 發布前仍需實機驗證

- 比對開關前後的觸控、手寫筆、觸控板及圖示。測試連點、睡眠喚醒與重新啟動。
- 檢查安裝、再次安裝、電池供電登入自動啟動、變更語言、解除安裝及重裝。
- 記錄常駐記憶體與切換時間，和 v2.3.2 比較。
