# Surface Touch Switch v3.0.0

[English](README.md) · [繁體中文](README.zh-TW.md) · [简体中文](README.zh-CN.md) · [한국어](README.ko-KR.md) · [Deutsch](README.de-DE.md) · [Français](README.fr-FR.md) · [Español](README.es-ES.md)

[**SurfaceTouchSwitch.exe**](https://github.com/7mentori/SurfaceTouchSwitch/releases/download/v3.0.0/SurfaceTouchSwitch.exe) · Windows 10 (2004+) / 11 x64 · .NET Framework 4.8 · 190 KiB

Surface Pro 7 のタッチ操作を通知領域から切り替えます。旧版を終了し、インストール不要の EXE を管理者権限で実行します。左クリックで切り替えると、完了時に一度だけ通知されます。右クリックで有効化、無効化、自動起動、終了を選べます。

ベータ版で自動起動を設定済みの場合は、新版で一度オフにしてからオンにしてください。マウスやキーボードを用意してください。ペンや外部タッチ画面にも影響する場合があります。終了時にタッチ状態は変わりません。EXE は未署名です。

[MIT](LICENSE) · [v3.0.0](https://github.com/7mentori/SurfaceTouchSwitch/releases/tag/v3.0.0)

<details>
<summary>v2.3.2 · PowerShell / VBS</summary>


Surface Pro 7 向けの Windows タッチスクリーン切替ツールです。Windows PnP の有効／無効機能を使用し、`TouchGate` レジストリ値は変更しません。

## 機能

通知領域アイコンを左クリックしてタッチを切り替えます。右クリックで有効化、無効化、状態更新、終了を選択できます。GUI からインストール、アンインストール、起動、停止、言語設定が可能です。初回は Windows の表示言語を自動検出し、インストール時に手動選択もできます。

## 対応言語

English、繁體中文、简体中文、日本語、한국어、Deutsch、Français、Español。未対応の Windows 言語では英語を使用します。

## インストール

ZIP をダウンロードして展開し、`SurfaceTouchSwitch-Manager.vbs` を実行します。言語を選択して Install を押し、UAC を許可してください。`%LOCALAPPDATA%\Programs\SurfaceTouchSwitch` にインストールされ、サインイン時に自動起動します。スタートメニューに管理ツールのショートカットが追加され、後から言語を変更できます。

## 使い方

左クリックで切替。右クリックメニューから有効化、無効化、状態更新、終了ができます。切替中は通知が表示されるため、連続クリックしないでください。

## 互換性と注意

Windows 10 2004 以降または Windows 11、Windows PowerShell 5.1、PnpDevice モジュールが必要です。PnP 変更には管理者権限が必要です。一部の Surface Pro 7 構成では、コントローラーを無効にすると Surface Pen、Surface Dial、タッチキーボードにも影響する場合があります。同じ HID 名の外部タッチスクリーンにも影響する可能性があります。終了時にタッチは自動復帰しません。

## アンインストール

管理ツールで Uninstall を押し、UAC を許可します。タスクとプログラムファイルを削除し、診断ログは `%LOCALAPPDATA%\SurfaceTouchSwitch` に残します。

## License

MIT License. See [LICENSE](LICENSE).

</details>
