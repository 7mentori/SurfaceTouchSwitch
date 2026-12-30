# Surface Touch Switch v3.0.0

[English](README.md) · [繁體中文](README.zh-TW.md) · [简体中文](README.zh-CN.md) · [日本語](README.ja-JP.md) · [한국어](README.ko-KR.md) · [Français](README.fr-FR.md) · [Español](README.es-ES.md)

[**SurfaceTouchSwitch.exe**](https://github.com/7mentori/SurfaceTouchSwitch/releases/download/v3.0.0/SurfaceTouchSwitch.exe) · Windows 10 (2004+) / 11 x64 · .NET Framework 4.8 · 190 KiB

Schalten Sie den Touchscreen des Surface Pro 7 über den Infobereich um. Beenden Sie die alte Version und starten Sie die portable EXE mit Administratorrechten. Ein Linksklick schaltet um und eine Meldung bestätigt den Wechsel. Per Rechtsklick können Sie Touch aktivieren, deaktivieren, den Autostart einstellen oder die App beenden.

Bei aktivem Beta-Autostart schalten Sie ihn in der neuen Version aus und wieder ein. Halten Sie Maus oder Tastatur bereit. Stift und externe Touchscreens können betroffen sein. Beim Beenden bleibt der Zustand erhalten. Die EXE ist nicht signiert.

[MIT](LICENSE) · [v3.0.0](https://github.com/7mentori/SurfaceTouchSwitch/releases/tag/v3.0.0)

<details>
<summary>v2.3.2 · PowerShell / VBS</summary>


Ein Windows-Tool für die Taskleiste zum Umschalten des Touchscreens, primär für Surface Pro 7. Es verwendet die Windows-PnP-Gerätefunktionen und ändert nicht den Registrierungswert `TouchGate`.

## Funktionen

Linksklick auf das Taskleistensymbol schaltet den Touchscreen um. Per Rechtsklick stehen Aktivieren, Deaktivieren, Status aktualisieren und Beenden zur Verfügung. Die GUI unterstützt Installation, Deinstallation, Start, Stopp und Sprachauswahl. Die Windows-Sprache wird automatisch erkannt; bei der Installation ist eine manuelle Auswahl möglich.

## Sprachen

English, 繁體中文, 简体中文, 日本語, 한국어, Deutsch, Français und Español. Nicht unterstützte Windows-Sprachen verwenden Englisch.

## Installation

ZIP herunterladen und entpacken, `SurfaceTouchSwitch-Manager.vbs` starten, Sprache wählen und Installieren anklicken. UAC bestätigen. Installation unter `%LOCALAPPDATA%\Programs\SurfaceTouchSwitch`; automatischer Start bei der Anmeldung.

## Verwendung

Linksklick schaltet um. Rechtsklick öffnet das Menü. Während des Umschaltens erscheint eine Benachrichtigung; bitte nicht wiederholt klicken.

## Kompatibilität und Hinweise

Windows 10 Version 2004 oder neuer bzw. Windows 11, Windows PowerShell 5.1 und das PnpDevice-Modul sind erforderlich. PnP-Änderungen benötigen Administratorrechte. Bei manchen Surface-Pro-7-Treibern kann das Deaktivieren des vollständigen Touch-Controllers auch Surface Pen, Surface Dial oder die Bildschirmtastatur beeinträchtigen. Externe HID-Touchscreens mit passendem Namen können ebenfalls betroffen sein. Beim Beenden wird Touch nicht automatisch wieder aktiviert.

## Deinstallation

Im Manager auf Deinstallieren klicken und UAC bestätigen. Aufgabe und Programmdateien werden entfernt; Protokolle bleiben unter `%LOCALAPPDATA%\SurfaceTouchSwitch` erhalten.

## License

MIT License. See [LICENSE](LICENSE).

</details>
