# Surface Touch Switch

[English](README.md) · [繁體中文](README.zh-TW.md) · [日本語](README.ja-JP.md) · [한국어](README.ko-KR.md) · [Deutsch](README.de-DE.md) · [Français](README.fr-FR.md) · [Español](README.es-ES.md)

面向 Surface Pro 7 的 Windows 系统托盘触摸屏开关。使用 Windows PnP 设备启用／禁用机制，不修改 `TouchGate` 注册表值。

## 功能

左键点击托盘图标即可切换触摸；右键可启用／禁用、刷新状态或退出。支持图形化安装、卸载、启动、停止和语言选择。首次根据 Windows 语言自动选择，也可在安装时手动选择，之后可在管理工具中更改。

## 支持语言

简体中文、English、繁體中文、日本語、한국어、Deutsch、Français、Español。未支持的 Windows 语言默认使用英语。

## 安装

下载并解压 ZIP，双击 `SurfaceTouchSwitch-Manager.vbs`，选择语言并点击“安装”，然后批准 UAC。程序安装到 `%LOCALAPPDATA%\Programs\SurfaceTouchSwitch`，并在登录 Windows 时自动启动。安装后可删除解压目录。开始菜单会新增 Surface Touch Switch 快捷方式，可随时打开管理工具更改语言。

## 使用

左键切换触摸；右键菜单可启用、禁用、刷新状态或退出。切换过程中会显示等待通知，请勿重复点击。

## 兼容性与注意事项

支持 Windows 10 2004 或更高版本及 Windows 11、Windows PowerShell 5.1 和 PnpDevice 模块。更改 PnP 设备需要管理员权限。部分 Surface Pro 7 驱动配置下，禁用完整触摸控制器可能同时影响 Surface Pen、Surface Dial 或触摸键盘。匹配相同 HID 名称的外接触摸屏也可能受到影响。程序退出时不会自动恢复触摸。

## 卸载

打开管理工具并点击“卸载”，批准 UAC。计划任务和程序文件将被删除，诊断日志保留在 `%LOCALAPPDATA%\SurfaceTouchSwitch`。

## License

MIT License. See [LICENSE](LICENSE).
