// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a fa locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'fa';

  static String m0(log) => "تحلیل گزارش Angela Mihomo (Mihomo): ${log}";

  static String m1(error) => "پشتیبان‌گیری خودکار ناموفق بود: ${error}";

  static String m2(mode) => "از پیش‌فرض سراسری استفاده کن (اکنون: ${mode})";

  static String m3(count) => "تکراری، رد می‌شود (${count})";

  static String m4(count) => "شناخته نشد، رد می‌شود (${count})";

  static String m5(count) => "افزوده می‌شود (${count})";

  static String m6(count, rejected) =>
      "${count} قانون وارد شد، ${rejected} شناخته نشد";

  static String m7(count) =>
      "یادآوری: ${count} قانون ممکن است ترافیک خارجی را مستقیم بفرستد. تصمیم با توست.";

  static String m8(count) => "${count} گروه مسیریابی";

  static String m9(version) => "نسخه ${version}";

  static String m10(rule, target) =>
      "با قانون تو تطابق دارد: ${rule} -> ${target}";

  static String m11(count) =>
      "${count} قانون دیگر به داده هسته نیاز دارد (GEOIP/مجموعه قوانین)؛ اینجا حدس زده نمی‌شود";

  static String m12(count) =>
      "حالت به «همان‌طور که نوشته شده» برمی‌گردد و ${count} قانون تو در اینجا پاک می‌شود. می‌توانی از تاریخچه تغییرات برگردانی.";

  static String m13(count) =>
      "${count} قانون مسیریابی شما اعمال نشد (مقصد یا مجموعه قانون ناموجود)";

  static String m14(count) => "${count} قانون اشتراک";

  static String m15(count) => "${count} گره غیرقابل تجزیه حذف شد";

  static String m16(count) => "${count} ناموفق";

  static String m17(message) => "آخرین ساخت ناموفق بود: ${message}";

  static String m18(count) => "حداکثر ${count} اشتراک را می‌توانید ادغام کنید";

  static String m19(count) => "${count} گره";

  static String m20(proxies, duplicates, time) =>
      "${proxies} گره · ${duplicates} مورد تکراری حذف شد · ${time}";

  static String m21(count) => "${count} پروفایل ادغام شد";

  static String m22(time) => "به‌روزرسانی ${time}";

  static String m23(age) => "بررسی‌شده: ${age}";

  static String m24(value) => "میانگین ${value}";

  static String m25(count) => "${Intl.plural(count, other: 'روز')}";

  static String m26(size, count, nodes) =>
      "${size} · ${count} رکورد · ${nodes} گره";

  static String m27(label) =>
      "این پروفایل بخشی از «${label}» است. با حذف آن، از اشتراک ادغام‌شده خارج می‌شود.";

  static String m28(label) => "آیا از حذف ${label} انتخاب‌شده اطمینان دارید؟";

  static String m29(label) => "آیا از حذف ${label} اطمینان دارید؟";

  static String m30(reason) => "Fake-IP · ${reason}: IP واقعی برگردانده می‌شود";

  static String m31(reason, range) =>
      "Fake-IP · ${reason}: آدرس مجازی از ${range} برگردانده می‌شود";

  static String m32(ips) => "تطبیق با Hosts: ${ips} برگردانده می‌شود";

  static String m33(outbound) =>
      "خروجی نهایی «${outbound}»، گره دامنه را تفکیک می‌کند";

  static String m34(outbound) =>
      "خروجی نهایی «${outbound}»، گره دامنه را تفکیک می‌کند؛ Hosts اعمال نمی‌شود";

  static String m35(label) => "${label} نمی‌تواند خالی باشد";

  static String m36(label) => "${label} از قبل وجود دارد";

  static String m37(name) => "پیشین ${name} وجود ندارد، اتصال مستقیم";

  static String m38(label) => "${label} به‌روز شد";

  static String m39(count) => "${count} گره";

  static String m40(latin, sign) => "${latin} · نگهبان ${sign}";

  static String m41(dimension, points) => "${dimension} −${points}";

  static String m42(grade) => "درجهٔ ${grade}";

  static String m43(unlocked, limited, blocked, failed) =>
      "باز ${unlocked} · محدود ${limited} · مسدود ${blocked} · ناموفق ${failed}";

  static String m44(count) => "${count} تست";

  static String m45(scored, total) => "امتیازدهی‌شده ${scored} / ${total}";

  static String m46(count) => "${Intl.plural(count, other: '${count} بار')}";

  static String m47(count) => "${Intl.plural(count, other: 'ساعت')}";

  static String m48(count) => "${count} آیکون";

  static String m49(inbound, user) => "${inbound} (کاربر ${user})";

  static String m50(score) =>
      "Scamalytics ترافیک وب این IP را مستقیماً مشاهده می‌کند. امتیاز ${score} نشان‌دهنده سهم ترافیک مشکوک به تقلب از آن است.";

  static String m51(score, isp) =>
      "Scamalytics ترافیک وب این IP را مستقیماً نمی‌بیند. امتیاز ${score} بر اساس ریسک کلی IPهای ${isp} تخمین زده شده است.";

  static String m52(port) =>
      "پورت ${port} در حال استفاده است؛ پورت دیگری انتخاب کنید";

  static String m53(code) => "سرور آزمون را رد کرد (خطای ${code})";

  static String m54(lost, total) => "${lost}/${total} بسته";

  static String m55(name) => "اسکن شد: ${name}";

  static String m56(value) => "${value} ثانیه";

  static String m57(port) => "در حال گوش دادن روی پورت ${port}";

  static String m58(count) => "${count} جریان";

  static String m59(count) => "${count}";

  static String m60(count) => "${count} بایت";

  static String m61(address) => "از ${address}";

  static String m62(count) =>
      "فقط ${count} مورد آخر نمایش داده می‌شود. برای دیدن همه، نتیجه را کپی کنید";

  static String m63(min, avg, max, jitter) =>
      "زمان رفت‌وبرگشت: کمینه ${min} / میانگین ${avg} / بیشینه ${max} / لرزش ${jitter} ms";

  static String m64(target) => "آمار Ping برای ${target}";

  static String m65(sent, received, lost, loss) =>
      "ارسال ${sent}، دریافت ${received}، از دست رفته ${lost} (${loss}٪ افت)";

  static String m66(level) =>
      "حالت ${level} برای اشکال‌زدایی شبکه مناسب است؛ در استفاده روزمره آن را خاموش کنید";

  static String m67(version) => "داخلی ${version}";

  static String m68(enabled, total) => "${enabled} از ${total} فعال";

  static String m69(done, total, unlocked) =>
      "${done}/${total} بررسی شد · ${unlocked} در دسترس";

  static String m70(size) => "${size} آزاد شد";

  static String m71(index) => "اشتراک ادغام‌شده ${index}";

  static String m72(count) => "${Intl.plural(count, other: 'دقیقه')}";

  static String m73(error) =>
      "وضعیت اعمال حالت قوانین / تنظیمات صریح سیستم نامشخص است: ${error}";

  static String m74(count) => "${Intl.plural(count, other: 'ماه')}";

  static String m75(count) => "${count} مورد";

  static String m76(ip) => "از طریق ${ip}";

  static String m77(count) => "${count} گزارش جدید";

  static String m78(added, skipped) => "${added} افزوده شد، ${skipped} رد شد";

  static String m79(count) => "${count} گره نامعتبر نادیده گرفته شد";

  static String m80(prefix) => "پیشوند گره: ${prefix}";

  static String m81(label) => "هیچ مورد ${label} یافت نشد";

  static String m82(min, max) => "یک عدد صحیح بین ${min} تا ${max} وارد کنید";

  static String m83(label) => "${label} باید عدد باشد";

  static String m84(label) => "فقط ${label}";

  static String m85(label) =>
      "${label} باید بین ۱۰۲۴ تا ۴۹۱۵۱ باشد (۰ برای غیرفعال)";

  static String m86(name, reason) =>
      "به‌روزرسانی خودکار نمایهٔ ${name} انجام نشد. دلیل: ${reason}. راه‌حل: مطمئن شوید شبکهٔ تلفن می‌تواند صفحه‌های وب را باز کند و پیوند اشتراک منقضی نشده است (از ارائه‌دهنده بپرسید)؛ اگر فوری نیاز دارید، دکمهٔ به‌روزرسانی این نمایه را دستی بزنید.";

  static String m87(count) => "${count} نمایه دیگر نیز به‌روزرسانی نشدند.";

  static String m88(statusCode) =>
      "خطا در دریافت پروفایل. لطفاً شبکه خود را بررسی کرده یا لینک را ریست کنید ( کد خطا: ${statusCode} )";

  static String m89(reason) =>
      "جابه‌جایی نمایه انجام نشد و نمایهٔ فعلی تغییری نکرد. دلیل: ${reason}. راه‌حل: این نمایه را دوباره وارد کنید و سپس جابه‌جا شوید؛ برای نمایهٔ اشتراکی ابتدا آن را به تازه‌ترین محتوا به‌روزرسانی کنید؛ اگر باز هم نشد، از این پیام عکس بفرستید.";

  static String m90(reason) =>
      "جابه‌جایی به نمایهٔ جدید انجام نشد و نمایهٔ قبلی بازگردانده شد. دلیل: ${reason}. راه‌حل: این نمایه را دوباره وارد کنید و سپس جابه‌جا شوید؛ برای نمایهٔ اشتراکی ابتدا آن را به تازه‌ترین محتوا به‌روزرسانی کنید؛ اگر باز هم نشد، از این پیام عکس بفرستید.";

  static String m91(changed, unchanged, skipped) =>
      "همگام‌سازی اشتراک تمام شد: ${changed} به‌روز شد، ${unchanged} از قبل به‌روز بود، ${skipped} رد شد";

  static String m92(changed, unchanged, skipped, failed) =>
      "همگام‌سازی اشتراک تمام شد: ${changed} به‌روز شد، ${unchanged} از قبل به‌روز بود، ${skipped} رد شد، ${failed} ناموفق بود";

  static String m93(name, reason) =>
      "به‌روزرسانی نمایهٔ ${name} انجام نشد. دلیل: ${reason}. راه‌حل: مطمئن شوید شبکهٔ تلفن می‌تواند صفحه‌های وب را باز کند و پیوند اشتراک منقضی نشده است (از ارائه‌دهنده بپرسید)، سپس دکمهٔ به‌روزرسانی این نمایه را بزنید.";

  static String m94(name) =>
      "${name} مجموعه‌قانون بسته امضاشده است؛ محتوای بارگذاری‌شده استفاده نشد و نسخه امضاشده همچنان فعال است";

  static String m95(name) => "${name} بارگذاری شد";

  static String m96(name) => "${name} به‌روز شد";

  static String m97(name) => "${name} از قبل به‌روز است";

  static String m98(count) => "${count} ارائه‌دهنده";

  static String m99(count) => "ارائه‌دهنده‌ها به‌روز شدند (${count})";

  static String m100(count) => "مجموعه‌های پروکسی به‌روز شدند (${count})";

  static String m101(count) => "مجموعه‌های قانون به‌روز شدند (${count})";

  static String m102(changed, verified) =>
      "${changed} ارائه‌دهنده به‌روز شد، ${verified} مورد به‌روز بررسی شد";

  static String m103(changed, verified) =>
      "${changed} مجموعه پروکسی به‌روز شد، ${verified} مورد به‌روز بررسی شد";

  static String m104(changed, verified) =>
      "${changed} مجموعه قانون به‌روز شد، ${verified} مورد به‌روز بررسی شد";

  static String m105(count) => "${count} ارائه‌دهنده بررسی شد، همه به‌روزند";

  static String m106(count) => "${count} مجموعه پروکسی بررسی شد، همه به‌روزند";

  static String m107(count) => "${count} مجموعه قانون بررسی شد، همه به‌روزند";

  static String m108(terms) =>
      "یک دستگاه WARP جدید در Cloudflare ثبت می‌شود. با ادامه، ${terms} را می‌پذیرید.";

  static String m109(size) => "در حال دانلود نسخه پشتیبان (${size})…";

  static String m110(count) => "افزودن ${count}";

  static String m111(count) => "حذف ${count}";

  static String m112(index, time) => "تفکیک با قانون #${index} · ${time} ms";

  static String m113(ips) => "تطبیق Hosts: ${ips}";

  static String m114(total, index) => "${total} قانون، تطبیق با #${index}";

  static String m115(total) => "${total} قانون";

  static String m116(count) => "${count} قانون";

  static String m117(count, group) =>
      "${count} قانون، در گروه ${group} گنجانده شده";

  static String m118(rule) =>
      "${rule}\n\nدر بالای قواعد افزودهٔ این پروفایل قرار می‌گیرد (بازنویسی روشن) و فوراً اعمال می‌شود. چیز دیگری تغییر نمی‌کند.";

  static String m119(name) =>
      "بارگذاری انجام نشد: نمایه به مجموعه‌قواعد «${name}» ارجاع می‌دهد، اما پیکربندی نهایی این مجموعه‌قواعد را ندارد و هسته نمی‌تواند آن را بارگذاری کند. راه‌حل: ① اگر این ارجاع در خود اشتراک است، از ارائه‌دهنده پیکربندی کاملی بخواهید که بخش rule-providers را کامل داشته باشد، یا نمایهٔ کامل دیگری وارد کنید؛ ② ممکن است ارجاعی باقی‌مانده در تنظیمات DNS باشد — به «بیشتر → تنظیمات هسته → DNS» بروید، fake-ip-filter و nameserver-policy را بررسی کنید، 항목‌های دارای «${name}» را حذف کنید و دوباره تلاش کنید.";

  static String m120(count) => "قوانین بررسی‌شده: ${count}";

  static String m121(count) => "${count} مورد حذف شد";

  static String m122(count) => "${count} مورد انتخاب شده";

  static String m123(reason) =>
      "شروع یا توقف سرویس انجام نشد. دلیل: ${reason}. راه‌حل: اگر در دلیل آمده دریچه (پورت) در حال استفاده است، برنامهٔ پروکسی دیگری را که از آن دریچه استفاده می‌کند ببندید یا در «بیشتر → تنظیمات هسته → عمومی» دریچهٔ دیگری انتخاب کنید؛ اگر دلیل مربوط به نمایه است، به نمایه‌ای بروید که بدون خطا وارد می‌شود؛ اگر باز هم نشد، برنامه را کاملاً ببندید و دوباره باز کنید.";

  static String m124(count) =>
      "حالت چندرشته از ${count} اتصال موازی برای اشباع پهنای باند استفاده می‌کند";

  static String m125(provider) =>
      "ممکن است خروجی تست سرعت ${provider} را مسدود کند. منبع تست یا خروجی را تغییر دهید.";

  static String m126(protocol, fallback) =>
      "${protocol} در دسترس نیست، به ${fallback} بازگشت";

  static String m127(count) => "${count} اتصال";

  static String m128(provider) => "تغییر به ${provider}";

  static String m129(size) => "${size} آزاد شد";

  static String m130(error) =>
      "نتوانستیم تأیید کنیم این تنظیمات روی پروفایل کنونی اعمال شده‌اند: ${error}";

  static String m131(error) => "اعمال تنظیمات Tailscale ممکن نشد: ${error}";

  static String m132(name) =>
      "خروجی فعال است: ترافیک اینترنت از ${name} می‌رود؛ مسیریابی پروکسی متوقف است و شبکه محلی مستقیم می‌ماند. برای بازگرداندن مسیریابی پروکسی «هیچ‌کدام» را انتخاب کنید";

  static String m133(name) =>
      "خروجی ${name} انتخاب شده و هنوز تأیید نشده است: هر صفحه وب را باز کنید؛ وقتی عبور ترافیک از خروجی تأیید شود، اینجا «خروجی فعال است» نمایش داده می‌شود.";

  static String m134(name) => "خالی = خودکار (${name}). رهایش کنید.";

  static String m135(days) =>
      "کلید این دستگاه ${days} روز دیگر منقضی می‌شود و دستگاه قطع خواهد شد. در کنسول مدیریت، انقضای کلید این دستگاه را غیرفعال کنید یا پیش از آن دوباره وارد شوید.";

  static String m136(detail) => "آخرین تلاش برای اتصال ناموفق بود: ${detail}";

  static String m137(front) =>
      "اتصال خود Tailscale در حال حاضر از این مسیر می‌رود: ${front}";

  static String m138(error) => "خروج ممکن نشد: ${error}";

  static String m139(suffix) => "نام‌های MagicDNS به .${suffix} ختم می‌شوند";

  static String m140(count) => "آفلاین ${count}";

  static String m141(count) => "آنلاین ${count}";

  static String m142(region, ms) => "از طریق DERP ${region} - ${ms} ms";

  static String m143(ms) => "مستقیم - ${ms} ms";

  static String m144(ms) => "از طریق رله peer - ${ms} ms";

  static String m145(ip) => "این دستگاه: ${ip}";

  static String m146(count) => "${count} مسیر زیرشبکه";

  static String m147(reason) =>
      "دانلود به‌روزرسانی ناموفق بود. دلیل: ${reason}. چه باید کرد: شبکه را بررسی کنید و از بخش بررسی به‌روزرسانی دوباره تلاش کنید؛ اگر باز هم نشد، بسته را از صفحه انتشار GitHub دانلود کنید.";

  static String m148(reason) =>
      "نصب‌کننده اجرا نشد. دلیل: ${reason}. چه باید کرد: فایل دانلودشده را خودتان از پوشه حافظه پنهان برنامه باز کنید، یا بسته را از صفحه انتشار GitHub دانلود و دستی نصب کنید.";

  static String m149(success, failed) =>
      "به‌روزرسانی تمام شد: ${success} موفق، ${failed} ناموفق";

  static String m150(changed, verified, failed) =>
      "به‌روزرسانی تمام شد: ${changed} به‌روز، ${verified} بررسی‌شده به‌روز، ${failed} ناموفق";

  static String m151(label) => "${label} باید یک URL معتبر باشد";

  static String m152(count) => "${Intl.plural(count, other: 'سال')}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("درباره"),
    "accessControl": MessageLookupByLibrary.simpleMessage("کنترل دسترسی"),
    "accessControlAllowDesc": MessageLookupByLibrary.simpleMessage(
      "تنها برنامه‌های انتخاب شده از VPN عبور کنند",
    ),
    "accessControlDesc": MessageLookupByLibrary.simpleMessage(
      "لیست سفید و سیاه دسترسی برنامه‌ها",
    ),
    "accessControlNotAllowDesc": MessageLookupByLibrary.simpleMessage(
      "برنامه‌های انتخاب شده از VPN استثنا شوند",
    ),
    "accessGuideAppListBody": MessageLookupByLibrary.simpleMessage(
      "برای ساختن فهرست برنامه‌ها در صفحهٔ قبل، این برنامه مجوز QUERY_ALL_PACKAGES اندروید را اعلام می‌کند که به آن اجازه می‌دهد برنامه‌های نصب‌شده روی این دستگاه را فهرست کند — فقط نام و نام بستهٔ آن‌ها، نه چیزی بیشتر. بدون این قابلیت، مسیریابی بر اساس برنامه ممکن نیست: برنامه باید بداند چه برنامه‌هایی روی دستگاه هست تا بتوانید انتخابشان کنید و هسته هم باید هر اتصال را به برنامه‌ای که آن را ساخته نسبت دهد. فهرست برنامه‌های نصب‌شده فقط روی همین دستگاه خوانده و استفاده می‌شود و فقط برای همین قابلیت است. هرگز بارگذاری یا به اشتراک گذاشته نمی‌شود و در پشتیبان‌گیری‌ها یا گزارش‌ها نوشته نمی‌شود.",
    ),
    "accessGuideAppListTitle": MessageLookupByLibrary.simpleMessage(
      "چرا این برنامه می‌تواند برنامه‌های نصب‌شده‌تان را ببیند",
    ),
    "accessGuideTitle": MessageLookupByLibrary.simpleMessage(
      "راهنمای مسیریابی بر اساس برنامه",
    ),
    "accessGuideWhatBody": MessageLookupByLibrary.simpleMessage(
      "مسیریابی بر اساس برنامه به شما اجازه می‌دهد برای هر برنامه جداگانه مشخص کنید ترافیک آن از پروکسی رد شود یا مستقیم وصل شود. «کنترل دسترسی برنامه‌ها» را روشن کنید، یک حالت را برگزینید — فهرست مجاز (فقط برنامه‌های انتخاب‌شده از تونل VPN استفاده می‌کنند) یا فهرست مسدود (همهٔ برنامه‌ها به‌جز انتخاب‌شده‌ها) — و سپس برنامه‌ها را تیک بزنید. برنامه‌هایی که انتخاب نشده‌اند از قاعدهٔ پیش‌فرض همان حالت پیروی می‌کنند. اگر VPN در حال اجراست، تغییرات کلید، حالت یا فهرست‌ها فقط پس از اتصال دوباره اعمال می‌شوند — صفحه یادآوری‌ای با دکمهٔ اتصال دوباره نشان می‌دهد.",
    ),
    "accessGuideWhatTitle": MessageLookupByLibrary.simpleMessage(
      "مسیریابی بر اساس برنامه چیست؟",
    ),
    "accessPendingReconnect": MessageLookupByLibrary.simpleMessage(
      "تغییرات پس از اتصال دوباره اعمال می‌شوند",
    ),
    "accessReconnectNow": MessageLookupByLibrary.simpleMessage(
      "هم‌اکنون دوباره وصل شو",
    ),
    "account": MessageLookupByLibrary.simpleMessage("حساب کاربری"),
    "action": MessageLookupByLibrary.simpleMessage("عملیات"),
    "action_mode": MessageLookupByLibrary.simpleMessage("تغییر حالت"),
    "action_proxy": MessageLookupByLibrary.simpleMessage("پروکسی سیستم"),
    "action_start": MessageLookupByLibrary.simpleMessage("شروع / توقف"),
    "action_tun": MessageLookupByLibrary.simpleMessage("کارت شبکه مجازی (TUN)"),
    "action_view": MessageLookupByLibrary.simpleMessage("نمایش / پنهان"),
    "activeGoroutines": MessageLookupByLibrary.simpleMessage("گوروتین‌ها"),
    "add": MessageLookupByLibrary.simpleMessage("افزودن"),
    "addBundleMember": MessageLookupByLibrary.simpleMessage("افزودن اعضا"),
    "addNode": MessageLookupByLibrary.simpleMessage("افزودن گره"),
    "addNodeDesc": MessageLookupByLibrary.simpleMessage(
      "کلیپ‌بورد، QR، فایل یا دستی",
    ),
    "addProfile": MessageLookupByLibrary.simpleMessage("افزودن پروفایل"),
    "addRegion": MessageLookupByLibrary.simpleMessage("افزودن منطقه"),
    "addRoute": MessageLookupByLibrary.simpleMessage("مدیریت مسیرها"),
    "addRule": MessageLookupByLibrary.simpleMessage("افزودن قانون"),
    "addRuleFromConnection": MessageLookupByLibrary.simpleMessage(
      "برای این مقصد قاعده بیفزایید",
    ),
    "addRuleSet": MessageLookupByLibrary.simpleMessage("افزودن مجموعه قوانین"),
    "addTunnel": MessageLookupByLibrary.simpleMessage("افزودن هدایت"),
    "addUser": MessageLookupByLibrary.simpleMessage("افزودن کاربر"),
    "addedOriginRules": MessageLookupByLibrary.simpleMessage(
      "افزودن به قوانین اصلی",
    ),
    "address": MessageLookupByLibrary.simpleMessage("آدرس"),
    "addressHelp": MessageLookupByLibrary.simpleMessage("آدرس سرور WebDAV"),
    "addressTip": MessageLookupByLibrary.simpleMessage(
      "یک نشانی کامل WebDAV که با http:// یا https:// شروع شود وارد کنید.",
    ),
    "adminAutoLaunch": MessageLookupByLibrary.simpleMessage(
      "شروع خودکار با دسترسی Admin",
    ),
    "adminAutoLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "اجرای خودکار با دسترسی Admin هنگام بووت",
    ),
    "advancedSettings": MessageLookupByLibrary.simpleMessage("تنظیمات پیشرفته"),
    "ageCipherText": MessageLookupByLibrary.simpleMessage(
      "متن رمز (-----BEGIN AGE ENCRYPTED FILE-----)",
    ),
    "ageDecryptFailed": MessageLookupByLibrary.simpleMessage(
      "رمزگشایی ناموفق بود. مطابق بودن کلید محرمانه با این داده و کامل بودن آن را بررسی کنید و دوباره تلاش کنید.",
    ),
    "ageEncryptFailed": MessageLookupByLibrary.simpleMessage(
      "رمزنگاری ناموفق بود. کامل و معتبر بودن کلید عمومی هر گیرنده را بررسی کنید و دوباره تلاش کنید.",
    ),
    "ageFileTooLarge": MessageLookupByLibrary.simpleMessage(
      "فایل بیش از حد بزرگ است (حداکثر ۸ مگابایت)",
    ),
    "ageGenerateKeyPair": MessageLookupByLibrary.simpleMessage("جفت‌کلید جدید"),
    "ageInputRequired": MessageLookupByLibrary.simpleMessage(
      "محتوا وارد کنید یا فایلی انتخاب کنید",
    ),
    "ageKeyGenerateTitle": MessageLookupByLibrary.simpleMessage(
      "تولید کلید Age",
    ),
    "ageKeyHybridTip": MessageLookupByLibrary.simpleMessage(
      "کلید ترکیبی پساکوانتومی؛ امن‌تر است، اما کلید عمومی بسیار طولانی‌تر است و به age نسخهٔ ۱٫۳ یا بالاتر نیاز دارد.",
    ),
    "ageKeyPairGeneratedSuccess": MessageLookupByLibrary.simpleMessage(
      "جفت کلید X25519 با موفقیت ساخته شد. لطفاً آن را ذخیره کنید",
    ),
    "ageKeyType": MessageLookupByLibrary.simpleMessage("نوع کلید"),
    "ageNotEncrypted": MessageLookupByLibrary.simpleMessage(
      "محتوا با Age رمزنگاری نشده است",
    ),
    "ageOutput": MessageLookupByLibrary.simpleMessage("نتیجه"),
    "agePlainText": MessageLookupByLibrary.simpleMessage("متن ساده"),
    "agePrivateKeyLabel": MessageLookupByLibrary.simpleMessage(
      "کلید خصوصی Age",
    ),
    "agePrivateKeyRequired": MessageLookupByLibrary.simpleMessage(
      "لطفا ابتدا کلید خصوصی Age صحیح را وارد کنید",
    ),
    "agePublicKeyLabel": MessageLookupByLibrary.simpleMessage("کلید عمومی Age"),
    "ageRecipientRequired": MessageLookupByLibrary.simpleMessage(
      "دست‌کم یک کلید عمومی وارد کنید",
    ),
    "ageRecipients": MessageLookupByLibrary.simpleMessage(
      "کلیدهای عمومی گیرندگان",
    ),
    "ageRecipientsHint": MessageLookupByLibrary.simpleMessage(
      "چند کلید age1… مجاز است، هر خط یکی",
    ),
    "ageSecretKeyInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "لطفاً کلید خصوصی معتبری وارد کنید (باید با -AGE-SECRET-KEY شروع شود)",
    ),
    "ageSecretKeyOptional": MessageLookupByLibrary.simpleMessage(
      "کلید خصوصی Age (اختیاری)",
    ),
    "ageTabDecrypt": MessageLookupByLibrary.simpleMessage("رمزگشایی"),
    "ageTabEncrypt": MessageLookupByLibrary.simpleMessage("رمزنگاری"),
    "ageTabKeys": MessageLookupByLibrary.simpleMessage("کلیدها"),
    "ageTool": MessageLookupByLibrary.simpleMessage("رمزنگاری Age"),
    "ageToolDesc": MessageLookupByLibrary.simpleMessage(
      "کلید Age می‌سازد، متن یا پیکربندی را برای گیرندهٔ مشخص رمز می‌کند و دریافتی‌ها را رمزگشایی می‌کند",
    ),
    "ageToolDescShort": MessageLookupByLibrary.simpleMessage(
      "رمزنگاری با کلید",
    ),
    "ageToolTip": MessageLookupByLibrary.simpleMessage(
      "همه‌چیز به‌صورت محلی انجام می‌شود و کلید خصوصی ذخیره یا ارسال نمی‌شود.",
    ),
    "ageUseForEncrypt": MessageLookupByLibrary.simpleMessage(
      "استفاده برای رمزنگاری",
    ),
    "ageUseProfileKey": MessageLookupByLibrary.simpleMessage(
      "استفاده از کلید پیکربندی فعلی",
    ),
    "ago": MessageLookupByLibrary.simpleMessage("قبل"),
    "agree": MessageLookupByLibrary.simpleMessage("موافقم"),
    "allApps": MessageLookupByLibrary.simpleMessage("همه برنامه‌ها"),
    "allocatedMemory": MessageLookupByLibrary.simpleMessage("تخصیص‌یافته"),
    "allowBypass": MessageLookupByLibrary.simpleMessage("اجازه میانبر VPN"),
    "allowBypassDesc": MessageLookupByLibrary.simpleMessage(
      "اجازه به برخی برنامه‌ها برای عبور مستقیم بدون VPN",
    ),
    "allowDirectQuic": MessageLookupByLibrary.simpleMessage(
      "اجازه QUIC مستقیم",
    ),
    "allowDirectQuicDesc": MessageLookupByLibrary.simpleMessage(
      "QUIC مستقیم آزاد، QUIC پروکسی مسدود",
    ),
    "allowLan": MessageLookupByLibrary.simpleMessage("دسترسی شبکه محلی"),
    "allowLanDesc": MessageLookupByLibrary.simpleMessage(
      "اجازه دسترسی به پروکسی از شبکه محلی (LAN)",
    ),
    "alreadyInWhitelist": MessageLookupByLibrary.simpleMessage(
      "برنامه قبلاً در لیست سفید قرار دارد",
    ),
    "alwaysShowTitleBar": MessageLookupByLibrary.simpleMessage(
      "دکمه‌های عنوان",
    ),
    "alwaysShowTitleBarDesc": MessageLookupByLibrary.simpleMessage(
      "نمایش همیشگی دکمه‌های نوار عنوان",
    ),
    "analyzeLogPrompt": m0,
    "app": MessageLookupByLibrary.simpleMessage("برنامه"),
    "appAccessControl": MessageLookupByLibrary.simpleMessage(
      "کنترل دسترسی برنامه‌ها",
    ),
    "appAccessControlDesc": MessageLookupByLibrary.simpleMessage(
      "برای هر برنامه جداگانه مشخص کنید از پروکسی رد شود یا مستقیم وصل شود",
    ),
    "appDesc": MessageLookupByLibrary.simpleMessage("تنظیمات مربوط به برنامه"),
    "appearancePreview": MessageLookupByLibrary.simpleMessage("پیش‌نمایش ظاهر"),
    "application": MessageLookupByLibrary.simpleMessage("برنامه"),
    "applicationDesc": MessageLookupByLibrary.simpleMessage(
      "مدیریت تنظیمات برنامه",
    ),
    "applyManaged": MessageLookupByLibrary.simpleMessage(
      "اعمال بر پیکربندی‌های مدیریت‌شده",
    ),
    "applyManagedDesc": MessageLookupByLibrary.simpleMessage(
      "به‌طور هم‌زمان برای همه پیکربندی‌های حالت مدیریت‌شده اعمال می‌شود",
    ),
    "authorized": MessageLookupByLibrary.simpleMessage("احراز هویت شده"),
    "auto": MessageLookupByLibrary.simpleMessage("خودکار"),
    "autoBackup": MessageLookupByLibrary.simpleMessage("پشتیبان‌گیری خودکار"),
    "autoBackupDesc": MessageLookupByLibrary.simpleMessage(
      "پشتیبان‌گیری خودکار هنگام تغییر پروفایل‌ها",
    ),
    "autoBackupFailed": m1,
    "autoBackupNeedsPassword": MessageLookupByLibrary.simpleMessage(
      "پشتیبان‌گیری خودکار رد شد: ابتدا گذرواژه پشتیبان را تنظیم کنید (بارگذاری رمزنگاری‌نشده مسدود است)",
    ),
    "autoBackupSuccess": MessageLookupByLibrary.simpleMessage(
      "پشتیبان خودکار در WebDAV ذخیره شد",
    ),
    "autoCheckUpdate": MessageLookupByLibrary.simpleMessage(
      "بررسی خودکار بروزرسانی",
    ),
    "autoCheckUpdateDesc": MessageLookupByLibrary.simpleMessage(
      "بررسی خودکار بروزرسانی هنگام اجرای برنامه",
    ),
    "autoCloseConnections": MessageLookupByLibrary.simpleMessage(
      "بستن خودکار اتصالات",
    ),
    "autoCloseConnectionsDesc": MessageLookupByLibrary.simpleMessage(
      "قطع خودکار اتصالات هنگام تغییر نود",
    ),
    "autoLaunch": MessageLookupByLibrary.simpleMessage("شروع خودکار"),
    "autoLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "اجرای خودکار هنگام روشن شدن سیستم",
    ),
    "autoLaunchFailed": MessageLookupByLibrary.simpleMessage(
      "تنظیم اجرای خودکار اعمال نشد و به وضعیت واقعی بازگردانده شد",
    ),
    "autoLaunchStaleFailed": MessageLookupByLibrary.simpleMessage(
      "وظیفه اجرای خودکار هنوز به مسیر قدیمی اشاره می‌کند و نتوانست خودش را اصلاح کند؛ اجرای خودکار را در تنظیمات خاموش و روشن کنید و درخواست را مجاز کنید",
    ),
    "autoRun": MessageLookupByLibrary.simpleMessage("اتصال خودکار"),
    "autoRunDesc": MessageLookupByLibrary.simpleMessage(
      "اتصال خودکار پروکسی پس از باز شدن برنامه",
    ),
    "autoScroll": MessageLookupByLibrary.simpleMessage("پیمایش خودکار"),
    "autoSetSystemDns": MessageLookupByLibrary.simpleMessage(
      "تنظیم خودکار DNS سیستم",
    ),
    "autoStickyHeader": MessageLookupByLibrary.simpleMessage("سنجاق بازشده"),
    "autoUpdate": MessageLookupByLibrary.simpleMessage("بروزرسانی خودکار"),
    "autoUpdateDesc": MessageLookupByLibrary.simpleMessage(
      "به‌روزرسانی خودکار با فاصلهٔ تنظیم‌شده",
    ),
    "autoUpdateInterval": MessageLookupByLibrary.simpleMessage(
      "فاصله بروزرسانی خودکار (دقیقه)",
    ),
    "autonomousActivateCustom": MessageLookupByLibrary.simpleMessage(
      "رفتن به حالت سفارشی",
    ),
    "autonomousAddRule": MessageLookupByLibrary.simpleMessage("افزودن قانون"),
    "autonomousBaseMode": MessageLookupByLibrary.simpleMessage("حالت پایه"),
    "autonomousBundleLocked": MessageLookupByLibrary.simpleMessage(
      "مسیریابی مدیریت‌شده یک بسته در آن پخته شده است؛ هنوز می‌توانی قوانین سفارشی روی آن بگذاری",
    ),
    "autonomousCategoryScope": MessageLookupByLibrary.simpleMessage("دامنه"),
    "autonomousCategoryTools": MessageLookupByLibrary.simpleMessage(
      "وارد و صادر کردن",
    ),
    "autonomousConditionDomain": MessageLookupByLibrary.simpleMessage("دامنه"),
    "autonomousConditionDomainKeyword": MessageLookupByLibrary.simpleMessage(
      "کلیدواژه دامنه",
    ),
    "autonomousConditionDomainRegex": MessageLookupByLibrary.simpleMessage(
      "Regex دامنه",
    ),
    "autonomousConditionDomainSuffix": MessageLookupByLibrary.simpleMessage(
      "پسوند دامنه",
    ),
    "autonomousConditionGeoip": MessageLookupByLibrary.simpleMessage(
      "کشور / منطقه (GEOIP)",
    ),
    "autonomousConditionGeosite": MessageLookupByLibrary.simpleMessage(
      "دسته سایت (GEOSITE)",
    ),
    "autonomousConditionIpCidr": MessageLookupByLibrary.simpleMessage(
      "بازه IP (CIDR)",
    ),
    "autonomousConditionIpCidr6": MessageLookupByLibrary.simpleMessage(
      "محدوده IPv6 (CIDR)",
    ),
    "autonomousConditionNetwork": MessageLookupByLibrary.simpleMessage(
      "شبکه (tcp/udp)",
    ),
    "autonomousConditionPackage": MessageLookupByLibrary.simpleMessage(
      "نام پکیج برنامه",
    ),
    "autonomousConditionPort": MessageLookupByLibrary.simpleMessage("درگاه"),
    "autonomousConditionProcess": MessageLookupByLibrary.simpleMessage(
      "برنامه / فرایند",
    ),
    "autonomousConditionRuleSet": MessageLookupByLibrary.simpleMessage(
      "مجموعه قانون",
    ),
    "autonomousCurrentEffective": MessageLookupByLibrary.simpleMessage(
      "اکنون مؤثر",
    ),
    "autonomousCustom": MessageLookupByLibrary.simpleMessage("مسیریابی سفارشی"),
    "autonomousCustomDesc": MessageLookupByLibrary.simpleMessage(
      "قوانین تو اول، بقیه طبق حالت پایه",
    ),
    "autonomousDiversionAction": MessageLookupByLibrary.simpleMessage("مقصد"),
    "autonomousDiversionActionCurrent": MessageLookupByLibrary.simpleMessage(
      "انتخاب فعلی",
    ),
    "autonomousDiversionActionGroup": MessageLookupByLibrary.simpleMessage(
      "گروه انتخابی",
    ),
    "autonomousDiversionActionProxy": MessageLookupByLibrary.simpleMessage(
      "پروکسی",
    ),
    "autonomousDiversionAddCondition": MessageLookupByLibrary.simpleMessage(
      "افزودن شرط",
    ),
    "autonomousDiversionConditions": MessageLookupByLibrary.simpleMessage(
      "شرط‌ها",
    ),
    "autonomousDiversionGroupAdd": MessageLookupByLibrary.simpleMessage(
      "افزودن گروه مسیریابی",
    ),
    "autonomousDiversionGroupEdit": MessageLookupByLibrary.simpleMessage(
      "ویرایش گروه مسیریابی",
    ),
    "autonomousDiversionGroupEmpty": MessageLookupByLibrary.simpleMessage(
      "هنوز گروه مسیریابی نیست. یکی بیفزایید تا دسته‌ای از ترافیک یک مسیر برود。",
    ),
    "autonomousDiversionGroupName": MessageLookupByLibrary.simpleMessage(
      "نام گروه",
    ),
    "autonomousDiversionGroups": MessageLookupByLibrary.simpleMessage(
      "گروه‌های مسیریابی",
    ),
    "autonomousDiversionGroupsDesc": MessageLookupByLibrary.simpleMessage(
      "مجموعه‌ای نام‌دار از شرط‌ها با یک مقصد. ترتیب یعنی اولویت。",
    ),
    "autonomousDiversionHidden": MessageLookupByLibrary.simpleMessage(
      "پنهان از صفحه پروکسی",
    ),
    "autonomousDiversionInvalid": MessageLookupByLibrary.simpleMessage(
      "نام، دست‌کم یک شرط و یک مقصد بدهید。",
    ),
    "autonomousDiversionLogic": MessageLookupByLibrary.simpleMessage(
      "رابطه شرط‌ها",
    ),
    "autonomousDiversionLogicAnd": MessageLookupByLibrary.simpleMessage(
      "همه منطبق شوند (AND)",
    ),
    "autonomousDiversionLogicOr": MessageLookupByLibrary.simpleMessage(
      "هرکدام منطبق شود (OR)",
    ),
    "autonomousDiversionTargetGroup": MessageLookupByLibrary.simpleMessage(
      "گروه انتخابی",
    ),
    "autonomousDragToReorder": MessageLookupByLibrary.simpleMessage(
      "بکشید تا مرتب شود",
    ),
    "autonomousDuplicateRule": MessageLookupByLibrary.simpleMessage(
      "قانون یکسانی از پیش هست",
    ),
    "autonomousEditRule": MessageLookupByLibrary.simpleMessage("ویرایش قانون"),
    "autonomousExport": MessageLookupByLibrary.simpleMessage(
      "صادر کردن قوانین",
    ),
    "autonomousExported": MessageLookupByLibrary.simpleMessage(
      "در کلیپ‌بورد کپی شد",
    ),
    "autonomousFollowGlobal": MessageLookupByLibrary.simpleMessage(
      "پیروی از سراسری",
    ),
    "autonomousFollowGlobalDesc": m2,
    "autonomousFromGlobal": MessageLookupByLibrary.simpleMessage(
      "از پیش‌فرض سراسری",
    ),
    "autonomousGenerateRule": MessageLookupByLibrary.simpleMessage(
      "ساخت قانون مسیریابی",
    ),
    "autonomousGenerateRuleDesc": MessageLookupByLibrary.simpleMessage(
      "از این اتصال پیش‌پر شده است. بررسی کنید، مقصد را انتخاب کنید و ذخیره کنید。",
    ),
    "autonomousGenerateRuleNoProfile": MessageLookupByLibrary.simpleMessage(
      "نخست یک پیکربندی انتخاب کنید، سپس از یک اتصال قانون بسازید。",
    ),
    "autonomousGenerateRuleSaved": MessageLookupByLibrary.simpleMessage(
      "قانون به مسیریابی سفارشی این پیکربندی افزوده شد",
    ),
    "autonomousGlobal": MessageLookupByLibrary.simpleMessage("پیش‌فرض سراسری"),
    "autonomousGlobalDesc": MessageLookupByLibrary.simpleMessage(
      "برای هر پروفایلی که انتخاب خودش را ندارد اعمال می‌شود",
    ),
    "autonomousGuideGroupsBody": MessageLookupByLibrary.simpleMessage(
      "چیست: یک گروه چند شرط را با هم به یک مسیر می‌فرستد. پیش‌فرض: پیش‌تنظیم‌ها خاموش‌اند. روش: پیش‌تنظیم را روشن کنید یا گروه خود را بیفزایید؛ ترتیب یعنی اولویت. اثر: در حالت سفارشی پیش از قواعد عادی اعمال می‌شود. مشکل: گروهی که به گروه پروکسی ناموجود اشاره کند ترافیک را عبور نمی‌دهد.",
    ),
    "autonomousGuideGroupsTitle": MessageLookupByLibrary.simpleMessage(
      "گروه‌های مسیریابی و پیش‌تنظیم‌ها",
    ),
    "autonomousGuideInboundBody": MessageLookupByLibrary.simpleMessage(
      "چیست: تعیین می‌کند کدام برنامه‌ها اصلاً وارد پروکسی شوند. پیش‌فرض: پیروی از تنظیم هر برنامه. روش: در اندروید نام بسته و در دسکتاپ نام فرایند را به صورت فهرست مجاز یا ممنوع بنویسید. اثر: برنامه‌های ممنوع پیش از قواعد خروجی مستقیم می‌روند. مشکل: نام اشتباه فقط هرگز مطابقت نمی‌کند.",
    ),
    "autonomousGuideInboundTitle": MessageLookupByLibrary.simpleMessage(
      "مسیریابی ورودی",
    ),
    "autonomousGuideManagedBody": MessageLookupByLibrary.simpleMessage(
      "چیست: پیش از روشن شدن مسیریابی مدیریت‌شده، پیش‌نمایش فهرست می‌کند چه چیزی تنظیم می‌شود، چه چیزی قابل راستی‌آزمایی نیست و چه چیزی دست‌نخورده می‌ماند.\nپیش‌فرض: قوانین غیرقابل راستی‌آزمایی به حال خود رها می‌شوند.\nچطور: سه دسته را بخوانید، سپس تأیید یا لغو کنید — لغو هیچ چیز را تغییر نمی‌دهد.\nاثر: ترافیک مستقیم خارجی به پروکسی منتقل می‌شود؛ مستقیم چین، انتخاب‌های دستی و گره‌ها می‌مانند.\nمشکل رایج: مسیریابی مدیریت‌شده پروفایل بسته‌ای در آن پخته شده است؛ به‌جای آن قوانین سفارشی را روی آن لایه کنید.",
    ),
    "autonomousGuideManagedTitle": MessageLookupByLibrary.simpleMessage(
      "پیش‌نمایش مدیریت‌شده",
    ),
    "autonomousGuideModesBody": MessageLookupByLibrary.simpleMessage(
      "چیست: «همان‌طور که نوشته شده» اشتراک را دقیقاً همان‌طور که نوشته شده اجرا می‌کند. «مدیریت‌شده» چین را مستقیم و بقیه را از پروکسی می‌فرستد، آن هم فقط پس از پیش‌نمایش و تأیید شما. «سفارشی» قوانین شما را اول می‌گذارد و زیر آن همان‌طور که نوشته شده یا مدیریت‌شده است.\nپیش‌فرض: همان‌طور که نوشته شده — تا شما انتخاب نکنید چیزی بازنویسی نمی‌شود.\nچطور: در همین صفحه حالت را انتخاب کنید؛ هر پروفایل می‌تواند از پیش‌فرض سراسری پیروی کند یا انتخاب خودش را داشته باشد.\nاثر: این انتخاب لایه‌ای متعلق به شماست؛ خود فایل اشتراک هرگز ویرایش نمی‌شود.\nمشکل رایج: اگر ترافیک درست به نظر نمی‌رسد، اول حالت مؤثر فعلی را در بالای صفحه بررسی کنید.",
    ),
    "autonomousGuideModesTitle": MessageLookupByLibrary.simpleMessage(
      "حالت‌ها: اصلی، مدیریت‌شده، سفارشی",
    ),
    "autonomousGuidePackagesBody": MessageLookupByLibrary.simpleMessage(
      "چیست: بسته‌ای از قواعد با پارامترهای قابل پر کردن. پیش‌فرض: با نصب خودکار فعال نمی‌شود. روش: YAML را وارد کنید، پیش‌نمایش را ببینید، پارامترها را پر و سپس فعال کنید. اثر: پیشوند، پسوند یا جایگزینی جای ادغام را تعیین می‌کند؛ جایگزینی و پرخطر دوباره می‌پرسند. مشکل: خروجی هرگز مقدار پارامترهای شما را ندارد.",
    ),
    "autonomousGuidePackagesTitle": MessageLookupByLibrary.simpleMessage(
      "بسته‌های بازنویسی",
    ),
    "autonomousGuidePriorityBody": MessageLookupByLibrary.simpleMessage(
      "چیست: قوانین شما اول برنده‌اند (اول این پروفایل، بعد سراسری)، سپس حالت انتخاب‌شده، سپس پشتیبان اشتراک.\nپیش‌فرض: پروفایل تا وقتی حالت خودش را تنظیم نکرده‌اید از پیش‌فرض سراسری پیروی می‌کند.\nچطور: قوانین سراسری در صفحه سراسری ویرایش می‌شوند؛ در صفحه پروفایل فقط خواندنی نمایش داده می‌شوند.\nاثر: قوانین فقط در حالت سفارشی اجرا می‌شوند — در حالت‌های دیگر خفته می‌مانند و هرگز حذف نمی‌شوند.\nمشکل رایج: قانونی که نادیده گرفته‌شده به نظر می‌رسد معمولاً خفته است؛ حالت مؤثر را بررسی کنید.",
    ),
    "autonomousGuidePriorityTitle": MessageLookupByLibrary.simpleMessage(
      "اولویت و ارث‌بری",
    ),
    "autonomousGuideRulesBody": MessageLookupByLibrary.simpleMessage(
      "چیست: هر قانون چیزی را تطبیق می‌دهد (دامنه، IP، فرایند، درگاه) و آن را به مقصدی می‌فرستد: DIRECT، REJECT یا گروه پروکسی‌ای که واقعاً در این پروفایل وجود دارد.\nپیش‌فرض: قانون جدید به گروه پروکسی اصلی پروفایل اشاره می‌کند اگر پیدا شود، وگرنه DIRECT.\nچطور: قوانین را اضافه، ویرایش، جابه‌جا یا خاموش کنید؛ ترتیب همان اولویت است.\nاثر: قوانین فعال پیش از قوانین اشتراک قرار می‌گیرند.\nمشکل رایج: گروه مقصدی که وجود ندارد نمی‌تواند ترافیک را حمل کند — از گروه‌های پیشنهادی انتخاب کنید.",
    ),
    "autonomousGuideRulesTitle": MessageLookupByLibrary.simpleMessage(
      "قوانین و مقصدهای تو",
    ),
    "autonomousGuideSceneBody": MessageLookupByLibrary.simpleMessage(
      "چیست: وقتی نام Wi-Fi یا وضعیت سلولی مطابقت کند گروه را عوض، وصل یا قطع می‌کند. پیش‌فرض: خاموش است و تا فعال‌سازی چیزی خوانده نمی‌شود. روش: صحنه بیفزایید و در صورت درخواست مجوز Wi-Fi بدهید. اثر: نخستین صحنه منطبق برنده است؛ SSID روی دستگاه می‌ماند و گزارش‌ها پوشانده می‌شوند. مشکل: بدون مجوز صادقانه «خوانده نمی‌شود» نشان داده می‌شود.",
    ),
    "autonomousGuideSceneTitle": MessageLookupByLibrary.simpleMessage(
      "صحنه‌های SSID",
    ),
    "autonomousGuideSubscriptionBody": MessageLookupByLibrary.simpleMessage(
      "چیست: خاموش کردن قواعد اشتراک به صورت سراسری، برای هر پیکربندی یا تک‌تک. پیش‌فرض: همه روشن‌اند. روش: فقط کلیدها؛ متن اشتراک هرگز تغییر نمی‌کند. اثر: قاعده خاموش اجرا نمی‌شود. مشکل: خاموش کردن اشتباه ترافیک را به مسیر غلط می‌فرستد.",
    ),
    "autonomousGuideSubscriptionTitle": MessageLookupByLibrary.simpleMessage(
      "کلیدهای قواعد اشتراک",
    ),
    "autonomousGuideTitle": MessageLookupByLibrary.simpleMessage(
      "راهنمای مسیریابی خودمختار",
    ),
    "autonomousGuideToolsBody": MessageLookupByLibrary.simpleMessage(
      "چیست: وارد کردن اول پیش‌نمایش نشان می‌دهد — چه چیزی افزوده می‌شود، تکراری‌ها و خطوط ناشناخته — و فقط پس از تأیید شما می‌نویسد. «آزمایش تطبیق» فقط لایه قوانین شما را داوری می‌کند و آنچه را نمی‌تواند تعیین کند نام می‌برد.\nپیش‌فرض: بدون تأیید هیچ چیز نوشته نمی‌شود.\nچطور: خروجی گرفتن قوانین را به‌صورت JSON کپی می‌کند؛ هر تغییر در سابقه ثبت می‌شود.\nاثر: بازگردانی به اصل قوانین شما را اینجا پاک می‌کند و به همان‌طور که نوشته شده برمی‌گردد.\nمشکل رایج: بازگردانی از سابقه تغییرات قابل بازگشت است.",
    ),
    "autonomousGuideToolsTitle": MessageLookupByLibrary.simpleMessage(
      "ورود، آزمودن، تاریخچه، بازگرداندن",
    ),
    "autonomousHistory": MessageLookupByLibrary.simpleMessage(
      "تاریخچه تغییرات",
    ),
    "autonomousImport": MessageLookupByLibrary.simpleMessage(
      "وارد کردن قوانین",
    ),
    "autonomousImportConfirm": MessageLookupByLibrary.simpleMessage(
      "همین قوانین را وارد کن",
    ),
    "autonomousImportDuplicates": m3,
    "autonomousImportHint": MessageLookupByLibrary.simpleMessage(
      "خطوط قانون، فهرست YAML یا JSON صادرشده را بچسبان",
    ),
    "autonomousImportPreviewTitle": MessageLookupByLibrary.simpleMessage(
      "پیش‌نمایش ورود",
    ),
    "autonomousImportRejected": m4,
    "autonomousImportWillAdd": m5,
    "autonomousImported": m6,
    "autonomousInboundAndroidOnly": MessageLookupByLibrary.simpleMessage(
      "کنترل ورودی برای هر برنامه در این سکو فقط در Android در دسترس است。",
    ),
    "autonomousInboundDesc": MessageLookupByLibrary.simpleMessage(
      "تعیین می‌کند کدام برنامه‌ها اصلاً وارد پروکسی شوند، پیش از مسیریابی خروجی。",
    ),
    "autonomousInboundListHint": MessageLookupByLibrary.simpleMessage(
      "هر خط یکی",
    ),
    "autonomousInboundMode": MessageLookupByLibrary.simpleMessage(
      "کدام برنامه‌ها وارد شوند",
    ),
    "autonomousInboundModeAccept": MessageLookupByLibrary.simpleMessage(
      "فقط فهرست‌شده‌ها وارد شوند",
    ),
    "autonomousInboundModeFollow": MessageLookupByLibrary.simpleMessage(
      "پیروی از تنظیم هر برنامه",
    ),
    "autonomousInboundModeReject": MessageLookupByLibrary.simpleMessage(
      "فهرست‌شده‌ها وارد نشوند",
    ),
    "autonomousInboundPackageDesc": MessageLookupByLibrary.simpleMessage(
      "نام پکیج اندروید، هر خط یکی.",
    ),
    "autonomousInboundPerAppDesc": MessageLookupByLibrary.simpleMessage(
      "برای هر برنامه انتخاب کنید پروکسی باشد یا مستقیم (Android)。",
    ),
    "autonomousInboundProcessDesc": MessageLookupByLibrary.simpleMessage(
      "در دسکتاپ شناسه نام فرایند است. این معادل کنترل هر برنامه در دسکتاپ است.",
    ),
    "autonomousInboundSection": MessageLookupByLibrary.simpleMessage(
      "مسیریابی ورودی",
    ),
    "autonomousInheritedRules": MessageLookupByLibrary.simpleMessage(
      "به‌ارث‌رسیده از سراسری (فقط خواندنی)",
    ),
    "autonomousInheritedRulesDesc": MessageLookupByLibrary.simpleMessage(
      "در حالت سفارشی، قوانین سراسری پس از قوانین این پروفایل اجرا می‌شوند. آن‌ها را در صفحه سراسری ویرایش کن.",
    ),
    "autonomousLeakFound": m7,
    "autonomousLeakReminder": MessageLookupByLibrary.simpleMessage(
      "یادآوری ترافیک مستقیم",
    ),
    "autonomousLeakReminderDesc": MessageLookupByLibrary.simpleMessage(
      "فقط وقتی ترافیک خارجی ممکن است مستقیم برود یادآوری کن؛ هرگز خودکار اصلاح نکن",
    ),
    "autonomousLegacyManagedOptionsDesc": MessageLookupByLibrary.simpleMessage(
      "پیش‌تنظیم‌ها و مقصدهایی که مسیریابی مدیریت‌شده به کار می‌برد。",
    ),
    "autonomousLegacyNoProfile": MessageLookupByLibrary.simpleMessage(
      "مسیریابی خودکار یک پیکربندی را باز کنید تا قوانین اورراید آن را ویرایش کنید。",
    ),
    "autonomousLegacyOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "قوانین اورراید قدیمی و گزینه‌های مدیریت‌شده اکنون اینجا، داخل مسیریابی خودکار، هستند نه به‌صورت سیستم‌های جدا。",
    ),
    "autonomousLegacyOverrideRulesDesc": MessageLookupByLibrary.simpleMessage(
      "قوانین اورراید این پیکربندی را ویرایش کنید (صفحه اورراید پیشین)。",
    ),
    "autonomousLegacyOverrideTitle": MessageLookupByLibrary.simpleMessage(
      "گزینه‌های اورراید و مدیریت‌شده",
    ),
    "autonomousManagedDesc": MessageLookupByLibrary.simpleMessage(
      "چین مستقیم، بقیه از پروکسی؛ پیش از فعال‌سازی پیش‌نمایش ببین",
    ),
    "autonomousModeSection": MessageLookupByLibrary.simpleMessage(
      "حالت مسیریابی",
    ),
    "autonomousMoreSettings": MessageLookupByLibrary.simpleMessage(
      "تنظیمات بیشتر مسیریابی",
    ),
    "autonomousMoreSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "گروه‌ها، بسته‌ها، قوانین اشتراک، صحنه‌ها و برنامه‌های ورودی。",
    ),
    "autonomousMoveDown": MessageLookupByLibrary.simpleMessage(
      "انتقال به پایین",
    ),
    "autonomousMoveUp": MessageLookupByLibrary.simpleMessage("انتقال به بالا"),
    "autonomousMyRules": MessageLookupByLibrary.simpleMessage("قوانین من"),
    "autonomousNoGroupsHint": MessageLookupByLibrary.simpleMessage(
      "هنوز گروه پروکسی در این پروفایل پیدا نشد؛ DIRECT و REJECT همچنان کار می‌کنند.",
    ),
    "autonomousNoRules": MessageLookupByLibrary.simpleMessage(
      "هنوز قانونی از تو نیست",
    ),
    "autonomousOriginal": MessageLookupByLibrary.simpleMessage(
      "همان‌طور که نوشته شده",
    ),
    "autonomousOriginalDesc": MessageLookupByLibrary.simpleMessage(
      "اشتراک را دقیقاً همان‌طور که نوشته شده اجرا کن؛ هیچ مسیریابی بازنویسی نمی‌شود",
    ),
    "autonomousOutboundDesc": MessageLookupByLibrary.simpleMessage(
      "تعیین می‌کند ترافیک پس از ورود به کجا برود: حالت، قوانین شما، قوانین اشتراک و صحنه‌ها。",
    ),
    "autonomousOutboundSection": MessageLookupByLibrary.simpleMessage(
      "مسیریابی خروجی",
    ),
    "autonomousOverridePackages": MessageLookupByLibrary.simpleMessage(
      "بسته‌های اورراید",
    ),
    "autonomousOverridePackagesDesc": MessageLookupByLibrary.simpleMessage(
      "یک بسته مجموعه‌ای از گروه‌های مسیریابی با چند تنظیم برای پر کردن است。",
    ),
    "autonomousPackageChanges": MessageLookupByLibrary.simpleMessage(
      "چه چیزی تغییر می‌کند",
    ),
    "autonomousPackageEmpty": MessageLookupByLibrary.simpleMessage(
      "هنوز بسته‌ای نیست. یکی وارد کنید تا شروع شود。",
    ),
    "autonomousPackageExport": MessageLookupByLibrary.simpleMessage(
      "خروجی به صورت YAML",
    ),
    "autonomousPackageGlobal": MessageLookupByLibrary.simpleMessage(
      "در همه پیکربندی‌ها استفاده شود",
    ),
    "autonomousPackageGroupsCount": m8,
    "autonomousPackageHighRiskConfirm": MessageLookupByLibrary.simpleMessage(
      "این بسته اسکریپت یا MITM اعلام کرده است. اینجا اجرا نمی‌شود، اما فعال شود؟",
    ),
    "autonomousPackageImport": MessageLookupByLibrary.simpleMessage(
      "وارد کردن بسته",
    ),
    "autonomousPackageImportHint": MessageLookupByLibrary.simpleMessage(
      "YAML بسته را اینجا بچسبانید",
    ),
    "autonomousPackageInstall": MessageLookupByLibrary.simpleMessage(
      "نصب و فعال‌سازی",
    ),
    "autonomousPackageInstallOnly": MessageLookupByLibrary.simpleMessage(
      "فقط نصب، بدون فعال‌سازی",
    ),
    "autonomousPackageInstalled": MessageLookupByLibrary.simpleMessage(
      "بسته نصب شد",
    ),
    "autonomousPackageInvalid": MessageLookupByLibrary.simpleMessage(
      "آن YAML به‌صورت بسته خوانده نشد. نام و گروه‌ها را بررسی کنید。",
    ),
    "autonomousPackageManagedPreset": MessageLookupByLibrary.simpleMessage(
      "بسته از پیش تنظیم مسیریابی مدیریت‌شده",
    ),
    "autonomousPackageMergeAppend": MessageLookupByLibrary.simpleMessage(
      "پس از قوانین شما اعمال می‌شود",
    ),
    "autonomousPackageMergePosition": MessageLookupByLibrary.simpleMessage(
      "کجا اعمال می‌شود",
    ),
    "autonomousPackageMergePrepend": MessageLookupByLibrary.simpleMessage(
      "پیش از قوانین شما اعمال می‌شود",
    ),
    "autonomousPackageMergeReplace": MessageLookupByLibrary.simpleMessage(
      "جایگزین قوانین اشتراک",
    ),
    "autonomousPackageNoPermissions": MessageLookupByLibrary.simpleMessage(
      "هیچ",
    ),
    "autonomousPackageParamMissing": MessageLookupByLibrary.simpleMessage(
      "نخست تنظیمات الزامی را پر کنید。",
    ),
    "autonomousPackageParams": MessageLookupByLibrary.simpleMessage("تنظیمات"),
    "autonomousPackagePermissions": MessageLookupByLibrary.simpleMessage(
      "مجوزهایی که می‌خواهد",
    ),
    "autonomousPackagePreview": MessageLookupByLibrary.simpleMessage(
      "پیش‌نمایش وارد کردن",
    ),
    "autonomousPackagePreviewDesc": MessageLookupByLibrary.simpleMessage(
      "پیش از نصب ببینید چه چیزی تغییر می‌کند。",
    ),
    "autonomousPackageProfile": MessageLookupByLibrary.simpleMessage(
      "در این پیکربندی استفاده شود",
    ),
    "autonomousPackageReplaceConfirm": MessageLookupByLibrary.simpleMessage(
      "این بسته همه قوانین اشتراک را جایگزین می‌کند. فعال شود؟",
    ),
    "autonomousPackageRequired": MessageLookupByLibrary.simpleMessage("الزامی"),
    "autonomousPackageVersion": m9,
    "autonomousPerProfile": MessageLookupByLibrary.simpleMessage("این پروفایل"),
    "autonomousPresetGroups": MessageLookupByLibrary.simpleMessage(
      "گروه‌های پیش‌تنظیم",
    ),
    "autonomousPresetGroupsDesc": MessageLookupByLibrary.simpleMessage(
      "هر پیش‌تنظیم را جدا روشن یا خاموش کنید。",
    ),
    "autonomousPreviewAdjust": MessageLookupByLibrary.simpleMessage(
      "تنظیم می‌شود (مستقیم خارجی -> پروکسی)",
    ),
    "autonomousPreviewConfirm": MessageLookupByLibrary.simpleMessage(
      "فعال کردن مسیریابی مدیریت‌شده",
    ),
    "autonomousPreviewTitle": MessageLookupByLibrary.simpleMessage(
      "پیش‌نمایش پیش از مسیریابی مدیریت‌شده",
    ),
    "autonomousPreviewUncertain": MessageLookupByLibrary.simpleMessage(
      "اینجا قابل بررسی نیست (ممکن است همچنان تنظیم شود)",
    ),
    "autonomousPreviewUntouched": MessageLookupByLibrary.simpleMessage(
      "دست‌نخورده (چین مستقیم، انتخاب‌های دستی، گره‌ها)",
    ),
    "autonomousPriority": MessageLookupByLibrary.simpleMessage(
      "اولویت: قوانین تو > حالت انتخاب‌شده > جایگزین",
    ),
    "autonomousProbe": MessageLookupByLibrary.simpleMessage("آزمودن تطابق"),
    "autonomousProbeHint": MessageLookupByLibrary.simpleMessage(
      "دامنه، IP، پردازش یا پورت وارد کن",
    ),
    "autonomousProbeLayerNote": MessageLookupByLibrary.simpleMessage(
      "اینجا فقط لایه قوانین تو سنجیده می‌شود؛ لایه مدیریت‌شده و اشتراک تعیین نمی‌شوند.",
    ),
    "autonomousProbeMatched": m10,
    "autonomousProbeNoMatch": MessageLookupByLibrary.simpleMessage(
      "هیچ قانون کاربری تطابق ندارد؛ حالت انتخاب‌شده و اشتراک تصمیم می‌گیرند",
    ),
    "autonomousProbeUndecidable": m11,
    "autonomousProbeUndecidedLayer": MessageLookupByLibrary.simpleMessage(
      "در این لایه تعیین نمی‌شود (به داده هسته نیاز دارد):",
    ),
    "autonomousQuestionGlobal": MessageLookupByLibrary.simpleMessage(
      "پیش‌فرض سراسری چگونه مسیریابی کند؟",
    ),
    "autonomousQuestionProfile": MessageLookupByLibrary.simpleMessage(
      "این پیکربندی چگونه مسیریابی کند؟",
    ),
    "autonomousRestoreOriginal": MessageLookupByLibrary.simpleMessage(
      "بازگرداندن به اصلی",
    ),
    "autonomousRestoreOriginalDesc": m12,
    "autonomousRouting": MessageLookupByLibrary.simpleMessage(
      "مسیریابی خودمختار",
    ),
    "autonomousRoutingDesc": MessageLookupByLibrary.simpleMessage(
      "اشتراک تو، تصمیم تو. حالت اصلی چیزی را تغییر نمی‌دهد؛ مدیریت‌شده و سفارشی انتخاب آگاهانه تو هستند.",
    ),
    "autonomousRuleInvalid": MessageLookupByLibrary.simpleMessage(
      "قانون ناقص یا بدشکل است",
    ),
    "autonomousRuleNote": MessageLookupByLibrary.simpleMessage("یادداشت"),
    "autonomousRuleOptions": MessageLookupByLibrary.simpleMessage(
      "گزینه‌ها (مثلاً no-resolve)",
    ),
    "autonomousRuleTarget": MessageLookupByLibrary.simpleMessage(
      "به کجا می‌رود",
    ),
    "autonomousRuleType": MessageLookupByLibrary.simpleMessage("نوع"),
    "autonomousRuleValue": MessageLookupByLibrary.simpleMessage("مقدار تطابق"),
    "autonomousRulesDormant": MessageLookupByLibrary.simpleMessage(
      "این قوانین خوابیده‌اند: فقط در حالت سفارشی اجرا می‌شوند. چیزی حذف نمی‌شود.",
    ),
    "autonomousRulesNotApplied": m13,
    "autonomousSceneActionConnect": MessageLookupByLibrary.simpleMessage(
      "اتصال",
    ),
    "autonomousSceneActionDirect": MessageLookupByLibrary.simpleMessage(
      "مستقیم",
    ),
    "autonomousSceneActionDisconnect": MessageLookupByLibrary.simpleMessage(
      "قطع اتصال",
    ),
    "autonomousSceneActionKeep": MessageLookupByLibrary.simpleMessage(
      "حفظ مسیریابی فعلی",
    ),
    "autonomousSceneActionProxy": MessageLookupByLibrary.simpleMessage(
      "پروکسی",
    ),
    "autonomousSceneActionReject": MessageLookupByLibrary.simpleMessage(
      "مسدود",
    ),
    "autonomousSceneActionSwitchGroup": MessageLookupByLibrary.simpleMessage(
      "تغییر یک گروه",
    ),
    "autonomousSceneAdd": MessageLookupByLibrary.simpleMessage("افزودن صحنه"),
    "autonomousSceneCellular": MessageLookupByLibrary.simpleMessage("سلولی"),
    "autonomousSceneCellularAction": MessageLookupByLibrary.simpleMessage(
      "روی شبکه سلولی",
    ),
    "autonomousSceneCurrentNetwork": MessageLookupByLibrary.simpleMessage(
      "شبکه فعلی",
    ),
    "autonomousSceneDesc": MessageLookupByLibrary.simpleMessage(
      "بر اساس نام Wi-Fi فعلی یا شبکه سلولی مسیریابی را عوض کنید。",
    ),
    "autonomousSceneEdit": MessageLookupByLibrary.simpleMessage("ویرایش صحنه"),
    "autonomousSceneEmpty": MessageLookupByLibrary.simpleMessage(
      "هنوز صحنه‌ای نیست. یکی بیفزایید تا بر اساس نام Wi-Fi مسیریابی عوض شود。",
    ),
    "autonomousSceneEnable": MessageLookupByLibrary.simpleMessage(
      "فعال کردن صحنه‌های Wi-Fi",
    ),
    "autonomousSceneEnableDesc": MessageLookupByLibrary.simpleMessage(
      "به‌طور پیش‌فرض خاموش است. تا روشن نکنید و صحنه‌ای نیفزایید چیزی عوض نمی‌شود。",
    ),
    "autonomousSceneExcludeSsids": MessageLookupByLibrary.simpleMessage(
      "نام‌های Wi-Fi مستثنا",
    ),
    "autonomousSceneInvalid": MessageLookupByLibrary.simpleMessage(
      "برای صحنه نام و دست‌کم یک نام Wi-Fi بدهید。",
    ),
    "autonomousSceneName": MessageLookupByLibrary.simpleMessage("نام صحنه"),
    "autonomousSceneOffline": MessageLookupByLibrary.simpleMessage(
      "آفلاین / نامشخص",
    ),
    "autonomousSceneOnCellular": MessageLookupByLibrary.simpleMessage(
      "در شبکه سلولی هم مطابقت داشته باشد",
    ),
    "autonomousScenePermission": MessageLookupByLibrary.simpleMessage(
      "خواندن نام Wi-Fi فعلی در بسیاری از سیستم‌ها به مجوز مکان یا اطلاعات Wi-Fi نیاز دارد. اگر مجوز رد شود، صحنه‌ها فقط عوض نمی‌شوند。",
    ),
    "autonomousScenePermissionDenied": MessageLookupByLibrary.simpleMessage(
      "نام Wi-Fi خوانده نمی‌شود (مجوز رد شده یا در دسترس نیست). صحنه‌های Wi-Fi تغییر نمی‌کنند؛ سلولی کار می‌کند.",
    ),
    "autonomousScenePlatformNote": MessageLookupByLibrary.simpleMessage(
      "تفاوت سکوها: Android و iOS نام Wi-Fi را پشت مجوز مکان می‌گذارند؛ سیستم‌های رومیزی شاید اصلاً آن را ندهند. وقتی نام خوانده نشود، مسیریابی همان می‌ماند。",
    ),
    "autonomousSceneRequestPermission": MessageLookupByLibrary.simpleMessage(
      "اجازه خواندن نام Wi-Fi",
    ),
    "autonomousSceneSsidHint": MessageLookupByLibrary.simpleMessage(
      "هر نام در یک خط",
    ),
    "autonomousSceneSsids": MessageLookupByLibrary.simpleMessage(
      "نام‌های Wi-Fi (SSID)",
    ),
    "autonomousSceneTargetGroup": MessageLookupByLibrary.simpleMessage(
      "گروه برای تغییر",
    ),
    "autonomousSceneTargetMember": MessageLookupByLibrary.simpleMessage(
      "عضو برای انتخاب (اختیاری)",
    ),
    "autonomousSceneTitle": MessageLookupByLibrary.simpleMessage(
      "صحنه‌های Wi-Fi (SSID)",
    ),
    "autonomousSceneWifi": MessageLookupByLibrary.simpleMessage("شبکه Wi-Fi"),
    "autonomousSceneWifiAction": MessageLookupByLibrary.simpleMessage(
      "روی Wi-Fi منطبق",
    ),
    "autonomousSearchDesc": MessageLookupByLibrary.simpleMessage(
      "مسیریابی مدیریت‌شده، قوانین سفارشی یا اشتراک اصلی — انتخاب با توست",
    ),
    "autonomousSelectedEffectiveHint": MessageLookupByLibrary.simpleMessage(
      "به محض انتخاب اعمال می‌شود. نیازی به ذخیره نیست。",
    ),
    "autonomousSubscriptionRuleDisabled": MessageLookupByLibrary.simpleMessage(
      "توسط شما غیرفعال شده",
    ),
    "autonomousSubscriptionRules": MessageLookupByLibrary.simpleMessage(
      "قوانین اشتراک",
    ),
    "autonomousSubscriptionRulesCount": m14,
    "autonomousSubscriptionRulesDesc": MessageLookupByLibrary.simpleMessage(
      "قوانین خود اشتراک، اینجا فقط خواندنی است. می‌توانید همه یا تک‌تک را خاموش کنید。",
    ),
    "autonomousSubscriptionRulesEmpty": MessageLookupByLibrary.simpleMessage(
      "هنوز قانونی از اشتراک این پیکربندی خوانده نشده است。",
    ),
    "autonomousSubscriptionRulesEnable": MessageLookupByLibrary.simpleMessage(
      "استفاده از قوانین اشتراک در این پیکربندی",
    ),
    "autonomousSubscriptionRulesEnableDesc":
        MessageLookupByLibrary.simpleMessage(
          "خاموش یعنی این پیکربندی قوانین اشتراک را رد می‌کند؛ قوانین خودتان همچنان اعمال می‌شوند。",
        ),
    "autonomousSubscriptionRulesErrorHint":
        MessageLookupByLibrary.simpleMessage(
          "فقط وقتی یک قانون آشکارا ترافیک را به مسیر اشتباه می‌فرستد آن را جدا غیرفعال کنید. اگر مطمئن نیستید، روشن بماند。",
        ),
    "autonomousSubscriptionRulesGlobalDisable":
        MessageLookupByLibrary.simpleMessage(
          "غیرفعال کردن قوانین اشتراک در همه‌جا",
        ),
    "autonomousSubscriptionRulesGlobalDisableDesc":
        MessageLookupByLibrary.simpleMessage(
          "روشن یعنی همه پیکربندی‌ها قوانین اشتراک را رد می‌کنند، هرچه تنظیم خودشان باشد。",
        ),
    "autonomousSubscriptionRulesReadOnly": MessageLookupByLibrary.simpleMessage(
      "متن اشتراک هرگز ویرایش نمی‌شود. غیرفعال کردن فقط یک لایه محلی است که قابل بازگشت است。",
    ),
    "autonomousToolsCategory": MessageLookupByLibrary.simpleMessage("ابزارها"),
    "autonomousToolsCategoryDesc": MessageLookupByLibrary.simpleMessage(
      "یک مقصد را بیازمایید، تاریخچه تغییرات را ببینید، قوانین را وارد یا صادر کنید。",
    ),
    "autonomousUndo": MessageLookupByLibrary.simpleMessage(
      "برگرداندن به پیش از این",
    ),
    "back": MessageLookupByLibrary.simpleMessage("بازگشت"),
    "backgroundWatermark": MessageLookupByLibrary.simpleMessage(
      "نشان پس‌زمینه",
    ),
    "backgroundWatermarkDesc": MessageLookupByLibrary.simpleMessage(
      "نمایش واترمارک نگاره خطی نگهبان در پایین سمت راست هر صفحه ایستگاه.",
    ),
    "backup": MessageLookupByLibrary.simpleMessage("پشتیبان‌گیری"),
    "backupAndRecovery": MessageLookupByLibrary.simpleMessage(
      "پشتیبان‌گیری و بازیابی",
    ),
    "backupAndRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "همگام‌سازی داده‌ها از طریق WebDAV یا محلی",
    ),
    "backupEnableAnyway": MessageLookupByLibrary.simpleMessage(
      "همین‌طور فعال کن",
    ),
    "backupEncryptedTip": MessageLookupByLibrary.simpleMessage(
      "پشتیبان با AES-256 رمزگذاری شد",
    ),
    "backupExportAnyway": MessageLookupByLibrary.simpleMessage(
      "همین‌طور صادر کن",
    ),
    "backupPassword": MessageLookupByLibrary.simpleMessage("رمز عبور پشتیبان"),
    "backupPasswordDesc": MessageLookupByLibrary.simpleMessage(
      "رمزنگاری AES-256؛ خالی یعنی بدون رمز",
    ),
    "backupPasswordRequired": MessageLookupByLibrary.simpleMessage(
      "این پشتیبان رمزگذاری شده است، لطفاً رمز عبور را وارد کنید",
    ),
    "backupPasswordTip": MessageLookupByLibrary.simpleMessage(
      "دست‌کم ۱۲ نویسه؛ فقط حروف انگلیسی، اعداد و نمادها پشتیبانی می‌شوند",
    ),
    "backupPasswordTooShort": MessageLookupByLibrary.simpleMessage(
      "رمز عبور پشتیبان باید دست‌کم ۱۲ نویسه باشد؛ برای بدون رمزگذاری خالی بگذارید.",
    ),
    "backupPasswordWrong": MessageLookupByLibrary.simpleMessage(
      "رمز عبور نسخه پشتیبان نادرست است. رمز را بررسی و دوباره تلاش کنید؛ بدون رمزی که هنگام ساخت نسخه پشتیبان تعیین شده، بازیابی آن ممکن نیست.",
    ),
    "backupSuccess": MessageLookupByLibrary.simpleMessage(
      "پشتیبان‌گیری با موفقیت انجام شد",
    ),
    "backupUnencryptedLocalWarning": MessageLookupByLibrary.simpleMessage(
      "هیچ گذرواژه‌ای برای پشتیبان‌گیری تنظیم نشده است، بنابراین این فایل پشتیبان رمزنگاری نخواهد شد. این فایل شامل نشانی‌های اشتراک و اطلاعات حساب شماست و هر کسی که بتواند فایل را بخواند، می‌تواند آن‌ها را بخواند. اگر ممکن است فایل از این دستگاه خارج شود یا در جایی که کاملاً قابل اعتماد نیست ذخیره شود، لغو کنید و ابتدا گذرواژهٔ پشتیبان‌گیری تنظیم کنید.",
    ),
    "backupUnencryptedTip": MessageLookupByLibrary.simpleMessage(
      "این پشتیبان‌گیری رمزنگاری نشده است (گذرواژه‌ای تنظیم نشده)",
    ),
    "backupUnencryptedTitle": MessageLookupByLibrary.simpleMessage(
      "پشتیبان‌گیری رمزنگاری‌نشده",
    ),
    "backupUnencryptedWarning": MessageLookupByLibrary.simpleMessage(
      "هیچ گذرواژه‌ای برای پشتیبان‌گیری تنظیم نشده است، بنابراین این پشتیبان‌گیری بدون رمزنگاری ارسال می‌شود. این فایل شامل نشانی‌های اشتراک و اطلاعات حساب شماست و هر کسی که بتواند فایل روی سرور را بخواند، می‌تواند آن‌ها را بخواند. اگر به فضای ذخیره‌سازی کاملاً اعتماد ندارید، لغو کنید و ابتدا گذرواژهٔ پشتیبان‌گیری تنظیم کنید.",
    ),
    "backupUploadAnyway": MessageLookupByLibrary.simpleMessage(
      "همین‌طور بارگذاری کن",
    ),
    "basicConfig": MessageLookupByLibrary.simpleMessage("تنظیمات هسته"),
    "basicConfigDesc": MessageLookupByLibrary.simpleMessage(
      "تغییر کلی تنظیمات هسته",
    ),
    "batteryOptimization": MessageLookupByLibrary.simpleMessage(
      "بهینه‌سازی باتری",
    ),
    "batteryOptimizationDesc": MessageLookupByLibrary.simpleMessage(
      "درخواست استثنا از بهینه‌سازی باتری",
    ),
    "bind": MessageLookupByLibrary.simpleMessage("اتصال"),
    "blacklist": MessageLookupByLibrary.simpleMessage("لیست سیاه"),
    "blacklistMode": MessageLookupByLibrary.simpleMessage("حالت لیست سیاه"),
    "blockComment": MessageLookupByLibrary.simpleMessage("کامنت"),
    "blockConnection": MessageLookupByLibrary.simpleMessage("مسدود کردن اتصال"),
    "bpf2socksGuideNotes": MessageLookupByLibrary.simpleMessage(
      "با توقف پروکسی، برنامه‌های BPF جدا می‌شوند؛ نگهبان پس از خرابی، باقی‌مانده‌ها را پاک می‌کند. ترافیک خود هسته مانند سایر حالت‌های روت با نشانه رد می‌شود. این حالت و حالت VPN هرگز هم‌زمان اجرا نمی‌شوند.",
    ),
    "bpf2socksGuidePrereq": MessageLookupByLibrary.simpleMessage(
      "دستگاهی روت‌شده که به این برنامه مجوز سوپریوزر داده باشد، و هسته‌ای با eBPF فعال (اگر eBPF نباشد، انتخاب‌گر حالت این گزینه را خاکستری می‌کند و دلیلش را می‌گوید).",
    ),
    "bpf2socksGuideScenes": MessageLookupByLibrary.simpleMessage(
      "سبک‌ترین مسیر دریافت: برنامه‌های eBPF روی رابط‌ها ترافیک را مستقیم به درگاه SOCKS5 هسته می‌سپارند، بدون دستگاه TUN و بدون زنجیره‌های iptables. روی هسته‌هایی که پشتیبانی می‌کنند، برای کمترین سربار آن را انتخاب کنید.",
    ),
    "bpf2socksGuideSteps": MessageLookupByLibrary.simpleMessage(
      "1. تنظیمات را باز کنید و حالت اجرا را روی BPF2SOCKS (Root) بگذارید.\n2. برگردید و پروکسی را مانند همیشه روشن کنید؛ اگر درخواست سوپریوزر آمد، آن را مجاز کنید.\n3. برای جابه‌جایی، نخست پروکسی را متوقف کنید، سپس حالت دیگری برگزینید و دوباره روشن کنید.",
    ),
    "bpf2socksGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "گزینه خاکستری است: هسته شما eBPF را ارائه نمی‌کند — به‌جای آن از TPROXY یا TUN (Root) استفاده کنید؛ از طرف برنامه راه‌حلی ندارد.\nبارگذار هنگام شروع شکست می‌خورد: گزارش برنامه را ببینید؛ برخی هسته‌های سازندگان حتی با روت هم بارگذاری BPF را محدود می‌کنند.\nترافیک یک رابط دریافت نمی‌شود: رابط‌های اشتراک اینترنت پیداوپنهان می‌شوند؛ نگهبان هنگام تغییر دوباره متصل می‌شود — اگر نگهبان خاموش بود، تنظیمش را تغییر دهید.",
    ),
    "builtIn": MessageLookupByLibrary.simpleMessage("داخلی"),
    "builtInManagedMode": MessageLookupByLibrary.simpleMessage("حالت داخلی"),
    "builtInScript": MessageLookupByLibrary.simpleMessage("اسکریپت داخلی"),
    "bundleAddUrl": MessageLookupByLibrary.simpleMessage("پیوند اشتراک"),
    "bundleAddUrlDesc": MessageLookupByLibrary.simpleMessage(
      "به‌عنوان اشتراک جدید وارد و اضافه شود",
    ),
    "bundleCheckFailed": MessageLookupByLibrary.simpleMessage(
      "بررسی داده‌های همراه ناموفق بود",
    ),
    "bundleCollapse": MessageLookupByLibrary.simpleMessage("جمع کردن اعضا"),
    "bundleCollapseDesc": MessageLookupByLibrary.simpleMessage(
      "در صورت فعال بودن، فقط اطلاعات اشتراک ادغام‌شده در فهرست نمایش داده می‌شود؛ برای باز یا بسته کردن، گوشه پایین سمت راست کارت را لمس کنید",
    ),
    "bundleDedupTip": MessageLookupByLibrary.simpleMessage(
      "گره‌های یکسان فقط یک بار نگه داشته می‌شوند و اعضای اول اولویت دارند",
    ),
    "bundleDroppedDesc": m15,
    "bundleExpand": MessageLookupByLibrary.simpleMessage("باز کردن"),
    "bundleFailures": m16,
    "bundleMemberFailed": m17,
    "bundleMemberLimit": m18,
    "bundleMembers": MessageLookupByLibrary.simpleMessage("اعضا"),
    "bundleMembersDesc": MessageLookupByLibrary.simpleMessage(
      "برای تغییر پیشوند گره‌ها ضربه بزنید، برای مرتب‌سازی بکشید",
    ),
    "bundleNoMembers": MessageLookupByLibrary.simpleMessage(
      "حداقل یک عضو اضافه کنید",
    ),
    "bundlePendingImport": MessageLookupByLibrary.simpleMessage(
      "در انتظار وارد کردن",
    ),
    "bundleProxies": m19,
    "bundleReportDesc": m20,
    "bundleSummary": m21,
    "bundleVerified": MessageLookupByLibrary.simpleMessage("بسته تأیید شد"),
    "bundledRuleSetsRestored": MessageLookupByLibrary.simpleMessage(
      "برخی فایل‌های قوانین همراه برنامه با بستهٔ امضاشده مطابقت نداشتند — محتوای آن‌ها با نسخهٔ تأییدشدهٔ داخل بسته متفاوت بود، احتمالاً به‌دلیل خرابی فایل یا دست‌کاری — بنابراین از بسته بازیابی شدند و نسخه‌های تأییدنشده استفاده نشدند. نیازی به هیچ اقدامی نیست: این محافظت به‌صورت خودکار انجام می‌شود. اگر این اتفاق تکرار شد، برنامه را از نسخهٔ رسمی دوباره نصب کنید.",
    ),
    "bypassDomain": MessageLookupByLibrary.simpleMessage("دامنه‌های استثنا"),
    "bypassDomainDesc": MessageLookupByLibrary.simpleMessage(
      "اعمال تنها در صورت فعال بودن پروکسی سیستم",
    ),
    "bypassDomainEmptyDesc": MessageLookupByLibrary.simpleMessage(
      "دامنه استثنایی وجود ندارد؛ میزبان‌های منطبق از پروکسی سیستم عبور می‌کنند. پیش‌فرض‌های داخلی را در پایین بازگردانید یا با + خودتان اضافه کنید.",
    ),
    "bypassDomainGuideBody": MessageLookupByLibrary.simpleMessage(
      "میزبان‌های این فهرست پروکسی سیستم را دور می‌زنند و مستقیم وصل می‌شوند (فقط هنگام فعال بودن پروکسی سیستم). پیش‌فرض‌های داخلی localhost و بازه‌های خصوصی LAN را پوشش می‌دهند تا سرویس‌های محلی کار کنند. * نویسه عام است، مانند *.example.com. خالی‌کردن فهرست محترم شمرده می‌شود و خودکار پر نمی‌شود؛ برای بازگرداندن فهرست داخلی از «بازگردانی پیش‌فرض‌ها» استفاده کنید.",
    ),
    "bypassPrivateRoute": MessageLookupByLibrary.simpleMessage(
      "استثنای شبکه خصوصی",
    ),
    "bypassPrivateRouteDesc": MessageLookupByLibrary.simpleMessage(
      "استثنای خودکار آدرس‌های شبکه خصوصی (LAN)",
    ),
    "cacheAlgorithm": MessageLookupByLibrary.simpleMessage(
      "الگوریتم حافظه پنهان",
    ),
    "cacheAlgorithmArcDesc": MessageLookupByLibrary.simpleMessage(
      "حافظه نهان تطبیقی که میان 항목‌های تازه و پرکاربرد تعادل برقرار می‌کند.",
    ),
    "cacheAlgorithmLruDesc": MessageLookupByLibrary.simpleMessage(
      "نخست 항목‌هایی را حذف می‌کند که از همه دیرتر استفاده شده‌اند.",
    ),
    "cacheCorrupt": MessageLookupByLibrary.simpleMessage(
      "حافظه پنهان آسیب دیده است. آیا پاکسازی شود؟",
    ),
    "cameraPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "دسترسی به دوربین خاموش است. در تنظیمات سیستم به این برنامه اجازه استفاده از دوربین بدهید و دوباره اسکن کنید.",
    ),
    "cameraPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "برای اسکن کد QR دسترسی دوربین لازم است. لطفاً از تنظیمات مجوز دهید.",
    ),
    "cancel": MessageLookupByLibrary.simpleMessage("لغو"),
    "cancelFilterSystemApp": MessageLookupByLibrary.simpleMessage(
      "لغو فیلتر برنامه‌های سیستم",
    ),
    "cancelSelectAll": MessageLookupByLibrary.simpleMessage("لغو انتخاب همه"),
    "categoryAi": MessageLookupByLibrary.simpleMessage("AI"),
    "categoryAll": MessageLookupByLibrary.simpleMessage("همه"),
    "categoryChina": MessageLookupByLibrary.simpleMessage("مستقیم چین"),
    "categoryCrypto": MessageLookupByLibrary.simpleMessage("ارز دیجیتال"),
    "categoryDeveloper": MessageLookupByLibrary.simpleMessage("توسعه‌دهندگان"),
    "categoryGaming": MessageLookupByLibrary.simpleMessage("مرکز بازی"),
    "categorySocial": MessageLookupByLibrary.simpleMessage(
      "پلتفرم‌های اجتماعی",
    ),
    "categoryStreaming": MessageLookupByLibrary.simpleMessage("رسانه‌های جاری"),
    "chainAddExit": MessageLookupByLibrary.simpleMessage("افزودن خروجی"),
    "chainAttention": MessageLookupByLibrary.simpleMessage(
      "تنظیمات زنجیره نیاز به توجه دارد",
    ),
    "chainBadge": MessageLookupByLibrary.simpleMessage("زنجیره"),
    "chainChooseOtherProfile": MessageLookupByLibrary.simpleMessage(
      "پروفایل دیگری انتخاب کنید",
    ),
    "chainChooseTarget": MessageLookupByLibrary.simpleMessage(
      "یک پروکسی یا گروه انتخاب کنید",
    ),
    "chainCoreInternal": MessageLookupByLibrary.simpleMessage("داخلی هسته"),
    "chainDiagnosis": MessageLookupByLibrary.simpleMessage("تشخیص زنجیره"),
    "chainEnable": MessageLookupByLibrary.simpleMessage("فعال‌کردن"),
    "chainEnableDesc": MessageLookupByLibrary.simpleMessage(
      "پروکسی زنجیره‌ای واقعی، ورودی تا خروجی",
    ),
    "chainEntry": MessageLookupByLibrary.simpleMessage("ورودی"),
    "chainExit": MessageLookupByLibrary.simpleMessage("خروجی"),
    "chainExitProfile": MessageLookupByLibrary.simpleMessage("پروفایل خروجی"),
    "chainExitScriptHint": MessageLookupByLibrary.simpleMessage(
      "برای نمایه خروجی اسکریپت را فعال نکنید.",
    ),
    "chainForm": MessageLookupByLibrary.simpleMessage("شکل زنجیره"),
    "chainFormDirect": MessageLookupByLibrary.simpleMessage(
      "مستقیم (ورودی ← خروجی)",
    ),
    "chainFormUnsupported": MessageLookupByLibrary.simpleMessage(
      "پشتیبانی نمی‌شود (جلوی خودساختهٔ Cloudflare ← خروجی WireGuard/IPv6)",
    ),
    "chainFormWarpRelay": MessageLookupByLibrary.simpleMessage(
      "رلهٔ ترجمه (ورودی ← رلهٔ WARP ← خروجی)",
    ),
    "chainIssueIncomplete": MessageLookupByLibrary.simpleMessage(
      "پیش از فعال‌کردن زنجیره، هم ورودی و هم خروجی را انتخاب کنید.",
    ),
    "chainIssueOtherProfile": MessageLookupByLibrary.simpleMessage(
      "خروجی را از پروفایل دیگری انتخاب کنید.",
    ),
    "chainIssueSameNode": MessageLookupByLibrary.simpleMessage(
      "ورودی و خروجی نمی‌توانند یک پروکسی یا گروه باشند.",
    ),
    "chainIssueUnavailable": MessageLookupByLibrary.simpleMessage(
      "یک پروکسی، گروه یا پروفایل انتخاب‌شده در دسترس نیست. دوباره انتخاب کنید.",
    ),
    "chainLivePaths": MessageLookupByLibrary.simpleMessage("مسیرهای زنده"),
    "chainLocalDevice": MessageLookupByLibrary.simpleMessage("این دستگاه"),
    "chainNoActive": MessageLookupByLibrary.simpleMessage("اتصال فعالی نیست"),
    "chainNoEntry": MessageLookupByLibrary.simpleMessage(
      "گزینه‌ای برای ورودی نیست",
    ),
    "chainNoEntryDesc": MessageLookupByLibrary.simpleMessage(
      "پروفایل کنونی هیچ پروکسی یا گروه در دسترسی ندارد.",
    ),
    "chainNoExitChoices": MessageLookupByLibrary.simpleMessage(
      "گزینه‌ای برای خروجی نیست",
    ),
    "chainNoExitChoicesDesc": MessageLookupByLibrary.simpleMessage(
      "پروفایل انتخاب‌شده هیچ پروکسی یا گروه در دسترسی ندارد.",
    ),
    "chainNoExits": MessageLookupByLibrary.simpleMessage(
      "این پروفایل هیچ خروجی در دسترسی ندارد.",
    ),
    "chainNoOtherProfiles": MessageLookupByLibrary.simpleMessage(
      "پروفایل دیگری نیست",
    ),
    "chainNoOtherProfilesDesc": MessageLookupByLibrary.simpleMessage(
      "خروجی باید از پروفایل دیگر باشد",
    ),
    "chainNoRecent": MessageLookupByLibrary.simpleMessage("هنوز سابقه‌ای نیست"),
    "chainNotInProfile": MessageLookupByLibrary.simpleMessage(
      "در این پروفایل یافت نشد",
    ),
    "chainNotInSelectedProfile": MessageLookupByLibrary.simpleMessage(
      "در پروفایل انتخاب‌شده یافت نشد",
    ),
    "chainPath": MessageLookupByLibrary.simpleMessage("مسیر زنجیره"),
    "chainPathUnknown": MessageLookupByLibrary.simpleMessage("مسیر نامشخص"),
    "chainPublicNat64": MessageLookupByLibrary.simpleMessage(
      "IPv4 از طریق دروازه‌های عمومی NAT64",
    ),
    "chainPublicNat64Desc": MessageLookupByLibrary.simpleMessage(
      "به‌طور پیش‌فرض خاموش است. وقتی خروجی زنجیره فقط IPv6 است و NAT64 خودش را ندارد، روشن‌کردن این گزینه مقصدهای IPv4 را از طریق دروازه‌های عمومی NAT64 شخص ثالث (nat64.net و دیگران) می‌فرستد، همچنان کاملاً از راه خروجی زنجیره؛ دروازه می‌تواند نشانی IPv4 مقصد و نشانی IPv6 خروجی را ببیند و ممکن است گزارش نگه دارد. اگر این برایتان مهم است خاموش بماند؛ در آن صورت مقصدهای IPv4 دسترس‌ناپذیر می‌مانند.",
    ),
    "chainRecentRecords": MessageLookupByLibrary.simpleMessage("سوابق اخیر"),
    "chainSettingsLoadFailed": MessageLookupByLibrary.simpleMessage(
      "تنظیمات ذخیره‌شده زنجیره خوانده نشد (ممکن است داده‌های ذخیره‌شده خراب شده باشد)، بنابراین فرود زنجیره‌ای در حال حاضر فعال نیست. راه‌حل: ورودی و خروجی را در تنظیمات زنجیره دوباره انتخاب کنید، یا تنظیمات زنجیره را پاک کرده و دوباره تلاش کنید.",
    ),
    "chainStaleEntry": MessageLookupByLibrary.simpleMessage(
      "گروه یا گره انتخاب‌شده به‌عنوان ورودی زنجیره دیگر در نمایه فعلی نیست. لطفاً ورودی را در تنظیمات زنجیره دوباره انتخاب کنید.",
    ),
    "chainStaleExitProfile": MessageLookupByLibrary.simpleMessage(
      "نمایه‌ای که به‌عنوان خروجی زنجیره انتخاب شده بود دیگر وجود ندارد. لطفاً نمایه خروجی را در تنظیمات زنجیره دوباره انتخاب کنید.",
    ),
    "chainStaleExitSameProfile": MessageLookupByLibrary.simpleMessage(
      "خروجی زنجیره باید از نمایه دیگری انتخاب شود. لطفاً خروجی را در تنظیمات زنجیره دوباره انتخاب کنید.",
    ),
    "chainStaleExitTarget": MessageLookupByLibrary.simpleMessage(
      "گروه یا گره انتخاب‌شده به‌عنوان خروجی زنجیره دیگر در نمایه خروجی نیست. لطفاً خروجی را در تنظیمات زنجیره دوباره انتخاب کنید.",
    ),
    "chainTarget": MessageLookupByLibrary.simpleMessage("مقصد"),
    "chainTargetGroup": MessageLookupByLibrary.simpleMessage("گروه"),
    "chainTargetProxy": MessageLookupByLibrary.simpleMessage("پروکسی"),
    "chainTitle": MessageLookupByLibrary.simpleMessage("زنجیره"),
    "chainUpdatedAt": m22,
    "chainUserTraffic": MessageLookupByLibrary.simpleMessage("ترافیک کاربر"),
    "chainWarnCfEntryWgUnsupported": MessageLookupByLibrary.simpleMessage(
      "پشتیبانی نمی‌شود: جلوی خودساختهٔ Cloudflare + خروجی WireGuard/IPv6. ورودی‌های CF، UDP را عبور نمی‌دهند و دست‌دادن رد نمی‌شود؛ زنجیره به حالت مستقیم برگشت و ممکن است وصل نشود. از ورودی فرودگاهی/UDP بومی به‌عنوان جلو استفاده کنید یا جلوی CF را با خروجی TCP ترکیب کنید.",
    ),
    "chainWarnEntryTcpOnly": MessageLookupByLibrary.simpleMessage(
      "ورودی TCP و خروجی نیازمند UDP است؛ رلهٔ WARP خودکار فعال شد. اگر ورودی از نوع خودساختهٔ Cloudflare باشد، ترکیب آن با خروجی WireGuard/IPv6 پشتیبانی نمی‌شود (ورودی‌های CF، UDP را عبور نمی‌دهند)؛ از ورودی فرودگاهی/UDP بومی استفاده کنید یا جلوی CF را با خروجی TCP ترکیب کنید.",
    ),
    "chainWarnIpv6OnlyOff": MessageLookupByLibrary.simpleMessage(
      "این ترکیب هنوز کار نمی‌کند: خروجی تونل فقط IPv6 است، اما کلید سراسری IPv6 خاموش است و نشانی سرورش حتی تفکیک نمی‌شود. ابتدا IPv6 را در تنظیمات روشن کنید. پس از روشن‌شدن، ترافیک IPv6 از خروجی می‌رود و ترافیک IPv4 با NAT64 در سمت خروجی ترجمه می‌شود و روی خروجی زنجیره می‌ماند؛ اگر شبکه خروجی NAT64 نداشته باشد، مقصدهای IPv4 دسترس‌ناپذیر خواهند بود.",
    ),
    "chainWarnWarpRelayFailed": MessageLookupByLibrary.simpleMessage(
      "ثبت رلهٔ WARP ناموفق بود؛ زنجیره به حالت مستقیم برگشت و ممکن است وصل نشود. اگر ورودی از نوع خودساختهٔ Cloudflare باشد، ترکیب آن با خروجی WireGuard/IPv6 پشتیبانی نمی‌شود (ورودی‌های CF، UDP را عبور نمی‌دهند). از ورودی فرودگاهی/UDP بومی استفاده کنید یا جلوی CF را با خروجی TCP ترکیب کنید؛ برای تلاش دستی ضربه بزنید — تلاش دوره‌ای خودکار وجود ندارد.",
    ),
    "chainWarnWgNoUdp": MessageLookupByLibrary.simpleMessage(
      "این ترکیب کار نمی‌کند: خروجی WireGuard است و به ورودی نیاز دارد که UDP را رله کند، اما ورودی انتخاب‌شده فقط TCP است (مانند Reality، AnyTLS یا انتقال ws/xhttp). ورودیِ دارای UDP انتخاب کنید (Hysteria2، TUIC یا گرهی با UDP فعال).",
    ),
    "chainWarnWgUdpUnknown": MessageLookupByLibrary.simpleMessage(
      "توجه: خروجی WireGuard است و به ورودی نیاز دارد که UDP را رله کند. از پیکربندی ورودی انتخاب‌شده نمی‌توان فهمید UDP را رله می‌کند یا نه؛ اگر خروجی دچار پایان مهلت شد، به ورودی Hysteria2/TUIC یا ورودی با UDP فعال تغییر دهید.",
    ),
    "chainWarpRelayRegisterFailed": MessageLookupByLibrary.simpleMessage(
      "ثبت رلهٔ WARP ناموفق بود؛ حالت مستقیم ممکن است وصل نشود. اگر ورودی از نوع خودساختهٔ Cloudflare باشد، این ترکیب پشتیبانی نمی‌شود",
    ),
    "changeRoutingModeDesc": MessageLookupByLibrary.simpleMessage(
      "حالت «سراسر جهان» یا «مستقیم»، استثناهای مستقیم صریح سیستم (مستقیم چین، شبکه محلی مستقیم) را متوقف می‌کند. گزینه‌های رهگیری (حریم خصوصی، مسدودسازی WebRTC، مسدودسازی تبلیغات) در حالت جدید همچنان فعال‌اند. انتخاب‌ها حفظ می‌شوند و با بازگشت به حالت قوانین، استثناها از سر گرفته می‌شوند.",
    ),
    "changeRoutingModeTitle": MessageLookupByLibrary.simpleMessage(
      "حالت مسیریابی تغییر کند؟",
    ),
    "chasingDots": MessageLookupByLibrary.simpleMessage("نقاط تعقیب‌کننده"),
    "checkError": MessageLookupByLibrary.simpleMessage("بررسی ناموفق بود"),
    "checkFailed": MessageLookupByLibrary.simpleMessage(
      "بررسی کامل نشد. ممکن است شبکه یا خروجی فعلی در دسترس نباشد؛ کمی صبر کنید و دوباره تلاش کنید.",
    ),
    "checkOrAddProfile": MessageLookupByLibrary.simpleMessage(
      "لطفاً ابتدا یک پروفایل اضافه کنید",
    ),
    "checkUpdate": MessageLookupByLibrary.simpleMessage("بررسی بروزرسانی"),
    "checkUpdateError": MessageLookupByLibrary.simpleMessage(
      "شما از آخرین نسخه استفاده می‌کنید",
    ),
    "checkUpdateFailed": MessageLookupByLibrary.simpleMessage(
      "بررسی به‌روزرسانی ناموفق بود. اتصال شبکه را بررسی کنید و دوباره تلاش کنید.",
    ),
    "checkUrlTip": MessageLookupByLibrary.simpleMessage(
      "لطفاً درستی نشانی URL را بررسی کنید",
    ),
    "checkedAgo": m23,
    "checking": MessageLookupByLibrary.simpleMessage("در حال بررسی..."),
    "chooseFront": MessageLookupByLibrary.simpleMessage("انتخاب گره یا گروه"),
    "circle": MessageLookupByLibrary.simpleMessage("حلقه"),
    "clear": MessageLookupByLibrary.simpleMessage("پاک کردن"),
    "clearCache": MessageLookupByLibrary.simpleMessage("پاک‌سازی کش"),
    "clearCacheDesc": MessageLookupByLibrary.simpleMessage(
      "آیا حافظه پنهان FakeIP و DNS پاکسازی شود؟",
    ),
    "clearCacheTitle": MessageLookupByLibrary.simpleMessage(
      "پاکسازی حافظه پنهان",
    ),
    "clearData": MessageLookupByLibrary.simpleMessage("پاکسازی تنظیمات برنامه"),
    "clearDataDone": MessageLookupByLibrary.simpleMessage(
      "تنظیمات برنامه پاک شد (فایل‌های اشتراک نگه داشته شدند)",
    ),
    "clearDataTipDesc": MessageLookupByLibrary.simpleMessage(
      "همه تنظیمات برنامه به حالت پیش‌فرض بازمی‌گردند. اشتراک‌ها، اسکریپت‌ها و گره‌ها نگه داشته می‌شوند. ادامه می‌دهید؟",
    ),
    "clearDataTipTitle": MessageLookupByLibrary.simpleMessage("عملیات حساس"),
    "clearDelayHistory": MessageLookupByLibrary.simpleMessage(
      "پاک کردن تاریخچه",
    ),
    "clearDelayHistoryTip": MessageLookupByLibrary.simpleMessage(
      "همهٔ تاریخچهٔ تأخیر این دستگاه حذف شود؟ قابل برگشت نیست.",
    ),
    "clearFilter": MessageLookupByLibrary.simpleMessage("پاک کردن فیلترها"),
    "clipboard": MessageLookupByLibrary.simpleMessage("حافظه موقت"),
    "clipboardDesc": MessageLookupByLibrary.simpleMessage(
      "دریافت خودکار لینک از حافظه موقت",
    ),
    "clipboardExport": MessageLookupByLibrary.simpleMessage(
      "خروجی به حافظه موقت",
    ),
    "clipboardImport": MessageLookupByLibrary.simpleMessage(
      "وارد کردن از حافظه موقت",
    ),
    "clipboardReadFailed": MessageLookupByLibrary.simpleMessage(
      "خواندن کلیپ‌بورد ناموفق بود. پیام اصلی زیر را باز کنید تا آن را ببینید یا کپی کنید.",
    ),
    "close": MessageLookupByLibrary.simpleMessage("بستن"),
    "closeAll": MessageLookupByLibrary.simpleMessage("بستن همه"),
    "cloudflareTerms": MessageLookupByLibrary.simpleMessage(
      "شرایط خدمات Cloudflare",
    ),
    "coexistAttention": MessageLookupByLibrary.simpleMessage("نیازمند توجه"),
    "coexistExitDns": MessageLookupByLibrary.simpleMessage("DNS خروجی"),
    "coexistExitDnsDesc": MessageLookupByLibrary.simpleMessage(
      "وقتی گرهٔ خروجی برگزیده شود، حل نام از خروجی پیروی می‌کند تا پاسخ‌ها با محل خروج ترافیک یکی باشد.",
    ),
    "coexistMagicDnsDesc": MessageLookupByLibrary.simpleMessage(
      "نام دستگاه‌ها از راه حل‌کنندهٔ شبکهٔ گروهی حل می‌شود.",
    ),
    "coexistOff": MessageLookupByLibrary.simpleMessage("خاموش / نامرتبط"),
    "coexistOk": MessageLookupByLibrary.simpleMessage("در حال اجرا"),
    "coexistPacBypass": MessageLookupByLibrary.simpleMessage(
      "دور زدن پروکسی سیستم",
    ),
    "coexistPacBypassDesc": MessageLookupByLibrary.simpleMessage(
      "تا وقتی شبکهٔ گروهی روشن است، نام آن (*.ts.net) و بازه‌هایش (100.64.0.0/10 و fd7a:115c:a1e0::/48) خودکار به فهرست دور زدن پروکسی سیستم افزوده می‌شوند؛ فهرست خودتان نگه داشته و هنگام خاموشی بازگردانده می‌شود.",
    ),
    "coexistTailnetRoute": MessageLookupByLibrary.simpleMessage(
      "مسیر شبکهٔ گروهی",
    ),
    "coexistTailnetRouteDesc": MessageLookupByLibrary.simpleMessage(
      "نشانی‌های شبکهٔ گروهی به ورودی داخلی می‌روند، نه گرهٔ پروکسی.",
    ),
    "coexistTunExclude": MessageLookupByLibrary.simpleMessage("گرفتن TUN"),
    "coexistTunExcludeDesc": MessageLookupByLibrary.simpleMessage(
      "با TUN روشن، فضای شبکهٔ گروهی گرفته و به ورودی مسیریابی می‌شود؛ با TUN خاموش، برنامه‌های دیگر شاید به نشانی‌های آن نرسند.",
    ),
    "coexistenceTitle": MessageLookupByLibrary.simpleMessage("بررسی هم‌زیستی"),
    "collapse": MessageLookupByLibrary.simpleMessage("جمع کردن"),
    "color": MessageLookupByLibrary.simpleMessage("رنگ"),
    "colorSchemes": MessageLookupByLibrary.simpleMessage("پالت‌های رنگی"),
    "columns": MessageLookupByLibrary.simpleMessage("تعداد ستون‌ها"),
    "compatible": MessageLookupByLibrary.simpleMessage("حالت سازگاری"),
    "compatibleDesc": MessageLookupByLibrary.simpleMessage(
      "غیرفعال‌سازی برخی ویژگی‌ها جهت سازگاری کامل با Clash",
    ),
    "concurrencyLimit": MessageLookupByLibrary.simpleMessage("محدودیت همزمانی"),
    "concurrencyLimitDesc": MessageLookupByLibrary.simpleMessage(
      "حداکثر تعداد تست همزمان تاخیر",
    ),
    "configProtectionFailed": MessageLookupByLibrary.simpleMessage(
      "رمزگذاری اطلاعات ورود برای ذخیره‌سازی ممکن نشد، بنابراین پیکربندی ذخیره نشد. پیکربندی ذخیره‌شده قبلی بدون تغییر باقی مانده است. بررسی کنید که ذخیره‌سازی امن سیستم (کی‌چین) در دسترس باشد و دوباره تلاش کنید.",
    ),
    "configRollbackNotice": MessageLookupByLibrary.simpleMessage(
      "پیکربندی تازه اعمال نشد، پس پیکربندی کاری پیشین نگه داشته شد",
    ),
    "confirm": MessageLookupByLibrary.simpleMessage("تایید"),
    "congestionController": MessageLookupByLibrary.simpleMessage(
      "کنترل ازدحام",
    ),
    "connection": MessageLookupByLibrary.simpleMessage("اتصال فعال"),
    "connectionCloseFailed": MessageLookupByLibrary.simpleMessage(
      "بستن اتصال ناموفق بود. دوباره تلاش کنید",
    ),
    "connections": MessageLookupByLibrary.simpleMessage("اتصالات"),
    "connectionsActive": MessageLookupByLibrary.simpleMessage("فعال"),
    "connectionsClosed": MessageLookupByLibrary.simpleMessage("بسته‌شده"),
    "connectionsDesc": MessageLookupByLibrary.simpleMessage(
      "مشاهده اتصالات فعال و بسته‌شده",
    ),
    "connectionsSort": MessageLookupByLibrary.simpleMessage(
      "مرتب‌سازی اتصال‌ها",
    ),
    "connectionsSortDefaultDesc": MessageLookupByLibrary.simpleMessage(
      "تازه‌ترین اتصال‌ها نخست.",
    ),
    "connectionsSortRealTimeSpeedDesc": MessageLookupByLibrary.simpleMessage(
      "سریع‌ترین اتصال‌ها نخست، بر پایه سرعت کنونی.",
    ),
    "connectionsSortTotalTrafficDesc": MessageLookupByLibrary.simpleMessage(
      "اتصال‌هایی با بیشترین ترافیک کل نخست.",
    ),
    "connectivity": MessageLookupByLibrary.simpleMessage("وضعیت اتصال:"),
    "connectivityAllReachable": MessageLookupByLibrary.simpleMessage(
      "همه در دسترس‌اند",
    ),
    "connectivityDomesticTargets": MessageLookupByLibrary.simpleMessage(
      "بررسی داخلی",
    ),
    "connectivityExitTargets": MessageLookupByLibrary.simpleMessage(
      "بررسی خروجی",
    ),
    "connectivityFailedRemedy": MessageLookupByLibrary.simpleMessage(
      "اتصال برقرار نشد: وضعیت شبکه و پروکسی را بررسی کنید، از در حال اجرا بودن هسته مطمئن شوید و دوباره تلاش کنید",
    ),
    "connectivityNoneReachable": MessageLookupByLibrary.simpleMessage(
      "هیچ‌کدام در دسترس نیست",
    ),
    "connectivityNotTested": MessageLookupByLibrary.simpleMessage(
      "هنوز آزمایش نشده است",
    ),
    "connectivityPartiallyReachable": MessageLookupByLibrary.simpleMessage(
      "برخی در دسترس‌اند",
    ),
    "connectivityTest": MessageLookupByLibrary.simpleMessage("آزمون اتصال"),
    "connectivityTestDesc": MessageLookupByLibrary.simpleMessage(
      "بررسی سالم بودن مسیر این گره",
    ),
    "connectivityTesting": MessageLookupByLibrary.simpleMessage(
      "در حال آزمایش…",
    ),
    "connectivityTimeoutRemedy": MessageLookupByLibrary.simpleMessage(
      "مهلت اتصال به پایان رسید: بررسی کنید گره خروجی فعلی کار می‌کند یا گره را عوض کرده و دوباره تلاش کنید",
    ),
    "connectivityUnreachable": MessageLookupByLibrary.simpleMessage(
      "در دسترس نیست",
    ),
    "contactMe": MessageLookupByLibrary.simpleMessage("تماس با ما"),
    "content": MessageLookupByLibrary.simpleMessage("محتوا"),
    "contentScheme": MessageLookupByLibrary.simpleMessage("پوسته محتوا"),
    "continent": MessageLookupByLibrary.simpleMessage("قاره"),
    "controlSecret": MessageLookupByLibrary.simpleMessage("رمز عبور کنترل"),
    "controlSecretDesc": MessageLookupByLibrary.simpleMessage(
      "رمز عبور دسترسی به RESTful API",
    ),
    "converterConverting": MessageLookupByLibrary.simpleMessage(
      "در حال تبدیل…",
    ),
    "converterDesc": MessageLookupByLibrary.simpleMessage(
      "اشتراک‌ها را همین روی این دستگاه به پیکربندی آماده تبدیل کنید — بدون حساب، بدون توکن، بدون سرور واسطه.",
    ),
    "converterDescShort": MessageLookupByLibrary.simpleMessage("تبدیل اشتراک"),
    "converterErrFetchFailed": MessageLookupByLibrary.simpleMessage(
      "نشانی اشتراک باز نشد. اتصال شبکه و نشانی را بررسی کنید و دوباره تلاش کنید.",
    ),
    "converterErrNoNodes": MessageLookupByLibrary.simpleMessage(
      "گره قابل استفاده‌ای پیدا نشد. بررسی کنید منابع اشتراک معتبر باشند و پیوندها کامل باشند.",
    ),
    "converterErrSourcesRequired": MessageLookupByLibrary.simpleMessage(
      "حداقل یک پیوند اشتراک مبدأ وارد کنید.",
    ),
    "converterErrTooBig": MessageLookupByLibrary.simpleMessage(
      "محتوای اشتراک برای تبدیل روی این دستگاه بیش از حد بزرگ است (حد: ۳۲ مگابایت برای هر منبع، ۶۴ مگابایت در مجموع). برخی منابع را حذف کنید و دوباره تلاش کنید.",
    ),
    "converterErrTooManyNodes": MessageLookupByLibrary.simpleMessage(
      "گره‌ها بیش از حد زیادند (بیش از ۲۰۰۰۰). منابع را جدا کنید و جداگانه تبدیل کنید.",
    ),
    "converterErrUnrecognized": MessageLookupByLibrary.simpleMessage(
      "این محتوا به‌عنوان اشتراک شناسایی نشد. پیوند اشتراک، سند Clash یا sing-box، یا پیوند گره‌ها را بچسبانید.",
    ),
    "converterExpireLabel": MessageLookupByLibrary.simpleMessage(
      "تاریخ انقضا (اختیاری)",
    ),
    "converterGuideChainBody": MessageLookupByLibrary.simpleMessage(
      "راه‌اندازی‌های قدیمی مبدل پیکربندی‌های زنجیره‌ای (اشتراک ورودی ← اشتراک خروجی) را روی سرور می‌ساختند. در این برنامه زنجیره‌سازی قابلیتی بومی است: اشتراک‌ها را معمولی وارد کنید، سپس زنجیره را در تنظیمات زنجیره برنامه بسازید — گروه فرود، ورودی و خروجی آنجا انتخاب و مستقیم توسط هسته اعمال می‌شوند. اشتراک‌های تبدیل‌شده دقیقاً مثل هر اشتراک دیگری با زنجیره‌ها کار می‌کنند.",
    ),
    "converterGuideChainTitle": MessageLookupByLibrary.simpleMessage(
      "درباره زنجیره‌ها",
    ),
    "converterGuideDataBody": MessageLookupByLibrary.simpleMessage(
      "همه‌چیز روی همین دستگاه رخ می‌دهد. منابعی که می‌چسبانید، گره‌هایشان و پیکربندی تبدیل‌شده هرگز دستگاه را ترک نمی‌کنند، جز یک مورد: گرفتن نشانی‌های اشتراک خودتان، که همان درخواستی است که هر به‌روزرسانی اشتراک می‌فرستد. هیچ حساب، توکن یا سرویس شخص ثالثی در کار نیست و هیچ اطلاعاتی درباره اشتراک‌هایتان برای توسعه‌دهنده فرستاده نمی‌شود. اشتراک واردشده منابعش را روی دستگاه نگه می‌دارد تا به‌روزرسانی‌ها محلی دوباره تبدیل شوند؛ اشتراک را حذف کنید تا منابعش هم حذف شوند.",
    ),
    "converterGuideDataTitle": MessageLookupByLibrary.simpleMessage(
      "حریم خصوصی و داده‌های شما",
    ),
    "converterGuideErrorsBody": MessageLookupByLibrary.simpleMessage(
      "گره قابل استفاده‌ای نیست: هیچ منبعی گرهی تولید نکرد — پیوندها شاید ناقص‌اند، اشتراک‌ها خالی یا منقضی‌اند، یا قالبشان خوانده نمی‌شود. پیوند منبع را در مرورگر باز کنید تا پاسخش را بررسی کنید.\nنشانی باز نشد: دستگاه اصلاً نتوانست اشتراک را بگیرد. شبکه (برنامه از همان مسیر محافظت‌شده دانلود اشتراک استفاده می‌کند) و خود نشانی را بررسی کنید.\nمنبعی که صفحه خطا برمی‌گرداند پس از چند تلاش با هویت‌های مختلف مشتری رد می‌شود؛ اگر دست‌کم یک منبع گره بدهد، تبدیل با همان‌ها موفق می‌شود.\nپیکربندی تبدیل‌شده توسط برنامه رد شد: منبع را به ارائه‌دهنده‌اش گزارش کنید — مبدل فقط پیکربندی با چیدمان استاندارد می‌سازد، پس رد شدن معمولاً یعنی خود منبع خراب بوده است.",
    ),
    "converterGuideErrorsTitle": MessageLookupByLibrary.simpleMessage(
      "وقتی چیزی خراب می‌شود",
    ),
    "converterGuideImportBody": MessageLookupByLibrary.simpleMessage(
      "منابع را وارد کنید — پیوندهای اشتراک یا پیوند تک‌گره‌ها، هر کدام در یک خط (جداکننده | هم کار می‌کند). چند منبع در یک پیکربندی ادغام می‌شوند. یا «استفاده از اشتراک موجود» را بزنید تا از اشتراکی که در برنامه دارید شروع کنید. اگر خواستید نامی بدهید و سپس «تبدیل و وارد کردن» را بزنید. ورودی‌های پشتیبانی‌شده: نشانی اشتراک (YAML کلش، JSON سینگ‌باکس، فهرست‌های base64 و اسناد proxy-provider به‌طور خودکار شناسایی می‌شوند) و پیوند مستقیم گره‌ها (Shadowsocks، VMess، VLESS، Trojan، Hysteria2، TUIC، AnyTLS و نقاط پایانی پروکسی HTTP(S)). پیکربندی تبدیل‌شده چیدمان استاندارد را دارد: گروه‌های منطقه‌ای با انتخاب خودکار، گروه‌های سرویس، مجموعه‌های قانون و پروکسی پیش‌فرض با انتخاب خودکار در ابتدا.",
    ),
    "converterGuideImportTitle": MessageLookupByLibrary.simpleMessage(
      "تبدیل و وارد کردن",
    ),
    "converterGuideRemovedBody": MessageLookupByLibrary.simpleMessage(
      "در نسخه‌های قبلی می‌توانستید مبدل را با یک کلیک در حساب Cloudflare خودتان مستقر کنید. این قابلیت حذف شده است: تبدیل اکنون به‌طور کامل روی همین دستگاه انجام می‌شود — بدون حساب و بدون توکن، و هیچ داده‌ای جز واکشی اشتراک‌های خودتان به جایی ارسال نمی‌شود. اگر با نسخه‌ای قبلی مبدلی مستقر کرده‌اید، آن مبدل همچنان در حساب Cloudflare خودتان کار می‌کند اما این برنامه دیگر به آن متصل نمی‌شود. می‌توانید نشانی آن را در برنامه‌های دیگر استفاده کنید یا آن را از داشبورد Cloudflare حذف کنید: Workers & Pages ← subscription-chain-converter ← تنظیمات ← حذف. تبدیل محلی تغییری نکرده است.",
    ),
    "converterGuideRemovedTitle": MessageLookupByLibrary.simpleMessage(
      "استقرار ابری (حذف شد)",
    ),
    "converterGuideTitle": MessageLookupByLibrary.simpleMessage("راهنمای مبدل"),
    "converterGuideUsageBody": MessageLookupByLibrary.simpleMessage(
      "وقتی اشتراک منبع مصرف خودش را گزارش می‌کند، مبدل گزارش همه منابع را با هم جمع می‌کند (زودترین انقضا ملاک است) و روی اشتراک واردشده نشان می‌دهد. سه فیلد اختیاری فقط جایگزین منابعی‌اند که چیزی گزارش نمی‌کنند: حجم کل ترافیک (عدد ساده یعنی گیگابایت؛ واحدهایی مثل 1.5TB یا 500GB هم کار می‌کنند)، ترافیک مصرف‌شده و تاریخ انقضا (YYYY-MM-DD، پایان همان روز به وقت پکن). مگر اینکه منبعی مصرف نشان ندهد و بخواهید نمایش داده شود، خالی بگذارید.",
    ),
    "converterGuideUsageTitle": MessageLookupByLibrary.simpleMessage(
      "ترافیک و انقضا",
    ),
    "converterGuideWhatBody": MessageLookupByLibrary.simpleMessage(
      "برخی اشتراک‌ها پیش از استفاده در این برنامه باید تبدیل شوند: قالب‌ها متفاوت‌اند، گره‌ها باید گروه‌بندی شوند و اطلاعات ترافیک و انقضا باید منتقل شود. این مبدل کاملاً روی همین دستگاه اجرا می‌شود — همان تبدیلی که سرویس مبدل مستقل انجام می‌دهد، اما به‌صورت محلی. حسابی برای ساخت نیست، توکنی برای چسباندن نیست و سرور واسطه‌ای وجود ندارد: پیوندهای اشتراک را می‌چسبانید (یا اشتراک موجودی را انتخاب می‌کنید)، تبدیل را می‌زنید و نتیجه به‌عنوان یک اشتراک معمولی وارد می‌شود. به‌روزرسانی بعدی آن اشتراک، تبدیل را دوباره روی این دستگاه اجرا می‌کند تا گره‌های تازه با همان گروه‌ها و قوانین برسند.",
    ),
    "converterGuideWhatTitle": MessageLookupByLibrary.simpleMessage(
      "این چیست؟",
    ),
    "converterImport": MessageLookupByLibrary.simpleMessage(
      "تبدیل و وارد کردن",
    ),
    "converterImportButton": MessageLookupByLibrary.simpleMessage(
      "تبدیل و وارد کردن",
    ),
    "converterImportDesc": MessageLookupByLibrary.simpleMessage(
      "تبدیل اشتراک به‌صورت محلی و وارد کردن آن",
    ),
    "converterImportDone": MessageLookupByLibrary.simpleMessage(
      "تبدیل و به‌عنوان اشتراک وارد شد.",
    ),
    "converterLocalNote": MessageLookupByLibrary.simpleMessage(
      "تبدیل کاملاً روی این دستگاه اجرا می‌شود. منابع شما هرگز جایی بارگذاری نمی‌شوند — تنها درخواست‌های شبکه، نشانی‌های اشتراک خودتان را می‌گیرند.",
    ),
    "converterNameLabel": MessageLookupByLibrary.simpleMessage(
      "نام اشتراک (اختیاری)",
    ),
    "converterPickExisting": MessageLookupByLibrary.simpleMessage(
      "استفاده از اشتراک موجود",
    ),
    "converterPreviewDroppedLabel": MessageLookupByLibrary.simpleMessage(
      "گره‌های نامعتبر حذف‌شده",
    ),
    "converterPreviewFailClosedDialerLabel":
        MessageLookupByLibrary.simpleMessage(
          "گره‌های زنجیره‌ای مسدودشده (ورودی موجود نیست)",
        ),
    "converterPreviewGroupsLabel": MessageLookupByLibrary.simpleMessage(
      "گروه‌های پروکسی",
    ),
    "converterPreviewNodesLabel": MessageLookupByLibrary.simpleMessage(
      "گره‌ها",
    ),
    "converterPreviewTitle": MessageLookupByLibrary.simpleMessage(
      "نتیجه تبدیل",
    ),
    "converterReadinessDanglingMember": MessageLookupByLibrary.simpleMessage(
      "یک گروه به عضوی ناموجود ارجاع می‌دهد",
    ),
    "converterReadinessDanglingProvider": MessageLookupByLibrary.simpleMessage(
      "یک قانون به مجموعه قانونی ناموجود ارجاع می‌دهد",
    ),
    "converterReadinessDanglingTarget": MessageLookupByLibrary.simpleMessage(
      "یک قانون به گروهی ناموجود اشاره می‌کند",
    ),
    "converterReadinessDuplicate": MessageLookupByLibrary.simpleMessage(
      "نام گره‌ها تکراری است",
    ),
    "converterReadinessEmptyGroup": MessageLookupByLibrary.simpleMessage(
      "یک گروه خالی وجود دارد",
    ),
    "converterReadinessIssues": MessageLookupByLibrary.simpleMessage(
      "بررسی آمادگی مشکلاتی پیدا کرد:",
    ),
    "converterReadinessMissingMatch": MessageLookupByLibrary.simpleMessage(
      "قانون پشتیبان MATCH وجود ندارد",
    ),
    "converterReadinessNoProxies": MessageLookupByLibrary.simpleMessage(
      "گره قابل استفاده‌ای نیست",
    ),
    "converterReadinessOk": MessageLookupByLibrary.simpleMessage(
      "بررسی آمادگی: قبول — گره‌ها، گروه‌ها و ارجاع‌های قانون کامل‌اند.",
    ),
    "converterSourcesHint": MessageLookupByLibrary.simpleMessage(
      "پیوندهای اشتراک یا گره، هر کدام در یک خط یا جدا شده با | — چند منبع در یک پیکربندی ادغام می‌شوند",
    ),
    "converterSourcesLabel": MessageLookupByLibrary.simpleMessage(
      "پیوندهای اشتراک مبدأ",
    ),
    "converterTitle": MessageLookupByLibrary.simpleMessage("مبدل اشتراک"),
    "converterTrafficLabel": MessageLookupByLibrary.simpleMessage(
      "حجم کل ترافیک (اختیاری)",
    ),
    "converterUsageHint": MessageLookupByLibrary.simpleMessage(
      "فقط وقتی استفاده می‌شود که منبع خودش مصرف را گزارش نمی‌کند — مثلاً کل 1.5TB، مصرف‌شده 200GB، انقضا 2027-01-01.",
    ),
    "converterUsedLabel": MessageLookupByLibrary.simpleMessage(
      "ترافیک مصرف‌شده (اختیاری)",
    ),
    "copiedPackageName": MessageLookupByLibrary.simpleMessage(
      "نام پکیج کپی شد",
    ),
    "copiedToClipboard": MessageLookupByLibrary.simpleMessage(
      "در کلیپ‌بورد کپی شد",
    ),
    "copy": MessageLookupByLibrary.simpleMessage("کپی"),
    "copyEnvVar": MessageLookupByLibrary.simpleMessage("کپی متغیرهای محیطی"),
    "copyLink": MessageLookupByLibrary.simpleMessage("کپی لینک"),
    "copySuccess": MessageLookupByLibrary.simpleMessage("با موفقیت کپی شد"),
    "core": MessageLookupByLibrary.simpleMessage("هسته"),
    "coreAuthorizeFailed": MessageLookupByLibrary.simpleMessage(
      "مجوز هسته کامل نشد. پیام اصلی زیر را باز کنید تا دستور دستی را ببینید.",
    ),
    "coreCapabilityNotEffective": MessageLookupByLibrary.simpleMessage(
      "مجوز هسته اعمال نشد: هسته در حال اجرا CAP_NET_ADMIN ندارد و TUN ممکن است کار نکند",
    ),
    "coreConnected": MessageLookupByLibrary.simpleMessage("متصل شد"),
    "coreErrorUnknown": MessageLookupByLibrary.simpleMessage(
      "هسته خطایی را گزارش کرد که علت آن مشخص نشد. پیام اصلی زیر را باز کنید تا آن را ببینید یا کپی کنید.",
    ),
    "coreInfo": MessageLookupByLibrary.simpleMessage("اطلاعات هسته"),
    "coreLostRestarting": MessageLookupByLibrary.simpleMessage(
      "هسته پروکسی به‌طور غیرمنتظره متوقف شد و در حال راه‌اندازی مجدد خودکار است. تا پایان راه‌اندازی مجدد، ترافیک با پروکسی محافظت نمی‌شود.",
    ),
    "coreLostStopped": MessageLookupByLibrary.simpleMessage(
      "هسته پروکسی متوقف شده و راه‌اندازی مجدد خودکار اجرا نشد، بنابراین ترافیک با پروکسی محافظت نمی‌شود. هسته یا برنامه را به‌صورت دستی راه‌اندازی مجدد کنید.",
    ),
    "coreMasqueTunnelClosed": MessageLookupByLibrary.simpleMessage(
      "اتصال ناموفق بود: اتصال تونل MASQUE (WARP) بسته شد و داده ارسال نشد. لحظه‌ای دیگر دوباره تلاش کنید؛ اگر ادامه داشت، گره ورودی یا خروجی دیگری را امتحان کنید.",
    ),
    "coreMountNosuid": MessageLookupByLibrary.simpleMessage(
      "هسته روی سیستم فایلی با گزینه nosuid قرار دارد، بنابراین قابلیت‌های فایل و setuid اعمال نمی‌شوند",
    ),
    "coreNodeConnectCanceled": MessageLookupByLibrary.simpleMessage(
      "اتصال ناموفق بود: این تلاش برای اتصال لغو شد. بعداً دوباره تلاش کنید؛ اگر تکرار شد، گره ورودی یا خروجی دیگری را امتحان کنید.",
    ),
    "coreNodeConnectFailed": MessageLookupByLibrary.simpleMessage(
      "اتصال ناموفق بود: دسترسی به سرور ممکن نشد. شبکه را بررسی کنید یا گره دیگری را امتحان کنید.",
    ),
    "coreNodeConnectRefused": MessageLookupByLibrary.simpleMessage(
      "اتصال ناموفق بود: سرور اتصال را رد کرد. ممکن است گره دیگر کار نکند؛ گره دیگری را امتحان کنید.",
    ),
    "coreNodeConnectTimeout": MessageLookupByLibrary.simpleMessage(
      "اتصال ناموفق بود: اتصال به سرور به پایان مهلت رسید. ممکن است گره در دسترس نباشد؛ گره دیگری را امتحان کنید یا بعداً دوباره تلاش کنید.",
    ),
    "coreNodeConnectionClosed": MessageLookupByLibrary.simpleMessage(
      "اتصال ناموفق بود: اتصال به گره بسته شد و داده ارسال نشد. بعداً دوباره تلاش کنید؛ اگر تکرار شد، گره ورودی یا خروجی دیگری را امتحان کنید.",
    ),
    "coreNodeDnsFailed": MessageLookupByLibrary.simpleMessage(
      "اتصال ناموفق بود: حل DNS ناموفق بود. شبکه و تنظیمات DNS را بررسی کنید یا گره دیگری را امتحان کنید.",
    ),
    "coreNodeDnsTunTransition": MessageLookupByLibrary.simpleMessage(
      "اتصال ناموفق بود: تونل در حال جابه‌جایی است و حل DNS کامل نشد. پس از پایان جابه‌جایی دوباره تلاش کنید؛ اگر تکرار شد گره و شبکه را بررسی کنید.",
    ),
    "coreNodeTlsFailed": MessageLookupByLibrary.simpleMessage(
      "اتصال ناموفق بود: اتصال امن (TLS) به سرور برقرار نشد. ممکن است پیکربندی گره نادرست باشد؛ آن را بررسی کنید یا گره دیگری را امتحان کنید.",
    ),
    "coreSocketError": MessageLookupByLibrary.simpleMessage(
      "اتصال محلی به هسته با مشکل روبه‌رو شد. پیام اصلی زیر را باز کنید تا آن را ببینید یا کپی کنید؛ اگر تکرار شد برنامه را دوباره راه‌اندازی کنید.",
    ),
    "coreStatus": MessageLookupByLibrary.simpleMessage("وضعیت هسته"),
    "coreSuspended": MessageLookupByLibrary.simpleMessage("معلق شد"),
    "coreWireGuardHandshakeFailed": MessageLookupByLibrary.simpleMessage(
      "اتصال ناموفق بود: دست‌دهی WireGuard در خروجی کامل نشد. بعداً دوباره تلاش کنید یا گره ورودی/خروجی را عوض کنید.",
    ),
    "coreWireGuardServerDnsFailed": MessageLookupByLibrary.simpleMessage(
      "اتصال ناموفق بود: نشانی سرور WireGuard در خروجی تفکیک نشد. پیکربندی خروجی را بررسی کنید یا بعداً دوباره تلاش کنید.",
    ),
    "coreXhttpTransportRejected": MessageLookupByLibrary.simpleMessage(
      "اتصال ناموفق بود: انتقال گره ورودی توسط سرورش رد شد (درخواست xhttp پذیرفته نشد). گره ورودی دیگری را امتحان کنید یا تنظیمات انتقال این گره را بررسی کنید.",
    ),
    "country": MessageLookupByLibrary.simpleMessage("منطقه"),
    "countryOrRegion": MessageLookupByLibrary.simpleMessage("کشور / منطقه"),
    "crashTest": MessageLookupByLibrary.simpleMessage("تست خرابی"),
    "create": MessageLookupByLibrary.simpleMessage("ایجاد"),
    "creationTime": MessageLookupByLibrary.simpleMessage("زمان ایجاد"),
    "cubeGrid": MessageLookupByLibrary.simpleMessage("شبکه مکعب‌ها"),
    "currentNode": MessageLookupByLibrary.simpleMessage("گره فعلی"),
    "currentNodeAvailable": MessageLookupByLibrary.simpleMessage(
      "گره فعلی در دسترس است",
    ),
    "currentNodeUnavailable": MessageLookupByLibrary.simpleMessage(
      "گره فعلی در دسترس نیست",
    ),
    "currentNodeUnknown": MessageLookupByLibrary.simpleMessage(
      "وضعیت گره نامشخص است",
    ),
    "currentRulesAutonomous": MessageLookupByLibrary.simpleMessage(
      "قوانین فعلی: مسیریابی خودمختار",
    ),
    "currentRulesManaged": MessageLookupByLibrary.simpleMessage(
      "قوانین فعلی: حالت مدیریت‌شده",
    ),
    "currentSelection": MessageLookupByLibrary.simpleMessage("انتخاب فعلی"),
    "currentTheme": MessageLookupByLibrary.simpleMessage("تم کنونی"),
    "custom": MessageLookupByLibrary.simpleMessage("سفارشی"),
    "customDashboardTitle": MessageLookupByLibrary.simpleMessage(
      "عنوان سفارشی",
    ),
    "customRuleSetUrl": MessageLookupByLibrary.simpleMessage(
      "نشانی مجموعه قوانین سفارشی",
    ),
    "customScriptOptions": MessageLookupByLibrary.simpleMessage(
      "قوانین سفارشی",
    ),
    "customUrl": MessageLookupByLibrary.simpleMessage("آدرس URL سفارشی"),
    "cut": MessageLookupByLibrary.simpleMessage("برش"),
    "daemonGuideNotes": MessageLookupByLibrary.simpleMessage(
      "نگهبان فقط زنجیره‌ها، قوانین و برنامه‌های خود این برنامه را لمس می‌کند؛ هرگز وضعیت دیوار آتش برنامه‌های دیگر را ویرایش نمی‌کند. همراه پروکسی متوقف می‌شود.",
    ),
    "daemonGuidePrereq": MessageLookupByLibrary.simpleMessage(
      "فقط یک حالت روت در حال اجرا لازم است: نگهبان بخشی از هر حالت روت است و در حالت VPN کاری نمی‌کند. نصب اضافه‌ای لازم نیست.",
    ),
    "daemonGuideScenes": MessageLookupByLibrary.simpleMessage(
      "هر وقت از اشتراک اینترنت استفاده می‌کنید یا شبکه را زیاد عوض می‌کنید، آن را روشن بگذارید: رابط‌های هات‌اسپات پیداوپنهان می‌شوند و بدون نگهبان، قوانین دریافت بی‌سروصدا رابط تازه را از دست می‌دهند.",
    ),
    "daemonGuideSteps": MessageLookupByLibrary.simpleMessage(
      "1. به‌طور پیش‌فرض روشن است (تنظیمات: نگهبان قوانین).\n2. تا وقتی یک حالت روت در حال اجراست، نشانی‌های محلی و رابط‌های اشتراک اینترنت را زیر نظر می‌گیرد و هنگام تغییر، قوانین آن حالت را دوباره اعمال می‌کند.\n3. فقط برای اشکال‌زدایی آن را خاموش کنید؛ حالت به کارش ادامه می‌دهد، اما تازه‌سازی قوانین هنگام تغییر شبکه متوقف می‌شود.",
    ),
    "daemonGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "قوانین پس از تغییر شبکه کهنه به نظر می‌رسند: بررسی کنید نگهبان روشن باشد، سپس پروکسی را یک بار متوقف و روشن کنید.\nباقی‌مانده پس از خرابی: نگهبان هنگام شروع بعدی پاک‌سازی آن حالت را اجرا می‌کند؛ اگر هنوز چیزی مانده بود، توقف پروکسی از داشبورد همان پاک‌سازی را اجرا می‌کند.",
    ),
    "dancingSquare": MessageLookupByLibrary.simpleMessage("مربع رقصان"),
    "dark": MessageLookupByLibrary.simpleMessage("تاریک"),
    "darkIcon": MessageLookupByLibrary.simpleMessage("آیکون تاریک"),
    "darkIconDesc": MessageLookupByLibrary.simpleMessage(
      "تغییر آیکون برنامه به تم تاریک",
    ),
    "dashboard": MessageLookupByLibrary.simpleMessage("داشبورد"),
    "dashboardAverage": m24,
    "dashboardTotal": MessageLookupByLibrary.simpleMessage("مجموع"),
    "dataAutoUpdate": MessageLookupByLibrary.simpleMessage(
      "به‌روزرسانی خودکار داده‌ها",
    ),
    "dataAutoUpdateDesc": MessageLookupByLibrary.simpleMessage(
      "به‌روزرسانی روزانه داده‌های جغرافیایی و اسکریپت داخلی",
    ),
    "davCredentialsNotRestored": MessageLookupByLibrary.simpleMessage(
      "نام کاربری و رمز عبور WebDAV در این نسخه پشتیبان قابل رمزگشایی نبود (ممکن است نسخه پشتیبان از دستگاه یا نصب دیگری باشد). خالی گذاشته شد؛ آن‌ها را در تنظیمات پشتیبان‌گیری دوباره وارد کنید.",
    ),
    "davHttpWarning": MessageLookupByLibrary.simpleMessage(
      "این نشانی WebDAV از HTTP رمزگذاری‌نشده استفاده می‌کند: نام کاربری، گذرواژه و داده‌های پشتیبان شما به‌صورت متن ساده منتقل می‌شوند و دیگران در مسیر شبکه می‌توانند آن‌ها را بخوانند. به‌جای آن از نشانی HTTPS استفاده کنید یا فقط در شبکه‌ای که کاملاً به آن اعتماد دارید ادامه دهید.",
    ),
    "davUseHttpAnyway": MessageLookupByLibrary.simpleMessage("استفاده از HTTP"),
    "days": m25,
    "defaultGateway": MessageLookupByLibrary.simpleMessage("گیت‌وی"),
    "defaultNameserver": MessageLookupByLibrary.simpleMessage(
      "سرور نام پیش‌فرض",
    ),
    "defaultNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "تحلیل سرورهای DNS",
    ),
    "defaultSort": MessageLookupByLibrary.simpleMessage("مرتب‌سازی پیش‌فرض"),
    "defaultText": MessageLookupByLibrary.simpleMessage("پیش‌فرض"),
    "delay": MessageLookupByLibrary.simpleMessage("تاخیر"),
    "delayAnimation": MessageLookupByLibrary.simpleMessage("انیمیشن تست"),
    "delayAnimationDesc": MessageLookupByLibrary.simpleMessage(
      "سفارشی‌سازی انیمیشن حین تست تاخیر",
    ),
    "delayHistoryEmpty": MessageLookupByLibrary.simpleMessage(
      "هنوز رکوردی نیست. یک تست تأخیر بگیرید تا نتایج اینجا بیایند.",
    ),
    "delayHistoryOff": MessageLookupByLibrary.simpleMessage("ثبت خاموش است"),
    "delayHistoryOffDesc": MessageLookupByLibrary.simpleMessage(
      "روشنش کنید تا از این به بعد نتیجهٔ هر تست تأخیر فقط روی همین دستگاه و برای ۷ روز نگه داشته شود تا گره‌های سریع و پایدار را ببینید. هیچ داده‌ای از دستگاه خارج نمی‌شود.",
    ),
    "delayHistoryUsage": m26,
    "delaySort": MessageLookupByLibrary.simpleMessage(
      "مرتب‌سازی بر اساس تاخیر",
    ),
    "delete": MessageLookupByLibrary.simpleMessage("حذف"),
    "deleteMemberTip": m27,
    "deleteMultipTip": m28,
    "deleteTip": m29,
    "deleteTunnel": MessageLookupByLibrary.simpleMessage("حذف هدایت"),
    "desc": MessageLookupByLibrary.simpleMessage(
      "Angela Mihomo یک کلاینت پروکسی چندسکویی بر پایهٔ هستهٔ Mihomo است که بر پروکسی زنجیره‌ای، جلوگیری از نشت در سطح سیستم و تجربهٔ آماده‌به‌کار تمرکز دارد و تحت مجوز GPL-3.0 به‌صورت مستقل توسعه و منتشر می‌شود.",
    ),
    "destination": MessageLookupByLibrary.simpleMessage("آدرس مقصد"),
    "destinationGeoIP": MessageLookupByLibrary.simpleMessage(
      "موقعیت جغرافیایی مقصد",
    ),
    "destinationIPASN": MessageLookupByLibrary.simpleMessage("شناسه ASN مقصد"),
    "details": MessageLookupByLibrary.simpleMessage("جزئیات"),
    "detectionTip": MessageLookupByLibrary.simpleMessage(
      "استفاده از API جانبی (صرفاً جهت اطلاع)",
    ),
    "developerMode": MessageLookupByLibrary.simpleMessage("حالت توسعه‌دهنده"),
    "developerModeDesc": MessageLookupByLibrary.simpleMessage(
      "گزینه‌های گزارش و اشکال‌زدایی را نشان می‌دهد؛ معمولاً لازم نیست",
    ),
    "developerModeEnableTip": MessageLookupByLibrary.simpleMessage(
      "حالت توسعه‌دهنده فعال شد.",
    ),
    "diagnosisAdviceFailed": MessageLookupByLibrary.simpleMessage(
      "رکورد نشان می‌دهد گسست در مرحلهٔ مشخص‌شده است. خط شاهد، متن خود رکورد است. نخست آن مرحله را درست کنید یا پایین با پیش‌نمایش قاعده‌ای بیفزایید.",
    ),
    "diagnosisAdviceUnknown": MessageLookupByLibrary.simpleMessage(
      "هیچ مرحله‌ای در این رکورد شاهد شکست ندارد، پس حدسی زده نمی‌شود. اگر برنامه هنوز ناکام است، دوباره اجراش کنید و تازه‌ترین اتصال را ببینید.",
    ),
    "dialerIp4pConvert": MessageLookupByLibrary.simpleMessage(
      "فعالسازی تبدیل IP4P",
    ),
    "dialerIp4pConvertDesc": MessageLookupByLibrary.simpleMessage(
      "تبدیل نشانی IP4P به IPv6 معمولی",
    ),
    "direct": MessageLookupByLibrary.simpleMessage("مستقیم"),
    "directNameserver": MessageLookupByLibrary.simpleMessage("DNS مستقیم"),
    "directNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "تحلیل دامنه‌های اتصال مستقیم",
    ),
    "directNameserverFollowPolicy": MessageLookupByLibrary.simpleMessage(
      "DNS مستقیم از سیاست پیروی کند",
    ),
    "directNameserverFollowPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "DNS مستقیم هم تابع قواعد مسیریابی",
    ),
    "disableQuic": MessageLookupByLibrary.simpleMessage("غیرفعال‌سازی QUIC"),
    "disableQuicDesc": MessageLookupByLibrary.simpleMessage(
      "غیرفعال‌سازی QUIC برای کاهش مشکلات شبکه",
    ),
    "disableQuicManagedDesc": MessageLookupByLibrary.simpleMessage(
      "با فعال بودن اسکریپت، غیرفعال‌سازی QUIC اعمال نمی‌شود",
    ),
    "disabled": MessageLookupByLibrary.simpleMessage("غیرفعال"),
    "disclaimer": MessageLookupByLibrary.simpleMessage("سلب مسئولیت"),
    "disclaimerDesc": MessageLookupByLibrary.simpleMessage(
      "این نرم‌افزار رایگان و متن‌باز است و صرفاً برای استفاده شخصی و آموزشی ارائه شده است.",
    ),
    "discoverNewVersion": MessageLookupByLibrary.simpleMessage(
      "نسخه جدیدی پیدا شد",
    ),
    "discovery": MessageLookupByLibrary.simpleMessage("نسخه جدید یافت شد"),
    "discussionGroup": MessageLookupByLibrary.simpleMessage("گروه گفتگو"),
    "dnsCacheClearFailed": MessageLookupByLibrary.simpleMessage(
      "حافظه نهان DNS پاک نشد؛ هسته آماده نیست یا درخواست را رد کرد",
    ),
    "dnsCacheCleared": MessageLookupByLibrary.simpleMessage(
      "کش FakeIP و DNS پاک شد",
    ),
    "dnsDesc": MessageLookupByLibrary.simpleMessage("تنظیمات مربوط به DNS"),
    "dnsHijack": MessageLookupByLibrary.simpleMessage("ربودن DNS"),
    "dnsHijackDesc": MessageLookupByLibrary.simpleMessage(
      "در دست گرفتن DNS سیستم و ارسال آن به هسته",
    ),
    "dnsIpv6Desc": MessageLookupByLibrary.simpleMessage(
      "اجازهٔ نشانی IPv6 در پاسخ DNS",
    ),
    "dnsMode": MessageLookupByLibrary.simpleMessage("حالت DNS"),
    "dnsModeFakeIpDesc": MessageLookupByLibrary.simpleMessage(
      "IP جعلی بدهید و قوانین را با نام دامنه تطبیق دهید. این پیش‌فرض است.",
    ),
    "dnsModeHostsDesc": MessageLookupByLibrary.simpleMessage(
      "نام‌ها را از پیکربندی hosts حل کنید.",
    ),
    "dnsModeNormalDesc": MessageLookupByLibrary.simpleMessage(
      "با IP واقعی پاسخ دهید و قوانین را با IP تطبیق دهید.",
    ),
    "dnsModeRedirHostDesc": MessageLookupByLibrary.simpleMessage(
      "قوانین را مانند fake-ip با نام دامنه تطبیق دهید، اما با IP واقعی پاسخ دهید.",
    ),
    "dnsQuery": MessageLookupByLibrary.simpleMessage("جستجوی DNS"),
    "dnsQueryCompare": MessageLookupByLibrary.simpleMessage("مقایسه"),
    "dnsQueryCompareDesc": MessageLookupByLibrary.simpleMessage(
      "تفکیک هم‌زمان با قوانین، DNS سیستم و سرور منتخب برای یافتن آلودگی یا تفاوت مسیریابی",
    ),
    "dnsQueryDesc": MessageLookupByLibrary.simpleMessage(
      "نشان می‌دهد دامنه واقعاً به چه IPای می‌رسد و می‌توانید DNSها را مقایسه کنید تا آلودگی را ببینید",
    ),
    "dnsQueryDescShort": MessageLookupByLibrary.simpleMessage("حل دامنه و DNS"),
    "dnsQueryFakeIpOff": m30,
    "dnsQueryFakeIpOn": m31,
    "dnsQueryFilterBlackHit": MessageLookupByLibrary.simpleMessage(
      "در لیست سیاه",
    ),
    "dnsQueryFilterBlackMiss": MessageLookupByLibrary.simpleMessage(
      "خارج از لیست سیاه",
    ),
    "dnsQueryFilterRuleFake": MessageLookupByLibrary.simpleMessage(
      "قانون: fake-ip",
    ),
    "dnsQueryFilterRuleReal": MessageLookupByLibrary.simpleMessage(
      "قانون: real-ip",
    ),
    "dnsQueryFilterWhiteHit": MessageLookupByLibrary.simpleMessage(
      "در لیست سفید",
    ),
    "dnsQueryFilterWhiteMiss": MessageLookupByLibrary.simpleMessage(
      "خارج از لیست سفید",
    ),
    "dnsQueryHint": MessageLookupByLibrary.simpleMessage("دامنه"),
    "dnsQueryHostsHit": m32,
    "dnsQueryNoRecords": MessageLookupByLibrary.simpleMessage(
      "رکوردی وجود ندارد",
    ),
    "dnsQueryNormalMode": MessageLookupByLibrary.simpleMessage(
      "Normal: IP واقعی برگردانده می‌شود، تطبیق قوانین با IP",
    ),
    "dnsQueryRedirHost": MessageLookupByLibrary.simpleMessage(
      "Redir-Host: IP واقعی برگردانده می‌شود، دامنه هنگام اتصال بازیابی می‌شود",
    ),
    "dnsQueryServer": MessageLookupByLibrary.simpleMessage("سرور DNS"),
    "dnsQueryServerHint": MessageLookupByLibrary.simpleMessage(
      "مثلاً 1.1.1.1، https://cloudflare-dns.com/dns-query",
    ),
    "dnsQueryServerInvalid": MessageLookupByLibrary.simpleMessage(
      "قالب سرور DNS نامعتبر است",
    ),
    "dnsQueryStopped": MessageLookupByLibrary.simpleMessage(
      "پروکسی اجرا نیست؛ «پیروی از قوانین» در دسترس نیست",
    ),
    "dnsQuerySystem": MessageLookupByLibrary.simpleMessage("DNS سیستم"),
    "dnsQueryViaDirect": MessageLookupByLibrary.simpleMessage(
      "خروجی نهایی DIRECT، هسته به‌صورت محلی تفکیک و مستقیم وصل می‌شود",
    ),
    "dnsQueryViaDirectHosts": MessageLookupByLibrary.simpleMessage(
      "خروجی نهایی DIRECT، اتصال مستقیم به آدرس Hosts",
    ),
    "dnsQueryViaProxy": m33,
    "dnsQueryViaProxyHosts": m34,
    "dnsQueryViaReject": MessageLookupByLibrary.simpleMessage(
      "رد شده توسط قوانین",
    ),
    "dnsResolution": MessageLookupByLibrary.simpleMessage("تفکیک DNS"),
    "doYouWantToPass": MessageLookupByLibrary.simpleMessage(
      "آیا می‌خواهید مجوز دهید برای:",
    ),
    "domain": MessageLookupByLibrary.simpleMessage("دامنه"),
    "doubleBounce": MessageLookupByLibrary.simpleMessage("جهش دوگانه"),
    "download": MessageLookupByLibrary.simpleMessage("سرعت دانلود"),
    "downloadSpeed": MessageLookupByLibrary.simpleMessage("سرعت دانلود"),
    "dozeSuspend": MessageLookupByLibrary.simpleMessage("پشتیبانی از Doze"),
    "dozeSuspendDesc": MessageLookupByLibrary.simpleMessage(
      "همگام‌سازی با حالت خواب سیستم (Doze)",
    ),
    "dualRing": MessageLookupByLibrary.simpleMessage("حلقه دوتایی"),
    "dualSwitchGuideBody": MessageLookupByLibrary.simpleMessage(
      "روی دسکتاپ، روشن بودن هر دو با هم حالت پیش‌فرض معمول است؛ تقسیم کار است، نه تکرار.\n\nبرنامه‌هایی که پروکسی سیستم را رعایت می‌کنند مستقیم به پورت ترکیبی این دستگاه وصل می‌شوند و هسته نام کامل دامنه را می‌گیرد. برنامه‌هایی که پروکسی را نادیده می‌گیرند (بازی‌ها، UDP، پشته شبکه خودشان) را TUN در لایه IP می‌گیرد. ترافیک حلقه‌ای برگشتی به پورت محلی وارد TUN نمی‌شود، پس چیزی دور نمی‌زند و دو بار پردازش نمی‌شود.\n\nفقط پروکسی سیستم: برنامه‌های نادیده‌گیرنده پروکسی هسته را دور می‌زنند و مستقیم می‌روند — یعنی نشت. فقط TUN: کار می‌کند، اما مسیر رسیدن مستقیم دامنه را از دست می‌دهد؛ دامنه‌ها فقط از نگاشت fake-ip یا اسنیفینگ بازیابی می‌شوند و دقت قواعد یک پله کمتر می‌شود.\n\nاندروید متفاوت است: پروکسی سیستم فقط از راه سرویس VPN ‏(VpnService) به برنامه‌ها داده می‌شود. وقتی فقط پروکسی سیستم روشن و VPN خاموش است، یک سرویس VPN بدون مسیر فقط برای اعلام پروکسی ساخته می‌شود و هیچ ترافیکی را نمی‌گیرد (نشان VPN همچنان دیده می‌شود)؛ برنامه‌های سازگار با پروکسی از هسته می‌روند و بقیه مستقیم نشت می‌کنند، درست مثل حالت فقط پروکسی سیستم در دسکتاپ. در اندروید پایین‌تر از ۱۰ پشتیبانی نمی‌شود.",
    ),
    "dualSwitchGuideTitle": MessageLookupByLibrary.simpleMessage(
      "TUN و پروکسی سیستم: چرا هر دو روشن‌اند",
    ),
    "dynamicColor": MessageLookupByLibrary.simpleMessage("رنگ پویا"),
    "edit": MessageLookupByLibrary.simpleMessage("ویرایش"),
    "editRoute": MessageLookupByLibrary.simpleMessage("ویرایش مسیر"),
    "editTunnel": MessageLookupByLibrary.simpleMessage("ویرایش هدایت"),
    "editUser": MessageLookupByLibrary.simpleMessage("ویرایش کاربر"),
    "emptyTip": m35,
    "enableOverride": MessageLookupByLibrary.simpleMessage("فعالسازی اورراید"),
    "enableOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "اعمال بازنویسی پیش از اجرا",
    ),
    "enableRecording": MessageLookupByLibrary.simpleMessage("روشن کردن ثبت"),
    "enableTraySpeed": MessageLookupByLibrary.simpleMessage("نمایش سرعت شبکه"),
    "enableTraySpeedDesc": MessageLookupByLibrary.simpleMessage(
      "نمایش سرعت در نوار منو",
    ),
    "enabled": MessageLookupByLibrary.simpleMessage("فعال"),
    "endpointIndependentNat": MessageLookupByLibrary.simpleMessage(
      "ارتقای NAT",
    ),
    "endpointIndependentNatConfirmDesc": MessageLookupByLibrary.simpleMessage(
      "فعالسازی Endpoint-Independent NAT ممکن است کارایی را اندکی کاهش دهد. تنها در صورت نیاز استفاده کنید",
    ),
    "endpointIndependentNatDesc": MessageLookupByLibrary.simpleMessage(
      "بهینه‌سازی تجربه برنامه‌های UDP و P2P",
    ),
    "enhanceCatBackground": MessageLookupByLibrary.simpleMessage(
      "پس‌زمینه و نگهداری",
    ),
    "enhanceCatConnection": MessageLookupByLibrary.simpleMessage(
      "اتصال و ترافیک",
    ),
    "enhanceCatEngine": MessageLookupByLibrary.simpleMessage("موتور و عملکرد"),
    "enhanceCatSystem": MessageLookupByLibrary.simpleMessage(
      "سیستم و اعلان‌ها",
    ),
    "entries": MessageLookupByLibrary.simpleMessage("مورد"),
    "exclude": MessageLookupByLibrary.simpleMessage("پنهان‌سازی از پس‌زمینه"),
    "excludeChina": MessageLookupByLibrary.simpleMessage("استثنای چین"),
    "excludeChinaDesc": MessageLookupByLibrary.simpleMessage(
      "مجاز ساختن QUIC چین به جای مسدودی کامل",
    ),
    "excludeDesc": MessageLookupByLibrary.simpleMessage(
      "پنهان کردن برنامه از لیست برنامه‌های اخیر",
    ),
    "existsTip": m36,
    "exit": MessageLookupByLibrary.simpleMessage("خروج"),
    "exitHealthConsistency": MessageLookupByLibrary.simpleMessage(
      "سازگاری خروجی",
    ),
    "exitHealthConsistent": MessageLookupByLibrary.simpleMessage("سازگار"),
    "exitHealthDesc": MessageLookupByLibrary.simpleMessage(
      "برای دیدن خروجی فقط به نقاط پایانی trace در Cloudflare و ip.sb متصل می‌شود و ASN و کشور با پایگاه‌های داده محلی روی همین دستگاه سنجیده می‌شوند. اطلاعات خروجی هرگز به سایت بررسی شخص ثالث فرستاده نمی‌شود. فقط با ضربه شما اجرا می‌شود.",
    ),
    "exitHealthFailed": MessageLookupByLibrary.simpleMessage(
      "بررسی ناموفق بود: هیچ کاوشگری پاسخ نداد. اتصال را بررسی و دوباره تلاش کنید.",
    ),
    "exitHealthInconsistent": MessageLookupByLibrary.simpleMessage(
      "ناسازگار (دو منبع کشورهای متفاوتی می‌بینند)",
    ),
    "exitHealthIpv4Exit": MessageLookupByLibrary.simpleMessage("خروجی IPv4"),
    "exitHealthIpv6Exit": MessageLookupByLibrary.simpleMessage("خروجی IPv6"),
    "exitHealthIpv6Leak": MessageLookupByLibrary.simpleMessage("نشت IPv6"),
    "exitHealthLeakConfirmed": MessageLookupByLibrary.simpleMessage(
      "نشت دارد (خروجی IPv6 در ASN و کشور دیگر)",
    ),
    "exitHealthNoAnswer": MessageLookupByLibrary.simpleMessage("پاسخی نیست"),
    "exitHealthNoIpv4": MessageLookupByLibrary.simpleMessage(
      "خروجی IPv4 برای مقایسه وجود ندارد",
    ),
    "exitHealthNoIpv6": MessageLookupByLibrary.simpleMessage(
      "خروجی IPv6 وجود ندارد",
    ),
    "exitHealthNoLeak": MessageLookupByLibrary.simpleMessage(
      "نشتی نیست (همان ASN خروجی IPv4)",
    ),
    "exitHealthRun": MessageLookupByLibrary.simpleMessage("شروع بررسی"),
    "exitHealthSourceCloudflare": MessageLookupByLibrary.simpleMessage(
      "دیده‌شده توسط Cloudflare",
    ),
    "exitHealthSourceIpSb": MessageLookupByLibrary.simpleMessage(
      "دیده‌شده توسط ip.sb",
    ),
    "exitHealthSuspicious": MessageLookupByLibrary.simpleMessage(
      "مشکوک (ASN متفاوت، کشور یکسان)",
    ),
    "exitHealthTitle": MessageLookupByLibrary.simpleMessage(
      "بررسی سلامت خروجی",
    ),
    "exitHealthUnknown": MessageLookupByLibrary.simpleMessage(
      "قابل قضاوت نیست (ASN یا کشور موجود نیست)",
    ),
    "expand": MessageLookupByLibrary.simpleMessage("استاندارد"),
    "experimental": MessageLookupByLibrary.simpleMessage("ویژگی‌های آزمایشی"),
    "experimentalDesc": MessageLookupByLibrary.simpleMessage(
      "تنظیمات آزمایشی با احتیاط استفاده شود",
    ),
    "expirationTime": MessageLookupByLibrary.simpleMessage("تاریخ انقضا"),
    "expired": MessageLookupByLibrary.simpleMessage("منقضی شده"),
    "export": MessageLookupByLibrary.simpleMessage("خروجی"),
    "exportFile": MessageLookupByLibrary.simpleMessage("خروجی فایل"),
    "exportLogs": MessageLookupByLibrary.simpleMessage(
      "خروجی گرفتن از گزارش‌ها",
    ),
    "exportSuccess": MessageLookupByLibrary.simpleMessage(
      "خروجی با موفقیت گرفته شد",
    ),
    "expressiveScheme": MessageLookupByLibrary.simpleMessage("حس‌آمیز"),
    "externalController": MessageLookupByLibrary.simpleMessage("کنترل خارجی"),
    "externalControllerDesc": MessageLookupByLibrary.simpleMessage(
      "به‌طور پیش‌فرض خاموش است. هنگام روشن بودن فقط روی 127.0.0.1 گوش می‌دهد و به کلید زیر نیاز دارد؛ دستگاه‌های دیگر نمی‌توانند متصل شوند.",
    ),
    "externalLink": MessageLookupByLibrary.simpleMessage("لینک خارجی"),
    "externalResources": MessageLookupByLibrary.simpleMessage("منابع خارجی"),
    "fadingCircle": MessageLookupByLibrary.simpleMessage("حلقه محوشونده"),
    "fadingCube": MessageLookupByLibrary.simpleMessage("مکعب محوشونده"),
    "fadingFour": MessageLookupByLibrary.simpleMessage("چهار دایره محوشونده"),
    "fadingGrid": MessageLookupByLibrary.simpleMessage("شبکه محوشونده"),
    "fakeIpDisableMapping": MessageLookupByLibrary.simpleMessage(
      "غیرفعال‌کردن نگاشت FakeIP",
    ),
    "fakeIpDisableMappingDesc": MessageLookupByLibrary.simpleMessage(
      "ثبت نگاشت FakeIP و دامنه متوقف شود",
    ),
    "fakeIpFilterBlacklistDesc": MessageLookupByLibrary.simpleMessage(
      "دامنه‌های فهرست‌شده IP واقعی می‌گیرند؛ همه بقیه IP جعلی می‌گیرند.",
    ),
    "fakeIpFilterMode": MessageLookupByLibrary.simpleMessage(
      "حالت فیلتر FakeIP",
    ),
    "fakeIpFilterModeDesc": MessageLookupByLibrary.simpleMessage(
      "تعیین حالت فیلتر FakeIP",
    ),
    "fakeIpFilterRuleDesc": MessageLookupByLibrary.simpleMessage(
      "از فهرست پالایه به‌عنوان قانون استفاده کنید تا دامنه‌به‌دامنه تصمیم گرفته شود.",
    ),
    "fakeIpFilterWhitelistDesc": MessageLookupByLibrary.simpleMessage(
      "فقط دامنه‌های فهرست‌شده IP جعلی می‌گیرند؛ همه بقیه IP واقعی می‌گیرند.",
    ),
    "fakeipFilter": MessageLookupByLibrary.simpleMessage("لیست فیلتر FakeIP"),
    "fakeipFilterDesc": MessageLookupByLibrary.simpleMessage(
      "دامنه‌های فهرست بدون FakeIP",
    ),
    "fakeipRange": MessageLookupByLibrary.simpleMessage("محدوده FakeIP"),
    "fakeipRangeV6": MessageLookupByLibrary.simpleMessage("محدوده FakeIPv6"),
    "fakeipTtl": MessageLookupByLibrary.simpleMessage("زمان اعتبار FakeIP"),
    "fallback": MessageLookupByLibrary.simpleMessage("فالبک DNS"),
    "fallbackConcurrent": MessageLookupByLibrary.simpleMessage(
      "استعلام همزمان فالبک",
    ),
    "fallbackConcurrentDesc": MessageLookupByLibrary.simpleMessage(
      "استعلام همزمان از DNS اصلی و فالبک",
    ),
    "fallbackDesc": MessageLookupByLibrary.simpleMessage(
      "استفاده برای دامنه‌های خارجی",
    ),
    "fallbackDomainDesc": MessageLookupByLibrary.simpleMessage(
      "دامنه‌های این فهرست همیشه با DNS پشتیبان تبدیل می‌شوند",
    ),
    "fallbackFilter": MessageLookupByLibrary.simpleMessage("فیلتر فالبک"),
    "fallbackIpcidrDesc": MessageLookupByLibrary.simpleMessage(
      "این بازه‌ها آلوده‌اند؛ DNS پشتیبان",
    ),
    "fast": MessageLookupByLibrary.simpleMessage("سریع"),
    "fcmAndroidTip": MessageLookupByLibrary.simpleMessage(
      " به دلیل محدودیت‌های مجوز سیستم، در Android ممکن است برای نتایج دقیق‌تر لازم باشد گزینه \'میانبر زدن VPN\' را در تنظیمات شبکه غیرفعال کنید",
    ),
    "fcmOptimization": MessageLookupByLibrary.simpleMessage("بهینه‌سازی FCM"),
    "fcmOptimizationDesc": MessageLookupByLibrary.simpleMessage(
      "افزایش پایداری اتصال مستقیم FCM",
    ),
    "fcmTip": MessageLookupByLibrary.simpleMessage(
      "Firebase Cloud Messaging (FCM) یک راهکار پیام‌رسانی چندسکویی است و پشتیبانی از اتصال آن به دستگاه و شبکه بستگی دارد؛ نتایج نمایش‌داده‌شده صرفاً جنبه مرجع دارند.",
    ),
    "fidelityScheme": MessageLookupByLibrary.simpleMessage("فیدلیتی"),
    "file": MessageLookupByLibrary.simpleMessage("فایل"),
    "fileDesc": MessageLookupByLibrary.simpleMessage(
      "آپلود فایل پروفایل از حافظه",
    ),
    "fileIsUpdate": MessageLookupByLibrary.simpleMessage(
      "فایل تغییر یافته است. آیا ذخیره شود؟",
    ),
    "filterSystemApp": MessageLookupByLibrary.simpleMessage(
      "فیلتر برنامه‌های سیستم",
    ),
    "findProcessAlwaysDesc": MessageLookupByLibrary.simpleMessage(
      "برای هر اتصال، فرایند مالک را جست‌وجو کنید؛ قوانین فرایند بهترین تطبیق را دارند، با هزینه‌ای اندکی بیشتر.",
    ),
    "findProcessMode": MessageLookupByLibrary.simpleMessage("جستجوی پردازش"),
    "findProcessModeDesc": MessageLookupByLibrary.simpleMessage(
      "امکان جستجو و تطبیق پردازش‌ها",
    ),
    "findProcessOffDesc": MessageLookupByLibrary.simpleMessage(
      "هرگز فرایندها را جست‌وجو نکنید؛ قوانین نام فرایند هرگز تطبیق نمی‌خورند، با کمترین هزینه.",
    ),
    "findProcessStrictDesc": MessageLookupByLibrary.simpleMessage(
      "فقط وقتی قانونی به نام فرایند نیاز دارد، فرایند را جست‌وجو کنید. این پیش‌فرض است.",
    ),
    "flagged": MessageLookupByLibrary.simpleMessage("نشانه‌گذاری‌شده"),
    "flushDnsOnNetworkChange": MessageLookupByLibrary.simpleMessage(
      "پاک‌سازی کش DNS",
    ),
    "flushDnsOnNetworkChangeDesc": MessageLookupByLibrary.simpleMessage(
      "پاک‌سازی کش DNS هنگام تغییر شبکه",
    ),
    "foldingCube": MessageLookupByLibrary.simpleMessage("مکعب تاشو"),
    "fontFamily": MessageLookupByLibrary.simpleMessage("فونت"),
    "forceDnsMapping": MessageLookupByLibrary.simpleMessage("نگاشت اجباری DNS"),
    "forceDnsMappingDesc": MessageLookupByLibrary.simpleMessage(
      "نگاشت دامنه به اتصال با نتیجهٔ DNS",
    ),
    "forceDomain": MessageLookupByLibrary.simpleMessage("دامنه‌های اجباری"),
    "forceDomainDesc": MessageLookupByLibrary.simpleMessage(
      "بازرسی همیشگی دامنه‌های فهرست",
    ),
    "forceGCDesc": MessageLookupByLibrary.simpleMessage(
      "آیا آزادسازی اجباری حافظه هسته انجام شود؟ (ازمایشی)",
    ),
    "forceGCTitle": MessageLookupByLibrary.simpleMessage(
      "پاکسازی اجباری حافظه",
    ),
    "formatError": MessageLookupByLibrary.simpleMessage(
      "قالب درست نیست. فیلد را با راهنمای آن مقایسه و اصلاح کنید و دوباره تلاش کنید.",
    ),
    "fourColumns": MessageLookupByLibrary.simpleMessage("۴ ستون"),
    "frontMissing": m37,
    "frontProxy": MessageLookupByLibrary.simpleMessage("پراکسی پیشین"),
    "frontUdpUnsupported": MessageLookupByLibrary.simpleMessage(
      "گره پیشین فعلی از UDP پشتیبانی نمی‌کند، لطفاً پیکربندی را بررسی کنید",
    ),
    "fruitSaladScheme": MessageLookupByLibrary.simpleMessage("سالاد میوه"),
    "fullRestart": MessageLookupByLibrary.simpleMessage("راه‌اندازی مجدد سرد"),
    "fullRestartDesc": MessageLookupByLibrary.simpleMessage(
      "راه‌اندازی مجدد کامل هسته و آزادسازی کامل‌تر حافظه",
    ),
    "gcStats": MessageLookupByLibrary.simpleMessage("دفعات GC / CPU"),
    "general": MessageLookupByLibrary.simpleMessage("عمومی"),
    "generalDesc": MessageLookupByLibrary.simpleMessage("تغییر تنظیمات عمومی"),
    "generate": MessageLookupByLibrary.simpleMessage("ساخت"),
    "generateFromPrivateKey": MessageLookupByLibrary.simpleMessage(
      "تولید از کلید خصوصی",
    ),
    "generateSecret": MessageLookupByLibrary.simpleMessage("تولید"),
    "geoBuiltInResources": MessageLookupByLibrary.simpleMessage(
      "منابع داخلی GEO",
    ),
    "geoData": MessageLookupByLibrary.simpleMessage("داده‌های جغرافیایی"),
    "geoDataNotDownloaded": MessageLookupByLibrary.simpleMessage(
      "هنوز دانلود نشده است",
    ),
    "geoDataUpToDate": MessageLookupByLibrary.simpleMessage(
      "داده‌های جغرافیایی به‌روز است",
    ),
    "geoDataUpdate": MessageLookupByLibrary.simpleMessage(
      "به‌روزرسانی داده‌های جغرافیایی",
    ),
    "geoDataUpdateFailed": MessageLookupByLibrary.simpleMessage(
      "به‌روزرسانی داده‌های جغرافیایی ناموفق بود. شبکه را بررسی و دوباره تلاش کنید",
    ),
    "geoDataUpdated": MessageLookupByLibrary.simpleMessage(
      "داده‌های جغرافیایی به‌روز شد",
    ),
    "geoDataVerifyFailed": MessageLookupByLibrary.simpleMessage(
      "داده‌های جغرافیایی دانلودشده در راستی‌آزمایی رد و حذف شد. دوباره تلاش کنید",
    ),
    "geoItemUpdated": m38,
    "geoSyncAllDone": MessageLookupByLibrary.simpleMessage(
      "همه داده‌های جغرافیایی همگام‌سازی شدند",
    ),
    "geoSyncCancelled": MessageLookupByLibrary.simpleMessage(
      "همگام‌سازی داده شهر لغو شد",
    ),
    "geoSyncFailed": MessageLookupByLibrary.simpleMessage(
      "همگام‌سازی داده‌های جغرافیایی ناموفق بود",
    ),
    "geoSyncFailedRemedy": MessageLookupByLibrary.simpleMessage(
      "موارد بالا دانلود نشدند. بررسی کنید اتصال پروکسی برقرار است و دوباره تلاش کنید.",
    ),
    "geoUnsignedCustomSource": MessageLookupByLibrary.simpleMessage(
      "منبع سفارشی · بدون امضا (بدون امضای پروژه)",
    ),
    "geodataLoader": MessageLookupByLibrary.simpleMessage(
      "کاهش مصرف حافظه GEO",
    ),
    "geodataLoaderDesc": MessageLookupByLibrary.simpleMessage(
      "استفاده از لودر کم‌مصرف داده‌های GEO",
    ),
    "geodataUse": MessageLookupByLibrary.simpleMessage("بارگذاری GEO"),
    "geoipCode": MessageLookupByLibrary.simpleMessage("کد GeoIP"),
    "geoipFilterDesc": MessageLookupByLibrary.simpleMessage(
      "بررسی DNS پشتیبان با موقعیت IP",
    ),
    "gestureHintCollapseGroups": MessageLookupByLibrary.simpleMessage(
      "دوبار کلیک روی عنوان برای بستن همه گروه‌ها",
    ),
    "gestureHintCopy": MessageLookupByLibrary.simpleMessage(
      "فشار طولانی یا کلیک راست برای کپی",
    ),
    "gestureHintDelete": MessageLookupByLibrary.simpleMessage(
      "فشار طولانی برای حذف",
    ),
    "gestureHintDragMove": MessageLookupByLibrary.simpleMessage(
      "فشار طولانی و کشیدن برای جابه‌جایی",
    ),
    "gestureHintDragSort": MessageLookupByLibrary.simpleMessage(
      "برای مرتب‌سازی بکشید",
    ),
    "gestureHintEdit": MessageLookupByLibrary.simpleMessage(
      "فشار طولانی برای ویرایش",
    ),
    "gestureHintExitDetail": MessageLookupByLibrary.simpleMessage(
      "فشار طولانی برای جزئیات خروجی",
    ),
    "gestureHintModeSheet": MessageLookupByLibrary.simpleMessage(
      "فشار طولانی برای تنظیمات حالت",
    ),
    "gestureHintNodeActions": MessageLookupByLibrary.simpleMessage(
      "فشار طولانی پیش‌نمایش، کلیک راست منو",
    ),
    "gestureHintProfileActions": MessageLookupByLibrary.simpleMessage(
      "فشار طولانی پیش‌نمایش پیکربندی، کلیک راست منو",
    ),
    "gestureHintRestartCore": MessageLookupByLibrary.simpleMessage(
      "فشار طولانی برای راه‌اندازی مجدد هسته",
    ),
    "getOriginRules": MessageLookupByLibrary.simpleMessage(
      "دریافت قوانین اصلی",
    ),
    "global": MessageLookupByLibrary.simpleMessage("سراسر جهان"),
    "globalDelayTest": MessageLookupByLibrary.simpleMessage(
      "تست تأخیر سراسری زنجیره‌ای",
    ),
    "globalDelayTestDone": MessageLookupByLibrary.simpleMessage("تست کامل شد"),
    "globalDelayTestFailed": MessageLookupByLibrary.simpleMessage("ناموفق"),
    "globalDelayTesting": MessageLookupByLibrary.simpleMessage("در حال تست"),
    "go": MessageLookupByLibrary.simpleMessage("رفتن"),
    "goDownload": MessageLookupByLibrary.simpleMessage("رفتن به دانلود"),
    "groupNodeCount": m39,
    "groupOrderTip": MessageLookupByLibrary.simpleMessage(
      "از بالا به پایین بررسی می‌شود، برای تغییر ترتیب بکشید",
    ),
    "guardianAphrodite": MessageLookupByLibrary.simpleMessage("آفرودیته"),
    "guardianApollo": MessageLookupByLibrary.simpleMessage("آپولون"),
    "guardianAres": MessageLookupByLibrary.simpleMessage("آرس"),
    "guardianArtemis": MessageLookupByLibrary.simpleMessage("آرتمیس"),
    "guardianAstraea": MessageLookupByLibrary.simpleMessage("آسترایا"),
    "guardianHades": MessageLookupByLibrary.simpleMessage("هادس"),
    "guardianHermes": MessageLookupByLibrary.simpleMessage("هرمس"),
    "guardianKronos": MessageLookupByLibrary.simpleMessage("کرونوس"),
    "guardianLine": m40,
    "guardianPoseidon": MessageLookupByLibrary.simpleMessage("پوزئیدون"),
    "guardianThemis": MessageLookupByLibrary.simpleMessage("تمیس"),
    "guardianUranus": MessageLookupByLibrary.simpleMessage("اورانوس"),
    "guardianZeus": MessageLookupByLibrary.simpleMessage("زئوس"),
    "guideAcademicBody": MessageLookupByLibrary.simpleMessage(
      "چیست: انجمن‌ها و کنفرانس‌ها، پایگاه‌های پژوهشی، مجله‌ها و ابزارهای پژوهشی (مانند Hugging Face، Docker و Stack Overflow) گروه جداگانه‌ای دارند تا برای ورود به مجله‌ها و دانلودهای پژوهشی بتوانید خروجی پایداری انتخاب کنید.\nپیش‌فرض: پروکسی پیش‌فرض — پس از وارد کردن اشتراک، بدون هیچ تنظیمی کار می‌کند.\nنحوه استفاده: در صفحه پروکسی روی گروه علمی بزنید و یک گره یا گروه منطقه‌ای پایدار انتخاب کنید؛ اگر انتخاب نکنید، از پروکسی پیش‌فرض پیروی می‌کند.\nچه چیزی تغییر می‌کند: فقط دامنه‌های علمی و پژوهشی تحت تأثیر قرار می‌گیرند؛ سایت‌های علمی داخلی همچنان مستقیم می‌روند و مسیریابی دیگر تغییر نمی‌کند.\nمشکلات رایج: اگر مجله از منطقه شما ایراد گرفت، این گروه را به خروجی منطقه مؤسسه خود تغییر دهید و صفحه را تازه کنید؛ اگر دانلود کند است، به انتخاب خودکار تغییر دهید.",
    ),
    "guideAcademicTitle": MessageLookupByLibrary.simpleMessage(
      "گروه علمی و پژوهشی",
    ),
    "guideClearHealthBody": MessageLookupByLibrary.simpleMessage(
      "چیست: همهٔ نمونه‌های ثبت‌شده و فایل تاریخچهٔ محلی را حذف می‌کند. روی گره‌ها، تنظیمات و اتصال فعلی اثری ندارد.",
    ),
    "guideClearHealthTitle": MessageLookupByLibrary.simpleMessage(
      "پاک کردن تاریخچه",
    ),
    "guideCoexistenceBody": MessageLookupByLibrary.simpleMessage(
      "چیست: شبکهٔ گروهی داخلی و پروکسی یک TUN، یک مسیر DNS و یک تنظیم پروکسی سیستم را شریک‌اند. این فهرست برای هر سطح نشان می‌دهد اکنون کدام طرف برنده است: مسیر شبکهٔ گروهی، نام‌های MagicDNS، دور زدن پروکسی سیستم، گرفتن TUN و DNS خروجی. پیش‌فرض: ورودی در هر راه‌اندازی خاموش است؛ وقتی خاموش است ترافیک شبکهٔ گروهی مستقیم و دست‌نخورده می‌ماند. روشن‌کردن آن نشانی‌های شبکهٔ گروهی را به ورودی می‌فرستد، نام دستگاه‌ها را از راه آن حل می‌کند و نام و بازه‌های شبکهٔ گروهی را خودکار به دور زدن پروکسی سیستم می‌افزاید تا مرورگرها نخست آن‌ها را به درگاه پروکسی ندهند؛ فهرست دور زدن خودتان دست‌نخورده می‌ماند و هنگام خاموشی همان‌طور بازمی‌گردد. اگر ردیفی نیازمند توجه باشد، همان‌جا نوشته چه چیزی را تغییر دهید؛ اینجا چیزی خودکار تغییر نمی‌کند.",
    ),
    "guideCoexistenceTitle": MessageLookupByLibrary.simpleMessage(
      "بررسی هم‌زیستی",
    ),
    "guideConcurrencyBody": MessageLookupByLibrary.simpleMessage(
      "چیست: تست تأخیر چند گره را هم‌زمان می‌سنجد. پیش‌فرض: حداکثر. اگر تست اتصال را مختل می‌کند کمترش کنید. فقط روی تست اثر دارد.",
    ),
    "guideConcurrencyTitle": MessageLookupByLibrary.simpleMessage(
      "محدودیت هم‌زمانی",
    ),
    "guideDelayAnimationBody": MessageLookupByLibrary.simpleMessage(
      "چیست: عدد تأخیر هنگام تست چطور انیمیشن داشته باشد. پیش‌فرض: ضربانی و هم‌گام. فقط ظاهری است.",
    ),
    "guideDelayAnimationTitle": MessageLookupByLibrary.simpleMessage(
      "انیمیشن تأخیر",
    ),
    "guideHistoryHealthBody": MessageLookupByLibrary.simpleMessage(
      "چیست: رکورد ۷روزهٔ تست‌های تأخیر خودتان که برای هر گره به امتیاز سلامت، دسترس‌پذیری و تأخیر میانه خلاصه می‌شود. روی گره بزنید تا روندش را ببینید. امتیاز دست‌کم ۳ تست می‌خواهد. رکوردها فقط روی دستگاه می‌مانند و هرگز بارگذاری نمی‌شوند. جزئیات درجهٔ A تا F، محل کسر امتیاز، p90 و پایداری و دسترس‌پذیری خروجی فعلی را هم نشان می‌دهد؛ گذردهی فقط با تست سرعت دستی سنجیده می‌شود. تحویل هوشمند (پیش‌فرض خاموش) به گروه‌های خودکار اجازه می‌دهد بر اساس سلامت با حساسیت تنبل/متعادل/فعال انتخاب کنند؛ جداسازی شبکه‌ای وای‌فای خانه و داده همراه را جدا نگه می‌دارد.",
    ),
    "guideHistoryHealthTitle": MessageLookupByLibrary.simpleMessage(
      "سلامت تاریخچه",
    ),
    "guideIconBody": MessageLookupByLibrary.simpleMessage(
      "چیست: برای گروه‌ها بر اساس الگوی نام آیکون بگذارید. پیش‌فرض: قوانین داخلی. فقط ظاهری است.",
    ),
    "guideIconTitle": MessageLookupByLibrary.simpleMessage("تنظیم آیکون"),
    "guideIntervalBody": MessageLookupByLibrary.simpleMessage(
      "چیست: گروه‌های خودکار در پس‌زمینه هر چند وقت دوباره تست می‌گیرند. پیش‌فرض: تنظیم هر گروه (گروه‌های ساخته‌شده ۳ دقیقه). کوتاه‌تر یعنی واکنش سریع‌تر ولی مصرف بیشتر. گروه‌های خودکار ورودی/خروجی زنجیره همیشه حداقل محافظتی خود را نگه می‌دارند.",
    ),
    "guideIntervalTitle": MessageLookupByLibrary.simpleMessage("فاصلهٔ تست"),
    "guideNodeExclusionBody": MessageLookupByLibrary.simpleMessage(
      "چیست: گره‌هایی که نامشان با این الگو جور است از همهٔ گروه‌ها حذف می‌شوند. پیش‌فرض: خالی، چیزی حذف نمی‌شود. فقط وقتی در اشتراک گره‌ای هست که هرگز نمی‌خواهید استفاده شود تغییرش دهید. گروه خالی‌شده ترافیک را رد می‌کند و مستقیم نمی‌رود.",
    ),
    "guideNodeExclusionTitle": MessageLookupByLibrary.simpleMessage("حذف گره"),
    "guidePrivacyModeBody": MessageLookupByLibrary.simpleMessage(
      "چیست: یک کلید نام اشتراک، گره و گروه، دامنه، IP، شهر خروجی و شناسهٔ حساب را هر جا نمایش داده شوند پنهان می‌کند تا تصویر صفحه و اشتراک صفحه آن‌ها را لو ندهد. پیش‌فرض خاموش است. فقط نمایش است: اتصال، تنظیمات ذخیره‌شده و تشخیص محلی مقادیر واقعی را نگه می‌دارند و خاموش‌کردن همه را برمی‌گرداند. تا وقتی روشن است نوار یادآوری دیده می‌شود. با راه‌اندازی دوبارهٔ برنامه خودکار خاموش می‌شود.میانبر: با فشار طولانی روی عنوان صفحهٔ اصلی (در دسکتاپ کلیک راست) وارد حالت حریم خصوصی شوید؛ برای خروج روی نوار بالای صفحه بزنید. فشار طولانی دوباره هنگام روشن‌بودن آن را خاموش نمی‌کند.",
    ),
    "guidePrivacyModeTitle": MessageLookupByLibrary.simpleMessage(
      "حالت حریم خصوصی",
    ),
    "guideRecordHealthBody": MessageLookupByLibrary.simpleMessage(
      "چیست: کلیدی که نگه‌داشتن نتایج تست را شروع می‌کند. پیش‌فرض: خاموش و چیزی ثبت نمی‌شود. پس از روشن شدن، تست‌های دستی، گروهی، سراسری و هنگام جابه‌جایی از همان لحظه ثبت می‌شوند. خاموش کردن ثبت را متوقف می‌کند ولی رکوردهای موجود تا پاک‌کردن یا گذشت ۷ روز می‌مانند. خاموش‌کردن تاریخچهٔ ثبت‌شده را هم پاک می‌کند؛ خاموش یعنی داده‌ای نمی‌ماند.",
    ),
    "guideRecordHealthTitle": MessageLookupByLibrary.simpleMessage(
      "ثبت تاریخچهٔ تأخیر",
    ),
    "guideRuleTargetsBody": MessageLookupByLibrary.simpleMessage(
      "نتیجهٔ هر گزینه هنگام افزودن قاعده از یک اتصال: اتصال مستقیم بدون پروکسی است (مقصدهای داخلی، خصوصی و تیل‌نت به‌طور پیش‌فرض مستقیم‌اند؛ برای مقصدی که داخلی تشخیص داده نشده باید هشدار را تأیید کنید، چون نشانی واقعی شما آشکار می‌شود). رد کردن مقصد را کاملاً مسدود می‌کند. گروه سیاست ترافیک را به آن گروه می‌سپارد. انتخاب پیش‌فرض هرگز GLOBAL نیست: مقصد داخلی مستقیم، بقیه گروهی که اتصال اکنون به آن خورده، و در نبود آن گروه پروکسی پیش‌فرض.",
    ),
    "guideTimeoutBody": MessageLookupByLibrary.simpleMessage(
      "چیست: گره‌ای که در این مدت پاسخ ندهد ناموفق حساب می‌شود. پیش‌فرض: ۵ ثانیه. برای تست سریع‌تر کوتاه‌تر و اگر گره‌های کند ولی قابل‌استفاده مدام تایم‌اوت می‌شوند بلندترش کنید.",
    ),
    "guideTimeoutTitle": MessageLookupByLibrary.simpleMessage("مهلت پاسخ"),
    "guideToleranceBody": MessageLookupByLibrary.simpleMessage(
      "چیست: گروه خودکار فقط وقتی جابه‌جا می‌شود که گره دیگری بیش از این مقدار از گره فعلی سریع‌تر باشد. پیش‌فرض: تنظیم هر گروه (گروه‌های ساخته‌شده ۲۰۰ میلی‌ثانیه). کمتر یعنی تعقیب سریع‌ترین و بیشتر یعنی ثبات. گروه‌های زنجیره حداقل ۲۰۰ میلی‌ثانیه را نگه می‌دارند.",
    ),
    "guideToleranceTitle": MessageLookupByLibrary.simpleMessage("تحمل تأخیر"),
    "guideWeakNetworkBody": MessageLookupByLibrary.simpleMessage(
      "هدف: روان ماندن روی پیوند فیزیکی ضعیف است — افت سیگنال در مترو، تونل، زیرزمین و قطار سریع‌السیر؛ جابه‌جایی میان Wi-Fi و شبکهٔ سلولی، میان ایستگاه‌های پایه، افت 5G/4G و بازگشت آن، تغییر IP، قطعی‌های متناوب، تأخیر و نوسان و گم‌شدن بستهٔ بالا. جریان‌ها نباید قطع شوند، مکث‌ها کوتاه بمانند و بازیابی پس از تونل یا جابه‌جایی، بدون اتصال مجدد دستی، چند ثانیه طول بکشد. به‌طور پیش‌فرض روشن است و روی شبکهٔ خوب چیزی تغییر نمی‌کند.\n\nرفتار هنگام جابه‌جایی: قطعی کوتاهی که به همان شبکه برمی‌گردد (ورود و خروج از تونل، ناپدید شدن لحظه‌ای سیگنال) اتصال‌ها و حافظهٔ DNS را نگه می‌دارد — اتصال‌ها با ارسال مجدد خودشان ادامه می‌یابند و گرهٔ فعلی از پیش گرم می‌شود. جابه‌جایی واقعی (Wi-Fi به سلولی، یا قطعی بیش از حد طولانی) اتصال‌های کهنه را فوراً می‌بندد، DNS را پاک می‌کند و مسیر تازه را گرم می‌کند تا در چند ثانیه برگردد. اگر جابه‌جایی در لبهٔ سیگنال بیش از حد تکرار شود، اتصال‌ها با هر پرش قطع نمی‌شوند و تا پایدار شدن پیوند صبر می‌شود.\n\nدر مدت ضعف پیوند همچنین: پیام‌های زنده‌نگه‌دار بیشتر فرستاده می‌شوند تا اپراتور اتصال‌های بیکار را قطع نکند؛ داوری سرعت گسترده‌تر می‌شود تا نوسان، گره‌های خوب را اشتباهی حذف نکند و میان آن‌ها رفت‌وبرگشت نشود؛ به DNS زمان کافی داده می‌شود تا میان گم‌شدن بسته هم موفق شود و حافظه‌اش در قطعی‌ها حفظ می‌شود؛ و اگر همهٔ گره‌های UDP شکست بخورند و گره‌های TCP کار کنند، شبکه محدودکنندهٔ UDP دانسته می‌شود و در گروه‌های خودکار گره‌های TCP ترجیح داده می‌شوند. داوری از رویدادهای جابه‌جایی/قطعی و بدتر شدن هم‌زمان گره‌های بسیار می‌آید؛ یک گرهٔ مرده هرگز آن را فعال نمی‌کند.\n\nفاصله، تلرانس، مهلت و انتخاب دستی گرهٔ شما هرگز بازنویسی نمی‌شود. اگر تنظیم خودکار نمی‌خواهید خاموشش کنید؛ رفتار جابه‌جایی به حالت قبلی برمی‌گردد.",
    ),
    "guideWeakNetworkTitle": MessageLookupByLibrary.simpleMessage(
      "سازگاری با شبکه ضعیف",
    ),
    "harmonyFont": MessageLookupByLibrary.simpleMessage("ترمیم فونت"),
    "harmonyFontDesc": MessageLookupByLibrary.simpleMessage(
      "استفاده از فونت داخلی برای رفع مشکلات نمایش",
    ),
    "hasCacheChange": MessageLookupByLibrary.simpleMessage(
      "آیا تغییرات ذخیره شوند؟",
    ),
    "health": MessageLookupByLibrary.simpleMessage("سلامت"),
    "healthAvailability": MessageLookupByLibrary.simpleMessage("دسترس‌پذیری"),
    "healthCheckTimeout": MessageLookupByLibrary.simpleMessage(
      "مهلت زمانی تست",
    ),
    "healthCheckTimeoutDesc": MessageLookupByLibrary.simpleMessage(
      "مهلت زمانی تست سلامت نودها",
    ),
    "healthDeductionLine": m41,
    "healthDeductions": MessageLookupByLibrary.simpleMessage(
      "جزئیات کسر امتیاز",
    ),
    "healthExcellent": MessageLookupByLibrary.simpleMessage("عالی"),
    "healthFair": MessageLookupByLibrary.simpleMessage("متوسط"),
    "healthGrade": m42,
    "healthInsufficient": MessageLookupByLibrary.simpleMessage(
      "داده هنوز کافی نیست",
    ),
    "healthLatencyDim": MessageLookupByLibrary.simpleMessage("تأخیر معمول"),
    "healthMedian": MessageLookupByLibrary.simpleMessage("تأخیر میانه"),
    "healthPoor": MessageLookupByLibrary.simpleMessage("ضعیف"),
    "healthReachability": MessageLookupByLibrary.simpleMessage(
      "دسترس‌پذیری خروجی فعلی",
    ),
    "healthReachabilityLine": m43,
    "healthReachabilityNone": MessageLookupByLibrary.simpleMessage(
      "هنوز بررسی بازگشایی برای خروجی فعلی نتیجه نداده است. این دربارهٔ خروجی در لحظهٔ بررسی است، نه یک گرهٔ خاص.",
    ),
    "healthSamples": m44,
    "healthScore": MessageLookupByLibrary.simpleMessage("امتیاز سلامت"),
    "healthScored": m45,
    "healthSettings": MessageLookupByLibrary.simpleMessage("تنظیمات سلامت"),
    "healthSort": MessageLookupByLibrary.simpleMessage(
      "مرتب‌سازی بر اساس سلامت",
    ),
    "healthStability": MessageLookupByLibrary.simpleMessage("پایداری"),
    "healthThroughputNote": MessageLookupByLibrary.simpleMessage(
      "گذردهی فقط با تست سرعت دستی سنجیده می‌شود و هرگز خودکار اجرا نمی‌شود. جابه‌جایی خودکار فقط در گروه‌های خودکار موجود می‌ماند و انتخاب دستی شما را بازنویسی نمی‌کند.",
    ),
    "heapObjects": MessageLookupByLibrary.simpleMessage("اشیای هیپ"),
    "hideTimeoutProxies": MessageLookupByLibrary.simpleMessage(
      "پنهان کردن گره‌های نامعتبر",
    ),
    "highPriority": MessageLookupByLibrary.simpleMessage("اولویت بالا"),
    "highPriorityDesc": MessageLookupByLibrary.simpleMessage(
      "افزایش اولویت پردازش برنامه و هسته",
    ),
    "highRefreshRate": MessageLookupByLibrary.simpleMessage("نرخ نوسازی بالا"),
    "highRefreshRateDesc": MessageLookupByLibrary.simpleMessage(
      "فعالسازی حداکثر نرخ نوسازی",
    ),
    "historyEntries": MessageLookupByLibrary.simpleMessage(
      "تاریخچه گزارش/درخواست",
    ),
    "historyHealth": MessageLookupByLibrary.simpleMessage("سلامت تاریخچه"),
    "hitCount": m46,
    "homeBandOpacity": MessageLookupByLibrary.simpleMessage("کدری پنل"),
    "homeClear": MessageLookupByLibrary.simpleMessage("پاک کردن"),
    "homeCustomBackground": MessageLookupByLibrary.simpleMessage(
      "پس‌زمینه سفارشی",
    ),
    "homeDownloadLabel": MessageLookupByLibrary.simpleMessage("سرعت دانلود"),
    "homeDurationLabel": MessageLookupByLibrary.simpleMessage("مدت اتصال"),
    "homeFollowDefault": MessageLookupByLibrary.simpleMessage("پیش‌فرض"),
    "homeFontScale": MessageLookupByLibrary.simpleMessage("اندازه متن"),
    "homeGroupLabel": MessageLookupByLibrary.simpleMessage("انتخاب گره"),
    "homeIntranetFootnote": MessageLookupByLibrary.simpleMessage("نیمه‌پنهان"),
    "homeLabelColor": MessageLookupByLibrary.simpleMessage("رنگ متن"),
    "homeLayoutSettings": MessageLookupByLibrary.simpleMessage(
      "تنظیمات چیدمان",
    ),
    "homeMemoryFootnote": MessageLookupByLibrary.simpleMessage("مصرف هسته"),
    "homeModeLabel": MessageLookupByLibrary.simpleMessage("حالت اجرا"),
    "homeModuleSpacing": MessageLookupByLibrary.simpleMessage("فاصله ماژول‌ها"),
    "homePickImage": MessageLookupByLibrary.simpleMessage("انتخاب تصویر"),
    "homePowerHint": MessageLookupByLibrary.simpleMessage(
      "نگه‌داشتن برای راه‌اندازی مجدد هسته",
    ),
    "homeResetItem": MessageLookupByLibrary.simpleMessage("بازنشانی"),
    "homeSloganHint": MessageLookupByLibrary.simpleMessage(
      "با Angela Mihomo خوش بگذرانید",
    ),
    "homeStatusLabel": MessageLookupByLibrary.simpleMessage("وضعیت اتصال"),
    "homeSubscriptionLabel": MessageLookupByLibrary.simpleMessage(
      "اشتراک فعلی",
    ),
    "homeSwitchOff": MessageLookupByLibrary.simpleMessage("خاموش"),
    "homeSwitchOn": MessageLookupByLibrary.simpleMessage("روشن"),
    "homeTrackWidth": MessageLookupByLibrary.simpleMessage("عرض مسیر"),
    "homeUploadLabel": MessageLookupByLibrary.simpleMessage("سرعت آپلود"),
    "homeZodiacLabel": MessageLookupByLibrary.simpleMessage("تم"),
    "host": MessageLookupByLibrary.simpleMessage("هاست"),
    "hostsDesc": MessageLookupByLibrary.simpleMessage(
      "افزودن Hosts به پروفایل فعلی",
    ),
    "hotReload": MessageLookupByLibrary.simpleMessage("بارگذاری مجدد سریع"),
    "hotReloadDesc": MessageLookupByLibrary.simpleMessage(
      "هسته در حال اجرا می‌ماند و تغییر اشتراک سریع‌تر است",
    ),
    "hotkeyConflict": MessageLookupByLibrary.simpleMessage("تداخل کلید میانبر"),
    "hotkeyManagement": MessageLookupByLibrary.simpleMessage(
      "مدیریت کلیدهای میانبر",
    ),
    "hotkeyManagementDesc": MessageLookupByLibrary.simpleMessage(
      "کنترل برنامه با صفحه کلید",
    ),
    "hourGlass": MessageLookupByLibrary.simpleMessage("ساعت شنی"),
    "hours": m47,
    "httpPortSniffer": MessageLookupByLibrary.simpleMessage("اسنیف پورت HTTP"),
    "icmpForwarding": MessageLookupByLibrary.simpleMessage("هدایت ICMP"),
    "icmpForwardingDesc": MessageLookupByLibrary.simpleMessage(
      "پشتیبانی از پینگ ICMP در صورت فعال بودن",
    ),
    "icon": MessageLookupByLibrary.simpleMessage("آیکون"),
    "iconConfiguration": MessageLookupByLibrary.simpleMessage("تنظیمات آیکون"),
    "iconConfigurationDesc": MessageLookupByLibrary.simpleMessage(
      "سفارشی‌سازی آیکون‌های ICON گروه پروکسی",
    ),
    "iconCount": m48,
    "iconSets": MessageLookupByLibrary.simpleMessage("مجموعه‌های آیکون"),
    "iconStyle": MessageLookupByLibrary.simpleMessage("سبک آیکون"),
    "iconUrl": MessageLookupByLibrary.simpleMessage("نشانی نماد"),
    "import": MessageLookupByLibrary.simpleMessage("وارد کردن"),
    "importFailed": MessageLookupByLibrary.simpleMessage(
      "وارد کردن ناموفق بود. کامل بودن محتوا و پشتیبانی از قالب آن را بررسی کنید و دوباره تلاش کنید.",
    ),
    "importFile": MessageLookupByLibrary.simpleMessage("وارد کردن از فایل"),
    "importFromCode": MessageLookupByLibrary.simpleMessage(
      "وارد کردن از طریق کد",
    ),
    "importFromURL": MessageLookupByLibrary.simpleMessage("وارد کردن از URL"),
    "importUrl": MessageLookupByLibrary.simpleMessage("وارد کردن از URL"),
    "inUse": MessageLookupByLibrary.simpleMessage("در حال استفاده"),
    "inbound": MessageLookupByLibrary.simpleMessage("ورودی"),
    "inboundWithUser": m49,
    "independentNodes": MessageLookupByLibrary.simpleMessage("گره‌های مستقل"),
    "infiniteTime": MessageLookupByLibrary.simpleMessage("نامحدود"),
    "init": MessageLookupByLibrary.simpleMessage("راه‌اندازی اولیه"),
    "injectNode": MessageLookupByLibrary.simpleMessage("تزریق به این پیکربندی"),
    "injectNodeDesc": MessageLookupByLibrary.simpleMessage(
      "در حالت غیرمدیریت‌شده فقط برای پیکربندی فعلی اعمال می‌شود",
    ),
    "injectNodeEmpty": MessageLookupByLibrary.simpleMessage(
      "پس از بارگذاری پیکربندی فعلی می‌توانید گروه‌های پراکسی را انتخاب کنید",
    ),
    "inputCorrectHotkey": MessageLookupByLibrary.simpleMessage(
      "لطفاً کلید میانبر معتبری وارد کنید",
    ),
    "installTime": MessageLookupByLibrary.simpleMessage("زمان نصب"),
    "intelligentSelected": MessageLookupByLibrary.simpleMessage(
      "انتخاب هوشمند",
    ),
    "internalTraffic": MessageLookupByLibrary.simpleMessage("ترافیک داخلی"),
    "internet": MessageLookupByLibrary.simpleMessage("اینترنت"),
    "interval": MessageLookupByLibrary.simpleMessage("فاصله زمانی"),
    "intranetAndGateway": MessageLookupByLibrary.simpleMessage(
      "شبکه محلی و گیت‌وی",
    ),
    "intranetIP": MessageLookupByLibrary.simpleMessage("IP شبکه محلی"),
    "invalidIconSet": MessageLookupByLibrary.simpleMessage(
      "مجموعه آیکون معتبر نیست",
    ),
    "invalidIpFormat": MessageLookupByLibrary.simpleMessage(
      "قالب IP یا CIDR درست نیست. نشانی‌ای مانند 192.168.1.1 یا بازه‌ای مانند 192.168.1.0/24 وارد کنید.",
    ),
    "invalidUrl": MessageLookupByLibrary.simpleMessage(
      "نشانی نامعتبر است. یک نشانی کامل http:// یا https:// وارد کنید.",
    ),
    "ipAddress": MessageLookupByLibrary.simpleMessage("آدرس IP"),
    "ipClickBehavior": MessageLookupByLibrary.simpleMessage("تغییر نمایش"),
    "ipLookup": MessageLookupByLibrary.simpleMessage("جستجوی IP"),
    "ipLookupDesc": MessageLookupByLibrary.simpleMessage(
      "نشان می‌دهد IP خروجی فعلی شما مال کدام شهر و اپراتور است؛ هر IP یا دامنه‌ای را هم می‌توانید بررسی کنید",
    ),
    "ipLookupDescShort": MessageLookupByLibrary.simpleMessage(
      "ارائه‌دهنده هر IP",
    ),
    "ipLookupDomesticExit": MessageLookupByLibrary.simpleMessage(
      "IP محلی داخلی",
    ),
    "ipLookupHint": MessageLookupByLibrary.simpleMessage("IP یا دامنه"),
    "ipLookupInvalid": MessageLookupByLibrary.simpleMessage(
      "IP یا دامنه معتبر وارد کنید",
    ),
    "ipLookupLocal": MessageLookupByLibrary.simpleMessage("شبکه محلی"),
    "ipLookupMine": MessageLookupByLibrary.simpleMessage("IP من"),
    "ipLookupProxyExit": MessageLookupByLibrary.simpleMessage("IP گره پیش‌فرض"),
    "ipLookupResolveFailed": MessageLookupByLibrary.simpleMessage(
      "تفکیک این دامنه ممکن نشد",
    ),
    "ipLookupResult": MessageLookupByLibrary.simpleMessage("نتایج"),
    "ipPrivacyProtection": MessageLookupByLibrary.simpleMessage(
      "پنهان‌سازی IP",
    ),
    "ipQueryFailed": MessageLookupByLibrary.simpleMessage(
      "پرس‌وجو ناموفق بود. شبکه را بررسی کنید و دوباره تلاش کنید.",
    ),
    "ipRiskAlert": MessageLookupByLibrary.simpleMessage("هشدار ریسک IP"),
    "ipRiskAmountHigh": MessageLookupByLibrary.simpleMessage("زیاد"),
    "ipRiskAmountLow": MessageLookupByLibrary.simpleMessage("کم"),
    "ipRiskAmountMedium": MessageLookupByLibrary.simpleMessage("متوسط"),
    "ipRiskAnonymousVpn": MessageLookupByLibrary.simpleMessage("VPN ناشناس"),
    "ipRiskBlacklist": MessageLookupByLibrary.simpleMessage(
      "نشانه‌های لیست سیاه",
    ),
    "ipRiskCheck": MessageLookupByLibrary.simpleMessage("بررسی پاکی IP"),
    "ipRiskCommercialServer": MessageLookupByLibrary.simpleMessage(
      "سرور تجاری",
    ),
    "ipRiskDatacenter": MessageLookupByLibrary.simpleMessage("دیتاسنتر"),
    "ipRiskDisclosure": MessageLookupByLibrary.simpleMessage(
      "وقتی روشن است، برنامه IP خروجی فعلی را برای امتیاز خطر به سرویس شخص ثالث Scamalytics می‌فرستد. وقتی خاموش است چیزی ارسال نمی‌شود.",
    ),
    "ipRiskHigh": MessageLookupByLibrary.simpleMessage("ریسک بالا"),
    "ipRiskHint": MessageLookupByLibrary.simpleMessage(
      "IP مورد نظر را وارد کنید",
    ),
    "ipRiskHomeBroadband": MessageLookupByLibrary.simpleMessage(
      "IP مسکونی ممتاز",
    ),
    "ipRiskHostingOrProxy": MessageLookupByLibrary.simpleMessage(
      "میزبانی یا پروکسی",
    ),
    "ipRiskHostname": MessageLookupByLibrary.simpleMessage("نام میزبان"),
    "ipRiskInvalid": MessageLookupByLibrary.simpleMessage(
      "یک IP عمومی معتبر وارد کنید",
    ),
    "ipRiskLow": MessageLookupByLibrary.simpleMessage("ریسک پایین"),
    "ipRiskMedium": MessageLookupByLibrary.simpleMessage("ریسک متوسط"),
    "ipRiskNoteAmount": MessageLookupByLibrary.simpleMessage(
      "ترافیک مشاهده‌شده",
    ),
    "ipRiskNoteAmountIsp": MessageLookupByLibrary.simpleMessage(
      "ترافیک اپراتور",
    ),
    "ipRiskNoteConnection": MessageLookupByLibrary.simpleMessage("نوع اتصال"),
    "ipRiskNoteDirect": m50,
    "ipRiskNoteFootnote": MessageLookupByLibrary.simpleMessage(
      "این ارزیابی فقط ترافیک وب را در بر می‌گیرد؛ ریسک سایر ترافیک‌ها ممکن است متفاوت باشد.",
    ),
    "ipRiskNoteGeneric": MessageLookupByLibrary.simpleMessage(
      "امتیاز تقلب (0 تا 100) سهمی از ترافیک وب این IP را نشان می‌دهد که Scamalytics به تقلب مشکوک است.",
    ),
    "ipRiskNoteIndirect": m51,
    "ipRiskNoteOwner": MessageLookupByLibrary.simpleMessage("مالک"),
    "ipRiskNoteProxying": MessageLookupByLibrary.simpleMessage(
      "ممکن است ترافیک مناطق دیگر را پروکسی کند؛ کاربر واقعی می‌تواند هر جایی باشد",
    ),
    "ipRiskNoteShare": MessageLookupByLibrary.simpleMessage("مشکوک به تقلب"),
    "ipRiskNoteTitle": MessageLookupByLibrary.simpleMessage(
      "درباره امتیاز تقلب",
    ),
    "ipRiskNoteWarningHigh": MessageLookupByLibrary.simpleMessage(
      "ترافیک وب این IP به احتمال زیاد مربوط به کلاهبرداران است.",
    ),
    "ipRiskNoteWarningVeryHigh": MessageLookupByLibrary.simpleMessage(
      "ترافیک وب این IP به احتمال بسیار زیاد مربوط به کلاهبرداران است.",
    ),
    "ipRiskParseFailed": MessageLookupByLibrary.simpleMessage(
      "نتیجهٔ ریسک خوانده نشد. لطفاً بعداً دوباره تلاش کنید.",
    ),
    "ipRiskProxyType": MessageLookupByLibrary.simpleMessage("نوع پروکسی"),
    "ipRiskPublicProxy": MessageLookupByLibrary.simpleMessage("پروکسی عمومی"),
    "ipRiskResidentialProxy": MessageLookupByLibrary.simpleMessage(
      "پروکسی خانگی",
    ),
    "ipRiskScore": MessageLookupByLibrary.simpleMessage("امتیاز تقلب"),
    "ipRiskSearchRobot": MessageLookupByLibrary.simpleMessage(
      "ربات موتور جستجو",
    ),
    "ipRiskServer": MessageLookupByLibrary.simpleMessage("سرور"),
    "ipRiskShareAlmostAll": MessageLookupByLibrary.simpleMessage("تقریباً همه"),
    "ipRiskShareLittle": MessageLookupByLibrary.simpleMessage("بسیار کم"),
    "ipRiskShareSome": MessageLookupByLibrary.simpleMessage("بخشی"),
    "ipRiskSource": MessageLookupByLibrary.simpleMessage("منبع"),
    "ipRiskTorExit": MessageLookupByLibrary.simpleMessage("گره خروجی Tor"),
    "ipRiskVeryHigh": MessageLookupByLibrary.simpleMessage("ریسک بسیار بالا"),
    "ipRiskWebProxy": MessageLookupByLibrary.simpleMessage("پروکسی وب"),
    "ipcidr": MessageLookupByLibrary.simpleMessage("IP / ماسک"),
    "iperfAddressHint": MessageLookupByLibrary.simpleMessage(
      "نشانی سرور، مثلاً 192.168.1.5",
    ),
    "iperfAddressRequired": MessageLookupByLibrary.simpleMessage(
      "نشانی سرور را وارد کنید",
    ),
    "iperfAddresses": MessageLookupByLibrary.simpleMessage(
      "نشانی‌های این دستگاه",
    ),
    "iperfBandwidth": MessageLookupByLibrary.simpleMessage("نرخ ارسال"),
    "iperfBidir": MessageLookupByLibrary.simpleMessage("دوطرفه"),
    "iperfClient": MessageLookupByLibrary.simpleMessage("کلاینت"),
    "iperfCommands": MessageLookupByLibrary.simpleMessage("دستورهای iperf3"),
    "iperfConnecting": MessageLookupByLibrary.simpleMessage("در حال اتصال…"),
    "iperfDirection": MessageLookupByLibrary.simpleMessage("جهت"),
    "iperfDone": MessageLookupByLibrary.simpleMessage("آزمون تمام شد"),
    "iperfDuration": MessageLookupByLibrary.simpleMessage("مدت"),
    "iperfErrorBusy": MessageLookupByLibrary.simpleMessage(
      "سرور مشغول آزمون دیگری است. بعداً دوباره تلاش کنید",
    ),
    "iperfErrorInterrupted": MessageLookupByLibrary.simpleMessage(
      "آزمون قطع شد",
    ),
    "iperfErrorListen": MessageLookupByLibrary.simpleMessage(
      "سرور شروع به کار نکرد. بررسی کنید برنامه دیگری از این درگاه استفاده نمی‌کند، یا درگاه دیگری انتخاب کنید و دوباره تلاش کنید.",
    ),
    "iperfErrorPortInUse": m52,
    "iperfErrorProtocol": MessageLookupByLibrary.simpleMessage(
      "پاسخ نامعتبر است؛ ممکن است طرف مقابل سرور iPerf3 نباشد",
    ),
    "iperfErrorRefused": MessageLookupByLibrary.simpleMessage(
      "اتصال رد شد. مطمئن شوید سرور iPerf3 در حال اجراست",
    ),
    "iperfErrorServer": m53,
    "iperfErrorTimeout": MessageLookupByLibrary.simpleMessage(
      "زمان اتصال تمام شد. نشانی و شبکه را بررسی کنید",
    ),
    "iperfErrorUdp": MessageLookupByLibrary.simpleMessage(
      "دست‌دهی UDP ناموفق بود؛ شاید دیوارهٔ آتش آن را مسدود کرده باشد",
    ),
    "iperfErrorUnreachable": MessageLookupByLibrary.simpleMessage(
      "دسترسی به سرور ممکن نیست",
    ),
    "iperfFirewallTip": MessageLookupByLibrary.simpleMessage(
      "اگر دستگاه‌های دیگر نمی‌توانند وصل شوند، اتصال‌های ورودی هستهٔ AngelaMihomo را در دیوارهٔ آتش سیستم مجاز کنید.",
    ),
    "iperfLostPackets": m54,
    "iperfNoAddress": MessageLookupByLibrary.simpleMessage(
      "نشانی شبکهٔ محلی یافت نشد. از اتصال Wi-Fi یا شبکهٔ سیمی مطمئن شوید",
    ),
    "iperfParallel": MessageLookupByLibrary.simpleMessage("جریان‌ها"),
    "iperfPeer": MessageLookupByLibrary.simpleMessage("طرف مقابل"),
    "iperfPort": MessageLookupByLibrary.simpleMessage("پورت"),
    "iperfPortInvalid": MessageLookupByLibrary.simpleMessage(
      "پورتی بین ۱ تا ۶۵۵۳۵ وارد کنید",
    ),
    "iperfProtocol": MessageLookupByLibrary.simpleMessage("پروتکل"),
    "iperfReady": MessageLookupByLibrary.simpleMessage(
      "نشانی سرور را وارد کنید یا کد QR را اسکن کنید",
    ),
    "iperfReceive": MessageLookupByLibrary.simpleMessage("دریافت"),
    "iperfResult": MessageLookupByLibrary.simpleMessage("نتیجه"),
    "iperfRetest": MessageLookupByLibrary.simpleMessage("آزمون دوباره"),
    "iperfRetransmits": MessageLookupByLibrary.simpleMessage("ارسال مجدد"),
    "iperfRtt": MessageLookupByLibrary.simpleMessage("تأخیر رفت‌وبرگشت"),
    "iperfRunning": MessageLookupByLibrary.simpleMessage("در حال آزمون"),
    "iperfScan": MessageLookupByLibrary.simpleMessage("اسکن برای اتصال"),
    "iperfScanHint": MessageLookupByLibrary.simpleMessage(
      "با Angela Mihomo در دستگاه دیگر اسکن کنید تا با یک لمس وصل شوید",
    ),
    "iperfScanInvalid": MessageLookupByLibrary.simpleMessage(
      "این کد QR اتصال iPerf3 نیست",
    ),
    "iperfScanned": m55,
    "iperfSeconds": m56,
    "iperfSend": MessageLookupByLibrary.simpleMessage("ارسال"),
    "iperfServer": MessageLookupByLibrary.simpleMessage("سرور"),
    "iperfServerListening": m57,
    "iperfServerOff": MessageLookupByLibrary.simpleMessage("سرور اجرا نمی‌شود"),
    "iperfServerOffHint": MessageLookupByLibrary.simpleMessage(
      "پس از راه‌اندازی، دستگاه‌های دیگر با اسکن کد QR یا وارد کردن نشانی این دستگاه وصل می‌شوند",
    ),
    "iperfServerStart": MessageLookupByLibrary.simpleMessage("راه‌اندازی سرور"),
    "iperfServerStop": MessageLookupByLibrary.simpleMessage("توقف سرور"),
    "iperfServerTip": MessageLookupByLibrary.simpleMessage(
      "سرور فقط وقتی این صفحه باز است اجرا می‌شود و با خروج متوقف می‌شود. در این مدت صفحه روشن می‌ماند.",
    ),
    "iperfStart": MessageLookupByLibrary.simpleMessage("شروع آزمون"),
    "iperfStopFailed": MessageLookupByLibrary.simpleMessage(
      "سرور iperf متوقف نشد؛ ممکن است پورت هنوز در حال استفاده باشد",
    ),
    "iperfStreams": m58,
    "iperfTest": MessageLookupByLibrary.simpleMessage("ابزار iPerf3"),
    "iperfTestDesc": MessageLookupByLibrary.simpleMessage(
      "سرعت بین دو دستگاه را می‌سنجد، مثلاً گوشی و رایانه در شبکه محلی (سازگار با iperf3)",
    ),
    "iperfTestDescShort": MessageLookupByLibrary.simpleMessage(
      "سرعت بین دو دستگاه",
    ),
    "iperfThroughput": MessageLookupByLibrary.simpleMessage("سرعت"),
    "iperfTransferred": MessageLookupByLibrary.simpleMessage("حجم"),
    "iperfUdpUnavailable": MessageLookupByLibrary.simpleMessage(
      "پورت UDP در حال استفاده است؛ فقط آزمون TCP ممکن است.",
    ),
    "iperfWaiting": MessageLookupByLibrary.simpleMessage(
      "در انتظار اتصال کلاینت",
    ),
    "ipv6Desc": MessageLookupByLibrary.simpleMessage(
      "دریافت ترافیک IPv6 فعال باشد",
    ),
    "ipv6InboundDesc": MessageLookupByLibrary.simpleMessage(
      "ورودی IPv6 مجاز باشد",
    ),
    "isp": MessageLookupByLibrary.simpleMessage("ارائه‌دهنده اینترنت"),
    "itemsCount": m59,
    "joinGroups": MessageLookupByLibrary.simpleMessage(
      "افزودن به گروه‌های پراکسی",
    ),
    "just": MessageLookupByLibrary.simpleMessage("همین الان"),
    "keepAliveIntervalDesc": MessageLookupByLibrary.simpleMessage(
      "فاصله زمانی TCP Keep-Alive",
    ),
    "keepDockIcon": MessageLookupByLibrary.simpleMessage("نمایش دائمی در Dock"),
    "keepDockIconDesc": MessageLookupByLibrary.simpleMessage(
      "نمایش آیکون برنامه در Dock",
    ),
    "key": MessageLookupByLibrary.simpleMessage("کلید"),
    "lanSharing": MessageLookupByLibrary.simpleMessage(
      "اشتراک‌گذاری در شبکه محلی",
    ),
    "landingNode": MessageLookupByLibrary.simpleMessage("گره خروجی"),
    "landingNodeDesc": MessageLookupByLibrary.simpleMessage(
      "از طریق پراکسی پیشین انتخاب‌شده متصل و به گروه‌های پراکسی انتخاب‌شده افزوده می‌شود",
    ),
    "language": MessageLookupByLibrary.simpleMessage("زبان"),
    "largeRuleSetTip": MessageLookupByLibrary.simpleMessage(
      "مجموعه‌های قوانین بزرگ حافظه بیشتری مصرف می‌کنند",
    ),
    "lastEdit": MessageLookupByLibrary.simpleMessage("آخرین ویرایش"),
    "lastGenerated": MessageLookupByLibrary.simpleMessage("آخرین ساخت"),
    "layout": MessageLookupByLibrary.simpleMessage("چیدمان"),
    "leftClickBehavior": MessageLookupByLibrary.simpleMessage("کلیک چپ"),
    "legacyBackupCredentialsWarning": MessageLookupByLibrary.simpleMessage(
      "این نسخه پشتیبان از نسخه‌ای قدیمی است: اطلاعات ورود WebDAV در آن فقط به‌صورت سطحی مبهم شده و واقعاً رمزگذاری نشده است، بنابراین هر کسی که بتواند فایل پشتیبان را بخواند می‌تواند آن‌ها را بازیابی کند. با فایل‌های پشتیبان قدیمی مانند گذرواژه‌های متنی ساده رفتار کنید — آن‌ها را خصوصی نگه دارید یا حذف کنید و اگر نسخه پشتیبان قدیمی ممکن است به اشتراک گذاشته شده باشد، گذرواژه WebDAV را تغییر دهید.",
    ),
    "light": MessageLookupByLibrary.simpleMessage("روشن"),
    "limitedUnlock": MessageLookupByLibrary.simpleMessage("فقط اختصاصی"),
    "lineWrap": MessageLookupByLibrary.simpleMessage("شکستن خطوط"),
    "linkOpenFailed": MessageLookupByLibrary.simpleMessage(
      "پیوند باز نشد. آن را کپی کنید و در مرورگر باز کنید.",
    ),
    "listEmptyDesc": MessageLookupByLibrary.simpleMessage(
      "این فهرست خالی است. برای افزودن، + در پایین سمت راست را بزنید.",
    ),
    "listen": MessageLookupByLibrary.simpleMessage("شنود"),
    "liveConnections": MessageLookupByLibrary.simpleMessage("اتصال‌های فعال"),
    "liveHeap": MessageLookupByLibrary.simpleMessage("هیپ زنده"),
    "loadingFailed": MessageLookupByLibrary.simpleMessage(
      "بارگذاری ناموفق بود. دوباره تلاش کنید.",
    ),
    "loadingTimedOut": MessageLookupByLibrary.simpleMessage(
      "بارگذاری زمان‌بر شد و متوقف شد. اتصال را بررسی کنید و دوباره تلاش کنید.",
    ),
    "local": MessageLookupByLibrary.simpleMessage("محلی"),
    "localBackupDesc": MessageLookupByLibrary.simpleMessage(
      "پشتیبان‌گیری داده‌ها در فایل محلی",
    ),
    "localFile": MessageLookupByLibrary.simpleMessage("فایل محلی"),
    "localPing": MessageLookupByLibrary.simpleMessage("Ping محلی"),
    "localPingAverage": MessageLookupByLibrary.simpleMessage("میانگین"),
    "localPingBytes": m60,
    "localPingClosed": MessageLookupByLibrary.simpleMessage("درگاه بسته است"),
    "localPingCount": MessageLookupByLibrary.simpleMessage("تعداد"),
    "localPingDesc": MessageLookupByLibrary.simpleMessage(
      "بدون پروکسی، مستقیم بررسی می‌کند نشانی پاسخ می‌دهد یا نه، تأخیر و افت بسته چقدر است",
    ),
    "localPingDescShort": MessageLookupByLibrary.simpleMessage(
      "تأخیر و اتلاف بسته",
    ),
    "localPingDone": MessageLookupByLibrary.simpleMessage("Ping تمام شد"),
    "localPingErrorDenied": MessageLookupByLibrary.simpleMessage(
      "این سیستم اجازه ارسال ICMP نمی‌دهد. از Ping با TCP یا UDP استفاده کنید",
    ),
    "localPingErrorNetwork": MessageLookupByLibrary.simpleMessage(
      "ارسال بسته‌های Ping ممکن نیست",
    ),
    "localPingErrorResolve": MessageLookupByLibrary.simpleMessage(
      "دامنه پیدا نشد",
    ),
    "localPingFailed": MessageLookupByLibrary.simpleMessage(
      "ارسال پینگ ممکن نشد. اتصال شبکه را بررسی کنید و دوباره تلاش کنید.",
    ),
    "localPingFrom": m61,
    "localPingGateway": MessageLookupByLibrary.simpleMessage("دروازه"),
    "localPingListLimit": m62,
    "localPingMax": MessageLookupByLibrary.simpleMessage("بیشینه"),
    "localPingMin": MessageLookupByLibrary.simpleMessage("کمینه"),
    "localPingReady": MessageLookupByLibrary.simpleMessage(
      "یک مقصد انتخاب کنید و شروع کنید",
    ),
    "localPingReceived": MessageLookupByLibrary.simpleMessage("دریافت‌شده"),
    "localPingResolving": MessageLookupByLibrary.simpleMessage(
      "در حال یافتن نشانی",
    ),
    "localPingResult": MessageLookupByLibrary.simpleMessage("نتیجه Ping"),
    "localPingRttSummary": m63,
    "localPingRunning": MessageLookupByLibrary.simpleMessage("در حال Ping"),
    "localPingSent": MessageLookupByLibrary.simpleMessage("ارسال‌شده"),
    "localPingSize": MessageLookupByLibrary.simpleMessage("اندازه بسته"),
    "localPingStart": MessageLookupByLibrary.simpleMessage("شروع Ping"),
    "localPingStats": m64,
    "localPingSummary": m65,
    "localPingTargetHint": MessageLookupByLibrary.simpleMessage(
      "دامنه یا نشانی IP",
    ),
    "localPingTcpTip": MessageLookupByLibrary.simpleMessage(
      "Ping با TCP زمان برقراری اتصال را می‌سنجد. رد شدن اتصال هم یعنی میزبان در دسترس است",
    ),
    "localPingTimeout": MessageLookupByLibrary.simpleMessage(
      "پایان مهلت درخواست",
    ),
    "localPingUdpTip": MessageLookupByLibrary.simpleMessage(
      "درگاه ۵۳ یک پرس‌وجوی DNS می‌فرستد و منتظر پاسخ می‌ماند. بیشتر درگاه‌های دیگر پاسخ نمی‌دهند، پس پایان مهلت به معنای قطع بودن نیست",
    ),
    "localPingUnreachable": MessageLookupByLibrary.simpleMessage(
      "مقصد در دسترس نیست",
    ),
    "localRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "بازیابی داده‌ها از فایل محلی",
    ),
    "locate": MessageLookupByLibrary.simpleMessage("موقعیت"),
    "lockProxy": MessageLookupByLibrary.simpleMessage("قفل کردن گره"),
    "log": MessageLookupByLibrary.simpleMessage("گزارش"),
    "logClearFailed": MessageLookupByLibrary.simpleMessage(
      "گزارش‌ها به‌طور کامل پاک نشدند و ممکن است پس از راه‌اندازی مجدد دوباره ظاهر شوند",
    ),
    "logLevel": MessageLookupByLibrary.simpleMessage("سطح گزارش"),
    "logLevelDebugDesc": MessageLookupByLibrary.simpleMessage(
      "پُرحرف‌ترین سطح، شامل خروجی اشکال‌زدایی؛ برای عیب‌یابی.",
    ),
    "logLevelDebugHint": m66,
    "logLevelErrorDesc": MessageLookupByLibrary.simpleMessage("فقط خطاها."),
    "logLevelInfoDesc": MessageLookupByLibrary.simpleMessage(
      "رکوردهای معمول اجرا و هر چیز جدی‌تر.",
    ),
    "logLevelSilentDesc": MessageLookupByLibrary.simpleMessage(
      "هیچ گزارشی از هسته نیست.",
    ),
    "logLevelWarningDesc": MessageLookupByLibrary.simpleMessage(
      "فقط هشدارها و خطاها.",
    ),
    "logcat": MessageLookupByLibrary.simpleMessage("ثبت گزارش‌ها"),
    "logcatDesc": MessageLookupByLibrary.simpleMessage(
      "نمایش ورودی گزارش‌ها در صورت فعال بودن",
    ),
    "logs": MessageLookupByLibrary.simpleMessage("گزارش‌ها"),
    "logsDesc": MessageLookupByLibrary.simpleMessage(
      "مشاهده گزارش‌های ثبت شده",
    ),
    "logsTest": MessageLookupByLibrary.simpleMessage("تست گزارش‌ها"),
    "loopback": MessageLookupByLibrary.simpleMessage(
      "ابزار رفع محدودیت Loopback",
    ),
    "loopbackDesc": MessageLookupByLibrary.simpleMessage(
      "رفع محدودیت Loopback برای برنامه‌های UWP",
    ),
    "loopbackLaunchFailed": MessageLookupByLibrary.simpleMessage(
      "ابزار باز کردن قفل لوپ‌بک اجرا نشد. با دسترسی مدیر اجرا و دوباره تلاش کنید",
    ),
    "loopbackProtection": MessageLookupByLibrary.simpleMessage(
      "محافظت در برابر لوپ‌بک",
    ),
    "loopbackProtectionDesc": MessageLookupByLibrary.simpleMessage(
      "مسدودسازی لوپ‌بک ناشی از خطای شبکه",
    ),
    "loose": MessageLookupByLibrary.simpleMessage("باز"),
    "managedBundled": m67,
    "managedMode": MessageLookupByLibrary.simpleMessage("حالت مدیریت‌شده"),
    "managedModeDesc": MessageLookupByLibrary.simpleMessage(
      "ساخت گروه‌های پروکسی و قوانین با اسکریپت داخلی؛ در حالت خاموش، مسیریابی دقیقاً طبق اشتراک است",
    ),
    "managedNodeTip": MessageLookupByLibrary.simpleMessage(
      "اگر گروه منطقه وجود نداشته باشد، گره به‌صورت عادی استفاده می‌شود.",
    ),
    "managedOptions": MessageLookupByLibrary.simpleMessage("گزینه‌های پیش‌فرض"),
    "managedOptionsDesc": m68,
    "managedRestoreTip": MessageLookupByLibrary.simpleMessage(
      "اسکریپت داخلی بازگردانی و همه اشتراک‌های ادغام‌شده دوباره ساخته شوند؟",
    ),
    "managedVersion": MessageLookupByLibrary.simpleMessage("اطلاعات نسخه"),
    "manualInput": MessageLookupByLibrary.simpleMessage("ورود دستی"),
    "manualRefreshIp": MessageLookupByLibrary.simpleMessage("دریافت مجدد IP"),
    "maximize": MessageLookupByLibrary.simpleMessage("بزرگ کردن"),
    "mediaBatchAll": MessageLookupByLibrary.simpleMessage("همهٔ نودها"),
    "mediaBatchAllDesc": MessageLookupByLibrary.simpleMessage(
      "همهٔ نودها به‌جز DIRECT",
    ),
    "mediaBatchGroup": MessageLookupByLibrary.simpleMessage("تست"),
    "mediaBatchNoNodes": MessageLookupByLibrary.simpleMessage(
      "نودی برای آزمون وجود ندارد",
    ),
    "mediaBatchScope": MessageLookupByLibrary.simpleMessage(
      "انتخاب محدودهٔ آزمون",
    ),
    "mediaBatchSummary": m69,
    "mediaBatchTest": MessageLookupByLibrary.simpleMessage("آزمون گروهی نودها"),
    "mediaUnlock": MessageLookupByLibrary.simpleMessage(
      "بازکردن قفل رسانه‌های جاری",
    ),
    "mediaUnlockColorfulIcons": MessageLookupByLibrary.simpleMessage(
      "نمایش آیکون‌های رنگی به‌صورت پیش‌فرض",
    ),
    "mediaUnlockColorfulIconsDesc": MessageLookupByLibrary.simpleMessage(
      "نمادهای سکوها را به‌جای تک‌رنگ، با رنگ‌های برند نشان دهید.",
    ),
    "mediaUnlockDisplaySettings": MessageLookupByLibrary.simpleMessage(
      "تنظیمات نمایش",
    ),
    "mediaUnlockExtraDetails": MessageLookupByLibrary.simpleMessage(
      "نمایش جزئیات بیشتر IP",
    ),
    "mediaUnlockExtraDetailsDesc": MessageLookupByLibrary.simpleMessage(
      "در نتایج برای هر سکو جزئیات بیشتری مانند منطقه و نوع IP نشان دهید.",
    ),
    "mediaUnlockFailed": MessageLookupByLibrary.simpleMessage(
      "بررسی ناموفق بود",
    ),
    "mediaUnlockMiscSettings": MessageLookupByLibrary.simpleMessage(
      "تنظیمات متفرقه",
    ),
    "mediaUnlockMoreStreamingPlatforms": MessageLookupByLibrary.simpleMessage(
      "موارد بیشتر آنلاک استریم",
    ),
    "mediaUnlockMoreStreamingPlatformsDesc":
        MessageLookupByLibrary.simpleMessage(
          "فهرست گسترده پخش جریانی را نیز افزون بر سکوهای رایج بررسی کنید.",
        ),
    "mediaUnlockPinnedSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "پین کردن حداکثر ۳ مورد در ویجت",
    ),
    "mediaUnlockProxyFailed": MessageLookupByLibrary.simpleMessage(
      "کانال بررسی اجرا نشد؛ در این دور چیزی بررسی نشد",
    ),
    "mediaUnlockRefreshByCategory": MessageLookupByLibrary.simpleMessage(
      "تازه‌سازی جزئی بر اساس دسته‌بندی فعلی",
    ),
    "mediaUnlockRefreshByCategoryDesc": MessageLookupByLibrary.simpleMessage(
      "به‌جای همه سکوها با هم، هر بار یک دسته را تازه‌سازی کنید.",
    ),
    "mediaUnlockRefreshOnNodeChange": MessageLookupByLibrary.simpleMessage(
      "به‌روزرسانی خودکار هنگام تغییر گره",
    ),
    "mediaUnlockRefreshOnNodeChangeDesc": MessageLookupByLibrary.simpleMessage(
      "وقتی گره انتخاب‌شده عوض شد، بررسی‌های بازگشایی را خودکار دوباره اجرا کنید.",
    ),
    "mediaUnlockRunAll": MessageLookupByLibrary.simpleMessage("بررسی همه"),
    "mediaUnlockSelectLimit": MessageLookupByLibrary.simpleMessage(
      "حداکثر می‌توانید ۳ مورد را انتخاب کنید",
    ),
    "mediaUnlockTitle": MessageLookupByLibrary.simpleMessage(
      "بازکردن قفل رسانه‌های جاری",
    ),
    "mediaUnlocked": MessageLookupByLibrary.simpleMessage("قفل‌گشایی شده"),
    "memoryAlreadyOptimal": MessageLookupByLibrary.simpleMessage(
      "حافظه از قبل بهینه است",
    ),
    "memoryAndRuntime": MessageLookupByLibrary.simpleMessage(
      "حافظه و زمان اجرا",
    ),
    "memoryFreed": m70,
    "memoryGcUnknown": MessageLookupByLibrary.simpleMessage(
      "پاک‌سازی حافظه اجرا شد اما نتیجه تأیید نشد",
    ),
    "memoryInfo": MessageLookupByLibrary.simpleMessage("اطلاعات حافظه"),
    "memoryInfoDesc": MessageLookupByLibrary.simpleMessage(
      "مقادیر حافظه نشان داده شده صرفاً مربوط به حافظه دینامیک هسته بوده و تمام حافظه برنامه نیست (جهت اطلاع).",
    ),
    "mergeProfile": MessageLookupByLibrary.simpleMessage("ادغام اشتراک‌ها"),
    "mergeProfileDesc": MessageLookupByLibrary.simpleMessage(
      "چند اشتراک را ادغام کنید و پیکربندی مسیریابی را یکجا مدیریت کنید",
    ),
    "mergeProfileUnavailable": MessageLookupByLibrary.simpleMessage(
      "برای ادغام حداقل دو پروفایل لازم است",
    ),
    "merged": MessageLookupByLibrary.simpleMessage("ادغام‌شده"),
    "mergedSubscriptionName": m71,
    "messageTest": MessageLookupByLibrary.simpleMessage("تست پیام"),
    "messageTestTip": MessageLookupByLibrary.simpleMessage(
      "این یک پیام تستی است.",
    ),
    "min": MessageLookupByLibrary.simpleMessage("حداقل"),
    "minimize": MessageLookupByLibrary.simpleMessage("کوچک کردن"),
    "minimizeOnExit": MessageLookupByLibrary.simpleMessage(
      "مینیمایز هنگام خروج",
    ),
    "minimizeOnExitDesc": MessageLookupByLibrary.simpleMessage(
      "تغییر رفتار پیش‌فرض بستن پنجره",
    ),
    "minutes": m72,
    "mixedPort": MessageLookupByLibrary.simpleMessage("پورت ترکیبی (Mixed)"),
    "mode": MessageLookupByLibrary.simpleMessage("حالت"),
    "modeDirectDesc": MessageLookupByLibrary.simpleMessage(
      "همه ترافیک را بدون هیچ پروکسی‌ای مستقیم بفرستید.",
    ),
    "modeExplicitApplyUncertain": m73,
    "modeExplicitNotApplied": MessageLookupByLibrary.simpleMessage(
      "حالت قوانین / قوانین صریح سیستم اعمال نشد: پروفایل فعالی وجود ندارد یا آماده‌سازی TUN در دسترس نیست.",
    ),
    "modeGlobalDesc": MessageLookupByLibrary.simpleMessage(
      "همه ترافیک را از گروه پروکسی انتخاب‌شده بفرستید.",
    ),
    "modeRuleDesc": MessageLookupByLibrary.simpleMessage(
      "مسیریابی با قوانین: هر اتصال از قانونی که با آن تطبیق می‌کند پیروی می‌کند.",
    ),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("تک‌رنگ"),
    "months": m74,
    "more": MessageLookupByLibrary.simpleMessage("بیشتر"),
    "moreIpInfo": MessageLookupByLibrary.simpleMessage("اطلاعات بیشتر IP"),
    "mrsCopyRawLink": MessageLookupByLibrary.simpleMessage(
      "کپی به‌صورت لینک GitHub Raw",
    ),
    "mrsCopyUrl": MessageLookupByLibrary.simpleMessage("کپی URL"),
    "mrsLookup": MessageLookupByLibrary.simpleMessage("جستجوی MRS"),
    "mrsLookupDesc": MessageLookupByLibrary.simpleMessage(
      "دامنه یا IP را وارد کنید تا ببینید در کدام مجموعه‌قوانین مسیریابی است و چرا سایتی از پروکسی می‌رود یا مستقیم",
    ),
    "mrsLookupDescShort": MessageLookupByLibrary.simpleMessage(
      "مجموعه‌قوانین دامنه",
    ),
    "mrsLookupHint": MessageLookupByLibrary.simpleMessage("دامنه یا IP"),
    "mrsMissing": MessageLookupByLibrary.simpleMessage(
      "BundleMRS داخلی پیدا نشد",
    ),
    "mrsNoMatch": MessageLookupByLibrary.simpleMessage(
      "هیچ مجموعه‌ای تطبیق نیافت",
    ),
    "mrsPrepareFailed": MessageLookupByLibrary.simpleMessage(
      "بارگذاری مجموعه‌قوانین داخلی ناموفق بود. برنامه را دوباره اجرا کنید و تلاش کنید.",
    ),
    "mrsReferenced": MessageLookupByLibrary.simpleMessage("در حال استفاده"),
    "mrsResolveDns": MessageLookupByLibrary.simpleMessage(
      "تفکیک دامنه با قوانین DNS",
    ),
    "mrsResolveDnsDesc": MessageLookupByLibrary.simpleMessage(
      "در حالت روشن، دامنه با تنظیمات فعلی DNS به IP تفکیک می‌شود و آن IP هم تطبیق داده می‌شود",
    ),
    "mrsRules": m75,
    "mrsTapAction": MessageLookupByLibrary.simpleMessage("عملکرد ضربه"),
    "mrsVia": m76,
    "mrsViewRules": MessageLookupByLibrary.simpleMessage("مشاهده فهرست قوانین"),
    "mtuCustomDesc": MessageLookupByLibrary.simpleMessage(
      "یک مقدار MTU را دستی وارد کنید.",
    ),
    "mtuJumboDesc": MessageLookupByLibrary.simpleMessage(
      "قاب‌های جامبو: بسته‌های کمتر، اما کل پیوند باید 9000 را پشتیبانی کند.",
    ),
    "mtuMediumDesc": MessageLookupByLibrary.simpleMessage(
      "MTU بزرگ‌تری که میان سربار و سازگاری تعادل برقرار می‌کند.",
    ),
    "name": MessageLookupByLibrary.simpleMessage("نام"),
    "nameSort": MessageLookupByLibrary.simpleMessage("مرتب‌سازی بر اساس نام"),
    "nameserver": MessageLookupByLibrary.simpleMessage("سرور نام (Nameserver)"),
    "nameserverDesc": MessageLookupByLibrary.simpleMessage("تحلیل دامنه‌ها"),
    "nameserverPolicy": MessageLookupByLibrary.simpleMessage("سیاست سرور نام"),
    "nameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "تعیین سیاست DNS برای دامنه‌ها",
    ),
    "natCopyResult": MessageLookupByLibrary.simpleMessage("کپی نتیجه"),
    "natDescBlocked": MessageLookupByLibrary.simpleMessage(
      "پاسخ STUN دریافت نشد؛ ممکن است UDP توسط فایروال، ISP یا نود خروجی مسدود شده باشد.",
    ),
    "natDescCone": MessageLookupByLibrary.simpleMessage(
      "بیشتر برنامه‌های P2P و بازی‌های آنلاین به‌درستی کار می‌کنند. این سرور نمی‌تواند دقیقاً مشخص کند کدام یک از NAT1 تا 3 است؛ برای نتیجهٔ دقیق‌تر سرور دیگری را امتحان کنید.",
    ),
    "natDescFullCone": MessageLookupByLibrary.simpleMessage(
      "NAT1: هر میزبان خارجی می‌تواند متصل شود؛ بهترین حالت برای P2P، بازی و تماس صوتی.",
    ),
    "natDescOpen": MessageLookupByLibrary.simpleMessage(
      "NAT وجود ندارد و دیگران مستقیم به شما دسترسی دارند؛ ایده‌آل برای P2P و بازی.",
    ),
    "natDescPortRestricted": MessageLookupByLibrary.simpleMessage(
      "NAT3: فقط همان آدرس و پورتی که با آن ارتباط گرفته‌اید پاسخ می‌دهد؛ برخی P2P و بازی‌ها به رله نیاز دارند.",
    ),
    "natDescRestricted": MessageLookupByLibrary.simpleMessage(
      "NAT2: فقط آدرس‌هایی که با آن‌ها ارتباط گرفته‌اید می‌توانند پاسخ دهند؛ بیشتر P2P و بازی‌ها کار می‌کنند.",
    ),
    "natDescSymmetric": MessageLookupByLibrary.simpleMessage(
      "NAT4: برای هر مقصد پورت متفاوتی نگاشت می‌شود؛ اتصال مستقیم P2P دشوار است و معمولاً رله لازم است.",
    ),
    "natDescUnknown": MessageLookupByLibrary.simpleMessage(
      "تعیین نوع NAT ممکن نشد.",
    ),
    "natErrorUnavailable": MessageLookupByLibrary.simpleMessage(
      "اتصال به سرور STUN ممکن نشد",
    ),
    "natErrorUnsupported": MessageLookupByLibrary.simpleMessage(
      "خروجی انتخاب‌شده از UDP پشتیبانی نمی‌کند",
    ),
    "natExternalIp": MessageLookupByLibrary.simpleMessage("IP خارجی"),
    "natExternalPort": MessageLookupByLibrary.simpleMessage("پورت خارجی"),
    "natFiltering": MessageLookupByLibrary.simpleMessage("رفتار فیلتر"),
    "natLocalIp": MessageLookupByLibrary.simpleMessage("IP محلی"),
    "natMapping": MessageLookupByLibrary.simpleMessage("رفتار نگاشت"),
    "natMappingAddress": MessageLookupByLibrary.simpleMessage("وابسته به آدرس"),
    "natMappingAddressPort": MessageLookupByLibrary.simpleMessage(
      "وابسته به آدرس و پورت",
    ),
    "natMappingDependent": MessageLookupByLibrary.simpleMessage(
      "وابسته به مقصد",
    ),
    "natMappingIndependent": MessageLookupByLibrary.simpleMessage(
      "مستقل از مقصد",
    ),
    "natPhaseBinding": MessageLookupByLibrary.simpleMessage("اتصال"),
    "natPhaseFiltering": MessageLookupByLibrary.simpleMessage("فیلتر"),
    "natPhaseMapping": MessageLookupByLibrary.simpleMessage("نگاشت"),
    "natPortPreserve": MessageLookupByLibrary.simpleMessage("حفظ پورت"),
    "natPreserved": MessageLookupByLibrary.simpleMessage("حفظ می‌شود"),
    "natProxyTip": MessageLookupByLibrary.simpleMessage(
      "هنگام استفاده از پروکسی، نتیجه مربوط به NAT سمت نود خروجی است، نه شبکه محلی شما.",
    ),
    "natRandomized": MessageLookupByLibrary.simpleMessage("تصادفی"),
    "natReady": MessageLookupByLibrary.simpleMessage(
      "برای شروع دکمه زیر را بزنید",
    ),
    "natResult": MessageLookupByLibrary.simpleMessage("نتیجه تشخیص"),
    "natRetest": MessageLookupByLibrary.simpleMessage("تشخیص مجدد"),
    "natServer": MessageLookupByLibrary.simpleMessage("سرور STUN"),
    "natServerCustom": MessageLookupByLibrary.simpleMessage("سرور سفارشی"),
    "natServerHint": MessageLookupByLibrary.simpleMessage(
      "میزبان:پورت، مثلاً stun.example.com:3478",
    ),
    "natServerInvalid": MessageLookupByLibrary.simpleMessage(
      "میزبان:پورت معتبر وارد کنید",
    ),
    "natStart": MessageLookupByLibrary.simpleMessage("شروع تشخیص"),
    "natTest": MessageLookupByLibrary.simpleMessage("تشخیص NAT"),
    "natTestDesc": MessageLookupByLibrary.simpleMessage(
      "نوع NAT شبکه شما را مشخص می‌کند؛ همین تعیین می‌کند بازی و P2P مستقیم وصل می‌شوند یا نه",
    ),
    "natTestDescShort": MessageLookupByLibrary.simpleMessage(
      "نوع NAT و اتصال UDP",
    ),
    "natType": MessageLookupByLibrary.simpleMessage("نوع NAT"),
    "natTypeBlocked": MessageLookupByLibrary.simpleMessage("UDP مسدود است"),
    "natTypeCone": MessageLookupByLibrary.simpleMessage("NAT مخروطی"),
    "natTypeFullCone": MessageLookupByLibrary.simpleMessage("NAT مخروطی کامل"),
    "natTypeOpen": MessageLookupByLibrary.simpleMessage("اتصال مستقیم عمومی"),
    "natTypePortRestricted": MessageLookupByLibrary.simpleMessage(
      "NAT مخروطی با محدودیت درگاه",
    ),
    "natTypeRestricted": MessageLookupByLibrary.simpleMessage(
      "NAT مخروطی محدود",
    ),
    "natTypeSymmetric": MessageLookupByLibrary.simpleMessage("NAT متقارن"),
    "natTypeUnknown": MessageLookupByLibrary.simpleMessage("نامشخص"),
    "navBarHapticFeedback": MessageLookupByLibrary.simpleMessage(
      "بازخورد حرکتی",
    ),
    "navBarHapticFeedbackDesc": MessageLookupByLibrary.simpleMessage(
      "انیمیشن و بازخورد لمسی نوار ناوبری پایین",
    ),
    "navConnections": MessageLookupByLibrary.simpleMessage("اتصالات"),
    "navHome": MessageLookupByLibrary.simpleMessage("داشبورد"),
    "navPalace": MessageLookupByLibrary.simpleMessage("تم"),
    "navTools": MessageLookupByLibrary.simpleMessage("ابزارها"),
    "network": MessageLookupByLibrary.simpleMessage("شبکه"),
    "networkDesc": MessageLookupByLibrary.simpleMessage("تغییر تنظیمات شبکه"),
    "networkDetection": MessageLookupByLibrary.simpleMessage("تست شبکه"),
    "networkErrorRetryLater": MessageLookupByLibrary.simpleMessage(
      "خطای شبکه، لطفاً بعداً دوباره امتحان کنید",
    ),
    "networkFix": MessageLookupByLibrary.simpleMessage("ترمیم شبکه"),
    "networkFixDesc": MessageLookupByLibrary.simpleMessage(
      "رفع مشکل آیکون کره زمین شبکه سیستم",
    ),
    "networkFixFailed": MessageLookupByLibrary.simpleMessage(
      "تنظیم تعمیر شبکه اعمال نشد. پیام اصلی زیر را باز کنید تا آن را ببینید یا کپی کنید.",
    ),
    "networkInterface": MessageLookupByLibrary.simpleMessage("رابط شبکه"),
    "networkMatch": MessageLookupByLibrary.simpleMessage("تطبیق شبکه"),
    "networkMatchHint": MessageLookupByLibrary.simpleMessage(
      "IP یا CIDR یا Gateway:IP/CIDR",
    ),
    "networkSpeed": MessageLookupByLibrary.simpleMessage("سرعت شبکه"),
    "networkSpeedNotification": MessageLookupByLibrary.simpleMessage(
      "اعلان سرعت",
    ),
    "networkSpeedNotificationDesc": MessageLookupByLibrary.simpleMessage(
      "نمایش سرعت شبکه و اشتراک در نوار اعلان",
    ),
    "networkType": MessageLookupByLibrary.simpleMessage("نوع شبکه"),
    "neutralScheme": MessageLookupByLibrary.simpleMessage("خنثی"),
    "newLogsCount": m77,
    "noAnimation": MessageLookupByLibrary.simpleMessage("پیش‌فرض"),
    "noBackupFileFound": MessageLookupByLibrary.simpleMessage(
      "فایل پشتیبان پیدا نشد",
    ),
    "noData": MessageLookupByLibrary.simpleMessage("داده‌ای موجود نیست"),
    "noHotKey": MessageLookupByLibrary.simpleMessage("بدون کلید میانبر"),
    "noIcon": MessageLookupByLibrary.simpleMessage("بدون آیکون"),
    "noImportableFiles": MessageLookupByLibrary.simpleMessage(
      "فایل پیکربندی قابل وارد کردنی پیدا نشد. پشتیبانی: فایل‌های غیرخالی .yaml، .yml، .json یا .txt.",
    ),
    "noInfo": MessageLookupByLibrary.simpleMessage("اطلاعاتی موجود نیست"),
    "noMatchedLogs": MessageLookupByLibrary.simpleMessage(
      "گزارشی مطابق فیلتر یافت نشد",
    ),
    "noMoreInfoDesc": MessageLookupByLibrary.simpleMessage(
      "اطلاعات بیشتری موجود نیست",
    ),
    "noNetwork": MessageLookupByLibrary.simpleMessage("بدون شبکه"),
    "noNetworkApp": MessageLookupByLibrary.simpleMessage(
      "برنامه‌های بدون شبکه",
    ),
    "noNodePrefix": MessageLookupByLibrary.simpleMessage("بدون پیشوند"),
    "noProxy": MessageLookupByLibrary.simpleMessage("بدون پروکسی"),
    "noProxyDesc": MessageLookupByLibrary.simpleMessage(
      "لطفاً یک پروفایل معتبر ایجاد یا اضافه کنید",
    ),
    "noResolve": MessageLookupByLibrary.simpleMessage("عدم تحلیل IP"),
    "noSettingsAvailable": MessageLookupByLibrary.simpleMessage(
      "تنظیماتی در دسترس نیست",
    ),
    "noStatusAvailable": MessageLookupByLibrary.simpleMessage(
      "وضعیتی یافت نشد",
    ),
    "noUsageData": MessageLookupByLibrary.simpleMessage("بدون آمار مصرف"),
    "node": MessageLookupByLibrary.simpleMessage("گره"),
    "nodeAdd": MessageLookupByLibrary.simpleMessage("افزودن گره"),
    "nodeClipboardDesc": MessageLookupByLibrary.simpleMessage(
      "پیوند اشتراک، Base64 و قطعه YAML پشتیبانی می‌شود",
    ),
    "nodeCopied": MessageLookupByLibrary.simpleMessage("کپی شد"),
    "nodeDefinition": MessageLookupByLibrary.simpleMessage("تعریف گره (YAML)"),
    "nodeExclusion": MessageLookupByLibrary.simpleMessage("استثنای نودها"),
    "nodeExclusionDesc": MessageLookupByLibrary.simpleMessage(
      "حذف نودهای مطابقت یافته با عبارت",
    ),
    "nodeExclusionPlaceholder": MessageLookupByLibrary.simpleMessage(
      "HK|ایران|🇮🇷",
    ),
    "nodeExportAll": MessageLookupByLibrary.simpleMessage("خروجی همه به YAML"),
    "nodeFileDesc": MessageLookupByLibrary.simpleMessage(
      "خواندن گره‌ها از فایل",
    ),
    "nodeFrontProxy": MessageLookupByLibrary.simpleMessage("پراکسی جلو"),
    "nodeFrontProxyHint": MessageLookupByLibrary.simpleMessage(
      "گره‌های فرود از این پراکسی یا گروه می‌گذرند؛ خالی یعنی مستقیم",
    ),
    "nodeImport": MessageLookupByLibrary.simpleMessage("وارد کردن گره‌ها"),
    "nodeImportClipboard": MessageLookupByLibrary.simpleMessage("از کلیپ‌بورد"),
    "nodeImportEmpty": MessageLookupByLibrary.simpleMessage(
      "گره معتبری یافت نشد",
    ),
    "nodeImportFile": MessageLookupByLibrary.simpleMessage("از فایل"),
    "nodeImportImage": MessageLookupByLibrary.simpleMessage("از تصویر QR"),
    "nodeImportNothing": MessageLookupByLibrary.simpleMessage(
      "گره‌ای برای وارد کردن یافت نشد",
    ),
    "nodeImportPaste": MessageLookupByLibrary.simpleMessage("چسباندن متن"),
    "nodeImportPasteHint": MessageLookupByLibrary.simpleMessage(
      "هر خط یک پیوند، یا Base64 یا YAML",
    ),
    "nodeImportResultDesc": m78,
    "nodeImportResultTitle": MessageLookupByLibrary.simpleMessage(
      "نتیجه وارد کردن",
    ),
    "nodeImportScan": MessageLookupByLibrary.simpleMessage("اسکن کد QR"),
    "nodeImportSkipped": m79,
    "nodeInvalidDefinition": MessageLookupByLibrary.simpleMessage(
      "گره کامل نیست: نام، نوع، سرور و پورت لازم است",
    ),
    "nodeLibrary": MessageLookupByLibrary.simpleMessage("کتابخانه گره‌ها"),
    "nodeLibraryEmpty": MessageLookupByLibrary.simpleMessage(
      "هنوز گره‌ای نیست. اولین گره را از + بالای صفحه وارد کنید",
    ),
    "nodeLibraryMountDesc": MessageLookupByLibrary.simpleMessage(
      "گره‌های تکی ذخیره‌شده، پراکسی‌های جلو و اشتراک‌گذاری",
    ),
    "nodeManualDesc": MessageLookupByLibrary.simpleMessage(
      "پیوندهای اشتراک‌گذاری، Base64 و YAML پشتیبانی می‌شوند",
    ),
    "nodeName": MessageLookupByLibrary.simpleMessage("نام گره"),
    "nodePrefix": MessageLookupByLibrary.simpleMessage("پیشوند گره"),
    "nodePrefixValue": m80,
    "nodeQrcodeDesc": MessageLookupByLibrary.simpleMessage(
      "اسکن کد QR اشتراک گره",
    ),
    "nodeRole": MessageLookupByLibrary.simpleMessage("کاربرد گره"),
    "nodeShareUri": MessageLookupByLibrary.simpleMessage("کپی پیوند گره"),
    "nodeShareYaml": MessageLookupByLibrary.simpleMessage("کپی YAML"),
    "nodeShareYamlOnly": MessageLookupByLibrary.simpleMessage(
      "این نوع گره فرم پیوند ندارد؛ کپی نشد. از YAML استفاده کنید",
    ),
    "nodeSwitchFailedRestored": MessageLookupByLibrary.simpleMessage(
      "جابه‌جایی گره ناموفق بود؛ گره قبلی بازگردانده شد. اشتراک را به‌روز کنید و دوباره جابه‌جا شوید.",
    ),
    "nodeTestFailed": MessageLookupByLibrary.simpleMessage("در دسترس نیست"),
    "nodesSort": MessageLookupByLibrary.simpleMessage("مرتب‌سازی گره‌ها"),
    "none": MessageLookupByLibrary.simpleMessage("هیچکدام"),
    "notRecommended": MessageLookupByLibrary.simpleMessage("توصیه نمی‌شود"),
    "notSelectedTip": MessageLookupByLibrary.simpleMessage(
      "گروه پروکسی فعلی قابل انتخاب نیست",
    ),
    "notUnlocked": MessageLookupByLibrary.simpleMessage("مسدود"),
    "notificationHighPriority": MessageLookupByLibrary.simpleMessage(
      "اولویت بالا",
    ),
    "notificationHighPriorityDesc": MessageLookupByLibrary.simpleMessage(
      "اعلان با اولویت بالا در پیش‌زمینه",
    ),
    "notificationHighPriorityTip": MessageLookupByLibrary.simpleMessage(
      "اعلان‌های با اولویت بالا می‌توانند مشکلات زنده نگه داشتن پس‌زمینه را در برخی سیستم‌ها کاهش دهند. اگر سرویس شما به درستی کار می‌کند، پیشنهاد می‌شود خاموش بماند. آیا فعال شود؟",
    ),
    "ntp": MessageLookupByLibrary.simpleMessage("همگام‌سازی زمان NTP"),
    "ntpDesc": MessageLookupByLibrary.simpleMessage(
      "استفاده از سرویس زمان NTP",
    ),
    "ntpInterval": MessageLookupByLibrary.simpleMessage("فاصله بروزرسانی"),
    "ntpPort": MessageLookupByLibrary.simpleMessage("پورت"),
    "ntpServer": MessageLookupByLibrary.simpleMessage("سرور"),
    "ntpStatus": MessageLookupByLibrary.simpleMessage("وضعیت"),
    "ntpStatusDesc": MessageLookupByLibrary.simpleMessage(
      "فعالسازی سرویس زمان NTP",
    ),
    "nullNodeDesc": MessageLookupByLibrary.simpleMessage(
      "گره‌ای وجود ندارد، ابتدا یک گره اضافه کنید",
    ),
    "nullProfileDesc": MessageLookupByLibrary.simpleMessage(
      "هیچ پروفایلی یافت نشد. لطفاً یکی اضافه کنید",
    ),
    "nullTip": m81,
    "nullUdpConnections": MessageLookupByLibrary.simpleMessage(
      "هیچ اتصال UDP وجود ندارد",
    ),
    "numberRangeInvalid": m82,
    "numberTip": m83,
    "officialChannel": MessageLookupByLibrary.simpleMessage("کانال رسمی"),
    "officialWebsite": MessageLookupByLibrary.simpleMessage("وب‌سایت رسمی"),
    "oneColumn": MessageLookupByLibrary.simpleMessage("۱ ستون"),
    "onlinePanel": MessageLookupByLibrary.simpleMessage("پنل آنلاین"),
    "onlyIcon": MessageLookupByLibrary.simpleMessage("فقط آیکون"),
    "onlyOtherApps": MessageLookupByLibrary.simpleMessage(
      "فقط برنامه‌های جانبی",
    ),
    "onlyShow": m84,
    "onlyStatisticsProxy": MessageLookupByLibrary.simpleMessage(
      "آمار ترافیک پروکسی",
    ),
    "onlyStatisticsProxyDesc": MessageLookupByLibrary.simpleMessage(
      "محاسبه ترافیک فقط برای پروکسی‌ها",
    ),
    "openDashboard": MessageLookupByLibrary.simpleMessage("باز کردن Zashboard"),
    "openRouterAdmin": MessageLookupByLibrary.simpleMessage("باز کردن گیت‌وی"),
    "openSettings": MessageLookupByLibrary.simpleMessage("باز کردن تنظیمات"),
    "operationFailedDetail": MessageLookupByLibrary.simpleMessage(
      "عملیات ناموفق بود و علت آن مشخص نشد. پیام اصلی زیر را باز کنید تا آن را ببینید یا کپی کنید.",
    ),
    "operatorOrAsn": MessageLookupByLibrary.simpleMessage("سازمان / ASN"),
    "options": MessageLookupByLibrary.simpleMessage("گزینه‌ها"),
    "organizationDomain": MessageLookupByLibrary.simpleMessage(
      "سازمان / دامنه",
    ),
    "other": MessageLookupByLibrary.simpleMessage("سایر"),
    "otherSettings": MessageLookupByLibrary.simpleMessage("ابزارهای پیشرفته"),
    "otherSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "تغییر تنظیمات ابزارهای پیشرفته",
    ),
    "outboundMode": MessageLookupByLibrary.simpleMessage("حالت خروجی"),
    "override": MessageLookupByLibrary.simpleMessage("اورراید"),
    "overrideDesc": MessageLookupByLibrary.simpleMessage(
      "اورراید تنظیمات پروکسی",
    ),
    "overrideDestination": MessageLookupByLibrary.simpleMessage(
      "جایگزینی آدرس مقصد",
    ),
    "overrideDestinationDesc": MessageLookupByLibrary.simpleMessage(
      "مسیریابی با دامنهٔ واقعی شناسایی‌شده",
    ),
    "overrideDns": MessageLookupByLibrary.simpleMessage("اورراید DNS"),
    "overrideDnsDesc": MessageLookupByLibrary.simpleMessage(
      "جایگزینی تنظیمات DNS پروفایل",
    ),
    "overrideExperimental": MessageLookupByLibrary.simpleMessage(
      "اورراید تنظیمات آزمایشی",
    ),
    "overrideExperimentalDesc": MessageLookupByLibrary.simpleMessage(
      "جایگزینی تنظیمات آزمایشی پروفایل",
    ),
    "overrideNtp": MessageLookupByLibrary.simpleMessage("اورراید NTP"),
    "overrideNtpDesc": MessageLookupByLibrary.simpleMessage(
      "جایگزینی تنظیمات NTP پروفایل",
    ),
    "overrideOriginRules": MessageLookupByLibrary.simpleMessage(
      "جایگزینی قوانین اصلی",
    ),
    "overrideSniffer": MessageLookupByLibrary.simpleMessage("اورراید Sniffer"),
    "overrideSnifferDesc": MessageLookupByLibrary.simpleMessage(
      "جایگزینی تنظیمات Sniffer پروفایل",
    ),
    "overrideTestUrl": MessageLookupByLibrary.simpleMessage(
      "جایگزینی آدرس تست",
    ),
    "overrideTunnel": MessageLookupByLibrary.simpleMessage("اورراید تونل"),
    "overrideTunnelDesc": MessageLookupByLibrary.simpleMessage(
      "جایگزینی تنظیمات تونل پروفایل",
    ),
    "packageListPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "مجوز رد شد. امکان دسترسی به لیست برنامه‌ها وجود ندارد.",
    ),
    "packageListPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "برای دسترسی به لیست برنامه‌ها مجوز لازم است. آیا موافقید؟",
    ),
    "palette": MessageLookupByLibrary.simpleMessage("پالت"),
    "parsePureIp": MessageLookupByLibrary.simpleMessage(
      "تحلیل اتصالات IP خالص",
    ),
    "parsePureIpDesc": MessageLookupByLibrary.simpleMessage(
      "شناسایی مقصد حتی فقط با IP",
    ),
    "password": MessageLookupByLibrary.simpleMessage("رمز عبور"),
    "paste": MessageLookupByLibrary.simpleMessage("جایگذاری"),
    "pianoWave": MessageLookupByLibrary.simpleMessage("موج پیانو"),
    "pin": MessageLookupByLibrary.simpleMessage("پین"),
    "pleaseBindWebDAV": MessageLookupByLibrary.simpleMessage(
      "لطفاً به WebDAV متصل شوید",
    ),
    "pleaseCloseSystemProxyFirst": MessageLookupByLibrary.simpleMessage(
      "لطفاً ابتدا پروکسی سیستم را غیرفعال کنید",
    ),
    "pleaseCloseTunFirst": MessageLookupByLibrary.simpleMessage(
      "لطفاً ابتدا حالت TUN را غیرفعال کنید",
    ),
    "pleaseEnterScriptName": MessageLookupByLibrary.simpleMessage(
      "لطفاً نام اسکریپت را وارد کنید",
    ),
    "pleaseInputAdminPassword": MessageLookupByLibrary.simpleMessage(
      "لطفاً رمز عبور Admin را وارد کنید",
    ),
    "pleaseUploadFile": MessageLookupByLibrary.simpleMessage(
      "لطفاً فایل را آپلود کنید",
    ),
    "pleaseUploadValidQrcode": MessageLookupByLibrary.simpleMessage(
      "لطفاً تصویر کد QR معتبری آپلود کنید",
    ),
    "port": MessageLookupByLibrary.simpleMessage("پورت"),
    "portConflictTip": MessageLookupByLibrary.simpleMessage(
      "لطفاً پورت غیرتکراری وارد کنید",
    ),
    "portTip": m85,
    "pouringHourGlass": MessageLookupByLibrary.simpleMessage("ساعت شنی روان"),
    "pouringHourGlassRefined": MessageLookupByLibrary.simpleMessage(
      "ساعت شنی ظریف",
    ),
    "powerSwitch": MessageLookupByLibrary.simpleMessage("کلید روشن/خاموش"),
    "preferH3Desc": MessageLookupByLibrary.simpleMessage(
      "اولویت استفاده از HTTP/3 در DoH",
    ),
    "pressKeyboard": MessageLookupByLibrary.simpleMessage(
      "لطفاً کلید را فشار دهید",
    ),
    "preview": MessageLookupByLibrary.simpleMessage("پیش‌نمایش"),
    "privacyCopyMasked": MessageLookupByLibrary.simpleMessage(
      "حالت حریم خصوصی روشن است — مقدار پوشیده کپی شد، نه مقدار اصلی.",
    ),
    "privacyMode": MessageLookupByLibrary.simpleMessage("حالت حریم خصوصی"),
    "privacyModeAlreadyOn": MessageLookupByLibrary.simpleMessage(
      "حالت حریم خصوصی از قبل روشن است — برای خاموش‌کردن روی نوار بالای صفحه بزنید.",
    ),
    "privacyModeDesc": MessageLookupByLibrary.simpleMessage(
      "پنهان‌کردن اطلاعات حساس برای اسکرین‌شات",
    ),
    "privacyModeOnBanner": MessageLookupByLibrary.simpleMessage(
      "حالت حریم خصوصی روشن است — نام‌ها و نشانی‌ها پنهان‌اند. برای خاموش‌کردن بزنید.",
    ),
    "privacyModeTitleHint": MessageLookupByLibrary.simpleMessage(
      "فشار طولانی یا کلیک راست برای ورود به حالت حریم خصوصی",
    ),
    "privacyPermInstallBody": MessageLookupByLibrary.simpleMessage(
      "این برنامه مجوز REQUEST_INSTALL_PACKAGES اندروید را فقط برای این اعلام می‌کند که وقتی به‌روزرسانی درون‌برنامه‌ای را انتخاب می‌کنید، بستهٔ به‌روزرسانی دانلودشده و تأییدشده را به نصب‌کنندهٔ سیستم تحویل دهد. هرگز چیزی را بی‌صدا نصب نمی‌کند: خود Android تأییدیه‌اش را نشان می‌دهد و می‌توانید رد کنید. هیچ بستهٔ دیگری با این مجوز نصب نمی‌شود.",
    ),
    "privacyPermInstallTitle": MessageLookupByLibrary.simpleMessage(
      "نصب به‌روزرسانی (Android)",
    ),
    "privacyPermLocalNetworkBody": MessageLookupByLibrary.simpleMessage(
      "این برنامه مجوز ACCESS_LOCAL_NETWORK اندروید را اعلام می‌کند تا هسته بتواند به دستگاه‌های شبکهٔ محلی خودتان برسد — برای نمونه روتر خانگی، NAS، چاپگر یا دستگاه دیگری در tailnet شما — وقتی قوانین شما آن ترافیک را مستقیم یا از ورودی داخلی Tailscale می‌فرستند. برای اسکن یا فهرست‌برداری از شبکهٔ شما به کار نمی‌رود و هیچ اطلاعاتی دربارهٔ دستگاه‌های محلی شما بارگذاری نمی‌شود یا در پشتیبان‌گیری‌ها و گزارش‌ها نوشته نمی‌شود.",
    ),
    "privacyPermLocalNetworkTitle": MessageLookupByLibrary.simpleMessage(
      "دسترسی به شبکهٔ محلی (Android)",
    ),
    "privacyPermissionsTitle": MessageLookupByLibrary.simpleMessage("مجوزها"),
    "privateIp": MessageLookupByLibrary.simpleMessage(
      "آدرس IP خصوصی / شبکه محلی",
    ),
    "process": MessageLookupByLibrary.simpleMessage("فرایند"),
    "processPath": MessageLookupByLibrary.simpleMessage("مسیر فرآیند"),
    "processPriorityFailed": MessageLookupByLibrary.simpleMessage(
      "تنظیم اولویت فرایند ناموفق بود. پیام اصلی زیر را باز کنید تا آن را ببینید یا کپی کنید.",
    ),
    "profile": MessageLookupByLibrary.simpleMessage("پروفایل"),
    "profileAndRules": MessageLookupByLibrary.simpleMessage("پروفایل و قوانین"),
    "profileAutoUpdateFailed": m86,
    "profileAutoUpdateFailedMore": m87,
    "profileAutoUpdateIntervalInvalidValidationDesc":
        MessageLookupByLibrary.simpleMessage(
          "لطفاً فرمت زمان معتبری وارد کنید",
        ),
    "profileAutoUpdateIntervalNullValidationDesc":
        MessageLookupByLibrary.simpleMessage("لطفاً فاصله زمانی را وارد کنید"),
    "profileCurrent": MessageLookupByLibrary.simpleMessage("فعلی"),
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "پروفایل تغییر یافته است. آیا بروزرسانی خودکار غیرفعال شود؟",
    ),
    "profileImportFailed": m88,
    "profileManage": MessageLookupByLibrary.simpleMessage("مدیریت پروفایل"),
    "profileNameNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "لطفاً نام پروفایل را وارد کنید",
    ),
    "profileParseErrorDesc": MessageLookupByLibrary.simpleMessage(
      "پروفایل قابل خواندن نیست. ممکن است محتوای آن آسیب دیده یا قالبش پشتیبانی نشود؛ آن را دوباره وارد کنید یا نسخه تازه‌ای از ارائه‌دهنده بگیرید.",
    ),
    "profileSwitchFailedReason": m89,
    "profileSwitchFailedRollbackReason": m90,
    "profileSwitchMode": MessageLookupByLibrary.simpleMessage(
      "تغییر پیکربندی شبکه",
    ),
    "profileSyncSummary": m91,
    "profileSyncSummaryWithFailures": m92,
    "profileUpdateFailed": m93,
    "profileUrlInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "یک URL کامل که با http:// یا https:// شروع شود وارد کنید.",
    ),
    "profileUrlNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "لطفاً آدرس URL را وارد کنید",
    ),
    "profiles": MessageLookupByLibrary.simpleMessage("پروفایل‌ها"),
    "profilesSort": MessageLookupByLibrary.simpleMessage(
      "مرتب‌سازی پروفایل‌ها",
    ),
    "progress": MessageLookupByLibrary.simpleMessage("پردازش"),
    "project": MessageLookupByLibrary.simpleMessage("پروژه"),
    "projectLinks": MessageLookupByLibrary.simpleMessage("پیوندهای پروژه"),
    "providerSideLoadEmpty": MessageLookupByLibrary.simpleMessage(
      "فایل انتخاب‌شده خالی است؛ چیزی بارگذاری نشد",
    ),
    "providerSideLoadSeeded": m94,
    "providerSideLoaded": m95,
    "providerUpdated": m96,
    "providerVerifiedLatest": m97,
    "providers": MessageLookupByLibrary.simpleMessage("ارائه‌دهندگان"),
    "providersCount": m98,
    "providersNoneToUpdate": MessageLookupByLibrary.simpleMessage(
      "ارائه‌دهنده‌ای برای به‌روزرسانی نیست",
    ),
    "providersNoneToUpdateProxy": MessageLookupByLibrary.simpleMessage(
      "مجموعه پروکسی برای به‌روزرسانی نیست",
    ),
    "providersNoneToUpdateRule": MessageLookupByLibrary.simpleMessage(
      "مجموعه قانونی برای به‌روزرسانی نیست",
    ),
    "providersUpdated": m99,
    "providersUpdatedProxy": m100,
    "providersUpdatedRule": m101,
    "providersUpdatedVerified": m102,
    "providersUpdatedVerifiedProxy": m103,
    "providersUpdatedVerifiedRule": m104,
    "providersVerified": m105,
    "providersVerifiedProxy": m106,
    "providersVerifiedRule": m107,
    "provinceAndCity": MessageLookupByLibrary.simpleMessage("استان / شهر"),
    "proxies": MessageLookupByLibrary.simpleMessage("پروکسی‌ها"),
    "proxiesCount": MessageLookupByLibrary.simpleMessage("گره‌های پروکسی"),
    "proxiesGuideTitle": MessageLookupByLibrary.simpleMessage("راهنمای پروکسی"),
    "proxiesSetting": MessageLookupByLibrary.simpleMessage("تنظیمات پروکسی"),
    "proxy": MessageLookupByLibrary.simpleMessage("پروکسی"),
    "proxyChains": MessageLookupByLibrary.simpleMessage("زنجیره پروکسی"),
    "proxyGroup": MessageLookupByLibrary.simpleMessage("گروه پروکسی"),
    "proxyGroupsCount": MessageLookupByLibrary.simpleMessage("گروه‌های پروکسی"),
    "proxyNameserver": MessageLookupByLibrary.simpleMessage("DNS پروکسی"),
    "proxyNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "تحلیل دامنه‌های پروکسی",
    ),
    "proxyPort": MessageLookupByLibrary.simpleMessage("پورت پروکسی"),
    "proxyPortDesc": MessageLookupByLibrary.simpleMessage(
      "تنظیم پورت گوش به زنگ Clash",
    ),
    "proxyProviderNodes": MessageLookupByLibrary.simpleMessage(
      "گره‌های ارائه‌دهنده",
    ),
    "proxyProviders": MessageLookupByLibrary.simpleMessage(
      "ارائه‌دهندگان پروکسی",
    ),
    "proxyProvidersCount": MessageLookupByLibrary.simpleMessage(
      "مجموعه پروکسی",
    ),
    "proxyTraffic": MessageLookupByLibrary.simpleMessage("ترافیک پروکسی"),
    "pulse": MessageLookupByLibrary.simpleMessage("پالس"),
    "pulsingGrid": MessageLookupByLibrary.simpleMessage("شبکه تپنده"),
    "pumpingHeart": MessageLookupByLibrary.simpleMessage("قلب تپنده"),
    "pureBlackMode": MessageLookupByLibrary.simpleMessage("حالت مشکی خالص"),
    "pureBlackModeDesc": MessageLookupByLibrary.simpleMessage(
      "پس‌زمینه مشکی خالص در حالت تیره",
    ),
    "qrcode": MessageLookupByLibrary.simpleMessage("کد QR"),
    "qrcodeDesc": MessageLookupByLibrary.simpleMessage(
      "اسکن کد QR برای وارد کردن پروفایل",
    ),
    "quicGoDisableEcn": MessageLookupByLibrary.simpleMessage(
      "غیرفعال‌سازی QUIC ECN",
    ),
    "quicGoDisableEcnDesc": MessageLookupByLibrary.simpleMessage(
      "QUIC بدون نشانهٔ ازدحام",
    ),
    "quicGoDisableGso": MessageLookupByLibrary.simpleMessage(
      "غیرفعال‌سازی QUIC GSO",
    ),
    "quicGoDisableGsoDesc": MessageLookupByLibrary.simpleMessage(
      "QUIC بدون تخلیهٔ قطعه‌بندی",
    ),
    "quicPortSniffer": MessageLookupByLibrary.simpleMessage("اسنیف پورت QUIC"),
    "quickResponse": MessageLookupByLibrary.simpleMessage("پاسخ سریع"),
    "quickResponseDesc": MessageLookupByLibrary.simpleMessage(
      "قطع فوری اتصال‌ها هنگام تغییر شبکه یا نود",
    ),
    "rainbowScheme": MessageLookupByLibrary.simpleMessage("رنگین‌کمان"),
    "realTimeSpeed": MessageLookupByLibrary.simpleMessage("سرعت لحظه‌ای"),
    "reclaimableMemory": MessageLookupByLibrary.simpleMessage("قابل بازیافت"),
    "recordDelayHistory": MessageLookupByLibrary.simpleMessage(
      "ثبت تاریخچهٔ تأخیر",
    ),
    "recordDelayHistoryDesc": MessageLookupByLibrary.simpleMessage(
      "نتایج ۷ روز گذشته فقط روی همین دستگاه نگه داشته شود",
    ),
    "recovery": MessageLookupByLibrary.simpleMessage("بازیابی"),
    "recoveryAll": MessageLookupByLibrary.simpleMessage("بازیابی تمام داده‌ها"),
    "recoveryDecryptedTip": MessageLookupByLibrary.simpleMessage(
      "با رمز عبور فعلی رمزگشایی و بازیابی شد",
    ),
    "recoveryProfiles": MessageLookupByLibrary.simpleMessage(
      "فقط بازیابی پروفایل‌ها",
    ),
    "recoveryStrategy": MessageLookupByLibrary.simpleMessage(
      "استراتژی بازیابی",
    ),
    "recoveryStrategyCompatibleDesc": MessageLookupByLibrary.simpleMessage(
      "پشتیبان را در داده‌های کنونی ادغام کنید و آنچه را می‌شود نگه داشت نگه دارید.",
    ),
    "recoveryStrategyDesc_compatible": MessageLookupByLibrary.simpleMessage(
      "حفظ موارد موجود و ادغام بر اساس شناسه",
    ),
    "recoveryStrategyDesc_override": MessageLookupByLibrary.simpleMessage(
      "پاکسازی موارد فعلی و جایگزینی با پشتیبان",
    ),
    "recoveryStrategyOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "داده‌های کنونی را به‌طور کامل با پشتیبان جایگزین کنید.",
    ),
    "recoveryStrategy_compatible": MessageLookupByLibrary.simpleMessage(
      "سازگار",
    ),
    "recoveryStrategy_override": MessageLookupByLibrary.simpleMessage(
      "جایگزینی",
    ),
    "recoverySuccess": MessageLookupByLibrary.simpleMessage(
      "بازیابی با موفقیت انجام شد",
    ),
    "redirPort": MessageLookupByLibrary.simpleMessage("پورت Redir"),
    "redo": MessageLookupByLibrary.simpleMessage("انجام مجدد"),
    "refreshAppList": MessageLookupByLibrary.simpleMessage(
      "بروزرسانی لیست برنامه‌ها",
    ),
    "refreshAppListConfirm": MessageLookupByLibrary.simpleMessage(
      "آیا لیست برنامه‌ها بروزرسانی شود؟",
    ),
    "regExp": MessageLookupByLibrary.simpleMessage("عبارت باقاعده (RegEx)"),
    "regenerate": MessageLookupByLibrary.simpleMessage("ساخت دوباره"),
    "regexInvalid": MessageLookupByLibrary.simpleMessage(
      "قالب عبارت باقاعده نامعتبر است",
    ),
    "regionGroups": MessageLookupByLibrary.simpleMessage("گروه‌های منطقه‌ای"),
    "regionGroupsTip": MessageLookupByLibrary.simpleMessage(
      "منطقه‌هایی که گره منطبق ندارند ساخته نمی‌شوند؛ گره‌هایی که با هیچ منطقه‌ای منطبق نیستند به 其他节点 (سایر گره‌ها) می‌روند",
    ),
    "regionName": MessageLookupByLibrary.simpleMessage("نام منطقه"),
    "regionRegex": MessageLookupByLibrary.simpleMessage("عبارت باقاعده منطبق"),
    "registerWarp": MessageLookupByLibrary.simpleMessage("ثبت Cloudflare WARP"),
    "registerWarpDesc": MessageLookupByLibrary.simpleMessage(
      "ایجاد گره خروجی WireGuard",
    ),
    "registerWarpFailed": MessageLookupByLibrary.simpleMessage(
      "ثبت WARP ناموفق بود",
    ),
    "registerWarpTip": m108,
    "regularNode": MessageLookupByLibrary.simpleMessage("گره عادی"),
    "regularNodeDesc": MessageLookupByLibrary.simpleMessage(
      "مستقیماً متصل و به گروه‌های پراکسی انتخاب‌شده افزوده می‌شود",
    ),
    "reject": MessageLookupByLibrary.simpleMessage("مسدود کردن"),
    "relatedSettings": MessageLookupByLibrary.simpleMessage("تنظیمات مرتبط"),
    "remainingTraffic": MessageLookupByLibrary.simpleMessage("باقی‌مانده"),
    "remote": MessageLookupByLibrary.simpleMessage("از راه دور"),
    "remoteBackupDesc": MessageLookupByLibrary.simpleMessage(
      "پشتیبان‌گیری داده‌ها روی WebDAV",
    ),
    "remoteDestination": MessageLookupByLibrary.simpleMessage(
      "مقصد از راه دور",
    ),
    "remoteRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "بازیابی داده‌ها از WebDAV",
    ),
    "remove": MessageLookupByLibrary.simpleMessage("حذف"),
    "rename": MessageLookupByLibrary.simpleMessage("تغییر نام"),
    "replace": MessageLookupByLibrary.simpleMessage("جایگزینی"),
    "replaceAll": MessageLookupByLibrary.simpleMessage("جایگزینی همه"),
    "request": MessageLookupByLibrary.simpleMessage("درخواست"),
    "reset": MessageLookupByLibrary.simpleMessage("بازنشانی"),
    "resetIconCache": MessageLookupByLibrary.simpleMessage(
      "بازنشانی حافظه پنهان آیکون‌ها",
    ),
    "resetIconCacheDesc": MessageLookupByLibrary.simpleMessage(
      "حافظه پنهان محلی آیکون‌ها بازنشانی شود؟ این کار ایمن است، زیرا برنامه دوباره آن‌ها را به‌طور خودکار از پیوندهای راه دور دریافت می‌کند.",
    ),
    "resetTip": MessageLookupByLibrary.simpleMessage(
      "آیا از بازنشانی اطمینان دارید؟",
    ),
    "resizeTile": MessageLookupByLibrary.simpleMessage("تغییر اندازه کاشی"),
    "resourceBundled": MessageLookupByLibrary.simpleMessage("همراه برنامه"),
    "resourceChannel": MessageLookupByLibrary.simpleMessage("کانال"),
    "resources": MessageLookupByLibrary.simpleMessage("منابع خارجی"),
    "resourcesDesc": MessageLookupByLibrary.simpleMessage(
      "مشاهده منابع خارجی یا مجموعه قوانین",
    ),
    "respectRules": MessageLookupByLibrary.simpleMessage("پیروی از قوانین"),
    "respectRulesDesc": MessageLookupByLibrary.simpleMessage(
      "DNS هم از قواعد مسیریابی پیروی می‌کند",
    ),
    "restart": MessageLookupByLibrary.simpleMessage("راه‌اندازی مجدد"),
    "restartApp": MessageLookupByLibrary.simpleMessage(
      "راه‌اندازی مجدد برنامه",
    ),
    "restartCoreDesc": MessageLookupByLibrary.simpleMessage(
      "آیا هسته به صورت دستی راه‌اندازی مجدد شود؟",
    ),
    "restartCoreFailedSolution": MessageLookupByLibrary.simpleMessage(
      "راه‌حل: چند ثانیه صبر کنید و دوباره تلاش کنید؛ اگر تکرار شد، برنامه را کاملاً ببندید و دوباره باز کنید؛ اگر باز هم نشد، از این پیام عکس بفرستید.",
    ),
    "restartCoreTitle": MessageLookupByLibrary.simpleMessage(
      "راه‌اندازی مجدد هسته",
    ),
    "restartTip": MessageLookupByLibrary.simpleMessage(
      "تغییرات پس از راه‌اندازی مجدد TUN اعمال می‌شود",
    ),
    "restore": MessageLookupByLibrary.simpleMessage("بازیابی"),
    "restoreBundled": MessageLookupByLibrary.simpleMessage(
      "بازگردانی نسخه داخلی",
    ),
    "restoreDefaults": MessageLookupByLibrary.simpleMessage(
      "بازگردانی پیش‌فرض‌ها",
    ),
    "restoreInProgress": MessageLookupByLibrary.simpleMessage(
      "بازیابی دیگری در حال انجام است. لطفاً تا پایان آن صبر کنید.",
    ),
    "restoreStageApplying": MessageLookupByLibrary.simpleMessage(
      "در حال اعمال نسخه پشتیبان، برنامه را باز نگه دارید…",
    ),
    "restoreStageDecrypting": MessageLookupByLibrary.simpleMessage(
      "در حال رمزگشایی و خواندن نسخه پشتیبان…",
    ),
    "restoreStageDownloading": m109,
    "restoreStageListing": MessageLookupByLibrary.simpleMessage(
      "در حال دریافت فهرست نسخه‌های پشتیبان از سرور…",
    ),
    "retry": MessageLookupByLibrary.simpleMessage("تلاش مجدد"),
    "rightClickBehavior": MessageLookupByLibrary.simpleMessage("کلیک راست"),
    "ring": MessageLookupByLibrary.simpleMessage("حلقه"),
    "ripple": MessageLookupByLibrary.simpleMessage("موج آب"),
    "rootDaemonWatch": MessageLookupByLibrary.simpleMessage("نگهبان قوانین"),
    "rootDaemonWatchDesc": MessageLookupByLibrary.simpleMessage(
      "تا وقتی یک حالت روت در حال اجراست، هنگام تغییر نشانی‌ها یا رابط‌های اشتراک اینترنت قوانینش را دوباره اعمال کنید و پس از خرابی باقی‌مانده‌ها را پاک کنید.",
    ),
    "rootEbpfHelp": MessageLookupByLibrary.simpleMessage(
      "این هسته eBPF را ارائه نمی‌کند، پس BPF2SOCKS نمی‌تواند اجرا شود. حالت روت دیگری برگزینید، یا از هسته‌ای با eBPF فعال استفاده کنید.",
    ),
    "rootGuide": MessageLookupByLibrary.simpleMessage("راهنمای کار"),
    "rootGuideNotes": MessageLookupByLibrary.simpleMessage("یادداشت‌ها"),
    "rootGuidePrereq": MessageLookupByLibrary.simpleMessage("پیش‌نیازها"),
    "rootGuideScenes": MessageLookupByLibrary.simpleMessage("زمان استفاده"),
    "rootGuideSteps": MessageLookupByLibrary.simpleMessage(
      "نحوه فعال‌کردن و جابه‌جایی",
    ),
    "rootGuideTroubles": MessageLookupByLibrary.simpleMessage("عیب‌یابی"),
    "rootNoRootHelp": MessageLookupByLibrary.simpleMessage(
      "دسترسی روت نیست: در مدیر روت خود (Magisk، KernelSU یا APatch) به این برنامه حقوق سوپریوزر بدهید، سپس دوباره تلاش کنید.",
    ),
    "rootStatusEbpfNo": MessageLookupByLibrary.simpleMessage(
      "eBPF: پشتیبانی نمی‌شود",
    ),
    "rootStatusEbpfOk": MessageLookupByLibrary.simpleMessage(
      "eBPF: پشتیبانی می‌شود",
    ),
    "rootStatusNoRoot": MessageLookupByLibrary.simpleMessage(
      "دسترسی روت: در دسترس نیست",
    ),
    "rootStatusRooted": MessageLookupByLibrary.simpleMessage(
      "دسترسی روت: داده شده است",
    ),
    "rotatingCircle": MessageLookupByLibrary.simpleMessage("چرخش تک‌دایره"),
    "rotatingPlain": MessageLookupByLibrary.simpleMessage("صفحه چرخان"),
    "routeAddCount": m110,
    "routeCategoryAi": MessageLookupByLibrary.simpleMessage("هوش مصنوعی"),
    "routeCategoryDeveloper": MessageLookupByLibrary.simpleMessage(
      "ابزار توسعه",
    ),
    "routeCategoryFinance": MessageLookupByLibrary.simpleMessage(
      "مالی و پرداخت",
    ),
    "routeCategoryGaming": MessageLookupByLibrary.simpleMessage("بازی"),
    "routeCategorySocial": MessageLookupByLibrary.simpleMessage(
      "شبکه‌های اجتماعی",
    ),
    "routeCategoryStreaming": MessageLookupByLibrary.simpleMessage("استریم"),
    "routeCategoryTech": MessageLookupByLibrary.simpleMessage("فناوری"),
    "routeNameInvalid": MessageLookupByLibrary.simpleMessage(
      "نام نمی‌تواند شامل ویرگول یا شکست خط باشد",
    ),
    "routeRemoveCount": m111,
    "routeTarget": MessageLookupByLibrary.simpleMessage("خروجی پیش‌فرض"),
    "routeTrace": MessageLookupByLibrary.simpleMessage("ردیابی مسیر"),
    "routeTraceChain": MessageLookupByLibrary.simpleMessage("زنجیره پروکسی"),
    "routeTraceCheckedRules": MessageLookupByLibrary.simpleMessage(
      "قوانین بررسی‌شده",
    ),
    "routeTraceDesc": MessageLookupByLibrary.simpleMessage(
      "مسیر یک دامنه را در برنامه دنبال می‌کند: چطور تبدیل می‌شود، به کدام قانون می‌خورد و سرانجام از پروکسی می‌رود یا مستقیم",
    ),
    "routeTraceDescShort": MessageLookupByLibrary.simpleMessage(
      "حل و مسیریابی دامنه",
    ),
    "routeTraceDns": MessageLookupByLibrary.simpleMessage("تفکیک DNS"),
    "routeTraceDnsBy": m112,
    "routeTraceDnsIp": MessageLookupByLibrary.simpleMessage(
      "هدف IP است و نیازی به تفکیک نیست",
    ),
    "routeTraceDnsSkipped": MessageLookupByLibrary.simpleMessage(
      "در حین تطبیق نیازی به تفکیک IP نبود",
    ),
    "routeTraceFinal": MessageLookupByLibrary.simpleMessage("خروجی نهایی"),
    "routeTraceHint": MessageLookupByLibrary.simpleMessage("دامنه، IP یا آدرس"),
    "routeTraceHostsHit": m113,
    "routeTraceInput": MessageLookupByLibrary.simpleMessage("هدف"),
    "routeTraceModeDirect": MessageLookupByLibrary.simpleMessage(
      "حالت مستقیم: همه ترافیک مستقیم",
    ),
    "routeTraceModeGlobal": MessageLookupByLibrary.simpleMessage(
      "حالت سراسری: همه ترافیک از GLOBAL",
    ),
    "routeTraceNoMatch": MessageLookupByLibrary.simpleMessage(
      "هیچ قانونی تطبیق نیافت؛ DIRECT استفاده می‌شود",
    ),
    "routeTraceRules": MessageLookupByLibrary.simpleMessage("تطبیق قوانین"),
    "routeTraceRulesSummary": m114,
    "routeTraceRulesTotal": m115,
    "routeTraceSkipMissing": MessageLookupByLibrary.simpleMessage(
      "رد شد؛ مقصد پیدا نشد",
    ),
    "routeTraceSkipPass": MessageLookupByLibrary.simpleMessage(
      "رد شده با PASS",
    ),
    "routeTraceSkipUdp": MessageLookupByLibrary.simpleMessage(
      "رد شد؛ UDP پشتیبانی نمی‌شود",
    ),
    "routeTraceStopped": MessageLookupByLibrary.simpleMessage(
      "پروکسی اجرا نیست؛ ردیابی مسیر ممکن نیست",
    ),
    "routeTraceTrigger": MessageLookupByLibrary.simpleMessage("آغاز تفکیک DNS"),
    "routeTraceTruncated": MessageLookupByLibrary.simpleMessage(
      "فقط ۳۰۰۰ مورد نخست نمایش داده می‌شود",
    ),
    "routeTraceUdpUnsupported": MessageLookupByLibrary.simpleMessage(
      "این خروجی از UDP پشتیبانی نمی‌کند",
    ),
    "routeTraceViewRules": MessageLookupByLibrary.simpleMessage(
      "نمایش قوانین بررسی‌شده",
    ),
    "rule": MessageLookupByLibrary.simpleMessage("قوانین"),
    "ruleAdded": MessageLookupByLibrary.simpleMessage(
      "قاعده افزوده و اعمال شد",
    ),
    "ruleAlreadyExists": MessageLookupByLibrary.simpleMessage(
      "این قاعده از پیش هست",
    ),
    "ruleCount": m116,
    "ruleCountIncluded": m117,
    "ruleDescAnd": MessageLookupByLibrary.simpleMessage(
      "همه زیرشرط‌ها باید تطبیق یابند: ((A),(B)).",
    ),
    "ruleDescDomain": MessageLookupByLibrary.simpleMessage(
      "فقط همین دامنه کامل را تطبیق می‌دهد.",
    ),
    "ruleDescDomainKeyword": MessageLookupByLibrary.simpleMessage(
      "دامنه‌های حاوی این متن را تطبیق می‌دهد.",
    ),
    "ruleDescDomainRegex": MessageLookupByLibrary.simpleMessage(
      "دامنه‌ها را با عبارت باقاعده تطبیق می‌دهد.",
    ),
    "ruleDescDomainSuffix": MessageLookupByLibrary.simpleMessage(
      "این دامنه و همه زیردامنه‌های آن را تطبیق می‌دهد.",
    ),
    "ruleDescDscp": MessageLookupByLibrary.simpleMessage(
      "مقدار DSCP را تطبیق می‌دهد.",
    ),
    "ruleDescDstPort": MessageLookupByLibrary.simpleMessage(
      "پورت مقصد را تطبیق می‌دهد.",
    ),
    "ruleDescGeoip": MessageLookupByLibrary.simpleMessage(
      "کد کشور/منطقه آی‌پی مقصد را تطبیق می‌دهد.",
    ),
    "ruleDescGeosite": MessageLookupByLibrary.simpleMessage(
      "دسته GeoSite مانند cn یا google را تطبیق می‌دهد.",
    ),
    "ruleDescInName": MessageLookupByLibrary.simpleMessage(
      "نام ورودی را تطبیق می‌دهد.",
    ),
    "ruleDescInPort": MessageLookupByLibrary.simpleMessage(
      "پورت ورودی (شنود) را تطبیق می‌دهد.",
    ),
    "ruleDescInType": MessageLookupByLibrary.simpleMessage(
      "نوع ورودی مانند SOCKS یا TUN را تطبیق می‌دهد.",
    ),
    "ruleDescInUser": MessageLookupByLibrary.simpleMessage(
      "نام کاربر ورودی را تطبیق می‌دهد.",
    ),
    "ruleDescIpAsn": MessageLookupByLibrary.simpleMessage(
      "شماره ASN آی‌پی مقصد را تطبیق می‌دهد.",
    ),
    "ruleDescIpCidr": MessageLookupByLibrary.simpleMessage(
      "بازه IPv4 مانند 203.0.113.0/24 را تطبیق می‌دهد.",
    ),
    "ruleDescIpCidr6": MessageLookupByLibrary.simpleMessage(
      "بازه IPv6 مانند 2001:db8::/32 را تطبیق می‌دهد.",
    ),
    "ruleDescIpSuffix": MessageLookupByLibrary.simpleMessage(
      "IPهای پایان‌یافته با این پسوند را تطبیق می‌دهد.",
    ),
    "ruleDescMatch": MessageLookupByLibrary.simpleMessage(
      "همه موارد دیگر را تطبیق می‌دهد (پشتیبان نهایی).",
    ),
    "ruleDescNetwork": MessageLookupByLibrary.simpleMessage(
      "نوع شبکه tcp یا udp را تطبیق می‌دهد.",
    ),
    "ruleDescNot": MessageLookupByLibrary.simpleMessage(
      "زیرشرط نباید تطبیق یابد: ((A)).",
    ),
    "ruleDescOr": MessageLookupByLibrary.simpleMessage(
      "هر زیرشرطی تطبیق یابد: ((A),(B)).",
    ),
    "ruleDescProcessName": MessageLookupByLibrary.simpleMessage(
      "نام فرایند (برنامه) را تطبیق می‌دهد.",
    ),
    "ruleDescProcessNameRegex": MessageLookupByLibrary.simpleMessage(
      "نام فرایند را با عبارت باقاعده تطبیق می‌دهد.",
    ),
    "ruleDescProcessPath": MessageLookupByLibrary.simpleMessage(
      "مسیر کامل فرایند را تطبیق می‌دهد.",
    ),
    "ruleDescProcessPathRegex": MessageLookupByLibrary.simpleMessage(
      "مسیر فرایند را با عبارت باقاعده تطبیق می‌دهد.",
    ),
    "ruleDescRuleSet": MessageLookupByLibrary.simpleMessage(
      "ارائه‌دهنده قانون (مجموعه قانون) را تطبیق می‌دهد.",
    ),
    "ruleDescSrcGeoip": MessageLookupByLibrary.simpleMessage(
      "کد کشور/منطقه آی‌پی مبدأ را تطبیق می‌دهد.",
    ),
    "ruleDescSrcIpAsn": MessageLookupByLibrary.simpleMessage(
      "شماره ASN آی‌پی مبدأ را تطبیق می‌دهد.",
    ),
    "ruleDescSrcIpCidr": MessageLookupByLibrary.simpleMessage(
      "بازه آی‌پی مبدأ را تطبیق می‌دهد.",
    ),
    "ruleDescSrcIpSuffix": MessageLookupByLibrary.simpleMessage(
      "آی‌پی‌های مبدأ با این پسوند را تطبیق می‌دهد.",
    ),
    "ruleDescSrcPort": MessageLookupByLibrary.simpleMessage(
      "پورت مبدأ را تطبیق می‌دهد.",
    ),
    "ruleDescSubRule": MessageLookupByLibrary.simpleMessage(
      "ترافیک منطبق را به مجموعه زیرقانون می‌سپارد.",
    ),
    "ruleDescUid": MessageLookupByLibrary.simpleMessage(
      "شناسه کاربر برنامه (UID) را تطبیق می‌دهد.",
    ),
    "ruleDirectConfirmAction": MessageLookupByLibrary.simpleMessage(
      "باز هم مستقیم",
    ),
    "ruleDirectConsequence": MessageLookupByLibrary.simpleMessage(
      "اتصال مستقیم: بدون پروکسی وصل می‌شود. این مقصد داخلی، خصوصی یا تیل‌نت تشخیص داده شده، پس اتصال مستقیم با قواعد مسیریابی سازگار است.",
    ),
    "ruleDirectForeignWarning": MessageLookupByLibrary.simpleMessage(
      "هشدار: این مقصد داخلی تشخیص داده نشده است. اتصال مستقیم پروکسی را دور می‌زند؛ نشانی واقعی شبکهٔ شما مستقیم در اختیار مقصد قرار می‌گیرد و این قاعده، الزام عبور ترافیک خارج از چین از پروکسی را هم کنار می‌زند. باز هم مستقیم وصل شود؟",
    ),
    "ruleDirectWarningTitle": MessageLookupByLibrary.simpleMessage(
      "پروکسی دور زده شود؟",
    ),
    "ruleGroupConsequence": MessageLookupByLibrary.simpleMessage(
      "گروه سیاست: ترافیک این مقصد به گروه انتخاب‌شده سپرده می‌شود و از انتخاب فعلی آن گروه پیروی می‌کند.",
    ),
    "ruleHits": MessageLookupByLibrary.simpleMessage("تطابق قوانین"),
    "ruleName": MessageLookupByLibrary.simpleMessage("نام قانون"),
    "rulePreviewBody": m118,
    "rulePreviewTitle": MessageLookupByLibrary.simpleMessage("پیش‌نمایش قاعده"),
    "ruleProviderEntries": MessageLookupByLibrary.simpleMessage(
      "ورودی‌های قانون",
    ),
    "ruleProviders": MessageLookupByLibrary.simpleMessage(
      "ارائه‌دهندگان قوانین",
    ),
    "ruleProvidersCount": MessageLookupByLibrary.simpleMessage("مجموعه قوانین"),
    "ruleRejectConsequence": MessageLookupByLibrary.simpleMessage(
      "رد کردن: این مقصد مسدود می‌شود. اتصال‌ها فوراً قطع می‌شوند و برنامه‌ها نمی‌توانند به آن برسند.",
    ),
    "ruleSendTo": MessageLookupByLibrary.simpleMessage("ارسال به"),
    "ruleSetFileMismatch": MessageLookupByLibrary.simpleMessage(
      "فایل دریافت‌شده برای این مجموعه‌قوانین با نوع اعلام‌شده در پروفایل مطابقت ندارد. معمولاً فایل ساخته‌شده توسط اشتراک یا سرویس مبدل مشکل دارد. راه‌حل: به منبع اطلاع دهید یا منبع را عوض کرده و دوباره همگام‌سازی کنید.",
    ),
    "ruleSetMissing": m119,
    "ruleSets": MessageLookupByLibrary.simpleMessage("مجموعه‌های قوانین"),
    "ruleSort": MessageLookupByLibrary.simpleMessage("ترتیب قوانین"),
    "ruleTarget": MessageLookupByLibrary.simpleMessage("مقصد قانون"),
    "ruleTargetDirect": MessageLookupByLibrary.simpleMessage("اتصال مستقیم"),
    "ruleTargetReject": MessageLookupByLibrary.simpleMessage("رد کردن"),
    "ruleTypeAnd": MessageLookupByLibrary.simpleMessage("AND"),
    "ruleTypeDomain": MessageLookupByLibrary.simpleMessage("دامنه"),
    "ruleTypeDomainKeyword": MessageLookupByLibrary.simpleMessage("کلیدواژه"),
    "ruleTypeDomainRegex": MessageLookupByLibrary.simpleMessage("Regex"),
    "ruleTypeDomainSuffix": MessageLookupByLibrary.simpleMessage("پسوند"),
    "ruleTypeDscp": MessageLookupByLibrary.simpleMessage("DSCP"),
    "ruleTypeDstPort": MessageLookupByLibrary.simpleMessage("پورت مقصد"),
    "ruleTypeGeoip": MessageLookupByLibrary.simpleMessage("GeoIP"),
    "ruleTypeGeosite": MessageLookupByLibrary.simpleMessage("GeoSite"),
    "ruleTypeInName": MessageLookupByLibrary.simpleMessage("نام ورودی"),
    "ruleTypeInPort": MessageLookupByLibrary.simpleMessage("پورت ورودی"),
    "ruleTypeInType": MessageLookupByLibrary.simpleMessage("نوع ورودی"),
    "ruleTypeInUser": MessageLookupByLibrary.simpleMessage("کاربر ورودی"),
    "ruleTypeIpAsn": MessageLookupByLibrary.simpleMessage("IP ASN"),
    "ruleTypeIpCidr": MessageLookupByLibrary.simpleMessage("بازه IP"),
    "ruleTypeIpCidr6": MessageLookupByLibrary.simpleMessage("بازه IPv6"),
    "ruleTypeIpSuffix": MessageLookupByLibrary.simpleMessage("پسوند IP"),
    "ruleTypeMatch": MessageLookupByLibrary.simpleMessage("بقیه (MATCH)"),
    "ruleTypeNetwork": MessageLookupByLibrary.simpleMessage("شبکه"),
    "ruleTypeNot": MessageLookupByLibrary.simpleMessage("NOT"),
    "ruleTypeOr": MessageLookupByLibrary.simpleMessage("OR"),
    "ruleTypeProcessName": MessageLookupByLibrary.simpleMessage("نام فرایند"),
    "ruleTypeProcessNameRegex": MessageLookupByLibrary.simpleMessage(
      "Regex نام",
    ),
    "ruleTypeProcessPath": MessageLookupByLibrary.simpleMessage("مسیر فرایند"),
    "ruleTypeProcessPathRegex": MessageLookupByLibrary.simpleMessage(
      "Regex مسیر",
    ),
    "ruleTypeRuleSet": MessageLookupByLibrary.simpleMessage("مجموعه قانون"),
    "ruleTypeSrcGeoip": MessageLookupByLibrary.simpleMessage("GeoIP مبدأ"),
    "ruleTypeSrcIpAsn": MessageLookupByLibrary.simpleMessage("ASN مبدأ"),
    "ruleTypeSrcIpCidr": MessageLookupByLibrary.simpleMessage("بازه IP مبدأ"),
    "ruleTypeSrcIpSuffix": MessageLookupByLibrary.simpleMessage(
      "پسوند IP مبدأ",
    ),
    "ruleTypeSrcPort": MessageLookupByLibrary.simpleMessage("پورت مبدأ"),
    "ruleTypeSubRule": MessageLookupByLibrary.simpleMessage("زیرقانون"),
    "ruleTypeUid": MessageLookupByLibrary.simpleMessage("UID"),
    "rulesCheckedCount": m120,
    "rulesCount": MessageLookupByLibrary.simpleMessage("قوانین مسیریابی"),
    "rulesRemovedCount": m121,
    "rulesetCheckFailed": MessageLookupByLibrary.simpleMessage(
      "بررسی مجموعه‌قوانین ناموفق بود",
    ),
    "runMode": MessageLookupByLibrary.simpleMessage("حالت اجرا"),
    "runModeBpf2socks": MessageLookupByLibrary.simpleMessage(
      "BPF2SOCKS (Root)",
    ),
    "runModeBpf2socksDesc": MessageLookupByLibrary.simpleMessage(
      "eBPF با سربار کم ترافیک را به درگاه SOCKS5 هسته دریافت می‌کند. به هسته‌ای با توانایی eBPF نیاز دارد.",
    ),
    "runModeDesc": MessageLookupByLibrary.simpleMessage(
      "پروکسی چگونه روی اندروید اجرا می‌شود. حالت VPN به روت نیاز ندارد؛ حالت‌های دیگر هسته را به‌صورت روت اجرا می‌کنند و باید صریحاً انتخاب شوند.",
    ),
    "runModeTproxy": MessageLookupByLibrary.simpleMessage("TPROXY (Root)"),
    "runModeTproxyDesc": MessageLookupByLibrary.simpleMessage(
      "هسته به‌صورت روت اجرا می‌شود و iptables ترافیک را به‌طور شفاف به آن هدایت می‌کند. از جای VPN استفاده نمی‌کند.",
    ),
    "runModeTun2socks": MessageLookupByLibrary.simpleMessage(
      "TUN2SOCKS (Root)",
    ),
    "runModeTun2socksDesc": MessageLookupByLibrary.simpleMessage(
      "یک دستگاه TUN ترافیک را به درگاه SOCKS5 هسته می‌سپارد. جایگزینی برای وقتی حالت TUN بد رفتار می‌کند.",
    ),
    "runModeTunRoot": MessageLookupByLibrary.simpleMessage("TUN (Root)"),
    "runModeTunRootDesc": MessageLookupByLibrary.simpleMessage(
      "هسته به‌صورت روت اجرا می‌شود و دستگاه TUN و مسیرهای خودش را مدیریت می‌کند.",
    ),
    "runModeVpn": MessageLookupByLibrary.simpleMessage("حالت VPN"),
    "runModeVpnDesc": MessageLookupByLibrary.simpleMessage(
      "از راه سرویس VPN اندروید اجرا می‌شود. به روت نیاز ندارد؛ این پیش‌فرض است.",
    ),
    "runTime": MessageLookupByLibrary.simpleMessage("مدت زمان اجرا"),
    "runningMode": MessageLookupByLibrary.simpleMessage("حالت اجرا"),
    "runtimeConfig": MessageLookupByLibrary.simpleMessage("پیکربندی زمان اجرا"),
    "rustEngineGuideBody": MessageLookupByLibrary.simpleMessage(
      "چیست: تطبیق قوانین — اینکه هر اتصال از کدام گره برود — به‌طور پیش‌فرض با موتور سریع‌تر Rust انجام می‌شود و موتور Go همیشه کنار آن بررسی می‌کند.\nپیش‌فرض: روشن؛ دست نزنید. پس از هر بارگذاری پیکربندی ابتدا بررسی آزمایشی انجام می‌شود: Rust فقط وقتی تصمیم می‌گیرد که تصمیم‌هایش دقیقاً با Go یکی باشد (صفر ناهماهنگی)؛ هر ناهماهنگی یا در دسترس نبودن موتور، کل مجموعه را خودکار به Go برمی‌گرداند و دلیل در گزارش نوشته می‌شود.\nچطور: ۱. کلید «موتور قوانین Rust» را در صفحه ابزارهای پیشرفته پیدا کنید. ۲. برای Go خالص خاموشش کنید؛ برای بازگشت به جایگزینی پیش‌فرض دوباره روشنش کنید. ۳. هسته خودکار دوباره بارگذاری می‌شود و تغییر ظرف چند ثانیه اعمال می‌شود؛ راه‌اندازی دوباره برنامه لازم نیست.\nاثر: خاموش کردن نتیجه مسیریابی را عوض نمی‌کند، فقط سرعت تطبیق به Go برمی‌گردد؛ روشن کردن دوباره بررسی آزمایشی را می‌گذراند تا Rust تصمیم بگیرد. اتصال‌های موجود دست نمی‌خورند؛ اتصال‌های تازه از وضعیت جدید پیروی می‌کنند.\nمشکلات: اگر در گزارش هشدار بازگشت Rust دیدید، اول دلیل داخل هشدار را بخوانید؛ برای کنار گذاشتن کامل Rust این کلید را خاموش کنید. وضعیت کلید روی همین دستگاه ذخیره می‌شود؛ بازیابی پشتیبان آن را برای شما روشن نمی‌کند.",
    ),
    "rustEngineGuideTitle": MessageLookupByLibrary.simpleMessage(
      "راهنمای موتور قوانین Rust",
    ),
    "rustEngineSwitch": MessageLookupByLibrary.simpleMessage(
      "موتور قوانین Rust",
    ),
    "rustEngineSwitchDesc": MessageLookupByLibrary.simpleMessage(
      "تطبیق قواعد با موتور Rust",
    ),
    "rustEngineSwitchFailed": MessageLookupByLibrary.simpleMessage(
      "کلید موتور Rust ذخیره نشد؛ وضعیت تغییر نکرد.",
    ),
    "rustEngineSwitchOffToast": MessageLookupByLibrary.simpleMessage(
      "خاموش شد: پس از بارگذاری دوباره هسته، همه‌چیز را Go خالص تصمیم می‌گیرد.",
    ),
    "rustEngineSwitchOnToast": MessageLookupByLibrary.simpleMessage(
      "روشن شد: پس از بارگذاری دوباره هسته، ابتدا بررسی آزمایشی انجام می‌شود؛ Rust فقط با صفر ناهماهنگی تصمیم می‌گیرد، وگرنه Go خودکار جای آن را می‌گیرد.",
    ),
    "save": MessageLookupByLibrary.simpleMessage("ذخیره"),
    "saveChanges": MessageLookupByLibrary.simpleMessage(
      "آیا تغییرات ذخیره شوند؟",
    ),
    "saveTip": MessageLookupByLibrary.simpleMessage(
      "آیا از ذخیره تغییرات اطمینان دارید؟",
    ),
    "script": MessageLookupByLibrary.simpleMessage("اسکریپت اورراید"),
    "scriptDesc": MessageLookupByLibrary.simpleMessage(
      "پیکربندی اسکریپت‌های اورراید JavaScript",
    ),
    "scriptFileEmpty": MessageLookupByLibrary.simpleMessage(
      "فایل اسکریپت انتخاب‌شده خالی است؛ چیزی وارد نشد.",
    ),
    "scriptOptAcademic": MessageLookupByLibrary.simpleMessage("علمی و پژوهشی"),
    "scriptOptAddAllNodes": MessageLookupByLibrary.simpleMessage(
      "افزودن همه گره‌ها به گروه‌های مسیریابی",
    ),
    "scriptOptAllowDirectQuic": MessageLookupByLibrary.simpleMessage(
      "اجازه QUIC مستقیم",
    ),
    "scriptOptAutoSelect": MessageLookupByLibrary.simpleMessage(
      "انتخاب خودکار",
    ),
    "scriptOptBlockForeignQuic": MessageLookupByLibrary.simpleMessage(
      "مسدود کردن QUIC خارجی",
    ),
    "scriptOptBlockWebRtc": MessageLookupByLibrary.simpleMessage(
      "مسدود کردن WebRTC",
    ),
    "scriptOptFailover": MessageLookupByLibrary.simpleMessage(
      "جایگزینی هنگام خطا",
    ),
    "scriptOptFilterHighMultiplier": MessageLookupByLibrary.simpleMessage(
      "حذف گره‌های با ضریب بالا",
    ),
    "scriptOptFilterLowMultiplier": MessageLookupByLibrary.simpleMessage(
      "حذف گره‌های با ضریب پایین",
    ),
    "scriptOptFilterNonRegion": MessageLookupByLibrary.simpleMessage(
      "حذف گره‌های بدون منطقه",
    ),
    "scriptOptForceTun": MessageLookupByLibrary.simpleMessage("اجبار TUN"),
    "scriptOptHideRegionManualGroups": MessageLookupByLibrary.simpleMessage(
      "پنهان کردن گروه‌های انتخاب دستی منطقه‌ای",
    ),
    "scriptOptHighLowMultiplierGroups": MessageLookupByLibrary.simpleMessage(
      "ساخت گروه‌های ضریب بالا/پایین",
    ),
    "scriptOptLoadBalance": MessageLookupByLibrary.simpleMessage("توزیع بار"),
    "scriptOptManualSelect": MessageLookupByLibrary.simpleMessage(
      "انتخاب دستی",
    ),
    "scriptOptMinimalCnGlobal": MessageLookupByLibrary.simpleMessage(
      "مسیریابی حداقلی داخلی/خارجی",
    ),
    "scriptOptMinimalMode": MessageLookupByLibrary.simpleMessage("حالت حداقلی"),
    "scriptOptMultiplierGroups": MessageLookupByLibrary.simpleMessage(
      "ساخت گروه‌های ضریب",
    ),
    "scriptOptPreferCnDns": MessageLookupByLibrary.simpleMessage(
      "ترجیح شتاب DNS داخلی",
    ),
    "scriptOptPreferIpv6Nodes": MessageLookupByLibrary.simpleMessage(
      "ترجیح گره‌های IPv6",
    ),
    "scriptOptProxyIpv4First": MessageLookupByLibrary.simpleMessage(
      "ترجیح IPv4 در پروکسی",
    ),
    "scriptOptProxyIpv6First": MessageLookupByLibrary.simpleMessage(
      "ترجیح IPv6 در پروکسی",
    ),
    "scriptOptRegionAutoGroups": MessageLookupByLibrary.simpleMessage(
      "ساخت گروه‌های انتخاب خودکار منطقه‌ای",
    ),
    "scriptOptRemoteTools": MessageLookupByLibrary.simpleMessage(
      "ابزارهای کنترل از راه دور",
    ),
    "scriptOptResidentialGroups": MessageLookupByLibrary.simpleMessage(
      "ساخت گروه‌های گره خانگی",
    ),
    "scriptOtherOptions": MessageLookupByLibrary.simpleMessage("تنظیمات دیگر"),
    "scriptPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "اسکریپت فقط برای پروفایل‌هایی اجرا می‌شود که شما تعیین کنید (به‌طور پیش‌فرض هیچ‌کدام). می‌تواند کل پیکربندی آن پروفایل، از جمله اعتبارنامه‌های گره، را بخواند و بازنویسی کند، اما به شبکه یا فایل دسترسی ندارد. فقط اسکریپت‌های مورد اعتماد را تعیین کنید.",
    ),
    "search": MessageLookupByLibrary.simpleMessage("جستجو"),
    "searchIcons": MessageLookupByLibrary.simpleMessage("جستجوی نمادها"),
    "searchRuleSets": MessageLookupByLibrary.simpleMessage(
      "جستجوی مجموعه قوانین",
    ),
    "searchServices": MessageLookupByLibrary.simpleMessage("جستجوی سرویس‌ها"),
    "seconds": MessageLookupByLibrary.simpleMessage("ثانیه"),
    "secretCopied": MessageLookupByLibrary.simpleMessage(
      "رمز عبور در حافظه موقت کپی شد",
    ),
    "selectAll": MessageLookupByLibrary.simpleMessage("انتخاب همه"),
    "selectBackupVersion": MessageLookupByLibrary.simpleMessage(
      "انتخاب نسخه پشتیبان",
    ),
    "selectIcon": MessageLookupByLibrary.simpleMessage("انتخاب نماد"),
    "selected": MessageLookupByLibrary.simpleMessage("انتخاب شده"),
    "selectedCountTitle": m122,
    "serviceReady": MessageLookupByLibrary.simpleMessage("سرویس آماده است"),
    "serviceRunning": MessageLookupByLibrary.simpleMessage(
      "سرویس در حال اجرا است",
    ),
    "serviceStartStopFailed": m123,
    "setcapFailedFallback": MessageLookupByLibrary.simpleMessage(
      "اعطای قابلیت‌های فایل ممکن نشد؛ به setuid بازگشت داده شد",
    ),
    "setcapNotInstalledFallback": MessageLookupByLibrary.simpleMessage(
      "setcap نصب نیست؛ به setuid بازگشت داده شد",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("تنظیمات"),
    "sharedAddress": MessageLookupByLibrary.simpleMessage("آدرس اشتراکی"),
    "show": MessageLookupByLibrary.simpleMessage("نمایش"),
    "showHiddenItems": MessageLookupByLibrary.simpleMessage(
      "نمایش گروه‌های پنهان",
    ),
    "showMenu": MessageLookupByLibrary.simpleMessage("باز کردن منو"),
    "showPanel": MessageLookupByLibrary.simpleMessage("نمایش پنجره"),
    "showStartSwitch": MessageLookupByLibrary.simpleMessage("دکمه کلید سوئیچ"),
    "showStartSwitchDesc": MessageLookupByLibrary.simpleMessage(
      "دکمه مستقل در صفحه اصلی",
    ),
    "shrink": MessageLookupByLibrary.simpleMessage("فشرده"),
    "sidebarFlyout": MessageLookupByLibrary.simpleMessage("پنل شناور"),
    "sidebarFlyoutDelay": MessageLookupByLibrary.simpleMessage("تأخیر نمایش"),
    "sidebarFlyoutDelayDesc": MessageLookupByLibrary.simpleMessage(
      "نشانگر چه مدت باید روی ناوبری بماند تا پانل شناور باز شود.",
    ),
    "sidebarFlyoutDesc": MessageLookupByLibrary.simpleMessage(
      "نمایش کارت تنظیمات هنگام هاور ناوبری",
    ),
    "sidebarFlyoutEntries": MessageLookupByLibrary.simpleMessage("موارد نمایش"),
    "sidebarFlyoutOutsideTools": MessageLookupByLibrary.simpleMessage(
      "نمایش فقط خارج از صفحه «ابزارها»",
    ),
    "sidebarToggle": MessageLookupByLibrary.simpleMessage(
      "نمایش یا پنهان کردن نوار کناری",
    ),
    "silentLaunch": MessageLookupByLibrary.simpleMessage("اجرای بی‌صدا"),
    "silentLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "اجرا در پس‌زمینه بدون باز کردن پنجره",
    ),
    "size": MessageLookupByLibrary.simpleMessage("اندازه"),
    "skipDomain": MessageLookupByLibrary.simpleMessage("دامنه‌های مستثنی"),
    "skipDomainDesc": MessageLookupByLibrary.simpleMessage(
      "ترافیک این دامنه‌ها شناسایی نمی‌شود و همان‌طور عبور می‌کند",
    ),
    "skipDstAddress": MessageLookupByLibrary.simpleMessage("IP مقصد مستثنی"),
    "skipDstAddressDesc": MessageLookupByLibrary.simpleMessage(
      "اتصال‌های رو به این IPها شناسایی نمی‌شوند",
    ),
    "skipLocalAuth": MessageLookupByLibrary.simpleMessage(
      "رد شدن از احراز هویت محلی",
    ),
    "skipLocalAuthDesc": MessageLookupByLibrary.simpleMessage(
      "دسترسی بدون احراز هویت برای سیستم محلی",
    ),
    "skipSrcAddress": MessageLookupByLibrary.simpleMessage("IP مبدا مستثنی"),
    "skipSrcAddressDesc": MessageLookupByLibrary.simpleMessage(
      "اتصال‌های آمده از این IPها شناسایی نمی‌شوند",
    ),
    "slow": MessageLookupByLibrary.simpleMessage("کند"),
    "smartAutoStop": MessageLookupByLibrary.simpleMessage("توقف هوشمند"),
    "smartAutoStopDesc": MessageLookupByLibrary.simpleMessage(
      "توقف سرویس پروکسی هنگام اتصال به شبکه مشخص",
    ),
    "smartAutoStopServiceRunning": MessageLookupByLibrary.simpleMessage(
      "سرویس توقف هوشمند در حال اجرا است",
    ),
    "smartDelayLaunch": MessageLookupByLibrary.simpleMessage("شروع با تاخیر"),
    "smartDelayLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "اجرا تنها پس از اتصال موفق شبکه",
    ),
    "smartNetwork": MessageLookupByLibrary.simpleMessage(
      "جداسازی تاریخچه بر اساس شبکه",
    ),
    "smartNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "وای‌فای خانه و داده همراه تاریخچه جدا دارند",
    ),
    "smartSensitivity": MessageLookupByLibrary.simpleMessage("حساسیت تغییر"),
    "smartSensitivityActive": MessageLookupByLibrary.simpleMessage("فعال"),
    "smartSensitivityActiveDesc": MessageLookupByLibrary.simpleMessage(
      "با ظاهر شدن گره بهتر زودتر تغییر کن",
    ),
    "smartSensitivityBalanced": MessageLookupByLibrary.simpleMessage("متعادل"),
    "smartSensitivityBalancedDesc": MessageLookupByLibrary.simpleMessage(
      "برای بیشتر شبکه‌ها توصیه می‌شود",
    ),
    "smartSensitivityLazy": MessageLookupByLibrary.simpleMessage("تنبل"),
    "smartSensitivityLazyDesc": MessageLookupByLibrary.simpleMessage(
      "به‌ندرت تغییر، فقط وقتی آشکارا بهتر است",
    ),
    "smartTakeover": MessageLookupByLibrary.simpleMessage("تحویل هوشمند"),
    "smartTakeoverDesc": MessageLookupByLibrary.simpleMessage(
      "گروه‌های خودکار بر اساس سلامت ۷ روزه انتخاب می‌کنند",
    ),
    "sniffHost": MessageLookupByLibrary.simpleMessage("هاست شنودشده"),
    "sniffer": MessageLookupByLibrary.simpleMessage("اسنیفر (Sniffer)"),
    "snifferAddressHint": MessageLookupByLibrary.simpleMessage(
      "هر سطر یک آدرس",
    ),
    "snifferDesc": MessageLookupByLibrary.simpleMessage(
      "تنظیمات ردیابی دامنه (Domain Sniffing)",
    ),
    "snifferDomainHint": MessageLookupByLibrary.simpleMessage(
      "هر سطر یک دامنه",
    ),
    "snifferPorts": MessageLookupByLibrary.simpleMessage("پورت‌ها"),
    "snifferPortsHint": MessageLookupByLibrary.simpleMessage(
      "مثال: 80, 8080-8880",
    ),
    "snifferStatus": MessageLookupByLibrary.simpleMessage("وضعیت"),
    "snifferStatusDesc": MessageLookupByLibrary.simpleMessage(
      "فعالسازی سرویس ردیابی",
    ),
    "socksPort": MessageLookupByLibrary.simpleMessage("پورت Socks"),
    "sort": MessageLookupByLibrary.simpleMessage("مرتب‌سازی"),
    "source": MessageLookupByLibrary.simpleMessage("منبع"),
    "sourceIp": MessageLookupByLibrary.simpleMessage("IP مبدا"),
    "specialProxy": MessageLookupByLibrary.simpleMessage("پروکسی ویژه"),
    "specialRules": MessageLookupByLibrary.simpleMessage("قوانین ویژه"),
    "speedTest": MessageLookupByLibrary.simpleMessage("تست سرعت"),
    "speedTestAgain": MessageLookupByLibrary.simpleMessage("تست مجدد"),
    "speedTestChangeOutbound": MessageLookupByLibrary.simpleMessage(
      "تغییر خروجی",
    ),
    "speedTestClearHistoryTip": MessageLookupByLibrary.simpleMessage(
      "همه تاریخچه تست پاک شود؟",
    ),
    "speedTestConnecting": MessageLookupByLibrary.simpleMessage("در حال اتصال"),
    "speedTestConnections": MessageLookupByLibrary.simpleMessage("اتصالات"),
    "speedTestConnectionsDesc": m124,
    "speedTestCoreStopped": MessageLookupByLibrary.simpleMessage(
      "فعال نیست · تست مستقیم",
    ),
    "speedTestCredit": MessageLookupByLibrary.simpleMessage(
      "سرورهای تست سرعت توسط اشخاص ثالث عمومی ارائه می‌شوند. سپاس ویژه از Apple، Cloudflare و Speedtest by Ookla.",
    ),
    "speedTestDataUsed": MessageLookupByLibrary.simpleMessage("داده مصرفی"),
    "speedTestDuration": MessageLookupByLibrary.simpleMessage("مدت تست"),
    "speedTestErrorBlocked": MessageLookupByLibrary.simpleMessage(
      "تست سرعت در دسترس نیست",
    ),
    "speedTestErrorBlockedDesc": m125,
    "speedTestErrorNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "در دسترس بودن خروجی را بررسی و دوباره تلاش کنید.",
    ),
    "speedTestErrorRejected": MessageLookupByLibrary.simpleMessage(
      "توسط قوانین مسدود شد",
    ),
    "speedTestErrorRejectedDesc": MessageLookupByLibrary.simpleMessage(
      "قوانین فعلی دامنه تست را به REJECT می‌فرستند. خروجی دیگری انتخاب کرده و دوباره تلاش کنید.",
    ),
    "speedTestErrorTimeout": MessageLookupByLibrary.simpleMessage(
      "زمان تست سرعت به پایان رسید",
    ),
    "speedTestErrorUnavailable": MessageLookupByLibrary.simpleMessage(
      "اتصال به سرویس تست ممکن نیست",
    ),
    "speedTestExitNode": MessageLookupByLibrary.simpleMessage("گره خروجی"),
    "speedTestFollowRules": MessageLookupByLibrary.simpleMessage("طبق قوانین"),
    "speedTestHistory": MessageLookupByLibrary.simpleMessage("تاریخچه تست"),
    "speedTestHistoryEmpty": MessageLookupByLibrary.simpleMessage(
      "هنوز تاریخچه‌ای وجود ندارد",
    ),
    "speedTestHistoryRetention": MessageLookupByLibrary.simpleMessage(
      "۱۴ روز نگهداری می‌شود",
    ),
    "speedTestJitter": MessageLookupByLibrary.simpleMessage("جیتر"),
    "speedTestLoadedLatency": MessageLookupByLibrary.simpleMessage(
      "تأخیر تحت بار",
    ),
    "speedTestManual": MessageLookupByLibrary.simpleMessage("دستی"),
    "speedTestMobileDataTip": MessageLookupByLibrary.simpleMessage(
      "در حال استفاده از داده همراه هستید. هر تست ممکن است صدها مگابایت مصرف کند. ادامه می‌دهید؟",
    ),
    "speedTestMultiThread": MessageLookupByLibrary.simpleMessage("چندرشته"),
    "speedTestOutbound": MessageLookupByLibrary.simpleMessage("خروجی"),
    "speedTestPacketLoss": MessageLookupByLibrary.simpleMessage("افت بسته"),
    "speedTestProbing": MessageLookupByLibrary.simpleMessage(
      "در حال شناسایی خروجی…",
    ),
    "speedTestProtocol": MessageLookupByLibrary.simpleMessage("پروتکل"),
    "speedTestProtocolDesc": MessageLookupByLibrary.simpleMessage(
      "HTTP/3 روی QUIC (UDP) اجرا می‌شود؛ اگر در دسترس نباشد به HTTP/2 و اگر HTTP/2 هم نباشد به HTTP/1.1 بازمی‌گردد",
    ),
    "speedTestProtocolFallback": m126,
    "speedTestQuality": MessageLookupByLibrary.simpleMessage("کیفیت شبکه"),
    "speedTestReady": MessageLookupByLibrary.simpleMessage("آماده"),
    "speedTestRealtime": MessageLookupByLibrary.simpleMessage("سرعت لحظه‌ای"),
    "speedTestResponsiveness": MessageLookupByLibrary.simpleMessage("پاسخگویی"),
    "speedTestRoute": MessageLookupByLibrary.simpleMessage("قانون مسیریابی"),
    "speedTestServer": MessageLookupByLibrary.simpleMessage("سرور تست"),
    "speedTestServerAutoDesc": MessageLookupByLibrary.simpleMessage(
      "انتخاب خودکار سرور Speedtest",
    ),
    "speedTestSettings": MessageLookupByLibrary.simpleMessage("تنظیمات تست"),
    "speedTestSingleThread": MessageLookupByLibrary.simpleMessage("تک‌رشته"),
    "speedTestStart": MessageLookupByLibrary.simpleMessage("شروع تست"),
    "speedTestStreams": m127,
    "speedTestSwitchProvider": m128,
    "speedTestUseSystemDns": MessageLookupByLibrary.simpleMessage(
      "تفکیک با DNS سیستم",
    ),
    "speedTestUseSystemDnsDesc": MessageLookupByLibrary.simpleMessage(
      "با فعال‌سازی، سرور تست سرعت انتخاب‌شده همیشه با DNS سیستم تفکیک می‌شود که در برخی موارد مفید است",
    ),
    "spinningCircle": MessageLookupByLibrary.simpleMessage("دایره چرخان"),
    "spinningLines": MessageLookupByLibrary.simpleMessage("خطوط چرخان"),
    "squareCircle": MessageLookupByLibrary.simpleMessage("مربع و دایره"),
    "stackMode": MessageLookupByLibrary.simpleMessage("حالت پشته"),
    "stageAttention": MessageLookupByLibrary.simpleMessage("نیازمند بررسی"),
    "stageDns": MessageLookupByLibrary.simpleMessage("DNS"),
    "stageExit": MessageLookupByLibrary.simpleMessage("خروجی / مقصد"),
    "stageFailed": MessageLookupByLibrary.simpleMessage("شکست در این مرحله"),
    "stageGroup": MessageLookupByLibrary.simpleMessage("گروه سیاست"),
    "stageNode": MessageLookupByLibrary.simpleMessage("گره / زنجیرهٔ واقعی"),
    "stageOk": MessageLookupByLibrary.simpleMessage("سالم"),
    "stageProcess": MessageLookupByLibrary.simpleMessage("فرایند / برنامه"),
    "stageRule": MessageLookupByLibrary.simpleMessage("قاعده"),
    "stageUnknown": MessageLookupByLibrary.simpleMessage("بدون شاهد"),
    "standard": MessageLookupByLibrary.simpleMessage("استاندارد"),
    "start": MessageLookupByLibrary.simpleMessage("شروع"),
    "startSwitchOffLabel": MessageLookupByLibrary.simpleMessage(
      "متن حالت خاموش",
    ),
    "startSwitchOnLabel": MessageLookupByLibrary.simpleMessage("متن حالت روشن"),
    "startSwitchOutlined": MessageLookupByLibrary.simpleMessage("حاشیه‌دار"),
    "startSwitchPersonalized": MessageLookupByLibrary.simpleMessage(
      "نمایش شخصی‌سازی‌شده",
    ),
    "startSwitchStyle": MessageLookupByLibrary.simpleMessage("سبک"),
    "startSwitchTonal": MessageLookupByLibrary.simpleMessage("رنگی ملایم"),
    "startTest": MessageLookupByLibrary.simpleMessage("تست تاخیر"),
    "startVpn": MessageLookupByLibrary.simpleMessage("در حال شروع..."),
    "status": MessageLookupByLibrary.simpleMessage("وضعیت"),
    "statusDesc": MessageLookupByLibrary.simpleMessage(
      "در صورت غیرفعال بودن از DNS سیستم استفاده می‌شود",
    ),
    "stop": MessageLookupByLibrary.simpleMessage("توقف"),
    "stopVpn": MessageLookupByLibrary.simpleMessage("در حال توقف..."),
    "storageAuditFailed": MessageLookupByLibrary.simpleMessage(
      "اندازه‌گیری ناموفق بود. دوباره تلاش کنید.",
    ),
    "storageAuditing": MessageLookupByLibrary.simpleMessage(
      "در حال اندازه‌گیری فضای ذخیره‌سازی…",
    ),
    "storageCatGeo": MessageLookupByLibrary.simpleMessage("داده geo"),
    "storageCatIconCache": MessageLookupByLibrary.simpleMessage("کش نمادها"),
    "storageCatLogs": MessageLookupByLibrary.simpleMessage("لاگ‌ها"),
    "storageCatOther": MessageLookupByLibrary.simpleMessage("داده‌های دیگر"),
    "storageCatProfiles": MessageLookupByLibrary.simpleMessage("پروفایل‌ها"),
    "storageCatProviders": MessageLookupByLibrary.simpleMessage(
      "فایل‌های ارائه‌دهنده",
    ),
    "storageCatScripts": MessageLookupByLibrary.simpleMessage("اسکریپت‌ها"),
    "storageCatSnapshots": MessageLookupByLibrary.simpleMessage(
      "نسخه‌های بازیابی",
    ),
    "storageCatTemp": MessageLookupByLibrary.simpleMessage("فایل‌های موقت"),
    "storageCleared": m129,
    "storageClearing": MessageLookupByLibrary.simpleMessage("در حال پاک‌سازی…"),
    "storageEmpty": MessageLookupByLibrary.simpleMessage(
      "هنوز استفاده قابل اندازه‌گیری از ذخیره‌سازی وجود ندارد",
    ),
    "storageTotal": MessageLookupByLibrary.simpleMessage("مجموع"),
    "storageUsage": MessageLookupByLibrary.simpleMessage("ترکیب ذخیره‌سازی"),
    "storageUsageDesc": MessageLookupByLibrary.simpleMessage(
      "حجم بر اساس دسته، کش قابل پاک‌سازی",
    ),
    "storeFix": MessageLookupByLibrary.simpleMessage("ترمیم استور"),
    "storeFixDesc": MessageLookupByLibrary.simpleMessage(
      "رفع مشکلات دانلود Google Play Store",
    ),
    "strictRoute": MessageLookupByLibrary.simpleMessage("مسیریابی سخت‌گیرانه"),
    "strictRouteDesc": MessageLookupByLibrary.simpleMessage(
      "استفاده از حالت مسیریابی سخت‌گیرانه TUN",
    ),
    "subRule": MessageLookupByLibrary.simpleMessage("زیرقانون"),
    "subdomains": MessageLookupByLibrary.simpleMessage("زیردامنه‌ها"),
    "submit": MessageLookupByLibrary.simpleMessage("ارسال"),
    "subscriptionRemaining": MessageLookupByLibrary.simpleMessage(
      "باقی‌مانده اشتراک",
    ),
    "success": MessageLookupByLibrary.simpleMessage("موفقیت‌آمیز"),
    "switchLabel": MessageLookupByLibrary.simpleMessage("کلید"),
    "switchToDomesticIp": MessageLookupByLibrary.simpleMessage(
      "دریافت IP داخلی",
    ),
    "sync": MessageLookupByLibrary.simpleMessage("همگام‌سازی"),
    "syncAll": MessageLookupByLibrary.simpleMessage("همگام‌سازی همه"),
    "syncDelayAnimation": MessageLookupByLibrary.simpleMessage(
      "همگام‌سازی انیمیشن با صفحات دیگر",
    ),
    "syncFailed": MessageLookupByLibrary.simpleMessage(
      "همگام‌سازی ناموفق بود. شبکه و نشانی WebDAV، نام کاربری و رمز عبور را بررسی کنید و دوباره تلاش کنید.",
    ),
    "system": MessageLookupByLibrary.simpleMessage("سیستم"),
    "systemApp": MessageLookupByLibrary.simpleMessage("برنامه‌های سیستم"),
    "systemDns": MessageLookupByLibrary.simpleMessage("DNS"),
    "systemExplicitAdapt": MessageLookupByLibrary.simpleMessage("مسیر تطبیقی"),
    "systemExplicitAdaptDesc": MessageLookupByLibrary.simpleMessage(
      "اگر ترافیک گیر کرد، فوراً بررسی کنید و فقط گروه دستی‌ای را که آن را حمل می‌کند جابه‌جا کنید. دو شکست در نشانی‌های بررسی متفاوت لازم است، سپس اتصال‌های گیرکرده رها می‌شوند. گروه‌های خودکار دیگر نمی‌توانند به اتصال مستقیم برگردند. اشتراک ویرایش نمی‌شود.",
    ),
    "systemExplicitApplyState": MessageLookupByLibrary.simpleMessage(
      "اعمال تنظیمات تأیید نشد",
    ),
    "systemExplicitApplyUnconfirmed": m130,
    "systemExplicitBlockAds": MessageLookupByLibrary.simpleMessage(
      "مسدودکردن تبلیغات",
    ),
    "systemExplicitBlockAdsDesc": MessageLookupByLibrary.simpleMessage(
      "به‌طور پیش‌فرض خاموش است. دامنه‌های تبلیغاتی را با دسته GEOSITE category-ads-all در Mihomo رد می‌کند. فقط قوانین تبلیغاتی هم‌دسته در پروفایل را جایگزین می‌کند؛ قوانین نامرتبط می‌مانند.",
    ),
    "systemExplicitBlockTunUdp": MessageLookupByLibrary.simpleMessage(
      "مسدودکردن همه UDP درون VPN",
    ),
    "systemExplicitBlockTunUdpDesc": MessageLookupByLibrary.simpleMessage(
      "به‌طور پیش‌فرض خاموش است. UDP نسخه ۴ و ۶ ورودی به TUN این برنامه، از جمله UDP DNS را، بدون توجه به حالت مسیریابی می‌اندازد. تماس، ویدئو، QUIC، بازی‌ها و DNS ممکن است از کار بیفتند. TCP/TLS، ترافیک استتارشده و ترافیک بیرون VPN پوشش داده نمی‌شوند؛ وقتی VPN متوقف است، غیرفعال است.",
    ),
    "systemExplicitBlockWebRtc": MessageLookupByLibrary.simpleMessage(
      "مسدودکردن WebRTC/STUN/TURN",
    ),
    "systemExplicitBlockWebRtcDesc": MessageLookupByLibrary.simpleMessage(
      "به‌طور پیش‌فرض خاموش است. نام‌های میزبانی را که stun/turn دارند و Google STUN را بر پایه دامنه رد می‌کند، به‌علاوه UDP 3478-3480، 5349-5355 و 19302-19305. ممکن است تماس‌ها را مختل کند؛ ترافیک استتارشده پوشش داده نمی‌شود، پس نمی‌تواند همه WebRTC را مسدود کند.",
    ),
    "systemExplicitChinaDirect": MessageLookupByLibrary.simpleMessage(
      "IP و دامنه‌های چین مستقیم",
    ),
    "systemExplicitChinaDirectDesc": MessageLookupByLibrary.simpleMessage(
      "از قوانین GEOIP/GEOSITE چین در Mihomo استفاده می‌کند. فقط قوانین IP/دامنه چین هم‌دسته را جایگزین می‌کند؛ قوانین نامرتبط می‌مانند.",
    ),
    "systemExplicitDirectExceptionModeDesc":
        MessageLookupByLibrary.simpleMessage(
          "اتصال مستقیم چین و اتصال مستقیم LAN فقط در حالت قانون کار می‌کنند؛ با مسیریابی سراسری/مستقیم در تضادند. جابه‌جایی، انتخاب‌های ذخیره‌شده شما را برمی‌گرداند. گزینه‌های رهگیری در هر حالتی کار می‌کنند و دست‌نخورده می‌مانند.",
        ),
    "systemExplicitExceptionsInactive": MessageLookupByLibrary.simpleMessage(
      "استثناهای اتصال مستقیم در این حالت فعال نیستند",
    ),
    "systemExplicitExceptionsInactiveDesc":
        MessageLookupByLibrary.simpleMessage(
          "اتصال مستقیم چین و اتصال مستقیم LAN فقط در حالت قانون اعمال می‌شوند. گزینه‌های رهگیری (حریم خصوصی، WebRTC، تبلیغات) در هر حالتی فعال می‌مانند.",
        ),
    "systemExplicitInactive": MessageLookupByLibrary.simpleMessage(
      "گزینه‌های مسیریابی فعال نیستند",
    ),
    "systemExplicitInactiveDesc": MessageLookupByLibrary.simpleMessage(
      "حالت کنونی این قوانین را دور می‌زند. انتخاب‌های ذخیره‌شده در حالت قانون از سر گرفته می‌شوند؛ حریم خصوصی اعلان‌ها فعال می‌ماند.",
    ),
    "systemExplicitInterceptionActive": MessageLookupByLibrary.simpleMessage(
      "رهگیری در این حالت فعال است",
    ),
    "systemExplicitInterceptionActiveDesc":
        MessageLookupByLibrary.simpleMessage(
          "حریم خصوصی، WebRTC و مسدودکردن تبلیغات در حالت سراسری/مستقیم هم به کار ادامه می‌دهند.",
        ),
    "systemExplicitIntro": MessageLookupByLibrary.simpleMessage(
      "پس از اسکریپت‌ها و پروفایل اعمال می‌شود، بدون ویرایش آن. گزینه‌های مسیریابی در حالت سراسری یا مستقیم مکث می‌کنند و انتخاب‌های ذخیره‌شده در حالت قانون از سر گرفته می‌شوند.",
    ),
    "systemExplicitLanDirect": MessageLookupByLibrary.simpleMessage(
      "IP و دامنه‌های LAN مستقیم",
    ),
    "systemExplicitLanDirectDesc": MessageLookupByLibrary.simpleMessage(
      "با بازه‌های خصوصی، لوپ‌بک و لینک-محلی به‌علاوه .local، .lan و home.arpa تطبیق می‌کند؛ ترافیک مستقیم پروکسی‌ها را دور می‌زند.",
    ),
    "systemExplicitLastSwitch": MessageLookupByLibrary.simpleMessage(
      "آخرین جابه‌جایی",
    ),
    "systemExplicitLimits": MessageLookupByLibrary.simpleMessage(
      "محدودیت‌های DNS و قطع VPN",
    ),
    "systemExplicitLimitsDesc": MessageLookupByLibrary.simpleMessage(
      "DNS فقط برای ترافیکی مدیریت می‌شود که از TUN این برنامه می‌گذرد و ربایش DNS هسته آن را پردازش می‌کند. استثناها/دورزدن VPN سیستمی و DoH/DoT رمزنگاری‌شده توسط برنامه به‌طور همگانی پوشش داده نمی‌شوند. قفل قطع VPN باید در تنظیمات VPN سیستمی اندروید فعال شود («همیشه روشن» و «مسدودکردن اتصال‌های بدون VPN»، اگر ارائه شوند)؛ این برنامه نمی‌تواند آن قفل سیستمی را تحمیل کند.",
    ),
    "systemExplicitNoneYet": MessageLookupByLibrary.simpleMessage("هنوز هیچ"),
    "systemExplicitPrivacy": MessageLookupByLibrary.simpleMessage("حریم خصوصی"),
    "systemExplicitPrivacyDesc": MessageLookupByLibrary.simpleMessage(
      "نام پروفایل را در اعلان‌ها پنهان می‌کند و کشف محلی را مسدود می‌کند.",
    ),
    "systemExplicitRecommend": MessageLookupByLibrary.simpleMessage(
      "ترکیب پیشنهادی",
    ),
    "systemExplicitRecommendAlreadyOn": MessageLookupByLibrary.simpleMessage(
      "ترکیب پیشنهادی از پیش به‌طور کامل فعال است",
    ),
    "systemExplicitRecommendDesc": MessageLookupByLibrary.simpleMessage(
      "با یک لمس ترکیب پیشنهادی روشن می‌شود: حفاظت از حریم خصوصی، مسدودکردن نشت‌های رایج WebRTC و مسدودکردن تبلیغات. هر گزینه دیگری وضعیت کنونی‌اش را نگه می‌دارد. تنظیم خودکار DNS سیستمی در «تنظیمات → شبکه» می‌ماند و فقط روی دسکتاپ اثر می‌گذارد.",
    ),
    "systemExplicitRecommendEnabled": MessageLookupByLibrary.simpleMessage(
      "ترکیب پیشنهادی فعال شد",
    ),
    "systemExplicitRuleModeDesc": MessageLookupByLibrary.simpleMessage(
      "این گزینه به حالت قانون نیاز دارد. جابه‌جایی، انتخاب‌های ذخیره‌شده مسیریابی صریح را برمی‌گرداند.",
    ),
    "systemExplicitRuleModeNotApplied": MessageLookupByLibrary.simpleMessage(
      "حالت قانون اعمال نشد؛ گزینه فعال نشد.",
    ),
    "systemExplicitRuleModeTitle": MessageLookupByLibrary.simpleMessage(
      "به حالت قانون جابه‌جا شویم؟",
    ),
    "systemExplicitSubtitle": MessageLookupByLibrary.simpleMessage(
      "مسیر تطبیقی، حریم خصوصی، اتصال مستقیم چین",
    ),
    "systemExplicitSwitch": MessageLookupByLibrary.simpleMessage("جابه‌جایی"),
    "systemExplicitTitle": MessageLookupByLibrary.simpleMessage(
      "سازگاری با چین",
    ),
    "systemExplicitTurnOnRecommended": MessageLookupByLibrary.simpleMessage(
      "روشن‌کردن پیشنهادی",
    ),
    "systemFont": MessageLookupByLibrary.simpleMessage("فونت سیستم"),
    "systemProxy": MessageLookupByLibrary.simpleMessage("پروکسی سیستم"),
    "systemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "به‌طور پیش‌فرض همراه TUN",
    ),
    "systemProxyRecovered": MessageLookupByLibrary.simpleMessage(
      "پروکسی سیستمِ باقی‌مانده از خروج غیرعادی پاک شد",
    ),
    "tailscale": MessageLookupByLibrary.simpleMessage("Tailscale"),
    "tailscaleAcceptRoutes": MessageLookupByLibrary.simpleMessage(
      "پذیرش مسیرهای زیرشبکه",
    ),
    "tailscaleAcceptRoutesConflictNote": MessageLookupByLibrary.simpleMessage(
      "«پذیرش مسیرهای زیرشبکه» روشن است و «استثنای شبکه خصوصی» هم روشن است: مسیرهای زیرشبکه خصوصی ممکن است دور زده شوند و دسترس‌ناپذیر بمانند.",
    ),
    "tailscaleAcceptRoutesDesc": MessageLookupByLibrary.simpleMessage(
      "رسیدن به شبکه‌های پشت دستگاه‌ها. به‌طور پیش‌فرض خاموش است.",
    ),
    "tailscaleAdvanced": MessageLookupByLibrary.simpleMessage("پیشرفته"),
    "tailscaleApplyFailed": m131,
    "tailscaleAuthKey": MessageLookupByLibrary.simpleMessage("کلید احراز هویت"),
    "tailscaleAuthKeyDesc": MessageLookupByLibrary.simpleMessage(
      "ورود جایگزین، به‌ندرت لازم است.",
    ),
    "tailscaleAuthKeyEmpty": MessageLookupByLibrary.simpleMessage(
      "ابتدا کلید احراز هویت را بچسبانید، سپس کلید را روشن کنید. راهنما (ⓘ) نشان می‌دهد کجا آن را بسازید.",
    ),
    "tailscaleAuthKeyFormatWarn": MessageLookupByLibrary.simpleMessage(
      "این شبیه کلید احراز هویت Tailscale نیست (tskey-auth-...). همان‌طور که هست ذخیره شد؛ اگر اتصال ناموفق بود، کلید را بررسی کنید.",
    ),
    "tailscaleAuthKeyHint": MessageLookupByLibrary.simpleMessage(
      "کلید احراز هویت را بچسبانید (tskey-auth-...)",
    ),
    "tailscaleAuthKeyRetired": MessageLookupByLibrary.simpleMessage(
      "کلید Auth ذخیره‌شده بازنشسته شده است و دوباره ارسال نمی‌شود. با مرورگر وارد شوید یا کلید را دوباره ذخیره کنید.",
    ),
    "tailscaleCanExitNode": MessageLookupByLibrary.simpleMessage(
      "می‌تواند گره خروجی باشد",
    ),
    "tailscaleChangeReconnect": MessageLookupByLibrary.simpleMessage(
      "تغییر این تنظیم Tailscale را دوباره متصل می‌کند.",
    ),
    "tailscaleChangeReconnectTitle": MessageLookupByLibrary.simpleMessage(
      "اتصال دوباره؟",
    ),
    "tailscaleChangeRelogin": MessageLookupByLibrary.simpleMessage(
      "تغییر این تنظیم Tailscale را دوباره متصل می‌کند و باید دوباره وارد شوید.",
    ),
    "tailscaleConnectingHint": MessageLookupByLibrary.simpleMessage(
      "در حال اتصال به تیل‌نت شما...",
    ),
    "tailscaleControlCustom": MessageLookupByLibrary.simpleMessage(
      "سفارشی (نشانی را زیر تنظیم کنید)",
    ),
    "tailscaleControlOfficial": MessageLookupByLibrary.simpleMessage(
      "رسمی (Tailscale)",
    ),
    "tailscaleControlOfflineHint": MessageLookupByLibrary.simpleMessage(
      "هنوز به صفحه کنترل نرسیده‌ایم، پس این دستگاه واقعاً متصل نیست و گره خروجی فعال نیست. ترافیک اینترنت فعلاً از مسیر پروکسی می‌رود. اگر برطرف نشد، دوباره وارد شوید.",
    ),
    "tailscaleControlServer": MessageLookupByLibrary.simpleMessage(
      "سرور کنترل",
    ),
    "tailscaleControlUrl": MessageLookupByLibrary.simpleMessage(
      "نشانی سرور کنترل",
    ),
    "tailscaleControlUrlDesc": MessageLookupByLibrary.simpleMessage(
      "سرور ورود. به‌طور پیش‌فرض رسمی.",
    ),
    "tailscaleCurrentExitNode": MessageLookupByLibrary.simpleMessage(
      "گره خروجی فعلی",
    ),
    "tailscaleDesc": MessageLookupByLibrary.simpleMessage(
      "پیوستن به تیل‌نت شما",
    ),
    "tailscaleDisableConfirm": MessageLookupByLibrary.simpleMessage(
      "این دستگاه از تیل‌نت قطع می‌شود. تنظیمات و ورود شما برای دفعه بعد نگه داشته می‌شود.",
    ),
    "tailscaleDisableConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Tailscale خاموش شود؟",
    ),
    "tailscaleEnable": MessageLookupByLibrary.simpleMessage(
      "اتصال به Tailscale",
    ),
    "tailscaleEnableDesc": MessageLookupByLibrary.simpleMessage(
      "پیوستن به شبکه دستگاه شما. به‌طور پیش‌فرض خاموش است.",
    ),
    "tailscaleEphemeral": MessageLookupByLibrary.simpleMessage("دستگاه موقت"),
    "tailscaleEphemeralDesc": MessageLookupByLibrary.simpleMessage(
      "به‌طور پیش‌فرض خاموش، دستگاه نگه داشته می‌شود. رهایش کنید.",
    ),
    "tailscaleExitActiveDesc": m132,
    "tailscaleExitDialFailingDesc": MessageLookupByLibrary.simpleMessage(
      "خروجی فعال نشده است: اتصال‌ها از طریق خروجی پی‌درپی ناموفق‌اند. پروکسی جلویی و شبکه را بررسی کنید یا «هیچ‌کدام» را برای بازگشت به مسیریابی پروکسی انتخاب کنید.",
    ),
    "tailscaleExitGrantGuideAction": MessageLookupByLibrary.simpleMessage(
      "کپی مجوز (نام دستگاه پر شده است)",
    ),
    "tailscaleExitNode": MessageLookupByLibrary.simpleMessage("گره خروجی"),
    "tailscaleExitNodeAllowLan": MessageLookupByLibrary.simpleMessage(
      "گره خروجی: اجازه دسترسی به شبکه محلی",
    ),
    "tailscaleExitNodeAllowLanDesc": MessageLookupByLibrary.simpleMessage(
      "شبکه محلی دسترس‌پذیر می‌ماند. به‌طور پیش‌فرض روشن است.",
    ),
    "tailscaleExitNodeClear": MessageLookupByLibrary.simpleMessage(
      "پاک‌کردن گره خروجی ذخیره‌شده",
    ),
    "tailscaleExitNodeDesc": MessageLookupByLibrary.simpleMessage(
      "اختیاری. ترافیک اینترنت را به‌جای پروکسی از یکی از دستگاه‌های تیل‌نت شما بیرون بفرستید",
    ),
    "tailscaleExitNodeManual": MessageLookupByLibrary.simpleMessage(
      "ورود دستی",
    ),
    "tailscaleExitNodeManualHint": MessageLookupByLibrary.simpleMessage(
      "نام دستگاه یا IP تیل‌نت",
    ),
    "tailscaleExitNodeMismatch": MessageLookupByLibrary.simpleMessage(
      "گره خروجی ذخیره‌شده آنی نیست که اکنون استفاده می‌شود.",
    ),
    "tailscaleExitNodeNoDevice": MessageLookupByLibrary.simpleMessage(
      "دستگاه در دسترسی نیست",
    ),
    "tailscaleExitNodeNone": MessageLookupByLibrary.simpleMessage(
      "هیچ‌کدام (فقط دسترسی به تیل‌نت)",
    ),
    "tailscaleExitNodeNoneReason": MessageLookupByLibrary.simpleMessage(
      "هنوز هیچ دستگاه آنلاینی به‌عنوان گره خروجی تأیید نشده است. یکی را در کنسول مدیریت Tailscale تأیید کنید (Machines، سپس Edit route settings، سپس Use as exit node) و دوباره بررسی کنید.",
    ),
    "tailscaleExitNodeNotConnected": MessageLookupByLibrary.simpleMessage(
      "برای دیدن دستگاه‌های گره خروجی ابتدا متصل شوید",
    ),
    "tailscaleExitNodeSwitching": MessageLookupByLibrary.simpleMessage(
      "در حال تغییر...",
    ),
    "tailscaleExitNotGrantedDesc": MessageLookupByLibrary.simpleMessage(
      "خروجی فعال نشده است: سیاست tailnet اینترنت از طریق خروجی (autogroup:internet) را برای این دستگاه مجاز نکرده است، پس مسیر خروجی به آن نمی‌رسد. در کنسول مدیریت Tailscale بررسی کنید Use as exit node برای دستگاه خروجی روشن باشد و در Access controls یک grant با مقصد autogroup:internet اضافه کنید. پس از مجاز شدن خودکار فعال می‌شود؛ تا آن زمان مسیریابی پروکسی برقرار است.",
    ),
    "tailscaleExitPausedDesc": MessageLookupByLibrary.simpleMessage(
      "گره خروجی انتخاب شده اما Tailscale متصل نیست: ترافیک اینترنت فعلاً از مسیریابی پروکسی استفاده می‌کند و پس از اتصال از گره خروجی می‌رود.",
    ),
    "tailscaleExitRelayUnreachableDesc": MessageLookupByLibrary.simpleMessage(
      "رله در دسترس نیست و خروجی فعال نشده است: پروکسی جلویی و شبکه را بررسی کنید (گره یا شبکه دیگری را امتحان کنید)؛ پس از بازیابی رله، ترافیک به‌طور خودکار از خروجی عبور می‌کند.",
    ),
    "tailscaleExitUnverifiedDesc": m133,
    "tailscaleFrontProxy": MessageLookupByLibrary.simpleMessage("پراکسی پیشین"),
    "tailscaleFrontProxyAuto": MessageLookupByLibrary.simpleMessage(
      "خودکار (گروه پروکسی پیش‌فرض)",
    ),
    "tailscaleFrontProxyDesc": MessageLookupByLibrary.simpleMessage(
      "چطور به سرورش می‌رسد. پیش‌فرض را رها کنید.",
    ),
    "tailscaleFrontProxyDirect": MessageLookupByLibrary.simpleMessage(
      "مستقیم (بدون پراکسی پیشین)",
    ),
    "tailscaleFrontProxyDirectFirst": MessageLookupByLibrary.simpleMessage(
      "اول مستقیم، پروکسی پشتیبان (پیش‌فرض)",
    ),
    "tailscaleGroupLogin": MessageLookupByLibrary.simpleMessage("ورود"),
    "tailscaleGroupRouting": MessageLookupByLibrary.simpleMessage("مسیریابی"),
    "tailscaleGroupSelf": MessageLookupByLibrary.simpleMessage("این دستگاه"),
    "tailscaleGuideAcceptRoutesBody": MessageLookupByLibrary.simpleMessage(
      "چیست: آیا این دستگاه می‌تواند به شبکه‌های محلی کاملی برسد که دستگاه دیگری به اشتراک می‌گذارد، برای نمونه شبکه محلی خانه از راه رایانه‌ای در خانه.\nپیش‌فرض: خاموش. فقط وقتی روشن کنید که اشتراک زیرشبکه را روی دستگاه دیگری تنظیم کرده‌اید.\nنحوه استفاده: 1. روی دستگاه اشتراک‌گذار، مسیر زیرشبکه را اعلام کنید. 2. مسیر را زیر Machines در کنسول مدیریت تأیید کنید. 3. این کلید را اینجا روشن کنید.\nچه چیزی تغییر می‌کند: نشانی‌های زیرشبکه اشتراکی از این دستگاه دسترس‌پذیر می‌شوند. تغییر آن هنگام اتصال، Tailscale را دوباره متصل می‌کند.\nمشکلات رایج: اگر شبکه اشتراکی هنوز پاسخ نمی‌دهد، بررسی کنید مسیر تأیید شده و دستگاه اشتراک‌گذار آنلاین باشد. اگر «استثنای شبکه خصوصی» هم روشن باشد، مسیرهای زیرشبکه خصوصی ممکن است دور زده شوند و دسترس‌ناپذیر بمانند — صفحه درباره این ترکیب هشدار می‌دهد.",
    ),
    "tailscaleGuideAcceptRoutesTitle": MessageLookupByLibrary.simpleMessage(
      "پذیرش مسیرهای زیرشبکه",
    ),
    "tailscaleGuideControlServerBody": MessageLookupByLibrary.simpleMessage(
      "چیست: کدام سرور شبکه دستگاه شما را هماهنگ می‌کند — سرور رسمی Tailscale یا سرور خودمیزبان خودتان (برای نمونه Headscale).\nپیش‌فرض: رسمی (Tailscale). تقریباً همه آن را دست‌نخورده می‌گذارند.\nنحوه استفاده: روی ردیف بزنید و «رسمی» را انتخاب کنید، یا «سفارشی» را انتخاب و نشانی https سرورتان را دقیقاً همان‌طور که سرور می‌دهد وارد کنید.\nچه چیزی تغییر می‌کند: تعویض سرور دوباره متصل می‌شود و به ورود تازه روی آن سرور نیاز دارد؛ دستگاه‌های سرور دیگر دیده نمی‌شوند.\nمشکلات رایج: نشانی اشتباه وضعیت را پیش از ورود گیر می‌اندازد — به «رسمی» برگردید. فقط از سروری استفاده کنید که خودتان اجرا می‌کنید یا به آن اعتماد دارید؛ کل شبکه دستگاه شما را هماهنگ می‌کند.",
    ),
    "tailscaleGuideControlServerTitle": MessageLookupByLibrary.simpleMessage(
      "سرور کنترل",
    ),
    "tailscaleGuideCreateKeyBody": MessageLookupByLibrary.simpleMessage(
      "چیست: ورود جایگزین با کلید به‌جای مرورگر. بیشتر مردم هرگز به آن نیاز ندارند.\nپیش‌فرض: خالی — روش معمول ورود با مرورگر است.\nنحوه استفاده: 1. در login.tailscale.com وارد شوید. 2. Settings، سپس Keys، سپس Generate auth key را باز کنید. 3. Reusable را روشن و Ephemeral را خاموش کنید، کلید را بسازید و کپی کنید (یک بار نشان داده می‌شود). 4. به اینجا برگردید، روی «کلید احراز هویت» بزنید، آن را بچسبانید و تأیید کنید.\nچه چیزی تغییر می‌کند: ذخیره کلید، Tailscale را دوباره متصل می‌کند و با همان کلید وارد می‌شود. پس از یک بار ورود، کلید کنار گذاشته می‌شود و دیگر هرگز ارسال نمی‌شود؛ فقط اگر می‌خواهید دوباره از آن استفاده کنید دوباره بچسبانیدش.\nمشکلات رایج: کلید منقضی، لغوشده یا مصرف‌شده وضعیت را روی «نیاز به ورود» نگه می‌دارد — با مرورگر وارد شوید یا کلید تازه بسازید. کلید فقط روی همین دستگاه و به‌صورت رمزنگاری‌شده ذخیره می‌شود.",
    ),
    "tailscaleGuideCreateKeyTitle": MessageLookupByLibrary.simpleMessage(
      "جایگزین: ورود با کلید (به‌ندرت لازم است)",
    ),
    "tailscaleGuideEphemeralBody": MessageLookupByLibrary.simpleMessage(
      "چیست: آیا این دستگاه در فهرست دستگاه‌های شما موقت است.\nپیش‌فرض: خاموش — دستگاه نگه داشته می‌شود، همان که برای تلفن یا رایانه خودتان می‌خواهید. خاموش بماند.\nنحوه استفاده: فقط برای دستگاه یک‌بارمصرفی روشن کنید که نمی‌خواهید بعداً پاکش کنید؛ روی کلید بزنید و اتصال دوباره را تأیید کنید.\nچه چیزی تغییر می‌کند: با روشن‌بودن آن، دستگاه وقتی آفلاین می‌شود از فهرست ناپدید می‌شود و هر اتصال دوباره دستگاهی کاملاً تازه است که ممکن است دوباره به تأیید نیاز داشته باشد. روشن یا خاموش‌کردن آن دوباره متصل می‌شود و به ورود تازه نیاز دارد.\nمشکلات رایج: اگر این دستگاه مدام تازه ظاهر می‌شود و تأیید می‌خواهد، احتمالاً این کلید روشن است — خاموشش کنید و یک بار دیگر وارد شوید.",
    ),
    "tailscaleGuideEphemeralTitle": MessageLookupByLibrary.simpleMessage(
      "دستگاه موقت",
    ),
    "tailscaleGuideExitNodeAllowLanBody": MessageLookupByLibrary.simpleMessage(
      "چیست: وقتی گره خروجی ترافیک اینترنت شما را حمل می‌کند، آیا این دستگاه همچنان می‌تواند مستقیم به شبکه محلی شما برسد (صفحه روتر، چاپگر، NAS).\nپیش‌فرض: روشن. روشن بماند.\nنحوه استفاده: فقط وقتی مهم است که در صفحه جزئیات وضعیت گره خروجی انتخاب شده باشد. فقط اگر می‌خواهید حتی نشانی‌های محلی هم از گره خروجی بروند خاموشش کنید.\nچه چیزی تغییر می‌کند: با خاموش‌بودن آن، وقتی گره خروجی فعال است دستگاه‌های محلی ممکن است دسترس‌ناپذیر شوند. تغییر آن هنگام اتصال، Tailscale را دوباره متصل می‌کند.\nمشکلات رایج: اگر پس از انتخاب گره خروجی صفحه روتر دیگر باز نشد، این را دوباره روشن کنید. وقتی گره خروجی انتخاب نشده باشد اثری ندارد.",
    ),
    "tailscaleGuideExitNodeAllowLanTitle": MessageLookupByLibrary.simpleMessage(
      "گره خروجی: اجازه دسترسی به شبکه محلی",
    ),
    "tailscaleGuideExitNodeBody": MessageLookupByLibrary.simpleMessage(
      "برای فرستادن ترافیک اینترنت از یکی از دستگاه‌های خودتان: 1. روی آن دستگاه «Run as exit node» را فعال کنید. 2. در کنسول مدیریت، زیر Machines گزینه Use as exit node را برای آن تأیید کنید. 3. اینجا زیر «گره خروجی» آن را انتخاب کنید؛ برای بازگشت به مسیریابی پروکسی «هیچ‌کدام» را انتخاب کنید.\nاگر گفت مجاز نیست (فقط وقتی سیاست دسترسی را سفارشی کرده‌اید): در Access controls دقیقاً همین را اضافه کنید تا فقط این دستگاه مجاز شود: {\"src\": [\"this-device-name\"], \"dst\": [\"autogroup:internet\"], \"ip\": [\"*\"]} — نام را با نام دستگاهی که در این صفحه نشان داده می‌شود جایگزین کنید و ذخیره کنید. چیز دیگری تغییر نمی‌کند.\nجریان داده: وقتی گره خروجی انتخاب شده باشد، برنامه به‌صورت دوره‌ای از راه خروجی به نشانی‌های عمومی anycast حل‌کننده (مانند 1.1.1.1 و 8.8.8.8) اتصال‌های TCP بدون بار داده می‌سازد تا تأیید کند خروجی واقعاً ترافیک را عبور می‌دهد؛ طرف مقابل فقط نشانی دستگاه خروجی را می‌بیند، هرگز محتوای ترافیک یا نام دامنه‌های شما را نمی‌بیند. خروجی انتخاب نشده باشد، کاوشی هم نیست.",
    ),
    "tailscaleGuideExitNodeTitle": MessageLookupByLibrary.simpleMessage(
      "اختیاری: گره خروجی",
    ),
    "tailscaleGuideFrontProxyBody": MessageLookupByLibrary.simpleMessage(
      "چیست: راهی که اتصال خود Tailscale به سرورش (ورود و رله) می‌رود. اینکه ترافیک عادی شما کجا می‌رود را تغییر نمی‌دهد.\nپیش‌فرض: اول مستقیم، پروکسی پشتیبان. اول مستقیم تلاش می‌کند؛ اگر مستقیم در حدود یک ثانیه نرسد، گروه پروکسی پیش‌فرض شما خودکار وارد می‌شود. هرکدام اول برسد همان استفاده می‌شود، پس ورود در هر دو حالت کار می‌کند.\nنحوه استفاده: پیش‌فرض را رها کنید. فقط اگر می‌دانید چرا تغییر دهید: «خودکار (گروه پروکسی پیش‌فرض)» همیشه سوار گروه پروکسی پیش‌فرض می‌شود؛ «مستقیم» هرگز از پروکسی استفاده نمی‌کند؛ انتخاب گروه یا گره همیشه سوار همان می‌شود. روی ردیف بزنید و انتخاب کنید؛ تغییر هنگام اتصال، Tailscale را دوباره متصل می‌کند.\nچه چیزی تغییر می‌کند: صفحه جزئیات وضعیت راهی را که واقعاً استفاده می‌شود نشان می‌دهد (مستقیم، یا نام پروکسی)، نه فقط تنظیم را. «اول مستقیم» می‌تواند سریع‌تر وارد شود و وقتی مستقیم کار می‌کند اتصال خود Tailscale را از پروکسی شما دور نگه می‌دارد.\nمشکلات رایج: گیرکردن روی «نیاز به ورود» یا «در حال اتصال» پس از تغییر یعنی راه انتخاب‌شده به سرور نمی‌رسد — به «اول مستقیم» برگردید. مستقیم فقط جایی شکست می‌خورد که سرور مستقیم دسترس‌پذیر نیست؛ پشتیبان دقیقاً برای همین است.",
    ),
    "tailscaleGuideFrontProxyTitle": MessageLookupByLibrary.simpleMessage(
      "پراکسی پیشین: خود Tailscale چطور متصل می‌شود",
    ),
    "tailscaleGuideHostnameBody": MessageLookupByLibrary.simpleMessage(
      "چیست: نامی که این دستگاه در فهرست دستگاه‌های شما نشان می‌دهد و دستگاه‌های دیگر با آن به این دستگاه می‌رسند.\nپیش‌فرض: خودکار، بر اساس سکو (برای نمونه angelamihomo-android). اگر نام شناخته‌شده‌ای نمی‌خواهید رهایش کنید.\nنحوه استفاده: روی ردیف بزنید، نامی با حروف، رقم و خط تیره بنویسید (با خط تیره شروع یا تمام نشود) و تأیید کنید. پاکش کنید تا به خودکار برگردد.\nچه چیزی تغییر می‌کند: تغییر نام، Tailscale را دوباره متصل می‌کند و به ورود تازه نیاز دارد و دستگاه ممکن است در کنسول مدیریت به‌صورت ورودی تازه دیده شود؛ ورودی قدیمی را می‌توان آنجا حذف کرد.\nمشکلات رایج: نامی که دستگاه دیگری گرفته باشد از سرور پسوند می‌گیرد. اگر پس از آن دستگاه‌های دیگر نتوانستند با نام به این دستگاه برسند، نام تازه را در صفحه جزئیات وضعیت بررسی کنید.",
    ),
    "tailscaleGuideHostnameTitle": MessageLookupByLibrary.simpleMessage(
      "نام دستگاه",
    ),
    "tailscaleGuideLogoutBody": MessageLookupByLibrary.simpleMessage(
      "چیست: این دستگاه را از شبکه دستگاه شما خارج می‌کند. این ردیف فقط هنگام اتصال دیده می‌شود.\nپیش‌فرض: چیزی برای تنظیم نیست؛ ورود شما در راه‌اندازی‌های دوباره می‌ماند.\nنحوه استفاده: روی «خروج از سیستم» بزنید و تأیید کنید. برای بازگشت، کلید را روشن کنید و دوباره با مرورگر وارد شوید.\nچه چیزی تغییر می‌کند: این دستگاه قطع می‌شود و دستگاه‌های دیگر دیگر نمی‌توانند به آن برسند. تنظیمات شما اینجا نگه داشته می‌شود. کلید احراز هویت ذخیره‌شده هنگام خروج کنار گذاشته می‌شود تا نتواند دستگاه را بی‌صدا دوباره وارد کند.\nمشکلات رایج: برای قطع موقت، خروج از سیستم لازم نیست — کلید اصلی همین کار را می‌کند و ورود را نگه می‌دارد. هنگام تعویض حساب یا تحویل دستگاه به دیگری از «خروج از سیستم» استفاده کنید.",
    ),
    "tailscaleGuideLogoutTitle": MessageLookupByLibrary.simpleMessage(
      "خروج از سیستم",
    ),
    "tailscaleGuideMagicDnsBody": MessageLookupByLibrary.simpleMessage(
      "پس از اتصال، به‌جای نشانی از نام دستگاه‌ها استفاده کنید (مانند my-pc.xxx.ts.net). اگر نامی تفکیک نشد، بررسی کنید MagicDNS در کنسول مدیریت روشن باشد و دستگاه آنلاین باشد.",
    ),
    "tailscaleGuideMagicDnsTitle": MessageLookupByLibrary.simpleMessage(
      "رسیدن به دستگاه‌ها با نام",
    ),
    "tailscaleGuideOverviewSubtitle": MessageLookupByLibrary.simpleMessage(
      "اتصال در سه گام · بقیه ترافیک از پروکسی می‌گذرد · پیش‌فرض‌ها کافی‌اند",
    ),
    "tailscaleGuideOverviewTitle": MessageLookupByLibrary.simpleMessage(
      "به دستگاه‌های خودتان وصل شوید، بدون برنامه اضافه",
    ),
    "tailscaleGuidePasteBody": MessageLookupByLibrary.simpleMessage(
      "1. کلید Tailscale را روشن کنید. 2. روی «در مرورگر باز کن و وارد شو» بزنید، با حساب Tailscale خود وارد شوید و تأیید کنید. 3. برگردید و منتظر «متصل» بمانید. نام دستگاه و مسیریابی خودکار است؛ قاعده‌ای لازم نیست بنویسید. دستگاه‌های خودتان از Tailscale می‌روند و بقیه همچنان از پروکسی شما استفاده می‌کنند.",
    ),
    "tailscaleGuidePasteTitle": MessageLookupByLibrary.simpleMessage(
      "اتصال در سه گام (پیشنهادی)",
    ),
    "tailscaleGuideSelfHostBody": MessageLookupByLibrary.simpleMessage(
      "چیست: اگر اتصال‌ها همیشه از رله با تأخیر بالا می‌گذرند، می‌توانید رله DERP خودتان را اجرا کنید؛ اگر حساب رسمی نمی‌خواهید، می‌توانید سرور کنترل Headscale خودتان را اجرا کنید.\nپیش‌فرض: هیچ‌کدام لازم نیست — رله‌ها و سرور رسمی آماده کارند.\nنحوه استفاده: DERP را طبق مستندات رسمی derper روی سروری با دامنه و گواهی مستقر کنید و آن را به DERP map در کنسول مدیریت اضافه کنید. Headscale را طبق مستنداتش مستقر کنید، سپس اینجا در بخش سرور کنترل گزینه سفارشی را انتخاب کنید، نشانی https آن را وارد کنید و با مرورگر یا auth key وارد شوید.\nچه چیزی تغییر می‌کند: DERP خودمیزبان فقط مسیر رله را تغییر می‌دهد، نه هویت دستگاه را. تغییر سرور کنترل یعنی شبکه دستگاه دیگری: آنجا دوباره وارد شوید و دستگاه‌های شبکه قبلی دیده نمی‌شوند.\nمشکلات رایج: فقط از سروری استفاده کنید که خودتان اجرا می‌کنید یا به آن اعتماد دارید؛ کل شبکه دستگاه شما را هماهنگ می‌کند. نسخه‌های پشتیبان هرگز کلید و وضعیت ورود این دستگاه را ندارند و خروج از سیستم آن‌ها را پاک می‌کند؛ پس از تعویض دستگاه یا نصب دوباره، دوباره وارد شوید — با همان نام دستگاه، نشانی معمولاً همان می‌ماند.",
    ),
    "tailscaleGuideSelfHostTitle": MessageLookupByLibrary.simpleMessage(
      "DERP / Headscale خودمیزبان",
    ),
    "tailscaleGuideStatusBody": MessageLookupByLibrary.simpleMessage(
      "چیست: آیا این دستگاه همین حالا واقعاً در شبکه دستگاه شماست.\nپیش‌فرض: چیزی برای تنظیم نیست — هر چند ثانیه خودش به‌روز می‌شود.\nنحوه استفاده: روی ردیف وضعیت بزنید تا صفحه جزئیات باز شود: حساب، ترافیک، این دستگاه، گره خروجی و هر همتا. پس از ورود در مرورگر برگردید و این ردیف را ببینید؛ خودش به «متصل» می‌چرخد.\nچه چیزی تغییر می‌کند: «متصل» یعنی صفحه کنترل واقعاً رسیده و دستگاه‌های شما همگام شده‌اند. «در حال اتصال» یعنی هنوز در حال بالا آمدن است. «نیاز به ورود» یعنی ورود نیست یا رد شده است. «در انتظار تأیید» یعنی مدیر باید این دستگاه را زیر Machines در کنسول مدیریت تأیید کند.\nمشکلات رایج: اگر روی «در حال اتصال» ماند، ابتدا مطمئن شوید خود پروکسی متصل است، سپس این صفحه را دوباره باز کنید. اگر اینجا متصل می‌گوید اما دستگاه در کنسول مدیریت آفلاین دیده می‌شود، به کنسول اعتماد کنید و از صفحه جزئیات دوباره وارد شوید.",
    ),
    "tailscaleGuideStatusTitle": MessageLookupByLibrary.simpleMessage(
      "وضعیت: یعنی چه",
    ),
    "tailscaleGuideTitle": MessageLookupByLibrary.simpleMessage(
      "راهنمای Tailscale",
    ),
    "tailscaleGuideTroubleBody": MessageLookupByLibrary.simpleMessage(
      "ورود کاری نمی‌کند: پیوند ورود تازه بگیرید و دوباره بازش کنید.\nدر انتظار تأیید: این دستگاه را زیر Machines تأیید کنید.\nپایان مهلت: ابتدا پروکسی خود را متصل کنید، سپس روی «همین حالا بررسی کن» بزنید.\nدستگاهی پاسخ نمی‌دهد: مطمئن شوید آنلاین است.\nخاموش‌کردن کلید قطع می‌کند؛ دفعه بعد ورود لازم نیست.",
    ),
    "tailscaleGuideTroubleTitle": MessageLookupByLibrary.simpleMessage(
      "اگر متصل نمی‌شود",
    ),
    "tailscaleGuideUsesBody": MessageLookupByLibrary.simpleMessage(
      "نخست دو چیز را از هم جدا کنید: برای رسیدن به رایانه خودتان گره خروجی لازم نیست — پس از اتصال، فقط نام دستگاه یا نشانی آن را به کار ببرید. انتخاب گره خروجی همه ترافیک اینترنت شما را از آن دستگاه بیرون می‌فرستد. نام و نشانی را با زدن روی دستگاه در صفحه جزئیات وضعیت می‌بینید؛ اگر نام باز نشد، نشانی را امتحان کنید.\n۱. استفاده از مدل هوش مصنوعی محلی روی رایانه: Ollama یا LM Studio یا مانند آن را روی رایانه اجرا کنید و در تنظیماتش دسترسی دستگاه‌های دیگر را مجاز کنید (اگر فقط روی 127.0.0.1 گوش دهد، تلفن به آن نمی‌رسد)؛ در درخواست دیوار آتش آن را مجاز کنید. روی تلفن http://computer-name:11434 (برای Ollama) یا برای API سازگار با OpenAI نشانی http://computer-name:11434/v1 را وارد کنید. LM Studio معمولاً از درگاه 1234 استفاده می‌کند — به پنجره خودش نگاه کنید. مدل روی رایانه اجرا می‌شود و تلفن فقط پرسش می‌فرستد و پاسخ می‌گیرد؛ چیزی به ابر نمی‌رود.\n۲. فایل‌ها: پوشه‌ای را روی رایانه به اشتراک بگذارید (ویندوز: راست‌کلیک روی پوشه ← ویژگی‌ها ← اشتراک‌گذاری؛ مک: تنظیمات سیستم ← عمومی ← اشتراک‌گذاری ← اشتراک فایل)، سپس در مدیر فایل تلفن SMB/ذخیره‌سازی شبکه را انتخاب کنید و smb://computer-name/share-name را با حساب و گذرواژه رایانه وارد کنید. NAS هم با نام دستگاهش همین‌طور کار می‌کند.\n۳. دسکتاپ راه دور: دسکتاپ راه دور را در تنظیمات Windows Pro روشن کنید، برنامه دسکتاپ راه دور را روی تلفن نصب کنید، نام رایانه را وارد کنید و با حساب رایانه وارد شوید. روی مک اشتراک صفحه را روشن کنید و با برنامه VNC وصل شوید. نگذارید رایانه به خواب برود.\n۴. دستگاه‌های شبکه خانگی: برای روتر، چاپگر، دوربین یا NAS پشت رایانه، بگذارید رایانه مسیر زیرشبکه‌اش را به اشتراک بگذارد، سپس اینجا «پذیرش مسیرهای زیرشبکه» را روشن کنید (گام‌ها در همان بخش است) و از نشانی‌های معمول LAN آن‌ها استفاده کنید.\n۵. گره خروجی نزدیک را ترجیح دهید: دستگاهی نزدیک، پایدار و ترجیحاً سیمی را برگزینید، مانند رایانه کنار دستتان. حتی اگر IP خروجی نهایی با سرور دوردست یکی باشد، بخش نخست کوتاه آن را سریع‌تر و روان‌تر می‌کند. سرورهای دور را پشتیبان نگه دارید. برای سریع‌ترین مرور روزمره «هیچ‌کدام» را انتخاب کنید تا توزیع پروکسی برگردد.\n۶. بیشتر: پیش‌نمایش وب‌سایتی که در حال ساختش هستید با http://computer-name:port؛ SSH به رایانه، سرور بازی خانگی یا پشتیبان‌گیری عکس‌ها روی NAS — فقط نشانی را با نام دستگاه جایگزین کنید.\nایمنی: فقط دستگاه‌های خودتان را وصل کنید؛ برای اشتراک‌گذاری و دسکتاپ راه دور گذرواژه نیرومند بگذارید و اشتراک‌های بی‌استفاده را خاموش کنید؛ هرگز این خدمات را به اینترنت عمومی فوروارد نکنید — دسترسی از راه Tailscale کافی است.\nاگر باز نشد، به ترتیب بررسی کنید: هر دو دستگاه برخط‌اند ← خدمت در حال اجراست و دستگاه‌های دیگر را مجاز می‌کند ← دیوار آتش مجاز می‌کند ← درگاه درست است ← به جای نام، نشانی را امتحان کنید.",
    ),
    "tailscaleGuideUsesTitle": MessageLookupByLibrary.simpleMessage(
      "کاربردهای روزمره: هوش مصنوعی محلی، فایل‌ها، دسکتاپ راه دور، شبکه خانگی",
    ),
    "tailscaleGuideWhatBody": MessageLookupByLibrary.simpleMessage(
      "چیست: بدون نصب برنامه Tailscale، این دستگاه به شبکه دستگاه خودتان می‌پیوندد تا بتوانید به رایانه خانه و دستگاه‌های دیگر برسید.\nپیش‌فرض: خاموش. وقتی خاموش است چیزی ارسال نمی‌شود.\nنحوه استفاده: 1. کلید «اتصال به Tailscale» را روشن کنید. 2. روی ردیف وضعیت بزنید، پیوند ورود مرورگر را باز کنید و وارد شوید. 3. برگردید و صبر کنید تا وضعیت «متصل» شود.\nچه چیزی تغییر می‌کند: خاموش‌کردن این دستگاه را قطع می‌کند؛ تنظیمات و ورود شما نگه داشته می‌شود و دفعه بعد بدون ورود دوباره متصل می‌شود. تغییر تنظیمات هنگام اتصال ابتدا می‌پرسد، چون Tailscale دوباره متصل می‌شود.\nمشکلات رایج: اگر این دستگاه از قبل برنامه Tailscale را اجرا می‌کند، یکی از دو را استفاده کنید، نه هر دو را. اعتبارنامه‌ها فقط روی همین دستگاه و به‌صورت رمزنگاری‌شده می‌مانند، هرگز در نسخه پشتیبان نمی‌آیند و در گزارش‌ها پوشانده می‌شوند.",
    ),
    "tailscaleGuideWhatTitle": MessageLookupByLibrary.simpleMessage(
      "این چه کار می‌کند",
    ),
    "tailscaleHealthWarning": MessageLookupByLibrary.simpleMessage(
      "هشدار سلامت",
    ),
    "tailscaleHostname": MessageLookupByLibrary.simpleMessage("نام دستگاه"),
    "tailscaleHostnameAuto": MessageLookupByLibrary.simpleMessage("خودکار"),
    "tailscaleHostnameDesc": m134,
    "tailscaleIdleHint": MessageLookupByLibrary.simpleMessage(
      "Tailscale روشن است اما پروکسی هنوز اجرا نشده است. پروکسی را شروع کنید و این صفحه متصل می‌شود.",
    ),
    "tailscaleInvalidControlUrl": MessageLookupByLibrary.simpleMessage(
      "نشانی کامل http(s) وارد کنید یا برای Tailscale خالی بگذارید.",
    ),
    "tailscaleInvalidHostname": MessageLookupByLibrary.simpleMessage(
      "نام دستگاه از حروف، رقم و خط تیره ساخته می‌شود و نمی‌تواند با خط تیره شروع یا تمام شود.",
    ),
    "tailscaleKeyExpiryExpired": MessageLookupByLibrary.simpleMessage(
      "کلید این دستگاه منقضی شده است. دوباره وارد شوید یا انقضای کلید را در کنسول مدیریت غیرفعال کنید.",
    ),
    "tailscaleKeyExpirySoon": m135,
    "tailscaleLastDialFailure": m136,
    "tailscaleLogin": MessageLookupByLibrary.simpleMessage("ورود"),
    "tailscaleLoginFailed": MessageLookupByLibrary.simpleMessage(
      "گرفتن پیوند ورود ممکن نشد. شبکه را بررسی و دوباره تلاش کنید، یا پیوند را در مرورگر کپی کنید.",
    ),
    "tailscaleLoginFrontPath": m137,
    "tailscaleLoginHint": MessageLookupByLibrary.simpleMessage(
      "ورود را در مرورگر تمام کنید و این صفحه خودکار متصل می‌شود. کلید احراز هویت لازم نیست.",
    ),
    "tailscaleLoginKeyHint": MessageLookupByLibrary.simpleMessage(
      "ورود با Auth Key ذخیره‌شده در حال انجام است. اگر وضعیت «نیاز به ورود» ادامه داشت، کلید ممکن است منقضی یا لغو شده باشد — با مرورگر وارد شوید یا کلید جدیدی بچسبانید.",
    ),
    "tailscaleLoginLink": MessageLookupByLibrary.simpleMessage(
      "پیوند ورود مرورگر",
    ),
    "tailscaleLoginLinkCopied": MessageLookupByLibrary.simpleMessage(
      "پیوند ورود کپی شد",
    ),
    "tailscaleLoginLinkCopy": MessageLookupByLibrary.simpleMessage(
      "کپی پیوند ورود",
    ),
    "tailscaleLoginLinkDesc": MessageLookupByLibrary.simpleMessage(
      "برای گرفتن پیوند ورود روی تازه‌سازی بزنید، سپس آن را باز کنید و وارد شوید",
    ),
    "tailscaleLoginLinkExpiredHint": MessageLookupByLibrary.simpleMessage(
      "اگر پیوند منقضی شده است، برای گرفتن پیوند دیگری روی «گرفتن پیوند تازه» بزنید.",
    ),
    "tailscaleLoginLinkGet": MessageLookupByLibrary.simpleMessage(
      "گرفتن / دوباره گرفتن پیوند ورود",
    ),
    "tailscaleLoginLinkNotReady": MessageLookupByLibrary.simpleMessage(
      "هنوز پیوند ورود وجود ندارد. ابتدا روی ورود بزنید، منتظر پیوند بمانید و سپس کپی کنید.",
    ),
    "tailscaleLoginLinkOpen": MessageLookupByLibrary.simpleMessage(
      "در مرورگر باز کن و وارد شو",
    ),
    "tailscaleLoginLinkReady": MessageLookupByLibrary.simpleMessage(
      "پیوند ورود آماده است — آن را کپی کنید یا برای باز کردن روی ورود بزنید.",
    ),
    "tailscaleLoginNewLink": MessageLookupByLibrary.simpleMessage(
      "گرفتن پیوند تازه",
    ),
    "tailscaleLogout": MessageLookupByLibrary.simpleMessage("خروج از سیستم"),
    "tailscaleLogoutConfirm": MessageLookupByLibrary.simpleMessage(
      "این دستگاه تیل‌نت را ترک می‌کند و برای اتصال دوباره باید دوباره وارد شوید.",
    ),
    "tailscaleLogoutFailed": m138,
    "tailscaleLogoutKeyWarn": MessageLookupByLibrary.simpleMessage(
      "با کلید احراز هویت روی دستگاهی غیرموقت وارد شده‌اید: خروج از سیستم آن کلید را از کار می‌اندازد.",
    ),
    "tailscaleMagicDnsSuffix": m139,
    "tailscaleOffHint": MessageLookupByLibrary.simpleMessage(
      "Tailscale خاموش است. برای پیوستن به تیل‌نت خود آن را در تنظیمات روشن کنید.",
    ),
    "tailscaleOfflineCount": m140,
    "tailscaleOnlineCount": m141,
    "tailscalePeerAddresses": MessageLookupByLibrary.simpleMessage("نشانی‌ها"),
    "tailscalePeerDnsName": MessageLookupByLibrary.simpleMessage("دامنه"),
    "tailscalePeerKeyExpiry": MessageLookupByLibrary.simpleMessage(
      "انقضای کلید",
    ),
    "tailscalePeerLastSeen": MessageLookupByLibrary.simpleMessage(
      "آخرین دیده‌شدن",
    ),
    "tailscalePeerNotExit": MessageLookupByLibrary.simpleMessage(
      "گره خروجی نیست",
    ),
    "tailscalePeerOffline": MessageLookupByLibrary.simpleMessage("آفلاین"),
    "tailscalePeerOnline": MessageLookupByLibrary.simpleMessage("آنلاین"),
    "tailscalePeerOs": MessageLookupByLibrary.simpleMessage("سیستم"),
    "tailscalePeerPathDirect": MessageLookupByLibrary.simpleMessage(
      "اتصال مستقیم",
    ),
    "tailscalePeerPathPeerRelay": MessageLookupByLibrary.simpleMessage(
      "از طریق رله peer",
    ),
    "tailscalePeerPathRelay": MessageLookupByLibrary.simpleMessage(
      "از طریق رله DERP",
    ),
    "tailscalePeerPathUnknown": MessageLookupByLibrary.simpleMessage(
      "مسیری هنوز نیست",
    ),
    "tailscalePeerSubnetRoutes": MessageLookupByLibrary.simpleMessage(
      "مسیرهای زیرشبکه",
    ),
    "tailscalePhaseFailed": MessageLookupByLibrary.simpleMessage(
      "اتصال ناموفق بود",
    ),
    "tailscalePhaseIdle": MessageLookupByLibrary.simpleMessage("شروع نشده"),
    "tailscalePhaseNeedsApproval": MessageLookupByLibrary.simpleMessage(
      "در انتظار تأیید",
    ),
    "tailscalePhaseNeedsLogin": MessageLookupByLibrary.simpleMessage(
      "نیاز به ورود",
    ),
    "tailscalePingDerp": m142,
    "tailscalePingDirect": m143,
    "tailscalePingFailed": MessageLookupByLibrary.simpleMessage(
      "پینگ ناموفق بود",
    ),
    "tailscalePingPeerRelay": m144,
    "tailscalePinging": MessageLookupByLibrary.simpleMessage("در حال پینگ..."),
    "tailscaleReceived": MessageLookupByLibrary.simpleMessage("دریافت‌شده"),
    "tailscaleRelogin": MessageLookupByLibrary.simpleMessage("ورود دوباره"),
    "tailscaleReloginConfirm": MessageLookupByLibrary.simpleMessage(
      "این دستگاه را خارج می‌کند و ورود تازه‌ای با مرورگر آغاز می‌کند. وقتی ورود ذخیره‌شده دیگر کار نمی‌کند (مثلاً کلید لغو شده) از آن استفاده کنید.",
    ),
    "tailscaleSelfIp": m145,
    "tailscaleSent": MessageLookupByLibrary.simpleMessage("ارسال‌شده"),
    "tailscaleStatus": MessageLookupByLibrary.simpleMessage("وضعیت"),
    "tailscaleStatusCheck": MessageLookupByLibrary.simpleMessage(
      "همین حالا بررسی کن",
    ),
    "tailscaleStatusConnected": MessageLookupByLibrary.simpleMessage("متصل"),
    "tailscaleStatusConnecting": MessageLookupByLibrary.simpleMessage(
      "در حال اتصال...",
    ),
    "tailscaleStatusNeedsApproval": MessageLookupByLibrary.simpleMessage(
      "در انتظار تأیید: مدیر باید این دستگاه را در کنسول مدیریت Tailscale تأیید کند.",
    ),
    "tailscaleStatusNeedsLogin": MessageLookupByLibrary.simpleMessage(
      "نیاز به ورود: پیوند ورود زیر را باز کنید و وارد شوید؛ پس از آن این صفحه خودکار متصل می‌شود.",
    ),
    "tailscaleStatusNotRunning": MessageLookupByLibrary.simpleMessage(
      "هنوز اجرا نشده است: پروکسی را شروع کنید و دوباره بررسی کنید.",
    ),
    "tailscaleStatusOff": MessageLookupByLibrary.simpleMessage("خاموش"),
    "tailscaleStatusUnreachable": MessageLookupByLibrary.simpleMessage(
      "اتصال تأیید نشد (مهلت تمام شد). شبکه و کلید احراز هویت را بررسی کنید و دوباره بررسی کنید.",
    ),
    "tailscaleSubnetRoutesCount": m146,
    "tailscaleTunOffNote": MessageLookupByLibrary.simpleMessage(
      "TUN خاموش است: تا وقتی TUN روشن نشود نشانی‌های تیل‌نت ممکن است از برنامه‌های دیگر دسترس‌پذیر نباشند.",
    ),
    "tailscaleUseBrowserLogin": MessageLookupByLibrary.simpleMessage(
      "استفاده از ورود مرورگر",
    ),
    "tcpConcurrent": MessageLookupByLibrary.simpleMessage("اتصال همزمان TCP"),
    "tcpConcurrentDesc": MessageLookupByLibrary.simpleMessage(
      "اجازه به اتصال‌های همزمان TCP",
    ),
    "testInterval": MessageLookupByLibrary.simpleMessage("فاصلهٔ تست"),
    "testIntervalDesc": MessageLookupByLibrary.simpleMessage(
      "گروه‌های خودکار هر چند وقت گره‌ها را دوباره تست کنند",
    ),
    "testTolerance": MessageLookupByLibrary.simpleMessage("تحمل تأخیر"),
    "testToleranceDesc": MessageLookupByLibrary.simpleMessage(
      "فقط وقتی گره دیگری این‌قدر سریع‌تر است جابه‌جا شو",
    ),
    "testUrl": MessageLookupByLibrary.simpleMessage("آدرس تست"),
    "testing": MessageLookupByLibrary.simpleMessage("در حال بررسی"),
    "textScale": MessageLookupByLibrary.simpleMessage("مقیاس متن"),
    "textScaleDesc": MessageLookupByLibrary.simpleMessage(
      "اندازه متن را در سراسر برنامه مقیاس کنید؛ ۱۰۰٪ اندازه طراحی است.",
    ),
    "theme": MessageLookupByLibrary.simpleMessage("پوسته"),
    "themeColor": MessageLookupByLibrary.simpleMessage("رنگ پوسته"),
    "themeDesc": MessageLookupByLibrary.simpleMessage(
      "تنظیمات مربوط به رنگ و پوسته",
    ),
    "themeMode": MessageLookupByLibrary.simpleMessage("حالت پوسته"),
    "thisMonth": MessageLookupByLibrary.simpleMessage("این ماه"),
    "thisWeek": MessageLookupByLibrary.simpleMessage("این هفته"),
    "threeBounce": MessageLookupByLibrary.simpleMessage("جهش سه گانه"),
    "threeColumns": MessageLookupByLibrary.simpleMessage("۳ ستون"),
    "threeInOut": MessageLookupByLibrary.simpleMessage("سه دایره"),
    "tight": MessageLookupByLibrary.simpleMessage("فشرده"),
    "time": MessageLookupByLibrary.simpleMessage("زمان"),
    "timeoutLabel": MessageLookupByLibrary.simpleMessage("پایان مهلت"),
    "tip": MessageLookupByLibrary.simpleMessage("راهنما"),
    "titleTooLong": MessageLookupByLibrary.simpleMessage(
      "عنوان بیش از حد طولانی است (حداکثر ۲۰ کاراکتر)",
    ),
    "tlsPortSniffer": MessageLookupByLibrary.simpleMessage("اسنیف پورت TLS"),
    "toastHideDetail": MessageLookupByLibrary.simpleMessage(
      "پنهان کردن پیام اصلی",
    ),
    "toastViewDetail": MessageLookupByLibrary.simpleMessage("مشاهده پیام اصلی"),
    "today": MessageLookupByLibrary.simpleMessage("امروز"),
    "todayTraffic": MessageLookupByLibrary.simpleMessage("ترافیک امروز"),
    "toggle": MessageLookupByLibrary.simpleMessage("تغییر"),
    "tonalSpotScheme": MessageLookupByLibrary.simpleMessage("تونال اسپات"),
    "tooManyRules": MessageLookupByLibrary.simpleMessage(
      "حداکثر ۵ قانون مجاز است",
    ),
    "toolAddRuleDesc": MessageLookupByLibrary.simpleMessage(
      "قانون مسیریابی خودتان را در یک صفحه به پروفایل فعلی اضافه کنید",
    ),
    "toolAddRuleDescShort": MessageLookupByLibrary.simpleMessage(
      "افزودن قانون",
    ),
    "toolHistoryClear": MessageLookupByLibrary.simpleMessage(
      "پاک کردن تاریخچه",
    ),
    "toolRuleMatchDesc": MessageLookupByLibrary.simpleMessage(
      "ببینید دامنه یا IP با کدام قانون مطابقت دارد و از کدام خروجی می‌رود",
    ),
    "toolRuleMatchDescShort": MessageLookupByLibrary.simpleMessage(
      "قانون و خروجی دامنه",
    ),
    "toolSpeedTestDesc": MessageLookupByLibrary.simpleMessage(
      "سنجش سرعت سرعت و تأخیر",
    ),
    "toolSpeedTestDescShort": MessageLookupByLibrary.simpleMessage(
      "سرعت و تأخیر",
    ),
    "toolbox": MessageLookupByLibrary.simpleMessage("جعبه ابزار"),
    "toolboxDesc": MessageLookupByLibrary.simpleMessage(
      "عیب‌یابی و اشکال‌زدایی شبکه و ابزارهای کاربردی",
    ),
    "toolboxEditTip": MessageLookupByLibrary.simpleMessage(
      "برای جابه‌جایی، دستگیرهٔ سمت راست کارت را بکشید",
    ),
    "toolboxEditTipDesktop": MessageLookupByLibrary.simpleMessage(
      "برای جابه‌جایی، دستگیره را بکشید",
    ),
    "toolboxEditTipTv": MessageLookupByLibrary.simpleMessage(
      "برای جابه‌جایی بکشید",
    ),
    "tools": MessageLookupByLibrary.simpleMessage("ابزارها"),
    "toolsSectionApp": MessageLookupByLibrary.simpleMessage("برنامه"),
    "toolsSectionAppearance": MessageLookupByLibrary.simpleMessage("ظاهر"),
    "toolsSectionDataPrivacy": MessageLookupByLibrary.simpleMessage(
      "داده و حریم خصوصی",
    ),
    "toolsSectionMesh": MessageLookupByLibrary.simpleMessage("شبکه مش"),
    "totalTraffic": MessageLookupByLibrary.simpleMessage("مجموع ترافیک"),
    "tproxyGuideNotes": MessageLookupByLibrary.simpleMessage(
      "TPROXY و حالت VPN هرگز هم‌زمان اجرا نمی‌شوند؛ جابه‌جایی حالت‌ها همیشه نخست از یک توقف کامل می‌گذرد. توقف پروکسی هر زنجیره، قانون و مسیر ANGELA را که این حالت افزوده بود برمی‌دارد — هیچ چیز باقی نمی‌ماند. نشانی‌های LAN و خصوصی هرگز دریافت نمی‌شوند.",
    ),
    "tproxyGuidePrereq": MessageLookupByLibrary.simpleMessage(
      "دستگاهی روت‌شده (Magisk، KernelSU یا APatch) که به این برنامه مجوز سوپریوزر داده باشد، و iptables با هدف TPROXY در هسته (بیشتر هسته‌های امروزی آن را دارند). ماژول اضافه‌ای لازم نیست.",
    ),
    "tproxyGuideScenes": MessageLookupByLibrary.simpleMessage(
      "وقتی برنامه دیگری از پیش جای VPN را گرفته است، یا وقتی پروکسی را از راه اشتراک اینترنت به اشتراک می‌گذارید، TPROXY را برگزینید. بدون دستگاه TUN، هم ترافیک این دستگاه و هم ترافیک بازفرستاده‌شده (هات‌اسپات) را دریافت می‌کند.",
    ),
    "tproxyGuideSteps": MessageLookupByLibrary.simpleMessage(
      "1. تنظیمات را باز کنید و حالت اجرا را روی TPROXY (Root) بگذارید.\n2. برگردید و پروکسی را مانند همیشه روشن کنید؛ اگر درخواست سوپریوزر آمد، آن را مجاز کنید.\n3. برای جابه‌جایی، نخست پروکسی را متوقف کنید، سپس حالت دیگری برگزینید و دوباره روشن کنید.",
    ),
    "tproxyGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "شروع با خطای روت شکست می‌خورد: مجوز سوپریوزر نیست یا رد شده است — آن را در مدیر روت خود دوباره بدهید.\nمتصل است اما ترافیکی نیست: برخی هسته‌ها یا برنامه‌های دیوار آتش دیگر جدول mangle را بازنویسی می‌کنند؛ ابزارهای پروکسی/دیوار آتش دیگر را متوقف کنید و دوباره تلاش کنید.\nچند برنامه مسیر شفاف را تشخیص می‌دهند و از اتصال سر باز می‌زنند: آن‌ها را در قوانین خود مستثنی کنید، یا به‌جای آن از TUN (Root) استفاده کنید.",
    ),
    "tproxyPort": MessageLookupByLibrary.simpleMessage("پورت Tproxy"),
    "trafficRanking": MessageLookupByLibrary.simpleMessage("رتبه‌بندی"),
    "trafficStatsClearTip": MessageLookupByLibrary.simpleMessage(
      "همهٔ آمار ترافیک پاک شود؟",
    ),
    "trafficStatsDesc": MessageLookupByLibrary.simpleMessage(
      "به‌صورت روزانه، هفتگی و ماهانه می‌بینید ترافیک به کدام سایت‌ها، برنامه‌ها و گره‌ها رفته است",
    ),
    "trafficStatsDescShort": MessageLookupByLibrary.simpleMessage(
      "ترافیک روزانه",
    ),
    "trafficStatsDetail": MessageLookupByLibrary.simpleMessage("ثبت جزئیات"),
    "trafficStatsDetailDesc": MessageLookupByLibrary.simpleMessage(
      "ثبت دامنه‌ها، فرایندها، گره‌ها و قوانین. در حالت خاموش فقط مجموع ذخیره می‌شود",
    ),
    "trafficStatsDisabledTip": MessageLookupByLibrary.simpleMessage(
      "به‌طور پیش‌فرض خاموش است. در حالت خاموش فقط مجموع ثبت می‌شود و پس از روشن کردن، جزئیات به تفکیک سایت، برنامه و گره ثبت می‌شود. داده‌ها فقط روی همین دستگاه ذخیره می‌شوند",
    ),
    "trafficStatsEnable": MessageLookupByLibrary.simpleMessage(
      "فعال‌سازی آمار ترافیک",
    ),
    "trafficStatsEnableDesc": MessageLookupByLibrary.simpleMessage(
      "وقتی روشن است ثبت می‌کند ترافیک به کدام سایت‌ها، برنامه‌ها و گره‌ها رفته؛ خاموش باشد فقط مجموع می‌ماند",
    ),
    "trafficStatsRetention": MessageLookupByLibrary.simpleMessage(
      "مدت نگهداری داده",
    ),
    "trafficStatsSiteIcon": MessageLookupByLibrary.simpleMessage(
      "نمایش آیکون سایت‌ها",
    ),
    "trafficStatsSiteIconDesc": MessageLookupByLibrary.simpleMessage(
      "آیکون از خود سایت‌ها دریافت و به‌صورت محلی ذخیره می‌شود",
    ),
    "trafficTrend": MessageLookupByLibrary.simpleMessage("روند"),
    "trafficUsage": MessageLookupByLibrary.simpleMessage("مصرف ترافیک"),
    "trayClickBehavior": MessageLookupByLibrary.simpleMessage(
      "رفتار کلیک روی سینی",
    ),
    "trayEnhancement": MessageLookupByLibrary.simpleMessage("ارتقای منوی سینی"),
    "trayEnhancementDesc": MessageLookupByLibrary.simpleMessage(
      "کنترل گروه‌های پروکسی در منوی تسک‌بار",
    ),
    "trayIconInvert": MessageLookupByLibrary.simpleMessage(
      "معکوس‌سازی آیکون تسک‌بار",
    ),
    "trayIconInvertDesc": MessageLookupByLibrary.simpleMessage(
      "معکوس کردن رنگ آیکون تسک‌بار",
    ),
    "tryManualRefresh": MessageLookupByLibrary.simpleMessage(
      "لطفاً به صورت دستی بروزرسانی کنید",
    ),
    "tun": MessageLookupByLibrary.simpleMessage("کارت شبکه مجازی (TUN)"),
    "tun2socksGuideNotes": MessageLookupByLibrary.simpleMessage(
      "فقط درگاه SOCKS5 هسته برای دریافت استفاده می‌شود؛ بقیه پیکربندی هسته دست‌نخورده می‌ماند. توقف پروکسی، یاور را متوقف می‌کند و دستگاه TUN آن را برمی‌دارد. این حالت و حالت VPN هرگز هم‌زمان اجرا نمی‌شوند.",
    ),
    "tun2socksGuidePrereq": MessageLookupByLibrary.simpleMessage(
      "دستگاهی روت‌شده که به این برنامه مجوز سوپریوزر داده باشد. یاور همراه hev-socks5-tunnel (با مجوز MIT) دستگاه TUN را می‌سازد؛ چیز دیگری برای نصب نیست.",
    ),
    "tun2socksGuideScenes": MessageLookupByLibrary.simpleMessage(
      "یک جایگزین سازگاری: دستگاه TUN را hev-socks5-tunnel فراهم می‌کند و ترافیک از درگاه SOCKS5 آن وارد هسته می‌شود. وقتی TUN (Root) روی هسته شما بد رفتار می‌کند، یا وقتی مشخصاً می‌خواهید دریافت از هسته جدا باشد، آن را برگزینید.",
    ),
    "tun2socksGuideSteps": MessageLookupByLibrary.simpleMessage(
      "1. تنظیمات را باز کنید و حالت اجرا را روی TUN2SOCKS (Root) بگذارید.\n2. برگردید و پروکسی را مانند همیشه روشن کنید؛ اگر درخواست سوپریوزر آمد، آن را مجاز کنید.\n3. برای جابه‌جایی، نخست پروکسی را متوقف کنید، سپس حالت دیگری برگزینید و دوباره روشن کنید.",
    ),
    "tun2socksGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "یاور هنگام شروع خارج می‌شود: در گزارش برنامه پیام hev-socks5-tunnel را ببینید؛ معمولاً یک دستگاه TUN کهنه از اجرایی خراب‌شده است — نگهبان آن را برمی‌دارد، سپس دوباره شروع کنید.\nبرنامه‌های پُر از UDP (بازی‌ها، تماس‌ها) کُند حس می‌شوند: این مسیر یک پرش اضافه دارد؛ TUN (Root) یا TPROXY سبک‌ترند.\nشروع با خطای روت شکست می‌خورد: حقوق سوپریوزر را دوباره بدهید.",
    ),
    "tunDesc": MessageLookupByLibrary.simpleMessage(
      "به‌طور پیش‌فرض همراه پروکسی سیستم",
    ),
    "tunEnableRequireAdmin": MessageLookupByLibrary.simpleMessage(
      "استفاده از حالت TUN نیازمند دسترسی Admin یا ROOT است",
    ),
    "tunRootGuideNotes": MessageLookupByLibrary.simpleMessage(
      "TUN (Root) و حالت VPN هرگز هم‌زمان اجرا نمی‌شوند. چون هسته به‌صورت روت اجرا می‌شود، نماد VPN اندروید و کنترل‌های VPN هر برنامه اعمال نمی‌شوند. توقف پروکسی به هسته اجازه می‌دهد دستگاه و مسیرهای خودش را برچیند؛ نگهبان هر چه پس از خرابی مانده باشد را پاک می‌کند.",
    ),
    "tunRootGuidePrereq": MessageLookupByLibrary.simpleMessage(
      "دستگاهی روت‌شده که به این برنامه مجوز سوپریوزر داده باشد. هسته دستگاه TUN خودش را می‌سازد، پس هیچ گفت‌وگوی مجوز VPN در کار نیست.",
    ),
    "tunRootGuideScenes": MessageLookupByLibrary.simpleMessage(
      "نزدیک‌ترین همتای روتِ حالت VPN: دریافت کل دستگاه با مدیریت مسیرها توسط خود هسته (auto-route و auto-redirect). وقتی حالت VPN با یک برنامه VPN دیگر درگیر می‌شود، یا وقتی می‌خواهید هسته — نه اندروید — مالک مسیریابی باشد، آن را برگزینید.",
    ),
    "tunRootGuideSteps": MessageLookupByLibrary.simpleMessage(
      "1. تنظیمات را باز کنید و حالت اجرا را روی TUN (Root) بگذارید.\n2. برگردید و پروکسی را مانند همیشه روشن کنید؛ اگر درخواست سوپریوزر آمد، آن را مجاز کنید.\n3. برای جابه‌جایی، نخست پروکسی را متوقف کنید، سپس حالت دیگری برگزینید و دوباره روشن کنید.",
    ),
    "tunRootGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "شروع با خطای روت شکست می‌خورد: حقوق سوپریوزر را در مدیر روت خود دوباره بدهید.\nبخشی از ترافیک پروکسی را دور می‌زند: بررسی کنید ابزار دیگری مسیر درگیرکننده‌ای نداشته باشد؛ strict-route در تنظیمات TUN این را سفت‌تر می‌کند.\nنشت IPv6: IPv6 را در تنظیمات فعال کنید، یا مسیرهای IPv6 را در تنظیمات TUN مستثنی کنید.",
    ),
    "tunStackGvisorDesc": MessageLookupByLibrary.simpleMessage(
      "پشته فضای کاربر gVisor: پُرامکانات و خوب جداشده.",
    ),
    "tunStackMipsDesc": MessageLookupByLibrary.simpleMessage(
      "یک پشته سبک فضای کاربر با سربار کم. این پیش‌فرض است.",
    ),
    "tunStackMixedDesc": MessageLookupByLibrary.simpleMessage(
      "TCP از راه پشته سیستم، UDP از راه gVisor.",
    ),
    "tunStackSystemDesc": MessageLookupByLibrary.simpleMessage(
      "از پشته شبکه توکار سیستم‌عامل استفاده کنید.",
    ),
    "tunStartFailed": MessageLookupByLibrary.simpleMessage(
      "راه‌اندازی TUN ناموفق بود: آداپتور مجازی ساخته نشد، بنابراین ترافیک با پروکسی TUN محافظت نمی‌شود. مجوز مدیر و تنظیمات TUN را بررسی و دوباره تلاش کنید؛ پیام اصلی زیر را باز کنید تا آن را ببینید یا کپی کنید.",
    ),
    "tunVirtualAddress": MessageLookupByLibrary.simpleMessage(
      "آدرس کارت شبکه مجازی TUN",
    ),
    "tunnel": MessageLookupByLibrary.simpleMessage("تونل"),
    "tunnelAddress": MessageLookupByLibrary.simpleMessage("آدرس گوش به زنگ"),
    "tunnelAddressHint": MessageLookupByLibrary.simpleMessage(
      "مثال: 127.0.0.1:6553",
    ),
    "tunnelDesc": MessageLookupByLibrary.simpleMessage(
      "استفاده از تونل هدایت ترافیک",
    ),
    "tunnelList": MessageLookupByLibrary.simpleMessage("لیست هدایت‌ها"),
    "tunnelNetwork": MessageLookupByLibrary.simpleMessage("پروتکل شبکه"),
    "tunnelNetworkHint": MessageLookupByLibrary.simpleMessage("مثال: tcp, udp"),
    "tunnelProxy": MessageLookupByLibrary.simpleMessage("نام پروکسی"),
    "tunnelProxyHint": MessageLookupByLibrary.simpleMessage(
      "مثال: proxy (اختیاری)",
    ),
    "tunnelTarget": MessageLookupByLibrary.simpleMessage("آدرس مقصد"),
    "tunnelTargetHint": MessageLookupByLibrary.simpleMessage(
      "مثال: 114.114.114.114:53",
    ),
    "tvScanImport": MessageLookupByLibrary.simpleMessage(
      "اسکن / وارد کردن از شبکه محلی",
    ),
    "tvScanImportDesc": MessageLookupByLibrary.simpleMessage(
      "اسکن کد یا ارسال پروفایل به تلویزیون از شبکه محلی",
    ),
    "tvScanManualUrl": MessageLookupByLibrary.simpleMessage(
      "یا آدرس را مستقیماً در مرورگر گوشی وارد کنید:",
    ),
    "tvScanNoNetwork": MessageLookupByLibrary.simpleMessage(
      "شبکه محلی در دسترس یافت نشد، لطفاً Wi-Fi را بررسی کنید",
    ),
    "tvScanStep1": MessageLookupByLibrary.simpleMessage(
      "مطمئن شوید گوشی و TV به یک شبکه Wi-Fi متصل هستند",
    ),
    "tvScanStep2": MessageLookupByLibrary.simpleMessage(
      "کد QR را با یک دوربین یا مرورگر پشتیبانی‌شده اسکن کنید",
    ),
    "tvScanStep3": MessageLookupByLibrary.simpleMessage(
      "لینک اشتراک را در صفحه وب جای‌گذاری کرده یا فایل پیکربندی را آپلود و ارسال کنید",
    ),
    "tvScanSuccess": MessageLookupByLibrary.simpleMessage(
      "پروفایل دریافت شد، در حال وارد کردن...",
    ),
    "tvScanWaiting": MessageLookupByLibrary.simpleMessage(
      "در انتظار ارسال پروفایل از گوشی...",
    ),
    "twoColumns": MessageLookupByLibrary.simpleMessage("۲ ستون"),
    "unableToUpdateCurrentProfileDesc": MessageLookupByLibrary.simpleMessage(
      "به‌روزرسانی پروفایل فعلی ممکن نیست. شبکه و منقضی‌نشدن پیوند اشتراک را بررسی کنید و دوباره روی به‌روزرسانی بزنید.",
    ),
    "unauthorized": MessageLookupByLibrary.simpleMessage("احراز هویت نشده"),
    "undo": MessageLookupByLibrary.simpleMessage("واکشی"),
    "unifiedDelay": MessageLookupByLibrary.simpleMessage("تاخیر یکپارچه"),
    "unifiedDelayDesc": MessageLookupByLibrary.simpleMessage(
      "حذف تاخیرهای اضافی دست‌تکانی",
    ),
    "unknown": MessageLookupByLibrary.simpleMessage("نامشخص"),
    "unlockProxy": MessageLookupByLibrary.simpleMessage("باز کردن قفل"),
    "unlocked": MessageLookupByLibrary.simpleMessage("تکمیل شد"),
    "unnamed": MessageLookupByLibrary.simpleMessage("بدون نام"),
    "unpin": MessageLookupByLibrary.simpleMessage("برداشتن پین"),
    "update": MessageLookupByLibrary.simpleMessage("بروزرسانی"),
    "updateDownloadFailedReason": m147,
    "updateDownloading": MessageLookupByLibrary.simpleMessage(
      "در حال دانلود به‌روزرسانی",
    ),
    "updateInstallLaunchFailed": m148,
    "updatePartialSummary": m149,
    "updatePartialSummaryDetailed": m150,
    "updatePaused": MessageLookupByLibrary.simpleMessage("متوقف شد"),
    "updateTime": MessageLookupByLibrary.simpleMessage("زمان به‌روزرسانی"),
    "updateUnverifiedDownloadAnyway": MessageLookupByLibrary.simpleMessage(
      "با این حال با مرورگر دانلود شود",
    ),
    "updateUnverifiedDownloadTitle": MessageLookupByLibrary.simpleMessage(
      "دانلود تأییدنشده",
    ),
    "updateUnverifiedDownloadUnavailable": MessageLookupByLibrary.simpleMessage(
      "هشدار دانلود تأییدنشده نمایش داده نشد، بنابراین صفحه دانلود باز نشد تا فایلی تأییدنشده بدون هیچ هشداری دانلود نشود. بعداً دوباره به‌روزرسانی را بررسی کنید؛ اگر باز هم نشد، بسته را خودتان از صفحه انتشار GitHub بگیرید و پیش از نصب منبع را بررسی کنید.",
    ),
    "updateUnverifiedDownloadWarning": MessageLookupByLibrary.simpleMessage(
      "برنامه نتوانست این نسخه را تأیید کند: مانیفست چک‌سام امضاشده یا خلاصه بسته که برای تأیید درون‌برنامه‌ای لازم است وجود ندارد، بنابراین یکپارچگی فایل را نمی‌توان مانند به‌روزرسانی درون‌برنامه‌ای بررسی کرد. دانلود با مرورگر یعنی اعتماد به فایل فقط بر وب‌سایت GitHub و اتصال TLS تکیه دارد و برنامه نمی‌تواند تضمین کند فایل دانلودشده دست‌کاری نشده است. اگر به شبکه فعلی یا منبع کاملاً اعتماد ندارید، لغو کنید و بعداً دوباره به‌روزرسانی را بررسی کنید. اگر ادامه دهید، صفحه دانلود در مرورگر باز می‌شود؛ پیش از نصب، منبع را خودتان بررسی کنید.",
    ),
    "updateVerifyFailed": MessageLookupByLibrary.simpleMessage(
      "فایل دانلودشده در بررسی رد شد و حذف شد. دوباره دانلود کنید؛ اگر باز هم نشد، بسته را از صفحه انتشار GitHub بگیرید.",
    ),
    "updateVerifying": MessageLookupByLibrary.simpleMessage(
      "در حال بررسی فایل دانلودشده",
    ),
    "upload": MessageLookupByLibrary.simpleMessage("سرعت آپلود"),
    "uploadSpeed": MessageLookupByLibrary.simpleMessage("سرعت آپلود"),
    "url": MessageLookupByLibrary.simpleMessage("آدرس URL"),
    "urlDesc": MessageLookupByLibrary.simpleMessage(
      "دریافت پروفایل از طریق آدرس URL",
    ),
    "urlTip": m151,
    "usageExpiryLabel": MessageLookupByLibrary.simpleMessage("انقضا"),
    "usageRemainingLabel": MessageLookupByLibrary.simpleMessage("باقی‌مانده"),
    "usageStyle": MessageLookupByLibrary.simpleMessage("سبک نمایش مصرف"),
    "usageStyleBar": MessageLookupByLibrary.simpleMessage("نواری"),
    "usageStyleBarDesc": MessageLookupByLibrary.simpleMessage(
      "کاربرد اشتراک را به‌صورت نوار پیشرفت نشان دهید.",
    ),
    "usageStyleConcentric": MessageLookupByLibrary.simpleMessage(
      "حلقه‌های هم‌مرکز",
    ),
    "usageStyleConcentricDesc": MessageLookupByLibrary.simpleMessage(
      "کاربرد اشتراک را به‌صورت حلقه‌های هم‌مرکز نشان دهید.",
    ),
    "usageStyleRing": MessageLookupByLibrary.simpleMessage("حلقه‌ای"),
    "usageStyleRingDesc": MessageLookupByLibrary.simpleMessage(
      "کاربرد اشتراک را به‌صورت یک حلقه نشان دهید.",
    ),
    "usageTotalLabel": MessageLookupByLibrary.simpleMessage("مجموع"),
    "usageUsedLabel": MessageLookupByLibrary.simpleMessage("استفاده شده"),
    "useGlobalScriptOverride": MessageLookupByLibrary.simpleMessage(
      "اسکریپت هر پروفایل",
    ),
    "useHosts": MessageLookupByLibrary.simpleMessage("استفاده از Hosts"),
    "useHostsDesc": MessageLookupByLibrary.simpleMessage(
      "نخست بررسی فایل hosts",
    ),
    "useSystemHosts": MessageLookupByLibrary.simpleMessage(
      "استفاده از Hosts سیستم",
    ),
    "useSystemHostsDesc": MessageLookupByLibrary.simpleMessage(
      "فایل hosts خود سیستم‌عامل هم اعمال می‌شود",
    ),
    "userAuth": MessageLookupByLibrary.simpleMessage("احراز هویت کاربر"),
    "userAuthEmpty": MessageLookupByLibrary.simpleMessage(
      "کاربری برای احراز هویت تنظیم نشده، اتصال شبکه محلی نیازی به مشخصات ندارد",
    ),
    "username": MessageLookupByLibrary.simpleMessage("نام کاربری"),
    "usernameCannotContainColon": MessageLookupByLibrary.simpleMessage(
      "نام کاربری نباید شامل دونقطه (:) باشد",
    ),
    "value": MessageLookupByLibrary.simpleMessage("مقدار"),
    "vibrantScheme": MessageLookupByLibrary.simpleMessage("پررنگ"),
    "view": MessageLookupByLibrary.simpleMessage("مشاهده"),
    "viewDetailedIpData": MessageLookupByLibrary.simpleMessage(
      "مشاهده داده‌های دقیق IP",
    ),
    "vpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "vpnDesc": MessageLookupByLibrary.simpleMessage("تنظیمات مربوط به VPN"),
    "vpnEnableDesc": MessageLookupByLibrary.simpleMessage(
      "مسیریابی ترافیک با VpnService",
    ),
    "vpnStartFailed": MessageLookupByLibrary.simpleMessage(
      "راه‌اندازی VPN ناموفق بود. کمی بعد دوباره تلاش کنید؛ اگر تکرار شد برنامه را دوباره راه‌اندازی کنید.",
    ),
    "vpnSystemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "به‌طور پیش‌فرض همراه VPN",
    ),
    "vpnSystemProxyGuideBody": MessageLookupByLibrary.simpleMessage(
      "در تلفن، روشن بودن هم‌زمان VPN و پروکسی سیستم حالت عادی و پیش‌فرض است و انتخاب یکی از دو نیست.\n\nVPN ترافیک برنامه‌ها را به هسته هدایت می‌کند. پروکسی سیستم همچنین یک پروکسی HTTP (پورت ترکیبی همین دستگاه) به VPN می‌افزاید تا برنامه‌هایی که پروکسی HTTP سیستم را می‌خوانند درخواست‌ها را از آن راه به هسته بدهند؛ برنامه‌ها می‌توانند آن را نادیده بگیرند و همچنان از VPN بروند. خاموش کردنش VPN را خاموش نمی‌کند و ترافیک همچنان تابع VPN و قواعد است.\n\nفقط اندروید ۱۰ به بالا. وقتی VPN خاموش و فقط پروکسی سیستم روشن است، سرویس VPN بدون مسیر فقط پروکسی را اعلام می‌کند و ترافیکی نمی‌گیرد (نشان VPN همچنان دیده می‌شود)؛ برنامه‌های سازگار با پروکسی از هسته می‌روند و بقیه مستقیم‌اند. تغییر هنگام اجرا با راه‌اندازی دوباره اعمال می‌شود.",
    ),
    "vpnSystemProxyGuideTitle": MessageLookupByLibrary.simpleMessage(
      "پروکسی سیستم در اندروید",
    ),
    "vpnTip": MessageLookupByLibrary.simpleMessage(
      "تغییرات پس از راه‌اندازی مجدد VPN اعمال می‌شود",
    ),
    "wakelock": MessageLookupByLibrary.simpleMessage("قفل روشن ماندن صفحه"),
    "wakelockDescription": MessageLookupByLibrary.simpleMessage(
      "جلوگیری از خاموش شدن خودکار صفحه نمایش برای فعال ماندن برنامه‌ها در پس‌زمینه.",
    ),
    "wakelockToggleFailed": MessageLookupByLibrary.simpleMessage(
      "تغییر قفل بیداری ناموفق بود؛ وضعیت تغییر نکرد",
    ),
    "wanderingCubes": MessageLookupByLibrary.simpleMessage("مکعب‌های سرگردان"),
    "wave": MessageLookupByLibrary.simpleMessage("موج"),
    "waveSpinner": MessageLookupByLibrary.simpleMessage("چرخنده موجی"),
    "weakNetwork": MessageLookupByLibrary.simpleMessage("سازگاری با شبکه ضعیف"),
    "weakNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "در سیگنال ضعیف و جابه‌جایی شبکه خودکار تنظیم می‌شود تا قطع نشود و در چند ثانیه برگردد",
    ),
    "weakNetworkTierNormal": MessageLookupByLibrary.simpleMessage(
      "اکنون: شبکه عادی",
    ),
    "weakNetworkTierWeak": MessageLookupByLibrary.simpleMessage(
      "اکنون: سیگنال ضعیف / در حال جابه‌جایی — برای قطع نشدن جریان تنظیم شده",
    ),
    "weakNetworkUdpRestricted": MessageLookupByLibrary.simpleMessage(
      "به نظر می‌رسد UDP در این شبکه محدود است: اولویت گره‌های UDP در گروه‌های خودکار کمتر شده؛ گره‌های TCP پایدارترند",
    ),
    "webDAVConfiguration": MessageLookupByLibrary.simpleMessage(
      "تنظیمات WebDAV",
    ),
    "whitelist": MessageLookupByLibrary.simpleMessage("لیست سفید"),
    "whitelistMode": MessageLookupByLibrary.simpleMessage("حالت لیست سفید"),
    "windowMaximize": MessageLookupByLibrary.simpleMessage("بیشینه کردن پنجره"),
    "windowMinimize": MessageLookupByLibrary.simpleMessage("کمینه کردن پنجره"),
    "windowPin": MessageLookupByLibrary.simpleMessage(
      "سنجاق کردن پنجره در بالا",
    ),
    "windowRestore": MessageLookupByLibrary.simpleMessage("بازگرداندن پنجره"),
    "writeToSystem": MessageLookupByLibrary.simpleMessage("اعمال به سیستم"),
    "writeToSystemDesc": MessageLookupByLibrary.simpleMessage(
      "نیازمند دسترسی مدیریت (Admin)",
    ),
    "xattrUnsupportedFallback": MessageLookupByLibrary.simpleMessage(
      "سیستم فایل از قابلیت‌های فایل (xattr) پشتیبانی نمی‌کند؛ به setuid بازگشت داده شد",
    ),
    "years": m152,
    "zygiskEnhance": MessageLookupByLibrary.simpleMessage("تقویت DNS زیگیسک"),
    "zygiskEnhanceDesc": MessageLookupByLibrary.simpleMessage(
      "DNS سیستمی را بر پایه برنامه تقسیم کنید و حافظه‌های نهان حل‌کننده را جدا کنید. به روت و Zygisk Next (یا Zygisk توکار Magisk) با ماژول تقویت نصب‌شده نیاز دارد.",
    ),
    "zygiskGuideNotes": MessageLookupByLibrary.simpleMessage(
      "تقویت بیرون از برنامه زندگی می‌کند (یک ماژول Zygisk): حذف این برنامه آن را برنمی‌دارد، و برداشتن آن بر برنامه اثری ندارد. تغییر کلید هنگام شروع بعدی پروکسی اثر می‌گذارد.",
    ),
    "zygiskGuidePrereq": MessageLookupByLibrary.simpleMessage(
      "دستگاهی روت‌شده، Zygisk Next نصب‌شده (یا Zygisk فعال در Magisk)، ماژول سبک AsteriskEnhance نصب و فعال‌شده، سپس یک راه‌اندازی دوباره. این برنامه چیدمان را تشخیص می‌دهد؛ خود ماژول از مدیر روت شما نصب می‌شود.",
    ),
    "zygiskGuideScenes": MessageLookupByLibrary.simpleMessage(
      "وقتی DNS سیستمی نشت می‌کند یا برنامه‌ها DNS پروکسی را دور می‌زنند از آن استفاده کنید: تقویت حل‌کننده سیستمی را بر پایه برنامه مسیریابی می‌کند و حافظه نهان حل‌کننده هر برنامه را جدا نگه می‌دارد، تا حل نام از همان تقسیمی پیروی کند که ترافیک می‌کند.",
    ),
    "zygiskGuideSteps": MessageLookupByLibrary.simpleMessage(
      "1. Zygisk Next و ماژول تقویت را در مدیر روت خود نصب کنید، هر دو را فعال کنید و راه‌اندازی دوباره کنید.\n2. به اینجا برگردید، تنظیمات را باز کنید و تقویت DNS زیگیسک را روشن کنید؛ خط وضعیت باید بگوید Zygisk تشخیص داده شد.\n3. یک حالت اجرای روت (TPROXY، TUN2SOCKS یا BPF2SOCKS) برگزینید و پروکسی را روشن کنید.",
    ),
    "zygiskGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "وضعیت می‌گوید تشخیص داده نشد: ماژول نصب/فعال نشده است، یا دستگاه پس از نصب راه‌اندازی دوباره نشده است — راه‌اندازی دوباره کنید و باز بررسی کنید.\nتقویت روشن است اما DNS عوض نشده: فقط روی حالت‌های روتی اعمال می‌شود که در گام ۳ فهرست شده‌اند؛ حالت VPN و TUN (Root) DNS را خودشان مدیریت می‌کنند.\nیک برنامه با روشن‌بودنش شبکه را از دست می‌دهد: تقویت را برای آن برنامه در فهرست برنامه‌های ماژول خاموش کنید، یا تقویت را به‌طور کامل غیرفعال کنید.",
    ),
    "zygiskStatusMissing": MessageLookupByLibrary.simpleMessage(
      "Zygisk تشخیص داده نشد",
    ),
    "zygiskStatusOk": MessageLookupByLibrary.simpleMessage(
      "Zygisk تشخیص داده شد",
    ),
  };
}
