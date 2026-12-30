# Surface Touch Switch v3.0.0

[English](README.md) · [繁體中文](README.zh-TW.md) · [简体中文](README.zh-CN.md) · [日本語](README.ja-JP.md) · [한국어](README.ko-KR.md) · [Deutsch](README.de-DE.md) · [Français](README.fr-FR.md)

[**SurfaceTouchSwitch.exe**](https://github.com/7mentori/SurfaceTouchSwitch/releases/download/v3.0.0/SurfaceTouchSwitch.exe) · Windows 10 (2004+) / 11 x64 · .NET Framework 4.8 · 190 KiB

Controla la pantalla táctil de Surface Pro 7 desde la bandeja del sistema. Cierra la versión anterior y ejecuta el EXE portátil con permisos de administrador. Un clic izquierdo cambia el estado y muestra una sola notificación. El clic derecho permite activar o desactivar la pantalla, configurar el inicio automático o salir.

Si usabas el inicio automático en la beta, desactívalo y vuelve a activarlo en esta versión. Ten a mano un ratón o teclado. El lápiz y otras pantallas táctiles pueden verse afectados. Salir conserva el estado actual. El EXE no tiene firma digital.

[MIT](LICENSE) · [v3.0.0](https://github.com/7mentori/SurfaceTouchSwitch/releases/tag/v3.0.0)

<details>
<summary>v2.3.2 · PowerShell / VBS</summary>


Herramienta de Windows en la bandeja del sistema para alternar la pantalla táctil, diseñada principalmente para Surface Pro 7. Utiliza las funciones PnP de Windows y no modifica el valor de registro `TouchGate`.

## Características

Haz clic izquierdo en el icono para alternar el táctil. El menú contextual permite activarlo, desactivarlo, actualizar el estado o salir. La interfaz permite instalar, desinstalar, iniciar, detener y elegir el idioma. Detecta automáticamente el idioma de Windows y permite elegirlo manualmente durante la instalación.

## Idiomas compatibles

English, 繁體中文, 简体中文, 日本語, 한국어, Deutsch, Français y Español. Los idiomas de Windows no compatibles usan inglés.

## Instalación

Descarga y extrae el ZIP, ejecuta `SurfaceTouchSwitch-Manager.vbs`, elige el idioma y pulsa Instalar. Acepta UAC. Se instala en `%LOCALAPPDATA%\Programs\SurfaceTouchSwitch` y se inicia al iniciar sesión en Windows. Se añade un acceso directo al menú Inicio para cambiar el idioma más adelante.

## Uso

Clic izquierdo para alternar; clic derecho para abrir el menú. Durante el cambio aparece una notificación; evita hacer clic repetidamente.

## Compatibilidad y advertencias

Se requiere Windows 10 versión 2004 o posterior o Windows 11, Windows PowerShell 5.1 y el módulo PnpDevice. Los cambios PnP requieren permisos de administrador. En algunas configuraciones de Surface Pro 7, desactivar el controlador táctil completo también puede afectar a Surface Pen, Surface Dial o al teclado táctil. Las pantallas táctiles externas con un nombre HID coincidente también pueden verse afectadas. Al salir, el táctil no se reactiva automáticamente.

## Desinstalación

En el administrador, pulsa Desinstalar y acepta UAC. Se eliminan la tarea programada y los archivos; los registros permanecen en `%LOCALAPPDATA%\SurfaceTouchSwitch`.

## License

MIT License. See [LICENSE](LICENSE).

</details>
