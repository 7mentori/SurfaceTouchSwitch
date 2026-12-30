# Surface Touch Switch v3.0.0

[English](README.md) · [繁體中文](README.zh-TW.md) · [简体中文](README.zh-CN.md) · [日本語](README.ja-JP.md) · [한국어](README.ko-KR.md) · [Deutsch](README.de-DE.md) · [Español](README.es-ES.md)

[**SurfaceTouchSwitch.exe**](https://github.com/7mentori/SurfaceTouchSwitch/releases/download/v3.0.0/SurfaceTouchSwitch.exe) · Windows 10 (2004+) / 11 x64 · .NET Framework 4.8 · 190 KiB

Activez ou désactivez l’écran tactile de la Surface Pro 7 depuis la zone de notification. Quittez la version précédente et lancez le fichier EXE portable avec les droits administrateur. Un clic gauche bascule le tactile avec une seule notification de confirmation. Un clic droit permet d’activer ou désactiver le tactile, de régler le démarrage automatique ou de quitter.

Si le démarrage automatique était actif dans la bêta, désactivez-le puis réactivez-le dans cette version. Prévoyez une souris ou un clavier. Le stylet et les écrans tactiles externes peuvent être affectés. Quitter conserve l’état actuel. Le fichier EXE est non signé.

[MIT](LICENSE) · [v3.0.0](https://github.com/7mentori/SurfaceTouchSwitch/releases/tag/v3.0.0)

<details>
<summary>v2.3.2 · PowerShell / VBS</summary>


Outil Windows de zone de notification permettant de basculer l’écran tactile, conçu principalement pour Surface Pro 7. Utilise les commandes PnP de Windows sans modifier la valeur de registre `TouchGate`.

## Fonctionnalités

Cliquez avec le bouton gauche sur l’icône pour basculer le tactile. Le menu contextuel permet de l’activer, le désactiver, actualiser l’état ou quitter. L’interface permet l’installation, la désinstallation, le démarrage, l’arrêt et le choix de langue. La langue Windows est détectée automatiquement ; un choix manuel est possible pendant l’installation.

## Langues prises en charge

English, 繁體中文, 简体中文, 日本語, 한국어, Deutsch, Français et Español. Les langues Windows non prises en charge utilisent l’anglais.

## Installation

Téléchargez et extrayez le ZIP, lancez `SurfaceTouchSwitch-Manager.vbs`, choisissez la langue puis cliquez sur Installer. Autorisez UAC. Installation dans `%LOCALAPPDATA%\Programs\SurfaceTouchSwitch`, avec démarrage automatique à la connexion. Un raccourci dans le menu Démarrer permet de modifier la langue ultérieurement.

## Utilisation

Clic gauche pour basculer ; clic droit pour ouvrir le menu. Une notification apparaît pendant le changement : évitez les clics répétés.

## Compatibilité et précautions

Windows 10 version 2004 ou ultérieure ou Windows 11, Windows PowerShell 5.1 et le module PnpDevice sont requis. Les changements PnP nécessitent des droits administrateur. Sur certaines configurations Surface Pro 7, désactiver le contrôleur tactile complet peut aussi affecter Surface Pen, Surface Dial ou le clavier tactile. Des écrans tactiles externes portant un nom HID correspondant peuvent également être affectés. Le tactile n’est pas réactivé automatiquement à la fermeture.

## Désinstallation

Dans le gestionnaire, cliquez sur Désinstaller et autorisez UAC. La tâche planifiée et les fichiers sont supprimés ; les journaux restent dans `%LOCALAPPDATA%\SurfaceTouchSwitch`.

## License

MIT License. See [LICENSE](LICENSE).

</details>
