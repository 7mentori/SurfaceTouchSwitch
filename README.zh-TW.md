# Surface Touch Switch v3.0.0

[English](README.md) · [简体中文](README.zh-CN.md) · [日本語](README.ja-JP.md) · [한국어](README.ko-KR.md) · [Deutsch](README.de-DE.md) · [Français](README.fr-FR.md) · [Español](README.es-ES.md)

[**SurfaceTouchSwitch.exe**](https://github.com/7mentori/SurfaceTouchSwitch/releases/download/v3.0.0/SurfaceTouchSwitch.exe) · Windows 10 (2004+) / 11 x64 · .NET Framework 4.8 · 190 KiB

從 Windows 系統匣一鍵切換 Surface Pro 7 觸控螢幕。單一免安裝執行檔，內建八種語言和圖示。

1. 先接好滑鼠或鍵盤，結束舊版。執行下載的 EXE 並同意管理員權限，無須執行安裝腳本。
2. 左鍵切換，成功後只通知一次。右鍵可選「啟用」、「禁用」、「跟隨開機啟動」或「離開」。
3. 跟隨開機啟動會建立登入排程及 Program Files 下的受保護副本。取消勾選會移除排程並保留副本。**若 Beta 已開啟此功能，請在正式版取消勾選再勾回**，更新登入時執行的副本。

**停用前請留意**　控制器可能同時影響手寫筆、Dial、觸控鍵盤及外接觸控螢幕。離開程式會保留目前狀態。需要手動恢復時，請在裝置管理員先啟用 Intel(R) Precise Touch Device，再啟用符合 HID 標準的觸控式螢幕。

執行檔尚未數位簽章。C# 版使用 Windows PnPUtil，執行時無須 PowerShell 或 VBS。[建置與復原說明](native/README.md) · [更新紀錄](CHANGELOG.md)

[MIT](LICENSE) · [v3.0.0](https://github.com/7mentori/SurfaceTouchSwitch/releases/tag/v3.0.0)

<details>
<summary>v2.3.2 · PowerShell / VBS</summary>


Surface Pro 7 專用的 Windows 系統匣觸控開關。使用 Windows PnP 裝置啟用／停用機制，不修改 `TouchGate` 登錄值。

## 功能

左鍵點擊系統匣圖示即可切換觸控；右鍵可明確啟用／停用、重新讀取狀態或結束程式。系統匣圖示與通知會依 Windows PnP 驗證狀態更新。提供安裝、解除安裝、啟動、停止與語言選擇 GUI。首次依 Windows 語言自動選擇，也可在安裝時手動指定，安裝後可從管理工具更改。

## 支援語言

繁體中文、English、简体中文、日本語、한국어、Deutsch、Français、Español。未支援的 Windows 語言預設使用英文。

## 安裝

下載並解壓縮 ZIP，雙擊 `SurfaceTouchSwitch-Manager.vbs`，選擇語言後按「安裝」，並同意 UAC。程式安裝於 `%LOCALAPPDATA%\Programs\SurfaceTouchSwitch`，登入 Windows 時自動啟動。安裝完成後可刪除解壓縮資料夾。開始功能表會新增 Surface Touch Switch 捷徑，可隨時開啟管理工具更改語言。

## 使用

左鍵切換觸控；右鍵選單可啟用、停用、更新狀態或結束。切換時會顯示等待通知，請勿重複點擊。

## 相容性與注意事項

支援 Windows 10 2004 以上或 Windows 11、Windows PowerShell 5.1、PnpDevice 模組。變更 PnP 裝置需要管理員權限。部分 Surface Pro 7 驅動組合停用完整觸控控制器時，也可能影響 Surface Pen、Surface Dial 或觸控鍵盤；這是硬體／驅動限制。符合相同 HID 名稱的外接觸控螢幕也可能受影響。程式結束時不會自動恢復觸控。

## 解除安裝

開啟管理工具並按「解除安裝」，同意 UAC。排程工作與程式檔案會移除，診斷記錄保留於 `%LOCALAPPDATA%\SurfaceTouchSwitch`。

## License

MIT License. See [LICENSE](LICENSE).

</details>
