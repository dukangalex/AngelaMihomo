<p align="center">
  <img src="../snapshots/banner.png" alt="Angela Mihomo" width="100%" />
</p>

<p align="center" dir="ltr">
  <sub><a href="../README.md">简体中文</a> · <a href="README_en.md">English</a> · <a href="README_ru.md">Русский</a> · <strong>فارسی</strong> · <a href="README_ja.md">日本語</a> · <a href="README_ko.md">한국어</a></sub>
</p>

<h1 align="center">♐ Angela Mihomo</h1>
<p align="center">
  <strong>کلاینت Mihomo با پشتیبانی پیشرفته از پراکسی زنجیره‌ای</strong>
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

## ویژگی‌ها

**Angela Mihomo** یک کلاینت پراکسی چندسکویی بر پایهٔ هستهٔ [Mihomo](https://github.com/MetaCubeX/mihomo) است که بر پراکسی زنجیره‌ای، محافظت سیستمی در برابر نشت و تجربهٔ آماده‌به‌کار تمرکز دارد. این پروژه به‌صورت مستقل و تحت مجوز GPL-3.0 توسعه و منتشر می‌شود.

* **پراکسی زنجیره‌ای پیشرفته: گرهٔ ورودی می‌تواند گروه پراکسی باشد؛ خروجی هنگام پیکربندی فقط نخستین نقطهٔ فرود را نگه می‌دارد و گروه فرود زنجیره‌ایِ ساخته‌شده همهٔ نقاط فرود را با انتخاب دستی و گزینش خودکار بهترین نشان می‌دهد؛ با از کار افتادن ورودی، کل زنجیره قطع می‌شود و هرگز اتصال مستقیمِ دورزنندهٔ ورودی برقرار نمی‌شود.**
* **محافظت صریح سیستمی در برابر نشت: مسدودسازی WebRTC، اتصال مستقیم به DNSهای عمومی چین، مسدودسازی تبلیغات و قواعد صریح دیگر، یکپارچه با سیاست زنجیره و فعال از ابتدا.**
* **شناسهٔ بستهٔ مستقل: شناسهٔ اندروید `app.angelamihomo` است و در کنار سایر کلاینت‌ها نصب می‌شود. در chain.26 شناسه تغییر کرده است؛ کاربران نسخه‌های قدیمی باید یک‌بار پیکربندی را در برنامهٔ قدیمی خروجی گرفته و در برنامهٔ جدید وارد کنند.**
* **هم‌ترازی هسته و داده: هستهٔ همراه، انتشارهای رسمی Mihomo را دنبال می‌کند. همهٔ داده‌های زمان اجرا از مخزن دادهٔ خود پروژه [angelamihomo-geo](https://github.com/dukangalex/angelamihomo-geo) توزیع می‌شود — فقط از منابع رسمی، هر فایل همراه با فهرست هش و امضا، و برنامه آن‌ها را روزانه به‌روزرسانی می‌کند.**

- **chain.36 (نسخه آزمایشی، هسته Mihomo v1.19.36)**: Tailscale داخلی (به‌طور پیش‌فرض خاموش)، تطبیق قوانین با Rust به‌صورت پیش‌فرض در همه پلتفرم‌ها، دوازده تم تیره صورت‌های فلکی، نوار پایین دسکتاپ، افزودن قانون در یک صفحه، سلامت گره‌ها (ثبت باید دستی فعال شود). انتشار رسمی پس از پذیرش نسخه آزمایشی است.

## دریافت

شمارهٔ نسخه در اینجا ثابت نمی‌شود تا کهنه نشود؛ تازه‌ترین نسخه در بالای صفحهٔ Releases همین مخزن قرار دارد.

بسته‌های هر سکو در صفحهٔ **[Releases](https://github.com/dukangalex/AngelaMihomo/releases)** همین مخزن در دسترس است (Windows، Linux، macOS، Android، Android TV).

**مهاجرت از نسخه‌ای دیگر (Android)**: از نسخهٔ v1.19.8-chain.26 این برنامه نام بستهٔ مستقل دارد و در کنار نسخه‌های دیگر نصب می‌شود؛ ابتدا در برنامهٔ قبلی پشتیبان بگیرید و سپس در این برنامه بازیابی کنید.

## استفاده

وارد کردن اشتراک: پیوند اشتراک را در صفحهٔ پیکربندی بچسبانید یا از پیوند عمیق `angelamihomo://install-config?url=<پیوند اشتراک>` استفاده کنید. مبدل اشتراک در جعبه‌ابزار کاملاً به‌صورت محلی روی دستگاه کار می‌کند.

## پشتیبانی

اطلاعیه‌های انتشار: https://t.me/AngelaNexus

گروه گفتگو: https://t.me/AngelaMihomoGroup

گزارش اشکال و درخواست قابلیت در GitHub Issues ثبت می‌شود.

## سپاسگزاری

* **[Bettbox](https://github.com/appshubcc/Bettbox)** — پروژه‌ای که این کدبیس از آن سرچشمه گرفته است؛ سپاس از appshubcc و همهٔ مشارکت‌کنندگان.
* **[FlClash](https://github.com/chen08209/FlClash)** — سرچشمهٔ تبار.
* **[Mihomo](https://github.com/MetaCubeX/mihomo)** — موتور هسته.
* **[DB-IP](https://db-ip.com)** — منبع دادهٔ موقعیت جغرافیایی شهری و ASN (City Lite / ASN Lite — IP Geolocation by DB-IP، تحت مجوز CC BY 4.0)؛ از مخزن دادهٔ خود پروژه توزیع می‌شود و برنامه پس از دریافت، همهٔ جستجوها را به‌صورت محلی انجام می‌دهد.

فهرست کامل سپاسگزاری در [README اصلی](../README.md) آمده است.

## مجوز

GPL-3.0 — [LICENSE](../LICENSE) را ببینید. کد منبع کامل در همین مخزن است.
