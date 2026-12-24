<p align="center">
  <img src="../snapshots/banner.png" alt="Angela Mihomo" width="100%" />
</p>

<p align="center" dir="ltr">
  <sub><a href="../README.md">简体中文</a> · <a href="README_en.md">English</a> · <a href="README_ru.md">Русский</a> · <a href="README_fa.md">فارسی</a> · <a href="README_ja.md">日本語</a> · <strong>한국어</strong></sub>
</p>

<h1 align="center">♐ Angela Mihomo</h1>
<p align="center">
  <strong>체인 프록시가 강화된 Mihomo 클라이언트</strong>
</p>

<p align="center">
  <a href="https://github.com/dukangalex/AngelaMihomo/releases"><img src="https://img.shields.io/github/v/release/dukangalex/AngelaMihomo?style=flat-square" alt="Release" /></a>
  <!-- Mihomo core badge: keep in sync with core/CORE_VERSION -->
  <a href="https://github.com/MetaCubeX/mihomo/releases/tag/v1.19.36"><img src="https://img.shields.io/badge/Mihomo%20core-v1.19.36-blueviolet?style=flat-square" alt="Mihomo core v1.19.36" /></a>
  <a href="https://github.com/dukangalex/AngelaMihomo/releases"><img src="https://img.shields.io/github/downloads/dukangalex/AngelaMihomo/total?style=flat-square" alt="Downloads" /></a>
  <a href="../LICENSE"><img src="https://img.shields.io/github/license/dukangalex/AngelaMihomo?style=flat-square" alt="License" /></a>
  <a href="https://t.me/AngelaNexus"><img src="https://img.shields.io/badge/Telegram-Channel-blue?style=flat-square&logo=telegram" alt="Telegram channel" /></a>
  <a href="https://t.me/AngelaMihomoGroup"><img src="https://img.shields.io/badge/Telegram-Group-blue?style=flat-square&logo=telegram" alt="Telegram group" /></a>
</p>

## 특징

**Angela Mihomo**는 [Mihomo](https://github.com/MetaCubeX/mihomo) 코어 기반의 크로스플랫폼 프록시 클라이언트로, 체인 프록시, 시스템 수준의 유출 방지, 설치 즉시 사용 가능한 경험에 중점을 둡니다. GPL-3.0 라이선스로 독립적으로 개발 및 배포됩니다.

* **체인 프록시 강화: 진입 홉에는 프록시 그룹을 지정할 수 있고, 출구는 설정 시 첫 번째 랜딩만 유지합니다. 생성되는 체인 랜딩 그룹에는 모든 랜딩이 표시되며 수동 선택과 자동 최적 선택이 가능합니다. 진입점이 무효가 되면 체인 전체가 끊기고, 진입점을 우회하는 직접 연결은 절대 이루어지지 않습니다.**
* **시스템 명시적 유출 방지: WebRTC 차단, 중국 공용 DNS 직접 연결, 광고 차단 등 명시적 규칙을 체인 정책과 통합하여 기본으로 적용합니다.**
* **독립 패키지 ID: Android application id는 `app.angelamihomo`로 다른 클라이언트와 함께 설치할 수 있습니다. chain.26에서 ID가 변경되어, 기존 사용자는 구 앱에서 설정을 내보낸 뒤 새 앱으로 가져와야 합니다(최초 1회).**
* **코어 및 데이터 정합: 내장 Mihomo 코어는 공식 릴리스를 따르고, 모든 런타임 데이터는 프로젝트 자체 데이터 저장소 [angelamihomo-geo](https://github.com/dukangalex/angelamihomo-geo)에서 배포됩니다 — 공식 출처만 사용하고, 각 파일마다 해시 목록과 서명을 갖추며, 앱이 매일 자동 업데이트합니다.**

- **chain.36(시험 빌드, Mihomo v1.19.36 커널)**: 내장 Tailscale(기본 꺼짐), 전 플랫폼 Rust 규칙 매칭 기본 적용, 열두 별자리 다크 테마, 데스크톱 하단 바, 한 페이지 규칙 추가, 노드 건강도(기록은 직접 켜야 함). 정식 릴리스는 시험 빌드 검수 후 나옵니다.

## 다운로드

버전 번호는 여기에 고정하지 않습니다(오래된 정보 방지). 최신 릴리스는 이 저장소의 Releases 페이지 맨 위에 있습니다.

플랫폼별 패키지는 이 저장소의 **[Releases](https://github.com/dukangalex/AngelaMihomo/releases)** 페이지에서 받을 수 있습니다(Windows, Linux, macOS, Android, Android TV).

**다른 빌드에서 마이그레이션(Android)**: v1.19.8-chain.26부터 이 앱은 자체 패키지 이름을 사용하며 다른 빌드와 함께 설치됩니다. 먼저 기존 앱에서 백업을 내보낸 뒤 이 앱에서 가져오세요.

## 사용법

구독 가져오기: 프로필 페이지에 구독 링크를 붙여넣거나 딥링크 `angelamihomo://install-config?url=<구독 링크>`를 사용합니다. 도구 상자의 구독 변환기는 기기에서 완전히 로컬로 동작합니다.

## 지원

릴리스 공지: https://t.me/AngelaNexus

토론 그룹: https://t.me/AngelaMihomoGroup

버그 신고와 기능 요청은 GitHub Issues로 제출하세요.

## 감사의 글

* **[Bettbox](https://github.com/appshubcc/Bettbox)** — 이 코드베이스의 원류가 된 프로젝트. appshubcc와 모든 기여자에게 감사합니다.
* **[FlClash](https://github.com/chen08209/FlClash)** — 계보의 기원.
* **[Mihomo](https://github.com/MetaCubeX/mihomo)** — 코어 엔진.
* **[DB-IP](https://db-ip.com)** — 도시 단위 IP 위치 및 ASN 데이터 출처(City Lite / ASN Lite — IP Geolocation by DB-IP, CC BY 4.0 사용). 프로젝트 자체 데이터 저장소에서 배포되며, 앱은 내려받은 뒤 모든 조회를 로컬에서 수행합니다.

전체 감사의 글 목록은 [메인 README](../README.md)를 참조하세요.

## 라이선스

GPL-3.0 — [LICENSE](../LICENSE) 참조. 전체 소스 코드는 이 저장소에 있습니다.
