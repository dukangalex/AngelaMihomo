// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a ru locale. All the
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
  String get localeName => 'ru';

  static String m0(log) => "Проанализируй лог Angela Mihomo (Mihomo): ${log}";

  static String m1(error) => "Ошибка автоматического резервирования: ${error}";

  static String m2(mode) =>
      "Использовать глобальное значение (сейчас: ${mode})";

  static String m3(count) => "Дубли, пропущено (${count})";

  static String m4(count) => "Не распознано, пропущено (${count})";

  static String m5(count) => "Будет добавлено (${count})";

  static String m6(count, rejected) =>
      "Импортировано правил: ${count}, не распознано: ${rejected}";

  static String m7(count) =>
      "Напоминание: ${count} правил могут отправлять зарубежный трафик напрямую. Решение за вами.";

  static String m8(count) => "Групп маршрутизации: ${count}";

  static String m9(version) => "Версия ${version}";

  static String m10(rule, target) =>
      "Совпадает с вашим правилом: ${rule} -> ${target}";

  static String m11(count) =>
      "Ещё ${count} правил требуют данных ядра (GEOIP/наборы правил); здесь не гадаем";

  static String m12(count) =>
      "Режим вернётся к исходному, а ваши правила здесь (${count}) будут удалены. Это можно отменить в истории изменений.";

  static String m13(count) =>
      "${count} ваших правил маршрутизации не применено (нет цели или набора правил)";

  static String m14(count) => "Правил подписки: ${count}";

  static String m15(count) => "Удалено нераспознаваемых узлов: ${count}";

  static String m16(count) => "Ошибок: ${count}";

  static String m17(message) => "Последняя генерация не удалась: ${message}";

  static String m18(count) => "Можно объединить не более ${count} подписок";

  static String m19(count) => "Узлов: ${count}";

  static String m20(proxies, duplicates, time) =>
      "Узлов: ${proxies} · удалено дублей: ${duplicates} · ${time}";

  static String m21(count) => "Объединено профилей: ${count}";

  static String m22(time) => "Обновлено ${time}";

  static String m23(age) => "Проверено: ${age}";

  static String m24(value) => "Сред. ${value}";

  static String m25(count) =>
      "${Intl.plural(count, one: 'день', few: 'дня', many: 'дней', other: 'дней')}";

  static String m26(size, count, nodes) =>
      "${size} · ${count} записей · ${nodes} узлов";

  static String m27(label) =>
      "Этот профиль входит в «${label}». После удаления он будет исключён из объединённой подписки.";

  static String m28(label) => "Удалить выбранные ${label}?";

  static String m29(label) => "Удалить текущий ${label}?";

  static String m30(reason) =>
      "Fake-IP · ${reason}: будет возвращён реальный IP";

  static String m31(reason, range) =>
      "Fake-IP · ${reason}: будет возвращён виртуальный адрес из ${range}";

  static String m32(ips) => "Совпадение в Hosts: будут возвращены ${ips}";

  static String m33(outbound) =>
      "Итоговый выход — «${outbound}», домен разрешает узел";

  static String m34(outbound) =>
      "Итоговый выход — «${outbound}», домен разрешает узел; Hosts не действует";

  static String m35(label) => "${label} не может быть пустым";

  static String m36(label) => "${label} уже существует";

  static String m37(name) =>
      "Предшествующий ${name} отсутствует, прямое подключение";

  static String m38(label) => "${label} обновлено";

  static String m39(count) => "Узлов: ${count}";

  static String m40(latin, sign) => "${latin} · Хранитель ${sign}";

  static String m41(dimension, points) => "${dimension} −${points}";

  static String m42(grade) => "Оценка ${grade}";

  static String m43(unlocked, limited, blocked, failed) =>
      "Разблокировано ${unlocked} · ограничено ${limited} · заблокировано ${blocked} · ошибок ${failed}";

  static String m44(count) => "${count} тестов";

  static String m45(scored, total) => "Оценено ${scored} / ${total}";

  static String m46(count) =>
      "${Intl.plural(count, one: '${count} раз', few: '${count} раза', many: '${count} раз', other: '${count} раза')}";

  static String m47(count) =>
      "${Intl.plural(count, one: 'час', few: 'часа', many: 'часов', other: 'часов')}";

  static String m48(count) => "Значков: ${count}";

  static String m49(inbound, user) => "${inbound} (пользователь ${user})";

  static String m50(score) =>
      "Scamalytics напрямую видит веб-трафик с этого IP. Оценка ${score} отражает долю этого трафика, подозреваемого в мошенничестве.";

  static String m51(score, isp) =>
      "Scamalytics не видит веб-трафик с этого IP напрямую. Оценка ${score} рассчитана по общему риску IP-адресов ${isp}.";

  static String m52(port) => "Порт ${port} уже занят. Выберите другой";

  static String m53(code) => "Сервер отклонил тест (ошибка ${code})";

  static String m54(lost, total) => "${lost}/${total} пакетов";

  static String m55(name) => "Отсканировано: ${name}";

  static String m56(value) => "${value} с";

  static String m57(port) => "Ожидание на порту ${port}";

  static String m58(count) => "Потоков: ${count}";

  static String m59(count) => "${count}";

  static String m60(count) => "${count} байт";

  static String m61(address) => "От ${address}";

  static String m62(count) =>
      "Показаны последние ${count}. Скопируйте результат, чтобы увидеть все";

  static String m63(min, avg, max, jitter) =>
      "Время отклика: мин. ${min} / сред. ${avg} / макс. ${max} / джиттер ${jitter} мс";

  static String m64(target) => "Статистика Ping для ${target}";

  static String m65(sent, received, lost, loss) =>
      "Отправлено ${sent}, получено ${received}, потеряно ${lost} (${loss}% потерь)";

  static String m66(level) =>
      "Режим ${level} подходит для отладки сети; в обычной работе его лучше отключить";

  static String m67(version) => "Встроенная ${version}";

  static String m68(enabled, total) => "Включено ${enabled} из ${total}";

  static String m69(done, total, unlocked) =>
      "Проверено ${done}/${total} · доступно ${unlocked}";

  static String m70(size) => "Освобождено ${size}";

  static String m71(index) => "Объединённая подписка ${index}";

  static String m72(count) =>
      "${Intl.plural(count, one: 'минуту', few: 'минуты', many: 'минут', other: 'минут')}";

  static String m73(error) =>
      "Состояние применения режима правил / системных явных настроек неопределённо: ${error}";

  static String m74(count) =>
      "${Intl.plural(count, one: 'месяц', few: 'месяца', many: 'месяцев', other: 'месяцев')}";

  static String m75(count) => "${count} записей";

  static String m76(ip) => "через ${ip}";

  static String m77(count) => "Новых логов: ${count}";

  static String m78(added, skipped) =>
      "Добавлено: ${added}, пропущено: ${skipped}";

  static String m79(count) => "Пропущено недействительных узлов: ${count}";

  static String m80(prefix) => "Префикс узлов: ${prefix}";

  static String m81(label) => "${label} отсутствует";

  static String m82(min, max) => "Введите целое число от ${min} до ${max}";

  static String m83(label) => "${label} должен быть числом";

  static String m84(label) => "Только ${label}";

  static String m85(label) =>
      "${label} должен быть от 1024 до 49151, 0 для отключения";

  static String m86(name, reason) =>
      "Не удалось автоматически обновить профиль ${name}. Причина: ${reason}. Что делать: убедитесь, что сеть телефона открывает веб-страницы, а срок ссылки подписки не истёк (уточните у поставщика); если нужно срочно, нажмите кнопку обновления этого профиля вручную.";

  static String m87(count) =>
      "Ещё ${count} профилей также не удалось обновить.";

  static String m88(statusCode) =>
      "Не удалось импортировать профиль. Проверьте состояние сети или попробуйте сбросить ссылку подписки ( код ошибки HTTP: ${statusCode} )";

  static String m89(reason) =>
      "Не удалось переключить профиль; текущий профиль не изменён. Причина: ${reason}. Что делать: импортируйте этот профиль заново и повторите переключение; профиль подписки сначала обновите до актуального содержимого; если снова не получится, пришлите нам снимок этого сообщения.";

  static String m90(reason) =>
      "Не удалось переключить на новый профиль, восстановлен предыдущий. Причина: ${reason}. Что делать: импортируйте этот профиль заново и повторите переключение; профиль подписки сначала обновите до актуального содержимого; если снова не получится, пришлите нам снимок этого сообщения.";

  static String m91(changed, unchanged, skipped) =>
      "Синхронизация подписок завершена: обновлено ${changed}, уже актуально ${unchanged}, пропущено ${skipped}";

  static String m92(changed, unchanged, skipped, failed) =>
      "Синхронизация подписок завершена: обновлено ${changed}, уже актуально ${unchanged}, пропущено ${skipped}, с ошибкой ${failed}";

  static String m93(name, reason) =>
      "Не удалось обновить профиль ${name}. Причина: ${reason}. Что делать: убедитесь, что сеть телефона открывает веб-страницы, а срок ссылки подписки не истёк (уточните у поставщика), затем нажмите кнопку обновления этого профиля.";

  static String m94(name) =>
      "${name} — набор правил из подписанного пакета; загруженное содержимое не применено, действует подписанная версия";

  static String m95(name) => "${name} загружен";

  static String m96(name) => "${name} обновлён";

  static String m97(name) => "${name} уже актуален";

  static String m98(count) => "Провайдеров: ${count}";

  static String m99(count) => "Провайдеры обновлены (${count})";

  static String m100(count) => "Наборы прокси обновлены (${count})";

  static String m101(count) => "Наборы правил обновлены (${count})";

  static String m102(changed, verified) =>
      "Обновлено провайдеров: ${changed}, проверено актуальных: ${verified}";

  static String m103(changed, verified) =>
      "Обновлено наборов прокси: ${changed}, проверено актуальных: ${verified}";

  static String m104(changed, verified) =>
      "Обновлено наборов правил: ${changed}, проверено актуальных: ${verified}";

  static String m105(count) => "Проверено провайдеров: ${count}, все актуальны";

  static String m106(count) =>
      "Проверено наборов прокси: ${count}, все актуальны";

  static String m107(count) =>
      "Проверено наборов правил: ${count}, все актуальны";

  static String m108(terms) =>
      "В Cloudflare будет зарегистрировано новое устройство WARP. Продолжая, вы принимаете ${terms}.";

  static String m109(size) => "Загрузка резервной копии (${size})…";

  static String m110(count) => "Добавить: ${count}";

  static String m111(count) => "Удалить: ${count}";

  static String m112(index, time) =>
      "Разрешено правилом #${index} · ${time} мс";

  static String m113(ips) => "Совпадение в hosts: ${ips}";

  static String m114(total, index) => "Правил: ${total}, совпало #${index}";

  static String m115(total) => "Правил: ${total}";

  static String m116(count) => "Правил: ${count}";

  static String m117(count, group) =>
      "Правил: ${count}, входит в группу ${group}";

  static String m118(rule) =>
      "${rule}\n\nПравило встанет первым в добавленных правилах этого профиля (переопределение включено) и применится сразу. Больше ничего не меняется.";

  static String m119(name) =>
      "Ошибка загрузки: профиль ссылается на набор правил «${name}», но в итоговой конфигурации такого набора нет, и ядро не может её загрузить. Что делать: ① если эта ссылка есть в самой подписке, запросите у поставщика полную конфигурацию с полным разделом rule-providers или импортируйте другой полный профиль; ② ссылка могла остаться в настройках DNS — откройте «Подробности → Конфигурация ядра → DNS», проверьте fake-ip-filter и nameserver-policy, удалите записи, содержащие «${name}», и повторите.";

  static String m120(count) => "Проверено правил: ${count}";

  static String m121(count) => "Удалено: ${count}";

  static String m122(count) => "Выбрано: ${count}";

  static String m123(reason) =>
      "Не удалось запустить или остановить службу. Причина: ${reason}. Что делать: если в причине сказано, что порт уже используется, закройте другое прокси-приложение, использующее этот порт, или выберите другой порт в «Подробности → Конфигурация ядра → Общие»; если причина связана с профилем, переключитесь на профиль, который импортируется без ошибок; если снова не получится, полностью закройте приложение и откройте его заново.";

  static String m124(count) =>
      "Несколько — ${count} параллельных соединений для полной загрузки канала";

  static String m125(provider) =>
      "Выход может блокировать тесты ${provider}. Смените источник теста или выход.";

  static String m126(protocol, fallback) =>
      "${protocol} недоступен, используется ${fallback}";

  static String m127(count) => "Соединений: ${count}";

  static String m128(provider) => "Переключить на ${provider}";

  static String m129(size) => "Освобождено ${size}";

  static String m130(error) =>
      "Не удалось подтвердить, что эти настройки применены к текущему профилю: ${error}";

  static String m131(error) =>
      "Не удалось применить настройки Tailscale: ${error}";

  static String m132(name) =>
      "Выход активен: интернет-трафик идёт через ${name}; маршрутизация через прокси приостановлена, локальная сеть остаётся напрямую. Выберите «Нет», чтобы вернуть маршрутизацию через прокси";

  static String m133(name) =>
      "Выход ${name} выбран, не проверен: откройте любую веб-страницу; когда подтвердится, что трафик идёт через выход, здесь появится «Выход активен».";

  static String m134(name) =>
      "Пусто = автоматически (${name}). Оставьте как есть.";

  static String m135(days) =>
      "Ключ этого устройства истекает через ${days} дн., и устройство отключится. Отключите срок действия ключа для этого устройства в консоли администратора или войдите снова до истечения.";

  static String m136(detail) =>
      "Последняя попытка подключения не удалась: ${detail}";

  static String m137(front) =>
      "Собственное соединение Tailscale сейчас идёт через: ${front}";

  static String m138(error) => "Не удалось выйти: ${error}";

  static String m139(suffix) => "Имена MagicDNS оканчиваются на .${suffix}";

  static String m140(count) => "Не в сети: ${count}";

  static String m141(count) => "В сети: ${count}";

  static String m142(region, ms) => "Через DERP ${region} - ${ms} ms";

  static String m143(ms) => "Напрямую - ${ms} ms";

  static String m144(ms) => "Через peer-ретранслятор - ${ms} ms";

  static String m145(ip) => "Это устройство: ${ip}";

  static String m146(count) => "Маршрутов подсетей: ${count}";

  static String m147(reason) =>
      "Не удалось загрузить обновление. Причина: ${reason}. Что делать: проверьте сеть и повторите из раздела проверки обновлений; если снова не получится, скачайте пакет со страницы релизов GitHub.";

  static String m148(reason) =>
      "Не удалось запустить установщик. Причина: ${reason}. Что делать: откройте загруженный файл сами из папки кэша приложения или скачайте пакет со страницы релизов GitHub и установите вручную.";

  static String m149(success, failed) =>
      "Обновление завершено: успешно ${success}, с ошибкой ${failed}";

  static String m150(changed, verified, failed) =>
      "Обновление завершено: обновлено ${changed}, проверено актуальных ${verified}, ошибок ${failed}";

  static String m151(label) => "${label} должен быть URL";

  static String m152(count) =>
      "${Intl.plural(count, one: 'год', few: 'года', many: 'лет', other: 'лет')}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("О программе"),
    "accessControl": MessageLookupByLibrary.simpleMessage(
      "Маршрутизация приложений",
    ),
    "accessControlAllowDesc": MessageLookupByLibrary.simpleMessage(
      "Только выбранные приложения используют VPN",
    ),
    "accessControlDesc": MessageLookupByLibrary.simpleMessage(
      "Белый и чёрный списки приложений",
    ),
    "accessControlNotAllowDesc": MessageLookupByLibrary.simpleMessage(
      "Выбранные приложения исключены из VPN",
    ),
    "accessGuideAppListBody": MessageLookupByLibrary.simpleMessage(
      "Чтобы построить список приложений на предыдущем экране, это приложение заявляет разрешение Android QUERY_ALL_PACKAGES, которое позволяет перечислять установленные на устройстве приложения — только их названия и имена пакетов, ничего больше. Без этой возможности маршрутизация по приложениям не работает: приложению нужно знать, какие приложения есть на устройстве, чтобы вы могли их выбрать, а ядру — сопоставлять каждое соединение с приложением, которое его создало. Список установленных приложений читается и используется только на этом устройстве и только для этой функции. Он никогда не отправляется, не передаётся третьим лицам и не записывается в резервные копии или журналы.",
    ),
    "accessGuideAppListTitle": MessageLookupByLibrary.simpleMessage(
      "Почему приложение видит установленные приложения",
    ),
    "accessGuideTitle": MessageLookupByLibrary.simpleMessage(
      "Справка по маршрутизации приложений",
    ),
    "accessGuideWhatBody": MessageLookupByLibrary.simpleMessage(
      "Маршрутизация по приложениям позволяет для каждого приложения выбрать, идёт ли его трафик через прокси или напрямую. Включите «Маршрутизацию приложений», выберите режим — «Белый список» (только выбранные приложения используют VPN-туннель) или «Чёрный список» (все приложения, кроме выбранных), — и отметьте приложения. Неотмеченные приложения следуют правилу режима по умолчанию. Если VPN уже работает, изменения переключателя, режима или списков вступят в силу только после переподключения — на странице появится напоминание с кнопкой переподключения.",
    ),
    "accessGuideWhatTitle": MessageLookupByLibrary.simpleMessage(
      "Что такое маршрутизация по приложениям?",
    ),
    "accessPendingReconnect": MessageLookupByLibrary.simpleMessage(
      "Изменения вступят в силу после переподключения",
    ),
    "accessReconnectNow": MessageLookupByLibrary.simpleMessage(
      "Переподключиться",
    ),
    "account": MessageLookupByLibrary.simpleMessage("Аккаунт"),
    "action": MessageLookupByLibrary.simpleMessage("Действие"),
    "action_mode": MessageLookupByLibrary.simpleMessage("Переключить режим"),
    "action_proxy": MessageLookupByLibrary.simpleMessage("Системный прокси"),
    "action_start": MessageLookupByLibrary.simpleMessage("Запуск/Остановка"),
    "action_tun": MessageLookupByLibrary.simpleMessage("Режим TUN"),
    "action_view": MessageLookupByLibrary.simpleMessage("Показать/Скрыть"),
    "activeGoroutines": MessageLookupByLibrary.simpleMessage("Горутины"),
    "add": MessageLookupByLibrary.simpleMessage("Добавить"),
    "addBundleMember": MessageLookupByLibrary.simpleMessage(
      "Добавить участников",
    ),
    "addNode": MessageLookupByLibrary.simpleMessage("Добавить узел"),
    "addNodeDesc": MessageLookupByLibrary.simpleMessage(
      "Буфер обмена, QR-код, файл или вручную",
    ),
    "addProfile": MessageLookupByLibrary.simpleMessage("Добавить профиль"),
    "addRegion": MessageLookupByLibrary.simpleMessage("Добавить регион"),
    "addRoute": MessageLookupByLibrary.simpleMessage("Управление маршрутами"),
    "addRule": MessageLookupByLibrary.simpleMessage("Добавить правило"),
    "addRuleFromConnection": MessageLookupByLibrary.simpleMessage(
      "Добавить правило для этой цели",
    ),
    "addRuleSet": MessageLookupByLibrary.simpleMessage("Добавить набор правил"),
    "addTunnel": MessageLookupByLibrary.simpleMessage(
      "Добавить перенаправление",
    ),
    "addUser": MessageLookupByLibrary.simpleMessage("Добавить пользователя"),
    "addedOriginRules": MessageLookupByLibrary.simpleMessage(
      "Добавить к исходным правилам",
    ),
    "address": MessageLookupByLibrary.simpleMessage("Адрес"),
    "addressHelp": MessageLookupByLibrary.simpleMessage("Адрес сервера WebDAV"),
    "addressTip": MessageLookupByLibrary.simpleMessage(
      "Введите полный адрес WebDAV, начинающийся с http:// или https://.",
    ),
    "adminAutoLaunch": MessageLookupByLibrary.simpleMessage(
      "Автозапуск от администратора",
    ),
    "adminAutoLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "Автозапуск с правами администратора",
    ),
    "advancedSettings": MessageLookupByLibrary.simpleMessage(
      "Расширенные настройки",
    ),
    "ageCipherText": MessageLookupByLibrary.simpleMessage(
      "Шифртекст (-----BEGIN AGE ENCRYPTED FILE-----)",
    ),
    "ageDecryptFailed": MessageLookupByLibrary.simpleMessage(
      "Расшифровка не удалась. Проверьте, что секретный ключ соответствует этим данным и полный, затем повторите.",
    ),
    "ageEncryptFailed": MessageLookupByLibrary.simpleMessage(
      "Шифрование не удалось. Проверьте, что публичный ключ каждого получателя полный и действительный, затем повторите.",
    ),
    "ageFileTooLarge": MessageLookupByLibrary.simpleMessage(
      "Файл слишком большой (макс. 8 МБ)",
    ),
    "ageGenerateKeyPair": MessageLookupByLibrary.simpleMessage(
      "Новая пара ключей",
    ),
    "ageInputRequired": MessageLookupByLibrary.simpleMessage(
      "Введите текст или выберите файл",
    ),
    "ageKeyGenerateTitle": MessageLookupByLibrary.simpleMessage(
      "Генерация ключа Age",
    ),
    "ageKeyHybridTip": MessageLookupByLibrary.simpleMessage(
      "Постквантовый гибридный ключ. Надёжнее, но открытый ключ намного длиннее и требует age v1.3 или новее.",
    ),
    "ageKeyPairGeneratedSuccess": MessageLookupByLibrary.simpleMessage(
      "Пара ключей X25519 создана, сохраните её в надёжном месте",
    ),
    "ageKeyType": MessageLookupByLibrary.simpleMessage("Тип ключа"),
    "ageNotEncrypted": MessageLookupByLibrary.simpleMessage(
      "Содержимое не зашифровано Age",
    ),
    "ageOutput": MessageLookupByLibrary.simpleMessage("Результат"),
    "agePlainText": MessageLookupByLibrary.simpleMessage("Открытый текст"),
    "agePrivateKeyLabel": MessageLookupByLibrary.simpleMessage(
      "Приватный ключ",
    ),
    "agePrivateKeyRequired": MessageLookupByLibrary.simpleMessage(
      "Пожалуйста, сначала введите корректный приватный ключ Age",
    ),
    "agePublicKeyLabel": MessageLookupByLibrary.simpleMessage("Публичный ключ"),
    "ageRecipientRequired": MessageLookupByLibrary.simpleMessage(
      "Укажите хотя бы один открытый ключ",
    ),
    "ageRecipients": MessageLookupByLibrary.simpleMessage(
      "Открытые ключи получателей",
    ),
    "ageRecipientsHint": MessageLookupByLibrary.simpleMessage(
      "Можно несколько, по одному ключу age1… на строку",
    ),
    "ageSecretKeyInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Пожалуйста, введите корректный приватный ключ Age (должен начинаться с AGE-SECRET-KEY-)",
    ),
    "ageSecretKeyOptional": MessageLookupByLibrary.simpleMessage(
      "Приватный ключ Age (необязательно)",
    ),
    "ageTabDecrypt": MessageLookupByLibrary.simpleMessage("Расшифровать"),
    "ageTabEncrypt": MessageLookupByLibrary.simpleMessage("Зашифровать"),
    "ageTabKeys": MessageLookupByLibrary.simpleMessage("Ключи"),
    "ageTool": MessageLookupByLibrary.simpleMessage(
      "Шифрование и расшифровка Age",
    ),
    "ageToolDesc": MessageLookupByLibrary.simpleMessage(
      "Создаёт ключи Age, шифрует текст и конфиги для выбранного получателя и расшифровывает полученные",
    ),
    "ageToolDescShort": MessageLookupByLibrary.simpleMessage(
      "Ключи и шифрование текста и конфигов",
    ),
    "ageToolTip": MessageLookupByLibrary.simpleMessage(
      "Всё выполняется локально, закрытые ключи не сохраняются и не передаются.",
    ),
    "ageUseForEncrypt": MessageLookupByLibrary.simpleMessage(
      "Использовать для шифрования",
    ),
    "ageUseProfileKey": MessageLookupByLibrary.simpleMessage(
      "Ключ текущего профиля",
    ),
    "ago": MessageLookupByLibrary.simpleMessage(" назад"),
    "agree": MessageLookupByLibrary.simpleMessage("Согласен"),
    "allApps": MessageLookupByLibrary.simpleMessage("Все приложения"),
    "allocatedMemory": MessageLookupByLibrary.simpleMessage("Выделено"),
    "allowBypass": MessageLookupByLibrary.simpleMessage("Разрешить обход VPN"),
    "allowBypassDesc": MessageLookupByLibrary.simpleMessage(
      "Некоторые приложения смогут обходить VPN",
    ),
    "allowDirectQuic": MessageLookupByLibrary.simpleMessage(
      "Разрешить прямой QUIC",
    ),
    "allowDirectQuicDesc": MessageLookupByLibrary.simpleMessage(
      "Прямой QUIC разрешён, прокси-QUIC блокируется",
    ),
    "allowLan": MessageLookupByLibrary.simpleMessage("LAN доступ"),
    "allowLanDesc": MessageLookupByLibrary.simpleMessage(
      "Разрешить доступ из локальной сети",
    ),
    "alreadyInWhitelist": MessageLookupByLibrary.simpleMessage(
      "Уже в белом списке",
    ),
    "alwaysShowTitleBar": MessageLookupByLibrary.simpleMessage(
      "Кнопки заголовка",
    ),
    "alwaysShowTitleBarDesc": MessageLookupByLibrary.simpleMessage(
      "Всегда показывать кнопки в правом верхнем углу",
    ),
    "analyzeLogPrompt": m0,
    "app": MessageLookupByLibrary.simpleMessage("Приложение"),
    "appAccessControl": MessageLookupByLibrary.simpleMessage(
      "Маршрутизация приложений",
    ),
    "appAccessControlDesc": MessageLookupByLibrary.simpleMessage(
      "Для каждого приложения отдельно: через прокси или напрямую",
    ),
    "appDesc": MessageLookupByLibrary.simpleMessage("Настройки приложения"),
    "appearancePreview": MessageLookupByLibrary.simpleMessage(
      "Предпросмотр внешнего вида",
    ),
    "application": MessageLookupByLibrary.simpleMessage("Приложение"),
    "applicationDesc": MessageLookupByLibrary.simpleMessage(
      "Настройки приложения",
    ),
    "applyManaged": MessageLookupByLibrary.simpleMessage(
      "Применить к управляемым профилям",
    ),
    "applyManagedDesc": MessageLookupByLibrary.simpleMessage(
      "Одновременно действует для всех профилей в управляемом режиме",
    ),
    "authorized": MessageLookupByLibrary.simpleMessage("Авторизован"),
    "auto": MessageLookupByLibrary.simpleMessage("Авто"),
    "autoBackup": MessageLookupByLibrary.simpleMessage(
      "Автоматическое резервирование",
    ),
    "autoBackupDesc": MessageLookupByLibrary.simpleMessage(
      "Автобэкап при изменении профилей",
    ),
    "autoBackupFailed": m1,
    "autoBackupNeedsPassword": MessageLookupByLibrary.simpleMessage(
      "Автоматическое резервное копирование пропущено: сначала задайте пароль резервной копии (незашифрованные загрузки заблокированы)",
    ),
    "autoBackupSuccess": MessageLookupByLibrary.simpleMessage(
      "Резервная копия автоматически сохранена в WebDAV",
    ),
    "autoCheckUpdate": MessageLookupByLibrary.simpleMessage("Автообновление"),
    "autoCheckUpdateDesc": MessageLookupByLibrary.simpleMessage(
      "Проверка обновлений при запуске",
    ),
    "autoCloseConnections": MessageLookupByLibrary.simpleMessage(
      "Автозакрытие соединений",
    ),
    "autoCloseConnectionsDesc": MessageLookupByLibrary.simpleMessage(
      "Закрывать соединения при смене узла",
    ),
    "autoLaunch": MessageLookupByLibrary.simpleMessage("Автозапуск"),
    "autoLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "Запуск при старте системы",
    ),
    "autoLaunchFailed": MessageLookupByLibrary.simpleMessage(
      "Настройка автозапуска не применилась и возвращена к фактическому состоянию",
    ),
    "autoLaunchStaleFailed": MessageLookupByLibrary.simpleMessage(
      "Задача автозапуска всё ещё указывает на старый путь и не смогла исправиться сама; выключите и включите автозапуск в настройках и разрешите запрос",
    ),
    "autoRun": MessageLookupByLibrary.simpleMessage("Автоподключение"),
    "autoRunDesc": MessageLookupByLibrary.simpleMessage(
      "Подключаться при запуске приложения",
    ),
    "autoScroll": MessageLookupByLibrary.simpleMessage("Автопрокрутка"),
    "autoSetSystemDns": MessageLookupByLibrary.simpleMessage(
      "Автоматически настроить системный DNS",
    ),
    "autoStickyHeader": MessageLookupByLibrary.simpleMessage("Закрепить"),
    "autoUpdate": MessageLookupByLibrary.simpleMessage("Автообновление"),
    "autoUpdateDesc": MessageLookupByLibrary.simpleMessage(
      "Автообновление по заданному интервалу",
    ),
    "autoUpdateInterval": MessageLookupByLibrary.simpleMessage(
      "Интервал автообновления (минуты)",
    ),
    "autonomousActivateCustom": MessageLookupByLibrary.simpleMessage(
      "Перейти к пользовательскому",
    ),
    "autonomousAddRule": MessageLookupByLibrary.simpleMessage(
      "Добавить правило",
    ),
    "autonomousBaseMode": MessageLookupByLibrary.simpleMessage("Базовый режим"),
    "autonomousBundleLocked": MessageLookupByLibrary.simpleMessage(
      "Управляемая маршрутизация пакета уже встроена; сверху можно добавить свои правила",
    ),
    "autonomousCategoryScope": MessageLookupByLibrary.simpleMessage("Область"),
    "autonomousCategoryTools": MessageLookupByLibrary.simpleMessage(
      "Импорт и экспорт",
    ),
    "autonomousConditionDomain": MessageLookupByLibrary.simpleMessage("Домен"),
    "autonomousConditionDomainKeyword": MessageLookupByLibrary.simpleMessage(
      "Ключевое слово домена",
    ),
    "autonomousConditionDomainRegex": MessageLookupByLibrary.simpleMessage(
      "Регулярное выражение домена",
    ),
    "autonomousConditionDomainSuffix": MessageLookupByLibrary.simpleMessage(
      "Суффикс домена",
    ),
    "autonomousConditionGeoip": MessageLookupByLibrary.simpleMessage(
      "Страна / регион (GEOIP)",
    ),
    "autonomousConditionGeosite": MessageLookupByLibrary.simpleMessage(
      "Категория сайтов (GEOSITE)",
    ),
    "autonomousConditionIpCidr": MessageLookupByLibrary.simpleMessage(
      "Диапазон IP (CIDR)",
    ),
    "autonomousConditionIpCidr6": MessageLookupByLibrary.simpleMessage(
      "Диапазон IPv6 (CIDR)",
    ),
    "autonomousConditionNetwork": MessageLookupByLibrary.simpleMessage(
      "Сеть (tcp/udp)",
    ),
    "autonomousConditionPackage": MessageLookupByLibrary.simpleMessage(
      "Имя пакета приложения",
    ),
    "autonomousConditionPort": MessageLookupByLibrary.simpleMessage("Порт"),
    "autonomousConditionProcess": MessageLookupByLibrary.simpleMessage(
      "Приложение / процесс",
    ),
    "autonomousConditionRuleSet": MessageLookupByLibrary.simpleMessage(
      "Набор правил",
    ),
    "autonomousCurrentEffective": MessageLookupByLibrary.simpleMessage(
      "Сейчас действует",
    ),
    "autonomousCustom": MessageLookupByLibrary.simpleMessage(
      "Пользовательская маршрутизация",
    ),
    "autonomousCustomDesc": MessageLookupByLibrary.simpleMessage(
      "Сначала ваши правила, остальное — по базовому режиму",
    ),
    "autonomousDiversionAction": MessageLookupByLibrary.simpleMessage(
      "Направление",
    ),
    "autonomousDiversionActionCurrent": MessageLookupByLibrary.simpleMessage(
      "Текущий выбор",
    ),
    "autonomousDiversionActionGroup": MessageLookupByLibrary.simpleMessage(
      "Выбранная группа",
    ),
    "autonomousDiversionActionProxy": MessageLookupByLibrary.simpleMessage(
      "Через прокси",
    ),
    "autonomousDiversionAddCondition": MessageLookupByLibrary.simpleMessage(
      "Добавить условие",
    ),
    "autonomousDiversionConditions": MessageLookupByLibrary.simpleMessage(
      "Условия",
    ),
    "autonomousDiversionGroupAdd": MessageLookupByLibrary.simpleMessage(
      "Добавить группу маршрутизации",
    ),
    "autonomousDiversionGroupEdit": MessageLookupByLibrary.simpleMessage(
      "Изменить группу маршрутизации",
    ),
    "autonomousDiversionGroupEmpty": MessageLookupByLibrary.simpleMessage(
      "Групп маршрутизации пока нет. Добавьте одну, чтобы направить класс трафика в одну сторону.",
    ),
    "autonomousDiversionGroupName": MessageLookupByLibrary.simpleMessage(
      "Название группы",
    ),
    "autonomousDiversionGroups": MessageLookupByLibrary.simpleMessage(
      "Группы маршрутизации",
    ),
    "autonomousDiversionGroupsDesc": MessageLookupByLibrary.simpleMessage(
      "Именованный набор условий с одним направлением. Порядок — это приоритет.",
    ),
    "autonomousDiversionHidden": MessageLookupByLibrary.simpleMessage(
      "Скрыто на странице прокси",
    ),
    "autonomousDiversionInvalid": MessageLookupByLibrary.simpleMessage(
      "Укажите название, хотя бы одно условие и направление.",
    ),
    "autonomousDiversionLogic": MessageLookupByLibrary.simpleMessage(
      "Связь условий",
    ),
    "autonomousDiversionLogicAnd": MessageLookupByLibrary.simpleMessage(
      "Все совпадают (AND)",
    ),
    "autonomousDiversionLogicOr": MessageLookupByLibrary.simpleMessage(
      "Любое совпадает (OR)",
    ),
    "autonomousDiversionTargetGroup": MessageLookupByLibrary.simpleMessage(
      "Название выбранной группы",
    ),
    "autonomousDragToReorder": MessageLookupByLibrary.simpleMessage(
      "Перетащите, чтобы изменить порядок",
    ),
    "autonomousDuplicateRule": MessageLookupByLibrary.simpleMessage(
      "Такое правило уже есть",
    ),
    "autonomousEditRule": MessageLookupByLibrary.simpleMessage(
      "Изменить правило",
    ),
    "autonomousExport": MessageLookupByLibrary.simpleMessage("Экспорт правил"),
    "autonomousExported": MessageLookupByLibrary.simpleMessage(
      "Скопировано в буфер обмена",
    ),
    "autonomousFollowGlobal": MessageLookupByLibrary.simpleMessage(
      "Следовать глобальному",
    ),
    "autonomousFollowGlobalDesc": m2,
    "autonomousFromGlobal": MessageLookupByLibrary.simpleMessage(
      "Из глобального значения",
    ),
    "autonomousGenerateRule": MessageLookupByLibrary.simpleMessage(
      "Создать правило маршрутизации",
    ),
    "autonomousGenerateRuleDesc": MessageLookupByLibrary.simpleMessage(
      "Заполнено по этому соединению. Проверьте, выберите направление и сохраните.",
    ),
    "autonomousGenerateRuleNoProfile": MessageLookupByLibrary.simpleMessage(
      "Сначала выберите профиль, затем создайте правило из соединения.",
    ),
    "autonomousGenerateRuleSaved": MessageLookupByLibrary.simpleMessage(
      "Правило добавлено в пользовательскую маршрутизацию этого профиля",
    ),
    "autonomousGlobal": MessageLookupByLibrary.simpleMessage(
      "Глобальное значение",
    ),
    "autonomousGlobalDesc": MessageLookupByLibrary.simpleMessage(
      "Применяется ко всем профилям без собственного выбора",
    ),
    "autonomousGuideGroupsBody": MessageLookupByLibrary.simpleMessage(
      "Что: группа объединяет несколько условий в одно направление. По умолчанию пресеты выключены. Как: включите пресет или добавьте свою группу; порядок — приоритет. Эффект: в пользовательском режиме группы действуют раньше обычных правил. Проблема: группа на отсутствующую прокси-группу не пропустит трафик.",
    ),
    "autonomousGuideGroupsTitle": MessageLookupByLibrary.simpleMessage(
      "Группы правил и пресеты",
    ),
    "autonomousGuideInboundBody": MessageLookupByLibrary.simpleMessage(
      "Что: решает, какие приложения вообще входят в прокси. По умолчанию — как в настройке по приложениям. Как: перечислите пакеты на Android или процессы на рабочем столе, списком разрешённых или запрещённых. Эффект: запрещённые идут напрямую до исходящих правил. Проблема: неверное имя просто никогда не совпадёт.",
    ),
    "autonomousGuideInboundTitle": MessageLookupByLibrary.simpleMessage(
      "Входящая маршрутизация",
    ),
    "autonomousGuideManagedBody": MessageLookupByLibrary.simpleMessage(
      "Что: перед включением управляемой маршрутизации предпросмотр перечисляет, что будет скорректировано, что нельзя проверить и что останется нетронутым.\nПо умолчанию: непроверяемые правила оставляются в покое.\nКак: прочитайте три категории, затем подтвердите или отмените — отмена ничего не меняет.\nЭффект: зарубежный прямой трафик переходит на прокси; прямой Китай, ручные выборы и узлы остаются.\nПроблема: управляемая маршрутизация пакетного профиля встроена; вместо этого наложите поверх пользовательские правила.",
    ),
    "autonomousGuideManagedTitle": MessageLookupByLibrary.simpleMessage(
      "Предпросмотр управляемого режима",
    ),
    "autonomousGuideModesBody": MessageLookupByLibrary.simpleMessage(
      "Что: «Как в подписке» запускает подписку точно как написано. «Управляемый» отправляет Китай напрямую, а всё остальное через прокси, и только после предпросмотра и подтверждения. «Пользовательский» ставит ваши правила первыми, а под ними — как в подписке или управляемый режим.\nПо умолчанию: как в подписке — ничего не переписывается, пока вы не выберете.\nКак: выберите режим на этой странице; профиль может следовать глобальному значению по умолчанию или иметь собственный выбор.\nЭффект: выбор — это ваш собственный слой; сам файл подписки никогда не редактируется.\nПроблема: если трафик выглядит неправильно, сначала проверьте текущий действующий режим вверху страницы.",
    ),
    "autonomousGuideModesTitle": MessageLookupByLibrary.simpleMessage(
      "Режимы: исходный, управляемый, пользовательский",
    ),
    "autonomousGuidePackagesBody": MessageLookupByLibrary.simpleMessage(
      "Что: пакет правил с параметрами, которым можно делиться. По умолчанию ничего не включается само. Как: импортируйте YAML, посмотрите превью, заполните параметры и включите. Эффект: в начало, в конец или замена определяют место слияния; замена и высокий риск спрашивают ещё раз. Проблема: экспорт никогда не несёт значения ваших параметров.",
    ),
    "autonomousGuidePackagesTitle": MessageLookupByLibrary.simpleMessage(
      "Пакеты переопределения",
    ),
    "autonomousGuidePriorityBody": MessageLookupByLibrary.simpleMessage(
      "Что: ваши правила побеждают первыми (этого профиля, затем глобальные), затем выбранный режим, затем запасной вариант подписки.\nПо умолчанию: профиль следует глобальному значению, пока вы не зададите его собственный режим.\nКак: глобальные правила редактируются на глобальной странице; на странице профиля они показаны только для чтения.\nЭффект: правила работают только в пользовательском режиме — в других режимах они спят и никогда не удаляются.\nПроблема: правило, которое кажется игнорируемым, обычно спит; проверьте действующий режим.",
    ),
    "autonomousGuidePriorityTitle": MessageLookupByLibrary.simpleMessage(
      "Приоритет и наследование",
    ),
    "autonomousGuideRulesBody": MessageLookupByLibrary.simpleMessage(
      "Что: каждое правило совпадает с чем-то (домен, IP, процесс, порт) и отправляет это к цели: DIRECT, REJECT или прокси-группе, которая действительно существует в этом профиле.\nПо умолчанию: новое правило нацелено на главную прокси-группу профиля, если она найдена, иначе на DIRECT.\nКак: добавляйте, редактируйте, переупорядочивайте или отключайте правила; порядок — это приоритет.\nЭффект: включённые правила ставятся перед правилами подписки.\nПроблема: целевая группа, которой не существует, не может нести трафик — выбирайте из предложенных групп.",
    ),
    "autonomousGuideRulesTitle": MessageLookupByLibrary.simpleMessage(
      "Ваши правила и направления",
    ),
    "autonomousGuideSceneBody": MessageLookupByLibrary.simpleMessage(
      "Что: при совпадении имени Wi-Fi или сотовой сети переключает группу, подключает или отключает. По умолчанию выключено и ничего не читается до включения сцены. Как: добавьте сцену и выдайте разрешение Wi-Fi, если попросят. Эффект: побеждает первая совпавшая сцена; SSID остаётся на устройстве, логи редактируются. Проблема: без разрешения честно показывается «не читается», без догадок.",
    ),
    "autonomousGuideSceneTitle": MessageLookupByLibrary.simpleMessage(
      "Сцены по SSID",
    ),
    "autonomousGuideSubscriptionBody": MessageLookupByLibrary.simpleMessage(
      "Что: отключение правил подписки глобально, для профиля или по одному. По умолчанию все включены. Как: только переключатели; текст подписки не меняется. Эффект: выключенное правило просто не работает. Проблема: ошибка отправит трафик не туда.",
    ),
    "autonomousGuideSubscriptionTitle": MessageLookupByLibrary.simpleMessage(
      "Выключатели правил подписки",
    ),
    "autonomousGuideTitle": MessageLookupByLibrary.simpleMessage(
      "Справка по автономной маршрутизации",
    ),
    "autonomousGuideToolsBody": MessageLookupByLibrary.simpleMessage(
      "Что: импорт сначала показывает предпросмотр — что будет добавлено, дубликаты и нераспознанные строки — и записывает только после вашего подтверждения. «Тест совпадения» судит только ваш слой правил и называет то, что не может определить.\nПо умолчанию: без подтверждения ничего не записывается.\nКак: экспорт копирует правила как JSON; каждое изменение попадает в историю.\nЭффект: восстановление оригинала очищает ваши правила здесь и возвращает к виду как написано.\nПроблема: восстановление можно отменить из истории изменений.",
    ),
    "autonomousGuideToolsTitle": MessageLookupByLibrary.simpleMessage(
      "Импорт, проверка, история, восстановление",
    ),
    "autonomousHistory": MessageLookupByLibrary.simpleMessage(
      "История изменений",
    ),
    "autonomousImport": MessageLookupByLibrary.simpleMessage("Импорт правил"),
    "autonomousImportConfirm": MessageLookupByLibrary.simpleMessage(
      "Импортировать эти правила",
    ),
    "autonomousImportDuplicates": m3,
    "autonomousImportHint": MessageLookupByLibrary.simpleMessage(
      "Вставьте строки правил, список YAML или экспортированный JSON",
    ),
    "autonomousImportPreviewTitle": MessageLookupByLibrary.simpleMessage(
      "Предпросмотр импорта",
    ),
    "autonomousImportRejected": m4,
    "autonomousImportWillAdd": m5,
    "autonomousImported": m6,
    "autonomousInboundAndroidOnly": MessageLookupByLibrary.simpleMessage(
      "Управление входящим трафиком по приложениям на этой платформе доступно только на Android.",
    ),
    "autonomousInboundDesc": MessageLookupByLibrary.simpleMessage(
      "Определяет, какие приложения вообще попадают в прокси, до исходящей маршрутизации.",
    ),
    "autonomousInboundListHint": MessageLookupByLibrary.simpleMessage(
      "По одному в строке",
    ),
    "autonomousInboundMode": MessageLookupByLibrary.simpleMessage(
      "Какие приложения входят",
    ),
    "autonomousInboundModeAccept": MessageLookupByLibrary.simpleMessage(
      "Только перечисленные",
    ),
    "autonomousInboundModeFollow": MessageLookupByLibrary.simpleMessage(
      "Как в настройке по приложениям",
    ),
    "autonomousInboundModeReject": MessageLookupByLibrary.simpleMessage(
      "Перечисленные не входят",
    ),
    "autonomousInboundPackageDesc": MessageLookupByLibrary.simpleMessage(
      "Имена пакетов Android, по одному в строке.",
    ),
    "autonomousInboundPerAppDesc": MessageLookupByLibrary.simpleMessage(
      "Для каждого приложения: через прокси или напрямую (Android).",
    ),
    "autonomousInboundProcessDesc": MessageLookupByLibrary.simpleMessage(
      "На компьютере идентичность — имя процесса. Это настольный эквивалент управления по приложениям.",
    ),
    "autonomousInboundSection": MessageLookupByLibrary.simpleMessage(
      "Входящая маршрутизация",
    ),
    "autonomousInheritedRules": MessageLookupByLibrary.simpleMessage(
      "Наследуется от глобальных (только чтение)",
    ),
    "autonomousInheritedRulesDesc": MessageLookupByLibrary.simpleMessage(
      "В пользовательском режиме глобальные правила идут после правил этого профиля. Изменять их можно на глобальной странице.",
    ),
    "autonomousLeakFound": m7,
    "autonomousLeakReminder": MessageLookupByLibrary.simpleMessage(
      "Напоминание о прямом трафике",
    ),
    "autonomousLeakReminderDesc": MessageLookupByLibrary.simpleMessage(
      "Напоминать, только если зарубежный трафик может пойти напрямую; никогда не исправлять автоматически",
    ),
    "autonomousLegacyManagedOptionsDesc": MessageLookupByLibrary.simpleMessage(
      "Пресеты и направления, используемые управляемой маршрутизацией.",
    ),
    "autonomousLegacyNoProfile": MessageLookupByLibrary.simpleMessage(
      "Откройте автономную маршрутизацию профиля, чтобы изменить его правила переопределения.",
    ),
    "autonomousLegacyOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "Старые правила переопределения и управляемые параметры теперь здесь, внутри автономной маршрутизации, а не отдельными системами.",
    ),
    "autonomousLegacyOverrideRulesDesc": MessageLookupByLibrary.simpleMessage(
      "Изменить правила переопределения этого профиля (бывшая страница переопределения).",
    ),
    "autonomousLegacyOverrideTitle": MessageLookupByLibrary.simpleMessage(
      "Переопределение и управляемые параметры",
    ),
    "autonomousManagedDesc": MessageLookupByLibrary.simpleMessage(
      "Китай напрямую, остальное через прокси; перед включением — предпросмотр",
    ),
    "autonomousModeSection": MessageLookupByLibrary.simpleMessage(
      "Режим маршрутизации",
    ),
    "autonomousMoreSettings": MessageLookupByLibrary.simpleMessage(
      "Дополнительные настройки маршрутизации",
    ),
    "autonomousMoreSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "Группы, пакеты, правила подписки, сцены и входящие приложения.",
    ),
    "autonomousMoveDown": MessageLookupByLibrary.simpleMessage(
      "Переместить вниз",
    ),
    "autonomousMoveUp": MessageLookupByLibrary.simpleMessage(
      "Переместить вверх",
    ),
    "autonomousMyRules": MessageLookupByLibrary.simpleMessage("Мои правила"),
    "autonomousNoGroupsHint": MessageLookupByLibrary.simpleMessage(
      "В этом профиле пока не найдено прокси-групп; DIRECT и REJECT по-прежнему работают.",
    ),
    "autonomousNoRules": MessageLookupByLibrary.simpleMessage(
      "Ваших правил пока нет",
    ),
    "autonomousOriginal": MessageLookupByLibrary.simpleMessage(
      "Как в подписке",
    ),
    "autonomousOriginalDesc": MessageLookupByLibrary.simpleMessage(
      "Подписка работает точно как написана; маршрутизация не переписывается",
    ),
    "autonomousOutboundDesc": MessageLookupByLibrary.simpleMessage(
      "Определяет, куда идёт трафик после входа: режим, ваши правила, правила подписки и сцены.",
    ),
    "autonomousOutboundSection": MessageLookupByLibrary.simpleMessage(
      "Исходящая маршрутизация",
    ),
    "autonomousOverridePackages": MessageLookupByLibrary.simpleMessage(
      "Пакеты переопределения",
    ),
    "autonomousOverridePackagesDesc": MessageLookupByLibrary.simpleMessage(
      "Пакет — это набор групп маршрутизации и несколько настроек для заполнения.",
    ),
    "autonomousPackageChanges": MessageLookupByLibrary.simpleMessage(
      "Что изменится",
    ),
    "autonomousPackageEmpty": MessageLookupByLibrary.simpleMessage(
      "Пакетов пока нет. Импортируйте один, чтобы начать.",
    ),
    "autonomousPackageExport": MessageLookupByLibrary.simpleMessage(
      "Экспорт в YAML",
    ),
    "autonomousPackageGlobal": MessageLookupByLibrary.simpleMessage(
      "Использовать во всех профилях",
    ),
    "autonomousPackageGroupsCount": m8,
    "autonomousPackageHighRiskConfirm": MessageLookupByLibrary.simpleMessage(
      "Этот пакет заявляет скрипты или MITM. Здесь они не выполняются, но включить?",
    ),
    "autonomousPackageImport": MessageLookupByLibrary.simpleMessage(
      "Импортировать пакет",
    ),
    "autonomousPackageImportHint": MessageLookupByLibrary.simpleMessage(
      "Вставьте сюда YAML пакета",
    ),
    "autonomousPackageInstall": MessageLookupByLibrary.simpleMessage(
      "Установить и включить",
    ),
    "autonomousPackageInstallOnly": MessageLookupByLibrary.simpleMessage(
      "Установить без включения",
    ),
    "autonomousPackageInstalled": MessageLookupByLibrary.simpleMessage(
      "Пакет установлен",
    ),
    "autonomousPackageInvalid": MessageLookupByLibrary.simpleMessage(
      "Этот YAML не удалось прочитать как пакет. Проверьте название и группы.",
    ),
    "autonomousPackageManagedPreset": MessageLookupByLibrary.simpleMessage(
      "Пресет управляемой маршрутизации",
    ),
    "autonomousPackageMergeAppend": MessageLookupByLibrary.simpleMessage(
      "Применяется после ваших правил",
    ),
    "autonomousPackageMergePosition": MessageLookupByLibrary.simpleMessage(
      "Где применяется",
    ),
    "autonomousPackageMergePrepend": MessageLookupByLibrary.simpleMessage(
      "Применяется перед вашими правилами",
    ),
    "autonomousPackageMergeReplace": MessageLookupByLibrary.simpleMessage(
      "Заменяет правила подписки",
    ),
    "autonomousPackageNoPermissions": MessageLookupByLibrary.simpleMessage(
      "Нет",
    ),
    "autonomousPackageParamMissing": MessageLookupByLibrary.simpleMessage(
      "Сначала заполните обязательные настройки.",
    ),
    "autonomousPackageParams": MessageLookupByLibrary.simpleMessage(
      "Настройки",
    ),
    "autonomousPackagePermissions": MessageLookupByLibrary.simpleMessage(
      "Запрашиваемые разрешения",
    ),
    "autonomousPackagePreview": MessageLookupByLibrary.simpleMessage(
      "Предпросмотр импорта",
    ),
    "autonomousPackagePreviewDesc": MessageLookupByLibrary.simpleMessage(
      "Проверьте, что изменится, до установки.",
    ),
    "autonomousPackageProfile": MessageLookupByLibrary.simpleMessage(
      "Использовать в этом профиле",
    ),
    "autonomousPackageReplaceConfirm": MessageLookupByLibrary.simpleMessage(
      "Этот пакет заменяет все правила подписки. Включить?",
    ),
    "autonomousPackageRequired": MessageLookupByLibrary.simpleMessage(
      "Обязательно",
    ),
    "autonomousPackageVersion": m9,
    "autonomousPerProfile": MessageLookupByLibrary.simpleMessage(
      "Этот профиль",
    ),
    "autonomousPresetGroups": MessageLookupByLibrary.simpleMessage(
      "Готовые группы",
    ),
    "autonomousPresetGroupsDesc": MessageLookupByLibrary.simpleMessage(
      "Каждый пресет включается и выключается отдельно.",
    ),
    "autonomousPreviewAdjust": MessageLookupByLibrary.simpleMessage(
      "Будет изменено (зарубежный напрямую -> прокси)",
    ),
    "autonomousPreviewConfirm": MessageLookupByLibrary.simpleMessage(
      "Включить управляемую маршрутизацию",
    ),
    "autonomousPreviewTitle": MessageLookupByLibrary.simpleMessage(
      "Предпросмотр перед управляемой маршрутизацией",
    ),
    "autonomousPreviewUncertain": MessageLookupByLibrary.simpleMessage(
      "Нельзя проверить здесь (может быть изменено)",
    ),
    "autonomousPreviewUntouched": MessageLookupByLibrary.simpleMessage(
      "Без изменений (Китай напрямую, ручной выбор, узлы)",
    ),
    "autonomousPriority": MessageLookupByLibrary.simpleMessage(
      "Приоритет: ваши правила > выбранный режим > запасной",
    ),
    "autonomousProbe": MessageLookupByLibrary.simpleMessage(
      "Проверить совпадение",
    ),
    "autonomousProbeHint": MessageLookupByLibrary.simpleMessage(
      "Введите домен, IP, процесс или порт",
    ),
    "autonomousProbeLayerNote": MessageLookupByLibrary.simpleMessage(
      "Здесь проверяется только уровень ваших правил; управляемый уровень и подписка не решаются.",
    ),
    "autonomousProbeMatched": m10,
    "autonomousProbeNoMatch": MessageLookupByLibrary.simpleMessage(
      "Ни одно ваше правило не совпало; решают выбранный режим и подписка",
    ),
    "autonomousProbeUndecidable": m11,
    "autonomousProbeUndecidedLayer": MessageLookupByLibrary.simpleMessage(
      "На этом уровне не решается (нужны данные ядра):",
    ),
    "autonomousQuestionGlobal": MessageLookupByLibrary.simpleMessage(
      "Как должен маршрутизировать глобальный режим по умолчанию?",
    ),
    "autonomousQuestionProfile": MessageLookupByLibrary.simpleMessage(
      "Как должен маршрутизировать этот профиль?",
    ),
    "autonomousRestoreOriginal": MessageLookupByLibrary.simpleMessage(
      "Восстановить исходное",
    ),
    "autonomousRestoreOriginalDesc": m12,
    "autonomousRouting": MessageLookupByLibrary.simpleMessage(
      "Автономная маршрутизация",
    ),
    "autonomousRoutingDesc": MessageLookupByLibrary.simpleMessage(
      "Ваша подписка — ваше решение. Исходный режим ничего не меняет; управляемый и пользовательский — ваш осознанный выбор.",
    ),
    "autonomousRuleInvalid": MessageLookupByLibrary.simpleMessage(
      "Правило неполное или с ошибкой формата",
    ),
    "autonomousRuleNote": MessageLookupByLibrary.simpleMessage("Примечание"),
    "autonomousRuleOptions": MessageLookupByLibrary.simpleMessage(
      "Опции (например, no-resolve)",
    ),
    "autonomousRuleTarget": MessageLookupByLibrary.simpleMessage(
      "Куда направлять",
    ),
    "autonomousRuleType": MessageLookupByLibrary.simpleMessage("Тип"),
    "autonomousRuleValue": MessageLookupByLibrary.simpleMessage(
      "Значение совпадения",
    ),
    "autonomousRulesDormant": MessageLookupByLibrary.simpleMessage(
      "Эти правила неактивны: они работают только в пользовательском режиме. Ничего не удаляется.",
    ),
    "autonomousRulesNotApplied": m13,
    "autonomousSceneActionConnect": MessageLookupByLibrary.simpleMessage(
      "Подключиться",
    ),
    "autonomousSceneActionDirect": MessageLookupByLibrary.simpleMessage(
      "Напрямую",
    ),
    "autonomousSceneActionDisconnect": MessageLookupByLibrary.simpleMessage(
      "Отключиться",
    ),
    "autonomousSceneActionKeep": MessageLookupByLibrary.simpleMessage(
      "Сохранить текущую маршрутизацию",
    ),
    "autonomousSceneActionProxy": MessageLookupByLibrary.simpleMessage(
      "Через прокси",
    ),
    "autonomousSceneActionReject": MessageLookupByLibrary.simpleMessage(
      "Блокировать",
    ),
    "autonomousSceneActionSwitchGroup": MessageLookupByLibrary.simpleMessage(
      "Переключить группу",
    ),
    "autonomousSceneAdd": MessageLookupByLibrary.simpleMessage(
      "Добавить сцену",
    ),
    "autonomousSceneCellular": MessageLookupByLibrary.simpleMessage(
      "Сотовая сеть",
    ),
    "autonomousSceneCellularAction": MessageLookupByLibrary.simpleMessage(
      "В сотовой сети",
    ),
    "autonomousSceneCurrentNetwork": MessageLookupByLibrary.simpleMessage(
      "Текущая сеть",
    ),
    "autonomousSceneDesc": MessageLookupByLibrary.simpleMessage(
      "Переключайте маршрутизацию по имени Wi-Fi или в сотовой сети.",
    ),
    "autonomousSceneEdit": MessageLookupByLibrary.simpleMessage(
      "Изменить сцену",
    ),
    "autonomousSceneEmpty": MessageLookupByLibrary.simpleMessage(
      "Сцен пока нет. Добавьте одну, чтобы переключать маршрутизацию по имени Wi-Fi.",
    ),
    "autonomousSceneEnable": MessageLookupByLibrary.simpleMessage(
      "Включить сцены Wi-Fi",
    ),
    "autonomousSceneEnableDesc": MessageLookupByLibrary.simpleMessage(
      "По умолчанию выключено. Ничего не переключается, пока не включите и не добавите сцену.",
    ),
    "autonomousSceneExcludeSsids": MessageLookupByLibrary.simpleMessage(
      "Исключённые имена Wi-Fi",
    ),
    "autonomousSceneInvalid": MessageLookupByLibrary.simpleMessage(
      "Укажите название сцены и хотя бы одно имя Wi-Fi.",
    ),
    "autonomousSceneName": MessageLookupByLibrary.simpleMessage(
      "Название сцены",
    ),
    "autonomousSceneOffline": MessageLookupByLibrary.simpleMessage(
      "Нет сети / неизвестно",
    ),
    "autonomousSceneOnCellular": MessageLookupByLibrary.simpleMessage(
      "Также при сотовой сети",
    ),
    "autonomousScenePermission": MessageLookupByLibrary.simpleMessage(
      "Для чтения имени Wi-Fi многим системам нужно разрешение на геолокацию / Wi-Fi. Если отказано, сцены просто не переключаются.",
    ),
    "autonomousScenePermissionDenied": MessageLookupByLibrary.simpleMessage(
      "Имя Wi-Fi недоступно (нет разрешения). Сцены Wi-Fi не сработают; сотовые работают.",
    ),
    "autonomousScenePlatformNote": MessageLookupByLibrary.simpleMessage(
      "Различия платформ: Android и iOS прячут имя Wi-Fi за разрешением на геолокацию; настольные системы могут его не отдавать. Если имя недоступно, маршрутизация не меняется.",
    ),
    "autonomousSceneRequestPermission": MessageLookupByLibrary.simpleMessage(
      "Разрешить чтение имени Wi-Fi",
    ),
    "autonomousSceneSsidHint": MessageLookupByLibrary.simpleMessage(
      "По одному имени в строке",
    ),
    "autonomousSceneSsids": MessageLookupByLibrary.simpleMessage(
      "Имена Wi-Fi (SSID)",
    ),
    "autonomousSceneTargetGroup": MessageLookupByLibrary.simpleMessage(
      "Группа для переключения",
    ),
    "autonomousSceneTargetMember": MessageLookupByLibrary.simpleMessage(
      "Участник для выбора (необязательно)",
    ),
    "autonomousSceneTitle": MessageLookupByLibrary.simpleMessage(
      "Сцены Wi-Fi (SSID)",
    ),
    "autonomousSceneWifi": MessageLookupByLibrary.simpleMessage("Сеть Wi-Fi"),
    "autonomousSceneWifiAction": MessageLookupByLibrary.simpleMessage(
      "При совпадении Wi-Fi",
    ),
    "autonomousSearchDesc": MessageLookupByLibrary.simpleMessage(
      "Управляемая маршрутизация, свои правила или подписка как есть — выбор за вами",
    ),
    "autonomousSelectedEffectiveHint": MessageLookupByLibrary.simpleMessage(
      "Действует сразу после выбора. Сохранять не нужно.",
    ),
    "autonomousSubscriptionRuleDisabled": MessageLookupByLibrary.simpleMessage(
      "Отключено вами",
    ),
    "autonomousSubscriptionRules": MessageLookupByLibrary.simpleMessage(
      "Правила подписки",
    ),
    "autonomousSubscriptionRulesCount": m14,
    "autonomousSubscriptionRulesDesc": MessageLookupByLibrary.simpleMessage(
      "Собственные правила подписки, здесь только для чтения. Можно отключать целиком или по одному.",
    ),
    "autonomousSubscriptionRulesEmpty": MessageLookupByLibrary.simpleMessage(
      "Правила подписки этого профиля ещё не прочитаны.",
    ),
    "autonomousSubscriptionRulesEnable": MessageLookupByLibrary.simpleMessage(
      "Использовать правила подписки в этом профиле",
    ),
    "autonomousSubscriptionRulesEnableDesc":
        MessageLookupByLibrary.simpleMessage(
          "Выкл. — этот профиль пропускает правила подписки; ваши правила продолжают действовать.",
        ),
    "autonomousSubscriptionRulesErrorHint":
        MessageLookupByLibrary.simpleMessage(
          "Отключайте отдельное правило, только если оно явно ведёт трафик не туда. Если сомневаетесь, оставьте включённым.",
        ),
    "autonomousSubscriptionRulesGlobalDisable":
        MessageLookupByLibrary.simpleMessage(
          "Отключить правила подписки глобально",
        ),
    "autonomousSubscriptionRulesGlobalDisableDesc":
        MessageLookupByLibrary.simpleMessage(
          "Вкл. — все профили пропускают правила подписки, независимо от настроек каждого.",
        ),
    "autonomousSubscriptionRulesReadOnly": MessageLookupByLibrary.simpleMessage(
      "Текст подписки никогда не изменяется. Отключение — лишь локальный слой, который можно отменить.",
    ),
    "autonomousToolsCategory": MessageLookupByLibrary.simpleMessage(
      "Инструменты",
    ),
    "autonomousToolsCategoryDesc": MessageLookupByLibrary.simpleMessage(
      "Проверьте цель, посмотрите историю изменений, импортируйте или экспортируйте правила.",
    ),
    "autonomousUndo": MessageLookupByLibrary.simpleMessage(
      "Откатить к состоянию до этого",
    ),
    "back": MessageLookupByLibrary.simpleMessage("Назад"),
    "backgroundWatermark": MessageLookupByLibrary.simpleMessage(
      "Фоновый водяной знак",
    ),
    "backgroundWatermarkDesc": MessageLookupByLibrary.simpleMessage(
      "Показывать водяной знак с линейным рисунком хранителя в правом нижнем углу каждой страницы станции.",
    ),
    "backup": MessageLookupByLibrary.simpleMessage("Создать копию"),
    "backupAndRecovery": MessageLookupByLibrary.simpleMessage(
      "Резервное копирование",
    ),
    "backupAndRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "Синхронизация данных через WebDAV или локально",
    ),
    "backupEnableAnyway": MessageLookupByLibrary.simpleMessage(
      "Всё равно включить",
    ),
    "backupEncryptedTip": MessageLookupByLibrary.simpleMessage(
      "Резервная копия зашифрована AES-256",
    ),
    "backupExportAnyway": MessageLookupByLibrary.simpleMessage(
      "Всё равно экспортировать",
    ),
    "backupPassword": MessageLookupByLibrary.simpleMessage(
      "Пароль резервной копии",
    ),
    "backupPasswordDesc": MessageLookupByLibrary.simpleMessage(
      "Шифрование AES-256; пусто — без него",
    ),
    "backupPasswordRequired": MessageLookupByLibrary.simpleMessage(
      "Эта резервная копия зашифрована, введите пароль",
    ),
    "backupPasswordTip": MessageLookupByLibrary.simpleMessage(
      "Не короче 12 символов; поддерживаются только латинские буквы, цифры и символы",
    ),
    "backupPasswordTooShort": MessageLookupByLibrary.simpleMessage(
      "Пароль резервной копии должен быть не короче 12 символов; оставьте пустым, чтобы не шифровать.",
    ),
    "backupPasswordWrong": MessageLookupByLibrary.simpleMessage(
      "Неверный пароль резервной копии. Проверьте пароль и повторите; без пароля, заданного при создании копии, восстановить её нельзя.",
    ),
    "backupSuccess": MessageLookupByLibrary.simpleMessage(
      "Резервное копирование успешно",
    ),
    "backupUnencryptedLocalWarning": MessageLookupByLibrary.simpleMessage(
      "Пароль резервной копии не задан, поэтому этот файл резервной копии не будет зашифрован. Он содержит адреса подписок и учётные данные — любой, кто сможет прочитать файл, сможет прочитать и их. Если файл может покинуть это устройство или храниться в не полностью доверенном месте, отмените и сначала задайте пароль резервной копии.",
    ),
    "backupUnencryptedTip": MessageLookupByLibrary.simpleMessage(
      "Эта резервная копия не зашифрована (пароль не задан)",
    ),
    "backupUnencryptedTitle": MessageLookupByLibrary.simpleMessage(
      "Незашифрованная резервная копия",
    ),
    "backupUnencryptedWarning": MessageLookupByLibrary.simpleMessage(
      "Пароль резервной копии не задан, поэтому эта копия будет отправлена без шифрования. Она содержит адреса подписок и учётные данные — любой, кто сможет прочитать файл на сервере, сможет прочитать и их. Если хранилище не полностью доверенное, отмените и сначала задайте пароль резервной копии.",
    ),
    "backupUploadAnyway": MessageLookupByLibrary.simpleMessage(
      "Всё равно загрузить",
    ),
    "basicConfig": MessageLookupByLibrary.simpleMessage("Конфигурация ядра"),
    "basicConfigDesc": MessageLookupByLibrary.simpleMessage(
      "Глобальное изменение конфигурации ядра",
    ),
    "batteryOptimization": MessageLookupByLibrary.simpleMessage(
      "Оптимизация батареи",
    ),
    "batteryOptimizationDesc": MessageLookupByLibrary.simpleMessage(
      "Запросить добавление в белый список энергосбережения",
    ),
    "bind": MessageLookupByLibrary.simpleMessage("Привязать"),
    "blacklist": MessageLookupByLibrary.simpleMessage("Чёрный список"),
    "blacklistMode": MessageLookupByLibrary.simpleMessage(
      "Режим чёрного списка",
    ),
    "blockComment": MessageLookupByLibrary.simpleMessage("Комментарий"),
    "blockConnection": MessageLookupByLibrary.simpleMessage(
      "Заблокировать соединение",
    ),
    "bpf2socksGuideNotes": MessageLookupByLibrary.simpleMessage(
      "При остановке прокси программы BPF отключаются; сторож убирает остатки после сбоя. Собственный трафик ядра пропускается по метке — точно как в остальных root-режимах. Этот режим и режим VPN никогда не работают вместе.",
    ),
    "bpf2socksGuidePrereq": MessageLookupByLibrary.simpleMessage(
      "Устройство с root-доступом, где этому приложению выданы права суперпользователя, и ядро с включённым eBPF (если eBPF отсутствует, выбор режима делает этот режим неактивным и объясняет причину).",
    ),
    "bpf2socksGuideScenes": MessageLookupByLibrary.simpleMessage(
      "Самый лёгкий путь захвата: программы eBPF на интерфейсах передают трафик прямо в порт SOCKS5 ядра, без устройства TUN и без цепочек iptables. Выбирайте его ради минимальных накладных расходов на ядрах, которые это поддерживают.",
    ),
    "bpf2socksGuideSteps": MessageLookupByLibrary.simpleMessage(
      "1. Откройте «Настройки» и установите режим работы BPF2SOCKS (Root).\n2. Вернитесь и запустите прокси как обычно; выдайте разрешение суперпользователя, если появится запрос.\n3. Чтобы переключиться, сначала остановите прокси, затем выберите другой режим и запустите снова.",
    ),
    "bpf2socksGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "Вариант неактивен: ваше ядро не предоставляет eBPF — используйте вместо него TPROXY или TUN (Root); со стороны приложения это не исправить.\nЗагрузчик не стартует: посмотрите журнал приложения; некоторые фирменные ядра ограничивают загрузку BPF даже при root-доступе.\nТрафик одного интерфейса не захватывается: интерфейсы раздачи появляются и исчезают; сторож переподключается при изменениях — переключите настройку сторожа, если он был выключен.",
    ),
    "builtIn": MessageLookupByLibrary.simpleMessage("Встроенный"),
    "builtInManagedMode": MessageLookupByLibrary.simpleMessage(
      "Встроенный режим",
    ),
    "builtInScript": MessageLookupByLibrary.simpleMessage("Встроенный скрипт"),
    "bundleAddUrl": MessageLookupByLibrary.simpleMessage("Ссылка на подписку"),
    "bundleAddUrlDesc": MessageLookupByLibrary.simpleMessage(
      "Импортировать как новую подписку и добавить",
    ),
    "bundleCheckFailed": MessageLookupByLibrary.simpleMessage(
      "Проверка встроенных данных не удалась",
    ),
    "bundleCollapse": MessageLookupByLibrary.simpleMessage(
      "Свернуть участников",
    ),
    "bundleCollapseDesc": MessageLookupByLibrary.simpleMessage(
      "При включении в списке отображается только информация об объединённой подписке; нажмите в правом нижнем углу карточки, чтобы развернуть или свернуть",
    ),
    "bundleDedupTip": MessageLookupByLibrary.simpleMessage(
      "Одинаковые узлы сохраняются один раз, приоритет у первых участников",
    ),
    "bundleDroppedDesc": m15,
    "bundleExpand": MessageLookupByLibrary.simpleMessage("Развернуть"),
    "bundleFailures": m16,
    "bundleMemberFailed": m17,
    "bundleMemberLimit": m18,
    "bundleMembers": MessageLookupByLibrary.simpleMessage("Участники"),
    "bundleMembersDesc": MessageLookupByLibrary.simpleMessage(
      "Нажмите, чтобы изменить префикс узлов, перетащите для порядка",
    ),
    "bundleNoMembers": MessageLookupByLibrary.simpleMessage(
      "Добавьте хотя бы одного участника",
    ),
    "bundlePendingImport": MessageLookupByLibrary.simpleMessage(
      "Ожидает импорта",
    ),
    "bundleProxies": m19,
    "bundleReportDesc": m20,
    "bundleSummary": m21,
    "bundleVerified": MessageLookupByLibrary.simpleMessage("Пакет проверен"),
    "bundledRuleSetsRestored": MessageLookupByLibrary.simpleMessage(
      "Некоторые файлы правил из комплекта не совпали с подписанным пакетом — их содержимое отличалось от проверенной копии внутри пакета, возможно из-за повреждения файла или вмешательства, — поэтому они были восстановлены из пакета, а непроверенные копии НЕ использовались. Ничего делать не нужно: эта защита работает автоматически. Если это повторяется, переустановите приложение из официального релиза.",
    ),
    "bypassDomain": MessageLookupByLibrary.simpleMessage("Исключить домены"),
    "bypassDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Работает только при включённом системном прокси",
    ),
    "bypassDomainEmptyDesc": MessageLookupByLibrary.simpleMessage(
      "Исключённых доменов нет: такие хосты пойдут через системный прокси. Восстановите встроенные значения ниже или добавьте свои кнопкой +.",
    ),
    "bypassDomainGuideBody": MessageLookupByLibrary.simpleMessage(
      "Хосты из этого списка подключаются напрямую, минуя системный прокси (действует только при включённом системном прокси). Встроенные значения покрывают localhost и частные диапазоны LAN, чтобы локальные службы работали. * — подстановочный знак, например *.example.com. Очищенный список не заполняется автоматически; вернуть встроенный можно кнопкой «Восстановить по умолчанию».",
    ),
    "bypassPrivateRoute": MessageLookupByLibrary.simpleMessage(
      "Исключить локальные сети (LAN)",
    ),
    "bypassPrivateRouteDesc": MessageLookupByLibrary.simpleMessage(
      "Направлять локальные IP-адреса в обход прокси",
    ),
    "cacheAlgorithm": MessageLookupByLibrary.simpleMessage(
      "Алгоритм кэширования",
    ),
    "cacheAlgorithmArcDesc": MessageLookupByLibrary.simpleMessage(
      "Адаптивный кэш, балансирующий недавние и часто используемые записи.",
    ),
    "cacheAlgorithmLruDesc": MessageLookupByLibrary.simpleMessage(
      "Сначала вытесняет записи, которые дольше всего не использовались.",
    ),
    "cacheCorrupt": MessageLookupByLibrary.simpleMessage(
      "Кэш повреждён. Очистить?",
    ),
    "cameraPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "Доступ к камере отключён. Разрешите приложению доступ к камере в настройках системы и отсканируйте снова.",
    ),
    "cameraPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "Для сканирования QR-кода требуется доступ к камере. Пожалуйста, предоставьте разрешение в настройках.",
    ),
    "cancel": MessageLookupByLibrary.simpleMessage("Отмена"),
    "cancelFilterSystemApp": MessageLookupByLibrary.simpleMessage(
      "Показать системные приложения",
    ),
    "cancelSelectAll": MessageLookupByLibrary.simpleMessage("Отменить выбор"),
    "categoryAi": MessageLookupByLibrary.simpleMessage("AI"),
    "categoryAll": MessageLookupByLibrary.simpleMessage("Все"),
    "categoryChina": MessageLookupByLibrary.simpleMessage("Китай (прямой)"),
    "categoryCrypto": MessageLookupByLibrary.simpleMessage("Криптовалюта"),
    "categoryDeveloper": MessageLookupByLibrary.simpleMessage(
      "Для разработчиков",
    ),
    "categoryGaming": MessageLookupByLibrary.simpleMessage("Игровой центр"),
    "categorySocial": MessageLookupByLibrary.simpleMessage("Сообщество"),
    "categoryStreaming": MessageLookupByLibrary.simpleMessage("Стриминг"),
    "chainAddExit": MessageLookupByLibrary.simpleMessage("Добавить выход"),
    "chainAttention": MessageLookupByLibrary.simpleMessage(
      "Настройки цепочки требуют внимания",
    ),
    "chainBadge": MessageLookupByLibrary.simpleMessage("Цепь"),
    "chainChooseOtherProfile": MessageLookupByLibrary.simpleMessage(
      "Выберите другой профиль",
    ),
    "chainChooseTarget": MessageLookupByLibrary.simpleMessage(
      "Выберите прокси или группу",
    ),
    "chainCoreInternal": MessageLookupByLibrary.simpleMessage(
      "Внутреннее ядро",
    ),
    "chainDiagnosis": MessageLookupByLibrary.simpleMessage(
      "Диагностика цепочки",
    ),
    "chainEnable": MessageLookupByLibrary.simpleMessage("Включить"),
    "chainEnableDesc": MessageLookupByLibrary.simpleMessage(
      "Настоящий цепной прокси: вход → выход",
    ),
    "chainEntry": MessageLookupByLibrary.simpleMessage("Вход"),
    "chainExit": MessageLookupByLibrary.simpleMessage("Выход"),
    "chainExitProfile": MessageLookupByLibrary.simpleMessage("Профиль выхода"),
    "chainExitScriptHint": MessageLookupByLibrary.simpleMessage(
      "Не включайте скрипт для профиля выхода.",
    ),
    "chainForm": MessageLookupByLibrary.simpleMessage("Форма цепочки"),
    "chainFormDirect": MessageLookupByLibrary.simpleMessage(
      "Прямая (вход → выход)",
    ),
    "chainFormUnsupported": MessageLookupByLibrary.simpleMessage(
      "Не поддерживается (самодельный фронт Cloudflare → выход WireGuard/IPv6)",
    ),
    "chainFormWarpRelay": MessageLookupByLibrary.simpleMessage(
      "Трансляционный ретранслятор (вход → WARP-ретранслятор → выход)",
    ),
    "chainIssueIncomplete": MessageLookupByLibrary.simpleMessage(
      "Перед включением цепочки выберите и вход, и выход.",
    ),
    "chainIssueOtherProfile": MessageLookupByLibrary.simpleMessage(
      "Выберите выход из другого профиля.",
    ),
    "chainIssueSameNode": MessageLookupByLibrary.simpleMessage(
      "Вход и выход не могут быть одним и тем же прокси или группой.",
    ),
    "chainIssueUnavailable": MessageLookupByLibrary.simpleMessage(
      "Выбранный прокси, группа или профиль недоступны. Выберите заново.",
    ),
    "chainLivePaths": MessageLookupByLibrary.simpleMessage("Текущие маршруты"),
    "chainLocalDevice": MessageLookupByLibrary.simpleMessage("Это устройство"),
    "chainNoActive": MessageLookupByLibrary.simpleMessage(
      "Нет активных соединений",
    ),
    "chainNoEntry": MessageLookupByLibrary.simpleMessage("Нет вариантов входа"),
    "chainNoEntryDesc": MessageLookupByLibrary.simpleMessage(
      "В текущем профиле нет доступных прокси или групп.",
    ),
    "chainNoExitChoices": MessageLookupByLibrary.simpleMessage(
      "Нет вариантов выхода",
    ),
    "chainNoExitChoicesDesc": MessageLookupByLibrary.simpleMessage(
      "В выбранном профиле нет доступных прокси или групп.",
    ),
    "chainNoExits": MessageLookupByLibrary.simpleMessage(
      "В этом профиле нет доступных выходов.",
    ),
    "chainNoOtherProfiles": MessageLookupByLibrary.simpleMessage(
      "Нет других профилей",
    ),
    "chainNoOtherProfilesDesc": MessageLookupByLibrary.simpleMessage(
      "Выход — из другого профиля",
    ),
    "chainNoRecent": MessageLookupByLibrary.simpleMessage("Записей пока нет"),
    "chainNotInProfile": MessageLookupByLibrary.simpleMessage(
      "не найдено в этом профиле",
    ),
    "chainNotInSelectedProfile": MessageLookupByLibrary.simpleMessage(
      "не найдено в выбранном профиле",
    ),
    "chainPath": MessageLookupByLibrary.simpleMessage("Цепочка"),
    "chainPathUnknown": MessageLookupByLibrary.simpleMessage("Путь неизвестен"),
    "chainPublicNat64": MessageLookupByLibrary.simpleMessage(
      "IPv4 через публичные шлюзы NAT64",
    ),
    "chainPublicNat64Desc": MessageLookupByLibrary.simpleMessage(
      "По умолчанию выключено. Если у чисто IPv6-выхода цепочки нет собственного NAT64, включение этой опции отправляет IPv4-адреса назначения через сторонние публичные шлюзы NAT64 (nat64.net и другие), по-прежнему целиком через выход цепочки; шлюз видит IPv4-адрес назначения и IPv6-адрес выхода и может вести журналы. Если это важно, оставьте выключенным; тогда IPv4-адреса назначения останутся недоступны.",
    ),
    "chainRecentRecords": MessageLookupByLibrary.simpleMessage(
      "Недавние записи",
    ),
    "chainSettingsLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Сохранённые настройки цепочки не удалось прочитать (сохранённые данные могут быть повреждены), поэтому цепная посадка сейчас НЕ действует. Что делать: выберите вход и выход заново в настройках цепочки или очистите настройки цепочки и попробуйте снова.",
    ),
    "chainStaleEntry": MessageLookupByLibrary.simpleMessage(
      "Группа или узел, выбранные в качестве входа цепочки, больше не входят в текущий профиль. Выберите вход заново в настройках цепочки.",
    ),
    "chainStaleExitProfile": MessageLookupByLibrary.simpleMessage(
      "Профиль, выбранный в качестве выхода цепочки, больше не существует. Выберите профиль выхода заново в настройках цепочки.",
    ),
    "chainStaleExitSameProfile": MessageLookupByLibrary.simpleMessage(
      "Выход цепочки должен быть выбран из другого профиля. Выберите выход заново в настройках цепочки.",
    ),
    "chainStaleExitTarget": MessageLookupByLibrary.simpleMessage(
      "Группа или узел, выбранные в качестве выхода цепочки, больше не входят в профиль выхода. Выберите выход заново в настройках цепочки.",
    ),
    "chainTarget": MessageLookupByLibrary.simpleMessage("Цель"),
    "chainTargetGroup": MessageLookupByLibrary.simpleMessage("Группа"),
    "chainTargetProxy": MessageLookupByLibrary.simpleMessage("Прокси"),
    "chainTitle": MessageLookupByLibrary.simpleMessage("Цепочка"),
    "chainUpdatedAt": m22,
    "chainUserTraffic": MessageLookupByLibrary.simpleMessage(
      "Пользовательский трафик",
    ),
    "chainWarnCfEntryWgUnsupported": MessageLookupByLibrary.simpleMessage(
      "Не поддерживается: самодельный фронт Cloudflare + выход WireGuard/IPv6. Входы Cloudflare не пропускают UDP, рукопожатие не пройдёт; цепочка вернулась к прямому соединению и может не подключиться. Используйте вход провайдера / нативный UDP-вход в качестве фронта или сочетайте фронт Cloudflare с TCP-выходом.",
    ),
    "chainWarnEntryTcpOnly": MessageLookupByLibrary.simpleMessage(
      "Вход TCP, выходу нужен UDP: ретранслятор WARP включён автоматически. Если вход — самодельный фронт Cloudflare, его сочетание с выходом WireGuard/IPv6 не поддерживается (входы Cloudflare не пропускают UDP); используйте вход провайдера / нативный UDP-вход или сочетайте фронт Cloudflare с TCP-выходом.",
    ),
    "chainWarnIpv6OnlyOff": MessageLookupByLibrary.simpleMessage(
      "Эта комбинация пока не заработает: выход — туннель только IPv6, но глобальный переключатель IPv6 выключен, поэтому адрес его сервера даже не разрешится. Сначала включите IPv6 в настройках. После включения IPv6-трафик пойдёт через выход, а IPv4-трафик будет транслироваться NAT64 на стороне выхода, оставаясь на выходе цепочки; если в сети выхода нет NAT64, IPv4-адреса назначения будут недоступны.",
    ),
    "chainWarnWarpRelayFailed": MessageLookupByLibrary.simpleMessage(
      "Регистрация ретранслятора WARP не удалась; цепочка вернулась к прямому соединению и может не подключиться. Если вход — самодельный фронт Cloudflare, его сочетание с выходом WireGuard/IPv6 не поддерживается (входы Cloudflare не пропускают UDP). Используйте вход провайдера / нативный UDP-вход или сочетайте фронт Cloudflare с TCP-выходом; нажмите для ручного повтора — автоматического периодического повтора нет.",
    ),
    "chainWarnWgNoUdp": MessageLookupByLibrary.simpleMessage(
      "Эта комбинация не заработает: выход — WireGuard, которому нужно, чтобы вход ретранслировал UDP, но выбранный вход работает только по TCP (например, Reality, AnyTLS или транспорт ws/xhttp). Выберите вход с поддержкой UDP (Hysteria2, TUIC или узел с включённым UDP).",
    ),
    "chainWarnWgUdpUnknown": MessageLookupByLibrary.simpleMessage(
      "Примечание: выход — WireGuard, которому нужно, чтобы вход ретранслировал UDP. Ретранслирует ли выбранный вход UDP, по его конфигурации не видно; если выход будет истекать по времени ожидания, переключитесь на вход Hysteria2/TUIC или с включённым UDP.",
    ),
    "chainWarpRelayRegisterFailed": MessageLookupByLibrary.simpleMessage(
      "Регистрация ретранслятора WARP не удалась; прямое соединение может не подключиться. Если вход — самодельный фронт Cloudflare, это сочетание не поддерживается",
    ),
    "changeRoutingModeDesc": MessageLookupByLibrary.simpleMessage(
      "Режим «Глобально» или «Напрямую» приостанавливает системные явные прямые исключения (прямой доступ для Китая и локальной сети). Опции перехвата (конфиденциальность, блокировка WebRTC, блокировка рекламы) продолжают работать в новом режиме. Выбор сохраняется, а исключения возобновляются в режиме правил.",
    ),
    "changeRoutingModeTitle": MessageLookupByLibrary.simpleMessage(
      "Изменить режим маршрутизации?",
    ),
    "chasingDots": MessageLookupByLibrary.simpleMessage("Догоняющие точки"),
    "checkError": MessageLookupByLibrary.simpleMessage("Ошибка проверки"),
    "checkFailed": MessageLookupByLibrary.simpleMessage(
      "Проверку завершить не удалось. Сеть или текущий исходящий узел могут быть недоступны; подождите немного и повторите.",
    ),
    "checkOrAddProfile": MessageLookupByLibrary.simpleMessage(
      "Добавьте профиль",
    ),
    "checkUpdate": MessageLookupByLibrary.simpleMessage("Проверить обновления"),
    "checkUpdateError": MessageLookupByLibrary.simpleMessage(
      "Установлена последняя версия",
    ),
    "checkUpdateFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось проверить обновления. Проверьте подключение к сети и повторите попытку.",
    ),
    "checkUrlTip": MessageLookupByLibrary.simpleMessage(
      "Проверьте правильность URL",
    ),
    "checkedAgo": m23,
    "checking": MessageLookupByLibrary.simpleMessage("Проверка..."),
    "chooseFront": MessageLookupByLibrary.simpleMessage(
      "Выбрать узел или группу",
    ),
    "circle": MessageLookupByLibrary.simpleMessage("Круг"),
    "clear": MessageLookupByLibrary.simpleMessage("Очистить"),
    "clearCache": MessageLookupByLibrary.simpleMessage("Очистить кэш"),
    "clearCacheDesc": MessageLookupByLibrary.simpleMessage(
      "Очистить кэш FakeIP и DNS?",
    ),
    "clearCacheTitle": MessageLookupByLibrary.simpleMessage("Очистить кэш"),
    "clearData": MessageLookupByLibrary.simpleMessage(
      "Сбросить настройки приложения",
    ),
    "clearDataDone": MessageLookupByLibrary.simpleMessage(
      "Настройки приложения очищены (файлы подписок сохранены)",
    ),
    "clearDataTipDesc": MessageLookupByLibrary.simpleMessage(
      "Все настройки приложения будут сброшены к значениям по умолчанию. Подписки, скрипты и узлы сохранятся. Продолжить?",
    ),
    "clearDataTipTitle": MessageLookupByLibrary.simpleMessage(
      "Опасная операция",
    ),
    "clearDelayHistory": MessageLookupByLibrary.simpleMessage(
      "Очистить историю",
    ),
    "clearDelayHistoryTip": MessageLookupByLibrary.simpleMessage(
      "Удалить всю историю задержек на этом устройстве? Это нельзя отменить.",
    ),
    "clearFilter": MessageLookupByLibrary.simpleMessage("Сбросить фильтры"),
    "clipboard": MessageLookupByLibrary.simpleMessage("Буфер обмена"),
    "clipboardDesc": MessageLookupByLibrary.simpleMessage(
      "Автоматически получать ссылки из буфера обмена",
    ),
    "clipboardExport": MessageLookupByLibrary.simpleMessage("Экспорт в буфер"),
    "clipboardImport": MessageLookupByLibrary.simpleMessage("Импорт из буфера"),
    "clipboardReadFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось прочитать буфер обмена. Разверните исходное сообщение ниже, чтобы просмотреть или скопировать его.",
    ),
    "close": MessageLookupByLibrary.simpleMessage("Закрыть"),
    "closeAll": MessageLookupByLibrary.simpleMessage("Закрыть все"),
    "cloudflareTerms": MessageLookupByLibrary.simpleMessage(
      "Условия использования Cloudflare",
    ),
    "coexistAttention": MessageLookupByLibrary.simpleMessage(
      "Требует внимания",
    ),
    "coexistExitDns": MessageLookupByLibrary.simpleMessage("DNS выхода"),
    "coexistExitDnsDesc": MessageLookupByLibrary.simpleMessage(
      "Когда выбран узел выхода, разрешение имён следует за выходом, и ответы совпадают с местом выхода трафика.",
    ),
    "coexistMagicDnsDesc": MessageLookupByLibrary.simpleMessage(
      "Имена устройств разрешаются через резолвер tailnet.",
    ),
    "coexistOff": MessageLookupByLibrary.simpleMessage("Выкл. / неприменимо"),
    "coexistOk": MessageLookupByLibrary.simpleMessage("Действует"),
    "coexistPacBypass": MessageLookupByLibrary.simpleMessage(
      "Обход системного прокси",
    ),
    "coexistPacBypassDesc": MessageLookupByLibrary.simpleMessage(
      "Пока групповая сеть включена, её имя (*.ts.net) и диапазоны (100.64.0.0/10, fd7a:115c:a1e0::/48) автоматически добавляются в список обхода системного прокси; ваш список сохраняется и восстанавливается при выключении.",
    ),
    "coexistTailnetRoute": MessageLookupByLibrary.simpleMessage(
      "Маршрут tailnet",
    ),
    "coexistTailnetRouteDesc": MessageLookupByLibrary.simpleMessage(
      "Адреса tailnet идут во встроенный вход, а не в прокси-узел.",
    ),
    "coexistTunExclude": MessageLookupByLibrary.simpleMessage("Захват TUN"),
    "coexistTunExcludeDesc": MessageLookupByLibrary.simpleMessage(
      "При включённом TUN пространство tailnet захватывается и идёт во вход; при выключенном другие приложения могут не достичь адресов tailnet.",
    ),
    "coexistenceTitle": MessageLookupByLibrary.simpleMessage(
      "Проверка сосуществования",
    ),
    "collapse": MessageLookupByLibrary.simpleMessage("Свернуть"),
    "color": MessageLookupByLibrary.simpleMessage("Цвет"),
    "colorSchemes": MessageLookupByLibrary.simpleMessage("Цветовые схемы"),
    "columns": MessageLookupByLibrary.simpleMessage("Колонки"),
    "compatible": MessageLookupByLibrary.simpleMessage("Режим совместимости"),
    "compatibleDesc": MessageLookupByLibrary.simpleMessage(
      "Включает полную поддержку Clash с потерей некоторых функций",
    ),
    "concurrencyLimit": MessageLookupByLibrary.simpleMessage(
      "Лимит параллелизма",
    ),
    "concurrencyLimitDesc": MessageLookupByLibrary.simpleMessage(
      "Максимальное количество параллельных тестов задержки",
    ),
    "configProtectionFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось зашифровать учётные данные для хранения, поэтому конфигурация не была сохранена. Ранее сохранённая конфигурация не изменена. Убедитесь, что системное защищённое хранилище (связка ключей) доступно, и повторите попытку.",
    ),
    "configRollbackNotice": MessageLookupByLibrary.simpleMessage(
      "Новую конфигурацию применить не удалось, сохранена предыдущая рабочая",
    ),
    "confirm": MessageLookupByLibrary.simpleMessage("Подтвердить"),
    "congestionController": MessageLookupByLibrary.simpleMessage(
      "Управление перегрузкой",
    ),
    "connection": MessageLookupByLibrary.simpleMessage("Соединения"),
    "connectionCloseFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось закрыть соединение. Повторите попытку.",
    ),
    "connections": MessageLookupByLibrary.simpleMessage("Соединения"),
    "connectionsActive": MessageLookupByLibrary.simpleMessage("Активные"),
    "connectionsClosed": MessageLookupByLibrary.simpleMessage("Закрытые"),
    "connectionsDesc": MessageLookupByLibrary.simpleMessage(
      "Просмотр активных и закрытых соединений",
    ),
    "connectionsSort": MessageLookupByLibrary.simpleMessage(
      "Сортировка соединений",
    ),
    "connectionsSortDefaultDesc": MessageLookupByLibrary.simpleMessage(
      "Сначала самые новые подключения.",
    ),
    "connectionsSortRealTimeSpeedDesc": MessageLookupByLibrary.simpleMessage(
      "Сначала самые быстрые подключения, по текущей скорости.",
    ),
    "connectionsSortTotalTrafficDesc": MessageLookupByLibrary.simpleMessage(
      "Сначала подключения с наибольшим суммарным трафиком.",
    ),
    "connectivity": MessageLookupByLibrary.simpleMessage("Подключение: "),
    "connectivityAllReachable": MessageLookupByLibrary.simpleMessage(
      "Все доступны",
    ),
    "connectivityDomesticTargets": MessageLookupByLibrary.simpleMessage(
      "Проверка внутри страны",
    ),
    "connectivityExitTargets": MessageLookupByLibrary.simpleMessage(
      "Проверка выхода",
    ),
    "connectivityFailedRemedy": MessageLookupByLibrary.simpleMessage(
      "Не удалось подключиться: проверьте сеть и состояние прокси, убедитесь, что ядро запущено, и повторите",
    ),
    "connectivityNoneReachable": MessageLookupByLibrary.simpleMessage(
      "Нет доступных",
    ),
    "connectivityNotTested": MessageLookupByLibrary.simpleMessage(
      "Ещё не проверялось",
    ),
    "connectivityPartiallyReachable": MessageLookupByLibrary.simpleMessage(
      "Доступны частично",
    ),
    "connectivityTest": MessageLookupByLibrary.simpleMessage("Проверка связи"),
    "connectivityTestDesc": MessageLookupByLibrary.simpleMessage(
      "Проверить, работает ли линия этого узла",
    ),
    "connectivityTesting": MessageLookupByLibrary.simpleMessage("Проверка…"),
    "connectivityTimeoutRemedy": MessageLookupByLibrary.simpleMessage(
      "Истекло время ожидания: проверьте, работает ли текущий выходной узел, или смените узел и повторите",
    ),
    "connectivityUnreachable": MessageLookupByLibrary.simpleMessage(
      "Недоступен",
    ),
    "contactMe": MessageLookupByLibrary.simpleMessage("Связаться со мной"),
    "content": MessageLookupByLibrary.simpleMessage("Содержимое"),
    "contentScheme": MessageLookupByLibrary.simpleMessage("Контентная тема"),
    "continent": MessageLookupByLibrary.simpleMessage("Континент"),
    "controlSecret": MessageLookupByLibrary.simpleMessage("Пароль управления"),
    "controlSecretDesc": MessageLookupByLibrary.simpleMessage(
      "Пароль для доступа к RESTful API",
    ),
    "converterConverting": MessageLookupByLibrary.simpleMessage(
      "Преобразование…",
    ),
    "converterDesc": MessageLookupByLibrary.simpleMessage(
      "Преобразуйте подписки в готовые конфигурации прямо на этом устройстве — без аккаунта, без токена и без сервера посередине.",
    ),
    "converterDescShort": MessageLookupByLibrary.simpleMessage(
      "Конвертация подписок на устройстве",
    ),
    "converterErrFetchFailed": MessageLookupByLibrary.simpleMessage(
      "Адрес подписки не открылся. Проверьте сетевое соединение и адрес, затем повторите.",
    ),
    "converterErrNoNodes": MessageLookupByLibrary.simpleMessage(
      "Пригодных узлов не найдено. Проверьте, что источники — действительные подписки, а ссылки полные.",
    ),
    "converterErrSourcesRequired": MessageLookupByLibrary.simpleMessage(
      "Добавьте хотя бы одну исходную ссылку подписки.",
    ),
    "converterErrTooBig": MessageLookupByLibrary.simpleMessage(
      "Содержимое подписки слишком велико для преобразования на этом устройстве (пределы: 32 МБ на источник, 64 МБ всего). Уберите часть источников и повторите.",
    ),
    "converterErrTooManyNodes": MessageLookupByLibrary.simpleMessage(
      "Слишком много узлов (более 20 000). Разделите источники и преобразуйте по отдельности.",
    ),
    "converterErrUnrecognized": MessageLookupByLibrary.simpleMessage(
      "Это содержимое не распознано как подписка. Вставьте ссылку подписки, документ Clash или sing-box либо ссылки узлов.",
    ),
    "converterExpireLabel": MessageLookupByLibrary.simpleMessage(
      "Дата истечения (необязательно)",
    ),
    "converterGuideChainBody": MessageLookupByLibrary.simpleMessage(
      "Ранние схемы преобразователя строили цепочечные конфигурации (входная подписка → выходная подписка) на сервере. В этом приложении цепочки — встроенная функция: импортируйте подписки обычным образом, затем настройте цепочку в настройках цепочек приложения — группа приземления, вход и выход выбираются там и применяются ядром напрямую. Преобразованные подписки работают с цепочками точно так же, как любые другие.",
    ),
    "converterGuideChainTitle": MessageLookupByLibrary.simpleMessage(
      "О цепочках",
    ),
    "converterGuideDataBody": MessageLookupByLibrary.simpleMessage(
      "Всё происходит на этом устройстве. Вставленные источники, их узлы и преобразованная конфигурация никогда не покидают устройство, за одним исключением: получение адресов ваших собственных подписок — тот же запрос, что делает любое обновление подписки. Никакого аккаунта, токена и стороннего сервиса, и ничего о ваших подписках не отправляется разработчику. Импортированная подписка хранит источники на устройстве, чтобы обновления могли повторно преобразовываться локально; удалите подписку — источники удалятся вместе с ней.",
    ),
    "converterGuideDataTitle": MessageLookupByLibrary.simpleMessage(
      "Конфиденциальность и ваши данные",
    ),
    "converterGuideErrorsBody": MessageLookupByLibrary.simpleMessage(
      "Нет пригодных узлов: ни один источник не дал узла — ссылки могут быть неполными, подписки пустыми или истёкшими, либо в нечитаемом формате. Откройте ссылку источника в браузере, чтобы проверить ответ.\nАдрес не открылся: устройство вообще не смогло получить подписку. Проверьте сеть (приложение получает данные тем же защищённым путём, что и загрузка подписок) и сам адрес.\nИсточник, отвечающий страницей ошибки, пропускается после нескольких попыток с разными идентификаторами клиента; если хотя бы один источник дал узлы, преобразование всё равно успешно.\nПреобразованная конфигурация отклонена приложением: сообщите об источнике его поставщику — преобразователь выпускает только конфигурации стандартной компоновки, поэтому отказ обычно означает, что сам источник был повреждён.",
    ),
    "converterGuideErrorsTitle": MessageLookupByLibrary.simpleMessage(
      "Когда что-то идёт не так",
    ),
    "converterGuideImportBody": MessageLookupByLibrary.simpleMessage(
      "Заполните источники — ссылки подписок или отдельных узлов, по одной в строке (разделитель | тоже работает). Несколько источников объединяются в одну конфигурацию. Или нажмите «Использовать существующую подписку», чтобы начать с подписки уже в приложении. При желании дайте имя и нажмите «Преобразовать и импортировать». Поддерживаемые входные данные: URL подписок (Clash YAML, sing-box JSON, списки base64 и документы proxy-provider определяются автоматически) и прямые ссылки узлов (Shadowsocks, VMess, VLESS, Trojan, Hysteria2, TUIC, AnyTLS и HTTP(S)-прокси). Преобразованная конфигурация имеет стандартную компоновку: региональные группы с автовыбором, сервисные группы, наборы правил и прокси по умолчанию с автовыбором первым.",
    ),
    "converterGuideImportTitle": MessageLookupByLibrary.simpleMessage(
      "Преобразование и импорт",
    ),
    "converterGuideRemovedBody": MessageLookupByLibrary.simpleMessage(
      "В ранних версиях приложение могло разворачивать конвертер в вашем собственном аккаунте Cloudflare в один клик. Эта возможность удалена: теперь преобразование выполняется полностью на этом устройстве — без аккаунта и токена, и никакие данные никуда не отправляются, кроме запросов ваших собственных подписок. Если вы развернули конвертер в ранней версии, он продолжает работать в вашем аккаунте Cloudflare, но это приложение больше к нему не подключается. Вы можете продолжать использовать его адрес в других приложениях или удалить его в панели Cloudflare: Workers & Pages → subscription-chain-converter → Настройки → Удалить. Локальное преобразование не изменилось.",
    ),
    "converterGuideRemovedTitle": MessageLookupByLibrary.simpleMessage(
      "Облачное развёртывание (удалено)",
    ),
    "converterGuideTitle": MessageLookupByLibrary.simpleMessage(
      "Руководство по конвертеру",
    ),
    "converterGuideUsageBody": MessageLookupByLibrary.simpleMessage(
      "Когда исходная подписка сообщает свой расход, преобразователь складывает отчёты всех источников (срок истечения — самый ранний) и показывает их на импортированной подписке. Три необязательных поля — лишь запасной вариант для источников без отчёта: общий трафик (простое число означает ГБ; единицы вроде 1.5TB или 500GB тоже работают), использованный трафик и дата истечения (YYYY-MM-DD, конец того дня по пекинскому времени). Оставляйте пустыми, если только источник не показывает расход, а вы хотите его видеть.",
    ),
    "converterGuideUsageTitle": MessageLookupByLibrary.simpleMessage(
      "Трафик и срок действия",
    ),
    "converterGuideWhatBody": MessageLookupByLibrary.simpleMessage(
      "Некоторые подписки нужно преобразовать, прежде чем приложение сможет их использовать: форматы различаются, узлы нужно группировать, а данные о трафике и сроке действия нужно перенести. Этот преобразователь работает полностью на этом устройстве — то же преобразование, что выполняет отдельный сервис, но локально. Не нужно создавать аккаунт, вставлять токен, и нет сервера посередине: вставьте ссылки подписок (или выберите уже имеющуюся), нажмите преобразование, и результат импортируется как обычная подписка. При последующем обновлении этой подписки преобразование снова выполнится на устройстве, и свежие узлы придут с теми же группами и правилами.",
    ),
    "converterGuideWhatTitle": MessageLookupByLibrary.simpleMessage(
      "Что это такое",
    ),
    "converterImport": MessageLookupByLibrary.simpleMessage(
      "Конвертировать и импортировать",
    ),
    "converterImportButton": MessageLookupByLibrary.simpleMessage(
      "Конвертировать и импортировать",
    ),
    "converterImportDesc": MessageLookupByLibrary.simpleMessage(
      "Преобразовать подписку локально и импортировать",
    ),
    "converterImportDone": MessageLookupByLibrary.simpleMessage(
      "Преобразовано и импортировано как подписка.",
    ),
    "converterLocalNote": MessageLookupByLibrary.simpleMessage(
      "Преобразование выполняется полностью на этом устройстве. Ваши источники никуда не загружаются — единственные сетевые запросы получают адреса ваших собственных подписок.",
    ),
    "converterNameLabel": MessageLookupByLibrary.simpleMessage(
      "Название подписки (необязательно)",
    ),
    "converterPickExisting": MessageLookupByLibrary.simpleMessage(
      "Использовать существующую подписку",
    ),
    "converterPreviewDroppedLabel": MessageLookupByLibrary.simpleMessage(
      "Отброшено недопустимых узлов",
    ),
    "converterPreviewFailClosedDialerLabel":
        MessageLookupByLibrary.simpleMessage(
          "Заблокировано цепочечных узлов (нет входа)",
        ),
    "converterPreviewGroupsLabel": MessageLookupByLibrary.simpleMessage(
      "Группы прокси",
    ),
    "converterPreviewNodesLabel": MessageLookupByLibrary.simpleMessage("Узлы"),
    "converterPreviewTitle": MessageLookupByLibrary.simpleMessage(
      "Результат преобразования",
    ),
    "converterReadinessDanglingMember": MessageLookupByLibrary.simpleMessage(
      "группа ссылается на отсутствующего участника",
    ),
    "converterReadinessDanglingProvider": MessageLookupByLibrary.simpleMessage(
      "правило ссылается на отсутствующий набор правил",
    ),
    "converterReadinessDanglingTarget": MessageLookupByLibrary.simpleMessage(
      "правило указывает на отсутствующую группу",
    ),
    "converterReadinessDuplicate": MessageLookupByLibrary.simpleMessage(
      "дублирующиеся имена узлов",
    ),
    "converterReadinessEmptyGroup": MessageLookupByLibrary.simpleMessage(
      "есть пустая группа",
    ),
    "converterReadinessIssues": MessageLookupByLibrary.simpleMessage(
      "Проверка готовности нашла проблемы:",
    ),
    "converterReadinessMissingMatch": MessageLookupByLibrary.simpleMessage(
      "нет запасного правила MATCH",
    ),
    "converterReadinessNoProxies": MessageLookupByLibrary.simpleMessage(
      "нет пригодных узлов",
    ),
    "converterReadinessOk": MessageLookupByLibrary.simpleMessage(
      "Проверка готовности: пройдена — узлы, группы и ссылки правил полны.",
    ),
    "converterSourcesHint": MessageLookupByLibrary.simpleMessage(
      "Ссылки подписок или узлов, по одной в строке или через | — несколько объединяются в одну конфигурацию",
    ),
    "converterSourcesLabel": MessageLookupByLibrary.simpleMessage(
      "Исходные ссылки подписок",
    ),
    "converterTitle": MessageLookupByLibrary.simpleMessage(
      "Конвертер подписок",
    ),
    "converterTrafficLabel": MessageLookupByLibrary.simpleMessage(
      "Общий трафик (необязательно)",
    ),
    "converterUsageHint": MessageLookupByLibrary.simpleMessage(
      "Используется только когда источник сам не сообщает расход — например, всего 1.5TB, использовано 200GB, истечение 2027-01-01.",
    ),
    "converterUsedLabel": MessageLookupByLibrary.simpleMessage(
      "Использованный трафик (необязательно)",
    ),
    "copiedPackageName": MessageLookupByLibrary.simpleMessage(
      "Скопировано имя пакета",
    ),
    "copiedToClipboard": MessageLookupByLibrary.simpleMessage(
      "Скопировано в буфер обмена",
    ),
    "copy": MessageLookupByLibrary.simpleMessage("Копировать"),
    "copyEnvVar": MessageLookupByLibrary.simpleMessage(
      "Копировать переменные окружения",
    ),
    "copyLink": MessageLookupByLibrary.simpleMessage("Копировать ссылку"),
    "copySuccess": MessageLookupByLibrary.simpleMessage("Скопировано"),
    "core": MessageLookupByLibrary.simpleMessage("Ядро"),
    "coreAuthorizeFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось завершить авторизацию ядра. Разверните исходное сообщение ниже, чтобы увидеть ручную команду.",
    ),
    "coreCapabilityNotEffective": MessageLookupByLibrary.simpleMessage(
      "Авторизация ядра не применилась: у запущенного ядра нет CAP_NET_ADMIN, TUN может не работать",
    ),
    "coreConnected": MessageLookupByLibrary.simpleMessage("Подключено"),
    "coreErrorUnknown": MessageLookupByLibrary.simpleMessage(
      "Ядро сообщило об ошибке, причину которой не удалось определить. Разверните исходное сообщение ниже, чтобы просмотреть или скопировать его.",
    ),
    "coreInfo": MessageLookupByLibrary.simpleMessage("Информация о ядре"),
    "coreLostRestarting": MessageLookupByLibrary.simpleMessage(
      "Прокси-ядро неожиданно остановилось и автоматически перезапускается. До завершения перезапуска трафик не защищён прокси.",
    ),
    "coreLostStopped": MessageLookupByLibrary.simpleMessage(
      "Прокси-ядро остановлено, автоматический перезапуск выполнить не удалось, поэтому трафик не защищён прокси. Перезапустите ядро или приложение вручную.",
    ),
    "coreMasqueTunnelClosed": MessageLookupByLibrary.simpleMessage(
      "Ошибка подключения: соединение туннеля MASQUE (WARP) было закрыто, и данные отправить не удалось. Повторите через мгновение; если повторяется, попробуйте другой входной или выходной узел.",
    ),
    "coreMountNosuid": MessageLookupByLibrary.simpleMessage(
      "Ядро находится на файловой системе, смонтированной с nosuid, поэтому file capabilities и setuid не действуют",
    ),
    "coreNodeConnectCanceled": MessageLookupByLibrary.simpleMessage(
      "Ошибка подключения: эта попытка подключения была отменена. Повторите позже; если повторяется, попробуйте другой входной или выходной узел.",
    ),
    "coreNodeConnectFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось подключиться: не удалось достичь сервера. Проверьте сеть или попробуйте другой узел.",
    ),
    "coreNodeConnectRefused": MessageLookupByLibrary.simpleMessage(
      "Не удалось подключиться: сервер отклонил соединение. Узел может больше не работать; попробуйте другой узел.",
    ),
    "coreNodeConnectTimeout": MessageLookupByLibrary.simpleMessage(
      "Не удалось подключиться: время подключения к серверу истекло. Узел может быть недоступен; попробуйте другой узел или повторите позже.",
    ),
    "coreNodeConnectionClosed": MessageLookupByLibrary.simpleMessage(
      "Ошибка подключения: соединение с узлом было закрыто, данные не прошли. Повторите позже; если повторяется, попробуйте другой входной или выходной узел.",
    ),
    "coreNodeDnsFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось подключиться: разрешение DNS не удалось. Проверьте сеть и настройки DNS или попробуйте другой узел.",
    ),
    "coreNodeDnsTunTransition": MessageLookupByLibrary.simpleMessage(
      "Не удалось подключиться: туннель переключается, и разрешение DNS не завершилось. Повторите после завершения переключения; если повторяется, проверьте узел и сеть.",
    ),
    "coreNodeTlsFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось подключиться: не удалось установить защищённое соединение (TLS) с сервером. Конфигурация узла может быть неверной; проверьте её или попробуйте другой узел.",
    ),
    "coreSocketError": MessageLookupByLibrary.simpleMessage(
      "Возникла проблема с локальным подключением к ядру. Разверните исходное сообщение ниже, чтобы просмотреть или скопировать его; если повторяется, перезапустите приложение.",
    ),
    "coreStatus": MessageLookupByLibrary.simpleMessage("Статус ядра"),
    "coreSuspended": MessageLookupByLibrary.simpleMessage("Приостановлено"),
    "coreWireGuardHandshakeFailed": MessageLookupByLibrary.simpleMessage(
      "Ошибка подключения: рукопожатие WireGuard на выходе не завершилось. Повторите позже или смените входной/выходной узел.",
    ),
    "coreWireGuardServerDnsFailed": MessageLookupByLibrary.simpleMessage(
      "Ошибка подключения: адрес сервера WireGuard на выходе не удалось разрешить. Проверьте конфигурацию выхода или повторите позже.",
    ),
    "coreXhttpTransportRejected": MessageLookupByLibrary.simpleMessage(
      "Ошибка подключения: транспорт входного узла отклонён его сервером (запрос xhttp не принят). Попробуйте другой входной узел или проверьте настройки транспорта этого узла.",
    ),
    "country": MessageLookupByLibrary.simpleMessage("Регион"),
    "countryOrRegion": MessageLookupByLibrary.simpleMessage("Страна / Регион"),
    "crashTest": MessageLookupByLibrary.simpleMessage("Тест сбоя"),
    "create": MessageLookupByLibrary.simpleMessage("Создать"),
    "creationTime": MessageLookupByLibrary.simpleMessage("Время создания"),
    "cubeGrid": MessageLookupByLibrary.simpleMessage("Сетка кубов"),
    "currentNode": MessageLookupByLibrary.simpleMessage("Текущий узел"),
    "currentNodeAvailable": MessageLookupByLibrary.simpleMessage(
      "Текущий узел доступен",
    ),
    "currentNodeUnavailable": MessageLookupByLibrary.simpleMessage(
      "Текущий узел недоступен",
    ),
    "currentNodeUnknown": MessageLookupByLibrary.simpleMessage(
      "Статус узла неизвестен",
    ),
    "currentRulesAutonomous": MessageLookupByLibrary.simpleMessage(
      "Текущие правила: автономная маршрутизация",
    ),
    "currentRulesManaged": MessageLookupByLibrary.simpleMessage(
      "Текущие правила: управляемый режим",
    ),
    "currentSelection": MessageLookupByLibrary.simpleMessage("Текущий выбор"),
    "currentTheme": MessageLookupByLibrary.simpleMessage("Текущая тема"),
    "custom": MessageLookupByLibrary.simpleMessage("Пользовательский"),
    "customDashboardTitle": MessageLookupByLibrary.simpleMessage(
      "Пользовательский заголовок",
    ),
    "customRuleSetUrl": MessageLookupByLibrary.simpleMessage(
      "Пользовательский URL набора правил",
    ),
    "customScriptOptions": MessageLookupByLibrary.simpleMessage("Свои правила"),
    "customUrl": MessageLookupByLibrary.simpleMessage("Пользовательский URL"),
    "cut": MessageLookupByLibrary.simpleMessage("Вырезать"),
    "daemonGuideNotes": MessageLookupByLibrary.simpleMessage(
      "Сторож трогает только собственные цепочки, правила и программы этого приложения; он никогда не меняет состояние брандмауэра других приложений. Он останавливается вместе с прокси.",
    ),
    "daemonGuidePrereq": MessageLookupByLibrary.simpleMessage(
      "Нужен только работающий root-режим: сторож входит в каждый root-режим и ничего не делает в режиме VPN. Дополнительная установка не требуется.",
    ),
    "daemonGuideScenes": MessageLookupByLibrary.simpleMessage(
      "Оставляйте его включённым, если пользуетесь раздачей или часто меняете сети: интерфейсы точки доступа появляются и исчезают, и без сторожа правила захвата молча пропустят новый интерфейс.",
    ),
    "daemonGuideSteps": MessageLookupByLibrary.simpleMessage(
      "1. Он включён по умолчанию (Настройки: Сторож правил).\n2. Пока работает root-режим, он следит за локальными адресами и интерфейсами раздачи и заново применяет правила режима при их изменении.\n3. Выключайте его только для отладки; режим продолжит работать, но обновление правил при смене сети остановится.",
    ),
    "daemonGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "Правила выглядят устаревшими после смены сети: проверьте, что сторож включён, затем один раз остановите и запустите прокси.\nОстатки после сбоя: при следующем запуске сторож выполняет очистку режима; если что-то всё ещё осталось, остановка прокси с главного экрана выполняет ту же очистку.",
    ),
    "dancingSquare": MessageLookupByLibrary.simpleMessage("Танцующий квадрат"),
    "dark": MessageLookupByLibrary.simpleMessage("Тёмная"),
    "darkIcon": MessageLookupByLibrary.simpleMessage("Тёмная иконка"),
    "darkIconDesc": MessageLookupByLibrary.simpleMessage(
      "Вручную переключить на тёмную иконку приложения",
    ),
    "dashboard": MessageLookupByLibrary.simpleMessage("Главная"),
    "dashboardAverage": m24,
    "dashboardTotal": MessageLookupByLibrary.simpleMessage("Всего"),
    "dataAutoUpdate": MessageLookupByLibrary.simpleMessage(
      "Автообновление данных",
    ),
    "dataAutoUpdateDesc": MessageLookupByLibrary.simpleMessage(
      "Ежедневно обновлять геоданные и встроенный скрипт",
    ),
    "davCredentialsNotRestored": MessageLookupByLibrary.simpleMessage(
      "Не удалось расшифровать имя пользователя и пароль WebDAV из этой резервной копии (возможно, она создана на другом устройстве или в другой установке). Поля оставлены пустыми; введите их снова в настройках резервного копирования.",
    ),
    "davHttpWarning": MessageLookupByLibrary.simpleMessage(
      "Этот адрес WebDAV использует незашифрованный HTTP: имя пользователя, пароль и данные резервных копий будут передаваться в открытом виде, и их смогут прочитать другие участники сетевого пути. Используйте адрес HTTPS или продолжайте только в сети, которой полностью доверяете.",
    ),
    "davUseHttpAnyway": MessageLookupByLibrary.simpleMessage(
      "Всё равно использовать HTTP",
    ),
    "days": m25,
    "defaultGateway": MessageLookupByLibrary.simpleMessage("Шлюз"),
    "defaultNameserver": MessageLookupByLibrary.simpleMessage(
      "DNS по умолчанию",
    ),
    "defaultNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Разрешение DNS-серверов",
    ),
    "defaultSort": MessageLookupByLibrary.simpleMessage("По умолчанию"),
    "defaultText": MessageLookupByLibrary.simpleMessage("По умолчанию"),
    "delay": MessageLookupByLibrary.simpleMessage("Задержка"),
    "delayAnimation": MessageLookupByLibrary.simpleMessage("Анимация задержки"),
    "delayAnimationDesc": MessageLookupByLibrary.simpleMessage(
      "Настройка анимации при тестировании",
    ),
    "delayHistoryEmpty": MessageLookupByLibrary.simpleMessage(
      "Записей пока нет. Запустите тест задержки, и результаты появятся здесь.",
    ),
    "delayHistoryOff": MessageLookupByLibrary.simpleMessage("Запись выключена"),
    "delayHistoryOffDesc": MessageLookupByLibrary.simpleMessage(
      "Включите, и каждый тест задержки будет храниться локально 7 дней, чтобы было видно, какие узлы остаются быстрыми и стабильными. Данные не покидают устройство.",
    ),
    "delayHistoryUsage": m26,
    "delaySort": MessageLookupByLibrary.simpleMessage("По задержке"),
    "delete": MessageLookupByLibrary.simpleMessage("Удалить"),
    "deleteMemberTip": m27,
    "deleteMultipTip": m28,
    "deleteTip": m29,
    "deleteTunnel": MessageLookupByLibrary.simpleMessage(
      "Удалить перенаправление",
    ),
    "desc": MessageLookupByLibrary.simpleMessage(
      "Angela Mihomo — кроссплатформенный прокси-клиент на базе ядра Mihomo. Специализируется на цепочечном проксировании, системной защите от утечек и работе «из коробки». Распространяется по лицензии GPL-3.0, разрабатывается и публикуется независимо.",
    ),
    "destination": MessageLookupByLibrary.simpleMessage("Адрес назначения"),
    "destinationGeoIP": MessageLookupByLibrary.simpleMessage(
      "Геолокация назначения",
    ),
    "destinationIPASN": MessageLookupByLibrary.simpleMessage(
      "IP ASN назначения",
    ),
    "details": MessageLookupByLibrary.simpleMessage("Подробности"),
    "detectionTip": MessageLookupByLibrary.simpleMessage(
      "Зависит от сторонних API, только для справки",
    ),
    "developerMode": MessageLookupByLibrary.simpleMessage("Режим разработчика"),
    "developerModeDesc": MessageLookupByLibrary.simpleMessage(
      "Показывает журналы и отладочные опции; обычно не нужно",
    ),
    "developerModeEnableTip": MessageLookupByLibrary.simpleMessage(
      "Режим разработчика включён.",
    ),
    "diagnosisAdviceFailed": MessageLookupByLibrary.simpleMessage(
      "Запись показывает обрыв на отмеченном этапе. Строка доказательств — слова самой записи. Сначала исправьте этот этап или добавьте правило ниже с предпросмотром.",
    ),
    "diagnosisAdviceUnknown": MessageLookupByLibrary.simpleMessage(
      "Ни у одного этапа в этой записи нет доказательств сбоя, поэтому ничего не угадывается. Если приложение всё ещё не работает, запустите его снова и посмотрите новейшее соединение.",
    ),
    "dialerIp4pConvert": MessageLookupByLibrary.simpleMessage(
      "Включить преобразование IP4P",
    ),
    "dialerIp4pConvertDesc": MessageLookupByLibrary.simpleMessage(
      "Преобразует IP4P-адреса в обычный IPv6",
    ),
    "direct": MessageLookupByLibrary.simpleMessage("Напрямую"),
    "directNameserver": MessageLookupByLibrary.simpleMessage(
      "DNS для прямого подключения",
    ),
    "directNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Разрешение прямых доменов",
    ),
    "directNameserverFollowPolicy": MessageLookupByLibrary.simpleMessage(
      "Прямой DNS учитывает политики DNS",
    ),
    "directNameserverFollowPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "Прямой DNS тоже по правилам маршрутизации",
    ),
    "disableQuic": MessageLookupByLibrary.simpleMessage("Отключить QUIC"),
    "disableQuicDesc": MessageLookupByLibrary.simpleMessage(
      "Отключить QUIC для смягчения сетевых проблем",
    ),
    "disableQuicManagedDesc": MessageLookupByLibrary.simpleMessage(
      "При включённом скрипте отключение QUIC не действует",
    ),
    "disabled": MessageLookupByLibrary.simpleMessage("Отключено"),
    "disclaimer": MessageLookupByLibrary.simpleMessage(
      "Отказ от ответственности",
    ),
    "disclaimerDesc": MessageLookupByLibrary.simpleMessage(
      "Это бесплатное ПО с открытым исходным кодом, предназначенное только для обучения и личного тестирования. Действия прокси-провайдеров не связаны с этим ПО. Соглашаясь, вы подтверждаете, что полностью осведомлены об этом. Если не согласны, пожалуйста, выйдите!",
    ),
    "discoverNewVersion": MessageLookupByLibrary.simpleMessage(
      "Доступна новая версия",
    ),
    "discovery": MessageLookupByLibrary.simpleMessage("Доступно обновление"),
    "discussionGroup": MessageLookupByLibrary.simpleMessage(
      "Группа обсуждения",
    ),
    "dnsCacheClearFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось очистить DNS-кэш; ядро не готово или отклонило запрос",
    ),
    "dnsCacheCleared": MessageLookupByLibrary.simpleMessage(
      "Кэш FakeIP и DNS очищен",
    ),
    "dnsDesc": MessageLookupByLibrary.simpleMessage("Настройки DNS"),
    "dnsHijack": MessageLookupByLibrary.simpleMessage("Перехват DNS"),
    "dnsHijackDesc": MessageLookupByLibrary.simpleMessage(
      "Перехватывать системный DNS и передавать его ядру",
    ),
    "dnsIpv6Desc": MessageLookupByLibrary.simpleMessage(
      "Разрешает IPv6-адреса в ответах DNS",
    ),
    "dnsMode": MessageLookupByLibrary.simpleMessage("Режим DNS"),
    "dnsModeFakeIpDesc": MessageLookupByLibrary.simpleMessage(
      "Выдавать поддельные IP и сопоставлять правила по доменным именам. Это вариант по умолчанию.",
    ),
    "dnsModeHostsDesc": MessageLookupByLibrary.simpleMessage(
      "Разрешать имена из конфигурации hosts.",
    ),
    "dnsModeNormalDesc": MessageLookupByLibrary.simpleMessage(
      "Отвечать реальными IP и сопоставлять правила по IP.",
    ),
    "dnsModeRedirHostDesc": MessageLookupByLibrary.simpleMessage(
      "Сопоставлять правила по доменным именам, как fake-ip, но отвечать реальными IP.",
    ),
    "dnsQuery": MessageLookupByLibrary.simpleMessage("DNS-запрос"),
    "dnsQueryCompare": MessageLookupByLibrary.simpleMessage("Сравнение"),
    "dnsQueryCompareDesc": MessageLookupByLibrary.simpleMessage(
      "Параллельно через правила, системный DNS и сервер — для выявления подмены и различий маршрутизации",
    ),
    "dnsQueryDesc": MessageLookupByLibrary.simpleMessage(
      "Показывает, в какой IP на самом деле разрешается домен; можно сравнить серверы DNS и заметить подмену",
    ),
    "dnsQueryDescShort": MessageLookupByLibrary.simpleMessage(
      "Разрешение домена и сравнение DNS",
    ),
    "dnsQueryFakeIpOff": m30,
    "dnsQueryFakeIpOn": m31,
    "dnsQueryFilterBlackHit": MessageLookupByLibrary.simpleMessage(
      "в чёрном списке",
    ),
    "dnsQueryFilterBlackMiss": MessageLookupByLibrary.simpleMessage(
      "нет в чёрном списке",
    ),
    "dnsQueryFilterRuleFake": MessageLookupByLibrary.simpleMessage(
      "правило: fake-ip",
    ),
    "dnsQueryFilterRuleReal": MessageLookupByLibrary.simpleMessage(
      "правило: real-ip",
    ),
    "dnsQueryFilterWhiteHit": MessageLookupByLibrary.simpleMessage(
      "в белом списке",
    ),
    "dnsQueryFilterWhiteMiss": MessageLookupByLibrary.simpleMessage(
      "нет в белом списке",
    ),
    "dnsQueryHint": MessageLookupByLibrary.simpleMessage("Домен"),
    "dnsQueryHostsHit": m32,
    "dnsQueryNoRecords": MessageLookupByLibrary.simpleMessage("Записей нет"),
    "dnsQueryNormalMode": MessageLookupByLibrary.simpleMessage(
      "Normal: будет возвращён реальный IP, правила сопоставляются по IP",
    ),
    "dnsQueryRedirHost": MessageLookupByLibrary.simpleMessage(
      "Redir-Host: будет возвращён реальный IP, домен восстанавливается при подключении",
    ),
    "dnsQueryServer": MessageLookupByLibrary.simpleMessage("DNS-сервер"),
    "dnsQueryServerHint": MessageLookupByLibrary.simpleMessage(
      "например 1.1.1.1, https://cloudflare-dns.com/dns-query",
    ),
    "dnsQueryServerInvalid": MessageLookupByLibrary.simpleMessage(
      "Неверный DNS-сервер",
    ),
    "dnsQueryStopped": MessageLookupByLibrary.simpleMessage(
      "Прокси не запущен, «По правилам» недоступно",
    ),
    "dnsQuerySystem": MessageLookupByLibrary.simpleMessage("Системный DNS"),
    "dnsQueryViaDirect": MessageLookupByLibrary.simpleMessage(
      "Итоговый выход — DIRECT, ядро разрешает локально и подключается напрямую",
    ),
    "dnsQueryViaDirectHosts": MessageLookupByLibrary.simpleMessage(
      "Итоговый выход — DIRECT, прямое подключение к адресу из Hosts",
    ),
    "dnsQueryViaProxy": m33,
    "dnsQueryViaProxyHosts": m34,
    "dnsQueryViaReject": MessageLookupByLibrary.simpleMessage(
      "Отклонено правилами",
    ),
    "dnsResolution": MessageLookupByLibrary.simpleMessage("Разрешение DNS"),
    "doYouWantToPass": MessageLookupByLibrary.simpleMessage("Разрешить"),
    "domain": MessageLookupByLibrary.simpleMessage("Домен"),
    "doubleBounce": MessageLookupByLibrary.simpleMessage("Двойной отскок"),
    "download": MessageLookupByLibrary.simpleMessage("Входящая скорость"),
    "downloadSpeed": MessageLookupByLibrary.simpleMessage("Скорость загрузки"),
    "dozeSuspend": MessageLookupByLibrary.simpleMessage("Поддержка Doze"),
    "dozeSuspendDesc": MessageLookupByLibrary.simpleMessage(
      "Синхронизация с режимом сна Android",
    ),
    "dualRing": MessageLookupByLibrary.simpleMessage("Двойное кольцо"),
    "dualSwitchGuideBody": MessageLookupByLibrary.simpleMessage(
      "На компьютере оба включённых переключателя — обычное значение по умолчанию: это разделение труда, а не дублирование.\n\nПриложения, уважающие системный прокси, подключаются прямо к смешанному порту этого устройства, и ядро получает полное доменное имя. Приложения, игнорирующие прокси (игры, UDP, собственный сетевой стек), TUN перехватывает на уровне IP. Петлевой трафик обратно на локальный порт в TUN не попадает, поэтому ничего не зацикливается и не обрабатывается дважды.\n\nТолько системный прокси: приложения, игнорирующие прокси, обойдут ядро и пойдут напрямую — утечка. Только TUN: работает, но теряет путь прямой передачи доменов; домены можно восстановить только из сопоставления fake-ip или сниффинга, поэтому точность правил на ступень ниже.\n\nНа Android иначе: системный прокси можно передать приложениям только через VPN-службу (VpnService). Когда системный прокси включён, а VPN выключен, создаётся VPN-служба без маршрутов — только чтобы объявить прокси; трафик она не перехватывает (значок VPN всё равно показывается). Приложения, уважающие прокси, идут через ядро, остальные — напрямую, как и при одном системном прокси на десктопе. Ниже Android 10 режим не поддерживается.",
    ),
    "dualSwitchGuideTitle": MessageLookupByLibrary.simpleMessage(
      "TUN и системный прокси: зачем оба",
    ),
    "dynamicColor": MessageLookupByLibrary.simpleMessage("Цвет обоев"),
    "edit": MessageLookupByLibrary.simpleMessage("Редактировать"),
    "editRoute": MessageLookupByLibrary.simpleMessage("Изменить маршрут"),
    "editTunnel": MessageLookupByLibrary.simpleMessage(
      "Изменить перенаправление",
    ),
    "editUser": MessageLookupByLibrary.simpleMessage(
      "Редактировать пользователя",
    ),
    "emptyTip": m35,
    "enableOverride": MessageLookupByLibrary.simpleMessage(
      "Включить переопределение",
    ),
    "enableOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "Применять переопределения перед запуском",
    ),
    "enableRecording": MessageLookupByLibrary.simpleMessage("Включить запись"),
    "enableTraySpeed": MessageLookupByLibrary.simpleMessage("Скорость в трее"),
    "enableTraySpeedDesc": MessageLookupByLibrary.simpleMessage(
      "Показывать скорость в строке меню",
    ),
    "enabled": MessageLookupByLibrary.simpleMessage("Включено"),
    "endpointIndependentNat": MessageLookupByLibrary.simpleMessage(
      "Улучшенный NAT",
    ),
    "endpointIndependentNatConfirmDesc": MessageLookupByLibrary.simpleMessage(
      "Включение функции Endpoint-Independent NAT может незначительно снизить производительность. Рекомендуется включать её только в случае необходимости и если вы с ней знакомы.",
    ),
    "endpointIndependentNatDesc": MessageLookupByLibrary.simpleMessage(
      "Оптимизация работы UDP/P2P приложений",
    ),
    "enhanceCatBackground": MessageLookupByLibrary.simpleMessage(
      "Фон и удержание",
    ),
    "enhanceCatConnection": MessageLookupByLibrary.simpleMessage(
      "Подключение и трафик",
    ),
    "enhanceCatEngine": MessageLookupByLibrary.simpleMessage(
      "Движок и производительность",
    ),
    "enhanceCatSystem": MessageLookupByLibrary.simpleMessage(
      "Система и уведомления",
    ),
    "entries": MessageLookupByLibrary.simpleMessage(" записей"),
    "exclude": MessageLookupByLibrary.simpleMessage("Скрыть из недавних"),
    "excludeChina": MessageLookupByLibrary.simpleMessage("Исключить Китай"),
    "excludeChinaDesc": MessageLookupByLibrary.simpleMessage(
      "Разрешить QUIC для Китая",
    ),
    "excludeDesc": MessageLookupByLibrary.simpleMessage(
      "Скрыть приложение из недавних задач",
    ),
    "existsTip": m36,
    "exit": MessageLookupByLibrary.simpleMessage("Выход"),
    "exitHealthConsistency": MessageLookupByLibrary.simpleMessage(
      "Согласованность выхода",
    ),
    "exitHealthConsistent": MessageLookupByLibrary.simpleMessage("Согласовано"),
    "exitHealthDesc": MessageLookupByLibrary.simpleMessage(
      "Для проверки выхода приложение обращается только к trace-эндпоинтам Cloudflare и ip.sb; ASN и страна определяются по локальным базам на устройстве. Данные выхода не отправляются сторонним сервисам проверки. Проверка запускается только по нажатию.",
    ),
    "exitHealthFailed": MessageLookupByLibrary.simpleMessage(
      "Проверка не удалась: ни один зонд не ответил. Проверьте подключение и повторите.",
    ),
    "exitHealthInconsistent": MessageLookupByLibrary.simpleMessage(
      "Не согласовано (источники видят разные страны)",
    ),
    "exitHealthIpv4Exit": MessageLookupByLibrary.simpleMessage("Выход IPv4"),
    "exitHealthIpv6Exit": MessageLookupByLibrary.simpleMessage("Выход IPv6"),
    "exitHealthIpv6Leak": MessageLookupByLibrary.simpleMessage("Утечка IPv6"),
    "exitHealthLeakConfirmed": MessageLookupByLibrary.simpleMessage(
      "Утечка (выход IPv6 в другом ASN и другой стране)",
    ),
    "exitHealthNoAnswer": MessageLookupByLibrary.simpleMessage("Нет ответа"),
    "exitHealthNoIpv4": MessageLookupByLibrary.simpleMessage(
      "Нет выхода IPv4 для сравнения",
    ),
    "exitHealthNoIpv6": MessageLookupByLibrary.simpleMessage("Выхода IPv6 нет"),
    "exitHealthNoLeak": MessageLookupByLibrary.simpleMessage(
      "Утечки нет (тот же ASN, что у выхода IPv4)",
    ),
    "exitHealthRun": MessageLookupByLibrary.simpleMessage("Запустить проверку"),
    "exitHealthSourceCloudflare": MessageLookupByLibrary.simpleMessage(
      "Видит Cloudflare",
    ),
    "exitHealthSourceIpSb": MessageLookupByLibrary.simpleMessage("Видит ip.sb"),
    "exitHealthSuspicious": MessageLookupByLibrary.simpleMessage(
      "Подозрительно (другой ASN, та же страна)",
    ),
    "exitHealthTitle": MessageLookupByLibrary.simpleMessage("Проверка выхода"),
    "exitHealthUnknown": MessageLookupByLibrary.simpleMessage(
      "Нельзя определить (нет ASN или страны)",
    ),
    "expand": MessageLookupByLibrary.simpleMessage("Максимальная"),
    "experimental": MessageLookupByLibrary.simpleMessage("Экспериментальное"),
    "experimentalDesc": MessageLookupByLibrary.simpleMessage(
      "Экспериментальные настройки, используйте с осторожностью",
    ),
    "expirationTime": MessageLookupByLibrary.simpleMessage("Срок действия"),
    "expired": MessageLookupByLibrary.simpleMessage("Истекший"),
    "export": MessageLookupByLibrary.simpleMessage("Экспорт"),
    "exportFile": MessageLookupByLibrary.simpleMessage("Экспорт файла"),
    "exportLogs": MessageLookupByLibrary.simpleMessage("Экспорт логов"),
    "exportSuccess": MessageLookupByLibrary.simpleMessage("Экспорт успешен"),
    "expressiveScheme": MessageLookupByLibrary.simpleMessage("Экспрессивный"),
    "externalController": MessageLookupByLibrary.simpleMessage(
      "Внешнее управление",
    ),
    "externalControllerDesc": MessageLookupByLibrary.simpleMessage(
      "По умолчанию выключено. При включении слушает только 127.0.0.1 и требует секрет ниже; другие устройства подключиться не могут.",
    ),
    "externalLink": MessageLookupByLibrary.simpleMessage("Внешняя ссылка"),
    "externalResources": MessageLookupByLibrary.simpleMessage(
      "Внешние ресурсы",
    ),
    "fadingCircle": MessageLookupByLibrary.simpleMessage("Затухающий круг"),
    "fadingCube": MessageLookupByLibrary.simpleMessage("Затухающий куб"),
    "fadingFour": MessageLookupByLibrary.simpleMessage("Затухающие точки"),
    "fadingGrid": MessageLookupByLibrary.simpleMessage("Затухающая сетка"),
    "fakeIpDisableMapping": MessageLookupByLibrary.simpleMessage(
      "Отключить сопоставление FakeIP",
    ),
    "fakeIpDisableMappingDesc": MessageLookupByLibrary.simpleMessage(
      "Не записывать соответствие FakeIP и доменов",
    ),
    "fakeIpFilterBlacklistDesc": MessageLookupByLibrary.simpleMessage(
      "Домены из списка получают реальные IP; все остальные — поддельные IP.",
    ),
    "fakeIpFilterMode": MessageLookupByLibrary.simpleMessage(
      "Режим фильтрации FakeIP",
    ),
    "fakeIpFilterModeDesc": MessageLookupByLibrary.simpleMessage(
      "Указать режим фильтрации FakeIP",
    ),
    "fakeIpFilterRuleDesc": MessageLookupByLibrary.simpleMessage(
      "Использовать список фильтра как правила и решать по каждому домену.",
    ),
    "fakeIpFilterWhitelistDesc": MessageLookupByLibrary.simpleMessage(
      "Только домены из списка получают поддельные IP; все остальные — реальные IP.",
    ),
    "fakeipFilter": MessageLookupByLibrary.simpleMessage("Фильтр FakeIP"),
    "fakeipFilterDesc": MessageLookupByLibrary.simpleMessage(
      "Домены из списка без FakeIP",
    ),
    "fakeipRange": MessageLookupByLibrary.simpleMessage("Диапазон FakeIP"),
    "fakeipRangeV6": MessageLookupByLibrary.simpleMessage("Диапазон FakeIPv6"),
    "fakeipTtl": MessageLookupByLibrary.simpleMessage("Время жизни FakeIP"),
    "fallback": MessageLookupByLibrary.simpleMessage("Резервный DNS"),
    "fallbackConcurrent": MessageLookupByLibrary.simpleMessage(
      "Параллельный опрос резервного DNS",
    ),
    "fallbackConcurrentDesc": MessageLookupByLibrary.simpleMessage(
      "Одновременный опрос основного и резервного DNS",
    ),
    "fallbackDesc": MessageLookupByLibrary.simpleMessage(
      "Обычно используются зарубежные DNS",
    ),
    "fallbackDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Домены из списка всегда разрешаются через резервный DNS",
    ),
    "fallbackFilter": MessageLookupByLibrary.simpleMessage(
      "Фильтр резервного DNS",
    ),
    "fallbackIpcidrDesc": MessageLookupByLibrary.simpleMessage(
      "Эти диапазоны — загрязнение, нужен запасной DNS",
    ),
    "fast": MessageLookupByLibrary.simpleMessage("Быстро"),
    "fcmAndroidTip": MessageLookupByLibrary.simpleMessage(
      " Из-за ограничений системных разрешений на Android может потребоваться отключить \'Разрешить обход VPN\' в настройках сети для более точных результатов",
    ),
    "fcmOptimization": MessageLookupByLibrary.simpleMessage("Оптимизация FCM"),
    "fcmOptimizationDesc": MessageLookupByLibrary.simpleMessage(
      "Повышает стабильность FCM при прямом подключении",
    ),
    "fcmTip": MessageLookupByLibrary.simpleMessage(
      "Firebase Cloud Messaging (FCM) — кроссплатформенное решение для обмена сообщениями. Поддержка подключения зависит от устройства и сети, поэтому результаты носят справочный характер.",
    ),
    "fidelityScheme": MessageLookupByLibrary.simpleMessage("Высокая точность"),
    "file": MessageLookupByLibrary.simpleMessage("Файл"),
    "fileDesc": MessageLookupByLibrary.simpleMessage(
      "Загрузить файл конфигурации",
    ),
    "fileIsUpdate": MessageLookupByLibrary.simpleMessage(
      "Файл изменён. Сохранить изменения?",
    ),
    "filterSystemApp": MessageLookupByLibrary.simpleMessage(
      "Скрыть системные приложения",
    ),
    "findProcessAlwaysDesc": MessageLookupByLibrary.simpleMessage(
      "Искать процесс-владелец для каждого подключения; правила по процессам срабатывают лучше, ценой немного больших затрат.",
    ),
    "findProcessMode": MessageLookupByLibrary.simpleMessage(
      "Определение процессов",
    ),
    "findProcessModeDesc": MessageLookupByLibrary.simpleMessage(
      "Включить определение процессов",
    ),
    "findProcessOffDesc": MessageLookupByLibrary.simpleMessage(
      "Никогда не искать процессы; правила по именам процессов не срабатывают, затраты минимальны.",
    ),
    "findProcessStrictDesc": MessageLookupByLibrary.simpleMessage(
      "Искать процесс только когда правилу нужно имя процесса. Это вариант по умолчанию.",
    ),
    "flagged": MessageLookupByLibrary.simpleMessage("Помечен"),
    "flushDnsOnNetworkChange": MessageLookupByLibrary.simpleMessage(
      "Очистка кэша DNS",
    ),
    "flushDnsOnNetworkChangeDesc": MessageLookupByLibrary.simpleMessage(
      "Очищать кэш DNS при смене сети",
    ),
    "foldingCube": MessageLookupByLibrary.simpleMessage("Складывающийся куб"),
    "fontFamily": MessageLookupByLibrary.simpleMessage("Шрифт"),
    "forceDnsMapping": MessageLookupByLibrary.simpleMessage(
      "Принудительное DNS-отображение",
    ),
    "forceDnsMappingDesc": MessageLookupByLibrary.simpleMessage(
      "Сопоставляет домены с соединениями по DNS",
    ),
    "forceDomain": MessageLookupByLibrary.simpleMessage(
      "Принудительный сниффинг доменов",
    ),
    "forceDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Всегда проверять домены из списка",
    ),
    "forceGCDesc": MessageLookupByLibrary.simpleMessage(
      "Выполнить сброс мусора ядра? Экспериментально, используйте с осторожностью",
    ),
    "forceGCTitle": MessageLookupByLibrary.simpleMessage("Очистка кеша ядра"),
    "formatError": MessageLookupByLibrary.simpleMessage(
      "Неверный формат. Сверьтесь с подсказкой поля, исправьте и повторите.",
    ),
    "fourColumns": MessageLookupByLibrary.simpleMessage("4 колонки"),
    "frontMissing": m37,
    "frontProxy": MessageLookupByLibrary.simpleMessage("Предшествующий прокси"),
    "frontUdpUnsupported": MessageLookupByLibrary.simpleMessage(
      "Текущий предшествующий узел не поддерживает UDP. Проверьте настройки",
    ),
    "fruitSaladScheme": MessageLookupByLibrary.simpleMessage("Фруктовый микс"),
    "fullRestart": MessageLookupByLibrary.simpleMessage("Холодный перезапуск"),
    "fullRestartDesc": MessageLookupByLibrary.simpleMessage(
      "Ядро полностью перезапускается, память освобождается полнее",
    ),
    "gcStats": MessageLookupByLibrary.simpleMessage("Сборок GC / CPU"),
    "general": MessageLookupByLibrary.simpleMessage("Общие"),
    "generalDesc": MessageLookupByLibrary.simpleMessage(
      "Изменить глобальные настройки",
    ),
    "generate": MessageLookupByLibrary.simpleMessage("Создать"),
    "generateFromPrivateKey": MessageLookupByLibrary.simpleMessage(
      "Создать из приватного ключа",
    ),
    "generateSecret": MessageLookupByLibrary.simpleMessage("Сгенерировать"),
    "geoBuiltInResources": MessageLookupByLibrary.simpleMessage(
      "Встроенные ресурсы GEO",
    ),
    "geoData": MessageLookupByLibrary.simpleMessage("Геоданные"),
    "geoDataNotDownloaded": MessageLookupByLibrary.simpleMessage(
      "Ещё не загружено",
    ),
    "geoDataUpToDate": MessageLookupByLibrary.simpleMessage(
      "Геоданные актуальны",
    ),
    "geoDataUpdate": MessageLookupByLibrary.simpleMessage("Обновить геоданные"),
    "geoDataUpdateFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось обновить геоданные. Проверьте сеть и повторите попытку",
    ),
    "geoDataUpdated": MessageLookupByLibrary.simpleMessage(
      "Геоданные обновлены",
    ),
    "geoDataVerifyFailed": MessageLookupByLibrary.simpleMessage(
      "Загруженные геоданные не прошли проверку и были удалены. Повторите попытку",
    ),
    "geoItemUpdated": m38,
    "geoSyncAllDone": MessageLookupByLibrary.simpleMessage(
      "Все геоданные синхронизированы",
    ),
    "geoSyncCancelled": MessageLookupByLibrary.simpleMessage(
      "Синхронизация городских данных отменена",
    ),
    "geoSyncFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось синхронизировать геоданные",
    ),
    "geoSyncFailedRemedy": MessageLookupByLibrary.simpleMessage(
      "Не удалось загрузить перечисленные выше элементы. Проверьте, что прокси-подключение работает, и повторите попытку.",
    ),
    "geoUnsignedCustomSource": MessageLookupByLibrary.simpleMessage(
      "Пользовательский источник · без подписи проекта",
    ),
    "geodataLoader": MessageLookupByLibrary.simpleMessage(
      "Экономия памяти GEO",
    ),
    "geodataLoaderDesc": MessageLookupByLibrary.simpleMessage(
      "Использовать загрузчик GEO с низким потреблением памяти",
    ),
    "geodataUse": MessageLookupByLibrary.simpleMessage("Загрузка GEO"),
    "geoipCode": MessageLookupByLibrary.simpleMessage("Код GeoIP"),
    "geoipFilterDesc": MessageLookupByLibrary.simpleMessage(
      "Проверять запасной DNS по географии IP",
    ),
    "gestureHintCollapseGroups": MessageLookupByLibrary.simpleMessage(
      "Двойной клик по заголовку — свернуть все группы",
    ),
    "gestureHintCopy": MessageLookupByLibrary.simpleMessage(
      "Долгое нажатие или правый клик — копировать",
    ),
    "gestureHintDelete": MessageLookupByLibrary.simpleMessage(
      "Долгое нажатие — удалить",
    ),
    "gestureHintDragMove": MessageLookupByLibrary.simpleMessage(
      "Долгое нажатие и перетаскивание — переместить",
    ),
    "gestureHintDragSort": MessageLookupByLibrary.simpleMessage(
      "Перетащите для сортировки",
    ),
    "gestureHintEdit": MessageLookupByLibrary.simpleMessage(
      "Долгое нажатие — изменить",
    ),
    "gestureHintExitDetail": MessageLookupByLibrary.simpleMessage(
      "Долгое нажатие — детали выхода",
    ),
    "gestureHintModeSheet": MessageLookupByLibrary.simpleMessage(
      "Долгое нажатие — настройки режима",
    ),
    "gestureHintNodeActions": MessageLookupByLibrary.simpleMessage(
      "Долгое нажатие — просмотр, правый клик — меню",
    ),
    "gestureHintProfileActions": MessageLookupByLibrary.simpleMessage(
      "Долгое нажатие — просмотр конфига, правый клик — меню",
    ),
    "gestureHintRestartCore": MessageLookupByLibrary.simpleMessage(
      "Долгое нажатие — перезапуск ядра",
    ),
    "getOriginRules": MessageLookupByLibrary.simpleMessage(
      "Получить исходные правила",
    ),
    "global": MessageLookupByLibrary.simpleMessage("Глобально"),
    "globalDelayTest": MessageLookupByLibrary.simpleMessage(
      "Глобальный тест задержки цепочки",
    ),
    "globalDelayTestDone": MessageLookupByLibrary.simpleMessage(
      "Тест завершён",
    ),
    "globalDelayTestFailed": MessageLookupByLibrary.simpleMessage("Не удалось"),
    "globalDelayTesting": MessageLookupByLibrary.simpleMessage("Тестирование"),
    "go": MessageLookupByLibrary.simpleMessage("Перейти"),
    "goDownload": MessageLookupByLibrary.simpleMessage("Перейти к загрузке"),
    "groupNodeCount": m39,
    "groupOrderTip": MessageLookupByLibrary.simpleMessage(
      "Проверяются сверху вниз, перетащите для изменения порядка",
    ),
    "guardianAphrodite": MessageLookupByLibrary.simpleMessage("Афродита"),
    "guardianApollo": MessageLookupByLibrary.simpleMessage("Аполлон"),
    "guardianAres": MessageLookupByLibrary.simpleMessage("Арес"),
    "guardianArtemis": MessageLookupByLibrary.simpleMessage("Артемида"),
    "guardianAstraea": MessageLookupByLibrary.simpleMessage("Астрея"),
    "guardianHades": MessageLookupByLibrary.simpleMessage("Аид"),
    "guardianHermes": MessageLookupByLibrary.simpleMessage("Гермес"),
    "guardianKronos": MessageLookupByLibrary.simpleMessage("Кронос"),
    "guardianLine": m40,
    "guardianPoseidon": MessageLookupByLibrary.simpleMessage("Посейдон"),
    "guardianThemis": MessageLookupByLibrary.simpleMessage("Фемида"),
    "guardianUranus": MessageLookupByLibrary.simpleMessage("Уран"),
    "guardianZeus": MessageLookupByLibrary.simpleMessage("Зевс"),
    "guideAcademicBody": MessageLookupByLibrary.simpleMessage(
      "Что это: научные общества и конференции, исследовательские базы, журналы и исследовательские инструменты (например, Hugging Face, Docker и Stack Overflow) выделены в отдельную группу, чтобы для входа в журналы и научных загрузок можно было выбрать стабильный выход.\nПо умолчанию: прокси по умолчанию — работает сразу после импорта подписки, настраивать ничего не нужно.\nКак пользоваться: на странице прокси нажмите группу «学术科研» и выберите стабильный узел или региональную группу; если не выбирать, группа следует за прокси по умолчанию.\nЧто изменится: затрагиваются только научные домены; отечественные научные сайты по-прежнему идут напрямую, остальная маршрутизация не меняется.\nЧастые вопросы: если журнал жалуется на регион, переключите эту группу на выход в регионе вашего учреждения и обновите страницу; если загрузки медленные, переключитесь на автовыбор.",
    ),
    "guideAcademicTitle": MessageLookupByLibrary.simpleMessage(
      "Группа «Наука и исследования»",
    ),
    "guideClearHealthBody": MessageLookupByLibrary.simpleMessage(
      "Что: удаляет все записанные образцы и локальный файл истории. Не влияет на узлы, настройки и текущее соединение.",
    ),
    "guideClearHealthTitle": MessageLookupByLibrary.simpleMessage(
      "Очистить историю",
    ),
    "guideCoexistenceBody": MessageLookupByLibrary.simpleMessage(
      "Что: встроенная групповая сеть и прокси делят один TUN, один путь DNS и одну настройку системного прокси. Этот список по каждой поверхности показывает, кто сейчас главный: маршрут tailnet, имена MagicDNS, обход системного прокси, захват TUN и DNS выхода. По умолчанию вход выключен при каждом запуске; пока выключен, трафик tailnet идёт напрямую и не трогается. Включение направляет адреса tailnet во вход, разрешает имена устройств через него и автоматически добавляет имя и диапазоны tailnet в обход системного прокси, чтобы браузеры не отдавали их сначала порту прокси; ваш список обхода не меняется и при выключении восстанавливается как был. Если строка требует внимания, в ней написано, что изменить; само здесь ничего не переключается.",
    ),
    "guideCoexistenceTitle": MessageLookupByLibrary.simpleMessage(
      "Проверка сосуществования",
    ),
    "guideConcurrencyBody": MessageLookupByLibrary.simpleMessage(
      "Что: сколько узлов тест задержки измеряет одновременно. По умолчанию: максимум. Снизьте, если тесты мешают соединению. Влияет только на тесты.",
    ),
    "guideConcurrencyTitle": MessageLookupByLibrary.simpleMessage(
      "Лимит параллельности",
    ),
    "guideDelayAnimationBody": MessageLookupByLibrary.simpleMessage(
      "Что: как анимируется число задержки во время теста. По умолчанию: пульс, синхронно. Только внешний вид.",
    ),
    "guideDelayAnimationTitle": MessageLookupByLibrary.simpleMessage(
      "Анимация задержки",
    ),
    "guideHistoryHealthBody": MessageLookupByLibrary.simpleMessage(
      "Что: 7-дневная запись ваших тестов задержки, сведённая по узлам в оценку здоровья, доступность и медианную задержку. Нажмите узел, чтобы увидеть график. Для оценки нужно минимум 3 теста. Записи хранятся только на устройстве и никуда не отправляются. В деталях также оценка A–F, где потеряны баллы, p90 и стабильность, а также доступность текущего выхода; пропускная способность измеряется только ручным тестом. Умное переключение (по умолчанию выкл.) позволяет автогруппам выбирать по здоровью с чувствительностью ленивая/сбалансированная/активная; разделение по сетям хранит домашний Wi-Fi и мобильные данные отдельно.",
    ),
    "guideHistoryHealthTitle": MessageLookupByLibrary.simpleMessage(
      "История здоровья",
    ),
    "guideIconBody": MessageLookupByLibrary.simpleMessage(
      "Что: иконки групп по шаблону имени. По умолчанию: встроенные правила. Только внешний вид.",
    ),
    "guideIconTitle": MessageLookupByLibrary.simpleMessage("Настройка иконок"),
    "guideIntervalBody": MessageLookupByLibrary.simpleMessage(
      "Что: как часто автогруппы перепроверяют узлы в фоне. По умолчанию: настройка каждой группы (сгенерированные — 3 минуты). Короче — быстрее реакция, но больше трафика и расхода батареи. У цепных входных/выходных автогрупп защитный минимум сохраняется всегда.",
    ),
    "guideIntervalTitle": MessageLookupByLibrary.simpleMessage(
      "Интервал проверки",
    ),
    "guideNodeExclusionBody": MessageLookupByLibrary.simpleMessage(
      "Что: узлы, чьи имена совпадают с шаблоном, удаляются из всех групп. По умолчанию: пусто, ничего не исключается. Меняйте, только если в подписке есть узлы, которые вы никогда не хотите использовать. Опустевшая группа отклоняет трафик, а не идёт напрямую.",
    ),
    "guideNodeExclusionTitle": MessageLookupByLibrary.simpleMessage(
      "Исключение узлов",
    ),
    "guidePrivacyModeBody": MessageLookupByLibrary.simpleMessage(
      "Что: один переключатель скрывает имена подписок, узлов и групп, домены, IP, город выхода и идентификаторы аккаунтов везде, где они показаны, чтобы скриншоты и демонстрация экрана их не выдавали. По умолчанию выключено. Только отображение: соединение, настройки и локальная диагностика сохраняют настоящие значения, выключение всё возвращает. Пока включено, виден баннер. После перезапуска выключается само.Быстрый вход: долгое нажатие на заголовок главного экрана (на компьютере — правый клик) включает режим приватности; выход — нажатие на баннер сверху. Повторное долгое нажатие, пока режим включён, его не выключает.",
    ),
    "guidePrivacyModeTitle": MessageLookupByLibrary.simpleMessage(
      "Режим приватности",
    ),
    "guideRecordHealthBody": MessageLookupByLibrary.simpleMessage(
      "Что: переключатель, начинающий сохранять результаты тестов. По умолчанию: выключено, ничего не записывается. После включения записываются ручные, групповые, глобальные тесты и тесты при переключении. Выключение останавливает запись, но существующие записи остаются до очистки или истечения 7 дней.",
    ),
    "guideRecordHealthTitle": MessageLookupByLibrary.simpleMessage(
      "Записывать историю задержек",
    ),
    "guideRuleTargetsBody": MessageLookupByLibrary.simpleMessage(
      "Что значит каждый вариант при добавлении правила из соединения: «Напрямую» — без прокси (внутренние, частные и tailnet-цели по умолчанию идут напрямую; для цели, не определённой как внутренняя, нужно подтвердить предупреждение, потому что настоящий адрес будет виден). «Отклонить» полностью блокирует цель. Группа политик передаёт трафик этой группе. По умолчанию никогда не выбирается GLOBAL: внутренние цели — напрямую, остальные — в группу, в которую соединение попало сейчас, либо в группу прокси по умолчанию.",
    ),
    "guideTimeoutBody": MessageLookupByLibrary.simpleMessage(
      "Что: узел, не ответивший за это время, считается недоступным. По умолчанию: 5 секунд. Укоротите для быстрых тестов; удлините, если медленные, но рабочие узлы постоянно показывают тайм-аут.",
    ),
    "guideTimeoutTitle": MessageLookupByLibrary.simpleMessage("Тайм-аут"),
    "guideToleranceBody": MessageLookupByLibrary.simpleMessage(
      "Что: автогруппа переключается, только если другой узел быстрее текущего больше чем на это значение. По умолчанию: настройка каждой группы (сгенерированные — 200 мс, против дёрганий). Меньше — погоня за самым быстрым; больше — стабильность. У цепных групп сохраняется минимум 200 мс.",
    ),
    "guideToleranceTitle": MessageLookupByLibrary.simpleMessage(
      "Допуск задержки",
    ),
    "guideWeakNetworkBody": MessageLookupByLibrary.simpleMessage(
      "Цель: сохранять плавность на физически слабом канале — затухание сигнала в метро, тоннелях, подвалах и скоростных поездах; переключения между Wi-Fi и сотовой сетью, между базовыми станциями, откат 5G/4G и возврат, смена IP, прерывистые обрывы, высокая задержка, джиттер и потери. Потоки не должны рваться, паузы — короткие, а восстановление после тоннеля или переключения занимает секунды без ручного переподключения. Включено по умолчанию; на хорошей сети ничего не меняется.\n\nКак обрабатываются переключения: короткий обрыв с возвратом в ту же сеть (въезд и выезд из тоннеля, сигнал ненадолго пропал) сохраняет соединения и кэш DNS — соединения сами продолжаются за счёт повторной передачи, а текущий узел прогревается заранее. Настоящее переключение (Wi-Fi на сотовую сеть или слишком долгий обрыв) сразу закрывает устаревшие соединения, сбрасывает DNS и прогревает новый путь, восстанавливаясь за секунды. Если переключения слишком часты на границе сигнала, соединения не рвутся при каждом скачке — режим пережидает, пока канал не стабилизируется.\n\nПока канал слабый, также: keep-alive отправляется чаще, чтобы оператор не закрывал простаивающие соединения; оценка задержки расширяется, чтобы джиттер не убивал хорошие узлы и не вызывал метаний между ними; DNS даётся достаточно времени, чтобы разрешать имена сквозь потери пакетов, а его кэш сохраняется сквозь обрывы; если все UDP-узлы не работают, а TCP-узлы работают, сеть считается ограничивающей UDP, и в автогруппах предпочитаются TCP-узлы. Оценка строится на событиях переключений/обрывов и одновременном ухудшении многих узлов; один мёртвый узел никогда не запускает режим.\n\nВаши ручные интервал, допуск, тайм-аут и ручной выбор узлов не переопределяются. Отключите, если автоматическая подстройка не нужна; обработка переключений вернётся к прежнему поведению.",
    ),
    "guideWeakNetworkTitle": MessageLookupByLibrary.simpleMessage(
      "Адаптация к слабой сети",
    ),
    "harmonyFont": MessageLookupByLibrary.simpleMessage("Исправление шрифта"),
    "harmonyFontDesc": MessageLookupByLibrary.simpleMessage(
      "Встроенный шрифт для исправления отображения",
    ),
    "hasCacheChange": MessageLookupByLibrary.simpleMessage(
      "Кэшировать изменения?",
    ),
    "health": MessageLookupByLibrary.simpleMessage("Здоровье"),
    "healthAvailability": MessageLookupByLibrary.simpleMessage("Доступность"),
    "healthCheckTimeout": MessageLookupByLibrary.simpleMessage(
      "Таймаут проверки",
    ),
    "healthCheckTimeoutDesc": MessageLookupByLibrary.simpleMessage(
      "Таймаут проверки работоспособности узлов",
    ),
    "healthDeductionLine": m41,
    "healthDeductions": MessageLookupByLibrary.simpleMessage(
      "Где потеряны баллы",
    ),
    "healthExcellent": MessageLookupByLibrary.simpleMessage("Отлично"),
    "healthFair": MessageLookupByLibrary.simpleMessage("Средне"),
    "healthGrade": m42,
    "healthInsufficient": MessageLookupByLibrary.simpleMessage(
      "Пока мало данных",
    ),
    "healthLatencyDim": MessageLookupByLibrary.simpleMessage(
      "Типичная задержка",
    ),
    "healthMedian": MessageLookupByLibrary.simpleMessage("Медианная задержка"),
    "healthPoor": MessageLookupByLibrary.simpleMessage("Плохо"),
    "healthReachability": MessageLookupByLibrary.simpleMessage(
      "Доступность текущего выхода",
    ),
    "healthReachabilityLine": m43,
    "healthReachabilityNone": MessageLookupByLibrary.simpleMessage(
      "Для текущего выхода ещё нет завершённой проверки разблокировки. Это описывает выход в момент проверки, а не отдельный узел.",
    ),
    "healthSamples": m44,
    "healthScore": MessageLookupByLibrary.simpleMessage("Оценка здоровья"),
    "healthScored": m45,
    "healthSettings": MessageLookupByLibrary.simpleMessage(
      "Настройки здоровья",
    ),
    "healthSort": MessageLookupByLibrary.simpleMessage("По здоровью"),
    "healthStability": MessageLookupByLibrary.simpleMessage("Стабильность"),
    "healthThroughputNote": MessageLookupByLibrary.simpleMessage(
      "Пропускная способность измеряется только ручным тестом скорости и никогда сама. Автопереключение остаётся внутри существующих автогрупп и не перекрывает ручной выбор.",
    ),
    "heapObjects": MessageLookupByLibrary.simpleMessage("Объекты кучи"),
    "hideTimeoutProxies": MessageLookupByLibrary.simpleMessage(
      "Скрыть недоступные узлы",
    ),
    "highPriority": MessageLookupByLibrary.simpleMessage("Высокий приоритет"),
    "highPriorityDesc": MessageLookupByLibrary.simpleMessage(
      "Повысить приоритет приложения и ядра",
    ),
    "highRefreshRate": MessageLookupByLibrary.simpleMessage(
      "Высокая частота обновления",
    ),
    "highRefreshRateDesc": MessageLookupByLibrary.simpleMessage(
      "Максимальная частота обновления экрана",
    ),
    "historyEntries": MessageLookupByLibrary.simpleMessage(
      "История логов/запросов",
    ),
    "historyHealth": MessageLookupByLibrary.simpleMessage("История здоровья"),
    "hitCount": m46,
    "homeBandOpacity": MessageLookupByLibrary.simpleMessage(
      "Непрозрачность панелей",
    ),
    "homeClear": MessageLookupByLibrary.simpleMessage("Очистить"),
    "homeCustomBackground": MessageLookupByLibrary.simpleMessage("Свой фон"),
    "homeDownloadLabel": MessageLookupByLibrary.simpleMessage(
      "Входящая скорость",
    ),
    "homeDurationLabel": MessageLookupByLibrary.simpleMessage("Время работы"),
    "homeFollowDefault": MessageLookupByLibrary.simpleMessage("По умолчанию"),
    "homeFontScale": MessageLookupByLibrary.simpleMessage("Размер текста"),
    "homeGroupLabel": MessageLookupByLibrary.simpleMessage("Выбор узла"),
    "homeIntranetFootnote": MessageLookupByLibrary.simpleMessage(
      "Скрыто наполовину",
    ),
    "homeLabelColor": MessageLookupByLibrary.simpleMessage("Цвет текста"),
    "homeLayoutSettings": MessageLookupByLibrary.simpleMessage(
      "Настройки макета",
    ),
    "homeMemoryFootnote": MessageLookupByLibrary.simpleMessage("Ядро"),
    "homeModeLabel": MessageLookupByLibrary.simpleMessage("Режим работы"),
    "homeModuleSpacing": MessageLookupByLibrary.simpleMessage(
      "Интервал модулей",
    ),
    "homePickImage": MessageLookupByLibrary.simpleMessage(
      "Выбрать изображение",
    ),
    "homePowerHint": MessageLookupByLibrary.simpleMessage(
      "Долгое нажатие — перезапуск ядра",
    ),
    "homeResetItem": MessageLookupByLibrary.simpleMessage("Сбросить"),
    "homeSloganHint": MessageLookupByLibrary.simpleMessage(
      "Приятного использования Angela Mihomo",
    ),
    "homeStatusLabel": MessageLookupByLibrary.simpleMessage("Состояние"),
    "homeSubscriptionLabel": MessageLookupByLibrary.simpleMessage(
      "Текущая подписка",
    ),
    "homeSwitchOff": MessageLookupByLibrary.simpleMessage("Выкл"),
    "homeSwitchOn": MessageLookupByLibrary.simpleMessage("Вкл"),
    "homeTrackWidth": MessageLookupByLibrary.simpleMessage("Ширина дорожки"),
    "homeUploadLabel": MessageLookupByLibrary.simpleMessage(
      "Исходящая скорость",
    ),
    "homeZodiacLabel": MessageLookupByLibrary.simpleMessage("Тема"),
    "host": MessageLookupByLibrary.simpleMessage("Хост"),
    "hostsDesc": MessageLookupByLibrary.simpleMessage(
      "Добавить hosts к текущей конфигурации",
    ),
    "hotReload": MessageLookupByLibrary.simpleMessage("Горячая перезагрузка"),
    "hotReloadDesc": MessageLookupByLibrary.simpleMessage(
      "Ядро продолжает работать, подписки переключаются быстрее",
    ),
    "hotkeyConflict": MessageLookupByLibrary.simpleMessage(
      "Конфликт горячих клавиш",
    ),
    "hotkeyManagement": MessageLookupByLibrary.simpleMessage(
      "Управление горячими клавишами",
    ),
    "hotkeyManagementDesc": MessageLookupByLibrary.simpleMessage(
      "Управление приложением с клавиатуры",
    ),
    "hourGlass": MessageLookupByLibrary.simpleMessage("Песочные часы"),
    "hours": m47,
    "httpPortSniffer": MessageLookupByLibrary.simpleMessage(
      "HTTP порты сниффера",
    ),
    "icmpForwarding": MessageLookupByLibrary.simpleMessage("Пересылка ICMP"),
    "icmpForwardingDesc": MessageLookupByLibrary.simpleMessage(
      "Включить поддержку ICMP Ping",
    ),
    "icon": MessageLookupByLibrary.simpleMessage("Иконка"),
    "iconConfiguration": MessageLookupByLibrary.simpleMessage(
      "Настройки значков",
    ),
    "iconConfigurationDesc": MessageLookupByLibrary.simpleMessage(
      "Настройка значков ICON групп прокси",
    ),
    "iconCount": m48,
    "iconSets": MessageLookupByLibrary.simpleMessage("Наборы значков"),
    "iconStyle": MessageLookupByLibrary.simpleMessage("Стиль иконок"),
    "iconUrl": MessageLookupByLibrary.simpleMessage("URL значка"),
    "import": MessageLookupByLibrary.simpleMessage("Импорт"),
    "importFailed": MessageLookupByLibrary.simpleMessage(
      "Импорт не удался. Проверьте, что содержимое полное и в поддерживаемом формате, затем повторите.",
    ),
    "importFile": MessageLookupByLibrary.simpleMessage("Импорт из файла"),
    "importFromCode": MessageLookupByLibrary.simpleMessage("Импорт из кода"),
    "importFromURL": MessageLookupByLibrary.simpleMessage("Импорт из URL"),
    "importUrl": MessageLookupByLibrary.simpleMessage("Импорт по URL"),
    "inUse": MessageLookupByLibrary.simpleMessage("Текущий"),
    "inbound": MessageLookupByLibrary.simpleMessage("Входящее"),
    "inboundWithUser": m49,
    "independentNodes": MessageLookupByLibrary.simpleMessage(
      "Независимые узлы",
    ),
    "infiniteTime": MessageLookupByLibrary.simpleMessage("Бессрочно"),
    "init": MessageLookupByLibrary.simpleMessage("Инициализация"),
    "injectNode": MessageLookupByLibrary.simpleMessage(
      "Внедрить в этот профиль",
    ),
    "injectNodeDesc": MessageLookupByLibrary.simpleMessage(
      "В неуправляемом режиме действует только для текущего профиля",
    ),
    "injectNodeEmpty": MessageLookupByLibrary.simpleMessage(
      "Группы прокси можно выбрать после загрузки текущего профиля",
    ),
    "inputCorrectHotkey": MessageLookupByLibrary.simpleMessage(
      "Введите корректное сочетание клавиш",
    ),
    "installTime": MessageLookupByLibrary.simpleMessage("Время установки"),
    "intelligentSelected": MessageLookupByLibrary.simpleMessage("Умный выбор"),
    "internalTraffic": MessageLookupByLibrary.simpleMessage(
      "Внутренний трафик",
    ),
    "internet": MessageLookupByLibrary.simpleMessage("Интернет"),
    "interval": MessageLookupByLibrary.simpleMessage("Интервал"),
    "intranetAndGateway": MessageLookupByLibrary.simpleMessage("LAN и шлюз"),
    "intranetIP": MessageLookupByLibrary.simpleMessage("Локальный IP"),
    "invalidIconSet": MessageLookupByLibrary.simpleMessage(
      "Недопустимый набор значков",
    ),
    "invalidIpFormat": MessageLookupByLibrary.simpleMessage(
      "Неверный формат IP или CIDR. Введите адрес вида 192.168.1.1 или диапазон вида 192.168.1.0/24.",
    ),
    "invalidUrl": MessageLookupByLibrary.simpleMessage(
      "Недействительный URL. Введите полный адрес http:// или https://.",
    ),
    "ipAddress": MessageLookupByLibrary.simpleMessage("IP-адрес"),
    "ipClickBehavior": MessageLookupByLibrary.simpleMessage(
      "Режим отображения",
    ),
    "ipLookup": MessageLookupByLibrary.simpleMessage("Поиск IP"),
    "ipLookupDesc": MessageLookupByLibrary.simpleMessage(
      "Показывает город и провайдера вашего текущего выходного IP; можно проверить любой IP или домен",
    ),
    "ipLookupDescShort": MessageLookupByLibrary.simpleMessage(
      "Город и провайдер любого IP",
    ),
    "ipLookupDomesticExit": MessageLookupByLibrary.simpleMessage(
      "Внутренний локальный IP",
    ),
    "ipLookupHint": MessageLookupByLibrary.simpleMessage("IP или домен"),
    "ipLookupInvalid": MessageLookupByLibrary.simpleMessage(
      "Введите корректный IP или домен",
    ),
    "ipLookupLocal": MessageLookupByLibrary.simpleMessage("Локальная сеть"),
    "ipLookupMine": MessageLookupByLibrary.simpleMessage("Мой IP"),
    "ipLookupProxyExit": MessageLookupByLibrary.simpleMessage(
      "IP узла по умолчанию",
    ),
    "ipLookupResolveFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось разрешить домен",
    ),
    "ipLookupResult": MessageLookupByLibrary.simpleMessage("Результаты"),
    "ipPrivacyProtection": MessageLookupByLibrary.simpleMessage("Скрыть IP"),
    "ipQueryFailed": MessageLookupByLibrary.simpleMessage(
      "Запрос не удался. Проверьте сеть и повторите попытку.",
    ),
    "ipRiskAlert": MessageLookupByLibrary.simpleMessage(
      "Предупреждение о риске IP",
    ),
    "ipRiskAmountHigh": MessageLookupByLibrary.simpleMessage("Высокий"),
    "ipRiskAmountLow": MessageLookupByLibrary.simpleMessage("Низкий"),
    "ipRiskAmountMedium": MessageLookupByLibrary.simpleMessage("Средний"),
    "ipRiskAnonymousVpn": MessageLookupByLibrary.simpleMessage("Анонимный VPN"),
    "ipRiskBlacklist": MessageLookupByLibrary.simpleMessage(
      "Отметки в чёрных списках",
    ),
    "ipRiskCheck": MessageLookupByLibrary.simpleMessage("Проверить чистоту IP"),
    "ipRiskCommercialServer": MessageLookupByLibrary.simpleMessage(
      "Коммерческий сервер",
    ),
    "ipRiskDatacenter": MessageLookupByLibrary.simpleMessage("Дата-центр"),
    "ipRiskDisclosure": MessageLookupByLibrary.simpleMessage(
      "Когда включено, приложение отправляет текущий выходной IP стороннему сервису Scamalytics для оценки риска. Когда выключено, ничего не отправляется.",
    ),
    "ipRiskHigh": MessageLookupByLibrary.simpleMessage("Высокий риск"),
    "ipRiskHint": MessageLookupByLibrary.simpleMessage(
      "Введите IP для проверки",
    ),
    "ipRiskHomeBroadband": MessageLookupByLibrary.simpleMessage(
      "Премиальный резидентный IP",
    ),
    "ipRiskHostingOrProxy": MessageLookupByLibrary.simpleMessage(
      "Хостинг или прокси",
    ),
    "ipRiskHostname": MessageLookupByLibrary.simpleMessage("Имя хоста"),
    "ipRiskInvalid": MessageLookupByLibrary.simpleMessage(
      "Введите действительный публичный IP",
    ),
    "ipRiskLow": MessageLookupByLibrary.simpleMessage("Низкий риск"),
    "ipRiskMedium": MessageLookupByLibrary.simpleMessage("Средний риск"),
    "ipRiskNoteAmount": MessageLookupByLibrary.simpleMessage(
      "Наблюдаемый трафик",
    ),
    "ipRiskNoteAmountIsp": MessageLookupByLibrary.simpleMessage(
      "Трафик оператора",
    ),
    "ipRiskNoteConnection": MessageLookupByLibrary.simpleMessage(
      "Тип подключения",
    ),
    "ipRiskNoteDirect": m50,
    "ipRiskNoteFootnote": MessageLookupByLibrary.simpleMessage(
      "Оценка касается только веб-трафика; риск для другого трафика может отличаться.",
    ),
    "ipRiskNoteGeneric": MessageLookupByLibrary.simpleMessage(
      "Оценка мошенничества (0–100) отражает долю веб-трафика с этого IP, которую Scamalytics подозревает в мошенничестве.",
    ),
    "ipRiskNoteIndirect": m51,
    "ipRiskNoteOwner": MessageLookupByLibrary.simpleMessage("Владелец"),
    "ipRiskNoteProxying": MessageLookupByLibrary.simpleMessage(
      "Может проксировать трафик из других регионов; реальный пользователь может находиться где угодно",
    ),
    "ipRiskNoteShare": MessageLookupByLibrary.simpleMessage(
      "Подозрение на мошенничество",
    ),
    "ipRiskNoteTitle": MessageLookupByLibrary.simpleMessage(
      "Об оценке мошенничества",
    ),
    "ipRiskNoteWarningHigh": MessageLookupByLibrary.simpleMessage(
      "Веб-трафик с этого IP, вероятно, связан с мошенниками.",
    ),
    "ipRiskNoteWarningVeryHigh": MessageLookupByLibrary.simpleMessage(
      "Веб-трафик с этого IP с очень высокой вероятностью связан с мошенниками.",
    ),
    "ipRiskParseFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось прочитать результат проверки риска. Повторите попытку позже.",
    ),
    "ipRiskProxyType": MessageLookupByLibrary.simpleMessage("Тип прокси"),
    "ipRiskPublicProxy": MessageLookupByLibrary.simpleMessage(
      "Публичный прокси",
    ),
    "ipRiskResidentialProxy": MessageLookupByLibrary.simpleMessage(
      "Резидентный прокси",
    ),
    "ipRiskScore": MessageLookupByLibrary.simpleMessage("Оценка мошенничества"),
    "ipRiskSearchRobot": MessageLookupByLibrary.simpleMessage(
      "Поисковый робот",
    ),
    "ipRiskServer": MessageLookupByLibrary.simpleMessage("Сервер"),
    "ipRiskShareAlmostAll": MessageLookupByLibrary.simpleMessage("Почти весь"),
    "ipRiskShareLittle": MessageLookupByLibrary.simpleMessage(
      "Очень малая часть",
    ),
    "ipRiskShareSome": MessageLookupByLibrary.simpleMessage("Часть"),
    "ipRiskSource": MessageLookupByLibrary.simpleMessage("Источник"),
    "ipRiskTorExit": MessageLookupByLibrary.simpleMessage("Выходной узел Tor"),
    "ipRiskVeryHigh": MessageLookupByLibrary.simpleMessage(
      "Очень высокий риск",
    ),
    "ipRiskWebProxy": MessageLookupByLibrary.simpleMessage("Веб-прокси"),
    "ipcidr": MessageLookupByLibrary.simpleMessage("IP / маска"),
    "iperfAddressHint": MessageLookupByLibrary.simpleMessage(
      "Адрес сервера, например 192.168.1.5",
    ),
    "iperfAddressRequired": MessageLookupByLibrary.simpleMessage(
      "Введите адрес сервера",
    ),
    "iperfAddresses": MessageLookupByLibrary.simpleMessage("Адреса устройства"),
    "iperfBandwidth": MessageLookupByLibrary.simpleMessage("Битрейт"),
    "iperfBidir": MessageLookupByLibrary.simpleMessage("Оба"),
    "iperfClient": MessageLookupByLibrary.simpleMessage("Клиент"),
    "iperfCommands": MessageLookupByLibrary.simpleMessage("Команды iperf3"),
    "iperfConnecting": MessageLookupByLibrary.simpleMessage("Подключение…"),
    "iperfDirection": MessageLookupByLibrary.simpleMessage("Направление"),
    "iperfDone": MessageLookupByLibrary.simpleMessage("Тест завершён"),
    "iperfDuration": MessageLookupByLibrary.simpleMessage("Длительность"),
    "iperfErrorBusy": MessageLookupByLibrary.simpleMessage(
      "Сервер занят другим тестом. Повторите позже",
    ),
    "iperfErrorInterrupted": MessageLookupByLibrary.simpleMessage(
      "Тест прерван",
    ),
    "iperfErrorListen": MessageLookupByLibrary.simpleMessage(
      "Не удалось запустить сервер. Убедитесь, что другое приложение не занимает этот порт, или выберите другой порт и повторите.",
    ),
    "iperfErrorPortInUse": m52,
    "iperfErrorProtocol": MessageLookupByLibrary.simpleMessage(
      "Неожиданный ответ. Возможно, это не сервер iPerf3",
    ),
    "iperfErrorRefused": MessageLookupByLibrary.simpleMessage(
      "Подключение отклонено. Убедитесь, что сервер iPerf3 запущен",
    ),
    "iperfErrorServer": m53,
    "iperfErrorTimeout": MessageLookupByLibrary.simpleMessage(
      "Время подключения истекло. Проверьте адрес и сеть",
    ),
    "iperfErrorUdp": MessageLookupByLibrary.simpleMessage(
      "Ошибка UDP-рукопожатия. Возможно, его блокирует брандмауэр",
    ),
    "iperfErrorUnreachable": MessageLookupByLibrary.simpleMessage(
      "Не удаётся связаться с сервером",
    ),
    "iperfFirewallTip": MessageLookupByLibrary.simpleMessage(
      "Если другие устройства не могут подключиться, разрешите входящие подключения для ядра AngelaMihomo в брандмауэре.",
    ),
    "iperfLostPackets": m54,
    "iperfNoAddress": MessageLookupByLibrary.simpleMessage(
      "Адрес в локальной сети не найден. Проверьте подключение к Wi-Fi или Ethernet",
    ),
    "iperfParallel": MessageLookupByLibrary.simpleMessage("Потоки"),
    "iperfPeer": MessageLookupByLibrary.simpleMessage("Узел"),
    "iperfPort": MessageLookupByLibrary.simpleMessage("Порт"),
    "iperfPortInvalid": MessageLookupByLibrary.simpleMessage(
      "Введите порт от 1 до 65535",
    ),
    "iperfProtocol": MessageLookupByLibrary.simpleMessage("Протокол"),
    "iperfReady": MessageLookupByLibrary.simpleMessage(
      "Введите адрес сервера или отсканируйте QR-код",
    ),
    "iperfReceive": MessageLookupByLibrary.simpleMessage("Приём"),
    "iperfResult": MessageLookupByLibrary.simpleMessage("Результат"),
    "iperfRetest": MessageLookupByLibrary.simpleMessage("Повторить"),
    "iperfRetransmits": MessageLookupByLibrary.simpleMessage("Повторы"),
    "iperfRtt": MessageLookupByLibrary.simpleMessage("Задержка RTT"),
    "iperfRunning": MessageLookupByLibrary.simpleMessage("Идёт тест"),
    "iperfScan": MessageLookupByLibrary.simpleMessage(
      "Сканировать для подключения",
    ),
    "iperfScanHint": MessageLookupByLibrary.simpleMessage(
      "Отсканируйте в Angela Mihomo на другом устройстве, чтобы подключиться одним касанием",
    ),
    "iperfScanInvalid": MessageLookupByLibrary.simpleMessage(
      "Это не QR-код подключения iPerf3",
    ),
    "iperfScanned": m55,
    "iperfSeconds": m56,
    "iperfSend": MessageLookupByLibrary.simpleMessage("Передача"),
    "iperfServer": MessageLookupByLibrary.simpleMessage("Сервер"),
    "iperfServerListening": m57,
    "iperfServerOff": MessageLookupByLibrary.simpleMessage("Сервер не запущен"),
    "iperfServerOffHint": MessageLookupByLibrary.simpleMessage(
      "После запуска другие устройства смогут подключиться по QR-коду или по адресу этого устройства",
    ),
    "iperfServerStart": MessageLookupByLibrary.simpleMessage(
      "Запустить сервер",
    ),
    "iperfServerStop": MessageLookupByLibrary.simpleMessage(
      "Остановить сервер",
    ),
    "iperfServerTip": MessageLookupByLibrary.simpleMessage(
      "Сервер работает, только пока открыта эта страница, и останавливается при выходе. Пока он работает, экран не гаснет.",
    ),
    "iperfStart": MessageLookupByLibrary.simpleMessage("Начать тест"),
    "iperfStopFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось остановить сервер iperf; порт может всё ещё использоваться",
    ),
    "iperfStreams": m58,
    "iperfTest": MessageLookupByLibrary.simpleMessage("Инструмент iPerf3"),
    "iperfTestDesc": MessageLookupByLibrary.simpleMessage(
      "Измеряет реальную скорость между двумя устройствами, например телефоном и ПК в локальной сети (совместимо с iperf3)",
    ),
    "iperfTestDescShort": MessageLookupByLibrary.simpleMessage(
      "Реальная скорость между устройствами",
    ),
    "iperfThroughput": MessageLookupByLibrary.simpleMessage("Скорость"),
    "iperfTransferred": MessageLookupByLibrary.simpleMessage("Объём"),
    "iperfUdpUnavailable": MessageLookupByLibrary.simpleMessage(
      "UDP-порт занят, доступны только тесты TCP.",
    ),
    "iperfWaiting": MessageLookupByLibrary.simpleMessage("Ожидание клиента"),
    "ipv6Desc": MessageLookupByLibrary.simpleMessage("Включить поддержку IPv6"),
    "ipv6InboundDesc": MessageLookupByLibrary.simpleMessage(
      "Разрешить входящие IPv6",
    ),
    "isp": MessageLookupByLibrary.simpleMessage("Провайдер"),
    "itemsCount": m59,
    "joinGroups": MessageLookupByLibrary.simpleMessage(
      "Добавить в группы прокси",
    ),
    "just": MessageLookupByLibrary.simpleMessage("Только что"),
    "keepAliveIntervalDesc": MessageLookupByLibrary.simpleMessage(
      "Интервал TCP keep-alive",
    ),
    "keepDockIcon": MessageLookupByLibrary.simpleMessage("Закрепить в Dock"),
    "keepDockIconDesc": MessageLookupByLibrary.simpleMessage(
      "Сохранять иконку приложения в Dock",
    ),
    "key": MessageLookupByLibrary.simpleMessage("Ключ"),
    "lanSharing": MessageLookupByLibrary.simpleMessage("Общий доступ в LAN"),
    "landingNode": MessageLookupByLibrary.simpleMessage("Выходной узел"),
    "landingNodeDesc": MessageLookupByLibrary.simpleMessage(
      "Подключается через выбранный предшествующий прокси и добавляется в выбранные группы прокси",
    ),
    "language": MessageLookupByLibrary.simpleMessage("Язык"),
    "largeRuleSetTip": MessageLookupByLibrary.simpleMessage(
      "Большие наборы правил занимают больше памяти",
    ),
    "lastEdit": MessageLookupByLibrary.simpleMessage(
      "Последнее редактирование",
    ),
    "lastGenerated": MessageLookupByLibrary.simpleMessage(
      "Последняя генерация",
    ),
    "layout": MessageLookupByLibrary.simpleMessage("Ширина"),
    "leftClickBehavior": MessageLookupByLibrary.simpleMessage("Действие ЛКМ"),
    "legacyBackupCredentialsWarning": MessageLookupByLibrary.simpleMessage(
      "Эта резервная копия создана в старой версии: учётные данные WebDAV в ней лишь слегка замаскированы, а не зашифрованы, поэтому любой, кто может прочитать файл копии, может их восстановить. Обращайтесь со старыми файлами резервных копий как с паролями в открытом виде — храните их в тайне или удалите, а если старой копией могли поделиться, смените пароль WebDAV.",
    ),
    "light": MessageLookupByLibrary.simpleMessage("Светлая"),
    "limitedUnlock": MessageLookupByLibrary.simpleMessage("Только оригиналы"),
    "lineWrap": MessageLookupByLibrary.simpleMessage("Перенос строк"),
    "linkOpenFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось открыть ссылку. Скопируйте её и откройте в браузере.",
    ),
    "listEmptyDesc": MessageLookupByLibrary.simpleMessage(
      "Список пуст. Нажмите + в правом нижнем углу, чтобы добавить запись.",
    ),
    "listen": MessageLookupByLibrary.simpleMessage("Прослушивание"),
    "liveConnections": MessageLookupByLibrary.simpleMessage(
      "Активные соединения",
    ),
    "liveHeap": MessageLookupByLibrary.simpleMessage("Живая куча"),
    "loadingFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось загрузить. Попробуйте ещё раз.",
    ),
    "loadingTimedOut": MessageLookupByLibrary.simpleMessage(
      "Загрузка превысила время ожидания. Проверьте соединение и повторите.",
    ),
    "local": MessageLookupByLibrary.simpleMessage("Локальное хранилище"),
    "localBackupDesc": MessageLookupByLibrary.simpleMessage(
      "Резервное копирование данных в файл",
    ),
    "localFile": MessageLookupByLibrary.simpleMessage("Локальный файл"),
    "localPing": MessageLookupByLibrary.simpleMessage("Локальный Ping"),
    "localPingAverage": MessageLookupByLibrary.simpleMessage("Средняя"),
    "localPingBytes": m60,
    "localPingClosed": MessageLookupByLibrary.simpleMessage("Порт закрыт"),
    "localPingCount": MessageLookupByLibrary.simpleMessage("Количество"),
    "localPingDesc": MessageLookupByLibrary.simpleMessage(
      "Без прокси проверяет доступность адреса, задержку и потери пакетов",
    ),
    "localPingDescShort": MessageLookupByLibrary.simpleMessage(
      "Задержка и потери напрямую",
    ),
    "localPingDone": MessageLookupByLibrary.simpleMessage("Ping завершён"),
    "localPingErrorDenied": MessageLookupByLibrary.simpleMessage(
      "Система запрещает ICMP. Используйте TCP или UDP Ping",
    ),
    "localPingErrorNetwork": MessageLookupByLibrary.simpleMessage(
      "Не удалось отправить пакеты Ping",
    ),
    "localPingErrorResolve": MessageLookupByLibrary.simpleMessage(
      "Не удалось разрешить домен",
    ),
    "localPingFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось отправить ping. Проверьте подключение к сети и повторите.",
    ),
    "localPingFrom": m61,
    "localPingGateway": MessageLookupByLibrary.simpleMessage("Шлюз"),
    "localPingListLimit": m62,
    "localPingMax": MessageLookupByLibrary.simpleMessage("Макс."),
    "localPingMin": MessageLookupByLibrary.simpleMessage("Мин."),
    "localPingReady": MessageLookupByLibrary.simpleMessage(
      "Выберите цель для запуска",
    ),
    "localPingReceived": MessageLookupByLibrary.simpleMessage("Получено"),
    "localPingResolving": MessageLookupByLibrary.simpleMessage(
      "Разрешение имени",
    ),
    "localPingResult": MessageLookupByLibrary.simpleMessage("Результат Ping"),
    "localPingRttSummary": m63,
    "localPingRunning": MessageLookupByLibrary.simpleMessage("Пингование"),
    "localPingSent": MessageLookupByLibrary.simpleMessage("Отправлено"),
    "localPingSize": MessageLookupByLibrary.simpleMessage("Размер пакета"),
    "localPingStart": MessageLookupByLibrary.simpleMessage("Начать Ping"),
    "localPingStats": m64,
    "localPingSummary": m65,
    "localPingTargetHint": MessageLookupByLibrary.simpleMessage(
      "Домен или IP-адрес",
    ),
    "localPingTcpTip": MessageLookupByLibrary.simpleMessage(
      "TCP Ping измеряет время установки соединения. Отказ в соединении тоже означает, что узел доступен",
    ),
    "localPingTimeout": MessageLookupByLibrary.simpleMessage(
      "Превышено время ожидания",
    ),
    "localPingUdpTip": MessageLookupByLibrary.simpleMessage(
      "На порт 53 отправляется DNS-запрос с ожиданием ответа. Большинство других портов не отвечают, поэтому тайм-аут не означает недоступность",
    ),
    "localPingUnreachable": MessageLookupByLibrary.simpleMessage(
      "Узел недоступен",
    ),
    "localRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "Восстановление из файла",
    ),
    "locate": MessageLookupByLibrary.simpleMessage("Найти"),
    "lockProxy": MessageLookupByLibrary.simpleMessage("Закрепить узел"),
    "log": MessageLookupByLibrary.simpleMessage("Лог"),
    "logClearFailed": MessageLookupByLibrary.simpleMessage(
      "Журналы не удалось полностью очистить; после перезапуска они могут появиться снова",
    ),
    "logLevel": MessageLookupByLibrary.simpleMessage("Уровень логов"),
    "logLevelDebugDesc": MessageLookupByLibrary.simpleMessage(
      "Самый подробный уровень, включая отладочный вывод; для поиска неисправностей.",
    ),
    "logLevelDebugHint": m66,
    "logLevelErrorDesc": MessageLookupByLibrary.simpleMessage("Только ошибки."),
    "logLevelInfoDesc": MessageLookupByLibrary.simpleMessage(
      "Обычные рабочие записи и всё, что серьёзнее.",
    ),
    "logLevelSilentDesc": MessageLookupByLibrary.simpleMessage(
      "Никаких журналов ядра.",
    ),
    "logLevelWarningDesc": MessageLookupByLibrary.simpleMessage(
      "Только предупреждения и ошибки.",
    ),
    "logcat": MessageLookupByLibrary.simpleMessage("Сбор логов"),
    "logcatDesc": MessageLookupByLibrary.simpleMessage("Показать раздел логов"),
    "logs": MessageLookupByLibrary.simpleMessage("Логи"),
    "logsDesc": MessageLookupByLibrary.simpleMessage("Просмотр логов"),
    "logsTest": MessageLookupByLibrary.simpleMessage("Тест логов"),
    "loopback": MessageLookupByLibrary.simpleMessage("Разблокировка UWP"),
    "loopbackDesc": MessageLookupByLibrary.simpleMessage(
      "Инструмент для разблокировки UWP loopback",
    ),
    "loopbackLaunchFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось запустить инструмент разблокировки loopback. Запустите от имени администратора и повторите.",
    ),
    "loopbackProtection": MessageLookupByLibrary.simpleMessage(
      "Защита от закольцовки",
    ),
    "loopbackProtectionDesc": MessageLookupByLibrary.simpleMessage(
      "Блокировать петли трафика из-за ошибок",
    ),
    "loose": MessageLookupByLibrary.simpleMessage("Максимальная"),
    "managedBundled": m67,
    "managedMode": MessageLookupByLibrary.simpleMessage("Управляемый режим"),
    "managedModeDesc": MessageLookupByLibrary.simpleMessage(
      "Группы прокси и правила создаются встроенным скриптом; когда выключено, маршрутизация идёт по подписке как есть",
    ),
    "managedNodeTip": MessageLookupByLibrary.simpleMessage(
      "Если группы региона нет, узел используется как обычный.",
    ),
    "managedOptions": MessageLookupByLibrary.simpleMessage(
      "Параметры по умолчанию",
    ),
    "managedOptionsDesc": m68,
    "managedRestoreTip": MessageLookupByLibrary.simpleMessage(
      "Вернуть встроенный скрипт и пересоздать все объединённые подписки?",
    ),
    "managedVersion": MessageLookupByLibrary.simpleMessage("Версия"),
    "manualInput": MessageLookupByLibrary.simpleMessage("Ручной ввод"),
    "manualRefreshIp": MessageLookupByLibrary.simpleMessage("Обновить IP"),
    "maximize": MessageLookupByLibrary.simpleMessage("Развернуть"),
    "mediaBatchAll": MessageLookupByLibrary.simpleMessage("Все узлы"),
    "mediaBatchAllDesc": MessageLookupByLibrary.simpleMessage(
      "Все узлы, кроме DIRECT",
    ),
    "mediaBatchGroup": MessageLookupByLibrary.simpleMessage("Тест"),
    "mediaBatchNoNodes": MessageLookupByLibrary.simpleMessage(
      "Нет узлов для проверки",
    ),
    "mediaBatchScope": MessageLookupByLibrary.simpleMessage(
      "Выберите, что проверить",
    ),
    "mediaBatchSummary": m69,
    "mediaBatchTest": MessageLookupByLibrary.simpleMessage(
      "Пакетная проверка узлов",
    ),
    "mediaUnlock": MessageLookupByLibrary.simpleMessage(
      "Разблокировка стриминга",
    ),
    "mediaUnlockColorfulIcons": MessageLookupByLibrary.simpleMessage(
      "Показывать цветные значки по умолчанию",
    ),
    "mediaUnlockColorfulIconsDesc": MessageLookupByLibrary.simpleMessage(
      "Показывать значки платформ в фирменных цветах, а не монохромными.",
    ),
    "mediaUnlockDisplaySettings": MessageLookupByLibrary.simpleMessage(
      "Настройки отображения",
    ),
    "mediaUnlockExtraDetails": MessageLookupByLibrary.simpleMessage(
      "Показывать больше сведений об IP",
    ),
    "mediaUnlockExtraDetailsDesc": MessageLookupByLibrary.simpleMessage(
      "Показывать в результатах дополнительные сведения по каждой платформе, например регион и тип IP.",
    ),
    "mediaUnlockFailed": MessageLookupByLibrary.simpleMessage(
      "Проверка не удалась",
    ),
    "mediaUnlockMiscSettings": MessageLookupByLibrary.simpleMessage(
      "Прочие настройки",
    ),
    "mediaUnlockMoreStreamingPlatforms": MessageLookupByLibrary.simpleMessage(
      "Больше платформ стриминга",
    ),
    "mediaUnlockMoreStreamingPlatformsDesc":
        MessageLookupByLibrary.simpleMessage(
          "Проверять также расширенный список стриминговых сервисов, помимо обычных платформ.",
        ),
    "mediaUnlockPinnedSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "Закрепить до 3 элементов в виджете",
    ),
    "mediaUnlockProxyFailed": MessageLookupByLibrary.simpleMessage(
      "Канал проверки не запустился; в этом раунде ничего не проверено",
    ),
    "mediaUnlockRefreshByCategory": MessageLookupByLibrary.simpleMessage(
      "Частичное обновление по текущей категории",
    ),
    "mediaUnlockRefreshByCategoryDesc": MessageLookupByLibrary.simpleMessage(
      "Обновлять по одной категории за раз, а не все платформы сразу.",
    ),
    "mediaUnlockRefreshOnNodeChange": MessageLookupByLibrary.simpleMessage(
      "Автообновление при смене узла",
    ),
    "mediaUnlockRefreshOnNodeChangeDesc": MessageLookupByLibrary.simpleMessage(
      "Автоматически повторять проверки разблокировки при смене выбранного узла.",
    ),
    "mediaUnlockRunAll": MessageLookupByLibrary.simpleMessage("Проверить все"),
    "mediaUnlockSelectLimit": MessageLookupByLibrary.simpleMessage(
      "Можно выбрать максимум 3 элемента",
    ),
    "mediaUnlockTitle": MessageLookupByLibrary.simpleMessage(
      "Разблокировка стриминга",
    ),
    "mediaUnlocked": MessageLookupByLibrary.simpleMessage("Разблокировано"),
    "memoryAlreadyOptimal": MessageLookupByLibrary.simpleMessage(
      "Память уже оптимальна",
    ),
    "memoryAndRuntime": MessageLookupByLibrary.simpleMessage(
      "Память и среда выполнения",
    ),
    "memoryFreed": m70,
    "memoryGcUnknown": MessageLookupByLibrary.simpleMessage(
      "Очистка памяти выполнена, но результат подтвердить не удалось",
    ),
    "memoryInfo": MessageLookupByLibrary.simpleMessage("Память"),
    "memoryInfoDesc": MessageLookupByLibrary.simpleMessage(
      "Текущее значение памяти — это динамическое потребление стека ядра во время выполнения, а не полная статистика памяти приложения, только для справки.",
    ),
    "mergeProfile": MessageLookupByLibrary.simpleMessage("Слияние подписок"),
    "mergeProfileDesc": MessageLookupByLibrary.simpleMessage(
      "Объединяет несколько подписок и управляет маршрутизацией в одном месте",
    ),
    "mergeProfileUnavailable": MessageLookupByLibrary.simpleMessage(
      "Для объединения нужно не менее двух профилей",
    ),
    "merged": MessageLookupByLibrary.simpleMessage("Объединён"),
    "mergedSubscriptionName": m71,
    "messageTest": MessageLookupByLibrary.simpleMessage("Тест сообщения"),
    "messageTestTip": MessageLookupByLibrary.simpleMessage(
      "Это тестовое сообщение.",
    ),
    "min": MessageLookupByLibrary.simpleMessage("Минимальная"),
    "minimize": MessageLookupByLibrary.simpleMessage("Свернуть"),
    "minimizeOnExit": MessageLookupByLibrary.simpleMessage(
      "Сворачивать при выходе",
    ),
    "minimizeOnExitDesc": MessageLookupByLibrary.simpleMessage(
      "Изменить поведение при выходе",
    ),
    "minutes": m72,
    "mixedPort": MessageLookupByLibrary.simpleMessage("Смешанный порт"),
    "mode": MessageLookupByLibrary.simpleMessage("Режим"),
    "modeDirectDesc": MessageLookupByLibrary.simpleMessage(
      "Отправлять весь трафик напрямую, без прокси.",
    ),
    "modeExplicitApplyUncertain": m73,
    "modeExplicitNotApplied": MessageLookupByLibrary.simpleMessage(
      "Режим правил / системные явные правила не применены: нет активного профиля или подготовка TUN недоступна.",
    ),
    "modeGlobalDesc": MessageLookupByLibrary.simpleMessage(
      "Отправлять весь трафик через выбранную группу прокси.",
    ),
    "modeRuleDesc": MessageLookupByLibrary.simpleMessage(
      "Маршрутизация по правилам: каждое подключение следует правилу, с которым совпало.",
    ),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("Монохром"),
    "months": m74,
    "more": MessageLookupByLibrary.simpleMessage("Подробности"),
    "moreIpInfo": MessageLookupByLibrary.simpleMessage(
      "Подробная информация об IP",
    ),
    "mrsCopyRawLink": MessageLookupByLibrary.simpleMessage(
      "Копировать как ссылку GitHub Raw",
    ),
    "mrsCopyUrl": MessageLookupByLibrary.simpleMessage("Копировать URL"),
    "mrsLookup": MessageLookupByLibrary.simpleMessage("Поиск MRS"),
    "mrsLookupDesc": MessageLookupByLibrary.simpleMessage(
      "Введите домен или IP, чтобы увидеть, в какие наборы правил он входит, и понять, почему сайт идёт через прокси или напрямую",
    ),
    "mrsLookupDescShort": MessageLookupByLibrary.simpleMessage(
      "Какие наборы правил покрывают домен",
    ),
    "mrsLookupHint": MessageLookupByLibrary.simpleMessage("Домен или IP"),
    "mrsMissing": MessageLookupByLibrary.simpleMessage(
      "Встроенный BundleMRS не найден",
    ),
    "mrsNoMatch": MessageLookupByLibrary.simpleMessage("Совпадений нет"),
    "mrsPrepareFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось загрузить встроенные наборы правил. Перезапустите приложение и повторите.",
    ),
    "mrsReferenced": MessageLookupByLibrary.simpleMessage("Используется"),
    "mrsResolveDns": MessageLookupByLibrary.simpleMessage(
      "Разрешать домен по правилам DNS",
    ),
    "mrsResolveDnsDesc": MessageLookupByLibrary.simpleMessage(
      "Если включено, домены разрешаются в IP по текущей настройке DNS, и эти IP тоже проверяются",
    ),
    "mrsRules": m75,
    "mrsTapAction": MessageLookupByLibrary.simpleMessage(
      "Действие при нажатии",
    ),
    "mrsVia": m76,
    "mrsViewRules": MessageLookupByLibrary.simpleMessage("Список правил"),
    "mtuCustomDesc": MessageLookupByLibrary.simpleMessage(
      "Ввести значение MTU вручную.",
    ),
    "mtuJumboDesc": MessageLookupByLibrary.simpleMessage(
      "Гигантские кадры: меньше пакетов, но весь канал должен поддерживать 9000.",
    ),
    "mtuMediumDesc": MessageLookupByLibrary.simpleMessage(
      "Увеличенный MTU, балансирующий накладные расходы и совместимость.",
    ),
    "name": MessageLookupByLibrary.simpleMessage("Имя"),
    "nameSort": MessageLookupByLibrary.simpleMessage("По имени"),
    "nameserver": MessageLookupByLibrary.simpleMessage("Основной DNS"),
    "nameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Разрешение доменов",
    ),
    "nameserverPolicy": MessageLookupByLibrary.simpleMessage("Политика DNS"),
    "nameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "Указать политику DNS для конкретных доменов",
    ),
    "natCopyResult": MessageLookupByLibrary.simpleMessage(
      "Копировать результат",
    ),
    "natDescBlocked": MessageLookupByLibrary.simpleMessage(
      "Ответ STUN не получен: UDP может блокироваться файрволом, провайдером или узлом.",
    ),
    "natDescCone": MessageLookupByLibrary.simpleMessage(
      "Большинство P2P-приложений и онлайн-игр будут работать нормально. Этот сервер не может точно определить тип среди NAT1–3 — для точного результата попробуйте другой сервер.",
    ),
    "natDescFullCone": MessageLookupByLibrary.simpleMessage(
      "NAT1: любой внешний узел может подключиться. Лучший вариант для P2P, игр и звонков.",
    ),
    "natDescOpen": MessageLookupByLibrary.simpleMessage(
      "NAT отсутствует, внешние узлы могут подключаться напрямую — идеально для P2P и игр.",
    ),
    "natDescPortRestricted": MessageLookupByLibrary.simpleMessage(
      "NAT3: отвечать может только тот адрес и порт, к которому вы обращались. Для части P2P и игр нужен релей.",
    ),
    "natDescRestricted": MessageLookupByLibrary.simpleMessage(
      "NAT2: отвечать могут только адреса, к которым вы обращались. Большинство P2P и игр работают.",
    ),
    "natDescSymmetric": MessageLookupByLibrary.simpleMessage(
      "NAT4: для каждого адреса выделяется свой порт. Прямой P2P почти невозможен, нужен релей.",
    ),
    "natDescUnknown": MessageLookupByLibrary.simpleMessage(
      "Не удалось определить тип NAT.",
    ),
    "natErrorUnavailable": MessageLookupByLibrary.simpleMessage(
      "Не удалось подключиться к STUN-серверу",
    ),
    "natErrorUnsupported": MessageLookupByLibrary.simpleMessage(
      "Выбранный выход не поддерживает UDP",
    ),
    "natExternalIp": MessageLookupByLibrary.simpleMessage("Внешний IP"),
    "natExternalPort": MessageLookupByLibrary.simpleMessage("Внешний порт"),
    "natFiltering": MessageLookupByLibrary.simpleMessage("Фильтрация"),
    "natLocalIp": MessageLookupByLibrary.simpleMessage("Локальный IP"),
    "natMapping": MessageLookupByLibrary.simpleMessage("Отображение"),
    "natMappingAddress": MessageLookupByLibrary.simpleMessage(
      "Зависит от адреса",
    ),
    "natMappingAddressPort": MessageLookupByLibrary.simpleMessage(
      "Зависит от адреса и порта",
    ),
    "natMappingDependent": MessageLookupByLibrary.simpleMessage(
      "Зависит от назначения",
    ),
    "natMappingIndependent": MessageLookupByLibrary.simpleMessage(
      "Не зависит от адреса",
    ),
    "natPhaseBinding": MessageLookupByLibrary.simpleMessage("Привязка"),
    "natPhaseFiltering": MessageLookupByLibrary.simpleMessage("Фильтрация"),
    "natPhaseMapping": MessageLookupByLibrary.simpleMessage("Отображение"),
    "natPortPreserve": MessageLookupByLibrary.simpleMessage("Сохранение порта"),
    "natPreserved": MessageLookupByLibrary.simpleMessage("Сохраняется"),
    "natProxyTip": MessageLookupByLibrary.simpleMessage(
      "Через прокси результат относится к NAT на стороне узла, а не вашей локальной сети.",
    ),
    "natRandomized": MessageLookupByLibrary.simpleMessage("Случайный"),
    "natReady": MessageLookupByLibrary.simpleMessage(
      "Нажмите кнопку ниже, чтобы начать",
    ),
    "natResult": MessageLookupByLibrary.simpleMessage("Результат"),
    "natRetest": MessageLookupByLibrary.simpleMessage("Проверить снова"),
    "natServer": MessageLookupByLibrary.simpleMessage("STUN-сервер"),
    "natServerCustom": MessageLookupByLibrary.simpleMessage("Свой сервер"),
    "natServerHint": MessageLookupByLibrary.simpleMessage(
      "хост:порт, например stun.example.com:3478",
    ),
    "natServerInvalid": MessageLookupByLibrary.simpleMessage(
      "Введите корректный хост:порт",
    ),
    "natStart": MessageLookupByLibrary.simpleMessage("Начать проверку"),
    "natTest": MessageLookupByLibrary.simpleMessage("Проверка NAT"),
    "natTestDesc": MessageLookupByLibrary.simpleMessage(
      "Определяет тип NAT — от него зависит, смогут ли игры и P2P соединяться напрямую",
    ),
    "natTestDescShort": MessageLookupByLibrary.simpleMessage(
      "Тип NAT и доступность по UDP",
    ),
    "natType": MessageLookupByLibrary.simpleMessage("Тип NAT"),
    "natTypeBlocked": MessageLookupByLibrary.simpleMessage("UDP заблокирован"),
    "natTypeCone": MessageLookupByLibrary.simpleMessage("Конусный NAT"),
    "natTypeFullCone": MessageLookupByLibrary.simpleMessage(
      "Полный конусный NAT",
    ),
    "natTypeOpen": MessageLookupByLibrary.simpleMessage("Прямое подключение"),
    "natTypePortRestricted": MessageLookupByLibrary.simpleMessage(
      "Конусный NAT с ограничением портов",
    ),
    "natTypeRestricted": MessageLookupByLibrary.simpleMessage(
      "Ограниченный конусный NAT",
    ),
    "natTypeSymmetric": MessageLookupByLibrary.simpleMessage(
      "Симметричный NAT",
    ),
    "natTypeUnknown": MessageLookupByLibrary.simpleMessage("Неизвестно"),
    "navBarHapticFeedback": MessageLookupByLibrary.simpleMessage(
      "Анимация и отклик",
    ),
    "navBarHapticFeedbackDesc": MessageLookupByLibrary.simpleMessage(
      "Анимация и тактильная отдача нижней панели навигации",
    ),
    "navConnections": MessageLookupByLibrary.simpleMessage("Сессии"),
    "navHome": MessageLookupByLibrary.simpleMessage("Главная"),
    "navPalace": MessageLookupByLibrary.simpleMessage("Темы"),
    "navTools": MessageLookupByLibrary.simpleMessage("Еще"),
    "network": MessageLookupByLibrary.simpleMessage("Сеть"),
    "networkDesc": MessageLookupByLibrary.simpleMessage("Настройки сети"),
    "networkDetection": MessageLookupByLibrary.simpleMessage("IP сети"),
    "networkErrorRetryLater": MessageLookupByLibrary.simpleMessage(
      "Ошибка сети, попробуйте позже",
    ),
    "networkFix": MessageLookupByLibrary.simpleMessage("Исправление сети"),
    "networkFixDesc": MessageLookupByLibrary.simpleMessage(
      "Исправляет значок сети в системе",
    ),
    "networkFixFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось применить настройку исправления сети. Разверните исходное сообщение ниже, чтобы просмотреть или скопировать его.",
    ),
    "networkInterface": MessageLookupByLibrary.simpleMessage(
      "Сетевой интерфейс",
    ),
    "networkMatch": MessageLookupByLibrary.simpleMessage("Сопоставление сети"),
    "networkMatchHint": MessageLookupByLibrary.simpleMessage(
      "Введите IP или CIDR, максимум 2, через запятую",
    ),
    "networkSpeed": MessageLookupByLibrary.simpleMessage("Скорость сети"),
    "networkSpeedNotification": MessageLookupByLibrary.simpleMessage(
      "Скорость в уведомлениях",
    ),
    "networkSpeedNotificationDesc": MessageLookupByLibrary.simpleMessage(
      "Показывать скорость и подписку в панели уведомлений",
    ),
    "networkType": MessageLookupByLibrary.simpleMessage("Тип сети"),
    "neutralScheme": MessageLookupByLibrary.simpleMessage("Нейтральный"),
    "newLogsCount": m77,
    "noAnimation": MessageLookupByLibrary.simpleMessage("По умолчанию"),
    "noBackupFileFound": MessageLookupByLibrary.simpleMessage(
      "Файл резервной копии не найден",
    ),
    "noData": MessageLookupByLibrary.simpleMessage("Нет данных"),
    "noHotKey": MessageLookupByLibrary.simpleMessage("Нет горячих клавиш"),
    "noIcon": MessageLookupByLibrary.simpleMessage("Без иконок"),
    "noImportableFiles": MessageLookupByLibrary.simpleMessage(
      "Файлов конфигурации для импорта не найдено. Поддерживаются непустые файлы .yaml, .yml, .json и .txt.",
    ),
    "noInfo": MessageLookupByLibrary.simpleMessage("Нет информации"),
    "noMatchedLogs": MessageLookupByLibrary.simpleMessage(
      "Нет подходящих логов",
    ),
    "noMoreInfoDesc": MessageLookupByLibrary.simpleMessage(
      "Нет дополнительной информации",
    ),
    "noNetwork": MessageLookupByLibrary.simpleMessage("Нет сети"),
    "noNetworkApp": MessageLookupByLibrary.simpleMessage("Приложения без сети"),
    "noNodePrefix": MessageLookupByLibrary.simpleMessage("Без префикса"),
    "noProxy": MessageLookupByLibrary.simpleMessage("Нет прокси"),
    "noProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Создайте или добавьте профиль",
    ),
    "noResolve": MessageLookupByLibrary.simpleMessage("Без разрешения IP"),
    "noSettingsAvailable": MessageLookupByLibrary.simpleMessage(
      "Нет доступных настроек",
    ),
    "noStatusAvailable": MessageLookupByLibrary.simpleMessage(
      "Статус недоступен",
    ),
    "noUsageData": MessageLookupByLibrary.simpleMessage("Нет статистики"),
    "node": MessageLookupByLibrary.simpleMessage("Узел"),
    "nodeAdd": MessageLookupByLibrary.simpleMessage("Добавить узел"),
    "nodeClipboardDesc": MessageLookupByLibrary.simpleMessage(
      "Поддерживаются ссылки, Base64 и фрагменты YAML",
    ),
    "nodeCopied": MessageLookupByLibrary.simpleMessage("Скопировано"),
    "nodeDefinition": MessageLookupByLibrary.simpleMessage(
      "Определение узла (YAML)",
    ),
    "nodeExclusion": MessageLookupByLibrary.simpleMessage("Исключение узлов"),
    "nodeExclusionDesc": MessageLookupByLibrary.simpleMessage(
      "Исключить все узлы, соответствующие шаблону",
    ),
    "nodeExclusionPlaceholder": MessageLookupByLibrary.simpleMessage(
      "HK|Гонконг|🇭🇰",
    ),
    "nodeExportAll": MessageLookupByLibrary.simpleMessage(
      "Экспорт всех в YAML",
    ),
    "nodeFileDesc": MessageLookupByLibrary.simpleMessage(
      "Прочитать узлы из файла",
    ),
    "nodeFrontProxy": MessageLookupByLibrary.simpleMessage("Передний прокси"),
    "nodeFrontProxyHint": MessageLookupByLibrary.simpleMessage(
      "Конечные узлы идут через этот прокси или группу; пусто — напрямую",
    ),
    "nodeImport": MessageLookupByLibrary.simpleMessage("Импорт узлов"),
    "nodeImportClipboard": MessageLookupByLibrary.simpleMessage(
      "Из буфера обмена",
    ),
    "nodeImportEmpty": MessageLookupByLibrary.simpleMessage(
      "Действительные узлы не найдены",
    ),
    "nodeImportFile": MessageLookupByLibrary.simpleMessage("Из файла"),
    "nodeImportImage": MessageLookupByLibrary.simpleMessage(
      "Из изображения QR",
    ),
    "nodeImportNothing": MessageLookupByLibrary.simpleMessage(
      "Не найдено узлов для импорта",
    ),
    "nodeImportPaste": MessageLookupByLibrary.simpleMessage("Вставить текст"),
    "nodeImportPasteHint": MessageLookupByLibrary.simpleMessage(
      "Одна ссылка на строку, Base64 или YAML",
    ),
    "nodeImportResultDesc": m78,
    "nodeImportResultTitle": MessageLookupByLibrary.simpleMessage(
      "Результат импорта",
    ),
    "nodeImportScan": MessageLookupByLibrary.simpleMessage(
      "Сканировать QR-код",
    ),
    "nodeImportSkipped": m79,
    "nodeInvalidDefinition": MessageLookupByLibrary.simpleMessage(
      "Неполный узел: нужны имя, тип, сервер и порт",
    ),
    "nodeLibrary": MessageLookupByLibrary.simpleMessage("Библиотека узлов"),
    "nodeLibraryEmpty": MessageLookupByLibrary.simpleMessage(
      "Пока нет узлов. Импортируйте первый через + вверху справа",
    ),
    "nodeLibraryMountDesc": MessageLookupByLibrary.simpleMessage(
      "Сохранённые одиночные узлы, передние прокси и обмен",
    ),
    "nodeManualDesc": MessageLookupByLibrary.simpleMessage(
      "Поддерживаются ссылки, Base64 и YAML",
    ),
    "nodeName": MessageLookupByLibrary.simpleMessage("Имя узла"),
    "nodePrefix": MessageLookupByLibrary.simpleMessage("Префикс узлов"),
    "nodePrefixValue": m80,
    "nodeQrcodeDesc": MessageLookupByLibrary.simpleMessage(
      "Сканировать QR-код узла",
    ),
    "nodeRole": MessageLookupByLibrary.simpleMessage("Назначение узла"),
    "nodeShareUri": MessageLookupByLibrary.simpleMessage(
      "Копировать ссылку узла",
    ),
    "nodeShareYaml": MessageLookupByLibrary.simpleMessage("Копировать YAML"),
    "nodeShareYamlOnly": MessageLookupByLibrary.simpleMessage(
      "У этого типа узла нет формы ссылки; ничего не скопировано. Используйте YAML",
    ),
    "nodeSwitchFailedRestored": MessageLookupByLibrary.simpleMessage(
      "Не удалось переключить узел; предыдущий узел восстановлен. Обновите подписку и попробуйте снова.",
    ),
    "nodeTestFailed": MessageLookupByLibrary.simpleMessage("Недоступен"),
    "nodesSort": MessageLookupByLibrary.simpleMessage("Сортировка узлов"),
    "none": MessageLookupByLibrary.simpleMessage("Нет"),
    "notRecommended": MessageLookupByLibrary.simpleMessage("Не рекомендуется"),
    "notSelectedTip": MessageLookupByLibrary.simpleMessage(
      "Невозможно выбрать эту группу прокси",
    ),
    "notUnlocked": MessageLookupByLibrary.simpleMessage("Заблокировано"),
    "notificationHighPriority": MessageLookupByLibrary.simpleMessage(
      "Высокий приоритет",
    ),
    "notificationHighPriorityDesc": MessageLookupByLibrary.simpleMessage(
      "Высокий приоритет уведомлений",
    ),
    "notificationHighPriorityTip": MessageLookupByLibrary.simpleMessage(
      "Уведомления с высоким приоритетом могут решить проблемы работы в фоне на некоторых кастомных прошивках. Если ваш VPN работает нормально, рекомендуется оставить выключенным. Включить?",
    ),
    "ntp": MessageLookupByLibrary.simpleMessage("Синхронизация времени NTP"),
    "ntpDesc": MessageLookupByLibrary.simpleMessage(
      "Использовать службу времени NTP",
    ),
    "ntpInterval": MessageLookupByLibrary.simpleMessage("Интервал обновления"),
    "ntpPort": MessageLookupByLibrary.simpleMessage("Порт NTP"),
    "ntpServer": MessageLookupByLibrary.simpleMessage("Сервер NTP"),
    "ntpStatus": MessageLookupByLibrary.simpleMessage("Статус NTP"),
    "ntpStatusDesc": MessageLookupByLibrary.simpleMessage(
      "Включить службу времени NTP",
    ),
    "nullNodeDesc": MessageLookupByLibrary.simpleMessage(
      "Узлов нет, сначала добавьте узел",
    ),
    "nullProfileDesc": MessageLookupByLibrary.simpleMessage(
      "Нет профиля, добавьте его",
    ),
    "nullTip": m81,
    "nullUdpConnections": MessageLookupByLibrary.simpleMessage(
      "Нет UDP-соединений",
    ),
    "numberRangeInvalid": m82,
    "numberTip": m83,
    "officialChannel": MessageLookupByLibrary.simpleMessage(
      "Официальный канал",
    ),
    "officialWebsite": MessageLookupByLibrary.simpleMessage("Официальный сайт"),
    "oneColumn": MessageLookupByLibrary.simpleMessage("1 колонка"),
    "onlinePanel": MessageLookupByLibrary.simpleMessage("Онлайн-панель"),
    "onlyIcon": MessageLookupByLibrary.simpleMessage("Только иконки"),
    "onlyOtherApps": MessageLookupByLibrary.simpleMessage("Только сторонние"),
    "onlyShow": m84,
    "onlyStatisticsProxy": MessageLookupByLibrary.simpleMessage(
      "Только прокси-трафик",
    ),
    "onlyStatisticsProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Считать только трафик через прокси",
    ),
    "openDashboard": MessageLookupByLibrary.simpleMessage("Открыть Zashboard"),
    "openRouterAdmin": MessageLookupByLibrary.simpleMessage("Открыть шлюз"),
    "openSettings": MessageLookupByLibrary.simpleMessage("Открыть настройки"),
    "operationFailedDetail": MessageLookupByLibrary.simpleMessage(
      "Операция не удалась, и причину не удалось определить. Разверните исходное сообщение ниже, чтобы просмотреть или скопировать его.",
    ),
    "operatorOrAsn": MessageLookupByLibrary.simpleMessage("Организация / ASN"),
    "options": MessageLookupByLibrary.simpleMessage("Опции"),
    "organizationDomain": MessageLookupByLibrary.simpleMessage(
      "Организация / Домен",
    ),
    "other": MessageLookupByLibrary.simpleMessage("Другое"),
    "otherSettings": MessageLookupByLibrary.simpleMessage(
      "Расширенные инструменты",
    ),
    "otherSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "Настройка расширенных функций",
    ),
    "outboundMode": MessageLookupByLibrary.simpleMessage("Маршрутизация"),
    "override": MessageLookupByLibrary.simpleMessage("Переопределение"),
    "overrideDesc": MessageLookupByLibrary.simpleMessage(
      "Переопределение конфигурации прокси",
    ),
    "overrideDestination": MessageLookupByLibrary.simpleMessage(
      "Переопределить назначение",
    ),
    "overrideDestinationDesc": MessageLookupByLibrary.simpleMessage(
      "Маршрут по распознанному домену",
    ),
    "overrideDns": MessageLookupByLibrary.simpleMessage("Переопределить DNS"),
    "overrideDnsDesc": MessageLookupByLibrary.simpleMessage(
      "Включить переопределение настроек DNS в конфигурации",
    ),
    "overrideExperimental": MessageLookupByLibrary.simpleMessage(
      "Переопределить экспериментальное",
    ),
    "overrideExperimentalDesc": MessageLookupByLibrary.simpleMessage(
      "Включить переопределение экспериментальных настроек в конфигурации",
    ),
    "overrideNtp": MessageLookupByLibrary.simpleMessage("Переопределить NTP"),
    "overrideNtpDesc": MessageLookupByLibrary.simpleMessage(
      "Включить переопределение настроек NTP в конфигурации",
    ),
    "overrideOriginRules": MessageLookupByLibrary.simpleMessage(
      "Переопределить исходные правила",
    ),
    "overrideSniffer": MessageLookupByLibrary.simpleMessage(
      "Переопределить сниффер",
    ),
    "overrideSnifferDesc": MessageLookupByLibrary.simpleMessage(
      "Включить переопределение настроек сниффера в конфигурации",
    ),
    "overrideTestUrl": MessageLookupByLibrary.simpleMessage(
      "Переопределить конфигурацию",
    ),
    "overrideTunnel": MessageLookupByLibrary.simpleMessage(
      "Переопределить туннель",
    ),
    "overrideTunnelDesc": MessageLookupByLibrary.simpleMessage(
      "Включить переопределение настроек туннеля в конфигурации",
    ),
    "packageListPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "Разрешение отклонено. Без доступа невозможно получить список приложений.",
    ),
    "packageListPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "Эта функция требует доступа к списку установленных приложений. Предоставить разрешение?",
    ),
    "palette": MessageLookupByLibrary.simpleMessage("Палитра"),
    "parsePureIp": MessageLookupByLibrary.simpleMessage("Сниффинг прямых IP"),
    "parsePureIpDesc": MessageLookupByLibrary.simpleMessage(
      "Определять цель даже по одному IP",
    ),
    "password": MessageLookupByLibrary.simpleMessage("Пароль"),
    "paste": MessageLookupByLibrary.simpleMessage("Вставить"),
    "pianoWave": MessageLookupByLibrary.simpleMessage("Фортепианная волна"),
    "pin": MessageLookupByLibrary.simpleMessage("Закрепить"),
    "pleaseBindWebDAV": MessageLookupByLibrary.simpleMessage(
      "Привяжите WebDAV",
    ),
    "pleaseCloseSystemProxyFirst": MessageLookupByLibrary.simpleMessage(
      "Сначала отключите системный прокси",
    ),
    "pleaseCloseTunFirst": MessageLookupByLibrary.simpleMessage(
      "Сначала отключите режим TUN",
    ),
    "pleaseEnterScriptName": MessageLookupByLibrary.simpleMessage(
      "Введите название скрипта",
    ),
    "pleaseInputAdminPassword": MessageLookupByLibrary.simpleMessage(
      "Введите пароль администратора",
    ),
    "pleaseUploadFile": MessageLookupByLibrary.simpleMessage("Загрузите файл"),
    "pleaseUploadValidQrcode": MessageLookupByLibrary.simpleMessage(
      "Загрузите корректный QR-код",
    ),
    "port": MessageLookupByLibrary.simpleMessage("Порт"),
    "portConflictTip": MessageLookupByLibrary.simpleMessage(
      "Введите разные порты",
    ),
    "portTip": m85,
    "pouringHourGlass": MessageLookupByLibrary.simpleMessage("Сыплющиеся часы"),
    "pouringHourGlassRefined": MessageLookupByLibrary.simpleMessage(
      "Точные песочные часы",
    ),
    "powerSwitch": MessageLookupByLibrary.simpleMessage("Запуск"),
    "preferH3Desc": MessageLookupByLibrary.simpleMessage(
      "Приоритет HTTP/3 для DoH",
    ),
    "pressKeyboard": MessageLookupByLibrary.simpleMessage("Нажмите клавиши"),
    "preview": MessageLookupByLibrary.simpleMessage("Предпросмотр"),
    "privacyCopyMasked": MessageLookupByLibrary.simpleMessage(
      "Режим приватности включён — скопировано скрытое значение, а не исходное.",
    ),
    "privacyMode": MessageLookupByLibrary.simpleMessage("Режим приватности"),
    "privacyModeAlreadyOn": MessageLookupByLibrary.simpleMessage(
      "Режим приватности уже включён — нажмите баннер сверху, чтобы выключить.",
    ),
    "privacyModeDesc": MessageLookupByLibrary.simpleMessage(
      "Скрывает чувствительные данные для скриншотов",
    ),
    "privacyModeOnBanner": MessageLookupByLibrary.simpleMessage(
      "Режим приватности включён — имена и адреса скрыты. Нажмите, чтобы выключить.",
    ),
    "privacyModeTitleHint": MessageLookupByLibrary.simpleMessage(
      "Долгое нажатие или правый клик — вход в режим приватности",
    ),
    "privacyPermInstallBody": MessageLookupByLibrary.simpleMessage(
      "Это приложение заявляет разрешение Android REQUEST_INSTALL_PACKAGES только для того, чтобы при выбранном вами обновлении внутри приложения передать загруженный и проверенный пакет обновления системному установщику. Оно никогда ничего не устанавливает молча: Android показывает собственное подтверждение, и вы можете отказаться. Никакой другой пакет через это разрешение не устанавливается.",
    ),
    "privacyPermInstallTitle": MessageLookupByLibrary.simpleMessage(
      "Установка обновлений (Android)",
    ),
    "privacyPermLocalNetworkBody": MessageLookupByLibrary.simpleMessage(
      "Это приложение заявляет разрешение Android ACCESS_LOCAL_NETWORK, чтобы ядро могло достигать устройств в вашей собственной локальной сети — например домашнего роутера, NAS, принтера или другого устройства в вашем tailnet, — когда ваши правила направляют такой трафик напрямую или через встроенный вход Tailscale. Оно не используется для сканирования или инвентаризации сети, а сведения о ваших локальных устройствах не отправляются и не записываются в резервные копии или журналы.",
    ),
    "privacyPermLocalNetworkTitle": MessageLookupByLibrary.simpleMessage(
      "Доступ к локальной сети (Android)",
    ),
    "privacyPermissionsTitle": MessageLookupByLibrary.simpleMessage(
      "Разрешения",
    ),
    "privateIp": MessageLookupByLibrary.simpleMessage(
      "Частный / локальный IP-адрес",
    ),
    "process": MessageLookupByLibrary.simpleMessage("Процесс"),
    "processPath": MessageLookupByLibrary.simpleMessage("Путь процесса"),
    "processPriorityFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось задать приоритет процесса. Разверните исходное сообщение ниже, чтобы просмотреть или скопировать его.",
    ),
    "profile": MessageLookupByLibrary.simpleMessage("Профиль"),
    "profileAndRules": MessageLookupByLibrary.simpleMessage(
      "Профиль и правила",
    ),
    "profileAutoUpdateFailed": m86,
    "profileAutoUpdateFailedMore": m87,
    "profileAutoUpdateIntervalInvalidValidationDesc":
        MessageLookupByLibrary.simpleMessage(
          "Введите корректный формат интервала",
        ),
    "profileAutoUpdateIntervalNullValidationDesc":
        MessageLookupByLibrary.simpleMessage("Введите интервал автообновления"),
    "profileCurrent": MessageLookupByLibrary.simpleMessage("Текущий"),
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "Конфигурация изменена. Отключить автообновление?",
    ),
    "profileImportFailed": m88,
    "profileManage": MessageLookupByLibrary.simpleMessage(
      "Управление профилями",
    ),
    "profileNameNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Введите имя профиля",
    ),
    "profileParseErrorDesc": MessageLookupByLibrary.simpleMessage(
      "Не удалось разобрать профиль. Его содержимое может быть повреждено или иметь неподдерживаемый формат; импортируйте его заново или запросите новый у провайдера.",
    ),
    "profileSwitchFailedReason": m89,
    "profileSwitchFailedRollbackReason": m90,
    "profileSwitchMode": MessageLookupByLibrary.simpleMessage(
      "Переключение конфигурации",
    ),
    "profileSyncSummary": m91,
    "profileSyncSummaryWithFailures": m92,
    "profileUpdateFailed": m93,
    "profileUrlInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Введите полный URL, начинающийся с http:// или https://.",
    ),
    "profileUrlNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Введите URL профиля",
    ),
    "profiles": MessageLookupByLibrary.simpleMessage("Профили"),
    "profilesSort": MessageLookupByLibrary.simpleMessage("Сортировка профилей"),
    "progress": MessageLookupByLibrary.simpleMessage("Процесс"),
    "project": MessageLookupByLibrary.simpleMessage("Проект"),
    "projectLinks": MessageLookupByLibrary.simpleMessage("Ссылки проекта"),
    "providerSideLoadEmpty": MessageLookupByLibrary.simpleMessage(
      "Выбранный файл пуст; ничего не загружено",
    ),
    "providerSideLoadSeeded": m94,
    "providerSideLoaded": m95,
    "providerUpdated": m96,
    "providerVerifiedLatest": m97,
    "providers": MessageLookupByLibrary.simpleMessage("Провайдеры"),
    "providersCount": m98,
    "providersNoneToUpdate": MessageLookupByLibrary.simpleMessage(
      "Нет провайдеров для обновления",
    ),
    "providersNoneToUpdateProxy": MessageLookupByLibrary.simpleMessage(
      "Нет наборов прокси для обновления",
    ),
    "providersNoneToUpdateRule": MessageLookupByLibrary.simpleMessage(
      "Нет наборов правил для обновления",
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
    "provinceAndCity": MessageLookupByLibrary.simpleMessage(
      "Провинция / Город",
    ),
    "proxies": MessageLookupByLibrary.simpleMessage("Прокси"),
    "proxiesCount": MessageLookupByLibrary.simpleMessage("Прокси"),
    "proxiesGuideTitle": MessageLookupByLibrary.simpleMessage(
      "Руководство по прокси",
    ),
    "proxiesSetting": MessageLookupByLibrary.simpleMessage("Настройки прокси"),
    "proxy": MessageLookupByLibrary.simpleMessage("Прокси"),
    "proxyChains": MessageLookupByLibrary.simpleMessage("Цепочка прокси"),
    "proxyGroup": MessageLookupByLibrary.simpleMessage("Группа прокси"),
    "proxyGroupsCount": MessageLookupByLibrary.simpleMessage("Группы"),
    "proxyNameserver": MessageLookupByLibrary.simpleMessage("DNS для прокси"),
    "proxyNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Разрешение доменов прокси",
    ),
    "proxyPort": MessageLookupByLibrary.simpleMessage("Порт прокси"),
    "proxyPortDesc": MessageLookupByLibrary.simpleMessage(
      "Установить порт прослушивания Clash",
    ),
    "proxyProviderNodes": MessageLookupByLibrary.simpleMessage(
      "Узлы провайдеров",
    ),
    "proxyProviders": MessageLookupByLibrary.simpleMessage("Провайдеры прокси"),
    "proxyProvidersCount": MessageLookupByLibrary.simpleMessage(
      "Наборы прокси",
    ),
    "proxyTraffic": MessageLookupByLibrary.simpleMessage("Трафик прокси"),
    "pulse": MessageLookupByLibrary.simpleMessage("Пульсация"),
    "pulsingGrid": MessageLookupByLibrary.simpleMessage("Пульсирующая сетка"),
    "pumpingHeart": MessageLookupByLibrary.simpleMessage("Бьющееся сердце"),
    "pureBlackMode": MessageLookupByLibrary.simpleMessage("Чистый чёрный"),
    "pureBlackModeDesc": MessageLookupByLibrary.simpleMessage(
      "Чисто чёрный фон страницы в тёмном режиме",
    ),
    "qrcode": MessageLookupByLibrary.simpleMessage("QR-код"),
    "qrcodeDesc": MessageLookupByLibrary.simpleMessage(
      "Сканировать QR для импорта профиля",
    ),
    "quicGoDisableEcn": MessageLookupByLibrary.simpleMessage(
      "Отключить ECN QUIC",
    ),
    "quicGoDisableEcnDesc": MessageLookupByLibrary.simpleMessage(
      "QUIC без меток перегрузки",
    ),
    "quicGoDisableGso": MessageLookupByLibrary.simpleMessage(
      "Отключить GSO QUIC",
    ),
    "quicGoDisableGsoDesc": MessageLookupByLibrary.simpleMessage(
      "QUIC без сегментационной разгрузки",
    ),
    "quicPortSniffer": MessageLookupByLibrary.simpleMessage(
      "QUIC порты сниффера",
    ),
    "quickResponse": MessageLookupByLibrary.simpleMessage("Быстрый отклик"),
    "quickResponseDesc": MessageLookupByLibrary.simpleMessage(
      "Активно отключать соединения при смене сети или узла",
    ),
    "rainbowScheme": MessageLookupByLibrary.simpleMessage("Радуга"),
    "realTimeSpeed": MessageLookupByLibrary.simpleMessage("Текущая скорость"),
    "reclaimableMemory": MessageLookupByLibrary.simpleMessage("К возврату"),
    "recordDelayHistory": MessageLookupByLibrary.simpleMessage(
      "Записывать историю задержек",
    ),
    "recordDelayHistoryDesc": MessageLookupByLibrary.simpleMessage(
      "Хранить результаты тестов за 7 дней только на этом устройстве",
    ),
    "recovery": MessageLookupByLibrary.simpleMessage("Восстановить"),
    "recoveryAll": MessageLookupByLibrary.simpleMessage("Все данные"),
    "recoveryDecryptedTip": MessageLookupByLibrary.simpleMessage(
      "Расшифровано и восстановлено с текущим паролем",
    ),
    "recoveryProfiles": MessageLookupByLibrary.simpleMessage("Только профили"),
    "recoveryStrategy": MessageLookupByLibrary.simpleMessage(
      "Режим восстановления",
    ),
    "recoveryStrategyCompatibleDesc": MessageLookupByLibrary.simpleMessage(
      "Слить резервную копию с текущими данными, сохранив то, что можно сохранить.",
    ),
    "recoveryStrategyDesc_compatible": MessageLookupByLibrary.simpleMessage(
      "Сохранить локальные и объединить по ID",
    ),
    "recoveryStrategyDesc_override": MessageLookupByLibrary.simpleMessage(
      "Удалить локальные и заменить копией",
    ),
    "recoveryStrategyOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "Полностью заменить текущие данные резервной копией.",
    ),
    "recoveryStrategy_compatible": MessageLookupByLibrary.simpleMessage(
      "Совместимость",
    ),
    "recoveryStrategy_override": MessageLookupByLibrary.simpleMessage(
      "Перезаписать",
    ),
    "recoverySuccess": MessageLookupByLibrary.simpleMessage(
      "Восстановление успешно",
    ),
    "redirPort": MessageLookupByLibrary.simpleMessage("Порт перенаправления"),
    "redo": MessageLookupByLibrary.simpleMessage("Повторить"),
    "refreshAppList": MessageLookupByLibrary.simpleMessage(
      "Обновить список приложений",
    ),
    "refreshAppListConfirm": MessageLookupByLibrary.simpleMessage(
      "Обновить список приложений?",
    ),
    "regExp": MessageLookupByLibrary.simpleMessage("Регулярное выражение"),
    "regenerate": MessageLookupByLibrary.simpleMessage("Пересоздать"),
    "regexInvalid": MessageLookupByLibrary.simpleMessage(
      "Неверный формат регулярного выражения",
    ),
    "regionGroups": MessageLookupByLibrary.simpleMessage("Региональные группы"),
    "regionGroupsTip": MessageLookupByLibrary.simpleMessage(
      "Регионы без подходящих узлов не создаются; узлы без региона попадают в 其他节点 (прочие узлы)",
    ),
    "regionName": MessageLookupByLibrary.simpleMessage("Название региона"),
    "regionRegex": MessageLookupByLibrary.simpleMessage("Регулярное выражение"),
    "registerWarp": MessageLookupByLibrary.simpleMessage(
      "Зарегистрировать Cloudflare WARP",
    ),
    "registerWarpDesc": MessageLookupByLibrary.simpleMessage(
      "Создать выходной узел WireGuard",
    ),
    "registerWarpFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось зарегистрировать WARP",
    ),
    "registerWarpTip": m108,
    "regularNode": MessageLookupByLibrary.simpleMessage("Обычный узел"),
    "regularNodeDesc": MessageLookupByLibrary.simpleMessage(
      "Подключается напрямую и добавляется в выбранные группы прокси",
    ),
    "reject": MessageLookupByLibrary.simpleMessage("Блокировать"),
    "relatedSettings": MessageLookupByLibrary.simpleMessage(
      "Связанные настройки",
    ),
    "remainingTraffic": MessageLookupByLibrary.simpleMessage("Осталось"),
    "remote": MessageLookupByLibrary.simpleMessage("Удалённый сервер"),
    "remoteBackupDesc": MessageLookupByLibrary.simpleMessage(
      "Резервное копирование на WebDAV",
    ),
    "remoteDestination": MessageLookupByLibrary.simpleMessage(
      "Удалённое назначение",
    ),
    "remoteRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "Восстановление с WebDAV",
    ),
    "remove": MessageLookupByLibrary.simpleMessage("Удалить"),
    "rename": MessageLookupByLibrary.simpleMessage("Переименовать"),
    "replace": MessageLookupByLibrary.simpleMessage("Заменить"),
    "replaceAll": MessageLookupByLibrary.simpleMessage("Заменить все"),
    "request": MessageLookupByLibrary.simpleMessage("Запрос"),
    "reset": MessageLookupByLibrary.simpleMessage("Сброс"),
    "resetIconCache": MessageLookupByLibrary.simpleMessage(
      "Сбросить кэш значков",
    ),
    "resetIconCacheDesc": MessageLookupByLibrary.simpleMessage(
      "Сбросить локальный кэш значков? Это безопасно: приложение автоматически загрузит их заново по удалённым ссылкам.",
    ),
    "resetTip": MessageLookupByLibrary.simpleMessage("Сбросить настройки?"),
    "resizeTile": MessageLookupByLibrary.simpleMessage(
      "Изменить размер плитки",
    ),
    "resourceBundled": MessageLookupByLibrary.simpleMessage("Встроено"),
    "resourceChannel": MessageLookupByLibrary.simpleMessage("Канал"),
    "resources": MessageLookupByLibrary.simpleMessage("Внешние ресурсы"),
    "resourcesDesc": MessageLookupByLibrary.simpleMessage(
      "Просмотр внешних ресурсов и наборов правил",
    ),
    "respectRules": MessageLookupByLibrary.simpleMessage("Следовать правилам"),
    "respectRulesDesc": MessageLookupByLibrary.simpleMessage(
      "DNS тоже следует правилам маршрутизации",
    ),
    "restart": MessageLookupByLibrary.simpleMessage("Перезапуск"),
    "restartApp": MessageLookupByLibrary.simpleMessage("Перезапустить"),
    "restartCoreDesc": MessageLookupByLibrary.simpleMessage(
      "Перезапустить ядро вручную?",
    ),
    "restartCoreFailedSolution": MessageLookupByLibrary.simpleMessage(
      "Что делать: подождите несколько секунд и повторите; если снова не получится, полностью закройте приложение и откройте его заново; если и это не поможет, пришлите нам снимок этого сообщения.",
    ),
    "restartCoreTitle": MessageLookupByLibrary.simpleMessage("Перезапуск ядра"),
    "restartTip": MessageLookupByLibrary.simpleMessage(
      "Изменения вступят в силу после перезапуска TUN",
    ),
    "restore": MessageLookupByLibrary.simpleMessage("Восстановить"),
    "restoreBundled": MessageLookupByLibrary.simpleMessage(
      "Вернуть встроенную версию",
    ),
    "restoreDefaults": MessageLookupByLibrary.simpleMessage(
      "Восстановить по умолчанию",
    ),
    "restoreInProgress": MessageLookupByLibrary.simpleMessage(
      "Восстановление уже выполняется. Дождитесь его завершения.",
    ),
    "restoreStageApplying": MessageLookupByLibrary.simpleMessage(
      "Применение резервной копии, не закрывайте приложение…",
    ),
    "restoreStageDecrypting": MessageLookupByLibrary.simpleMessage(
      "Расшифровка и чтение резервной копии…",
    ),
    "restoreStageDownloading": m109,
    "restoreStageListing": MessageLookupByLibrary.simpleMessage(
      "Получение списка резервных копий с сервера…",
    ),
    "retry": MessageLookupByLibrary.simpleMessage("Повторить"),
    "rightClickBehavior": MessageLookupByLibrary.simpleMessage("Действие ПКМ"),
    "ring": MessageLookupByLibrary.simpleMessage("Кольцо"),
    "ripple": MessageLookupByLibrary.simpleMessage("Рябь"),
    "rootDaemonWatch": MessageLookupByLibrary.simpleMessage("Сторож правил"),
    "rootDaemonWatchDesc": MessageLookupByLibrary.simpleMessage(
      "Пока работает root-режим, заново применяет его правила при изменении адресов или интерфейсов раздачи и убирает остатки после сбоя.",
    ),
    "rootEbpfHelp": MessageLookupByLibrary.simpleMessage(
      "Это ядро не предоставляет eBPF, поэтому BPF2SOCKS работать не может. Выберите другой root-режим или используйте ядро с включённым eBPF.",
    ),
    "rootGuide": MessageLookupByLibrary.simpleMessage("Руководство по работе"),
    "rootGuideNotes": MessageLookupByLibrary.simpleMessage("Примечания"),
    "rootGuidePrereq": MessageLookupByLibrary.simpleMessage(
      "Предварительные условия",
    ),
    "rootGuideScenes": MessageLookupByLibrary.simpleMessage(
      "Когда использовать",
    ),
    "rootGuideSteps": MessageLookupByLibrary.simpleMessage(
      "Как включить и переключать",
    ),
    "rootGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "Устранение неполадок",
    ),
    "rootNoRootHelp": MessageLookupByLibrary.simpleMessage(
      "Нет root-доступа: выдайте этому приложению права суперпользователя в вашем root-менеджере (Magisk, KernelSU или APatch) и попробуйте ещё раз.",
    ),
    "rootStatusEbpfNo": MessageLookupByLibrary.simpleMessage(
      "eBPF: не поддерживается",
    ),
    "rootStatusEbpfOk": MessageLookupByLibrary.simpleMessage(
      "eBPF: поддерживается",
    ),
    "rootStatusNoRoot": MessageLookupByLibrary.simpleMessage(
      "Root-доступ: недоступен",
    ),
    "rootStatusRooted": MessageLookupByLibrary.simpleMessage(
      "Root-доступ: выдан",
    ),
    "rotatingCircle": MessageLookupByLibrary.simpleMessage("Вращающийся круг"),
    "rotatingPlain": MessageLookupByLibrary.simpleMessage(
      "Вращающаяся плоскость",
    ),
    "routeAddCount": m110,
    "routeCategoryAi": MessageLookupByLibrary.simpleMessage("ИИ"),
    "routeCategoryDeveloper": MessageLookupByLibrary.simpleMessage(
      "Разработка",
    ),
    "routeCategoryFinance": MessageLookupByLibrary.simpleMessage("Финансы"),
    "routeCategoryGaming": MessageLookupByLibrary.simpleMessage("Игры"),
    "routeCategorySocial": MessageLookupByLibrary.simpleMessage("Соцсети"),
    "routeCategoryStreaming": MessageLookupByLibrary.simpleMessage("Стриминг"),
    "routeCategoryTech": MessageLookupByLibrary.simpleMessage("Технологии"),
    "routeNameInvalid": MessageLookupByLibrary.simpleMessage(
      "Имя не может содержать запятые и переносы строк",
    ),
    "routeRemoveCount": m111,
    "routeTarget": MessageLookupByLibrary.simpleMessage("Выход по умолчанию"),
    "routeTrace": MessageLookupByLibrary.simpleMessage("Трассировка маршрута"),
    "routeTraceChain": MessageLookupByLibrary.simpleMessage("Цепочка прокси"),
    "routeTraceCheckedRules": MessageLookupByLibrary.simpleMessage(
      "Проверенные правила",
    ),
    "routeTraceDesc": MessageLookupByLibrary.simpleMessage(
      "Прослеживает домен внутри приложения: как разрешается, в какое правило попадает и идёт ли через прокси или напрямую",
    ),
    "routeTraceDescShort": MessageLookupByLibrary.simpleMessage(
      "Проследить разрешение и маршрут домена",
    ),
    "routeTraceDns": MessageLookupByLibrary.simpleMessage("Разрешение DNS"),
    "routeTraceDnsBy": m112,
    "routeTraceDnsIp": MessageLookupByLibrary.simpleMessage(
      "Цель — IP, разрешение не требуется",
    ),
    "routeTraceDnsSkipped": MessageLookupByLibrary.simpleMessage(
      "При сопоставлении разрешение IP не понадобилось",
    ),
    "routeTraceFinal": MessageLookupByLibrary.simpleMessage("Итоговый выход"),
    "routeTraceHint": MessageLookupByLibrary.simpleMessage("Домен, IP или URL"),
    "routeTraceHostsHit": m113,
    "routeTraceInput": MessageLookupByLibrary.simpleMessage("Цель"),
    "routeTraceModeDirect": MessageLookupByLibrary.simpleMessage(
      "Прямой режим: весь трафик напрямую",
    ),
    "routeTraceModeGlobal": MessageLookupByLibrary.simpleMessage(
      "Глобальный режим: весь трафик через GLOBAL",
    ),
    "routeTraceNoMatch": MessageLookupByLibrary.simpleMessage(
      "Нет совпадений, используется DIRECT",
    ),
    "routeTraceRules": MessageLookupByLibrary.simpleMessage(
      "Сопоставление правил",
    ),
    "routeTraceRulesSummary": m114,
    "routeTraceRulesTotal": m115,
    "routeTraceSkipMissing": MessageLookupByLibrary.simpleMessage(
      "Пропущено: цель не найдена",
    ),
    "routeTraceSkipPass": MessageLookupByLibrary.simpleMessage(
      "Пропущено (PASS)",
    ),
    "routeTraceSkipUdp": MessageLookupByLibrary.simpleMessage(
      "Пропущено: нет UDP",
    ),
    "routeTraceStopped": MessageLookupByLibrary.simpleMessage(
      "Прокси не запущен, трассировка недоступна",
    ),
    "routeTraceTrigger": MessageLookupByLibrary.simpleMessage(
      "Запущено разрешение",
    ),
    "routeTraceTruncated": MessageLookupByLibrary.simpleMessage(
      "Показаны только первые 3000",
    ),
    "routeTraceUdpUnsupported": MessageLookupByLibrary.simpleMessage(
      "Этот выход не поддерживает UDP",
    ),
    "routeTraceViewRules": MessageLookupByLibrary.simpleMessage(
      "Показать проверенные правила",
    ),
    "rule": MessageLookupByLibrary.simpleMessage("По правилам"),
    "ruleAdded": MessageLookupByLibrary.simpleMessage(
      "Правило добавлено и применено",
    ),
    "ruleAlreadyExists": MessageLookupByLibrary.simpleMessage(
      "Такое правило уже есть",
    ),
    "ruleCount": m116,
    "ruleCountIncluded": m117,
    "ruleDescAnd": MessageLookupByLibrary.simpleMessage(
      "Все подусловия должны совпасть: ((A),(B)).",
    ),
    "ruleDescDomain": MessageLookupByLibrary.simpleMessage(
      "Совпадение только с этим полным доменом.",
    ),
    "ruleDescDomainKeyword": MessageLookupByLibrary.simpleMessage(
      "Совпадение с доменами, содержащими этот текст.",
    ),
    "ruleDescDomainRegex": MessageLookupByLibrary.simpleMessage(
      "Совпадение с доменами по регулярному выражению.",
    ),
    "ruleDescDomainSuffix": MessageLookupByLibrary.simpleMessage(
      "Совпадение с доменом и всеми его поддоменами.",
    ),
    "ruleDescDscp": MessageLookupByLibrary.simpleMessage(
      "Совпадение со значением DSCP.",
    ),
    "ruleDescDstPort": MessageLookupByLibrary.simpleMessage(
      "Совпадение с портом назначения.",
    ),
    "ruleDescGeoip": MessageLookupByLibrary.simpleMessage(
      "Совпадение с кодом страны/региона IP назначения.",
    ),
    "ruleDescGeosite": MessageLookupByLibrary.simpleMessage(
      "Совпадение с категорией GeoSite, например cn или google.",
    ),
    "ruleDescInName": MessageLookupByLibrary.simpleMessage(
      "Совпадение с именем входа.",
    ),
    "ruleDescInPort": MessageLookupByLibrary.simpleMessage(
      "Совпадение с входящим (слушающим) портом.",
    ),
    "ruleDescInType": MessageLookupByLibrary.simpleMessage(
      "Совпадение с типом входа, например SOCKS или TUN.",
    ),
    "ruleDescInUser": MessageLookupByLibrary.simpleMessage(
      "Совпадение с именем входящего пользователя.",
    ),
    "ruleDescIpAsn": MessageLookupByLibrary.simpleMessage(
      "Совпадение с номером ASN IP назначения.",
    ),
    "ruleDescIpCidr": MessageLookupByLibrary.simpleMessage(
      "Совпадение с диапазоном IPv4, например 203.0.113.0/24.",
    ),
    "ruleDescIpCidr6": MessageLookupByLibrary.simpleMessage(
      "Совпадение с диапазоном IPv6, например 2001:db8::/32.",
    ),
    "ruleDescIpSuffix": MessageLookupByLibrary.simpleMessage(
      "Совпадение с IP, оканчивающимися на этот суффикс.",
    ),
    "ruleDescMatch": MessageLookupByLibrary.simpleMessage(
      "Совпадение со всем остальным (последний запасной вариант).",
    ),
    "ruleDescNetwork": MessageLookupByLibrary.simpleMessage(
      "Совпадение с типом сети: tcp или udp.",
    ),
    "ruleDescNot": MessageLookupByLibrary.simpleMessage(
      "Подусловие не должно совпадать: ((A)).",
    ),
    "ruleDescOr": MessageLookupByLibrary.simpleMessage(
      "Любое подусловие совпадает: ((A),(B)).",
    ),
    "ruleDescProcessName": MessageLookupByLibrary.simpleMessage(
      "Совпадение с именем процесса (приложения).",
    ),
    "ruleDescProcessNameRegex": MessageLookupByLibrary.simpleMessage(
      "Совпадение с именем процесса по регулярному выражению.",
    ),
    "ruleDescProcessPath": MessageLookupByLibrary.simpleMessage(
      "Совпадение с полным путём процесса.",
    ),
    "ruleDescProcessPathRegex": MessageLookupByLibrary.simpleMessage(
      "Совпадение с путём процесса по регулярному выражению.",
    ),
    "ruleDescRuleSet": MessageLookupByLibrary.simpleMessage(
      "Совпадение с поставщиком правил (набором правил).",
    ),
    "ruleDescSrcGeoip": MessageLookupByLibrary.simpleMessage(
      "Совпадение с кодом страны/региона исходного IP.",
    ),
    "ruleDescSrcIpAsn": MessageLookupByLibrary.simpleMessage(
      "Совпадение с номером ASN исходного IP.",
    ),
    "ruleDescSrcIpCidr": MessageLookupByLibrary.simpleMessage(
      "Совпадение с диапазоном исходных IP.",
    ),
    "ruleDescSrcIpSuffix": MessageLookupByLibrary.simpleMessage(
      "Совпадение с исходными IP с этим суффиксом.",
    ),
    "ruleDescSrcPort": MessageLookupByLibrary.simpleMessage(
      "Совпадение с исходным портом.",
    ),
    "ruleDescSubRule": MessageLookupByLibrary.simpleMessage(
      "Передаёт совпавший трафик набору подправил.",
    ),
    "ruleDescUid": MessageLookupByLibrary.simpleMessage(
      "Совпадение с ID пользователя приложения (UID).",
    ),
    "ruleDirectConfirmAction": MessageLookupByLibrary.simpleMessage(
      "Всё равно напрямую",
    ),
    "ruleDirectConsequence": MessageLookupByLibrary.simpleMessage(
      "Напрямую: соединение без прокси. Эта цель определена как внутренняя, частная или tailnet, поэтому прямое соединение соответствует правилам маршрутизации.",
    ),
    "ruleDirectForeignWarning": MessageLookupByLibrary.simpleMessage(
      "Предупреждение: эта цель не определена как внутренняя. Прямое соединение обходит прокси — ваш настоящий сетевой адрес будет виден цели, а это правило отменит требование, что трафик вне Китая идёт через прокси. Всё равно напрямую?",
    ),
    "ruleDirectWarningTitle": MessageLookupByLibrary.simpleMessage(
      "Обойти прокси?",
    ),
    "ruleGroupConsequence": MessageLookupByLibrary.simpleMessage(
      "Группа политик: трафик этой цели передаётся выбранной группе и следует её текущему выбору.",
    ),
    "ruleHits": MessageLookupByLibrary.simpleMessage("Срабатывания правил"),
    "ruleName": MessageLookupByLibrary.simpleMessage("Имя правила"),
    "rulePreviewBody": m118,
    "rulePreviewTitle": MessageLookupByLibrary.simpleMessage(
      "Предпросмотр правила",
    ),
    "ruleProviderEntries": MessageLookupByLibrary.simpleMessage(
      "Записи правил",
    ),
    "ruleProviders": MessageLookupByLibrary.simpleMessage("Провайдеры правил"),
    "ruleProvidersCount": MessageLookupByLibrary.simpleMessage("Наборы правил"),
    "ruleRejectConsequence": MessageLookupByLibrary.simpleMessage(
      "Отклонить: блокирует эту цель. Соединения с ней сразу разрываются, приложения не смогут до неё достучаться.",
    ),
    "ruleSendTo": MessageLookupByLibrary.simpleMessage("Направить в"),
    "ruleSetFileMismatch": MessageLookupByLibrary.simpleMessage(
      "Файл, полученный для этого набора правил, не соответствует типу, объявленному в профиле. Чаще всего виноват файл, созданный подпиской или сервисом конвертации. Что делать: сообщите источнику или смените источник и повторите синхронизацию.",
    ),
    "ruleSetMissing": m119,
    "ruleSets": MessageLookupByLibrary.simpleMessage("Наборы правил"),
    "ruleSort": MessageLookupByLibrary.simpleMessage("Порядок правил"),
    "ruleTarget": MessageLookupByLibrary.simpleMessage("Цель правила"),
    "ruleTargetDirect": MessageLookupByLibrary.simpleMessage("Напрямую"),
    "ruleTargetReject": MessageLookupByLibrary.simpleMessage("Отклонить"),
    "ruleTypeAnd": MessageLookupByLibrary.simpleMessage("AND"),
    "ruleTypeDomain": MessageLookupByLibrary.simpleMessage("Домен"),
    "ruleTypeDomainKeyword": MessageLookupByLibrary.simpleMessage(
      "Ключевое слово",
    ),
    "ruleTypeDomainRegex": MessageLookupByLibrary.simpleMessage("Regex"),
    "ruleTypeDomainSuffix": MessageLookupByLibrary.simpleMessage("Суффикс"),
    "ruleTypeDscp": MessageLookupByLibrary.simpleMessage("DSCP"),
    "ruleTypeDstPort": MessageLookupByLibrary.simpleMessage("Порт назначения"),
    "ruleTypeGeoip": MessageLookupByLibrary.simpleMessage("GeoIP"),
    "ruleTypeGeosite": MessageLookupByLibrary.simpleMessage("GeoSite"),
    "ruleTypeInName": MessageLookupByLibrary.simpleMessage("Вход. имя"),
    "ruleTypeInPort": MessageLookupByLibrary.simpleMessage("Вход. порт"),
    "ruleTypeInType": MessageLookupByLibrary.simpleMessage("Вход. тип"),
    "ruleTypeInUser": MessageLookupByLibrary.simpleMessage(
      "Вход. пользователь",
    ),
    "ruleTypeIpAsn": MessageLookupByLibrary.simpleMessage("IP ASN"),
    "ruleTypeIpCidr": MessageLookupByLibrary.simpleMessage("Диапазон IP"),
    "ruleTypeIpCidr6": MessageLookupByLibrary.simpleMessage("Диапазон IPv6"),
    "ruleTypeIpSuffix": MessageLookupByLibrary.simpleMessage("Суффикс IP"),
    "ruleTypeMatch": MessageLookupByLibrary.simpleMessage("Остальное (MATCH)"),
    "ruleTypeNetwork": MessageLookupByLibrary.simpleMessage("Сеть"),
    "ruleTypeNot": MessageLookupByLibrary.simpleMessage("NOT"),
    "ruleTypeOr": MessageLookupByLibrary.simpleMessage("OR"),
    "ruleTypeProcessName": MessageLookupByLibrary.simpleMessage("Имя процесса"),
    "ruleTypeProcessNameRegex": MessageLookupByLibrary.simpleMessage(
      "Regex имени",
    ),
    "ruleTypeProcessPath": MessageLookupByLibrary.simpleMessage(
      "Путь процесса",
    ),
    "ruleTypeProcessPathRegex": MessageLookupByLibrary.simpleMessage(
      "Regex пути",
    ),
    "ruleTypeRuleSet": MessageLookupByLibrary.simpleMessage("Набор правил"),
    "ruleTypeSrcGeoip": MessageLookupByLibrary.simpleMessage("GeoIP источника"),
    "ruleTypeSrcIpAsn": MessageLookupByLibrary.simpleMessage(
      "IP ASN источника",
    ),
    "ruleTypeSrcIpCidr": MessageLookupByLibrary.simpleMessage(
      "Src диапазон IP",
    ),
    "ruleTypeSrcIpSuffix": MessageLookupByLibrary.simpleMessage(
      "Src суффикс IP",
    ),
    "ruleTypeSrcPort": MessageLookupByLibrary.simpleMessage("Порт источника"),
    "ruleTypeSubRule": MessageLookupByLibrary.simpleMessage("Подправило"),
    "ruleTypeUid": MessageLookupByLibrary.simpleMessage("UID"),
    "rulesCheckedCount": m120,
    "rulesCount": MessageLookupByLibrary.simpleMessage("Правила"),
    "rulesRemovedCount": m121,
    "rulesetCheckFailed": MessageLookupByLibrary.simpleMessage(
      "Проверка наборов правил не удалась",
    ),
    "runMode": MessageLookupByLibrary.simpleMessage("Режим работы"),
    "runModeBpf2socks": MessageLookupByLibrary.simpleMessage(
      "BPF2SOCKS (Root)",
    ),
    "runModeBpf2socksDesc": MessageLookupByLibrary.simpleMessage(
      "eBPF захватывает трафик в порт SOCKS5 ядра с низкими накладными расходами. Нужно ядро с поддержкой eBPF.",
    ),
    "runModeDesc": MessageLookupByLibrary.simpleMessage(
      "Как прокси работает на Android. Режиму VPN root не нужен; остальные режимы запускают ядро от root и должны выбираться явно.",
    ),
    "runModeTproxy": MessageLookupByLibrary.simpleMessage("TPROXY (Root)"),
    "runModeTproxyDesc": MessageLookupByLibrary.simpleMessage(
      "Ядро работает от root, а iptables прозрачно направляет трафик к нему. Слот VPN не используется.",
    ),
    "runModeTun2socks": MessageLookupByLibrary.simpleMessage(
      "TUN2SOCKS (Root)",
    ),
    "runModeTun2socksDesc": MessageLookupByLibrary.simpleMessage(
      "Устройство TUN подаёт трафик в порт SOCKS5 ядра. Запасной вариант, когда режим TUN работает плохо.",
    ),
    "runModeTunRoot": MessageLookupByLibrary.simpleMessage("TUN (Root)"),
    "runModeTunRootDesc": MessageLookupByLibrary.simpleMessage(
      "Ядро работает от root и само управляет своим устройством TUN и маршрутами.",
    ),
    "runModeVpn": MessageLookupByLibrary.simpleMessage("Режим VPN"),
    "runModeVpnDesc": MessageLookupByLibrary.simpleMessage(
      "Работает через службу VPN Android. Root не нужен; это вариант по умолчанию.",
    ),
    "runTime": MessageLookupByLibrary.simpleMessage("Время работы"),
    "runningMode": MessageLookupByLibrary.simpleMessage("Режим работы"),
    "runtimeConfig": MessageLookupByLibrary.simpleMessage(
      "Рантайм-конфигурация",
    ),
    "rustEngineGuideBody": MessageLookupByLibrary.simpleMessage(
      "Что: сопоставление правил — выбор узла для каждого соединения — по умолчанию выполняет более быстрый движок Rust, а движок Go всегда проверяет рядом.\nПо умолчанию: включён, трогать не нужно. После каждой загрузки конфигурации сначала выполняется пробная проверка: Rust решает только при полном совпадении с Go (ноль расхождений); любое расхождение или недоступность движка откатывает весь набор на Go, причина пишется в журнал.\nКак: 1. Найдите переключатель «Движок правил Rust» на странице расширенных инструментов. 2. Выключите для чистого Go; включите обратно для замены по умолчанию. 3. Ядро перезагружается автоматически, изменение действует через несколько секунд; перезапуск приложения не нужен.\nЭффект: выключение не меняет результаты маршрутизации, скорость сопоставления просто возвращается к Go; включение снова проходит пробную проверку, прежде чем Rust начнёт решать. Существующие соединения не трогаются; новые следуют новому состоянию.\nПроблемы: если в журнале есть предупреждение об откате Rust, сначала прочитайте причину в предупреждении; чтобы полностью отказаться от Rust, выключите этот переключатель. Состояние хранится на этом устройстве; восстановление резервной копии не включит его за вас.",
    ),
    "rustEngineGuideTitle": MessageLookupByLibrary.simpleMessage(
      "Справка: движок правил Rust",
    ),
    "rustEngineSwitch": MessageLookupByLibrary.simpleMessage(
      "Движок правил Rust",
    ),
    "rustEngineSwitchDesc": MessageLookupByLibrary.simpleMessage(
      "Сопоставление правил — движок Rust",
    ),
    "rustEngineSwitchFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось сохранить переключатель движка Rust; состояние не изменилось.",
    ),
    "rustEngineSwitchOffToast": MessageLookupByLibrary.simpleMessage(
      "Выключено: после перезагрузки ядра всё решает чистый Go.",
    ),
    "rustEngineSwitchOnToast": MessageLookupByLibrary.simpleMessage(
      "Включено: после перезагрузки ядра сначала выполняется пробная проверка; Rust решает только при нуле расхождений, иначе автоматически берёт верх Go.",
    ),
    "save": MessageLookupByLibrary.simpleMessage("Сохранить"),
    "saveChanges": MessageLookupByLibrary.simpleMessage("Сохранить изменения?"),
    "saveTip": MessageLookupByLibrary.simpleMessage("Сохранить изменения?"),
    "script": MessageLookupByLibrary.simpleMessage("Скрипт переопределения"),
    "scriptDesc": MessageLookupByLibrary.simpleMessage(
      "Настройка скриптов переопределения на JavaScript",
    ),
    "scriptFileEmpty": MessageLookupByLibrary.simpleMessage(
      "Выбранный файл скрипта пуст; ничего не импортировано.",
    ),
    "scriptOptAcademic": MessageLookupByLibrary.simpleMessage(
      "Наука и образование",
    ),
    "scriptOptAddAllNodes": MessageLookupByLibrary.simpleMessage(
      "Добавлять все узлы в группы маршрутизации",
    ),
    "scriptOptAllowDirectQuic": MessageLookupByLibrary.simpleMessage(
      "Разрешать прямой QUIC",
    ),
    "scriptOptAutoSelect": MessageLookupByLibrary.simpleMessage("Автовыбор"),
    "scriptOptBlockForeignQuic": MessageLookupByLibrary.simpleMessage(
      "Блокировать зарубежный QUIC",
    ),
    "scriptOptBlockWebRtc": MessageLookupByLibrary.simpleMessage(
      "Блокировать WebRTC",
    ),
    "scriptOptFailover": MessageLookupByLibrary.simpleMessage(
      "Переключение при сбое",
    ),
    "scriptOptFilterHighMultiplier": MessageLookupByLibrary.simpleMessage(
      "Отсеивать узлы с высоким множителем",
    ),
    "scriptOptFilterLowMultiplier": MessageLookupByLibrary.simpleMessage(
      "Отсеивать узлы с низким множителем",
    ),
    "scriptOptFilterNonRegion": MessageLookupByLibrary.simpleMessage(
      "Отсеивать узлы без региона",
    ),
    "scriptOptForceTun": MessageLookupByLibrary.simpleMessage(
      "Принудительный TUN",
    ),
    "scriptOptHideRegionManualGroups": MessageLookupByLibrary.simpleMessage(
      "Скрывать группы ручного выбора по регионам",
    ),
    "scriptOptHighLowMultiplierGroups": MessageLookupByLibrary.simpleMessage(
      "Создавать группы высокого/низкого множителя",
    ),
    "scriptOptLoadBalance": MessageLookupByLibrary.simpleMessage(
      "Балансировка нагрузки",
    ),
    "scriptOptManualSelect": MessageLookupByLibrary.simpleMessage(
      "Ручной выбор",
    ),
    "scriptOptMinimalCnGlobal": MessageLookupByLibrary.simpleMessage(
      "Минимальная маршрутизация внутри/вне страны",
    ),
    "scriptOptMinimalMode": MessageLookupByLibrary.simpleMessage(
      "Минимальный режим",
    ),
    "scriptOptMultiplierGroups": MessageLookupByLibrary.simpleMessage(
      "Создавать группы по множителю",
    ),
    "scriptOptPreferCnDns": MessageLookupByLibrary.simpleMessage(
      "Предпочитать ускорение отечественного DNS",
    ),
    "scriptOptPreferIpv6Nodes": MessageLookupByLibrary.simpleMessage(
      "Предпочитать узлы IPv6",
    ),
    "scriptOptProxyIpv4First": MessageLookupByLibrary.simpleMessage(
      "Прокси предпочитает IPv4",
    ),
    "scriptOptProxyIpv6First": MessageLookupByLibrary.simpleMessage(
      "Прокси предпочитает IPv6",
    ),
    "scriptOptRegionAutoGroups": MessageLookupByLibrary.simpleMessage(
      "Создавать группы автовыбора по регионам",
    ),
    "scriptOptRemoteTools": MessageLookupByLibrary.simpleMessage(
      "Инструменты удалённого доступа",
    ),
    "scriptOptResidentialGroups": MessageLookupByLibrary.simpleMessage(
      "Создавать группы домашних узлов",
    ),
    "scriptOtherOptions": MessageLookupByLibrary.simpleMessage(
      "Другие настройки",
    ),
    "scriptPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "Скрипт работает только для назначенных вами профилей (по умолчанию — ни для одного). Он может читать и переписывать всю конфигурацию профиля, включая учётные данные узлов, но не имеет доступа к сети и файлам. Назначайте только доверенные скрипты.",
    ),
    "search": MessageLookupByLibrary.simpleMessage("Поиск"),
    "searchIcons": MessageLookupByLibrary.simpleMessage("Поиск значков"),
    "searchRuleSets": MessageLookupByLibrary.simpleMessage(
      "Поиск наборов правил",
    ),
    "searchServices": MessageLookupByLibrary.simpleMessage("Поиск сервисов"),
    "seconds": MessageLookupByLibrary.simpleMessage("секунд"),
    "secretCopied": MessageLookupByLibrary.simpleMessage(
      "Пароль скопирован в буфер обмена",
    ),
    "selectAll": MessageLookupByLibrary.simpleMessage("Выбрать все"),
    "selectBackupVersion": MessageLookupByLibrary.simpleMessage(
      "Выберите версию резервной копии",
    ),
    "selectIcon": MessageLookupByLibrary.simpleMessage("Выбрать значок"),
    "selected": MessageLookupByLibrary.simpleMessage("Выбрано"),
    "selectedCountTitle": m122,
    "serviceReady": MessageLookupByLibrary.simpleMessage("Служба готова"),
    "serviceRunning": MessageLookupByLibrary.simpleMessage("Служба запущена"),
    "serviceStartStopFailed": m123,
    "setcapFailedFallback": MessageLookupByLibrary.simpleMessage(
      "Не удалось выдать file capabilities, выполнен откат на setuid",
    ),
    "setcapNotInstalledFallback": MessageLookupByLibrary.simpleMessage(
      "setcap не установлен, выполнен откат на setuid",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("Настройки"),
    "sharedAddress": MessageLookupByLibrary.simpleMessage("Общий адрес"),
    "show": MessageLookupByLibrary.simpleMessage("Показать"),
    "showHiddenItems": MessageLookupByLibrary.simpleMessage(
      "Показать скрытые группы",
    ),
    "showMenu": MessageLookupByLibrary.simpleMessage("Открыть меню"),
    "showPanel": MessageLookupByLibrary.simpleMessage("Показать окно"),
    "showStartSwitch": MessageLookupByLibrary.simpleMessage(
      "Тумблер запуска на главной",
    ),
    "showStartSwitchDesc": MessageLookupByLibrary.simpleMessage(
      "Отдельная кнопка на главной",
    ),
    "shrink": MessageLookupByLibrary.simpleMessage("Стандарт"),
    "sidebarFlyout": MessageLookupByLibrary.simpleMessage("Всплывающая панель"),
    "sidebarFlyoutDelay": MessageLookupByLibrary.simpleMessage(
      "Задержка появления",
    ),
    "sidebarFlyoutDelayDesc": MessageLookupByLibrary.simpleMessage(
      "Сколько указатель должен находиться над навигацией, прежде чем откроется всплывающая панель.",
    ),
    "sidebarFlyoutDesc": MessageLookupByLibrary.simpleMessage(
      "Карточка настроек при наведении на навигацию",
    ),
    "sidebarFlyoutEntries": MessageLookupByLibrary.simpleMessage(
      "Пункты панели",
    ),
    "sidebarFlyoutOutsideTools": MessageLookupByLibrary.simpleMessage(
      "Показывать только вне страницы «Инструменты»",
    ),
    "sidebarToggle": MessageLookupByLibrary.simpleMessage(
      "Показать или скрыть боковую панель",
    ),
    "silentLaunch": MessageLookupByLibrary.simpleMessage("Тихий запуск"),
    "silentLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "Запуск в фоне без открытия окна",
    ),
    "size": MessageLookupByLibrary.simpleMessage("Высота"),
    "skipDomain": MessageLookupByLibrary.simpleMessage("Пропустить домены"),
    "skipDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Трафик этих доменов не распознаётся и проходит как есть",
    ),
    "skipDstAddress": MessageLookupByLibrary.simpleMessage(
      "Пропустить IP назначения",
    ),
    "skipDstAddressDesc": MessageLookupByLibrary.simpleMessage(
      "Соединения на эти IP не распознаются",
    ),
    "skipLocalAuth": MessageLookupByLibrary.simpleMessage(
      "Пропустить локальную аутентификацию",
    ),
    "skipLocalAuthDesc": MessageLookupByLibrary.simpleMessage(
      "Доступ без пароля для локального устройства",
    ),
    "skipSrcAddress": MessageLookupByLibrary.simpleMessage(
      "Пропустить IP источника",
    ),
    "skipSrcAddressDesc": MessageLookupByLibrary.simpleMessage(
      "Соединения с этих IP не распознаются",
    ),
    "slow": MessageLookupByLibrary.simpleMessage("Медленно"),
    "smartAutoStop": MessageLookupByLibrary.simpleMessage("Умная остановка"),
    "smartAutoStopDesc": MessageLookupByLibrary.simpleMessage(
      "Останавливать прокси при подключении к заданной сети",
    ),
    "smartAutoStopServiceRunning": MessageLookupByLibrary.simpleMessage(
      "Служба умной остановки работает",
    ),
    "smartDelayLaunch": MessageLookupByLibrary.simpleMessage("Умная задержка"),
    "smartDelayLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "Запуск после успешного подключения к сети",
    ),
    "smartNetwork": MessageLookupByLibrary.simpleMessage(
      "Отдельная история для каждой сети",
    ),
    "smartNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "Домашний Wi-Fi и мобильные данные хранят свою историю",
    ),
    "smartSensitivity": MessageLookupByLibrary.simpleMessage(
      "Чувствительность переключения",
    ),
    "smartSensitivityActive": MessageLookupByLibrary.simpleMessage("Активная"),
    "smartSensitivityActiveDesc": MessageLookupByLibrary.simpleMessage(
      "Менять раньше при появлении лучшего узла",
    ),
    "smartSensitivityBalanced": MessageLookupByLibrary.simpleMessage(
      "Сбалансированная",
    ),
    "smartSensitivityBalancedDesc": MessageLookupByLibrary.simpleMessage(
      "Рекомендуется для большинства сетей",
    ),
    "smartSensitivityLazy": MessageLookupByLibrary.simpleMessage("Ленивая"),
    "smartSensitivityLazyDesc": MessageLookupByLibrary.simpleMessage(
      "Менять редко, только когда явно лучше",
    ),
    "smartTakeover": MessageLookupByLibrary.simpleMessage("Умное переключение"),
    "smartTakeoverDesc": MessageLookupByLibrary.simpleMessage(
      "Автогруппы выбирают по здоровью за 7 дней, а не по одному тесту",
    ),
    "sniffHost": MessageLookupByLibrary.simpleMessage("Хост сниффинга"),
    "sniffer": MessageLookupByLibrary.simpleMessage("Сниффер"),
    "snifferAddressHint": MessageLookupByLibrary.simpleMessage(
      "Один адрес на строку",
    ),
    "snifferDesc": MessageLookupByLibrary.simpleMessage(
      "Настройка сниффинга доменов",
    ),
    "snifferDomainHint": MessageLookupByLibrary.simpleMessage(
      "Один домен на строку",
    ),
    "snifferPorts": MessageLookupByLibrary.simpleMessage("Порты"),
    "snifferPortsHint": MessageLookupByLibrary.simpleMessage(
      "Например: 80, 8080-8880",
    ),
    "snifferStatus": MessageLookupByLibrary.simpleMessage("Статус сниффера"),
    "snifferStatusDesc": MessageLookupByLibrary.simpleMessage(
      "Включить службу сниффинга",
    ),
    "socksPort": MessageLookupByLibrary.simpleMessage("Порт Socks"),
    "sort": MessageLookupByLibrary.simpleMessage("Сортировка"),
    "source": MessageLookupByLibrary.simpleMessage("Источник"),
    "sourceIp": MessageLookupByLibrary.simpleMessage("IP источника"),
    "specialProxy": MessageLookupByLibrary.simpleMessage("Специальный прокси"),
    "specialRules": MessageLookupByLibrary.simpleMessage("Специальные правила"),
    "speedTest": MessageLookupByLibrary.simpleMessage("Тест скорости"),
    "speedTestAgain": MessageLookupByLibrary.simpleMessage("Повторить"),
    "speedTestChangeOutbound": MessageLookupByLibrary.simpleMessage(
      "Сменить выход",
    ),
    "speedTestClearHistoryTip": MessageLookupByLibrary.simpleMessage(
      "Очистить всю историю тестов?",
    ),
    "speedTestConnecting": MessageLookupByLibrary.simpleMessage("Подключение"),
    "speedTestConnections": MessageLookupByLibrary.simpleMessage("Соединения"),
    "speedTestConnectionsDesc": m124,
    "speedTestCoreStopped": MessageLookupByLibrary.simpleMessage(
      "Не запущен · Прямой тест",
    ),
    "speedTestCredit": MessageLookupByLibrary.simpleMessage(
      "Серверы для теста скорости предоставлены публичными сторонними сервисами. Особая благодарность Apple, Cloudflare и Speedtest by Ookla.",
    ),
    "speedTestDataUsed": MessageLookupByLibrary.simpleMessage("Трафик"),
    "speedTestDuration": MessageLookupByLibrary.simpleMessage("Длительность"),
    "speedTestErrorBlocked": MessageLookupByLibrary.simpleMessage(
      "Тест скорости недоступен",
    ),
    "speedTestErrorBlockedDesc": m125,
    "speedTestErrorNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "Проверьте доступность выхода и повторите.",
    ),
    "speedTestErrorRejected": MessageLookupByLibrary.simpleMessage(
      "Заблокировано правилами",
    ),
    "speedTestErrorRejectedDesc": MessageLookupByLibrary.simpleMessage(
      "Текущие правила направляют домен теста в REJECT. Выберите другой выход и повторите.",
    ),
    "speedTestErrorTimeout": MessageLookupByLibrary.simpleMessage(
      "Время ожидания истекло",
    ),
    "speedTestErrorUnavailable": MessageLookupByLibrary.simpleMessage(
      "Не удаётся подключиться к сервису",
    ),
    "speedTestExitNode": MessageLookupByLibrary.simpleMessage("Выходной узел"),
    "speedTestFollowRules": MessageLookupByLibrary.simpleMessage("По правилам"),
    "speedTestHistory": MessageLookupByLibrary.simpleMessage("История тестов"),
    "speedTestHistoryEmpty": MessageLookupByLibrary.simpleMessage(
      "История пуста",
    ),
    "speedTestHistoryRetention": MessageLookupByLibrary.simpleMessage(
      "Хранится 14 дней",
    ),
    "speedTestJitter": MessageLookupByLibrary.simpleMessage("Джиттер"),
    "speedTestLoadedLatency": MessageLookupByLibrary.simpleMessage(
      "Задержка под нагрузкой",
    ),
    "speedTestManual": MessageLookupByLibrary.simpleMessage("Вручную"),
    "speedTestMobileDataTip": MessageLookupByLibrary.simpleMessage(
      "Используются мобильные данные. Один тест может потратить сотни МБ. Продолжить?",
    ),
    "speedTestMultiThread": MessageLookupByLibrary.simpleMessage("Несколько"),
    "speedTestOutbound": MessageLookupByLibrary.simpleMessage("Выход"),
    "speedTestPacketLoss": MessageLookupByLibrary.simpleMessage("Потери"),
    "speedTestProbing": MessageLookupByLibrary.simpleMessage(
      "Определение выхода…",
    ),
    "speedTestProtocol": MessageLookupByLibrary.simpleMessage("Протокол"),
    "speedTestProtocolDesc": MessageLookupByLibrary.simpleMessage(
      "HTTP/3 работает поверх QUIC (UDP); если он недоступен — откат на HTTP/2, а если недоступен и HTTP/2 — на HTTP/1.1",
    ),
    "speedTestProtocolFallback": m126,
    "speedTestQuality": MessageLookupByLibrary.simpleMessage("Качество сети"),
    "speedTestReady": MessageLookupByLibrary.simpleMessage("Готово"),
    "speedTestRealtime": MessageLookupByLibrary.simpleMessage(
      "Скорость в реальном времени",
    ),
    "speedTestResponsiveness": MessageLookupByLibrary.simpleMessage(
      "Отзывчивость",
    ),
    "speedTestRoute": MessageLookupByLibrary.simpleMessage("Правило"),
    "speedTestServer": MessageLookupByLibrary.simpleMessage("Сервер теста"),
    "speedTestServerAutoDesc": MessageLookupByLibrary.simpleMessage(
      "Автоматически выбирать сервер Speedtest",
    ),
    "speedTestSettings": MessageLookupByLibrary.simpleMessage(
      "Настройки теста",
    ),
    "speedTestSingleThread": MessageLookupByLibrary.simpleMessage("Одно"),
    "speedTestStart": MessageLookupByLibrary.simpleMessage("Начать тест"),
    "speedTestStreams": m127,
    "speedTestSwitchProvider": m128,
    "speedTestUseSystemDns": MessageLookupByLibrary.simpleMessage(
      "Разрешать через системный DNS",
    ),
    "speedTestUseSystemDnsDesc": MessageLookupByLibrary.simpleMessage(
      "Если включено, выбранный сервер теста всегда разрешается через системный DNS — иногда это помогает",
    ),
    "spinningCircle": MessageLookupByLibrary.simpleMessage("Вращающийся диск"),
    "spinningLines": MessageLookupByLibrary.simpleMessage("Вращающиеся линии"),
    "squareCircle": MessageLookupByLibrary.simpleMessage("Квадратный круг"),
    "stackMode": MessageLookupByLibrary.simpleMessage("Режим стека"),
    "stageAttention": MessageLookupByLibrary.simpleMessage("Внимание"),
    "stageDns": MessageLookupByLibrary.simpleMessage("DNS"),
    "stageExit": MessageLookupByLibrary.simpleMessage("Выход / цель"),
    "stageFailed": MessageLookupByLibrary.simpleMessage("Сбой здесь"),
    "stageGroup": MessageLookupByLibrary.simpleMessage("Группа политик"),
    "stageNode": MessageLookupByLibrary.simpleMessage(
      "Узел / настоящая цепочка",
    ),
    "stageOk": MessageLookupByLibrary.simpleMessage("Норма"),
    "stageProcess": MessageLookupByLibrary.simpleMessage(
      "Процесс / приложение",
    ),
    "stageRule": MessageLookupByLibrary.simpleMessage("Правило"),
    "stageUnknown": MessageLookupByLibrary.simpleMessage("Нет данных"),
    "standard": MessageLookupByLibrary.simpleMessage("Стандарт"),
    "start": MessageLookupByLibrary.simpleMessage("Запуск"),
    "startSwitchOffLabel": MessageLookupByLibrary.simpleMessage(
      "Текст при выключении",
    ),
    "startSwitchOnLabel": MessageLookupByLibrary.simpleMessage(
      "Текст при включении",
    ),
    "startSwitchOutlined": MessageLookupByLibrary.simpleMessage("С контуром"),
    "startSwitchPersonalized": MessageLookupByLibrary.simpleMessage(
      "Персонализация",
    ),
    "startSwitchStyle": MessageLookupByLibrary.simpleMessage("Стиль"),
    "startSwitchTonal": MessageLookupByLibrary.simpleMessage("Тональный"),
    "startTest": MessageLookupByLibrary.simpleMessage("Тест задержки"),
    "startVpn": MessageLookupByLibrary.simpleMessage("Запуск VPN"),
    "status": MessageLookupByLibrary.simpleMessage("Статус"),
    "statusDesc": MessageLookupByLibrary.simpleMessage(
      "Использовать системный DNS при выключении",
    ),
    "stop": MessageLookupByLibrary.simpleMessage("Остановка"),
    "stopVpn": MessageLookupByLibrary.simpleMessage("Остановка VPN"),
    "storageAuditFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось измерить. Повторите попытку.",
    ),
    "storageAuditing": MessageLookupByLibrary.simpleMessage(
      "Измерение хранилища…",
    ),
    "storageCatGeo": MessageLookupByLibrary.simpleMessage("Geo-данные"),
    "storageCatIconCache": MessageLookupByLibrary.simpleMessage("Кэш значков"),
    "storageCatLogs": MessageLookupByLibrary.simpleMessage("Журналы"),
    "storageCatOther": MessageLookupByLibrary.simpleMessage("Другие данные"),
    "storageCatProfiles": MessageLookupByLibrary.simpleMessage("Профили"),
    "storageCatProviders": MessageLookupByLibrary.simpleMessage(
      "Файлы провайдеров",
    ),
    "storageCatScripts": MessageLookupByLibrary.simpleMessage("Скрипты"),
    "storageCatSnapshots": MessageLookupByLibrary.simpleMessage(
      "Снимки восстановления",
    ),
    "storageCatTemp": MessageLookupByLibrary.simpleMessage("Временные файлы"),
    "storageCleared": m129,
    "storageClearing": MessageLookupByLibrary.simpleMessage("Очистка…"),
    "storageEmpty": MessageLookupByLibrary.simpleMessage(
      "Пока нет измеримого использования хранилища",
    ),
    "storageTotal": MessageLookupByLibrary.simpleMessage("Итого"),
    "storageUsage": MessageLookupByLibrary.simpleMessage("Состав хранилища"),
    "storageUsageDesc": MessageLookupByLibrary.simpleMessage(
      "Размеры по категориям; кэш очищается",
    ),
    "storeFix": MessageLookupByLibrary.simpleMessage("Исправление Google Play"),
    "storeFixDesc": MessageLookupByLibrary.simpleMessage(
      "Исправляет проблемы загрузки Google Play",
    ),
    "strictRoute": MessageLookupByLibrary.simpleMessage(
      "Строгая маршрутизация",
    ),
    "strictRouteDesc": MessageLookupByLibrary.simpleMessage(
      "Использовать строгий режим маршрутизации TUN",
    ),
    "subRule": MessageLookupByLibrary.simpleMessage("Подправило"),
    "subdomains": MessageLookupByLibrary.simpleMessage("Поддомены"),
    "submit": MessageLookupByLibrary.simpleMessage("Отправить"),
    "subscriptionRemaining": MessageLookupByLibrary.simpleMessage(
      "Остаток подписки",
    ),
    "success": MessageLookupByLibrary.simpleMessage("Успех"),
    "switchLabel": MessageLookupByLibrary.simpleMessage("Переключатель"),
    "switchToDomesticIp": MessageLookupByLibrary.simpleMessage(
      "Получить локальный IP",
    ),
    "sync": MessageLookupByLibrary.simpleMessage("Синхронизировать"),
    "syncAll": MessageLookupByLibrary.simpleMessage("Синхронизировать всё"),
    "syncDelayAnimation": MessageLookupByLibrary.simpleMessage(
      "Синхронизировать анимацию с другими страницами",
    ),
    "syncFailed": MessageLookupByLibrary.simpleMessage(
      "Синхронизация не удалась. Проверьте сеть, а также адрес WebDAV, имя пользователя и пароль, затем повторите.",
    ),
    "system": MessageLookupByLibrary.simpleMessage("Система"),
    "systemApp": MessageLookupByLibrary.simpleMessage("Системные приложения"),
    "systemDns": MessageLookupByLibrary.simpleMessage("DNS"),
    "systemExplicitAdapt": MessageLookupByLibrary.simpleMessage(
      "Адаптивный путь",
    ),
    "systemExplicitAdaptDesc": MessageLookupByLibrary.simpleMessage(
      "Если трафик зависает, немедленно проверяет и переключает только ту ручную группу, которая его несёт. Требуются две неудачи на разных проверочных адресах, после чего зависшие подключения освобождаются. Автоматические группы больше не могут откатываться к прямому подключению. Подписка не редактируется.",
    ),
    "systemExplicitApplyState": MessageLookupByLibrary.simpleMessage(
      "Применение настроек не подтверждено",
    ),
    "systemExplicitApplyUnconfirmed": m130,
    "systemExplicitBlockAds": MessageLookupByLibrary.simpleMessage(
      "Блокировать рекламу",
    ),
    "systemExplicitBlockAdsDesc": MessageLookupByLibrary.simpleMessage(
      "По умолчанию выключено. Отклоняет рекламные домены по категории Mihomo GEOSITE category-ads-all. Заменяет только рекламные правила той же категории в профиле; несвязанные правила остаются.",
    ),
    "systemExplicitBlockTunUdp": MessageLookupByLibrary.simpleMessage(
      "Блокировать весь UDP внутри VPN",
    ),
    "systemExplicitBlockTunUdpDesc": MessageLookupByLibrary.simpleMessage(
      "По умолчанию выключено. Сбрасывает IPv4/IPv6 UDP, входящий в TUN этого приложения, включая UDP DNS, независимо от режима маршрутизации. Звонки, видео, QUIC, игры и DNS могут не работать. TCP/TLS, замаскированный трафик и трафик вне VPN не затрагиваются; неактивно, когда VPN остановлен.",
    ),
    "systemExplicitBlockWebRtc": MessageLookupByLibrary.simpleMessage(
      "Блокировать WebRTC/STUN/TURN",
    ),
    "systemExplicitBlockWebRtcDesc": MessageLookupByLibrary.simpleMessage(
      "По умолчанию выключено. Отклоняет по домену имена хостов, содержащие stun/turn, и Google STUN, а также UDP 3478-3480, 5349-5355 и 19302-19305. Может мешать звонкам; замаскированный трафик не покрывается, поэтому заблокировать весь WebRTC нельзя.",
    ),
    "systemExplicitChinaDirect": MessageLookupByLibrary.simpleMessage(
      "Китайские IP и домены — напрямую",
    ),
    "systemExplicitChinaDirectDesc": MessageLookupByLibrary.simpleMessage(
      "Использует китайские правила Mihomo GEOIP/GEOSITE. Заменяет только китайские правила IP/доменов той же категории; несвязанные правила остаются.",
    ),
    "systemExplicitDirectExceptionModeDesc":
        MessageLookupByLibrary.simpleMessage(
          "Прямое подключение для Китая и LAN работает только в режиме правил; оно противоречит глобальной/прямой маршрутизации. Переключение восстанавливает сохранённые выборы. Варианты перехвата работают в каждом режиме и не затрагиваются.",
        ),
    "systemExplicitExceptionsInactive": MessageLookupByLibrary.simpleMessage(
      "Исключения прямого подключения не активны в этом режиме",
    ),
    "systemExplicitExceptionsInactiveDesc":
        MessageLookupByLibrary.simpleMessage(
          "Прямое подключение для Китая и LAN применяется только в режиме правил. Варианты перехвата (приватность, WebRTC, реклама) остаются активными в каждом режиме.",
        ),
    "systemExplicitInactive": MessageLookupByLibrary.simpleMessage(
      "Варианты маршрутизации не активны",
    ),
    "systemExplicitInactiveDesc": MessageLookupByLibrary.simpleMessage(
      "Текущий режим обходит эти правила. Сохранённые выборы возобновятся в режиме правил; приватность уведомлений остаётся включённой.",
    ),
    "systemExplicitInterceptionActive": MessageLookupByLibrary.simpleMessage(
      "Перехват активен в этом режиме",
    ),
    "systemExplicitInterceptionActiveDesc":
        MessageLookupByLibrary.simpleMessage(
          "Приватность, WebRTC и блокировка рекламы продолжают работать в глобальном/прямом режиме.",
        ),
    "systemExplicitIntro": MessageLookupByLibrary.simpleMessage(
      "Применяется после скриптов и профиля, не редактируя его. Варианты маршрутизации приостанавливаются в глобальном или прямом режиме, а сохранённые выборы возобновляются в режиме правил.",
    ),
    "systemExplicitLanDirect": MessageLookupByLibrary.simpleMessage(
      "IP и домены LAN — напрямую",
    ),
    "systemExplicitLanDirectDesc": MessageLookupByLibrary.simpleMessage(
      "Совпадает с частными, петлевыми и link-local диапазонами, а также с .local, .lan и home.arpa; прямой трафик обходит прокси.",
    ),
    "systemExplicitLastSwitch": MessageLookupByLibrary.simpleMessage(
      "Последнее переключение",
    ),
    "systemExplicitLimits": MessageLookupByLibrary.simpleMessage(
      "Ограничения DNS и отключения VPN",
    ),
    "systemExplicitLimitsDesc": MessageLookupByLibrary.simpleMessage(
      "DNS обрабатывается только для трафика, проходящего через TUN этого приложения и перехват DNS ядром. Системные исключения/обход VPN и зашифрованные приложением DoH/DoT покрываются не повсеместно. Блокировка при отключении VPN должна быть включена в системных настройках VPN Android («Всегда включён» и «Блокировать подключения без VPN», если предлагаются); это приложение не может принудительно включить системную блокировку.",
    ),
    "systemExplicitNoneYet": MessageLookupByLibrary.simpleMessage("Пока нет"),
    "systemExplicitPrivacy": MessageLookupByLibrary.simpleMessage(
      "Приватность",
    ),
    "systemExplicitPrivacyDesc": MessageLookupByLibrary.simpleMessage(
      "Скрывает название профиля в уведомлениях и блокирует локальное обнаружение.",
    ),
    "systemExplicitRecommend": MessageLookupByLibrary.simpleMessage(
      "Рекомендуемая комбинация",
    ),
    "systemExplicitRecommendAlreadyOn": MessageLookupByLibrary.simpleMessage(
      "Рекомендуемая комбинация уже полностью включена",
    ),
    "systemExplicitRecommendDesc": MessageLookupByLibrary.simpleMessage(
      "Одно нажатие включает рекомендуемую комбинацию: защиту приватности, блокировку распространённых утечек WebRTC и блокировку рекламы. Все остальные варианты сохраняют текущее состояние. Автоматическая настройка системного DNS находится в «Настройки → Сеть» и действует только на компьютере.",
    ),
    "systemExplicitRecommendEnabled": MessageLookupByLibrary.simpleMessage(
      "Рекомендуемая комбинация включена",
    ),
    "systemExplicitRuleModeDesc": MessageLookupByLibrary.simpleMessage(
      "Для этого варианта нужен режим правил. Переключение восстанавливает сохранённые выборы явной маршрутизации.",
    ),
    "systemExplicitRuleModeNotApplied": MessageLookupByLibrary.simpleMessage(
      "Режим правил не был применён; вариант не включён.",
    ),
    "systemExplicitRuleModeTitle": MessageLookupByLibrary.simpleMessage(
      "Переключиться в режим правил?",
    ),
    "systemExplicitSubtitle": MessageLookupByLibrary.simpleMessage(
      "Адаптивный путь, приватность, Китай напрямую",
    ),
    "systemExplicitSwitch": MessageLookupByLibrary.simpleMessage(
      "Переключение",
    ),
    "systemExplicitTitle": MessageLookupByLibrary.simpleMessage(
      "Адаптация для Китая",
    ),
    "systemExplicitTurnOnRecommended": MessageLookupByLibrary.simpleMessage(
      "Включить рекомендуемое",
    ),
    "systemFont": MessageLookupByLibrary.simpleMessage("Системный шрифт"),
    "systemProxy": MessageLookupByLibrary.simpleMessage("Системный прокси"),
    "systemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "По умолчанию вместе с TUN",
    ),
    "systemProxyRecovered": MessageLookupByLibrary.simpleMessage(
      "Остаток системного прокси после аварийного выхода очищен",
    ),
    "tailscale": MessageLookupByLibrary.simpleMessage("Tailscale"),
    "tailscaleAcceptRoutes": MessageLookupByLibrary.simpleMessage(
      "Принимать маршруты подсетей",
    ),
    "tailscaleAcceptRoutesConflictNote": MessageLookupByLibrary.simpleMessage(
      "«Принимать маршруты подсетей» включено, и одновременно включено «Исключить локальные сети (LAN)»: маршруты частных подсетей могут обходиться и оставаться недоступны.",
    ),
    "tailscaleAcceptRoutesDesc": MessageLookupByLibrary.simpleMessage(
      "Доступ к сетям за устройствами. По умолчанию выключено.",
    ),
    "tailscaleAdvanced": MessageLookupByLibrary.simpleMessage("Дополнительно"),
    "tailscaleApplyFailed": m131,
    "tailscaleAuthKey": MessageLookupByLibrary.simpleMessage(
      "Ключ авторизации",
    ),
    "tailscaleAuthKeyDesc": MessageLookupByLibrary.simpleMessage(
      "Альтернативный вход, нужен редко.",
    ),
    "tailscaleAuthKeyEmpty": MessageLookupByLibrary.simpleMessage(
      "Сначала вставьте ключ авторизации, затем включите переключатель. В справке (ⓘ) показано, где его создать.",
    ),
    "tailscaleAuthKeyFormatWarn": MessageLookupByLibrary.simpleMessage(
      "Это не похоже на ключ авторизации Tailscale (tskey-auth-...). Сохранено как есть; если подключиться не удастся, проверьте ключ.",
    ),
    "tailscaleAuthKeyHint": MessageLookupByLibrary.simpleMessage(
      "Вставьте ключ авторизации (tskey-auth-...)",
    ),
    "tailscaleAuthKeyRetired": MessageLookupByLibrary.simpleMessage(
      "Сохранённый Auth Key выведен из использования и больше не отправляется. Войдите через браузер или сохраните ключ заново.",
    ),
    "tailscaleCanExitNode": MessageLookupByLibrary.simpleMessage(
      "Может быть выходным узлом",
    ),
    "tailscaleChangeReconnect": MessageLookupByLibrary.simpleMessage(
      "Изменение этой настройки переподключит Tailscale.",
    ),
    "tailscaleChangeReconnectTitle": MessageLookupByLibrary.simpleMessage(
      "Переподключиться?",
    ),
    "tailscaleChangeRelogin": MessageLookupByLibrary.simpleMessage(
      "Изменение этой настройки переподключит Tailscale, и нужно будет войти снова.",
    ),
    "tailscaleConnectingHint": MessageLookupByLibrary.simpleMessage(
      "Подключение к вашему tailnet...",
    ),
    "tailscaleControlCustom": MessageLookupByLibrary.simpleMessage(
      "Пользовательский (задайте URL ниже)",
    ),
    "tailscaleControlOfficial": MessageLookupByLibrary.simpleMessage(
      "Официальный (Tailscale)",
    ),
    "tailscaleControlOfflineHint": MessageLookupByLibrary.simpleMessage(
      "Управляющая плоскость ещё не достигнута, поэтому устройство на самом деле не подключено, а выходной узел не действует. Интернет-трафик пока идёт через прокси. Если не восстановится, войдите снова.",
    ),
    "tailscaleControlServer": MessageLookupByLibrary.simpleMessage(
      "Сервер управления",
    ),
    "tailscaleControlUrl": MessageLookupByLibrary.simpleMessage(
      "URL сервера управления",
    ),
    "tailscaleControlUrlDesc": MessageLookupByLibrary.simpleMessage(
      "Сервер входа. По умолчанию официальный.",
    ),
    "tailscaleCurrentExitNode": MessageLookupByLibrary.simpleMessage(
      "Текущий выходной узел",
    ),
    "tailscaleDesc": MessageLookupByLibrary.simpleMessage(
      "Подключение к вашему tailnet",
    ),
    "tailscaleDisableConfirm": MessageLookupByLibrary.simpleMessage(
      "Это устройство отключится от tailnet. Ваши настройки и вход сохранятся на следующий раз.",
    ),
    "tailscaleDisableConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Выключить Tailscale?",
    ),
    "tailscaleEnable": MessageLookupByLibrary.simpleMessage(
      "Подключиться к Tailscale",
    ),
    "tailscaleEnableDesc": MessageLookupByLibrary.simpleMessage(
      "Присоединиться к вашей сети устройств. По умолчанию выключено.",
    ),
    "tailscaleEphemeral": MessageLookupByLibrary.simpleMessage(
      "Временное устройство",
    ),
    "tailscaleEphemeralDesc": MessageLookupByLibrary.simpleMessage(
      "По умолчанию выключено, устройство сохраняется. Оставьте как есть.",
    ),
    "tailscaleExitActiveDesc": m132,
    "tailscaleExitDialFailingDesc": MessageLookupByLibrary.simpleMessage(
      "Выход не действует: соединения через выход постоянно завершаются ошибкой. Проверьте передний прокси и сеть или выберите «Нет», чтобы вернуть прокси-маршрутизацию.",
    ),
    "tailscaleExitGrantGuideAction": MessageLookupByLibrary.simpleMessage(
      "Скопировать разрешение (имя устройства подставлено)",
    ),
    "tailscaleExitNode": MessageLookupByLibrary.simpleMessage("Выходной узел"),
    "tailscaleExitNodeAllowLan": MessageLookupByLibrary.simpleMessage(
      "Выходной узел: разрешить доступ к локальной сети",
    ),
    "tailscaleExitNodeAllowLanDesc": MessageLookupByLibrary.simpleMessage(
      "Локальная сеть остаётся доступной. По умолчанию включено.",
    ),
    "tailscaleExitNodeClear": MessageLookupByLibrary.simpleMessage(
      "Сбросить сохранённый выходной узел",
    ),
    "tailscaleExitNodeDesc": MessageLookupByLibrary.simpleMessage(
      "Необязательно. Отправлять интернет-трафик через одно из ваших устройств tailnet вместо прокси",
    ),
    "tailscaleExitNodeManual": MessageLookupByLibrary.simpleMessage(
      "Ввести вручную",
    ),
    "tailscaleExitNodeManualHint": MessageLookupByLibrary.simpleMessage(
      "Имя устройства или IP в tailnet",
    ),
    "tailscaleExitNodeMismatch": MessageLookupByLibrary.simpleMessage(
      "Сохранённый выходной узел — не тот, что используется сейчас.",
    ),
    "tailscaleExitNodeNoDevice": MessageLookupByLibrary.simpleMessage(
      "Нет доступных устройств",
    ),
    "tailscaleExitNodeNone": MessageLookupByLibrary.simpleMessage(
      "Нет (только доступ к tailnet)",
    ),
    "tailscaleExitNodeNoneReason": MessageLookupByLibrary.simpleMessage(
      "Пока ни одно устройство в сети не одобрено как выходной узел. Одобрите одно в консоли администратора Tailscale (Machines, затем Edit route settings, затем Use as exit node), затем проверьте ещё раз.",
    ),
    "tailscaleExitNodeNotConnected": MessageLookupByLibrary.simpleMessage(
      "Сначала подключитесь, чтобы увидеть устройства выходных узлов",
    ),
    "tailscaleExitNodeSwitching": MessageLookupByLibrary.simpleMessage(
      "Переключение...",
    ),
    "tailscaleExitNotGrantedDesc": MessageLookupByLibrary.simpleMessage(
      "Выход не действует: политика tailnet не разрешила этому устройству интернет через выход (нет autogroup:internet), поэтому маршрут выхода до него не доходит. В консоли Tailscale проверьте, что у выходного устройства включён Use as exit node, и добавьте в Access controls grant с назначением autogroup:internet. После разрешения заработает автоматически; пока действует прокси-маршрутизация.",
    ),
    "tailscaleExitPausedDesc": MessageLookupByLibrary.simpleMessage(
      "Выходной узел выбран, но Tailscale не подключён: интернет-трафик пока использует маршрутизацию через прокси и пойдёт через выходной узел после подключения.",
    ),
    "tailscaleExitRelayUnreachableDesc": MessageLookupByLibrary.simpleMessage(
      "Ретранслятор недоступен, выход не действует: проверьте передний прокси и сеть (попробуйте другой узел или сеть); после восстановления ретранслятора трафик пойдёт через выход автоматически.",
    ),
    "tailscaleExitUnverifiedDesc": m133,
    "tailscaleFrontProxy": MessageLookupByLibrary.simpleMessage(
      "Предшествующий прокси",
    ),
    "tailscaleFrontProxyAuto": MessageLookupByLibrary.simpleMessage(
      "Автоматически (группа прокси по умолчанию)",
    ),
    "tailscaleFrontProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Как он достигает своего сервера. Оставьте значение по умолчанию.",
    ),
    "tailscaleFrontProxyDirect": MessageLookupByLibrary.simpleMessage(
      "Напрямую (без предшествующего прокси)",
    ),
    "tailscaleFrontProxyDirectFirst": MessageLookupByLibrary.simpleMessage(
      "Сначала напрямую, прокси — запасной вариант (по умолчанию)",
    ),
    "tailscaleGroupLogin": MessageLookupByLibrary.simpleMessage("Вход"),
    "tailscaleGroupRouting": MessageLookupByLibrary.simpleMessage(
      "Маршрутизация",
    ),
    "tailscaleGroupSelf": MessageLookupByLibrary.simpleMessage(
      "Это устройство",
    ),
    "tailscaleGuideAcceptRoutesBody": MessageLookupByLibrary.simpleMessage(
      "Что это: может ли это устройство обращаться к целым локальным сетям, которыми делится другое устройство, например к вашей домашней локальной сети через домашний компьютер.\nПо умолчанию: выключено. Включайте, только если настроили общий доступ к подсети на другом устройстве.\nКак пользоваться: 1. На устройстве, предоставляющем доступ, объявите маршрут подсети. 2. Одобрите маршрут в разделе Machines консоли администратора. 3. Включите этот переключатель здесь.\nЧто изменится: адреса в общей подсети станут доступны с этого устройства. Изменение при подключении переподключает Tailscale.\nЧастые вопросы: если общая сеть всё ещё не отвечает, проверьте, что маршрут одобрен, а устройство, предоставляющее доступ, в сети. Если также включено «Исключить локальные сети (LAN)», маршруты частных подсетей могут обходиться и оставаться недоступны — страница предупреждает об этой комбинации.",
    ),
    "tailscaleGuideAcceptRoutesTitle": MessageLookupByLibrary.simpleMessage(
      "Принимать маршруты подсетей",
    ),
    "tailscaleGuideControlServerBody": MessageLookupByLibrary.simpleMessage(
      "Что это: какой сервер координирует вашу сеть устройств — официальный сервер Tailscale или ваш собственный (например, Headscale).\nПо умолчанию: официальный (Tailscale). Почти все оставляют это без изменений.\nКак пользоваться: нажмите строку и выберите «Официальный» или «Пользовательский» и введите https-адрес вашего сервера точно так, как его предоставляет сервер.\nЧто изменится: смена сервера переподключает и требует нового входа на этом сервере; устройства с другого сервера видны не будут.\nЧастые вопросы: неверный адрес оставляет статус застрявшим до входа — вернитесь на «Официальный». Используйте только собственный сервер, который вы сами обслуживаете или которому доверяете; он координирует всю вашу сеть устройств.",
    ),
    "tailscaleGuideControlServerTitle": MessageLookupByLibrary.simpleMessage(
      "Сервер управления",
    ),
    "tailscaleGuideCreateKeyBody": MessageLookupByLibrary.simpleMessage(
      "Что это: альтернативный вход по ключу вместо браузера. Большинству людей он никогда не нужен.\nПо умолчанию: пусто — обычный способ — вход через браузер.\nКак пользоваться: 1. Войдите на login.tailscale.com. 2. Откройте Settings, затем Keys, затем Generate auth key. 3. Включите Reusable, выключите Ephemeral, сгенерируйте и скопируйте ключ (показывается один раз). 4. Вернитесь сюда, нажмите «Ключ авторизации», вставьте его и подтвердите.\nЧто изменится: сохранение ключа переподключает Tailscale и выполняет вход с этим ключом. После одного входа ключ выводится из использования и больше никогда не отправляется; вставляйте его снова, только если хотите использовать ещё раз.\nЧастые вопросы: истёкший, отозванный или уже использованный ключ оставляет статус «Нужен вход» — войдите через браузер или сгенерируйте новый ключ. Ключ хранится зашифрованным только на этом устройстве.",
    ),
    "tailscaleGuideCreateKeyTitle": MessageLookupByLibrary.simpleMessage(
      "Альтернатива: вход по ключу (нужно редко)",
    ),
    "tailscaleGuideEphemeralBody": MessageLookupByLibrary.simpleMessage(
      "Что это: является ли это устройство временным в вашем списке устройств.\nПо умолчанию: выключено — устройство сохраняется, что и нужно для вашего собственного телефона или компьютера. Оставьте выключенным.\nКак пользоваться: включайте только для одноразового устройства, которое не хотите потом чистить; нажмите переключатель и подтвердите переподключение.\nЧто изменится: при включённом параметре устройство исчезает из списка, когда уходит из сети, и каждое переподключение — совершенно новое устройство, которому может снова понадобиться одобрение. Включение или выключение переподключает и требует нового входа.\nЧастые вопросы: если это устройство постоянно появляется как новое и просит одобрения, этот переключатель, вероятно, включён — выключите его и войдите ещё раз.",
    ),
    "tailscaleGuideEphemeralTitle": MessageLookupByLibrary.simpleMessage(
      "Временное устройство",
    ),
    "tailscaleGuideExitNodeAllowLanBody": MessageLookupByLibrary.simpleMessage(
      "Что это: пока выходной узел несёт ваш интернет-трафик, может ли это устройство по-прежнему напрямую обращаться к вашей локальной сети (страница роутера, принтер, NAS).\nПо умолчанию: включено. Оставьте включённым.\nКак пользоваться: это имеет значение, только когда выходной узел выбран на странице сведений о статусе. Выключайте, только если хотите, чтобы даже локальные адреса шли через выходной узел.\nЧто изменится: при выключенном параметре локальные устройства могут стать недоступны, пока выходной узел активен. Изменение при подключении переподключает Tailscale.\nЧастые вопросы: если после выбора выходного узла страница роутера перестала открываться, включите это обратно. Если выходной узел не выбран, параметра это не касается.",
    ),
    "tailscaleGuideExitNodeAllowLanTitle": MessageLookupByLibrary.simpleMessage(
      "Выходной узел: разрешить доступ к локальной сети",
    ),
    "tailscaleGuideExitNodeBody": MessageLookupByLibrary.simpleMessage(
      "Чтобы отправлять интернет-трафик через одно из ваших собственных устройств: 1. Включите на этом устройстве «Run as exit node». 2. Одобрите для него Use as exit node в разделе Machines консоли администратора. 3. Выберите его здесь в разделе «Выходной узел»; выберите «Нет», чтобы вернуться к маршрутизации через прокси.\nЕсли сказано, что нет авторизации (только если вы настраивали политику доступа): в Access controls добавьте ровно это, авторизуя только это устройство: {\"src\": [\"this-device-name\"], \"dst\": [\"autogroup:internet\"], \"ip\": [\"*\"]} — замените имя на имя устройства, показанное на этой странице, и сохраните. Больше ничего не меняется.\nПоток данных: после выбора выходного узла приложение периодически делает TCP-подключения без полезной нагрузки через выход к публичным anycast-адресам резолверов (например, 1.1.1.1 и 8.8.8.8), чтобы подтвердить, что выход действительно пропускает трафик; другая сторона видит только адрес выходного устройства, никогда содержимое вашего трафика или домены. Нет выбранного выхода — нет проверок.",
    ),
    "tailscaleGuideExitNodeTitle": MessageLookupByLibrary.simpleMessage(
      "Необязательно: выходной узел",
    ),
    "tailscaleGuideFrontProxyBody": MessageLookupByLibrary.simpleMessage(
      "Что это: дорога, по которой идёт собственное соединение Tailscale с его сервером (вход и ретрансляция). Куда идёт ваш обычный трафик, это не меняет.\nПо умолчанию: сначала напрямую, прокси — запасной вариант. Сначала пробуется прямое подключение; если напрямую не получается примерно за секунду, автоматически берётся ваша группа прокси по умолчанию. Используется то, что сработает первым, поэтому вход работает в любом случае.\nКак пользоваться: оставьте значение по умолчанию. Меняйте, только если знаете зачем: «Автоматически (группа прокси по умолчанию)» всегда идёт через группу прокси по умолчанию; «Напрямую» никогда не использует прокси; выбор группы или узла всегда идёт через них. Нажмите строку и выберите; изменение при подключении переподключает Tailscale.\nЧто изменится: страница сведений о статусе показывает дорогу, которая реально используется (напрямую или имя прокси), а не только настройку. Режим «сначала напрямую» может входить быстрее и держит собственное соединение Tailscale вне вашего прокси, когда прямое подключение работает.\nЧастые вопросы: если после изменения статус застрял на «Нужен вход» или «Подключение», выбранная дорога не может достичь сервера — вернитесь к «Сначала напрямую». Прямое подключение не работает только там, где сервер недостижим напрямую; именно для этого и нужен запасной вариант.",
    ),
    "tailscaleGuideFrontProxyTitle": MessageLookupByLibrary.simpleMessage(
      "Предшествующий прокси: как подключается сам Tailscale",
    ),
    "tailscaleGuideHostnameBody": MessageLookupByLibrary.simpleMessage(
      "Что это: имя, под которым это устройство показывается в вашем списке устройств и по которому другие устройства к нему обращаются.\nПо умолчанию: автоматически, в зависимости от платформы (например, angelamihomo-android). Оставьте, если не хотите узнаваемое имя.\nКак пользоваться: нажмите строку, введите имя из букв, цифр и дефисов (не начиная и не заканчивая дефисом) и подтвердите. Очистите, чтобы вернуться к автоматическому.\nЧто изменится: переименование переподключает Tailscale и требует нового входа, а устройство может появиться в консоли администратора как новая запись; старую запись там можно удалить.\nЧастые вопросы: к имени, уже занятому другим устройством, сервер добавляет суффикс. Если после этого другие устройства не могут обратиться к этому по имени, проверьте новое имя на странице сведений о статусе.",
    ),
    "tailscaleGuideHostnameTitle": MessageLookupByLibrary.simpleMessage(
      "Имя устройства",
    ),
    "tailscaleGuideLogoutBody": MessageLookupByLibrary.simpleMessage(
      "Что это: выводит это устройство из вашей сети устройств. Строка появляется только при подключении.\nПо умолчанию: настраивать нечего; вход сохраняется между перезапусками.\nКак пользоваться: нажмите «Выйти» и подтвердите. Чтобы вернуться, включите переключатель и снова войдите через браузер.\nЧто изменится: это устройство отключится, и другие устройства больше не смогут к нему обращаться. Ваши настройки здесь сохраняются. Сохранённый ключ авторизации при выходе выводится из использования, поэтому не сможет незаметно вернуть устройство в сеть.\nЧастые вопросы: для временного отключения выход не нужен — главный переключатель делает это и сохраняет вход. Используйте «Выйти» при смене аккаунта или передаче устройства другому человеку.",
    ),
    "tailscaleGuideLogoutTitle": MessageLookupByLibrary.simpleMessage("Выйти"),
    "tailscaleGuideMagicDnsBody": MessageLookupByLibrary.simpleMessage(
      "После подключения используйте имена устройств (например, my-pc.xxx.ts.net) вместо адресов. Если имя не разрешается, проверьте, что MagicDNS включён в консоли администратора, а устройство в сети.",
    ),
    "tailscaleGuideMagicDnsTitle": MessageLookupByLibrary.simpleMessage(
      "Доступ к устройствам по имени",
    ),
    "tailscaleGuideOverviewSubtitle": MessageLookupByLibrary.simpleMessage(
      "Подключение в три шага · остальное идёт через прокси · настройки по умолчанию подходят",
    ),
    "tailscaleGuideOverviewTitle": MessageLookupByLibrary.simpleMessage(
      "Ваши устройства без лишнего приложения",
    ),
    "tailscaleGuidePasteBody": MessageLookupByLibrary.simpleMessage(
      "1. Включите переключатель Tailscale. 2. Нажмите «Открыть в браузере и войти», войдите в свой аккаунт Tailscale и подтвердите. 3. Вернитесь и дождитесь статуса «Подключено». Имя устройства и маршрутизация настраиваются автоматически; правила писать не нужно. Ваши собственные устройства идут через Tailscale, всё остальное по-прежнему использует ваш прокси.",
    ),
    "tailscaleGuidePasteTitle": MessageLookupByLibrary.simpleMessage(
      "Подключение в три шага (рекомендуется)",
    ),
    "tailscaleGuideSelfHostBody": MessageLookupByLibrary.simpleMessage(
      "Что это: если соединения всегда идут через ретранслятор с большой задержкой, можно поднять свой DERP-ретранслятор; если не хотите официальную учётную запись, можно поднять свой сервер управления Headscale.\nПо умолчанию: ни то ни другое не нужно — официальные ретрансляторы и сервер работают из коробки.\nКак пользоваться: разверните DERP по официальной документации derper на сервере с доменом и сертификатом и добавьте его в DERP map в консоли администратора. Разверните Headscale по его документации, затем выберите здесь «Пользовательский» в разделе сервера управления, введите его https-адрес и войдите через браузер или auth key.\nЧто изменится: свой DERP меняет только путь ретрансляции, а не личность устройства. Смена сервера управления — это другая сеть устройств: там нужно войти снова, а устройства из старой сети не видны.\nЧастые вопросы: используйте только сервер, который вы сами обслуживаете или которому доверяете; он координирует всю вашу сеть устройств. Резервные копии никогда не содержат ключ и состояние входа этого устройства, а выход из системы их очищает; после смены устройства или переустановки войдите снова — при том же имени устройства адрес обычно сохраняется.",
    ),
    "tailscaleGuideSelfHostTitle": MessageLookupByLibrary.simpleMessage(
      "Свои DERP / Headscale",
    ),
    "tailscaleGuideStatusBody": MessageLookupByLibrary.simpleMessage(
      "Что это: действительно ли это устройство сейчас в вашей сети устройств.\nПо умолчанию: настраивать нечего — обновляется само каждые несколько секунд.\nКак пользоваться: нажмите строку статуса, чтобы открыть страницу сведений: аккаунт, трафик, это устройство, выходной узел и каждый пир. После входа в браузере вернитесь и следите за этой строкой; она сама переключится на «Подключено».\nЧто изменится: «Подключено» означает, что плоскость управления действительно достигнута и ваши устройства синхронизированы. «Подключение» означает, что ещё поднимается. «Нужен вход» означает, что вход отсутствует или был отклонён. «Ожидание одобрения» означает, что администратор должен одобрить это устройство в разделе Machines консоли администратора.\nЧастые вопросы: если статус остаётся «Подключение», сначала убедитесь, что сам прокси подключён, затем снова откройте эту страницу. Если здесь сказано «подключено», а устройство в консоли администратора показано офлайн, верьте консоли и войдите снова со страницы сведений.",
    ),
    "tailscaleGuideStatusTitle": MessageLookupByLibrary.simpleMessage(
      "Статус: что он означает",
    ),
    "tailscaleGuideTitle": MessageLookupByLibrary.simpleMessage(
      "Справка по Tailscale",
    ),
    "tailscaleGuideTroubleBody": MessageLookupByLibrary.simpleMessage(
      "Вход ничего не даёт: получите свежую ссылку для входа и откройте её снова.\nОжидание одобрения: одобрите это устройство в разделе Machines.\nИстекло время ожидания: сначала добейтесь подключения самого прокси, затем нажмите «Проверить сейчас».\nУстройство не отвечает: убедитесь, что оно в сети.\nВыключение переключателя отключает; в следующий раз вход не понадобится.",
    ),
    "tailscaleGuideTroubleTitle": MessageLookupByLibrary.simpleMessage(
      "Если не подключается",
    ),
    "tailscaleGuideUsesBody": MessageLookupByLibrary.simpleMessage(
      "Сначала различите две вещи: для доступа к своему компьютеру выходной узел не нужен — после подключения просто используйте имя устройства или адрес. Выбор выходного узла отправляет весь интернет-трафик через это устройство. Имя и адрес видны, если нажать устройство на странице состояния; если имя не открывается, попробуйте адрес.\n1. Локальная ИИ-модель на компьютере: запустите на компьютере Ollama, LM Studio или подобную службу и разрешите в её настройках доступ с других устройств (если она слушает только 127.0.0.1, телефон не достучится); разрешите её в запросе брандмауэра. На телефоне введите http://имя-компьютера:11434 (Ollama) или http://имя-компьютера:11434/v1 для OpenAI-совместимого API. LM Studio обычно использует порт 1234 — ориентируйтесь на его окно. Модель работает на компьютере, телефон только отправляет вопросы и получает ответы, в облако ничего не уходит.\n2. Файлы: откройте общий доступ к папке на компьютере (Windows: правая кнопка по папке → Свойства → Доступ; Mac: Системные настройки → Основные → Общий доступ → Общий доступ к файлам), затем в файловом менеджере телефона выберите SMB/сетевое хранилище и введите smb://имя-компьютера/имя-общего-ресурса с учётной записью и паролем компьютера. NAS работает так же по имени устройства.\n3. Удалённый рабочий стол: включите удалённый рабочий стол в настройках Windows Pro, установите на телефон приложение удалённого рабочего стола, введите имя компьютера и войдите с его учётной записью. На Mac включите общий доступ к экрану и подключайтесь через VNC. Не давайте компьютеру засыпать.\n4. Устройства домашней сети: для роутера, принтера, камеры или NAS за компьютером пусть компьютер раздаёт маршрут подсети, затем включите здесь «Принимать маршруты подсетей» (шаги — в той главе) и используйте их обычные адреса LAN.\n5. Предпочитайте близкий выходной узел: выбирайте устройство рядом, стабильно в сети и желательно по проводу, например компьютер рядом с вами. Даже если итоговый выходной IP тот же, что у далёкого сервера, короткий первый участок делает соединение быстрее и плавнее. Далёкие серверы оставьте запасными. Для самого быстрого повседневного просмотра выберите «Нет», чтобы вернуть распределение через прокси.\n6. Ещё: предпросмотр разрабатываемого сайта — http://имя-компьютера:порт; SSH на компьютер, домашний игровой сервер или резервное копирование фото на NAS — просто замените адрес именем устройства.\nБезопасность: подключайте только свои устройства; используйте надёжные пароли для общего доступа и удалённого рабочего стола и отключайте ненужные общие ресурсы; никогда не пробрасывайте эти службы в публичный интернет — доступа через Tailscale достаточно.\nЕсли не открывается, проверяйте по порядку: оба устройства в сети → служба запущена и разрешает другие устройства → брандмауэр разрешает → порт верный → попробуйте адрес вместо имени.",
    ),
    "tailscaleGuideUsesTitle": MessageLookupByLibrary.simpleMessage(
      "Повседневные сценарии: локальный ИИ, файлы, удалённый рабочий стол, домашняя сеть",
    ),
    "tailscaleGuideWhatBody": MessageLookupByLibrary.simpleMessage(
      "Что это: без установки приложения Tailscale это устройство присоединяется к вашей собственной сети устройств, чтобы вы могли обращаться к домашнему компьютеру и другим устройствам.\nПо умолчанию: выключено. Пока выключено, ничего не отправляется.\nКак пользоваться: 1. Включите переключатель «Подключиться к Tailscale». 2. Нажмите строку статуса, откройте ссылку входа в браузере и войдите. 3. Вернитесь и дождитесь статуса «Подключено».\nЧто изменится: выключение отключает это устройство; ваши настройки и вход сохраняются, поэтому в следующий раз оно переподключится без повторного входа. Изменение настроек при подключении сначала спрашивает подтверждение, потому что Tailscale переподключается.\nЧастые вопросы: если на этом устройстве уже работает приложение Tailscale, используйте что-то одно, а не оба. Учётные данные хранятся зашифрованными только на этом устройстве, никогда не попадают в резервные копии и маскируются в журналах.",
    ),
    "tailscaleGuideWhatTitle": MessageLookupByLibrary.simpleMessage(
      "Что это делает",
    ),
    "tailscaleHealthWarning": MessageLookupByLibrary.simpleMessage(
      "Предупреждение о состоянии",
    ),
    "tailscaleHostname": MessageLookupByLibrary.simpleMessage("Имя устройства"),
    "tailscaleHostnameAuto": MessageLookupByLibrary.simpleMessage(
      "Автоматически",
    ),
    "tailscaleHostnameDesc": m134,
    "tailscaleIdleHint": MessageLookupByLibrary.simpleMessage(
      "Tailscale включён, но прокси ещё не запущен. Запустите прокси, и эта страница подключится.",
    ),
    "tailscaleInvalidControlUrl": MessageLookupByLibrary.simpleMessage(
      "Введите полный URL http(s) или оставьте пустым для Tailscale.",
    ),
    "tailscaleInvalidHostname": MessageLookupByLibrary.simpleMessage(
      "В именах устройств используются буквы, цифры и дефисы; имя не может начинаться или заканчиваться дефисом.",
    ),
    "tailscaleKeyExpiryExpired": MessageLookupByLibrary.simpleMessage(
      "Ключ этого устройства истёк. Войдите снова или отключите срок действия ключа в консоли администратора.",
    ),
    "tailscaleKeyExpirySoon": m135,
    "tailscaleLastDialFailure": m136,
    "tailscaleLogin": MessageLookupByLibrary.simpleMessage("Войти"),
    "tailscaleLoginFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось получить ссылку для входа. Проверьте сеть и повторите или скопируйте ссылку в браузер.",
    ),
    "tailscaleLoginFrontPath": m137,
    "tailscaleLoginHint": MessageLookupByLibrary.simpleMessage(
      "Завершите вход в браузере, и эта страница подключится автоматически. Ключ авторизации не нужен.",
    ),
    "tailscaleLoginKeyHint": MessageLookupByLibrary.simpleMessage(
      "Вход выполняется по сохранённому Auth Key. Если состояние «нужен вход» не меняется, ключ мог истечь или быть отозван — войдите через браузер или вставьте новый ключ.",
    ),
    "tailscaleLoginLink": MessageLookupByLibrary.simpleMessage(
      "Ссылка входа в браузере",
    ),
    "tailscaleLoginLinkCopied": MessageLookupByLibrary.simpleMessage(
      "Ссылка для входа скопирована",
    ),
    "tailscaleLoginLinkCopy": MessageLookupByLibrary.simpleMessage(
      "Копировать ссылку для входа",
    ),
    "tailscaleLoginLinkDesc": MessageLookupByLibrary.simpleMessage(
      "Нажмите обновление, чтобы получить ссылку для входа, затем откройте её и войдите",
    ),
    "tailscaleLoginLinkExpiredHint": MessageLookupByLibrary.simpleMessage(
      "Если срок ссылки истёк, нажмите «Получить новую ссылку», чтобы получить другую.",
    ),
    "tailscaleLoginLinkGet": MessageLookupByLibrary.simpleMessage(
      "Получить / получить заново ссылку для входа",
    ),
    "tailscaleLoginLinkNotReady": MessageLookupByLibrary.simpleMessage(
      "Ссылки для входа пока нет. Сначала нажмите «Войти», дождитесь ссылки и затем копируйте.",
    ),
    "tailscaleLoginLinkOpen": MessageLookupByLibrary.simpleMessage(
      "Открыть в браузере и войти",
    ),
    "tailscaleLoginLinkReady": MessageLookupByLibrary.simpleMessage(
      "Ссылка для входа готова — скопируйте её или нажмите «Войти», чтобы открыть.",
    ),
    "tailscaleLoginNewLink": MessageLookupByLibrary.simpleMessage(
      "Получить новую ссылку",
    ),
    "tailscaleLogout": MessageLookupByLibrary.simpleMessage("Выйти"),
    "tailscaleLogoutConfirm": MessageLookupByLibrary.simpleMessage(
      "Это устройство покинет tailnet, и для переподключения нужно будет войти снова.",
    ),
    "tailscaleLogoutFailed": m138,
    "tailscaleLogoutKeyWarn": MessageLookupByLibrary.simpleMessage(
      "Вы вошли по ключу авторизации на не временном устройстве: выход сделает этот ключ недействительным.",
    ),
    "tailscaleMagicDnsSuffix": m139,
    "tailscaleOffHint": MessageLookupByLibrary.simpleMessage(
      "Tailscale выключен. Включите его в настройках, чтобы присоединиться к вашему tailnet.",
    ),
    "tailscaleOfflineCount": m140,
    "tailscaleOnlineCount": m141,
    "tailscalePeerAddresses": MessageLookupByLibrary.simpleMessage("Адреса"),
    "tailscalePeerDnsName": MessageLookupByLibrary.simpleMessage("Домен"),
    "tailscalePeerKeyExpiry": MessageLookupByLibrary.simpleMessage(
      "Срок действия ключа",
    ),
    "tailscalePeerLastSeen": MessageLookupByLibrary.simpleMessage(
      "Последняя активность",
    ),
    "tailscalePeerNotExit": MessageLookupByLibrary.simpleMessage(
      "Не выходной узел",
    ),
    "tailscalePeerOffline": MessageLookupByLibrary.simpleMessage("Не в сети"),
    "tailscalePeerOnline": MessageLookupByLibrary.simpleMessage("В сети"),
    "tailscalePeerOs": MessageLookupByLibrary.simpleMessage("Система"),
    "tailscalePeerPathDirect": MessageLookupByLibrary.simpleMessage(
      "Прямое соединение",
    ),
    "tailscalePeerPathPeerRelay": MessageLookupByLibrary.simpleMessage(
      "Через peer-ретранслятор",
    ),
    "tailscalePeerPathRelay": MessageLookupByLibrary.simpleMessage(
      "Через DERP-ретранслятор",
    ),
    "tailscalePeerPathUnknown": MessageLookupByLibrary.simpleMessage(
      "Путь ещё не установлен",
    ),
    "tailscalePeerSubnetRoutes": MessageLookupByLibrary.simpleMessage(
      "Маршруты подсетей",
    ),
    "tailscalePhaseFailed": MessageLookupByLibrary.simpleMessage(
      "Ошибка подключения",
    ),
    "tailscalePhaseIdle": MessageLookupByLibrary.simpleMessage("Не запущено"),
    "tailscalePhaseNeedsApproval": MessageLookupByLibrary.simpleMessage(
      "Ожидание одобрения",
    ),
    "tailscalePhaseNeedsLogin": MessageLookupByLibrary.simpleMessage(
      "Нужен вход",
    ),
    "tailscalePingDerp": m142,
    "tailscalePingDirect": m143,
    "tailscalePingFailed": MessageLookupByLibrary.simpleMessage(
      "Пинг не удался",
    ),
    "tailscalePingPeerRelay": m144,
    "tailscalePinging": MessageLookupByLibrary.simpleMessage("Пинг..."),
    "tailscaleReceived": MessageLookupByLibrary.simpleMessage("Получено"),
    "tailscaleRelogin": MessageLookupByLibrary.simpleMessage("Войти снова"),
    "tailscaleReloginConfirm": MessageLookupByLibrary.simpleMessage(
      "Устройство выйдет из сети и начнёт новый вход через браузер. Используйте, когда сохранённый вход больше не работает (например, ключ отозван).",
    ),
    "tailscaleSelfIp": m145,
    "tailscaleSent": MessageLookupByLibrary.simpleMessage("Отправлено"),
    "tailscaleStatus": MessageLookupByLibrary.simpleMessage("Статус"),
    "tailscaleStatusCheck": MessageLookupByLibrary.simpleMessage(
      "Проверить сейчас",
    ),
    "tailscaleStatusConnected": MessageLookupByLibrary.simpleMessage(
      "Подключено",
    ),
    "tailscaleStatusConnecting": MessageLookupByLibrary.simpleMessage(
      "Подключение...",
    ),
    "tailscaleStatusNeedsApproval": MessageLookupByLibrary.simpleMessage(
      "Ожидание одобрения: администратор должен одобрить это устройство в консоли администратора Tailscale.",
    ),
    "tailscaleStatusNeedsLogin": MessageLookupByLibrary.simpleMessage(
      "Нужен вход: откройте ссылку для входа ниже и войдите; после этого страница подключится автоматически.",
    ),
    "tailscaleStatusNotRunning": MessageLookupByLibrary.simpleMessage(
      "Ещё не запущено: запустите прокси, затем проверьте ещё раз.",
    ),
    "tailscaleStatusOff": MessageLookupByLibrary.simpleMessage("Выключено"),
    "tailscaleStatusUnreachable": MessageLookupByLibrary.simpleMessage(
      "Не удалось подтвердить подключение (истекло время ожидания). Проверьте сеть и ключ авторизации, затем проверьте ещё раз.",
    ),
    "tailscaleSubnetRoutesCount": m146,
    "tailscaleTunOffNote": MessageLookupByLibrary.simpleMessage(
      "TUN выключен: адреса tailnet могут быть недоступны из других приложений, пока TUN не включён.",
    ),
    "tailscaleUseBrowserLogin": MessageLookupByLibrary.simpleMessage(
      "Войти через браузер",
    ),
    "tcpConcurrent": MessageLookupByLibrary.simpleMessage(
      "Параллельные TCP-соединения",
    ),
    "tcpConcurrentDesc": MessageLookupByLibrary.simpleMessage(
      "Разрешить параллельные TCP-соединения",
    ),
    "testInterval": MessageLookupByLibrary.simpleMessage("Интервал проверки"),
    "testIntervalDesc": MessageLookupByLibrary.simpleMessage(
      "Как часто автогруппы перепроверяют узлы",
    ),
    "testTolerance": MessageLookupByLibrary.simpleMessage("Допуск задержки"),
    "testToleranceDesc": MessageLookupByLibrary.simpleMessage(
      "Переключение, только если другой узел быстрее на столько",
    ),
    "testUrl": MessageLookupByLibrary.simpleMessage("URL теста"),
    "testing": MessageLookupByLibrary.simpleMessage("Проверка"),
    "textScale": MessageLookupByLibrary.simpleMessage("Масштаб текста"),
    "textScaleDesc": MessageLookupByLibrary.simpleMessage(
      "Масштабировать размер текста во всём приложении; 100% — проектный размер.",
    ),
    "theme": MessageLookupByLibrary.simpleMessage("Тема"),
    "themeColor": MessageLookupByLibrary.simpleMessage("Цвет темы"),
    "themeDesc": MessageLookupByLibrary.simpleMessage(
      "Настройка темы и цветов",
    ),
    "themeMode": MessageLookupByLibrary.simpleMessage("Режим темы"),
    "thisMonth": MessageLookupByLibrary.simpleMessage("Месяц"),
    "thisWeek": MessageLookupByLibrary.simpleMessage("Неделя"),
    "threeBounce": MessageLookupByLibrary.simpleMessage("Прыгающие точки"),
    "threeColumns": MessageLookupByLibrary.simpleMessage("3 колонки"),
    "threeInOut": MessageLookupByLibrary.simpleMessage("Три точки"),
    "tight": MessageLookupByLibrary.simpleMessage("Минимальная"),
    "time": MessageLookupByLibrary.simpleMessage("Время"),
    "timeoutLabel": MessageLookupByLibrary.simpleMessage("Тайм-аут"),
    "tip": MessageLookupByLibrary.simpleMessage("Подсказка"),
    "titleTooLong": MessageLookupByLibrary.simpleMessage(
      "Слишком длинный, максимум 20 символов",
    ),
    "tlsPortSniffer": MessageLookupByLibrary.simpleMessage(
      "TLS порты сниффера",
    ),
    "toastHideDetail": MessageLookupByLibrary.simpleMessage(
      "Скрыть исходное сообщение",
    ),
    "toastViewDetail": MessageLookupByLibrary.simpleMessage(
      "Показать исходное сообщение",
    ),
    "today": MessageLookupByLibrary.simpleMessage("Сегодня"),
    "todayTraffic": MessageLookupByLibrary.simpleMessage("Трафик за сегодня"),
    "toggle": MessageLookupByLibrary.simpleMessage("Переключить"),
    "tonalSpotScheme": MessageLookupByLibrary.simpleMessage("Тональный акцент"),
    "tooManyRules": MessageLookupByLibrary.simpleMessage("Максимум 5 правил"),
    "toolAddRuleDesc": MessageLookupByLibrary.simpleMessage(
      "Добавьте своё правило маршрутизации в текущий профиль на одной странице",
    ),
    "toolAddRuleDescShort": MessageLookupByLibrary.simpleMessage(
      "Своё правило маршрутизации",
    ),
    "toolHistoryClear": MessageLookupByLibrary.simpleMessage(
      "Очистить историю",
    ),
    "toolRuleMatchDesc": MessageLookupByLibrary.simpleMessage(
      "Узнайте, под какое правило попадает домен или IP и через какой выход идёт",
    ),
    "toolRuleMatchDescShort": MessageLookupByLibrary.simpleMessage(
      "Правило и выход домена",
    ),
    "toolSpeedTestDesc": MessageLookupByLibrary.simpleMessage(
      "Скорость загрузки, отдачи и задержка",
    ),
    "toolSpeedTestDescShort": MessageLookupByLibrary.simpleMessage(
      "Загрузка, отдача, задержка",
    ),
    "toolbox": MessageLookupByLibrary.simpleMessage("Инструменты"),
    "toolboxDesc": MessageLookupByLibrary.simpleMessage(
      "Диагностика и отладка сети, утилиты",
    ),
    "toolboxEditTip": MessageLookupByLibrary.simpleMessage(
      "Перетащите карточку за ручку справа, чтобы переместить",
    ),
    "toolboxEditTipDesktop": MessageLookupByLibrary.simpleMessage(
      "Перетащите за ручку, чтобы переместить",
    ),
    "toolboxEditTipTv": MessageLookupByLibrary.simpleMessage(
      "Перетащите, чтобы переместить",
    ),
    "tools": MessageLookupByLibrary.simpleMessage("Инструменты"),
    "toolsSectionApp": MessageLookupByLibrary.simpleMessage("Приложение"),
    "toolsSectionAppearance": MessageLookupByLibrary.simpleMessage(
      "Внешний вид",
    ),
    "toolsSectionDataPrivacy": MessageLookupByLibrary.simpleMessage(
      "Данные и приватность",
    ),
    "toolsSectionMesh": MessageLookupByLibrary.simpleMessage("Mesh-сеть"),
    "totalTraffic": MessageLookupByLibrary.simpleMessage("Общий трафик"),
    "tproxyGuideNotes": MessageLookupByLibrary.simpleMessage(
      "TPROXY и режим VPN никогда не работают одновременно; переключение режимов всегда проходит через полную остановку. Остановка прокси удаляет каждую цепочку, правило и маршрут ANGELA, добавленные этим режимом, — ничего не остаётся. Адреса LAN и частные адреса никогда не захватываются.",
    ),
    "tproxyGuidePrereq": MessageLookupByLibrary.simpleMessage(
      "Устройство с root-доступом (Magisk, KernelSU или APatch), где этому приложению выданы права суперпользователя, и iptables с целью TPROXY в ядре (у большинства современных ядер она есть). Дополнительный модуль не нужен.",
    ),
    "tproxyGuideScenes": MessageLookupByLibrary.simpleMessage(
      "Выбирайте TPROXY, когда другое приложение уже заняло слот VPN, или когда вы делитесь прокси через раздачу. Он захватывает трафик и этого устройства, и перенаправляемый (точки доступа) без устройства TUN.",
    ),
    "tproxyGuideSteps": MessageLookupByLibrary.simpleMessage(
      "1. Откройте «Настройки» и установите режим работы TPROXY (Root).\n2. Вернитесь и запустите прокси как обычно; выдайте разрешение суперпользователя, если появится запрос.\n3. Чтобы переключиться, сначала остановите прокси, затем выберите другой режим и запустите снова.",
    ),
    "tproxyGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "Запуск не удаётся с ошибкой root: разрешение суперпользователя отсутствует или отклонено — выдайте его заново в вашем root-менеджере.\nПодключено, но нет трафика: некоторые ядра или другие приложения-брандмауэры переписывают таблицу mangle; остановите другие инструменты прокси/брандмауэра и попробуйте ещё раз.\nНесколько приложений обнаруживают прозрачный путь и отказываются подключаться: исключите их в правилах или используйте вместо этого TUN (Root).",
    ),
    "tproxyPort": MessageLookupByLibrary.simpleMessage("Порт Tproxy"),
    "trafficRanking": MessageLookupByLibrary.simpleMessage("Рейтинг"),
    "trafficStatsClearTip": MessageLookupByLibrary.simpleMessage(
      "Очистить всю статистику трафика?",
    ),
    "trafficStatsDesc": MessageLookupByLibrary.simpleMessage(
      "По дням, неделям и месяцам видно, на какие сайты, приложения и узлы ушёл трафик",
    ),
    "trafficStatsDescShort": MessageLookupByLibrary.simpleMessage(
      "Трафик по дням, неделям и месяцам",
    ),
    "trafficStatsDetail": MessageLookupByLibrary.simpleMessage(
      "Записывать детали",
    ),
    "trafficStatsDetailDesc": MessageLookupByLibrary.simpleMessage(
      "Записывать домены, процессы, узлы и правила. Если выключено, сохраняются только итоги",
    ),
    "trafficStatsDisabledTip": MessageLookupByLibrary.simpleMessage(
      "По умолчанию выключено. Пока выключено, сохраняются только итоги; после включения записывается разбивка по сайтам, приложениям и узлам. Данные хранятся только на этом устройстве",
    ),
    "trafficStatsEnable": MessageLookupByLibrary.simpleMessage(
      "Статистика трафика",
    ),
    "trafficStatsEnableDesc": MessageLookupByLibrary.simpleMessage(
      "Записывать, на какие сайты, приложения и узлы уходит трафик; когда выключено — только итоги",
    ),
    "trafficStatsRetention": MessageLookupByLibrary.simpleMessage(
      "Хранение данных",
    ),
    "trafficStatsSiteIcon": MessageLookupByLibrary.simpleMessage(
      "Значки сайтов",
    ),
    "trafficStatsSiteIconDesc": MessageLookupByLibrary.simpleMessage(
      "Загружать значки с самих сайтов и хранить локально",
    ),
    "trafficTrend": MessageLookupByLibrary.simpleMessage("Динамика"),
    "trafficUsage": MessageLookupByLibrary.simpleMessage("Трафик"),
    "trayClickBehavior": MessageLookupByLibrary.simpleMessage(
      "Действие при нажатии на значок",
    ),
    "trayEnhancement": MessageLookupByLibrary.simpleMessage("Улучшение трея"),
    "trayEnhancementDesc": MessageLookupByLibrary.simpleMessage(
      "Управление группами прокси в трее",
    ),
    "trayIconInvert": MessageLookupByLibrary.simpleMessage(
      "Инвертировать значок трея",
    ),
    "trayIconInvertDesc": MessageLookupByLibrary.simpleMessage(
      "Инвертировать цвет текущего значка в трее",
    ),
    "tryManualRefresh": MessageLookupByLibrary.simpleMessage(
      "Обновите вручную",
    ),
    "tun": MessageLookupByLibrary.simpleMessage("Режим TUN"),
    "tun2socksGuideNotes": MessageLookupByLibrary.simpleMessage(
      "Для захвата используется только порт SOCKS5 ядра; остальная конфигурация ядра не меняется. Остановка прокси останавливает помощник и удаляет его устройство TUN. Этот режим и режим VPN никогда не работают вместе.",
    ),
    "tun2socksGuidePrereq": MessageLookupByLibrary.simpleMessage(
      "Устройство с root-доступом, где этому приложению выданы права суперпользователя. Встроенный помощник hev-socks5-tunnel (лицензия MIT) создаёт устройство TUN; больше устанавливать нечего.",
    ),
    "tun2socksGuideScenes": MessageLookupByLibrary.simpleMessage(
      "Запасной вариант для совместимости: устройство TUN предоставляет hev-socks5-tunnel, и трафик входит в ядро через его порт SOCKS5. Выбирайте его, когда TUN (Root) плохо ведёт себя на вашем ядре или когда вы специально хотите отделить захват от ядра.",
    ),
    "tun2socksGuideSteps": MessageLookupByLibrary.simpleMessage(
      "1. Откройте «Настройки» и установите режим работы TUN2SOCKS (Root).\n2. Вернитесь и запустите прокси как обычно; выдайте разрешение суперпользователя, если появится запрос.\n3. Чтобы переключиться, сначала остановите прокси, затем выберите другой режим и запустите снова.",
    ),
    "tun2socksGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "Помощник завершается при запуске: посмотрите в журнале приложения сообщение hev-socks5-tunnel; обычно это устаревшее устройство TUN от аварийно завершённого запуска — сторож его удаляет, затем запустите снова.\nПриложения с большим объёмом UDP (игры, звонки) ощущаются медленными: этот путь добавляет один лишний переход; TUN (Root) или TPROXY легче.\nЗапуск не удаётся с ошибкой root: выдайте права суперпользователя заново.",
    ),
    "tunDesc": MessageLookupByLibrary.simpleMessage(
      "По умолчанию вместе с системным прокси",
    ),
    "tunEnableRequireAdmin": MessageLookupByLibrary.simpleMessage(
      "Для включения режима TUN требуются права администратора или ROOT.",
    ),
    "tunRootGuideNotes": MessageLookupByLibrary.simpleMessage(
      "TUN (Root) и режим VPN никогда не работают одновременно. Поскольку ядро работает от root, значок VPN Android и элементы управления VPN для отдельных приложений не применяются. Остановка прокси позволяет ядру демонтировать своё устройство и маршруты; сторож убирает всё, что осталось после сбоя.",
    ),
    "tunRootGuidePrereq": MessageLookupByLibrary.simpleMessage(
      "Устройство с root-доступом, где этому приложению выданы права суперпользователя. Ядро создаёт своё устройство TUN само, поэтому диалог разрешения VPN не участвует.",
    ),
    "tunRootGuideScenes": MessageLookupByLibrary.simpleMessage(
      "Ближайший root-эквивалент режима VPN: захват всего устройства, где маршрутами управляет само ядро (auto-route и auto-redirect). Выбирайте его, когда режим VPN конфликтует с другим VPN-приложением или когда вы хотите, чтобы маршрутизацией владело ядро, а не Android.",
    ),
    "tunRootGuideSteps": MessageLookupByLibrary.simpleMessage(
      "1. Откройте «Настройки» и установите режим работы TUN (Root).\n2. Вернитесь и запустите прокси как обычно; выдайте разрешение суперпользователя, если появится запрос.\n3. Чтобы переключиться, сначала остановите прокси, затем выберите другой режим и запустите снова.",
    ),
    "tunRootGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "Запуск не удаётся с ошибкой root: выдайте права суперпользователя заново в вашем root-менеджере.\nЧасть трафика обходит прокси: проверьте, что никакой другой инструмент не держит конфликтующий маршрут; strict-route в настройках TUN это ужесточает.\nУтечки IPv6: включите IPv6 в настройках или исключите маршруты IPv6 в настройках TUN.",
    ),
    "tunStackGvisorDesc": MessageLookupByLibrary.simpleMessage(
      "Пользовательский стек gVisor: полнофункциональный и хорошо изолированный.",
    ),
    "tunStackMipsDesc": MessageLookupByLibrary.simpleMessage(
      "Лёгкий пользовательский стек с низкими накладными расходами. Это вариант по умолчанию.",
    ),
    "tunStackMixedDesc": MessageLookupByLibrary.simpleMessage(
      "TCP через системный стек, UDP через gVisor.",
    ),
    "tunStackSystemDesc": MessageLookupByLibrary.simpleMessage(
      "Использовать сетевой стек, встроенный в операционную систему.",
    ),
    "tunStartFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось запустить TUN: виртуальный адаптер не создан, поэтому трафик не защищён TUN-прокси. Проверьте права администратора и настройки TUN и повторите; разверните исходное сообщение ниже, чтобы просмотреть или скопировать его.",
    ),
    "tunVirtualAddress": MessageLookupByLibrary.simpleMessage(
      "Адрес виртуального сетевого адаптера TUN",
    ),
    "tunnel": MessageLookupByLibrary.simpleMessage("Туннель"),
    "tunnelAddress": MessageLookupByLibrary.simpleMessage(
      "Адрес прослушивания",
    ),
    "tunnelAddressHint": MessageLookupByLibrary.simpleMessage(
      "Например: 127.0.0.1:6553",
    ),
    "tunnelDesc": MessageLookupByLibrary.simpleMessage(
      "Использовать туннель перенаправления трафика",
    ),
    "tunnelList": MessageLookupByLibrary.simpleMessage(
      "Список перенаправлений",
    ),
    "tunnelNetwork": MessageLookupByLibrary.simpleMessage("Сетевой протокол"),
    "tunnelNetworkHint": MessageLookupByLibrary.simpleMessage(
      "Например: tcp, udp",
    ),
    "tunnelProxy": MessageLookupByLibrary.simpleMessage("Имя прокси"),
    "tunnelProxyHint": MessageLookupByLibrary.simpleMessage(
      "Например: proxy (опционально)",
    ),
    "tunnelTarget": MessageLookupByLibrary.simpleMessage("Целевой адрес"),
    "tunnelTargetHint": MessageLookupByLibrary.simpleMessage(
      "Например: 114.114.114.114:53",
    ),
    "tvScanImport": MessageLookupByLibrary.simpleMessage(
      "Сканирование / Импорт по LAN",
    ),
    "tvScanImportDesc": MessageLookupByLibrary.simpleMessage(
      "Сканируйте QR или отправьте профиль на ТВ через LAN",
    ),
    "tvScanManualUrl": MessageLookupByLibrary.simpleMessage(
      "Или введите адрес в браузере телефона:",
    ),
    "tvScanNoNetwork": MessageLookupByLibrary.simpleMessage(
      "Доступная локальная сеть не найдена, проверьте Wi-Fi",
    ),
    "tvScanStep1": MessageLookupByLibrary.simpleMessage(
      "Убедитесь, что телефон и TV подключены к одной сети Wi-Fi",
    ),
    "tvScanStep2": MessageLookupByLibrary.simpleMessage(
      "Отсканируйте QR-код поддерживаемой камерой или браузером",
    ),
    "tvScanStep3": MessageLookupByLibrary.simpleMessage(
      "Вставьте URL подписки или загрузите конфигурацию на веб-странице и отправьте",
    ),
    "tvScanSuccess": MessageLookupByLibrary.simpleMessage(
      "Профиль получен, выполняется импорт...",
    ),
    "tvScanWaiting": MessageLookupByLibrary.simpleMessage(
      "Ожидание отправки профиля с телефона...",
    ),
    "twoColumns": MessageLookupByLibrary.simpleMessage("2 колонки"),
    "unableToUpdateCurrentProfileDesc": MessageLookupByLibrary.simpleMessage(
      "Не удалось обновить текущий профиль. Проверьте сеть и срок действия ссылки подписки, затем нажмите обновление ещё раз.",
    ),
    "unauthorized": MessageLookupByLibrary.simpleMessage("Не авторизован"),
    "undo": MessageLookupByLibrary.simpleMessage("Отменить"),
    "unifiedDelay": MessageLookupByLibrary.simpleMessage(
      "Унифицированная задержка",
    ),
    "unifiedDelayDesc": MessageLookupByLibrary.simpleMessage(
      "Убрать задержку рукопожатия и разбора",
    ),
    "unknown": MessageLookupByLibrary.simpleMessage("Неизвестно"),
    "unlockProxy": MessageLookupByLibrary.simpleMessage("Открепить"),
    "unlocked": MessageLookupByLibrary.simpleMessage("Завершено"),
    "unnamed": MessageLookupByLibrary.simpleMessage("Без имени"),
    "unpin": MessageLookupByLibrary.simpleMessage("Открепить"),
    "update": MessageLookupByLibrary.simpleMessage("Обновить"),
    "updateDownloadFailedReason": m147,
    "updateDownloading": MessageLookupByLibrary.simpleMessage(
      "Загрузка обновления",
    ),
    "updateInstallLaunchFailed": m148,
    "updatePartialSummary": m149,
    "updatePartialSummaryDetailed": m150,
    "updatePaused": MessageLookupByLibrary.simpleMessage("Приостановлено"),
    "updateTime": MessageLookupByLibrary.simpleMessage("Время обновления"),
    "updateUnverifiedDownloadAnyway": MessageLookupByLibrary.simpleMessage(
      "Всё равно скачать в браузере",
    ),
    "updateUnverifiedDownloadTitle": MessageLookupByLibrary.simpleMessage(
      "Непроверенная загрузка",
    ),
    "updateUnverifiedDownloadUnavailable": MessageLookupByLibrary.simpleMessage(
      "Не удалось показать предупреждение о непроверенной загрузке, поэтому страница загрузки не была открыта — чтобы не скачивать непроверенный файл без предупреждения. Позже проверьте обновления снова; если ошибка повторяется, возьмите пакет со страницы релизов GitHub самостоятельно и проверьте источник перед установкой.",
    ),
    "updateUnverifiedDownloadWarning": MessageLookupByLibrary.simpleMessage(
      "Приложение не смогло проверить этот релиз: отсутствует подписанный манифест контрольных сумм или дайджест пакета, необходимый для проверки внутри приложения, поэтому целостность файла нельзя проверить так, как при обновлении внутри приложения. При загрузке через браузер доверие к файлу опирается только на сайт GitHub и TLS-соединение — приложение не может гарантировать, что загруженный файл не был изменён. Если вы не полностью доверяете текущей сети или источнику, отмените загрузку и позже проверьте обновления снова. Если продолжить, откроется страница загрузки в браузере; перед установкой проверьте источник самостоятельно.",
    ),
    "updateVerifyFailed": MessageLookupByLibrary.simpleMessage(
      "Загруженный файл не прошёл проверку и был удалён. Скачайте его снова; если ошибка повторяется, возьмите пакет со страницы релизов GitHub.",
    ),
    "updateVerifying": MessageLookupByLibrary.simpleMessage(
      "Проверка загруженного файла",
    ),
    "upload": MessageLookupByLibrary.simpleMessage("Отправка"),
    "uploadSpeed": MessageLookupByLibrary.simpleMessage("Скорость отдачи"),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
    "urlDesc": MessageLookupByLibrary.simpleMessage("Получить профиль по URL"),
    "urlTip": m151,
    "usageExpiryLabel": MessageLookupByLibrary.simpleMessage("До"),
    "usageRemainingLabel": MessageLookupByLibrary.simpleMessage("Осталось"),
    "usageStyle": MessageLookupByLibrary.simpleMessage("Стиль трафика"),
    "usageStyleBar": MessageLookupByLibrary.simpleMessage("Полосы"),
    "usageStyleBarDesc": MessageLookupByLibrary.simpleMessage(
      "Показывать использование подписки в виде полосы прогресса.",
    ),
    "usageStyleConcentric": MessageLookupByLibrary.simpleMessage(
      "Концентрические кольца",
    ),
    "usageStyleConcentricDesc": MessageLookupByLibrary.simpleMessage(
      "Показывать использование подписки в виде концентрических колец.",
    ),
    "usageStyleRing": MessageLookupByLibrary.simpleMessage("Кольца"),
    "usageStyleRingDesc": MessageLookupByLibrary.simpleMessage(
      "Показывать использование подписки в виде одного кольца.",
    ),
    "usageTotalLabel": MessageLookupByLibrary.simpleMessage("Всего"),
    "usageUsedLabel": MessageLookupByLibrary.simpleMessage("Использовано"),
    "useGlobalScriptOverride": MessageLookupByLibrary.simpleMessage(
      "Скрипт для профилей",
    ),
    "useHosts": MessageLookupByLibrary.simpleMessage("Использовать hosts"),
    "useHostsDesc": MessageLookupByLibrary.simpleMessage(
      "Сначала проверять файл hosts",
    ),
    "useSystemHosts": MessageLookupByLibrary.simpleMessage(
      "Использовать системные hosts",
    ),
    "useSystemHostsDesc": MessageLookupByLibrary.simpleMessage(
      "Также применять системный файл hosts",
    ),
    "userAuth": MessageLookupByLibrary.simpleMessage(
      "Аутентификация пользователей",
    ),
    "userAuthEmpty": MessageLookupByLibrary.simpleMessage(
      "Пользователи аутентификации не настроены, подключение по LAN не требует учетных данных",
    ),
    "username": MessageLookupByLibrary.simpleMessage("Имя пользователя"),
    "usernameCannotContainColon": MessageLookupByLibrary.simpleMessage(
      "Имя пользователя не может содержать двоеточие",
    ),
    "value": MessageLookupByLibrary.simpleMessage("Значение"),
    "vibrantScheme": MessageLookupByLibrary.simpleMessage("Яркий"),
    "view": MessageLookupByLibrary.simpleMessage("Просмотр"),
    "viewDetailedIpData": MessageLookupByLibrary.simpleMessage(
      "Посмотреть подробные данные IP",
    ),
    "vpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "vpnDesc": MessageLookupByLibrary.simpleMessage("Настройки VPN"),
    "vpnEnableDesc": MessageLookupByLibrary.simpleMessage(
      "Маршрутизация через VpnService",
    ),
    "vpnStartFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось запустить VPN. Повторите через некоторое время; если повторяется, перезапустите приложение.",
    ),
    "vpnSystemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "По умолчанию вместе с VPN",
    ),
    "vpnSystemProxyGuideBody": MessageLookupByLibrary.simpleMessage(
      "На телефоне VPN и системный прокси, включённые вместе, — обычное значение по умолчанию, а не выбор одного из двух.\n\nVPN маршрутизирует трафик приложений в ядро. Системный прокси дополнительно добавляет к VPN HTTP-прокси (смешанный порт этого устройства), и приложения, читающие системный HTTP-прокси, передают запросы ядру через него; приложения могут его игнорировать — они всё равно идут через VPN. Выключение не отключает VPN: трафик по-прежнему следует VPN и правилам.\n\nТолько Android 10+. Когда VPN выключен, а системный прокси включён, VPN-служба без маршрутов объявляет прокси и не перехватывает трафик (значок VPN всё равно показывается): приложения, уважающие прокси, идут через ядро, остальные — напрямую. Изменение во время работы применяется после перезапуска.",
    ),
    "vpnSystemProxyGuideTitle": MessageLookupByLibrary.simpleMessage(
      "Системный прокси на Android",
    ),
    "vpnTip": MessageLookupByLibrary.simpleMessage(
      "Перезапустите VPN для применения изменений",
    ),
    "wakelock": MessageLookupByLibrary.simpleMessage("Блокировка сна"),
    "wakelockDescription": MessageLookupByLibrary.simpleMessage(
      "Эта функция не требует специальных разрешений, так как использует только блокировку пробуждения экрана, а не CPU. Приложение остаётся активным в фоне, экран не гаснет автоматически, что полезно в некоторых сценариях.",
    ),
    "wakelockToggleFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось переключить блокировку экрана; состояние не изменилось",
    ),
    "wanderingCubes": MessageLookupByLibrary.simpleMessage("Блуждающие кубы"),
    "wave": MessageLookupByLibrary.simpleMessage("Волна"),
    "waveSpinner": MessageLookupByLibrary.simpleMessage("Волновой спиннер"),
    "weakNetwork": MessageLookupByLibrary.simpleMessage(
      "Адаптация к слабой сети",
    ),
    "weakNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "Подстройка при слабом сигнале и переключениях: без разрывов, восстановление за секунды",
    ),
    "weakNetworkTierNormal": MessageLookupByLibrary.simpleMessage(
      "Сейчас: обычная сеть",
    ),
    "weakNetworkTierWeak": MessageLookupByLibrary.simpleMessage(
      "Сейчас: слабый сигнал / переключение — настроено, чтобы потоки не рвались",
    ),
    "weakNetworkUdpRestricted": MessageLookupByLibrary.simpleMessage(
      "Похоже, UDP в этой сети ограничен: UDP-узлы понижены в автогруппах; TCP-узлы работают стабильнее",
    ),
    "webDAVConfiguration": MessageLookupByLibrary.simpleMessage(
      "Настройки WebDAV",
    ),
    "whitelist": MessageLookupByLibrary.simpleMessage("Белый список"),
    "whitelistMode": MessageLookupByLibrary.simpleMessage(
      "Режим белого списка",
    ),
    "windowMaximize": MessageLookupByLibrary.simpleMessage("Развернуть окно"),
    "windowMinimize": MessageLookupByLibrary.simpleMessage("Свернуть окно"),
    "windowPin": MessageLookupByLibrary.simpleMessage("Закрепить окно поверх"),
    "windowRestore": MessageLookupByLibrary.simpleMessage("Восстановить окно"),
    "writeToSystem": MessageLookupByLibrary.simpleMessage("Записать в систему"),
    "writeToSystemDesc": MessageLookupByLibrary.simpleMessage(
      "Требуются права администратора",
    ),
    "xattrUnsupportedFallback": MessageLookupByLibrary.simpleMessage(
      "Файловая система не поддерживает file capabilities (xattr), выполнен откат на setuid",
    ),
    "years": m152,
    "zygiskEnhance": MessageLookupByLibrary.simpleMessage(
      "Улучшение DNS Zygisk",
    ),
    "zygiskEnhanceDesc": MessageLookupByLibrary.simpleMessage(
      "Разделять системный DNS по приложениям и изолировать кэши преобразователя. Нужны root и Zygisk Next (или встроенный Zygisk Magisk) с установленным модулем улучшения.",
    ),
    "zygiskGuideNotes": MessageLookupByLibrary.simpleMessage(
      "Улучшение живёт вне приложения (модуль Zygisk): удаление этого приложения его не удаляет, а его удаление не влияет на приложение. Изменение переключателя вступает в силу при следующем запуске прокси.",
    ),
    "zygiskGuidePrereq": MessageLookupByLibrary.simpleMessage(
      "Устройство с root-доступом, установленный Zygisk Next (или включённый Zygisk в Magisk), установленный и включённый модуль в стиле AsteriskEnhance, затем перезагрузка. Это приложение определяет конфигурацию; сам модуль устанавливается из вашего root-менеджера.",
    ),
    "zygiskGuideScenes": MessageLookupByLibrary.simpleMessage(
      "Используйте его, когда системный DNS утекает или приложения обходят DNS прокси: улучшение маршрутизирует системный преобразователь по приложениям и держит кэш преобразователя каждого приложения отдельно, поэтому разрешение имён следует тому же разделению, что и трафик.",
    ),
    "zygiskGuideSteps": MessageLookupByLibrary.simpleMessage(
      "1. Установите Zygisk Next и модуль улучшения в вашем root-менеджере, включите оба и перезагрузитесь.\n2. Вернувшись сюда, откройте «Настройки» и включите улучшение DNS Zygisk; строка состояния должна показать, что Zygisk обнаружен.\n3. Выберите root-режим работы (TPROXY, TUN2SOCKS или BPF2SOCKS) и запустите прокси.",
    ),
    "zygiskGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "В состоянии указано «не обнаружен»: модуль не установлен/не включён или устройство не перезагружалось после установки — перезагрузитесь и проверьте снова.\nУлучшение включено, но DNS не изменился: оно применяется только к root-режимам, перечисленным в шаге 3; режим VPN и TUN (Root) управляют DNS сами.\nПриложение теряет сеть при включённом улучшении: выключите улучшение для этого приложения в списке приложений модуля или отключите улучшение полностью.",
    ),
    "zygiskStatusMissing": MessageLookupByLibrary.simpleMessage(
      "Zygisk не обнаружен",
    ),
    "zygiskStatusOk": MessageLookupByLibrary.simpleMessage("Zygisk обнаружен"),
  };
}
