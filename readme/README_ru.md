<p align="center">
  <img src="../snapshots/banner.png" alt="Angela Mihomo" width="100%" />
</p>

<p align="center" dir="ltr">
  <sub><a href="../README.md">简体中文</a> · <a href="README_en.md">English</a> · <strong>Русский</strong> · <a href="README_fa.md">فارسی</a> · <a href="README_ja.md">日本語</a> · <a href="README_ko.md">한국어</a></sub>
</p>

<h1 align="center">♐ Angela Mihomo</h1>
<p align="center">
  <strong>Клиент Mihomo с расширенной поддержкой цепочечных прокси</strong>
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

## Возможности

**Angela Mihomo** — кроссплатформенный прокси-клиент на ядре [Mihomo](https://github.com/MetaCubeX/mihomo) с акцентом на цепочечные прокси, системную защиту от утечек и работу «из коробки». Разрабатывается и публикуется независимо под лицензией GPL-3.0.

* **Цепочечные прокси: входной переход может быть группой прокси; выход при настройке сохраняет только первую точку приземления, а сгенерированная группа цепочечного приземления показывает все точки — с ручным выбором и автоматическим выбором лучшей; при отказе входа вся цепочка разрывается, и трафик никогда не идёт напрямую в обход входа.**
* **Системная защита от утечек: блокировка WebRTC, прямой доступ к публичным DNS Китая, блокировка рекламы и другие явные правила, объединённые с политикой цепочки.**
* **Независимый идентификатор пакета: Android application id `app.angelamihomo`, установка рядом с другими клиентами. В chain.26 идентификатор изменён: пользователям старых версий нужно один раз экспортировать конфигурацию в старом приложении и импортировать в новом.**
* **Ядро и данные: ядро соответствует официальным релизам Mihomo. Все данные времени выполнения распространяются из собственного репозитория данных проекта [angelamihomo-geo](https://github.com/dukangalex/angelamihomo-geo) — только официальные источники, каждый файл снабжён хеш-манифестом и подписью, приложение обновляет их ежедневно.**

- **chain.36 (пробная сборка, ядро Mihomo v1.19.36)**: встроенный Tailscale (выключен по умолчанию), Rust-сопоставление правил по умолчанию на всех платформах, двенадцать тёмных тем созвездий, нижняя панель на рабочем столе, добавление правила на одной странице, здоровье узлов (запись включается вручную). Официальный релиз — после приёмки пробной сборки.

## Загрузки

Номер версии здесь не закреплён, чтобы не устаревать: актуальный релиз — верхний на странице Releases (ссылка ниже).

Пакеты для вашей платформы — на странице **[Releases](https://github.com/dukangalex/AngelaMihomo/releases)** этого репозитория (Windows, Linux, macOS, Android, Android TV).

**Миграция с другой сборки (Android)**: начиная с v1.19.8-chain.26 приложение использует собственное имя пакета и ставится рядом с другими сборками; сначала экспортируйте резервную копию в другом приложении, затем импортируйте её здесь.

## Использование

Импорт подписки: вставьте ссылку подписки на странице профилей или используйте глубокую ссылку `angelamihomo://install-config?url=<ссылка подписки>`. Конвертер подписок в панели инструментов работает полностью локально на устройстве.

## Поддержка

Анонсы релизов: https://t.me/AngelaNexus

Группа обсуждений: https://t.me/AngelaMihomoGroup

Сообщения об ошибках и запросы функций — в GitHub Issues.

## Благодарности

* **[Bettbox](https://github.com/appshubcc/Bettbox)** — проект, от которого происходит эта кодовая база; спасибо appshubcc и всем участникам.
* **[FlClash](https://github.com/chen08209/FlClash)** — исток линии разработки.
* **[Mihomo](https://github.com/MetaCubeX/mihomo)** — ядро.
* **[DB-IP](https://db-ip.com)** — источник городских IP-геоданных и данных ASN (City Lite / ASN Lite — IP Geolocation by DB-IP, используется по лицензии CC BY 4.0); распространяется через собственный репозиторий данных проекта, после загрузки приложение выполняет все запросы локально.

Полный список благодарностей — в [основном README](../README.md).

## Лицензия

GPL-3.0 — см. [LICENSE](../LICENSE). Полный исходный код — в этом репозитории.
