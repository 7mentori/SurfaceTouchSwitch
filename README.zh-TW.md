# Surface Touch Switch

[English](README.md) · [简体中文](README.zh-CN.md) · [日本語](README.ja-JP.md) · [한국어](README.ko-KR.md) · [Deutsch](README.de-DE.md) · [Français](README.fr-FR.md) · [Español](README.es-ES.md)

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
