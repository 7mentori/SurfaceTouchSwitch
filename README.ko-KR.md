# Surface Touch Switch v3.0.0

[English](README.md) · [繁體中文](README.zh-TW.md) · [简体中文](README.zh-CN.md) · [日本語](README.ja-JP.md) · [Deutsch](README.de-DE.md) · [Français](README.fr-FR.md) · [Español](README.es-ES.md)

[**SurfaceTouchSwitch.exe**](https://github.com/7mentori/SurfaceTouchSwitch/releases/download/v3.0.0/SurfaceTouchSwitch.exe) · Windows 10 (2004+) / 11 x64 · .NET Framework 4.8 · 190 KiB

Surface Pro 7 터치스크린을 시스템 트레이에서 전환합니다. 이전 버전을 종료하고 설치 없이 EXE를 관리자 권한으로 실행하세요. 왼쪽 클릭으로 전환하면 완료 알림이 한 번 표시됩니다. 오른쪽 클릭으로 활성화, 비활성화, 자동 시작 또는 종료를 선택합니다.

베타 버전에서 자동 시작을 사용했다면 새 버전에서 껐다가 다시 켜세요. 마우스나 키보드를 준비하세요. 펜과 외부 터치스크린에도 영향을 줄 수 있습니다. 종료해도 터치 상태가 유지됩니다. 서명되지 않은 EXE입니다.

[MIT](LICENSE) · [v3.0.0](https://github.com/7mentori/SurfaceTouchSwitch/releases/tag/v3.0.0)

<details>
<summary>v2.3.2 · PowerShell / VBS</summary>


Surface Pro 7용 Windows 시스템 트레이 터치스크린 전환 도구입니다. Windows PnP 장치 활성화／비활성화 기능을 사용하며 `TouchGate` 레지스트리 값은 수정하지 않습니다.

## 기능

트레이 아이콘을 왼쪽 클릭하여 터치를 전환합니다. 오른쪽 클릭 메뉴에서 켜기, 끄기, 상태 새로 고침 및 종료를 선택할 수 있습니다. GUI에서 설치, 제거, 시작, 중지 및 언어 설정을 지원합니다. 최초 실행 시 Windows 언어를 감지하며 설치 중 수동 선택도 가능합니다.

## 지원 언어

English, 繁體中文, 简体中文, 日本語, 한국어, Deutsch, Français, Español. 지원되지 않는 Windows 언어는 영어로 표시됩니다.

## 설치

ZIP을 다운로드하고 압축을 푼 뒤 `SurfaceTouchSwitch-Manager.vbs`를 실행합니다. 언어를 선택하고 Install을 누른 다음 UAC를 승인합니다. `%LOCALAPPDATA%\Programs\SurfaceTouchSwitch`에 설치되며 Windows 로그인 시 자동 시작됩니다. 시작 메뉴에 관리 도구 바로 가기가 추가되어 나중에 언어를 변경할 수 있습니다.

## 사용

왼쪽 클릭으로 전환합니다. 오른쪽 클릭 메뉴에서 켜기, 끄기, 상태 새로 고침 또는 종료를 선택합니다. 전환 중 알림이 표시되므로 반복 클릭하지 마세요.

## 호환성 및 주의사항

Windows 10 2004 이상 또는 Windows 11, Windows PowerShell 5.1 및 PnpDevice 모듈이 필요합니다. PnP 변경에는 관리자 권한이 필요합니다. 일부 Surface Pro 7 드라이버 구성에서는 전체 터치 컨트롤러를 끄면 Surface Pen, Surface Dial 또는 터치 키보드에도 영향을 줄 수 있습니다. 같은 HID 이름을 가진 외부 터치스크린도 영향을 받을 수 있습니다. 종료 시 터치는 자동으로 복원되지 않습니다.

## 제거

관리자 도구에서 Uninstall을 누르고 UAC를 승인합니다. 예약 작업과 프로그램 파일이 제거되며 로그는 `%LOCALAPPDATA%\SurfaceTouchSwitch`에 남습니다.

## License

MIT License. See [LICENSE](LICENSE).

</details>
