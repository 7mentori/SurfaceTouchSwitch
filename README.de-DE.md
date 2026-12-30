# Surface Touch Switch

[English](README.md) · [繁體中文](README.zh-TW.md) · [简体中文](README.zh-CN.md) · [日本語](README.ja-JP.md) · [한국어](README.ko-KR.md) · [Français](README.fr-FR.md) · [Español](README.es-ES.md)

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
