// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a ja locale. All the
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
  String get localeName => 'ja';

  static String m0(log) => "Angela Mihomo(Mihomo)のログを分析:${log}";

  static String m1(error) => "自動バックアップに失敗しました：${error}";

  static String m2(mode) => "全体の既定を使う（現在：${mode}）";

  static String m3(count) => "重複のためスキップ（${count}）";

  static String m4(count) => "認識できずスキップ（${count}）";

  static String m5(count) => "追加されます（${count}）";

  static String m6(count, rejected) =>
      "${count} 件をインポート、${rejected} 件は認識できませんでした";

  static String m7(count) =>
      "リマインダー：${count} 件のルールが海外トラフィックを直接送る可能性があります。どうするかはあなた次第です。";

  static String m8(count) => "ルーティンググループ ${count} 件";

  static String m9(version) => "バージョン ${version}";

  static String m10(rule, target) => "あなたのルールにマッチ：${rule} -> ${target}";

  static String m11(count) =>
      "他に ${count} 件のルールはカーネルデータ（GEOIP/ルールセット）が必要です。ここでは推測しません";

  static String m12(count) =>
      "モードは元の購読どおりに戻り、ここのルール ${count} 件は消去されます。変更履歴から取り消せます。";

  static String m13(count) =>
      "あなたのルーティングルール ${count} 件が適用されませんでした（宛先またはルールセットが存在しません）";

  static String m14(count) => "購読ルール ${count} 件";

  static String m15(count) => "解析できないノード ${count} 件を除外しました";

  static String m16(count) => "${count} 件失敗";

  static String m17(message) => "前回の生成に失敗：${message}";

  static String m18(count) => "統合できるサブスクリプションは最大 ${count} 個です";

  static String m19(count) => "${count} ノード";

  static String m20(proxies, duplicates, time) =>
      "${proxies} ノード · 重複 ${duplicates} 件を削除 · ${time}";

  static String m21(count) => "${count} 個のプロファイルを統合";

  static String m22(time) => "${time} 更新";

  static String m23(age) => "確認: ${age}";

  static String m24(value) => "平均 ${value}";

  static String m25(count) => "${Intl.plural(count, other: '日')}";

  static String m26(size, count, nodes) =>
      "${size} · ${count} 件 · ${nodes} ノード";

  static String m27(label) =>
      "このプロファイルは「${label}」に統合されています。削除すると統合サブスクリプションから外れます。";

  static String m28(label) => "選択した ${label} を削除しますか？";

  static String m29(label) => "選択した ${label} を削除しますか？";

  static String m30(reason) => "Fake-IP · ${reason}：実 IP を返します";

  static String m31(reason, range) =>
      "Fake-IP · ${reason}：${range} の仮想アドレスを返します";

  static String m32(ips) => "Hosts に一致：${ips} を返します";

  static String m33(outbound) => "最終出口は「${outbound}」、ノードがドメインを解決";

  static String m34(outbound) => "最終出口は「${outbound}」、ノードがドメインを解決（Hosts は無効）";

  static String m35(label) => "${label} は必須項目です";

  static String m36(label) => "${label} はすでに存在します";

  static String m37(name) => "前置 ${name} が存在しないため直接接続します";

  static String m38(label) => "${label} を更新しました";

  static String m39(count) => "${count} ノード";

  static String m40(latin, sign) => "${latin} · ${sign}の守護神";

  static String m41(dimension, points) => "${dimension} −${points}";

  static String m42(grade) => "グレード ${grade}";

  static String m43(unlocked, limited, blocked, failed) =>
      "解除 ${unlocked} · 制限 ${limited} · ブロック ${blocked} · 失敗 ${failed}";

  static String m44(count) => "${count} 回のテスト";

  static String m45(scored, total) => "評価済み ${scored} / ${total}";

  static String m46(count) => "${Intl.plural(count, other: '${count} 回')}";

  static String m47(count) => "${Intl.plural(count, other: '時間')}";

  static String m48(count) => "${count} 個のアイコン";

  static String m49(inbound, user) => "${inbound}（ユーザー ${user}）";

  static String m50(score) =>
      "Scamalytics はこの IP の Web トラフィックを直接観測しています。スコア ${score} は、そのうち不正が疑われるトラフィックの割合を示します。";

  static String m51(score, isp) =>
      "Scamalytics はこの IP の Web トラフィックを直接観測できません。スコア ${score} は ${isp} が運用する IP 全体のリスクから推定されています。";

  static String m52(port) => "ポート ${port} は使用中です。別のポートを指定してください";

  static String m53(code) => "サーバーがテストを拒否しました（エラー ${code}）";

  static String m54(lost, total) => "${lost}/${total} パケット";

  static String m55(name) => "スキャン済み：${name}";

  static String m56(value) => "${value} 秒";

  static String m57(port) => "ポート ${port} で待機中";

  static String m58(count) => "${count} ストリーム";

  static String m59(count) => "${count}";

  static String m60(count) => "${count} バイト";

  static String m61(address) => "${address} から";

  static String m62(count) => "最新 ${count} 件のみ表示。結果をコピーすると全件を確認できます";

  static String m63(min, avg, max, jitter) =>
      "往復時間：最短 ${min} / 平均 ${avg} / 最長 ${max} / ジッター ${jitter} ms";

  static String m64(target) => "${target} の Ping 統計";

  static String m65(sent, received, lost, loss) =>
      "送信 ${sent}、受信 ${received}、損失 ${lost}（${loss}% 損失）";

  static String m66(level) => "${level}モードはネットワークのデバッグ向けです。普段はオフにすることをおすすめします";

  static String m67(version) => "内蔵 ${version}";

  static String m68(enabled, total) => "${total} 件中 ${enabled} 件が有効";

  static String m69(done, total, unlocked) =>
      "${done}/${total} 検査済み · 利用可 ${unlocked}";

  static String m70(size) => "${size} を解放しました";

  static String m71(index) => "統合サブスクリプション${index}";

  static String m72(count) => "${Intl.plural(count, other: '分')}";

  static String m73(error) => "ルールモード／システム明示設定の適用状態が不明です：${error}";

  static String m74(count) => "${Intl.plural(count, other: 'ヶ月')}";

  static String m75(count) => "${count} 件";

  static String m76(ip) => "${ip} で一致";

  static String m77(count) => "新しいログ ${count} 件";

  static String m78(added, skipped) => "${added} 件追加、${skipped} 件スキップ";

  static String m79(count) => "無効なノード ${count} 個をスキップしました";

  static String m80(prefix) => "ノードの接頭辞：${prefix}";

  static String m81(label) => "${label} はありません";

  static String m82(min, max) => "${min}～${max} の整数を入力してください";

  static String m83(label) => "${label} は数値である必要があります";

  static String m84(label) => "${label} のみ表示";

  static String m85(label) => "${label} は1024〜49151の範囲で指定してください（0で無効）";

  static String m86(name, reason) =>
      "プロファイル${name}の自動更新に失敗しました。理由：${reason}。対処法：スマートフォンのネットワークでウェブページが開けること、サブスクリプションリンクの有効期限が切れていないこと（提供元に確認）を確認してください。急ぐ場合はこのプロファイルの更新ボタンを押して手動で更新できます。";

  static String m87(count) => "さらに${count}件のプロファイルも更新に失敗しました。";

  static String m88(statusCode) =>
      "プロファイルのインポートに失敗しました。通信状態を確認するかURLをリセットしてください ( HTTPエラーコード: ${statusCode} )";

  static String m89(reason) =>
      "プロファイルを切り替えできず、現在のプロファイルは変更されていません。理由：${reason}。対処法：このプロファイルを再インポートしてから切り替えてください。サブスクリプションの場合は先に最新内容へ更新してください。それでも失敗する場合は、この表示のスクリーンショットを送ってください。";

  static String m90(reason) =>
      "新しいプロファイルに切り替えできず、前のプロファイルに戻しました。理由：${reason}。対処法：このプロファイルを再インポートしてから切り替えてください。サブスクリプションの場合は先に最新内容へ更新してください。それでも失敗する場合は、この表示のスクリーンショットを送ってください。";

  static String m91(changed, unchanged, skipped) =>
      "購読の同期が完了しました：更新 ${changed} 件、最新 ${unchanged} 件、スキップ ${skipped} 件";

  static String m92(changed, unchanged, skipped, failed) =>
      "購読の同期が完了しました：更新 ${changed} 件、最新 ${unchanged} 件、スキップ ${skipped} 件、失敗 ${failed} 件";

  static String m93(name, reason) =>
      "プロファイル${name}の更新に失敗しました。理由：${reason}。対処法：スマートフォンのネットワークでウェブページが開けること、サブスクリプションリンクの有効期限が切れていないこと（提供元に確認）を確認し、このプロファイルの更新ボタンを押して再試行してください。";

  static String m94(name) =>
      "${name} は署名バンドルのルールセットです。アップロード内容は使われず、署名版が有効なままです";

  static String m95(name) => "${name} を読み込みました";

  static String m96(name) => "${name} を更新しました";

  static String m97(name) => "${name} はすでに最新です";

  static String m98(count) => "${count} 件のプロバイダー";

  static String m99(count) => "プロバイダーを更新しました（${count} 件）";

  static String m100(count) => "プロキシセットを更新しました（${count} 件）";

  static String m101(count) => "ルールセットを更新しました（${count} 件）";

  static String m102(changed, verified) =>
      "プロバイダー ${changed} 件を更新、${verified} 件は最新を確認";

  static String m103(changed, verified) =>
      "プロキシセット ${changed} 件を更新、${verified} 件は最新を確認";

  static String m104(changed, verified) =>
      "ルールセット ${changed} 件を更新、${verified} 件は最新を確認";

  static String m105(count) => "プロバイダー ${count} 件を確認、すべて最新です";

  static String m106(count) => "プロキシセット ${count} 件を確認、すべて最新です";

  static String m107(count) => "ルールセット ${count} 件を確認、すべて最新です";

  static String m108(terms) =>
      "Cloudflare に新しい WARP デバイスを登録します。続行すると${terms}に同意したものとみなされます。";

  static String m109(size) => "バックアップをダウンロードしています（${size}）…";

  static String m110(count) => "${count} 件を追加";

  static String m111(count) => "${count} 件を削除";

  static String m112(index, time) => "ルール #${index} で解決 · ${time} ms";

  static String m113(ips) => "Hosts に一致: ${ips}";

  static String m114(total, index) => "全 ${total} 件中 #${index} に一致";

  static String m115(total) => "全 ${total} 件のルール";

  static String m116(count) => "${count} 件のルール";

  static String m117(count, group) => "${count} 件のルール、${group} グループに含まれています";

  static String m118(rule) =>
      "${rule}\n\nこのプロファイルの追加ルールの先頭に入り（上書きオン）、すぐ適用されます。他は変わりません。";

  static String m119(name) =>
      "読み込みに失敗しました：プロファイルがルールセット「${name}」を参照していますが、最終設定にそのルールセットがないため、カーネルが読み込めません。対処法：① この参照がサブスクリプション自体に含まれている場合は、提供元に rule-providers セクションを完全に含む設定を求めるか、別の完全なプロファイルをインポートしてください。② DNS 設定に残った参照の可能性もあります——「詳細 → カーネル設定 → DNS」で fake-ip-filter と nameserver-policy を確認し、「${name}」を含む項目を削除して再試行してください。";

  static String m120(count) => "ルール ${count} 件を確認";

  static String m121(count) => "${count} 件を削除";

  static String m122(count) => "${count} 件選択中";

  static String m123(reason) =>
      "サービスの開始または停止に失敗しました。理由：${reason}。対処法：理由にポートが使用中とある場合は、そのポートを使う他のプロキシアプリを閉じるか、「詳細 → カーネル設定 → 一般」で別のポートに変更して再試行してください。理由がプロファイルに関する場合は、正常にインポートできるプロファイルに切り替えてください。それでも失敗する場合は、アプリを完全に終了して開き直してください。";

  static String m124(count) => "マルチは ${count} 本の並列接続で帯域を使い切ります";

  static String m125(provider) =>
      "アウトバウンドが ${provider} の速度テストをブロックしている可能性があります。測定元またはアウトバウンドを変更してください。";

  static String m126(protocol, fallback) =>
      "${protocol} が利用できないため ${fallback} に切り替えました";

  static String m127(count) => "${count} 接続";

  static String m128(provider) => "${provider} に切り替え";

  static String m129(size) => "${size} を解放しました";

  static String m130(error) => "これらの設定が現在のプロファイルに適用されたか確認できませんでした：${error}";

  static String m131(error) => "Tailscale 設定を適用できませんでした：${error}";

  static String m132(name) =>
      "出口が有効です：インターネット通信は ${name} 経由です。プロキシルーティングは一時停止し、LAN は直接のままです。「なし」を選ぶとプロキシルーティングに戻ります";

  static String m133(name) =>
      "出口 ${name} を選択済み、未検証：任意のウェブページを開いてください。出口経由が確認できるとここに「出口有効」と表示されます。";

  static String m134(name) => "空欄＝自動（${name}）。そのままで構いません。";

  static String m135(days) =>
      "このデバイスのキーは ${days} 日後に期限切れになり、切断されます。管理コンソールでこのデバイスのキー期限を無効にするか、期限前に再ログインしてください。";

  static String m136(detail) => "直近の接続試行が失敗しました: ${detail}";

  static String m137(front) => "Tailscale 自身の接続は現在次を経由しています: ${front}";

  static String m138(error) => "ログアウトできませんでした：${error}";

  static String m139(suffix) => "MagicDNS 名は .${suffix} で終わります";

  static String m140(count) => "オフライン ${count}";

  static String m141(count) => "オンライン ${count}";

  static String m142(region, ms) => "DERP ${region} 経由 - ${ms} ms";

  static String m143(ms) => "直接 - ${ms} ms";

  static String m144(ms) => "peer リレー経由 - ${ms} ms";

  static String m145(ip) => "このデバイス：${ip}";

  static String m146(count) => "サブネットルート ${count} 件";

  static String m147(reason) =>
      "アップデートのダウンロードに失敗しました。理由：${reason}。対処：ネットワークを確認し、「アップデートを確認」から再試行してください。繰り返し失敗する場合は、GitHub のリリースページからパッケージをダウンロードしてください。";

  static String m148(reason) =>
      "インストーラーを起動できませんでした。理由：${reason}。対処：アプリのキャッシュフォルダーからダウンロードしたファイルを自分で開くか、GitHub のリリースページからパッケージをダウンロードして手動でインストールしてください。";

  static String m149(success, failed) => "更新完了：成功 ${success} 件、失敗 ${failed} 件";

  static String m150(changed, verified, failed) =>
      "更新完了：更新 ${changed} 件、最新確認 ${verified} 件、失敗 ${failed} 件";

  static String m151(label) => "${label} は有効なURLである必要があります";

  static String m152(count) => "${Intl.plural(count, other: '年')}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("アプリについて"),
    "accessControl": MessageLookupByLibrary.simpleMessage("アクセス制御"),
    "accessControlAllowDesc": MessageLookupByLibrary.simpleMessage(
      "選択したアプリのみVPN経由で通信",
    ),
    "accessControlDesc": MessageLookupByLibrary.simpleMessage("アプリのアクセスリスト設定"),
    "accessControlNotAllowDesc": MessageLookupByLibrary.simpleMessage(
      "選択したアプリをVPN対象外に設定",
    ),
    "accessGuideAppListBody": MessageLookupByLibrary.simpleMessage(
      "前の画面のアプリ一覧を作るため、このアプリは Android の QUERY_ALL_PACKAGES 権限を宣言し、このデバイスにインストールされたアプリを列挙できます——取得するのは名前とパッケージ名だけで、それ以外はありません。この能力がなければアプリ別ルーティングは成り立ちません：まずどのアプリがあるか分からなければ選択できず、コアも各接続を発信元のアプリに対応づける必要があります。インストール済みアプリの一覧はこのデバイス上でのみ読み取って使用し、この機能のためだけに使います。アップロード、共有、バックアップやログへの書き込みは一切しません。",
    ),
    "accessGuideAppListTitle": MessageLookupByLibrary.simpleMessage(
      "このアプリがインストール済みアプリを見られる理由",
    ),
    "accessGuideTitle": MessageLookupByLibrary.simpleMessage("アプリ別ルーティングの説明"),
    "accessGuideWhatBody": MessageLookupByLibrary.simpleMessage(
      "アプリ別ルーティングでは、アプリごとに、そのトラフィックをプロキシ経由にするか直接接続にするか選べます。「アプリのアクセス制御」をオンにし、モード（許可リスト：選択したアプリだけが VPN トンネルを使う／ブロックリスト：選択したアプリ以外すべて）を選んで、アプリにチェックを入れてください。選択しなかったアプリはモードの既定どおりに動作します。 VPN が既に動作している場合、スイッチ・モード・リストの変更は再接続して初めて有効になります。ページに再接続ボタン付きの案内が表示されます。",
    ),
    "accessGuideWhatTitle": MessageLookupByLibrary.simpleMessage(
      "アプリ別ルーティングとは？",
    ),
    "accessPendingReconnect": MessageLookupByLibrary.simpleMessage(
      "変更は再接続後に有効になります",
    ),
    "accessReconnectNow": MessageLookupByLibrary.simpleMessage("今すぐ再接続"),
    "account": MessageLookupByLibrary.simpleMessage("アカウント"),
    "action": MessageLookupByLibrary.simpleMessage("操作"),
    "action_mode": MessageLookupByLibrary.simpleMessage("モード切替"),
    "action_proxy": MessageLookupByLibrary.simpleMessage("システムプロキシ"),
    "action_start": MessageLookupByLibrary.simpleMessage("開始 / 停止"),
    "action_tun": MessageLookupByLibrary.simpleMessage("仮想NIC (TUN)"),
    "action_view": MessageLookupByLibrary.simpleMessage("表示 / 非表示"),
    "activeGoroutines": MessageLookupByLibrary.simpleMessage("ゴルーチン数"),
    "add": MessageLookupByLibrary.simpleMessage("追加"),
    "addBundleMember": MessageLookupByLibrary.simpleMessage("メンバーを追加"),
    "addNode": MessageLookupByLibrary.simpleMessage("ノードを追加"),
    "addNodeDesc": MessageLookupByLibrary.simpleMessage("クリップボード・QR・ファイル・手動"),
    "addProfile": MessageLookupByLibrary.simpleMessage("プロファイル追加"),
    "addRegion": MessageLookupByLibrary.simpleMessage("地域を追加"),
    "addRoute": MessageLookupByLibrary.simpleMessage("振り分け管理"),
    "addRule": MessageLookupByLibrary.simpleMessage("ルール追加"),
    "addRuleFromConnection": MessageLookupByLibrary.simpleMessage(
      "この宛先にルールを追加",
    ),
    "addRuleSet": MessageLookupByLibrary.simpleMessage("ルールセットを追加"),
    "addTunnel": MessageLookupByLibrary.simpleMessage("転送追加"),
    "addUser": MessageLookupByLibrary.simpleMessage("ユーザーを追加"),
    "addedOriginRules": MessageLookupByLibrary.simpleMessage("元のルールに追加"),
    "address": MessageLookupByLibrary.simpleMessage("アドレス"),
    "addressHelp": MessageLookupByLibrary.simpleMessage("WebDAVサーバーアドレス"),
    "addressTip": MessageLookupByLibrary.simpleMessage(
      "http:// または https:// で始まる完全な WebDAV アドレスを入力してください。",
    ),
    "adminAutoLaunch": MessageLookupByLibrary.simpleMessage("管理者権限で自動起動"),
    "adminAutoLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "管理者モードでOS起動時に自動開始",
    ),
    "advancedSettings": MessageLookupByLibrary.simpleMessage("高度な設定"),
    "ageCipherText": MessageLookupByLibrary.simpleMessage(
      "暗号文（-----BEGIN AGE ENCRYPTED FILE-----）",
    ),
    "ageDecryptFailed": MessageLookupByLibrary.simpleMessage(
      "復号に失敗しました。秘密鍵がこのデータに対応し、完全であることを確認してから再試行してください。",
    ),
    "ageEncryptFailed": MessageLookupByLibrary.simpleMessage(
      "暗号化に失敗しました。各受信者の公開鍵が完全で有効であることを確認してから再試行してください。",
    ),
    "ageFileTooLarge": MessageLookupByLibrary.simpleMessage(
      "ファイルが大きすぎます（最大 8 MB）",
    ),
    "ageGenerateKeyPair": MessageLookupByLibrary.simpleMessage("新しい鍵ペア"),
    "ageInputRequired": MessageLookupByLibrary.simpleMessage(
      "内容を入力するかファイルを選択してください",
    ),
    "ageKeyGenerateTitle": MessageLookupByLibrary.simpleMessage("Age Key 生成"),
    "ageKeyHybridTip": MessageLookupByLibrary.simpleMessage(
      "耐量子ハイブリッド鍵です。より安全ですが、公開鍵が長く、age v1.3 以降が必要です。",
    ),
    "ageKeyPairGeneratedSuccess": MessageLookupByLibrary.simpleMessage(
      "X25519鍵ペアを生成しました。大切に保管してください",
    ),
    "ageKeyType": MessageLookupByLibrary.simpleMessage("鍵の種類"),
    "ageNotEncrypted": MessageLookupByLibrary.simpleMessage("Age 暗号化形式ではありません"),
    "ageOutput": MessageLookupByLibrary.simpleMessage("結果"),
    "agePlainText": MessageLookupByLibrary.simpleMessage("平文"),
    "agePrivateKeyLabel": MessageLookupByLibrary.simpleMessage("Age 秘密鍵"),
    "agePrivateKeyRequired": MessageLookupByLibrary.simpleMessage(
      "正しいAge秘密鍵を先に入力してください",
    ),
    "agePublicKeyLabel": MessageLookupByLibrary.simpleMessage("Age 公開鍵"),
    "ageRecipientRequired": MessageLookupByLibrary.simpleMessage(
      "受信者の公開鍵を 1 つ以上入力してください",
    ),
    "ageRecipients": MessageLookupByLibrary.simpleMessage("受信者の公開鍵"),
    "ageRecipientsHint": MessageLookupByLibrary.simpleMessage(
      "複数可、1 行に 1 つの age1… 鍵",
    ),
    "ageSecretKeyInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "有効な Age 秘密鍵を入力してください (AGE-SECRET-KEY- で始まる必要があります)",
    ),
    "ageSecretKeyOptional": MessageLookupByLibrary.simpleMessage("Age 秘密鍵（任意）"),
    "ageTabDecrypt": MessageLookupByLibrary.simpleMessage("復号"),
    "ageTabEncrypt": MessageLookupByLibrary.simpleMessage("暗号化"),
    "ageTabKeys": MessageLookupByLibrary.simpleMessage("鍵"),
    "ageTool": MessageLookupByLibrary.simpleMessage("Age 暗号化・復号"),
    "ageToolDesc": MessageLookupByLibrary.simpleMessage(
      "Age の鍵を作り、テキストや設定を選んだ相手向けに暗号化したり、受け取ったものを復号したりできます",
    ),
    "ageToolDescShort": MessageLookupByLibrary.simpleMessage(
      "鍵を生成しテキストや設定を暗号化",
    ),
    "ageToolTip": MessageLookupByLibrary.simpleMessage(
      "すべて端末内で処理され、秘密鍵は保存・送信されません。",
    ),
    "ageUseForEncrypt": MessageLookupByLibrary.simpleMessage("暗号化に使用"),
    "ageUseProfileKey": MessageLookupByLibrary.simpleMessage("現在の設定の秘密鍵を使用"),
    "ago": MessageLookupByLibrary.simpleMessage("前"),
    "agree": MessageLookupByLibrary.simpleMessage("同意する"),
    "allApps": MessageLookupByLibrary.simpleMessage("すべてのアプリ"),
    "allocatedMemory": MessageLookupByLibrary.simpleMessage("割当済"),
    "allowBypass": MessageLookupByLibrary.simpleMessage("VPN迂回を許可"),
    "allowBypassDesc": MessageLookupByLibrary.simpleMessage("特定アプリのVPN迂回接続を許可"),
    "allowDirectQuic": MessageLookupByLibrary.simpleMessage("直接QUICを許可"),
    "allowDirectQuicDesc": MessageLookupByLibrary.simpleMessage(
      "直接 QUIC は許可、プロキシ QUIC のみ遮断",
    ),
    "allowLan": MessageLookupByLibrary.simpleMessage("LAN共有"),
    "allowLanDesc": MessageLookupByLibrary.simpleMessage("LAN経由でのプロキシ接続を許可"),
    "alreadyInWhitelist": MessageLookupByLibrary.simpleMessage(
      "すでに最適化除外リストに登録されています",
    ),
    "alwaysShowTitleBar": MessageLookupByLibrary.simpleMessage("タイトルボタン"),
    "alwaysShowTitleBarDesc": MessageLookupByLibrary.simpleMessage(
      "右上タイトルバーのボタンを常に表示",
    ),
    "analyzeLogPrompt": m0,
    "app": MessageLookupByLibrary.simpleMessage("アプリ"),
    "appAccessControl": MessageLookupByLibrary.simpleMessage("アプリのアクセス制御"),
    "appAccessControlDesc": MessageLookupByLibrary.simpleMessage(
      "アプリごとにプロキシ経由か直接接続かを指定します",
    ),
    "appDesc": MessageLookupByLibrary.simpleMessage("アプリ設定を管理"),
    "appearancePreview": MessageLookupByLibrary.simpleMessage("外観プレビュー"),
    "application": MessageLookupByLibrary.simpleMessage("アプリケーション"),
    "applicationDesc": MessageLookupByLibrary.simpleMessage("アプリ設定の変更"),
    "applyManaged": MessageLookupByLibrary.simpleMessage("マネージド設定に適用"),
    "applyManagedDesc": MessageLookupByLibrary.simpleMessage(
      "マネージドモードのすべての設定に同時に適用されます",
    ),
    "authorized": MessageLookupByLibrary.simpleMessage("認証済み"),
    "auto": MessageLookupByLibrary.simpleMessage("自動"),
    "autoBackup": MessageLookupByLibrary.simpleMessage("自動バックアップ"),
    "autoBackupDesc": MessageLookupByLibrary.simpleMessage(
      "プロファイル変更時に自動バックアップ",
    ),
    "autoBackupFailed": m1,
    "autoBackupNeedsPassword": MessageLookupByLibrary.simpleMessage(
      "自動バックアップをスキップしました：先にバックアップパスワードを設定してください（未暗号化アップロードはブロックされます）",
    ),
    "autoBackupSuccess": MessageLookupByLibrary.simpleMessage(
      "WebDAV に自動バックアップしました",
    ),
    "autoCheckUpdate": MessageLookupByLibrary.simpleMessage("自動更新確認"),
    "autoCheckUpdateDesc": MessageLookupByLibrary.simpleMessage(
      "起動時にアップデートを自動確認",
    ),
    "autoCloseConnections": MessageLookupByLibrary.simpleMessage("接続の自動切断"),
    "autoCloseConnectionsDesc": MessageLookupByLibrary.simpleMessage(
      "ノード切り替え時に既存接続を自動切断",
    ),
    "autoLaunch": MessageLookupByLibrary.simpleMessage("自動起動"),
    "autoLaunchDesc": MessageLookupByLibrary.simpleMessage("OS起動時にアプリを自動開始"),
    "autoLaunchFailed": MessageLookupByLibrary.simpleMessage(
      "自動起動の設定が反映されず、実際の状態に戻しました",
    ),
    "autoLaunchStaleFailed": MessageLookupByLibrary.simpleMessage(
      "自動起動タスクが古いパスを指したままで自動修復できませんでした。設定で自動起動を切り替えて許可してください",
    ),
    "autoRun": MessageLookupByLibrary.simpleMessage("自動接続"),
    "autoRunDesc": MessageLookupByLibrary.simpleMessage("アプリ起動時に自動でプロキシに接続"),
    "autoScroll": MessageLookupByLibrary.simpleMessage("自動スクロール"),
    "autoSetSystemDns": MessageLookupByLibrary.simpleMessage("システムDNSを自動設定"),
    "autoStickyHeader": MessageLookupByLibrary.simpleMessage("展開を固定"),
    "autoUpdate": MessageLookupByLibrary.simpleMessage("自動更新"),
    "autoUpdateDesc": MessageLookupByLibrary.simpleMessage("設定間隔で自動更新"),
    "autoUpdateInterval": MessageLookupByLibrary.simpleMessage("自動更新間隔（分）"),
    "autonomousActivateCustom": MessageLookupByLibrary.simpleMessage(
      "カスタムに切り替え",
    ),
    "autonomousAddRule": MessageLookupByLibrary.simpleMessage("ルールを追加"),
    "autonomousBaseMode": MessageLookupByLibrary.simpleMessage("ベースモード"),
    "autonomousBundleLocked": MessageLookupByLibrary.simpleMessage(
      "バンドルのマネージド振り分けは組み込み済みです。その上にカスタムルールを重ねられます",
    ),
    "autonomousCategoryScope": MessageLookupByLibrary.simpleMessage("適用範囲"),
    "autonomousCategoryTools": MessageLookupByLibrary.simpleMessage(
      "インポートとエクスポート",
    ),
    "autonomousConditionDomain": MessageLookupByLibrary.simpleMessage("ドメイン"),
    "autonomousConditionDomainKeyword": MessageLookupByLibrary.simpleMessage(
      "ドメインキーワード",
    ),
    "autonomousConditionDomainRegex": MessageLookupByLibrary.simpleMessage(
      "ドメイン正規表現",
    ),
    "autonomousConditionDomainSuffix": MessageLookupByLibrary.simpleMessage(
      "ドメイン接尾辞",
    ),
    "autonomousConditionGeoip": MessageLookupByLibrary.simpleMessage(
      "国・地域（GEOIP）",
    ),
    "autonomousConditionGeosite": MessageLookupByLibrary.simpleMessage(
      "サイト分類（GEOSITE）",
    ),
    "autonomousConditionIpCidr": MessageLookupByLibrary.simpleMessage(
      "IP 範囲（CIDR）",
    ),
    "autonomousConditionIpCidr6": MessageLookupByLibrary.simpleMessage(
      "IPv6範囲 (CIDR)",
    ),
    "autonomousConditionNetwork": MessageLookupByLibrary.simpleMessage(
      "ネットワーク（tcp/udp）",
    ),
    "autonomousConditionPackage": MessageLookupByLibrary.simpleMessage(
      "アプリのパッケージ名",
    ),
    "autonomousConditionPort": MessageLookupByLibrary.simpleMessage("ポート"),
    "autonomousConditionProcess": MessageLookupByLibrary.simpleMessage(
      "アプリ／プロセス",
    ),
    "autonomousConditionRuleSet": MessageLookupByLibrary.simpleMessage(
      "ルールセット",
    ),
    "autonomousCurrentEffective": MessageLookupByLibrary.simpleMessage("現在有効"),
    "autonomousCustom": MessageLookupByLibrary.simpleMessage("カスタム振り分け"),
    "autonomousCustomDesc": MessageLookupByLibrary.simpleMessage(
      "あなたのルールが先、残りはベースモードに従います",
    ),
    "autonomousDiversionAction": MessageLookupByLibrary.simpleMessage("行き先"),
    "autonomousDiversionActionCurrent": MessageLookupByLibrary.simpleMessage(
      "現在の選択",
    ),
    "autonomousDiversionActionGroup": MessageLookupByLibrary.simpleMessage(
      "指定グループ",
    ),
    "autonomousDiversionActionProxy": MessageLookupByLibrary.simpleMessage(
      "プロキシ",
    ),
    "autonomousDiversionAddCondition": MessageLookupByLibrary.simpleMessage(
      "条件を追加",
    ),
    "autonomousDiversionConditions": MessageLookupByLibrary.simpleMessage("条件"),
    "autonomousDiversionGroupAdd": MessageLookupByLibrary.simpleMessage(
      "ルーティンググループを追加",
    ),
    "autonomousDiversionGroupEdit": MessageLookupByLibrary.simpleMessage(
      "ルーティンググループを編集",
    ),
    "autonomousDiversionGroupEmpty": MessageLookupByLibrary.simpleMessage(
      "ルーティンググループはまだありません。追加すると一群の通信をまとめて送れます。",
    ),
    "autonomousDiversionGroupName": MessageLookupByLibrary.simpleMessage(
      "グループ名",
    ),
    "autonomousDiversionGroups": MessageLookupByLibrary.simpleMessage(
      "ルーティンググループ",
    ),
    "autonomousDiversionGroupsDesc": MessageLookupByLibrary.simpleMessage(
      "条件のまとまりに行き先を1つ。順番が優先順位です。",
    ),
    "autonomousDiversionHidden": MessageLookupByLibrary.simpleMessage(
      "プロキシページで非表示",
    ),
    "autonomousDiversionInvalid": MessageLookupByLibrary.simpleMessage(
      "名前、条件を少なくとも1つ、行き先を入力してください。",
    ),
    "autonomousDiversionLogic": MessageLookupByLibrary.simpleMessage("条件の関係"),
    "autonomousDiversionLogicAnd": MessageLookupByLibrary.simpleMessage(
      "すべて一致（AND）",
    ),
    "autonomousDiversionLogicOr": MessageLookupByLibrary.simpleMessage(
      "いずれか一致（OR）",
    ),
    "autonomousDiversionTargetGroup": MessageLookupByLibrary.simpleMessage(
      "指定グループ名",
    ),
    "autonomousDragToReorder": MessageLookupByLibrary.simpleMessage(
      "ドラッグで並び替え",
    ),
    "autonomousDuplicateRule": MessageLookupByLibrary.simpleMessage(
      "同じルールが既にあります",
    ),
    "autonomousEditRule": MessageLookupByLibrary.simpleMessage("ルールを編集"),
    "autonomousExport": MessageLookupByLibrary.simpleMessage("ルールをエクスポート"),
    "autonomousExported": MessageLookupByLibrary.simpleMessage(
      "クリップボードにコピーしました",
    ),
    "autonomousFollowGlobal": MessageLookupByLibrary.simpleMessage("全体に従う"),
    "autonomousFollowGlobalDesc": m2,
    "autonomousFromGlobal": MessageLookupByLibrary.simpleMessage("全体の既定から"),
    "autonomousGenerateRule": MessageLookupByLibrary.simpleMessage(
      "ルーティングルールを作成",
    ),
    "autonomousGenerateRuleDesc": MessageLookupByLibrary.simpleMessage(
      "この接続から入力済みです。確認して行き先を選び、保存してください。",
    ),
    "autonomousGenerateRuleNoProfile": MessageLookupByLibrary.simpleMessage(
      "まずプロファイルを選び、それから接続からルールを作成してください。",
    ),
    "autonomousGenerateRuleSaved": MessageLookupByLibrary.simpleMessage(
      "このプロファイルのカスタムルーティングに追加しました",
    ),
    "autonomousGlobal": MessageLookupByLibrary.simpleMessage("全体の既定"),
    "autonomousGlobalDesc": MessageLookupByLibrary.simpleMessage(
      "独自の設定がないすべてのプロファイルに適用されます",
    ),
    "autonomousGuideGroupsBody": MessageLookupByLibrary.simpleMessage(
      "何か：複数の条件をまとめて一つの行き先へ送ります。既定：プリセットはオフ。操作：プリセットを有効化するか自分のグループを追加。順序が優先度。影響：カスタムモードで通常ルールの前に効きます。注意：存在しないプロキシグループ宛は通信できません。",
    ),
    "autonomousGuideGroupsTitle": MessageLookupByLibrary.simpleMessage(
      "振り分けグループとプリセット",
    ),
    "autonomousGuideInboundBody": MessageLookupByLibrary.simpleMessage(
      "何か：どのアプリがプロキシに入るかを決めます。既定：アプリ別設定に従います。操作：Androidはパッケージ名、デスクトップはプロセス名を許可リストか拒否リストで列挙。影響：拒否アプリは出站ルールより前に直接接続。注意：名前を間違えると一致しないだけです。",
    ),
    "autonomousGuideInboundTitle": MessageLookupByLibrary.simpleMessage(
      "インバウンド振り分け",
    ),
    "autonomousGuideManagedBody": MessageLookupByLibrary.simpleMessage(
      "概要：管理ルーティングを有効にする前に、プレビューが「調整されるもの」「検証できないもの」「触れられないもの」を一覧します。\n既定：検証できないルールはそのままにされます。\n操作：3つの区分を読んでから確認またはキャンセルします。キャンセルでは何も変わりません。\n影響：国外への直接通信はプロキシへ移ります。中国向け直接接続、手動の選択、ノードはそのままです。\n困ったとき：バンドルプロファイルの管理ルーティングは組み込み済みです。代わりにその上にカスタムルールを重ねてください。",
    ),
    "autonomousGuideManagedTitle": MessageLookupByLibrary.simpleMessage(
      "マネージドのプレビュー",
    ),
    "autonomousGuideModesBody": MessageLookupByLibrary.simpleMessage(
      "概要：「元のまま使う」はサブスクリプションを書かれたとおりに実行します。「管理」は中国向けを直接接続、それ以外をプロキシ経由にし、プレビューと確認の後でのみ有効になります。「カスタム」はあなたのルールを先に置き、その下に元のまま、または管理を敷きます。\n既定：元のまま — あなたが選ぶまで何も書き換えられません。\n操作：このページでモードを選びます。各プロファイルは全体の既定に従うことも、独自の選択を持つこともできます。\n影響：この選択はあなた自身の層です。サブスクリプション自体が編集されることは決してありません。\n困ったとき：通信がおかしく見えたら、まずページ上部の現在有効なモードを確認してください。",
    ),
    "autonomousGuideModesTitle": MessageLookupByLibrary.simpleMessage(
      "モード：元のまま、マネージド、カスタム",
    ),
    "autonomousGuidePackagesBody": MessageLookupByLibrary.simpleMessage(
      "何か：パラメータ付きで共有できるルールの束。既定：入れても自動では有効になりません。操作：YAMLを取り込み、プレビューを確認し、パラメータを入れて有効化。影響：前置・後置・置換が合流位置を決め、置換と高リスクは再確認します。注意：書き出しにパラメータ値は含まれません。",
    ),
    "autonomousGuidePackagesTitle": MessageLookupByLibrary.simpleMessage(
      "オーバーライドパッケージ",
    ),
    "autonomousGuidePriorityBody": MessageLookupByLibrary.simpleMessage(
      "概要：あなたのルールが最初に勝ちます（このプロファイル、次に全体）、次に選んだモード、最後にサブスクリプションのフォールバックです。\n既定：プロファイルは独自のモードを設定するまで全体の既定に従います。\n操作：全体のルールは全体ページで編集します。プロファイルページでは読み取り専用で表示されます。\n影響：ルールはカスタムモードでのみ実行されます。他のモードでは休止したままで、削除されることはありません。\n困ったとき：無視されているように見えるルールはたいてい休止中です。有効なモードを確認してください。",
    ),
    "autonomousGuidePriorityTitle": MessageLookupByLibrary.simpleMessage(
      "優先順位と継承",
    ),
    "autonomousGuideRulesBody": MessageLookupByLibrary.simpleMessage(
      "概要：各ルールは何か（ドメイン、IP、プロセス、ポート）に一致し、それを宛先へ送ります：DIRECT、REJECT、またはこのプロファイルに実在するプロキシグループです。\n既定：新しいルールは、見つかればプロファイルの主プロキシグループを、なければ DIRECT を宛先にします。\n操作：ルールの追加、編集、並べ替え、オフができます。順序が優先順位です。\n影響：有効なルールはサブスクリプションのルールより前に置かれます。\n困ったとき：存在しない宛先グループは通信を運べません。提案されたグループから選んでください。",
    ),
    "autonomousGuideRulesTitle": MessageLookupByLibrary.simpleMessage(
      "あなたのルールと行き先",
    ),
    "autonomousGuideSceneBody": MessageLookupByLibrary.simpleMessage(
      "何か：Wi-Fi名やモバイル状態が合うとグループ切替・接続・切断します。既定：オフで、有効化するまで何も読みません。操作：シーンを追加し、求められたらWi-Fi権限を許可。影響：最初に合ったシーンが勝ち、SSIDは端末内のみでログは伏せます。注意：権限がなければ読めないと明示し、推測しません。",
    ),
    "autonomousGuideSceneTitle": MessageLookupByLibrary.simpleMessage(
      "SSIDシーン",
    ),
    "autonomousGuideSubscriptionBody": MessageLookupByLibrary.simpleMessage(
      "何か：購読ルールを全体・プロファイル・個別に切ります。既定：すべてオン。操作：スイッチだけ。購読原文は書き換えません。影響：切ったルールは実行されません。注意：切り間違えると通信が誤った経路を通ります。",
    ),
    "autonomousGuideSubscriptionTitle": MessageLookupByLibrary.simpleMessage(
      "購読ルールのスイッチ",
    ),
    "autonomousGuideTitle": MessageLookupByLibrary.simpleMessage("自主振り分けガイド"),
    "autonomousGuideToolsBody": MessageLookupByLibrary.simpleMessage(
      "概要：インポートはまずプレビューを表示します — 追加されるもの、重複、認識できない行 — 確認後にのみ書き込みます。「一致テスト」はあなたのルール層だけを判定し、判定できないものを名指しします。\n既定：確認なしに何も書き込まれません。\n操作：エクスポートはルールを JSON としてコピーします。すべての変更は履歴に残ります。\n影響：元の状態に戻すと、ここのあなたのルールが消え、書かれたとおりの状態に戻ります。\n困ったとき：復元は変更履歴から取り消せます。",
    ),
    "autonomousGuideToolsTitle": MessageLookupByLibrary.simpleMessage(
      "インポート、テスト、履歴、復元",
    ),
    "autonomousHistory": MessageLookupByLibrary.simpleMessage("変更履歴"),
    "autonomousImport": MessageLookupByLibrary.simpleMessage("ルールをインポート"),
    "autonomousImportConfirm": MessageLookupByLibrary.simpleMessage(
      "このルールをインポート",
    ),
    "autonomousImportDuplicates": m3,
    "autonomousImportHint": MessageLookupByLibrary.simpleMessage(
      "ルール行、YAML リスト、エクスポートした JSON を貼り付け",
    ),
    "autonomousImportPreviewTitle": MessageLookupByLibrary.simpleMessage(
      "インポートのプレビュー",
    ),
    "autonomousImportRejected": m4,
    "autonomousImportWillAdd": m5,
    "autonomousImported": m6,
    "autonomousInboundAndroidOnly": MessageLookupByLibrary.simpleMessage(
      "アプリ別受信制御はこのプラットフォームでは Android のみ利用できます。",
    ),
    "autonomousInboundDesc": MessageLookupByLibrary.simpleMessage(
      "送信ルーティングの前に、どのアプリがプロキシに入れるかを決めます。",
    ),
    "autonomousInboundListHint": MessageLookupByLibrary.simpleMessage("1行に1つ"),
    "autonomousInboundMode": MessageLookupByLibrary.simpleMessage("どのアプリが入るか"),
    "autonomousInboundModeAccept": MessageLookupByLibrary.simpleMessage(
      "リストのみ入る",
    ),
    "autonomousInboundModeFollow": MessageLookupByLibrary.simpleMessage(
      "アプリ別設定に従う",
    ),
    "autonomousInboundModeReject": MessageLookupByLibrary.simpleMessage(
      "リストは入らない",
    ),
    "autonomousInboundPackageDesc": MessageLookupByLibrary.simpleMessage(
      "Androidパッケージ名、1行に1つ。",
    ),
    "autonomousInboundPerAppDesc": MessageLookupByLibrary.simpleMessage(
      "アプリごとにプロキシか直接接続かを選びます（Android）。",
    ),
    "autonomousInboundProcessDesc": MessageLookupByLibrary.simpleMessage(
      "デスクトップではプロセス名で識別します。リストのプロセス全体が対象で、アプリ別制御のデスクトップ版です。",
    ),
    "autonomousInboundSection": MessageLookupByLibrary.simpleMessage(
      "受信ルーティング",
    ),
    "autonomousInheritedRules": MessageLookupByLibrary.simpleMessage(
      "全体設定から継承（読み取り専用）",
    ),
    "autonomousInheritedRulesDesc": MessageLookupByLibrary.simpleMessage(
      "カスタムモードでは、全体ルールはこのプロファイルのルールの後に適用されます。編集は全体ページで。",
    ),
    "autonomousLeakFound": m7,
    "autonomousLeakReminder": MessageLookupByLibrary.simpleMessage(
      "直接トラフィックのリマインダー",
    ),
    "autonomousLeakReminderDesc": MessageLookupByLibrary.simpleMessage(
      "海外トラフィックが直接行きそうなときだけ知らせます。自動修正はしません",
    ),
    "autonomousLegacyManagedOptionsDesc": MessageLookupByLibrary.simpleMessage(
      "マネージドルーティングが使うプリセットと行き先。",
    ),
    "autonomousLegacyNoProfile": MessageLookupByLibrary.simpleMessage(
      "プロファイルの自主ルーティングを開くと、そのオーバーライドルールを編集できます。",
    ),
    "autonomousLegacyOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "古いオーバーライドルールとマネージド設定は、別々の仕組みではなく、ここ自主ルーティングの中に集約されました。",
    ),
    "autonomousLegacyOverrideRulesDesc": MessageLookupByLibrary.simpleMessage(
      "このプロファイルのオーバーライドルールを編集（旧オーバーライドページ）。",
    ),
    "autonomousLegacyOverrideTitle": MessageLookupByLibrary.simpleMessage(
      "オーバーライドとマネージド設定",
    ),
    "autonomousManagedDesc": MessageLookupByLibrary.simpleMessage(
      "中国は直接、その他はプロキシ。有効化前にプレビューします",
    ),
    "autonomousModeSection": MessageLookupByLibrary.simpleMessage("振り分けモード"),
    "autonomousMoreSettings": MessageLookupByLibrary.simpleMessage(
      "その他のルーティング設定",
    ),
    "autonomousMoreSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "グループ、パッケージ、購読ルール、シーン、受信アプリ。",
    ),
    "autonomousMoveDown": MessageLookupByLibrary.simpleMessage("下へ移動"),
    "autonomousMoveUp": MessageLookupByLibrary.simpleMessage("上へ移動"),
    "autonomousMyRules": MessageLookupByLibrary.simpleMessage("私のルール"),
    "autonomousNoGroupsHint": MessageLookupByLibrary.simpleMessage(
      "このプロファイルではプロキシグループがまだ見つかりません。DIRECT と REJECT は使えます。",
    ),
    "autonomousNoRules": MessageLookupByLibrary.simpleMessage(
      "あなたのルールはまだありません",
    ),
    "autonomousOriginal": MessageLookupByLibrary.simpleMessage("元のまま使う"),
    "autonomousOriginalDesc": MessageLookupByLibrary.simpleMessage(
      "購読を書かれたとおりに実行します。振り分けは一切書き換えません",
    ),
    "autonomousOutboundDesc": MessageLookupByLibrary.simpleMessage(
      "入ってきた通信の行き先を決めます：モード、あなたのルール、購読ルール、シーン。",
    ),
    "autonomousOutboundSection": MessageLookupByLibrary.simpleMessage(
      "送信ルーティング",
    ),
    "autonomousOverridePackages": MessageLookupByLibrary.simpleMessage(
      "オーバーライドパッケージ",
    ),
    "autonomousOverridePackagesDesc": MessageLookupByLibrary.simpleMessage(
      "パッケージはルーティンググループの集合に、入力する設定を加えたものです。",
    ),
    "autonomousPackageChanges": MessageLookupByLibrary.simpleMessage("変わること"),
    "autonomousPackageEmpty": MessageLookupByLibrary.simpleMessage(
      "パッケージはまだありません。インポートして始めましょう。",
    ),
    "autonomousPackageExport": MessageLookupByLibrary.simpleMessage(
      "YAML としてエクスポート",
    ),
    "autonomousPackageGlobal": MessageLookupByLibrary.simpleMessage(
      "全プロファイルで使う",
    ),
    "autonomousPackageGroupsCount": m8,
    "autonomousPackageHighRiskConfirm": MessageLookupByLibrary.simpleMessage(
      "このパッケージはスクリプトまたはMITMを宣言しています。ここでは実行されませんが、有効にしますか？",
    ),
    "autonomousPackageImport": MessageLookupByLibrary.simpleMessage(
      "パッケージをインポート",
    ),
    "autonomousPackageImportHint": MessageLookupByLibrary.simpleMessage(
      "パッケージの YAML を貼り付け",
    ),
    "autonomousPackageInstall": MessageLookupByLibrary.simpleMessage(
      "インストールして有効化",
    ),
    "autonomousPackageInstallOnly": MessageLookupByLibrary.simpleMessage(
      "インストールのみ（有効化しない）",
    ),
    "autonomousPackageInstalled": MessageLookupByLibrary.simpleMessage(
      "パッケージをインストールしました",
    ),
    "autonomousPackageInvalid": MessageLookupByLibrary.simpleMessage(
      "その YAML はパッケージとして読めませんでした。名前とグループを確認してください。",
    ),
    "autonomousPackageManagedPreset": MessageLookupByLibrary.simpleMessage(
      "管理ルーティングのプリセット",
    ),
    "autonomousPackageMergeAppend": MessageLookupByLibrary.simpleMessage(
      "あなたのルールの後に適用",
    ),
    "autonomousPackageMergePosition": MessageLookupByLibrary.simpleMessage(
      "適用位置",
    ),
    "autonomousPackageMergePrepend": MessageLookupByLibrary.simpleMessage(
      "あなたのルールより前に適用",
    ),
    "autonomousPackageMergeReplace": MessageLookupByLibrary.simpleMessage(
      "購読ルールを置き換える",
    ),
    "autonomousPackageNoPermissions": MessageLookupByLibrary.simpleMessage(
      "なし",
    ),
    "autonomousPackageParamMissing": MessageLookupByLibrary.simpleMessage(
      "必須設定を先に入力してください。",
    ),
    "autonomousPackageParams": MessageLookupByLibrary.simpleMessage("設定"),
    "autonomousPackagePermissions": MessageLookupByLibrary.simpleMessage(
      "必要な権限",
    ),
    "autonomousPackagePreview": MessageLookupByLibrary.simpleMessage(
      "インポートプレビュー",
    ),
    "autonomousPackagePreviewDesc": MessageLookupByLibrary.simpleMessage(
      "インストール前に何が変わるか確認してください。",
    ),
    "autonomousPackageProfile": MessageLookupByLibrary.simpleMessage(
      "このプロファイルで使う",
    ),
    "autonomousPackageReplaceConfirm": MessageLookupByLibrary.simpleMessage(
      "このパッケージは購読ルールをすべて置き換えます。有効にしますか？",
    ),
    "autonomousPackageRequired": MessageLookupByLibrary.simpleMessage("必須"),
    "autonomousPackageVersion": m9,
    "autonomousPerProfile": MessageLookupByLibrary.simpleMessage("このプロファイル"),
    "autonomousPresetGroups": MessageLookupByLibrary.simpleMessage("プリセットグループ"),
    "autonomousPresetGroupsDesc": MessageLookupByLibrary.simpleMessage(
      "プリセットごとに個別にオン／オフできます。",
    ),
    "autonomousPreviewAdjust": MessageLookupByLibrary.simpleMessage(
      "調整されます（海外の直接 -> プロキシ）",
    ),
    "autonomousPreviewConfirm": MessageLookupByLibrary.simpleMessage(
      "マネージド振り分けを有効化",
    ),
    "autonomousPreviewTitle": MessageLookupByLibrary.simpleMessage(
      "マネージド振り分けのプレビュー",
    ),
    "autonomousPreviewUncertain": MessageLookupByLibrary.simpleMessage(
      "ここでは確認できません（調整される場合があります）",
    ),
    "autonomousPreviewUntouched": MessageLookupByLibrary.simpleMessage(
      "そのまま（中国は直接、手動選択、ノード）",
    ),
    "autonomousPriority": MessageLookupByLibrary.simpleMessage(
      "優先順位：あなたのルール ＞ 選んだモード ＞ フォールバック",
    ),
    "autonomousProbe": MessageLookupByLibrary.simpleMessage("マッチをテスト"),
    "autonomousProbeHint": MessageLookupByLibrary.simpleMessage(
      "ドメイン、IP、プロセス、ポートを入力",
    ),
    "autonomousProbeLayerNote": MessageLookupByLibrary.simpleMessage(
      "ここではあなたのルールの層だけを判定します。マネージド層と購読層は判定しません。",
    ),
    "autonomousProbeMatched": m10,
    "autonomousProbeNoMatch": MessageLookupByLibrary.simpleMessage(
      "あなたのルールにはマッチしません。選んだモードと購読が決めます",
    ),
    "autonomousProbeUndecidable": m11,
    "autonomousProbeUndecidedLayer": MessageLookupByLibrary.simpleMessage(
      "この層では判定できません（カーネルデータが必要）：",
    ),
    "autonomousQuestionGlobal": MessageLookupByLibrary.simpleMessage(
      "全体の既定はどう振り分けますか？",
    ),
    "autonomousQuestionProfile": MessageLookupByLibrary.simpleMessage(
      "このプロファイルはどう振り分けますか？",
    ),
    "autonomousRestoreOriginal": MessageLookupByLibrary.simpleMessage(
      "元の状態に戻す",
    ),
    "autonomousRestoreOriginalDesc": m12,
    "autonomousRouting": MessageLookupByLibrary.simpleMessage("自主振り分け"),
    "autonomousRoutingDesc": MessageLookupByLibrary.simpleMessage(
      "あなたの購読、あなたの決定。元のままでは何も変えず、マネージドとカスタムはあなた自身の選択です。",
    ),
    "autonomousRuleInvalid": MessageLookupByLibrary.simpleMessage(
      "ルールが不完全か形式が正しくありません",
    ),
    "autonomousRuleNote": MessageLookupByLibrary.simpleMessage("メモ"),
    "autonomousRuleOptions": MessageLookupByLibrary.simpleMessage(
      "オプション（例：no-resolve）",
    ),
    "autonomousRuleTarget": MessageLookupByLibrary.simpleMessage("行き先"),
    "autonomousRuleType": MessageLookupByLibrary.simpleMessage("タイプ"),
    "autonomousRuleValue": MessageLookupByLibrary.simpleMessage("マッチ値"),
    "autonomousRulesDormant": MessageLookupByLibrary.simpleMessage(
      "これらのルールは休止中です。カスタムモードでのみ有効になります。削除はされません。",
    ),
    "autonomousRulesNotApplied": m13,
    "autonomousSceneActionConnect": MessageLookupByLibrary.simpleMessage(
      "接続する",
    ),
    "autonomousSceneActionDirect": MessageLookupByLibrary.simpleMessage("直接接続"),
    "autonomousSceneActionDisconnect": MessageLookupByLibrary.simpleMessage(
      "切断する",
    ),
    "autonomousSceneActionKeep": MessageLookupByLibrary.simpleMessage(
      "現在のルーティングを維持",
    ),
    "autonomousSceneActionProxy": MessageLookupByLibrary.simpleMessage("プロキシ"),
    "autonomousSceneActionReject": MessageLookupByLibrary.simpleMessage("ブロック"),
    "autonomousSceneActionSwitchGroup": MessageLookupByLibrary.simpleMessage(
      "グループを切り替える",
    ),
    "autonomousSceneAdd": MessageLookupByLibrary.simpleMessage("シーンを追加"),
    "autonomousSceneCellular": MessageLookupByLibrary.simpleMessage("モバイル通信"),
    "autonomousSceneCellularAction": MessageLookupByLibrary.simpleMessage(
      "モバイル通信のとき",
    ),
    "autonomousSceneCurrentNetwork": MessageLookupByLibrary.simpleMessage(
      "現在のネットワーク",
    ),
    "autonomousSceneDesc": MessageLookupByLibrary.simpleMessage(
      "現在の Wi-Fi 名やモバイル通信でルーティングを切り替えます。",
    ),
    "autonomousSceneEdit": MessageLookupByLibrary.simpleMessage("シーンを編集"),
    "autonomousSceneEmpty": MessageLookupByLibrary.simpleMessage(
      "シーンはまだありません。追加すると Wi-Fi 名で切り替えられます。",
    ),
    "autonomousSceneEnable": MessageLookupByLibrary.simpleMessage(
      "Wi-Fi シーンを有効化",
    ),
    "autonomousSceneEnableDesc": MessageLookupByLibrary.simpleMessage(
      "既定はオフです。オンにしてシーンを追加するまで何も切り替わりません。",
    ),
    "autonomousSceneExcludeSsids": MessageLookupByLibrary.simpleMessage(
      "除外する Wi-Fi 名",
    ),
    "autonomousSceneInvalid": MessageLookupByLibrary.simpleMessage(
      "シーン名と Wi-Fi 名を少なくとも1つ入力してください。",
    ),
    "autonomousSceneName": MessageLookupByLibrary.simpleMessage("シーン名"),
    "autonomousSceneOffline": MessageLookupByLibrary.simpleMessage("オフライン／不明"),
    "autonomousSceneOnCellular": MessageLookupByLibrary.simpleMessage(
      "モバイル通信でも一致",
    ),
    "autonomousScenePermission": MessageLookupByLibrary.simpleMessage(
      "現在の Wi-Fi 名の取得には多くのシステムで位置情報／Wi-Fi 権限が必要です。拒否されてもシーンが切り替わらないだけです。",
    ),
    "autonomousScenePermissionDenied": MessageLookupByLibrary.simpleMessage(
      "Wi-Fi名を読めません（権限なし／利用不可）。Wi-Fiシーンは切り替わりません。モバイルシーンは使えます。",
    ),
    "autonomousScenePlatformNote": MessageLookupByLibrary.simpleMessage(
      "プラットフォーム差：Android と iOS は Wi-Fi 名を位置情報権限の後ろに置きます。デスクトップでは取得できない場合があります。読めないときはルーティングはそのままです。",
    ),
    "autonomousSceneRequestPermission": MessageLookupByLibrary.simpleMessage(
      "Wi-Fi名の読み取りを許可",
    ),
    "autonomousSceneSsidHint": MessageLookupByLibrary.simpleMessage("1行に1つ"),
    "autonomousSceneSsids": MessageLookupByLibrary.simpleMessage(
      "Wi-Fi 名（SSID）",
    ),
    "autonomousSceneTargetGroup": MessageLookupByLibrary.simpleMessage(
      "切り替えるグループ",
    ),
    "autonomousSceneTargetMember": MessageLookupByLibrary.simpleMessage(
      "選択するメンバー（任意）",
    ),
    "autonomousSceneTitle": MessageLookupByLibrary.simpleMessage(
      "Wi-Fi シーン（SSID）",
    ),
    "autonomousSceneWifi": MessageLookupByLibrary.simpleMessage("Wi-Fiネットワーク"),
    "autonomousSceneWifiAction": MessageLookupByLibrary.simpleMessage(
      "一致する Wi-Fi のとき",
    ),
    "autonomousSearchDesc": MessageLookupByLibrary.simpleMessage(
      "マネージド振り分け、カスタムルール、元の購読そのまま——選ぶのはあなた",
    ),
    "autonomousSelectedEffectiveHint": MessageLookupByLibrary.simpleMessage(
      "選んだ瞬間に有効になります。保存は不要です。",
    ),
    "autonomousSubscriptionRuleDisabled": MessageLookupByLibrary.simpleMessage(
      "あなたが無効化",
    ),
    "autonomousSubscriptionRules": MessageLookupByLibrary.simpleMessage(
      "購読ルール",
    ),
    "autonomousSubscriptionRulesCount": m14,
    "autonomousSubscriptionRulesDesc": MessageLookupByLibrary.simpleMessage(
      "購読自体のルールで、ここでは読み取り専用です。全体でも1件ずつでも止められます。",
    ),
    "autonomousSubscriptionRulesEmpty": MessageLookupByLibrary.simpleMessage(
      "このプロファイルの購読ルールはまだ読み取れていません。",
    ),
    "autonomousSubscriptionRulesEnable": MessageLookupByLibrary.simpleMessage(
      "このプロファイルで購読ルールを使う",
    ),
    "autonomousSubscriptionRulesEnableDesc":
        MessageLookupByLibrary.simpleMessage(
          "オフにするとこのプロファイルは購読ルールを飛ばします。あなたのルールは有効です。",
        ),
    "autonomousSubscriptionRulesErrorHint":
        MessageLookupByLibrary.simpleMessage(
          "通信を明らかに誤った方向へ送るルールだけを個別に止めてください。不安ならオンのままに。",
        ),
    "autonomousSubscriptionRulesGlobalDisable":
        MessageLookupByLibrary.simpleMessage("購読ルールを全体で無効化"),
    "autonomousSubscriptionRulesGlobalDisableDesc":
        MessageLookupByLibrary.simpleMessage(
          "オンにすると全プロファイルが購読ルールを飛ばします。各プロファイルの設定より優先されます。",
        ),
    "autonomousSubscriptionRulesReadOnly": MessageLookupByLibrary.simpleMessage(
      "購読本文は決して書き換えません。無効化は元に戻せるローカルな層だけです。",
    ),
    "autonomousToolsCategory": MessageLookupByLibrary.simpleMessage("ツール"),
    "autonomousToolsCategoryDesc": MessageLookupByLibrary.simpleMessage(
      "宛先を試す、変更履歴を見る、ルールをインポート／エクスポート。",
    ),
    "autonomousUndo": MessageLookupByLibrary.simpleMessage("この前に戻す"),
    "back": MessageLookupByLibrary.simpleMessage("戻る"),
    "backgroundWatermark": MessageLookupByLibrary.simpleMessage("背景ウォーターマーク"),
    "backgroundWatermarkDesc": MessageLookupByLibrary.simpleMessage(
      "各ステーションページの右下に守護者のラインアートの透かしを表示します。",
    ),
    "backup": MessageLookupByLibrary.simpleMessage("バックアップ"),
    "backupAndRecovery": MessageLookupByLibrary.simpleMessage("バックアップと復元"),
    "backupAndRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "WebDAVまたはローカルでデータを同期",
    ),
    "backupEnableAnyway": MessageLookupByLibrary.simpleMessage("そのまま有効化"),
    "backupEncryptedTip": MessageLookupByLibrary.simpleMessage(
      "AES-256 でバックアップを暗号化しました",
    ),
    "backupExportAnyway": MessageLookupByLibrary.simpleMessage("そのままエクスポート"),
    "backupPassword": MessageLookupByLibrary.simpleMessage("バックアップパスワード"),
    "backupPasswordDesc": MessageLookupByLibrary.simpleMessage(
      "AES-256 暗号化、空欄で無効",
    ),
    "backupPasswordRequired": MessageLookupByLibrary.simpleMessage(
      "このバックアップは暗号化されています。パスワードを入力してください",
    ),
    "backupPasswordTip": MessageLookupByLibrary.simpleMessage(
      "12文字以上；英字、数字、記号のみ使用できます",
    ),
    "backupPasswordTooShort": MessageLookupByLibrary.simpleMessage(
      "バックアップパスワードは12文字以上にしてください。空欄の場合は暗号化されません。",
    ),
    "backupPasswordWrong": MessageLookupByLibrary.simpleMessage(
      "バックアップのパスワードが正しくありません。パスワードを確認して再試行してください。作成時に設定したパスワードがないと、このバックアップは復元できません。",
    ),
    "backupSuccess": MessageLookupByLibrary.simpleMessage("バックアップ成功"),
    "backupUnencryptedLocalWarning": MessageLookupByLibrary.simpleMessage(
      "バックアップパスワードが設定されていないため、このバックアップファイルは暗号化されません。バックアップには購読URLとアカウント資格情報が含まれており、ファイルを読める人は誰でもそれらを読めます。ファイルがこのデバイスの外に出る可能性がある場合や、完全に信頼できない場所に保存する場合は、キャンセルして先にバックアップパスワードを設定してください。",
    ),
    "backupUnencryptedTip": MessageLookupByLibrary.simpleMessage(
      "このバックアップは暗号化されていません（バックアップパスワード未設定）",
    ),
    "backupUnencryptedTitle": MessageLookupByLibrary.simpleMessage(
      "暗号化されていないバックアップ",
    ),
    "backupUnencryptedWarning": MessageLookupByLibrary.simpleMessage(
      "バックアップパスワードが設定されていないため、このバックアップは暗号化されずに送信されます。バックアップには購読URLとアカウント資格情報が含まれており、サーバー上のファイルを読める人は誰でもそれらを読めます。ストレージを完全に信頼できない場合は、キャンセルして先にバックアップパスワードを設定してください。",
    ),
    "backupUploadAnyway": MessageLookupByLibrary.simpleMessage("そのままアップロード"),
    "basicConfig": MessageLookupByLibrary.simpleMessage("カーネル設定"),
    "basicConfigDesc": MessageLookupByLibrary.simpleMessage("カーネル設定をグローバル変更"),
    "batteryOptimization": MessageLookupByLibrary.simpleMessage("バッテリー最適化"),
    "batteryOptimizationDesc": MessageLookupByLibrary.simpleMessage(
      "バッテリー最適化の除外権限をリクエスト",
    ),
    "bind": MessageLookupByLibrary.simpleMessage("連携"),
    "blacklist": MessageLookupByLibrary.simpleMessage("ブラックリスト"),
    "blacklistMode": MessageLookupByLibrary.simpleMessage("ブラックリストモード"),
    "blockComment": MessageLookupByLibrary.simpleMessage("コメント"),
    "blockConnection": MessageLookupByLibrary.simpleMessage("接続をブロック"),
    "bpf2socksGuideNotes": MessageLookupByLibrary.simpleMessage(
      "プロキシを停止すると BPF プログラムは切り離され、異常終了後の残り物はウォッチドッグが片付けます。コア自身のトラフィックは、他のルートモードと同様にマークでスキップされます。このモードと VPN モードが同時に動くことはありません。",
    ),
    "bpf2socksGuidePrereq": MessageLookupByLibrary.simpleMessage(
      "このアプリにスーパーユーザー権限を付与したルート化済みデバイスと、eBPF が有効なカーネルが必要です（eBPF がない場合、このモードは選択画面でグレーアウトされ、理由が表示されます）。",
    ),
    "bpf2socksGuideScenes": MessageLookupByLibrary.simpleMessage(
      "最も軽量な取り込み経路です。インターフェース上の eBPF プログラムがトラフィックをコアの SOCKS5 ポートへ直接渡し、TUN デバイスも iptables チェーンも使いません。対応カーネルで最もオーバーヘッドを低くしたいときに選んでください。",
    ),
    "bpf2socksGuideSteps": MessageLookupByLibrary.simpleMessage(
      "1. 設定を開き、実行モードを BPF2SOCKS (Root) にします。\n2. 戻って通常どおりプロキシを開始し、スーパーユーザーの確認が出たら許可します。\n3. 切り替えるときは、まずプロキシを停止してから別のモードを選び、再び開始します。",
    ),
    "bpf2socksGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "選択肢がグレーアウトしている：カーネルが eBPF を公開していません。TPROXY か TUN (Root) を使ってください。アプリ側で直せる問題ではありません。\n起動時にローダーが失敗する：アプリのログを確認してください。一部のベンダーカーネルは、ルート権限があっても BPF の読み込みを制限します。\nあるインターフェースのトラフィックが取り込まれない：テザリング用インターフェースは現れたり消えたりします。ウォッチドッグが変化時に再アタッチします。ウォッチドッグをオフにしていた場合は、設定を切り替えてください。",
    ),
    "builtIn": MessageLookupByLibrary.simpleMessage("内蔵"),
    "builtInManagedMode": MessageLookupByLibrary.simpleMessage("内蔵モード"),
    "builtInScript": MessageLookupByLibrary.simpleMessage("内蔵スクリプト"),
    "bundleAddUrl": MessageLookupByLibrary.simpleMessage("サブスクリプションのリンク"),
    "bundleAddUrlDesc": MessageLookupByLibrary.simpleMessage(
      "新しいサブスクリプションとしてインポートして追加",
    ),
    "bundleCheckFailed": MessageLookupByLibrary.simpleMessage(
      "同梱データのチェックに失敗しました",
    ),
    "bundleCollapse": MessageLookupByLibrary.simpleMessage("メンバーを折りたたむ"),
    "bundleCollapseDesc": MessageLookupByLibrary.simpleMessage(
      "有効にすると、一覧には統合後のサブスクリプション情報のみ表示され、カード右下をタップして展開・折りたたみができます",
    ),
    "bundleDedupTip": MessageLookupByLibrary.simpleMessage(
      "同じ内容のノードは1つだけ残し、先のメンバーを優先します",
    ),
    "bundleDroppedDesc": m15,
    "bundleExpand": MessageLookupByLibrary.simpleMessage("展開"),
    "bundleFailures": m16,
    "bundleMemberFailed": m17,
    "bundleMemberLimit": m18,
    "bundleMembers": MessageLookupByLibrary.simpleMessage("メンバー"),
    "bundleMembersDesc": MessageLookupByLibrary.simpleMessage(
      "タップでノードの接頭辞を変更、ドラッグで並べ替え",
    ),
    "bundleNoMembers": MessageLookupByLibrary.simpleMessage(
      "メンバーを1つ以上追加してください",
    ),
    "bundlePendingImport": MessageLookupByLibrary.simpleMessage("インポート待ち"),
    "bundleProxies": m19,
    "bundleReportDesc": m20,
    "bundleSummary": m21,
    "bundleVerified": MessageLookupByLibrary.simpleMessage("バンドル検証済み"),
    "bundledRuleSetsRestored": MessageLookupByLibrary.simpleMessage(
      "バンドル済みルールファイルの一部が署名済みバンドルと一致しませんでした（ファイルの内容がバンドル内の検証済みコピーと異なっていました。ファイルの破損または改ざんの可能性があります）。そのためバンドルから復元され、未検証のコピーは使用されませんでした。対応は不要です。この保護は自動で働きます。繰り返し発生する場合は、公式リリースからアプリを再インストールしてください。",
    ),
    "bypassDomain": MessageLookupByLibrary.simpleMessage("バイパスドメイン"),
    "bypassDomainDesc": MessageLookupByLibrary.simpleMessage("システムプロキシ有効時のみ適用"),
    "bypassDomainEmptyDesc": MessageLookupByLibrary.simpleMessage(
      "バイパスドメインがありません。対象ホストはシステムプロキシ経由になります。下のボタンで既定に戻すか、+ で追加してください。",
    ),
    "bypassDomainGuideBody": MessageLookupByLibrary.simpleMessage(
      "ここに列挙したホストはシステムプロキシを通らず直接接続します（システムプロキシ有効時のみ）。既定値には localhost とプライベート LAN 範囲が含まれ、ローカルサービスが使えます。* はワイルドカードです（例 *.example.com）。空にした状態は尊重され自動では戻りません。必要なときは「既定に戻す」を使ってください。",
    ),
    "bypassPrivateRoute": MessageLookupByLibrary.simpleMessage(
      "プライベートネットワークをバイパス",
    ),
    "bypassPrivateRouteDesc": MessageLookupByLibrary.simpleMessage(
      "ローカルIP（プライベートIP）を自動バイパス",
    ),
    "cacheAlgorithm": MessageLookupByLibrary.simpleMessage("キャッシュアルゴリズム"),
    "cacheAlgorithmArcDesc": MessageLookupByLibrary.simpleMessage(
      "最近使ったものと頻繁に使うもののバランスを取る適応型キャッシュ。",
    ),
    "cacheAlgorithmLruDesc": MessageLookupByLibrary.simpleMessage(
      "最も長く使われていないエントリから先に破棄します。",
    ),
    "cacheCorrupt": MessageLookupByLibrary.simpleMessage(
      "キャッシュが破損しています。クリアしますか？",
    ),
    "cameraPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "カメラの権限がオフです。システム設定でこのアプリのカメラ使用を許可してから、もう一度スキャンしてください。",
    ),
    "cameraPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "QRスキャンにはカメラ権限が必要です。設定から許可してください。",
    ),
    "cancel": MessageLookupByLibrary.simpleMessage("キャンセル"),
    "cancelFilterSystemApp": MessageLookupByLibrary.simpleMessage(
      "システムアプリ除外を解除",
    ),
    "cancelSelectAll": MessageLookupByLibrary.simpleMessage("全選択解除"),
    "categoryAi": MessageLookupByLibrary.simpleMessage("AI"),
    "categoryAll": MessageLookupByLibrary.simpleMessage("すべて"),
    "categoryChina": MessageLookupByLibrary.simpleMessage("中国直通"),
    "categoryCrypto": MessageLookupByLibrary.simpleMessage("暗号資産"),
    "categoryDeveloper": MessageLookupByLibrary.simpleMessage("開発者"),
    "categoryGaming": MessageLookupByLibrary.simpleMessage("ゲームセンター"),
    "categorySocial": MessageLookupByLibrary.simpleMessage("コミュニティ"),
    "categoryStreaming": MessageLookupByLibrary.simpleMessage("動画配信"),
    "chainAddExit": MessageLookupByLibrary.simpleMessage("出口を追加"),
    "chainAttention": MessageLookupByLibrary.simpleMessage("チェーン設定に注意が必要です"),
    "chainBadge": MessageLookupByLibrary.simpleMessage("チェーン"),
    "chainChooseOtherProfile": MessageLookupByLibrary.simpleMessage(
      "別のプロファイルを選択",
    ),
    "chainChooseTarget": MessageLookupByLibrary.simpleMessage("プロキシまたはグループを選択"),
    "chainCoreInternal": MessageLookupByLibrary.simpleMessage("コア内部"),
    "chainDiagnosis": MessageLookupByLibrary.simpleMessage("チェーン診断"),
    "chainEnable": MessageLookupByLibrary.simpleMessage("有効化"),
    "chainEnableDesc": MessageLookupByLibrary.simpleMessage("入口から出口までの真のチェーン"),
    "chainEntry": MessageLookupByLibrary.simpleMessage("入口"),
    "chainExit": MessageLookupByLibrary.simpleMessage("出口"),
    "chainExitProfile": MessageLookupByLibrary.simpleMessage("出口プロファイル"),
    "chainExitScriptHint": MessageLookupByLibrary.simpleMessage(
      "出口プロファイルではスクリプトを有効にしないでください。",
    ),
    "chainForm": MessageLookupByLibrary.simpleMessage("チェーン形態"),
    "chainFormDirect": MessageLookupByLibrary.simpleMessage("直達（入口 → 出口）"),
    "chainFormUnsupported": MessageLookupByLibrary.simpleMessage(
      "非対応（Cloudflare自建系前置 → WireGuard/IPv6出口）",
    ),
    "chainFormWarpRelay": MessageLookupByLibrary.simpleMessage(
      "翻訳中継（入口 → WARP中継 → 出口）",
    ),
    "chainIssueIncomplete": MessageLookupByLibrary.simpleMessage(
      "チェーンを有効化する前に、入口と出口の両方を選んでください。",
    ),
    "chainIssueOtherProfile": MessageLookupByLibrary.simpleMessage(
      "出口は別のプロファイルから選んでください。",
    ),
    "chainIssueSameNode": MessageLookupByLibrary.simpleMessage(
      "入口と出口に同じプロキシやグループは使えません。",
    ),
    "chainIssueUnavailable": MessageLookupByLibrary.simpleMessage(
      "選択したプロキシ、グループ、またはプロファイルが利用できません。選び直してください。",
    ),
    "chainLivePaths": MessageLookupByLibrary.simpleMessage("現在の実際の経路"),
    "chainLocalDevice": MessageLookupByLibrary.simpleMessage("このデバイス"),
    "chainNoActive": MessageLookupByLibrary.simpleMessage("アクティブな接続はありません"),
    "chainNoEntry": MessageLookupByLibrary.simpleMessage("入口の選択肢がありません"),
    "chainNoEntryDesc": MessageLookupByLibrary.simpleMessage(
      "現在のプロファイルには利用できるプロキシやグループがありません。",
    ),
    "chainNoExitChoices": MessageLookupByLibrary.simpleMessage("出口の選択肢がありません"),
    "chainNoExitChoicesDesc": MessageLookupByLibrary.simpleMessage(
      "選択したプロファイルには利用できるプロキシやグループがありません。",
    ),
    "chainNoExits": MessageLookupByLibrary.simpleMessage(
      "このプロファイルには利用できる出口がありません。",
    ),
    "chainNoOtherProfiles": MessageLookupByLibrary.simpleMessage(
      "他のプロファイルがありません",
    ),
    "chainNoOtherProfilesDesc": MessageLookupByLibrary.simpleMessage(
      "出口は別プロファイルから",
    ),
    "chainNoRecent": MessageLookupByLibrary.simpleMessage("記録はまだありません"),
    "chainNotInProfile": MessageLookupByLibrary.simpleMessage(
      "このプロファイルに見つかりません",
    ),
    "chainNotInSelectedProfile": MessageLookupByLibrary.simpleMessage(
      "選択したプロファイルに見つかりません",
    ),
    "chainPath": MessageLookupByLibrary.simpleMessage("チェーン経路"),
    "chainPathUnknown": MessageLookupByLibrary.simpleMessage("経路不明"),
    "chainPublicNat64": MessageLookupByLibrary.simpleMessage(
      "公開 NAT64 ゲートウェイ経由の IPv4",
    ),
    "chainPublicNat64Desc": MessageLookupByLibrary.simpleMessage(
      "既定ではオフです。IPv6 のみのチェーン出口に自前の NAT64 がない場合、これをオンにすると IPv4 宛先が第三者の公開 NAT64 ゲートウェイ（nat64.net など）を経由しますが、経路は最後までチェーン出口を通ります。ゲートウェイには宛先 IPv4 アドレスと出口 IPv6 アドレスが見え、ログを残す場合があります。気になる場合はオフのままにしてください。その場合 IPv4 宛先には到達できません。",
    ),
    "chainRecentRecords": MessageLookupByLibrary.simpleMessage("最近の記録"),
    "chainSettingsLoadFailed": MessageLookupByLibrary.simpleMessage(
      "保存されたチェーン設定を読み取れませんでした（保存データが破損している可能性があります）。そのためチェーンランディングは現在有効になっていません。対処法：チェーン設定で入口と出口を選び直すか、チェーン設定をクリアしてから再試行してください。",
    ),
    "chainStaleEntry": MessageLookupByLibrary.simpleMessage(
      "チェーンの入口に選択したグループまたはノードは、現在のプロファイルにもう存在しません。チェーン設定で入口を選び直してください。",
    ),
    "chainStaleExitProfile": MessageLookupByLibrary.simpleMessage(
      "チェーンの出口に選択したプロファイルはもう存在しません。チェーン設定で出口プロファイルを選び直してください。",
    ),
    "chainStaleExitSameProfile": MessageLookupByLibrary.simpleMessage(
      "チェーンの出口は別のプロファイルから選択する必要があります。チェーン設定で出口を選び直してください。",
    ),
    "chainStaleExitTarget": MessageLookupByLibrary.simpleMessage(
      "チェーンの出口に選択したグループまたはノードは、出口プロファイルにもう存在しません。チェーン設定で出口を選び直してください。",
    ),
    "chainTarget": MessageLookupByLibrary.simpleMessage("宛先"),
    "chainTargetGroup": MessageLookupByLibrary.simpleMessage("グループ"),
    "chainTargetProxy": MessageLookupByLibrary.simpleMessage("プロキシ"),
    "chainTitle": MessageLookupByLibrary.simpleMessage("チェーン"),
    "chainUpdatedAt": m22,
    "chainUserTraffic": MessageLookupByLibrary.simpleMessage("ユーザートラフィック"),
    "chainWarnCfEntryWgUnsupported": MessageLookupByLibrary.simpleMessage(
      "非対応：Cloudflare 自建系前置 + WireGuard/IPv6 出口。CF 入口は UDP を転送せずハンドシェイクが通らないため、直達に戻りましたが接続できない可能性があります。空港入口／ネイティブ UDP 入口を前置にするか、CF 前置には TCP 出口を組み合わせてください。",
    ),
    "chainWarnEntryTcpOnly": MessageLookupByLibrary.simpleMessage(
      "TCP 入口と UDP が必要な出口のため、WARP 中継を自動で有効にしました。入口が Cloudflare 自建系の場合、WireGuard/IPv6 出口との組み合わせは非対応です（CF 入口は UDP を転送しません）。空港入口／ネイティブ UDP 入口に替えるか、CF 前置には TCP 出口を組み合わせてください。",
    ),
    "chainWarnIpv6OnlyOff": MessageLookupByLibrary.simpleMessage(
      "この組み合わせはまだ動作しません：出口は IPv6 のみのトンネルですが、全体の IPv6 スイッチがオフのためサーバーアドレスすら解決できません。まず設定で IPv6 をオンにしてください。オンにすると IPv6 通信は出口を使い、IPv4 通信は出口側の NAT64 で変換されてチェーン出口に留まります。出口ネットワークに NAT64 がない場合、IPv4 宛先には到達できません。",
    ),
    "chainWarnWarpRelayFailed": MessageLookupByLibrary.simpleMessage(
      "WARP 中継の登録に失敗し、直達に戻りましたが接続できない可能性があります。入口が Cloudflare 自建系の場合、WireGuard/IPv6 出口との組み合わせは非対応です（CF 入口は UDP を転送しません）。空港入口／ネイティブ UDP 入口に替えるか、CF 前置には TCP 出口を組み合わせてください。タップで手動再試行できます。自動の周期再試行はしません。",
    ),
    "chainWarnWgNoUdp": MessageLookupByLibrary.simpleMessage(
      "この組み合わせは動作しません：出口は WireGuard で入口に UDP の中継が必要ですが、選択中の入口は TCP のみです（Reality、AnyTLS、ws/xhttp トランスポートなど）。UDP 対応の入口（Hysteria2、TUIC、UDP 有効なノード）を選んでください。",
    ),
    "chainWarnWgUdpUnknown": MessageLookupByLibrary.simpleMessage(
      "注意：出口は WireGuard で入口に UDP の中継が必要です。選択中の入口が UDP を中継するかは設定からは分かりません。出口がタイムアウトする場合は Hysteria2／TUIC の入口か UDP 有効な入口に切り替えてください。",
    ),
    "chainWarpRelayRegisterFailed": MessageLookupByLibrary.simpleMessage(
      "WARP 中継の登録に失敗し直達に戻りました。接続できない可能性があります。入口が Cloudflare 自建系の場合、この組み合わせは非対応です",
    ),
    "changeRoutingModeDesc": MessageLookupByLibrary.simpleMessage(
      "グローバルまたはダイレクトモードでは、システム明示のダイレクト例外（中国ダイレクト、LAN ダイレクト）が一時停止します。インターセプト系オプション（プライバシー保護、WebRTC ブロック、広告ブロック）は新しいモードでも有効です。選択は保持され、ルールモードに戻ると例外が再開します。",
    ),
    "changeRoutingModeTitle": MessageLookupByLibrary.simpleMessage(
      "ルーティングモードを変更しますか？",
    ),
    "chasingDots": MessageLookupByLibrary.simpleMessage("チェイシングドット"),
    "checkError": MessageLookupByLibrary.simpleMessage("確認失敗"),
    "checkFailed": MessageLookupByLibrary.simpleMessage(
      "チェックを完了できませんでした。ネットワークまたは現在の出口が使えない可能性があります。少し待ってから再試行してください。",
    ),
    "checkOrAddProfile": MessageLookupByLibrary.simpleMessage(
      "最初にプロファイルを追加してください",
    ),
    "checkUpdate": MessageLookupByLibrary.simpleMessage("更新の確認"),
    "checkUpdateError": MessageLookupByLibrary.simpleMessage("最新バージョンを使用中です"),
    "checkUpdateFailed": MessageLookupByLibrary.simpleMessage(
      "アップデートを確認できませんでした。ネットワーク接続を確認してもう一度お試しください。",
    ),
    "checkUrlTip": MessageLookupByLibrary.simpleMessage("URL が正しいか確認してください"),
    "checkedAgo": m23,
    "checking": MessageLookupByLibrary.simpleMessage("確認中..."),
    "chooseFront": MessageLookupByLibrary.simpleMessage("ノードまたはグループを選択"),
    "circle": MessageLookupByLibrary.simpleMessage("サークル"),
    "clear": MessageLookupByLibrary.simpleMessage("消去"),
    "clearCache": MessageLookupByLibrary.simpleMessage("キャッシュを消去"),
    "clearCacheDesc": MessageLookupByLibrary.simpleMessage(
      "FakeIPとDNSキャッシュをクリアしますか？",
    ),
    "clearCacheTitle": MessageLookupByLibrary.simpleMessage("キャッシュ削除"),
    "clearData": MessageLookupByLibrary.simpleMessage("アプリ設定を消去"),
    "clearDataDone": MessageLookupByLibrary.simpleMessage(
      "アプリ設定を消去しました（購読ファイルは保持）",
    ),
    "clearDataTipDesc": MessageLookupByLibrary.simpleMessage(
      "すべてのアプリ設定がデフォルトにリセットされます。購読、スクリプト、ノードは保持されます。続行しますか？",
    ),
    "clearDataTipTitle": MessageLookupByLibrary.simpleMessage("危険な操作"),
    "clearDelayHistory": MessageLookupByLibrary.simpleMessage("履歴を消去"),
    "clearDelayHistoryTip": MessageLookupByLibrary.simpleMessage(
      "この端末の遅延履歴をすべて削除しますか？元に戻せません。",
    ),
    "clearFilter": MessageLookupByLibrary.simpleMessage("フィルターをクリア"),
    "clipboard": MessageLookupByLibrary.simpleMessage("クリップボード"),
    "clipboardDesc": MessageLookupByLibrary.simpleMessage("クリップボードからURLを自動取得"),
    "clipboardExport": MessageLookupByLibrary.simpleMessage("クリップボードへ書き出し"),
    "clipboardImport": MessageLookupByLibrary.simpleMessage("クリップボードから取り込み"),
    "clipboardReadFailed": MessageLookupByLibrary.simpleMessage(
      "クリップボードの読み取りに失敗しました。下の元のメッセージを展開して表示またはコピーできます。",
    ),
    "close": MessageLookupByLibrary.simpleMessage("閉じる"),
    "closeAll": MessageLookupByLibrary.simpleMessage("すべて閉じる"),
    "cloudflareTerms": MessageLookupByLibrary.simpleMessage("Cloudflare の利用規約"),
    "coexistAttention": MessageLookupByLibrary.simpleMessage("要確認"),
    "coexistExitDns": MessageLookupByLibrary.simpleMessage("出口 DNS"),
    "coexistExitDnsDesc": MessageLookupByLibrary.simpleMessage(
      "出口ノード選択時は名前解決も出口に従い、回答と出口が一致します。",
    ),
    "coexistMagicDnsDesc": MessageLookupByLibrary.simpleMessage(
      "デバイス名は tailnet リゾルバで解決します。",
    ),
    "coexistOff": MessageLookupByLibrary.simpleMessage("オフ / 対象外"),
    "coexistOk": MessageLookupByLibrary.simpleMessage("有効"),
    "coexistPacBypass": MessageLookupByLibrary.simpleMessage("システムプロキシ回避"),
    "coexistPacBypassDesc": MessageLookupByLibrary.simpleMessage(
      "グループネットワークがオンの間、その名前（*.ts.net）と範囲（100.64.0.0/10、fd7a:115c:a1e0::/48）はシステムプロキシ回避リストへ自動で追加されます。自分のリストは保持され、オフで元に戻ります。",
    ),
    "coexistTailnetRoute": MessageLookupByLibrary.simpleMessage("Tailnet ルート"),
    "coexistTailnetRouteDesc": MessageLookupByLibrary.simpleMessage(
      "Tailnet アドレスは内蔵エントリへ行き、プロキシノードへは行きません。",
    ),
    "coexistTunExclude": MessageLookupByLibrary.simpleMessage("TUN キャプチャ"),
    "coexistTunExcludeDesc": MessageLookupByLibrary.simpleMessage(
      "TUN オンでは tailnet 空間を取り込んでエントリへ回します。オフでは他のアプリが tailnet アドレスに届かないことがあります。",
    ),
    "coexistenceTitle": MessageLookupByLibrary.simpleMessage("共存チェック"),
    "collapse": MessageLookupByLibrary.simpleMessage("折りたたむ"),
    "color": MessageLookupByLibrary.simpleMessage("カラー"),
    "colorSchemes": MessageLookupByLibrary.simpleMessage("カラーパレット"),
    "columns": MessageLookupByLibrary.simpleMessage("列数"),
    "compatible": MessageLookupByLibrary.simpleMessage("互換モード"),
    "compatibleDesc": MessageLookupByLibrary.simpleMessage(
      "一部の独自機能を無効化しClash完全互換で動作",
    ),
    "concurrencyLimit": MessageLookupByLibrary.simpleMessage("並行テスト制限"),
    "concurrencyLimitDesc": MessageLookupByLibrary.simpleMessage(
      "レイテンシテストの最大並行数",
    ),
    "configProtectionFailed": MessageLookupByLibrary.simpleMessage(
      "資格情報を暗号化して保存できなかったため、設定は保存されませんでした。以前に保存された設定は変更されていません。システムの安全なストレージ（キーチェーン）が利用可能か確認してから、もう一度お試しください。",
    ),
    "configRollbackNotice": MessageLookupByLibrary.simpleMessage(
      "新しい設定を適用できなかったため、前の動作する設定を保持しました",
    ),
    "confirm": MessageLookupByLibrary.simpleMessage("確定"),
    "congestionController": MessageLookupByLibrary.simpleMessage("輻輳制御"),
    "connection": MessageLookupByLibrary.simpleMessage("アクティブ接続"),
    "connectionCloseFailed": MessageLookupByLibrary.simpleMessage(
      "接続を閉じられませんでした。再試行してください",
    ),
    "connections": MessageLookupByLibrary.simpleMessage("接続"),
    "connectionsActive": MessageLookupByLibrary.simpleMessage("アクティブ"),
    "connectionsClosed": MessageLookupByLibrary.simpleMessage("終了済み"),
    "connectionsDesc": MessageLookupByLibrary.simpleMessage(
      "アクティブおよび終了済みの接続を表示",
    ),
    "connectionsSort": MessageLookupByLibrary.simpleMessage("接続並び替え"),
    "connectionsSortDefaultDesc": MessageLookupByLibrary.simpleMessage(
      "新しい接続が先に表示されます。",
    ),
    "connectionsSortRealTimeSpeedDesc": MessageLookupByLibrary.simpleMessage(
      "現在の速度が速い接続が先に表示されます。",
    ),
    "connectionsSortTotalTrafficDesc": MessageLookupByLibrary.simpleMessage(
      "累計トラフィックが多い接続が先に表示されます。",
    ),
    "connectivity": MessageLookupByLibrary.simpleMessage("接続性："),
    "connectivityAllReachable": MessageLookupByLibrary.simpleMessage("すべて到達可能"),
    "connectivityDomesticTargets": MessageLookupByLibrary.simpleMessage(
      "国内チェック",
    ),
    "connectivityExitTargets": MessageLookupByLibrary.simpleMessage("出口チェック"),
    "connectivityFailedRemedy": MessageLookupByLibrary.simpleMessage(
      "接続できませんでした。ネットワークとプロキシの状態を確認し、コアが動作していることを確認してから再試行してください",
    ),
    "connectivityNoneReachable": MessageLookupByLibrary.simpleMessage(
      "すべて到達不可",
    ),
    "connectivityNotTested": MessageLookupByLibrary.simpleMessage("未テスト"),
    "connectivityPartiallyReachable": MessageLookupByLibrary.simpleMessage(
      "一部到達可能",
    ),
    "connectivityTest": MessageLookupByLibrary.simpleMessage("接続テスト"),
    "connectivityTestDesc": MessageLookupByLibrary.simpleMessage(
      "このノードの回線が正常か確認します",
    ),
    "connectivityTesting": MessageLookupByLibrary.simpleMessage("テスト中…"),
    "connectivityTimeoutRemedy": MessageLookupByLibrary.simpleMessage(
      "タイムアウトしました。現在の出口ノードが使えるか確認するか、ノードを切り替えて再試行してください",
    ),
    "connectivityUnreachable": MessageLookupByLibrary.simpleMessage("到達不可"),
    "contactMe": MessageLookupByLibrary.simpleMessage("お問い合わせ"),
    "content": MessageLookupByLibrary.simpleMessage("内容"),
    "contentScheme": MessageLookupByLibrary.simpleMessage("コンテンツテーマ"),
    "continent": MessageLookupByLibrary.simpleMessage("大陸"),
    "controlSecret": MessageLookupByLibrary.simpleMessage("制御パスワード"),
    "controlSecretDesc": MessageLookupByLibrary.simpleMessage(
      "RESTful APIアクセスパスワード",
    ),
    "converterConverting": MessageLookupByLibrary.simpleMessage("変換中…"),
    "converterDesc": MessageLookupByLibrary.simpleMessage(
      "このデバイス上で購読をそのまま使える設定に変換します。アカウントもトークンも、間にサーバーもありません。",
    ),
    "converterDescShort": MessageLookupByLibrary.simpleMessage("このデバイスで購読を変換"),
    "converterErrFetchFailed": MessageLookupByLibrary.simpleMessage(
      "購読アドレスを開けませんでした。ネットワーク接続とアドレスを確認して、もう一度お試しください。",
    ),
    "converterErrNoNodes": MessageLookupByLibrary.simpleMessage(
      "使えるノードが見つかりませんでした。ソースが有効な購読で、リンクが完全か確認してください。",
    ),
    "converterErrSourcesRequired": MessageLookupByLibrary.simpleMessage(
      "変換元 URL を少なくとも1つ入力してください。",
    ),
    "converterErrTooBig": MessageLookupByLibrary.simpleMessage(
      "購読内容が大きすぎてこのデバイスで変換できません（上限：1ソース32MB、合計64MB）。ソースを減らして再試行してください。",
    ),
    "converterErrTooManyNodes": MessageLookupByLibrary.simpleMessage(
      "ノードが多すぎます（20,000超）。ソースを分けて個別に変換してください。",
    ),
    "converterErrUnrecognized": MessageLookupByLibrary.simpleMessage(
      "この内容を購読として認識できませんでした。購読リンク、Clashまたはsing-boxドキュメント、ノードリンクを貼ってください。",
    ),
    "converterExpireLabel": MessageLookupByLibrary.simpleMessage("有効期限（任意）"),
    "converterGuideChainBody": MessageLookupByLibrary.simpleMessage(
      "以前のコンバーター構成ではチェーン設定（入口購読→出口購読）をサーバーで構築していました。このアプリではチェーンはネイティブ機能です。購読を通常通りインポートし、アプリのチェーン設定でチェーンを構築してください。着地グループ、入口、出口はそこで選び、コアが直接適用します。変換した購読も他の購読とまったく同じようにチェーンで使えます。",
    ),
    "converterGuideChainTitle": MessageLookupByLibrary.simpleMessage(
      "チェーンについて",
    ),
    "converterGuideDataBody": MessageLookupByLibrary.simpleMessage(
      "すべてこのデバイス上で行われます。貼ったソース、そのノード、変換後の設定がデバイスを離れることはありません。例外は自分の購読アドレスの取得だけです。これは購読更新と同じリクエストです。アカウントもトークンも第三者サービスも関与せず、購読に関する情報が開発者に送られることはありません。インポートした購読は更新時にローカル再変換できるようソースをデバイスに保存します。購読を削除すればソースも消えます。",
    ),
    "converterGuideDataTitle": MessageLookupByLibrary.simpleMessage(
      "プライバシーとデータ",
    ),
    "converterGuideErrorsBody": MessageLookupByLibrary.simpleMessage(
      "使えるノードがありません。すべてのソースがノードを生成できませんでした。リンクが不完全、購読が空または期限切れ、または読めない形式の可能性があります。ブラウザでソースリンクを開いて応答を確認してください。\nアドレスを開けませんでした。デバイスが購読を取得できませんでした。ネットワーク（アプリは購読ダウンロードと同じ保護された経路で取得します）とアドレス自体を確認してください。\nエラーページを返すソースは、クライアント識別を変えて数回試した後にスキップされます。少なくとも1つのソースからノードが得られれば変換は成功します。\n変換した設定がアプリに拒否されました。ソースを提供元に報告してください。コンバーターは標準レイアウトの設定しか出力しないため、拒否は通常ソース自体の形式不良を意味します。",
    ),
    "converterGuideErrorsTitle": MessageLookupByLibrary.simpleMessage(
      "うまくいかないとき",
    ),
    "converterGuideImportBody": MessageLookupByLibrary.simpleMessage(
      "ソースを入力してください。購読リンクまたは個別ノードリンクを1行に1つ（| 区切りも可）。複数ソースは1つの設定に統合されます。「既存の購読を使う」からアプリ内の購読で始めることもできます。名前を付けたい場合は付け、「変換してインポート」をタップしてください。対応入力：購読URL（Clash YAML、sing-box JSON、base64リスト、proxy-providerドキュメントを自動判定）と直接のノードリンク（Shadowsocks、VMess、VLESS、Trojan、Hysteria2、TUIC、AnyTLS、HTTP(S)プロキシ）。変換後の設定は標準レイアウトです。自動選択の地域グループ、サービスグループ、ルールセット、自動選択を先頭にしたデフォルトプロキシ。",
    ),
    "converterGuideImportTitle": MessageLookupByLibrary.simpleMessage(
      "変換とインポート",
    ),
    "converterGuideRemovedBody": MessageLookupByLibrary.simpleMessage(
      "以前のバージョンでは、コンバーターをご自身の Cloudflare アカウントへワンクリックでデプロイできましたが、この機能は廃止されました。変換はすべてこのデバイス上で行われ、アカウントもトークンも不要で、ご自身のサブスクリプションの取得以外にデータを送信することはありません。以前のバージョンでデプロイしたコンバーターは、ご自身の Cloudflare アカウントでそのまま動作し続けますが、本アプリはもう接続しません。他のアプリでそのアドレスを使い続けても、Cloudflare ダッシュボード（Workers & Pages → subscription-chain-converter → 設定 → 削除）で削除してもかまいません。ローカル変換に変更はありません。",
    ),
    "converterGuideRemovedTitle": MessageLookupByLibrary.simpleMessage(
      "クラウドデプロイ（廃止）",
    ),
    "converterGuideTitle": MessageLookupByLibrary.simpleMessage("コンバーターガイド"),
    "converterGuideUsageBody": MessageLookupByLibrary.simpleMessage(
      "ソース購読が使用量を報告する場合、コンバーターは全ソースの報告を合計し（有効期限は最も早いもの）、インポートした購読に表示します。3つの任意項目は報告のないソースの代替です。総トラフィック（数字のみはGB、1.5TBや500GBのような単位も可）、使用済みトラフィック、有効期限（YYYY-MM-DD、北京時間でその日の終わり）。ソースに使用量が表示されず表示したい場合以外は空欄にしてください。",
    ),
    "converterGuideUsageTitle": MessageLookupByLibrary.simpleMessage(
      "トラフィックと有効期限",
    ),
    "converterGuideWhatBody": MessageLookupByLibrary.simpleMessage(
      "一部の購読はこのアプリで使う前に変換が必要です。形式が異なり、ノードのグループ化やトラフィック・有効期限情報の引き継ぎが必要だからです。このコンバーターはすべてこのデバイス上で動作します。独立した変換サービスと同じ変換をローカルで行います。作るアカウントも、貼るトークンも、間のサーバーもありません。購読リンクを貼る（または既存の購読を選ぶ）→変換をタップ→結果が通常の購読としてインポートされます。後でその購読を更新すると変換がこのデバイスで再実行され、新しいノードが同じグループとルールで届きます。",
    ),
    "converterGuideWhatTitle": MessageLookupByLibrary.simpleMessage("これは何ですか"),
    "converterImport": MessageLookupByLibrary.simpleMessage("変換してインポート"),
    "converterImportButton": MessageLookupByLibrary.simpleMessage("変換してインポート"),
    "converterImportDesc": MessageLookupByLibrary.simpleMessage(
      "購読をローカルで変換してインポート",
    ),
    "converterImportDone": MessageLookupByLibrary.simpleMessage(
      "変換して購読としてインポートしました。",
    ),
    "converterLocalNote": MessageLookupByLibrary.simpleMessage(
      "変換はすべてこのデバイス上で実行されます。ソースがどこかにアップロードされることはありません。ネットワークリクエストは自分の購読アドレスの取得だけです。",
    ),
    "converterNameLabel": MessageLookupByLibrary.simpleMessage(
      "サブスクリプション名（任意）",
    ),
    "converterPickExisting": MessageLookupByLibrary.simpleMessage("既存の購読を使う"),
    "converterPreviewDroppedLabel": MessageLookupByLibrary.simpleMessage(
      "除外された無効なノード",
    ),
    "converterPreviewFailClosedDialerLabel":
        MessageLookupByLibrary.simpleMessage("ブロックされたチェーン接続ノード（入口なし）"),
    "converterPreviewGroupsLabel": MessageLookupByLibrary.simpleMessage(
      "プロキシグループ",
    ),
    "converterPreviewNodesLabel": MessageLookupByLibrary.simpleMessage("ノード"),
    "converterPreviewTitle": MessageLookupByLibrary.simpleMessage("変換結果"),
    "converterReadinessDanglingMember": MessageLookupByLibrary.simpleMessage(
      "グループが存在しないメンバーを参照しています",
    ),
    "converterReadinessDanglingProvider": MessageLookupByLibrary.simpleMessage(
      "ルールが存在しないルールセットを参照しています",
    ),
    "converterReadinessDanglingTarget": MessageLookupByLibrary.simpleMessage(
      "ルールが存在しないグループを指しています",
    ),
    "converterReadinessDuplicate": MessageLookupByLibrary.simpleMessage(
      "ノード名が重複しています",
    ),
    "converterReadinessEmptyGroup": MessageLookupByLibrary.simpleMessage(
      "空のグループがあります",
    ),
    "converterReadinessIssues": MessageLookupByLibrary.simpleMessage(
      "準備チェックで問題が見つかりました：",
    ),
    "converterReadinessMissingMatch": MessageLookupByLibrary.simpleMessage(
      "MATCH フォールバックルールがありません",
    ),
    "converterReadinessNoProxies": MessageLookupByLibrary.simpleMessage(
      "使用可能なノードがありません",
    ),
    "converterReadinessOk": MessageLookupByLibrary.simpleMessage(
      "準備チェック：合格 — ノード、グループ、ルール参照は完全です。",
    ),
    "converterSourcesHint": MessageLookupByLibrary.simpleMessage(
      "購読リンクまたはノードリンクを1行に1つ、または | 区切りで。複数は1つの設定に統合されます",
    ),
    "converterSourcesLabel": MessageLookupByLibrary.simpleMessage(
      "変換元サブスクリプション URL",
    ),
    "converterTitle": MessageLookupByLibrary.simpleMessage("サブスクリプション変換"),
    "converterTrafficLabel": MessageLookupByLibrary.simpleMessage(
      "総トラフィック（任意）",
    ),
    "converterUsageHint": MessageLookupByLibrary.simpleMessage(
      "ソース自体が使用量を報告しない場合のみ使われます。例：合計1.5TB、使用200GB、期限2027-01-01。",
    ),
    "converterUsedLabel": MessageLookupByLibrary.simpleMessage(
      "使用済みトラフィック（任意）",
    ),
    "copiedPackageName": MessageLookupByLibrary.simpleMessage("パッケージ名をコピーしました"),
    "copiedToClipboard": MessageLookupByLibrary.simpleMessage(
      "クリップボードにコピーしました",
    ),
    "copy": MessageLookupByLibrary.simpleMessage("コピー"),
    "copyEnvVar": MessageLookupByLibrary.simpleMessage("環境変数をコピー"),
    "copyLink": MessageLookupByLibrary.simpleMessage("リンクをコピー"),
    "copySuccess": MessageLookupByLibrary.simpleMessage("コピー成功"),
    "core": MessageLookupByLibrary.simpleMessage("カーネル"),
    "coreAuthorizeFailed": MessageLookupByLibrary.simpleMessage(
      "コアの認可を完了できませんでした。下の元のメッセージを展開すると手動コマンドが表示されます。",
    ),
    "coreCapabilityNotEffective": MessageLookupByLibrary.simpleMessage(
      "コアの権限付与が有効になっていません：実行中のコアに CAP_NET_ADMIN がなく、TUN が動作しない可能性があります",
    ),
    "coreConnected": MessageLookupByLibrary.simpleMessage("接続済み"),
    "coreErrorUnknown": MessageLookupByLibrary.simpleMessage(
      "コアが原因を特定できないエラーを報告しました。下の元のメッセージを展開して表示またはコピーできます。",
    ),
    "coreInfo": MessageLookupByLibrary.simpleMessage("カーネル情報"),
    "coreLostRestarting": MessageLookupByLibrary.simpleMessage(
      "プロキシコアが予期せず停止し、自動再起動しています。再起動が完了するまでトラフィックはプロキシで保護されません。",
    ),
    "coreLostStopped": MessageLookupByLibrary.simpleMessage(
      "プロキシコアが停止し、自動再起動を実行できませんでした。現在トラフィックはプロキシで保護されていません。コアまたはアプリを手動で再起動してください。",
    ),
    "coreMasqueTunnelClosed": MessageLookupByLibrary.simpleMessage(
      "接続に失敗しました：MASQUE（WARP）トンネル接続が閉じられ、データを送信できませんでした。少し待って再試行してください。繰り返す場合は別の入口ノードか出口ノードを試してください。",
    ),
    "coreMountNosuid": MessageLookupByLibrary.simpleMessage(
      "コアが nosuid でマウントされたファイルシステム上にあるため、ファイルケーパビリティと setuid は有効になりません",
    ),
    "coreNodeConnectCanceled": MessageLookupByLibrary.simpleMessage(
      "接続に失敗しました：この接続試行はキャンセルされました。しばらくして再試行し、繰り返す場合は別の入口または出口ノードをお試しください。",
    ),
    "coreNodeConnectFailed": MessageLookupByLibrary.simpleMessage(
      "接続に失敗しました：サーバーに到達できませんでした。ネットワークを確認するか、別のノードを試してください。",
    ),
    "coreNodeConnectRefused": MessageLookupByLibrary.simpleMessage(
      "接続に失敗しました：サーバーが接続を拒否しました。ノードが使えなくなっている可能性があります。別のノードを試してください。",
    ),
    "coreNodeConnectTimeout": MessageLookupByLibrary.simpleMessage(
      "接続に失敗しました：サーバーへの接続がタイムアウトしました。ノードが利用できない可能性があります。別のノードを試すか、後で再試行してください。",
    ),
    "coreNodeConnectionClosed": MessageLookupByLibrary.simpleMessage(
      "接続に失敗しました：ノードとの接続が閉じられ、データを送れませんでした。しばらくして再試行し、繰り返す場合は別の入口または出口ノードをお試しください。",
    ),
    "coreNodeDnsFailed": MessageLookupByLibrary.simpleMessage(
      "接続に失敗しました：DNS 解決に失敗しました。ネットワークと DNS 設定を確認するか、別のノードを試してください。",
    ),
    "coreNodeDnsTunTransition": MessageLookupByLibrary.simpleMessage(
      "接続に失敗しました：トンネル切替中で DNS 解決が完了しませんでした。切替完了後に再試行してください。繰り返す場合はノードとネットワークを確認してください。",
    ),
    "coreNodeTlsFailed": MessageLookupByLibrary.simpleMessage(
      "接続に失敗しました：サーバーとの安全な接続（TLS）を確立できませんでした。ノード設定が誤っている可能性があります。確認するか別のノードを試してください。",
    ),
    "coreSocketError": MessageLookupByLibrary.simpleMessage(
      "コアとのローカル接続で問題が発生しました。下の元のメッセージを展開して表示またはコピーできます。繰り返す場合はアプリを再起動してください。",
    ),
    "coreStatus": MessageLookupByLibrary.simpleMessage("コア負荷詳細"),
    "coreSuspended": MessageLookupByLibrary.simpleMessage("一時停止中"),
    "coreWireGuardHandshakeFailed": MessageLookupByLibrary.simpleMessage(
      "接続に失敗しました：出口の WireGuard ハンドシェイクが完了しませんでした。後で再試行するか、入口／出口ノードを切り替えてください。",
    ),
    "coreWireGuardServerDnsFailed": MessageLookupByLibrary.simpleMessage(
      "接続に失敗しました：出口の WireGuard サーバーアドレスを解決できませんでした。出口の設定を確認するか、後で再試行してください。",
    ),
    "coreXhttpTransportRejected": MessageLookupByLibrary.simpleMessage(
      "接続に失敗しました：入口ノードのトランスポートがサーバーに拒否されました（xhttp リクエストが受け付けられませんでした）。別の入口ノードを試すか、このノードのトランスポート設定を確認してください。",
    ),
    "country": MessageLookupByLibrary.simpleMessage("地域"),
    "countryOrRegion": MessageLookupByLibrary.simpleMessage("国 / 地域"),
    "crashTest": MessageLookupByLibrary.simpleMessage("クラッシュテスト"),
    "create": MessageLookupByLibrary.simpleMessage("作成"),
    "creationTime": MessageLookupByLibrary.simpleMessage("作成日時"),
    "cubeGrid": MessageLookupByLibrary.simpleMessage("キューブグリッド"),
    "currentNode": MessageLookupByLibrary.simpleMessage("現在のノード"),
    "currentNodeAvailable": MessageLookupByLibrary.simpleMessage("現在のノードは利用可能"),
    "currentNodeUnavailable": MessageLookupByLibrary.simpleMessage(
      "現在のノードは利用不可",
    ),
    "currentNodeUnknown": MessageLookupByLibrary.simpleMessage("ノードの状態は不明"),
    "currentRulesAutonomous": MessageLookupByLibrary.simpleMessage(
      "現在のルール：自主振り分け",
    ),
    "currentRulesManaged": MessageLookupByLibrary.simpleMessage("現在のルール：管理モード"),
    "currentSelection": MessageLookupByLibrary.simpleMessage("現在の選択"),
    "currentTheme": MessageLookupByLibrary.simpleMessage("現在のテーマ"),
    "custom": MessageLookupByLibrary.simpleMessage("カスタム"),
    "customDashboardTitle": MessageLookupByLibrary.simpleMessage("カスタムタイトル"),
    "customRuleSetUrl": MessageLookupByLibrary.simpleMessage("カスタムルールセット URL"),
    "customScriptOptions": MessageLookupByLibrary.simpleMessage("カスタムルール"),
    "customUrl": MessageLookupByLibrary.simpleMessage("カスタムURL"),
    "cut": MessageLookupByLibrary.simpleMessage("切り取り"),
    "daemonGuideNotes": MessageLookupByLibrary.simpleMessage(
      "ウォッチドッグが触れるのは、このアプリ自身のチェーン、ルール、プログラムだけです。他のアプリのファイアウォール状態を編集することは決してありません。プロキシと一緒に停止します。",
    ),
    "daemonGuidePrereq": MessageLookupByLibrary.simpleMessage(
      "ルートモードが動いていることだけが必要です。ウォッチドッグはすべてのルートモードの一部で、VPN モードでは何もしません。追加のインストールは不要です。",
    ),
    "daemonGuideScenes": MessageLookupByLibrary.simpleMessage(
      "テザリングを使うときや、ネットワークを頻繁に切り替えるときはオンのままにしてください。ホットスポットのインターフェースは現れたり消えたりします。ウォッチドッグがないと、取り込みルールが新しいインターフェースを静かに見逃してしまいます。",
    ),
    "daemonGuideSteps": MessageLookupByLibrary.simpleMessage(
      "1. 既定でオンです（設定：ルールウォッチドッグ）。\n2. ルートモードの実行中、ローカルアドレスとテザリング用インターフェースを監視し、変化したらそのモードのルールを再適用します。\n3. オフにするのはデバッグのときだけにしてください。モードは動き続けますが、ネットワーク変化時のルール更新は止まります。",
    ),
    "daemonGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "ネットワーク変更後にルールが古いままに見える：ウォッチドッグがオンか確認し、プロキシを一度停止して開始してください。\n異常終了後の残り物：次回起動時にウォッチドッグがそのモードのクリーンアップを実行します。それでも残る場合は、ダッシュボードからプロキシを停止すると同じクリーンアップが実行されます。",
    ),
    "dancingSquare": MessageLookupByLibrary.simpleMessage("ダンシングスクエア"),
    "dark": MessageLookupByLibrary.simpleMessage("ダーク"),
    "darkIcon": MessageLookupByLibrary.simpleMessage("ダークアイコン"),
    "darkIconDesc": MessageLookupByLibrary.simpleMessage("アプリアイコンをダーク系に切り替え"),
    "dashboard": MessageLookupByLibrary.simpleMessage("ホーム"),
    "dashboardAverage": m24,
    "dashboardTotal": MessageLookupByLibrary.simpleMessage("合計"),
    "dataAutoUpdate": MessageLookupByLibrary.simpleMessage("データ自動更新"),
    "dataAutoUpdateDesc": MessageLookupByLibrary.simpleMessage(
      "地理データと組み込みスクリプトを毎日自動更新",
    ),
    "davCredentialsNotRestored": MessageLookupByLibrary.simpleMessage(
      "このバックアップの WebDAV ユーザー名とパスワードは復号できませんでした（別の端末または別のインストールで作成された可能性があります）。空欄にしました。バックアップ設定で再入力してください。",
    ),
    "davHttpWarning": MessageLookupByLibrary.simpleMessage(
      "この WebDAV アドレスは暗号化されていない HTTP を使用しています。ユーザー名、パスワード、バックアップデータが平文で送信され、経路上の第三者に読まれる可能性があります。HTTPS アドレスを使用するか、完全に信頼できるネットワークでのみ続行してください。",
    ),
    "davUseHttpAnyway": MessageLookupByLibrary.simpleMessage("HTTP のまま使用"),
    "days": m25,
    "defaultGateway": MessageLookupByLibrary.simpleMessage("ゲートウェイ"),
    "defaultNameserver": MessageLookupByLibrary.simpleMessage("デフォルトDNSサーバー"),
    "defaultNameserverDesc": MessageLookupByLibrary.simpleMessage("DNSサーバーの解決"),
    "defaultSort": MessageLookupByLibrary.simpleMessage("デフォルト順"),
    "defaultText": MessageLookupByLibrary.simpleMessage("デフォルト"),
    "delay": MessageLookupByLibrary.simpleMessage("レイテンシ"),
    "delayAnimation": MessageLookupByLibrary.simpleMessage("テストアニメーション"),
    "delayAnimationDesc": MessageLookupByLibrary.simpleMessage(
      "テスト中の表示アニメーションを変更",
    ),
    "delayHistoryEmpty": MessageLookupByLibrary.simpleMessage(
      "まだ記録がありません。遅延テストを実行すると結果がここに表示されます。",
    ),
    "delayHistoryOff": MessageLookupByLibrary.simpleMessage("記録はオフです"),
    "delayHistoryOffDesc": MessageLookupByLibrary.simpleMessage(
      "オンにすると、今後の遅延テスト結果がこの端末に7日間だけ保存され、速く安定したノードを確認できます。データが端末の外に出ることはありません。",
    ),
    "delayHistoryUsage": m26,
    "delaySort": MessageLookupByLibrary.simpleMessage("レイテンシ順"),
    "delete": MessageLookupByLibrary.simpleMessage("削除"),
    "deleteMemberTip": m27,
    "deleteMultipTip": m28,
    "deleteTip": m29,
    "deleteTunnel": MessageLookupByLibrary.simpleMessage("転送削除"),
    "desc": MessageLookupByLibrary.simpleMessage(
      "Angela MihomoはMihomoコアを基盤とするクロスプラットフォームなプロキシクライアントです。チェーンプロキシ、システムレベルの漏洩防止、すぐに使える体験に注力し、GPL-3.0ライセンスのもとで独自に開発・公開されています。",
    ),
    "destination": MessageLookupByLibrary.simpleMessage("宛先アドレス"),
    "destinationGeoIP": MessageLookupByLibrary.simpleMessage("宛先GeoIP"),
    "destinationIPASN": MessageLookupByLibrary.simpleMessage("宛先IP ASN"),
    "details": MessageLookupByLibrary.simpleMessage("詳細"),
    "detectionTip": MessageLookupByLibrary.simpleMessage(
      "サードパーティAPIを使用しているため、参考値です",
    ),
    "developerMode": MessageLookupByLibrary.simpleMessage("開発者モード"),
    "developerModeDesc": MessageLookupByLibrary.simpleMessage(
      "ログやデバッグ用の項目が増えます。通常は不要です",
    ),
    "developerModeEnableTip": MessageLookupByLibrary.simpleMessage(
      "開発者モードが有効になりました。",
    ),
    "diagnosisAdviceFailed": MessageLookupByLibrary.simpleMessage(
      "記録では、印の段階で途切れています。証拠行は記録そのものです。まずその段階を直すか、下でプレビュー付きでルールを追加してください。",
    ),
    "diagnosisAdviceUnknown": MessageLookupByLibrary.simpleMessage(
      "この記録には失敗の証拠がある段階がないため、推測しません。アプリがまだ失敗するなら、もう一度実行して最新の接続を確認してください。",
    ),
    "dialerIp4pConvert": MessageLookupByLibrary.simpleMessage("IP4P変換有効化"),
    "dialerIp4pConvertDesc": MessageLookupByLibrary.simpleMessage(
      "IP4P アドレスを通常の IPv6 に変換",
    ),
    "direct": MessageLookupByLibrary.simpleMessage("ダイレクト"),
    "directNameserver": MessageLookupByLibrary.simpleMessage("直連用DNS"),
    "directNameserverDesc": MessageLookupByLibrary.simpleMessage("直連ドメインの解決"),
    "directNameserverFollowPolicy": MessageLookupByLibrary.simpleMessage(
      "直連DNSもポリシーに従う",
    ),
    "directNameserverFollowPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "直接 DNS も振り分けルールに従う",
    ),
    "disableQuic": MessageLookupByLibrary.simpleMessage("QUIC無効化"),
    "disableQuicDesc": MessageLookupByLibrary.simpleMessage(
      "特定の通信問題を緩和するためQUICを無効化",
    ),
    "disableQuicManagedDesc": MessageLookupByLibrary.simpleMessage(
      "スクリプト有効時は QUIC 無効化は適用されません",
    ),
    "disabled": MessageLookupByLibrary.simpleMessage("無効"),
    "disclaimer": MessageLookupByLibrary.simpleMessage("免責事項"),
    "disclaimerDesc": MessageLookupByLibrary.simpleMessage(
      "本アプリはオープンソースの無料ソフトウェアであり、個人的な学習・研究目的でのみ提供されています。プロキシ事業者の行為は本アプリと一切関係ありません。",
    ),
    "discoverNewVersion": MessageLookupByLibrary.simpleMessage(
      "新しいバージョンが見つかりました",
    ),
    "discovery": MessageLookupByLibrary.simpleMessage("新バージョン検出"),
    "discussionGroup": MessageLookupByLibrary.simpleMessage("交流グループ"),
    "dnsCacheClearFailed": MessageLookupByLibrary.simpleMessage(
      "DNSキャッシュを消去できませんでした。コアが未準備か要求を拒否しました",
    ),
    "dnsCacheCleared": MessageLookupByLibrary.simpleMessage(
      "FakeIP と DNS キャッシュを消去しました",
    ),
    "dnsDesc": MessageLookupByLibrary.simpleMessage("DNS関連の設定を更新"),
    "dnsHijack": MessageLookupByLibrary.simpleMessage("DNSハイジャック"),
    "dnsHijackDesc": MessageLookupByLibrary.simpleMessage("システムDNSを引き継ぎ、コアで処理"),
    "dnsIpv6Desc": MessageLookupByLibrary.simpleMessage("DNS 応答に IPv6 アドレスを許可"),
    "dnsMode": MessageLookupByLibrary.simpleMessage("DNSモード"),
    "dnsModeFakeIpDesc": MessageLookupByLibrary.simpleMessage(
      "FakeIP を配布し、ドメイン名でルールを照合します。これが既定です。",
    ),
    "dnsModeHostsDesc": MessageLookupByLibrary.simpleMessage(
      "hosts 設定から名前を解決します。",
    ),
    "dnsModeNormalDesc": MessageLookupByLibrary.simpleMessage(
      "実 IP で応答し、IP でルールを照合します。",
    ),
    "dnsModeRedirHostDesc": MessageLookupByLibrary.simpleMessage(
      "fake-ip のようにドメイン名でルールを照合しますが、実 IP で応答します。",
    ),
    "dnsQuery": MessageLookupByLibrary.simpleMessage("DNS 検索"),
    "dnsQueryCompare": MessageLookupByLibrary.simpleMessage("比較"),
    "dnsQueryCompareDesc": MessageLookupByLibrary.simpleMessage(
      "ルール・システム DNS・指定サーバーで同時に解決し、汚染や分流の差を確認",
    ),
    "dnsQueryDesc": MessageLookupByLibrary.simpleMessage(
      "ドメインが実際にどの IP に解決されるかを確認。DNS ごとに比べて汚染もチェックできます",
    ),
    "dnsQueryDescShort": MessageLookupByLibrary.simpleMessage(
      "ドメインを解決しDNS結果を比較",
    ),
    "dnsQueryFakeIpOff": m30,
    "dnsQueryFakeIpOn": m31,
    "dnsQueryFilterBlackHit": MessageLookupByLibrary.simpleMessage("ブラックリスト該当"),
    "dnsQueryFilterBlackMiss": MessageLookupByLibrary.simpleMessage(
      "ブラックリスト対象外",
    ),
    "dnsQueryFilterRuleFake": MessageLookupByLibrary.simpleMessage(
      "ルール判定 fake-ip",
    ),
    "dnsQueryFilterRuleReal": MessageLookupByLibrary.simpleMessage(
      "ルール判定 real-ip",
    ),
    "dnsQueryFilterWhiteHit": MessageLookupByLibrary.simpleMessage("ホワイトリスト該当"),
    "dnsQueryFilterWhiteMiss": MessageLookupByLibrary.simpleMessage(
      "ホワイトリスト対象外",
    ),
    "dnsQueryHint": MessageLookupByLibrary.simpleMessage("ドメイン"),
    "dnsQueryHostsHit": m32,
    "dnsQueryNoRecords": MessageLookupByLibrary.simpleMessage("レコードなし"),
    "dnsQueryNormalMode": MessageLookupByLibrary.simpleMessage(
      "Normal：実 IP を返し、ルールは IP で照合します",
    ),
    "dnsQueryRedirHost": MessageLookupByLibrary.simpleMessage(
      "Redir-Host：実 IP を返し、接続時にドメインへ復元します",
    ),
    "dnsQueryServer": MessageLookupByLibrary.simpleMessage("DNS サーバー"),
    "dnsQueryServerHint": MessageLookupByLibrary.simpleMessage(
      "例: 1.1.1.1、https://cloudflare-dns.com/dns-query",
    ),
    "dnsQueryServerInvalid": MessageLookupByLibrary.simpleMessage(
      "DNS サーバーの形式が無効です",
    ),
    "dnsQueryStopped": MessageLookupByLibrary.simpleMessage(
      "プロキシ停止中のため「ルールに従う」は使用できません",
    ),
    "dnsQuerySystem": MessageLookupByLibrary.simpleMessage("システム DNS"),
    "dnsQueryViaDirect": MessageLookupByLibrary.simpleMessage(
      "最終出口は DIRECT、コアがローカルで解決して直接接続",
    ),
    "dnsQueryViaDirectHosts": MessageLookupByLibrary.simpleMessage(
      "最終出口は DIRECT、Hosts のアドレスへ直接接続",
    ),
    "dnsQueryViaProxy": m33,
    "dnsQueryViaProxyHosts": m34,
    "dnsQueryViaReject": MessageLookupByLibrary.simpleMessage("ルールで拒否"),
    "dnsResolution": MessageLookupByLibrary.simpleMessage("DNS解決"),
    "doYouWantToPass": MessageLookupByLibrary.simpleMessage("許可しますか："),
    "domain": MessageLookupByLibrary.simpleMessage("ドメイン"),
    "doubleBounce": MessageLookupByLibrary.simpleMessage("ダブルバウンス"),
    "download": MessageLookupByLibrary.simpleMessage("受信"),
    "downloadSpeed": MessageLookupByLibrary.simpleMessage("ダウンロード速度"),
    "dozeSuspend": MessageLookupByLibrary.simpleMessage("スリープ連携"),
    "dozeSuspendDesc": MessageLookupByLibrary.simpleMessage(
      "OSのDozeスリープモードに同期",
    ),
    "dualRing": MessageLookupByLibrary.simpleMessage("デュアルリング"),
    "dualSwitchGuideBody": MessageLookupByLibrary.simpleMessage(
      "デスクトップでは両方同時オンが通常の既定です。重複ではなく分担です。\n\nシステムプロキシに従うアプリはこの端末の混合ポートへ直接つなぎ、コアは完全なドメイン名を受け取ります。プロキシを無視するアプリ（ゲーム、UDP、独自のネットワークスタックなど）はTUNがIP層で受け止めます。ローカルポートへ戻るループバック通信はTUNに入らないため、循環も二重処理もありません。\n\nシステムプロキシのみ：プロキシを無視するアプリはコアを迂回して直通し、漏れます。TUNのみ：使えますがドメイン直達の経路を失い、ドメインはfake-ip対応表かスニッフィングで補うしかなく、ルール判定の精度が一段落ちます。\n\nAndroidは異なります。システムプロキシはVPNサービス（VpnService）経由でしかアプリに渡せません。システムプロキシのみオンでVPNがオフのときは、プロキシを通知するだけのルートなしVPNサービスを確立し、通信は一切捕捉しません（VPNアイコンは表示されます）。プロキシ対応アプリはコアを使い、それ以外は直通して漏れます。デスクトップのシステムプロキシのみと同じです。Android 10未満では使えません。",
    ),
    "dualSwitchGuideTitle": MessageLookupByLibrary.simpleMessage(
      "TUNとシステムプロキシ：同時オンの分担",
    ),
    "dynamicColor": MessageLookupByLibrary.simpleMessage("動的カラー"),
    "edit": MessageLookupByLibrary.simpleMessage("編集"),
    "editRoute": MessageLookupByLibrary.simpleMessage("振り分けを編集"),
    "editTunnel": MessageLookupByLibrary.simpleMessage("転送編集"),
    "editUser": MessageLookupByLibrary.simpleMessage("ユーザーを編集"),
    "emptyTip": m35,
    "enableOverride": MessageLookupByLibrary.simpleMessage("オーバーライド有効化"),
    "enableOverrideDesc": MessageLookupByLibrary.simpleMessage("実行前に上書きを適用"),
    "enableRecording": MessageLookupByLibrary.simpleMessage("記録をオンにする"),
    "enableTraySpeed": MessageLookupByLibrary.simpleMessage("速度表示"),
    "enableTraySpeedDesc": MessageLookupByLibrary.simpleMessage(
      "メニューバーに通信速度を表示",
    ),
    "enabled": MessageLookupByLibrary.simpleMessage("有効"),
    "endpointIndependentNat": MessageLookupByLibrary.simpleMessage("NAT強化"),
    "endpointIndependentNatConfirmDesc": MessageLookupByLibrary.simpleMessage(
      "Endpoint-Independent NATを有効にするとパフォーマンスがわずかに低下する場合があります。必要な場合のみ設定してください",
    ),
    "endpointIndependentNatDesc": MessageLookupByLibrary.simpleMessage(
      "UDP / P2Pアプリの通信体験を最適化",
    ),
    "enhanceCatBackground": MessageLookupByLibrary.simpleMessage("バックグラウンドと維持"),
    "enhanceCatConnection": MessageLookupByLibrary.simpleMessage("接続とトラフィック"),
    "enhanceCatEngine": MessageLookupByLibrary.simpleMessage("エンジンと性能"),
    "enhanceCatSystem": MessageLookupByLibrary.simpleMessage("システムと通知"),
    "entries": MessageLookupByLibrary.simpleMessage("件"),
    "exclude": MessageLookupByLibrary.simpleMessage("タスク一覧で非表示"),
    "excludeChina": MessageLookupByLibrary.simpleMessage("中国通信を除外"),
    "excludeChinaDesc": MessageLookupByLibrary.simpleMessage(
      "中国のQUIC通信を許可（他は遮断）",
    ),
    "excludeDesc": MessageLookupByLibrary.simpleMessage("最近のタスク履歴からアプリを隠す"),
    "existsTip": m36,
    "exit": MessageLookupByLibrary.simpleMessage("終了"),
    "exitHealthConsistency": MessageLookupByLibrary.simpleMessage("出口の一貫性"),
    "exitHealthConsistent": MessageLookupByLibrary.simpleMessage("一致"),
    "exitHealthDesc": MessageLookupByLibrary.simpleMessage(
      "出口の確認には Cloudflare と ip.sb の trace エコー端点にのみ接続し、ASN と国は端末内のローカルデータベースで判定します。出口情報が第三者の診断サイトへ送られることはありません。タップしたときだけ実行します。",
    ),
    "exitHealthFailed": MessageLookupByLibrary.simpleMessage(
      "チェック失敗：プローブが応答しません。接続を確認して再試行してください。",
    ),
    "exitHealthInconsistent": MessageLookupByLibrary.simpleMessage(
      "不一致（2 つのソースで国が異なる）",
    ),
    "exitHealthIpv4Exit": MessageLookupByLibrary.simpleMessage("IPv4 出口"),
    "exitHealthIpv6Exit": MessageLookupByLibrary.simpleMessage("IPv6 出口"),
    "exitHealthIpv6Leak": MessageLookupByLibrary.simpleMessage("IPv6 リーク"),
    "exitHealthLeakConfirmed": MessageLookupByLibrary.simpleMessage(
      "リークあり（IPv6 出口が別の ASN・別の国）",
    ),
    "exitHealthNoAnswer": MessageLookupByLibrary.simpleMessage("応答なし"),
    "exitHealthNoIpv4": MessageLookupByLibrary.simpleMessage(
      "比較する IPv4 出口がありません",
    ),
    "exitHealthNoIpv6": MessageLookupByLibrary.simpleMessage("IPv6 出口なし"),
    "exitHealthNoLeak": MessageLookupByLibrary.simpleMessage(
      "リークなし（IPv4 出口と同じ ASN）",
    ),
    "exitHealthRun": MessageLookupByLibrary.simpleMessage("チェック開始"),
    "exitHealthSourceCloudflare": MessageLookupByLibrary.simpleMessage(
      "Cloudflare から見た出口",
    ),
    "exitHealthSourceIpSb": MessageLookupByLibrary.simpleMessage(
      "ip.sb から見た出口",
    ),
    "exitHealthSuspicious": MessageLookupByLibrary.simpleMessage(
      "要注意（別の ASN、同じ国）",
    ),
    "exitHealthTitle": MessageLookupByLibrary.simpleMessage("出口ヘルスチェック"),
    "exitHealthUnknown": MessageLookupByLibrary.simpleMessage(
      "判定不可（ASN または国が不足）",
    ),
    "expand": MessageLookupByLibrary.simpleMessage("標準"),
    "experimental": MessageLookupByLibrary.simpleMessage("実験的機能"),
    "experimentalDesc": MessageLookupByLibrary.simpleMessage(
      "実験的設定（注意してご使用ください）",
    ),
    "expirationTime": MessageLookupByLibrary.simpleMessage("有効期限"),
    "expired": MessageLookupByLibrary.simpleMessage("期限切れ"),
    "export": MessageLookupByLibrary.simpleMessage("エクスポート"),
    "exportFile": MessageLookupByLibrary.simpleMessage("ファイルをエクスポート"),
    "exportLogs": MessageLookupByLibrary.simpleMessage("ログをエクスポート"),
    "exportSuccess": MessageLookupByLibrary.simpleMessage("エクスポート成功"),
    "expressiveScheme": MessageLookupByLibrary.simpleMessage("エクスプレッシブ"),
    "externalController": MessageLookupByLibrary.simpleMessage("外部制御"),
    "externalControllerDesc": MessageLookupByLibrary.simpleMessage(
      "既定ではオフ。有効にすると 127.0.0.1 のみで待ち受け、下のシークレットが必須です。他の端末からは接続できません。",
    ),
    "externalLink": MessageLookupByLibrary.simpleMessage("外部リンク"),
    "externalResources": MessageLookupByLibrary.simpleMessage("外部リソース"),
    "fadingCircle": MessageLookupByLibrary.simpleMessage("フェードサークル"),
    "fadingCube": MessageLookupByLibrary.simpleMessage("フェードキューブ"),
    "fadingFour": MessageLookupByLibrary.simpleMessage("フェードフォースクエア"),
    "fadingGrid": MessageLookupByLibrary.simpleMessage("フェードグリッド"),
    "fakeIpDisableMapping": MessageLookupByLibrary.simpleMessage(
      "FakeIP マッピングを無効化",
    ),
    "fakeIpDisableMappingDesc": MessageLookupByLibrary.simpleMessage(
      "FakeIP とドメインの対応を記録しない",
    ),
    "fakeIpFilterBlacklistDesc": MessageLookupByLibrary.simpleMessage(
      "リストにあるドメインは実 IP、その他はすべて FakeIP を受け取ります。",
    ),
    "fakeIpFilterMode": MessageLookupByLibrary.simpleMessage("FakeIPフィルターモード"),
    "fakeIpFilterModeDesc": MessageLookupByLibrary.simpleMessage(
      "FakeIPフィルターの動作モードを指定",
    ),
    "fakeIpFilterRuleDesc": MessageLookupByLibrary.simpleMessage(
      "フィルターリストをルールとして使い、ドメインごとに決めます。",
    ),
    "fakeIpFilterWhitelistDesc": MessageLookupByLibrary.simpleMessage(
      "リストにあるドメインだけが FakeIP を受け取り、その他はすべて実 IP を受け取ります。",
    ),
    "fakeipFilter": MessageLookupByLibrary.simpleMessage("FakeIPフィルターリスト"),
    "fakeipFilterDesc": MessageLookupByLibrary.simpleMessage(
      "リストのドメインは FakeIP を使わない",
    ),
    "fakeipRange": MessageLookupByLibrary.simpleMessage("FakeIP範囲"),
    "fakeipRangeV6": MessageLookupByLibrary.simpleMessage("FakeIPv6範囲"),
    "fakeipTtl": MessageLookupByLibrary.simpleMessage("FakeIP の有効期間"),
    "fallback": MessageLookupByLibrary.simpleMessage("フォールバックDNS"),
    "fallbackConcurrent": MessageLookupByLibrary.simpleMessage("フォールバック並行検索"),
    "fallbackConcurrentDesc": MessageLookupByLibrary.simpleMessage(
      "デフォルトDNSとフォールバックDNSを同時に照会",
    ),
    "fallbackDesc": MessageLookupByLibrary.simpleMessage("主に海外ドメインの解決に使用"),
    "fallbackDomainDesc": MessageLookupByLibrary.simpleMessage(
      "このリストのドメインは常に予備 DNS で解決します",
    ),
    "fallbackFilter": MessageLookupByLibrary.simpleMessage("フォールバックフィルター"),
    "fallbackIpcidrDesc": MessageLookupByLibrary.simpleMessage(
      "この範囲は汚染とみなし予備 DNS へ",
    ),
    "fast": MessageLookupByLibrary.simpleMessage("速い"),
    "fcmAndroidTip": MessageLookupByLibrary.simpleMessage(
      "システム権限の都合上、Android ではより正確な結果を得るため、ネットワーク設定の「VPNの迂回を許可」をオフにする必要がある場合があります",
    ),
    "fcmOptimization": MessageLookupByLibrary.simpleMessage("FCM最適化"),
    "fcmOptimizationDesc": MessageLookupByLibrary.simpleMessage(
      "FCM直連時の通信安定性を向上",
    ),
    "fcmTip": MessageLookupByLibrary.simpleMessage(
      "Firebase Cloud Messaging (FCM) はクロスプラットフォームのメッセージングソリューションです。接続の可否は端末とネットワーク環境に依存するため、表示結果は参考値です。",
    ),
    "fidelityScheme": MessageLookupByLibrary.simpleMessage("フィデリティ"),
    "file": MessageLookupByLibrary.simpleMessage("ファイル"),
    "fileDesc": MessageLookupByLibrary.simpleMessage("ローカル設定ファイルをアップロード"),
    "fileIsUpdate": MessageLookupByLibrary.simpleMessage(
      "ファイルが変更されました。保存しますか？",
    ),
    "filterSystemApp": MessageLookupByLibrary.simpleMessage("システムアプリを除外"),
    "findProcessAlwaysDesc": MessageLookupByLibrary.simpleMessage(
      "すべての接続について所有プロセスを調べます。プロセスルールの一致精度が最も高くなりますが、コストは少し上がります。",
    ),
    "findProcessMode": MessageLookupByLibrary.simpleMessage("プロセス検索"),
    "findProcessModeDesc": MessageLookupByLibrary.simpleMessage(
      "プロセス名をマッチングして検索",
    ),
    "findProcessOffDesc": MessageLookupByLibrary.simpleMessage(
      "プロセスを一切調べません。プロセス名ルールは一致せず、コストは最小です。",
    ),
    "findProcessStrictDesc": MessageLookupByLibrary.simpleMessage(
      "ルールがプロセス名を必要とするときだけプロセスを調べます。これが既定です。",
    ),
    "flagged": MessageLookupByLibrary.simpleMessage("フラグ付き"),
    "flushDnsOnNetworkChange": MessageLookupByLibrary.simpleMessage(
      "DNS キャッシュをクリア",
    ),
    "flushDnsOnNetworkChangeDesc": MessageLookupByLibrary.simpleMessage(
      "ネットワーク変更時に DNS キャッシュをクリア",
    ),
    "foldingCube": MessageLookupByLibrary.simpleMessage("フォールディングキューブ"),
    "fontFamily": MessageLookupByLibrary.simpleMessage("フォント"),
    "forceDnsMapping": MessageLookupByLibrary.simpleMessage("強制DNSマッピング"),
    "forceDnsMappingDesc": MessageLookupByLibrary.simpleMessage(
      "DNS 結果でドメインを接続に対応付け",
    ),
    "forceDomain": MessageLookupByLibrary.simpleMessage("対象ドメイン"),
    "forceDomainDesc": MessageLookupByLibrary.simpleMessage("リストのドメインを常に検査"),
    "forceGCDesc": MessageLookupByLibrary.simpleMessage(
      "カーネルのメモリGCを強制実行しますか？（実験的機能）",
    ),
    "forceGCTitle": MessageLookupByLibrary.simpleMessage("強制ガベージコレクション"),
    "formatError": MessageLookupByLibrary.simpleMessage(
      "形式が正しくありません。入力欄のヒントと照らし合わせて修正し、再試行してください。",
    ),
    "fourColumns": MessageLookupByLibrary.simpleMessage("4列"),
    "frontMissing": m37,
    "frontProxy": MessageLookupByLibrary.simpleMessage("前置プロキシ"),
    "frontUdpUnsupported": MessageLookupByLibrary.simpleMessage(
      "現在の前置ノードは UDP に対応していません。設定を確認してください",
    ),
    "fruitSaladScheme": MessageLookupByLibrary.simpleMessage("フルーツサラダ"),
    "fullRestart": MessageLookupByLibrary.simpleMessage("コールド再起動"),
    "fullRestartDesc": MessageLookupByLibrary.simpleMessage(
      "カーネルを完全に再起動し、メモリをより確実に解放",
    ),
    "gcStats": MessageLookupByLibrary.simpleMessage("GC 回数 / CPU"),
    "general": MessageLookupByLibrary.simpleMessage("一般"),
    "generalDesc": MessageLookupByLibrary.simpleMessage("全般設定を変更"),
    "generate": MessageLookupByLibrary.simpleMessage("生成"),
    "generateFromPrivateKey": MessageLookupByLibrary.simpleMessage("秘密鍵から生成"),
    "generateSecret": MessageLookupByLibrary.simpleMessage("生成"),
    "geoBuiltInResources": MessageLookupByLibrary.simpleMessage("GEO 組み込みリソース"),
    "geoData": MessageLookupByLibrary.simpleMessage("Geoデータ"),
    "geoDataNotDownloaded": MessageLookupByLibrary.simpleMessage("未ダウンロード"),
    "geoDataUpToDate": MessageLookupByLibrary.simpleMessage("地理データは最新です"),
    "geoDataUpdate": MessageLookupByLibrary.simpleMessage("地理データを更新"),
    "geoDataUpdateFailed": MessageLookupByLibrary.simpleMessage(
      "地理データの更新に失敗しました。ネットワークを確認して再試行してください",
    ),
    "geoDataUpdated": MessageLookupByLibrary.simpleMessage("地理データを更新しました"),
    "geoDataVerifyFailed": MessageLookupByLibrary.simpleMessage(
      "ダウンロードした地理データの検証に失敗したため破棄しました。再試行してください",
    ),
    "geoItemUpdated": m38,
    "geoSyncAllDone": MessageLookupByLibrary.simpleMessage("地理データをすべて同期しました"),
    "geoSyncCancelled": MessageLookupByLibrary.simpleMessage(
      "都市データの同期がキャンセルされました",
    ),
    "geoSyncFailed": MessageLookupByLibrary.simpleMessage("地理データの同期に失敗しました"),
    "geoSyncFailedRemedy": MessageLookupByLibrary.simpleMessage(
      "上記の項目をダウンロードできませんでした。プロキシ接続が正常か確認してから再試行してください。",
    ),
    "geoUnsignedCustomSource": MessageLookupByLibrary.simpleMessage(
      "カスタムソース · 未署名（プロジェクト署名なし）",
    ),
    "geodataLoader": MessageLookupByLibrary.simpleMessage("GEO省メモリ"),
    "geodataLoaderDesc": MessageLookupByLibrary.simpleMessage(
      "メモリ消費を抑えたGEOローダーを使用",
    ),
    "geodataUse": MessageLookupByLibrary.simpleMessage("GEO読込"),
    "geoipCode": MessageLookupByLibrary.simpleMessage("GeoIPコード"),
    "geoipFilterDesc": MessageLookupByLibrary.simpleMessage(
      "IP の所在地で予備 DNS を検証",
    ),
    "gestureHintCollapseGroups": MessageLookupByLibrary.simpleMessage(
      "タイトルをダブルクリックで全グループを閉じる",
    ),
    "gestureHintCopy": MessageLookupByLibrary.simpleMessage("長押しまたは右クリックでコピー"),
    "gestureHintDelete": MessageLookupByLibrary.simpleMessage("長押しで削除"),
    "gestureHintDragMove": MessageLookupByLibrary.simpleMessage("長押しドラッグで移動"),
    "gestureHintDragSort": MessageLookupByLibrary.simpleMessage("ドラッグで並べ替え"),
    "gestureHintEdit": MessageLookupByLibrary.simpleMessage("長押しで編集"),
    "gestureHintExitDetail": MessageLookupByLibrary.simpleMessage("長押しで出口の詳細"),
    "gestureHintModeSheet": MessageLookupByLibrary.simpleMessage("長押しでモード設定"),
    "gestureHintNodeActions": MessageLookupByLibrary.simpleMessage(
      "長押しでプレビュー、右クリックでメニュー",
    ),
    "gestureHintProfileActions": MessageLookupByLibrary.simpleMessage(
      "長押しで設定プレビュー、右クリックでメニュー",
    ),
    "gestureHintRestartCore": MessageLookupByLibrary.simpleMessage(
      "長押しでコアを再起動",
    ),
    "getOriginRules": MessageLookupByLibrary.simpleMessage("元のルールを取得"),
    "global": MessageLookupByLibrary.simpleMessage("グローバル"),
    "globalDelayTest": MessageLookupByLibrary.simpleMessage("全体リンク遅延テスト"),
    "globalDelayTestDone": MessageLookupByLibrary.simpleMessage("テスト完了"),
    "globalDelayTestFailed": MessageLookupByLibrary.simpleMessage("失敗"),
    "globalDelayTesting": MessageLookupByLibrary.simpleMessage("テスト中"),
    "go": MessageLookupByLibrary.simpleMessage("移動"),
    "goDownload": MessageLookupByLibrary.simpleMessage("ダウンロードへ"),
    "groupNodeCount": m39,
    "groupOrderTip": MessageLookupByLibrary.simpleMessage(
      "上から順に照合されます。ドラッグで並べ替え",
    ),
    "guardianAphrodite": MessageLookupByLibrary.simpleMessage("アフロディーテ"),
    "guardianApollo": MessageLookupByLibrary.simpleMessage("アポロン"),
    "guardianAres": MessageLookupByLibrary.simpleMessage("アレス"),
    "guardianArtemis": MessageLookupByLibrary.simpleMessage("アルテミス"),
    "guardianAstraea": MessageLookupByLibrary.simpleMessage("アストライア"),
    "guardianHades": MessageLookupByLibrary.simpleMessage("ハデス"),
    "guardianHermes": MessageLookupByLibrary.simpleMessage("ヘルメス"),
    "guardianKronos": MessageLookupByLibrary.simpleMessage("クロノス"),
    "guardianLine": m40,
    "guardianPoseidon": MessageLookupByLibrary.simpleMessage("ポセイドン"),
    "guardianThemis": MessageLookupByLibrary.simpleMessage("テミス"),
    "guardianUranus": MessageLookupByLibrary.simpleMessage("ウラノス"),
    "guardianZeus": MessageLookupByLibrary.simpleMessage("ゼウス"),
    "guideAcademicBody": MessageLookupByLibrary.simpleMessage(
      "内容：学会・会議、研究データベース、ジャーナル、研究ツール（Hugging Face、Docker、Stack Overflow など）を独立グループにし、ジャーナルのログインや研究ダウンロードに安定した出口を選べます。\n既定：デフォルトプロキシ。購読を読み込めばそのまま使え、設定は不要です。\n操作：プロキシページで「学術科研」をタップし、長期的に安定したノードや地域グループを選びます。選ばなければデフォルトプロキシに従います。\n変更の影響：学術・研究ドメインだけに影響します。国内の学術サイトは直接接続のままで、他の振り分けは変わりません。\nよくある問題：ジャーナルが地域エラーを出す場合は、このグループを所属機関の地域の出口に切り替えて再読み込みしてください。ダウンロードが遅い場合は自動選択に切り替えてください。",
    ),
    "guideAcademicTitle": MessageLookupByLibrary.simpleMessage("学術・研究グループ"),
    "guideClearHealthBody": MessageLookupByLibrary.simpleMessage(
      "内容：記録サンプルとローカル履歴ファイルをすべて削除します。ノード、設定、現在の接続には影響しません。",
    ),
    "guideClearHealthTitle": MessageLookupByLibrary.simpleMessage("履歴を消去"),
    "guideCoexistenceBody": MessageLookupByLibrary.simpleMessage(
      "内容：内蔵グループネットワークとプロキシは TUN、DNS 経路、システムプロキシ設定を共有します。この一覧は面ごとにどちらが優先かを示します：tailnet ルート、MagicDNS 名、システムプロキシ回避、TUN キャプチャ、出口 DNS。既定ではエントリは起動ごとにオフで、オフの間 tailnet 通信は直接のままです。オンにすると tailnet アドレスはエントリへ、デバイス名はそのリゾルバで解決し、tailnet の名前と範囲がシステムプロキシ回避へ自動追加されるため、ブラウザが先にプロキシポートへ渡すことはありません。自分の回避リストは変更されず、オフでそのまま戻ります。要確認の行には直し方が書かれています。ここで自動変更はしません。",
    ),
    "guideCoexistenceTitle": MessageLookupByLibrary.simpleMessage("共存チェック"),
    "guideConcurrencyBody": MessageLookupByLibrary.simpleMessage(
      "内容：遅延テストで同時に測るノード数。既定：最大。テストで回線が乱れる場合は下げてください。テストのみに影響し、通常利用には影響しません。",
    ),
    "guideConcurrencyTitle": MessageLookupByLibrary.simpleMessage("同時実行数"),
    "guideDelayAnimationBody": MessageLookupByLibrary.simpleMessage(
      "内容：テスト中の遅延数値のアニメーション。既定：パルス、同期。見た目のみで、テストや切替には影響しません。",
    ),
    "guideDelayAnimationTitle": MessageLookupByLibrary.simpleMessage(
      "遅延アニメーション",
    ),
    "guideHistoryHealthBody": MessageLookupByLibrary.simpleMessage(
      "内容：自分の遅延テスト結果を7日間保持し、ノードごとに健全性スコア・可用率・中央値遅延に集計します。ノードをタップすると推移が見られます。スコアには3回以上のテストが必要です。記録は端末内のみで、アップロードされません。詳細には A–F グレード、減点内訳、p90 と安定性、現在の出口の到達性も表示されます。スループットは手動速度テストのみです。 スマート切替（既定オフ）を有効にすると自動グループが健全度で選択し、感度は鈍感/バランス/敏感の3段階。ネットワーク別分離では自宅Wi-Fiとモバイルの記録が分かれます。",
    ),
    "guideHistoryHealthTitle": MessageLookupByLibrary.simpleMessage("履歴の健全性"),
    "guideIconBody": MessageLookupByLibrary.simpleMessage(
      "内容：名前パターンでグループにアイコンを割り当てます。既定：内蔵ルール。見た目のみです。",
    ),
    "guideIconTitle": MessageLookupByLibrary.simpleMessage("アイコン設定"),
    "guideIntervalBody": MessageLookupByLibrary.simpleMessage(
      "内容：自動選択グループが背景で再テストする間隔。既定：各グループの設定（生成グループは3分）。短いほど反応は速いが通信量と電池を消費します。チェーン入口/出口の自動グループには保護下限が常に残ります。",
    ),
    "guideIntervalTitle": MessageLookupByLibrary.simpleMessage("テスト間隔"),
    "guideNodeExclusionBody": MessageLookupByLibrary.simpleMessage(
      "内容：名前がこのパターンに一致するノードを全グループから除きます。既定：空（除外なし）。使いたくないノードがある場合だけ変更してください。空になったグループは直接接続せず通信を拒否します。",
    ),
    "guideNodeExclusionTitle": MessageLookupByLibrary.simpleMessage("ノード除外"),
    "guidePrivacyModeBody": MessageLookupByLibrary.simpleMessage(
      "内容：画面に表示される購読・ノード・グループ名、ドメイン、IP、出口都市、アカウント識別子を一括で隠し、スクリーンショットや画面共有で漏れないようにします。既定はオフ。表示のみで、接続・保存設定・端末内診断は実値のまま、オフで元に戻ります。オンの間はバナーが表示されます。再起動で自動的にオフになります。ショートカット：ホームのタイトルを長押し（デスクトップでは右クリック）するとプライバシーモードに入ります。終了は上部のバナーをタップ。オンの間に再度長押ししてもオフにはなりません。",
    ),
    "guidePrivacyModeTitle": MessageLookupByLibrary.simpleMessage("プライバシーモード"),
    "guideRecordHealthBody": MessageLookupByLibrary.simpleMessage(
      "内容：テスト結果の保存を開始するスイッチ。既定：オフ（何も記録しません）。オンにした時点から手動・グループ・全体・切替時のテストを記録します。オフにすると記録は止まりますが、既存の記録は消去するか7日経つまで残ります。",
    ),
    "guideRecordHealthTitle": MessageLookupByLibrary.simpleMessage("遅延履歴を記録"),
    "guideRuleTargetsBody": MessageLookupByLibrary.simpleMessage(
      "接続からルールを追加する際の各宛先の結果：直接接続はプロキシを通しません（国内・プライベート・テールネットは既定で直接接続。国内と判定されない宛先では、実際のアドレスが露出するため警告の確認が必要です）。拒否は宛先を完全にブロックします。ポリシーグループは通信をそのグループに渡します。既定は決して GLOBAL にはなりません：国内は直接接続、それ以外はその接続が現在当たっているグループ、なければ既定プロキシグループです。",
    ),
    "guideTimeoutBody": MessageLookupByLibrary.simpleMessage(
      "内容：この時間内に応答しないノードは失敗とみなします。既定：5秒。速く測りたい場合は短く、遅いが使えるノードが常にタイムアウトする場合は長くしてください。",
    ),
    "guideTimeoutTitle": MessageLookupByLibrary.simpleMessage("タイムアウト"),
    "guideToleranceBody": MessageLookupByLibrary.simpleMessage(
      "内容：他のノードが現在よりこれを超えて速いときだけ自動グループが切り替わります。既定：各グループの設定（生成グループは200ms）。小さいほど最速を追い、大きいほど安定します。チェーン入口/出口には200msの下限が残ります。",
    ),
    "guideToleranceTitle": MessageLookupByLibrary.simpleMessage("遅延許容差"),
    "guideWeakNetworkBody": MessageLookupByLibrary.simpleMessage(
      "目的：物理的に弱い回線でも滑らかに保つことです——地下鉄、トンネル、地下室、高速鉄道での電波減衰、Wi-Fiと携帯回線の切替、基地局間のハンドオーバー、5G/4Gの降格と復帰、IPの変化、断続的な途切れ、高遅延・ジッター・パケットロス。ストリームを途切れさせず、停止を短くし、トンネルや切替の後は手動再接続なしで数秒で回復します。デフォルトでオン、良好な回線では何も変えません。\n\n切替時の動作：短い途切れの後、同じネットワークに戻った場合（トンネルの出入り、電波が一瞬消えた場合）は接続とDNSキャッシュを保持し、再送で接続が自ら復旧します。現在のノードは事前に温めます。本当の切替（Wi-Fiから携帯回線、長すぎる途切れ）では古い接続を即座に閉じ、DNSを消去し、新しい経路を温めて数秒で回復します。電波の縁で切替が頻発する場合は、毎回切断せず、安定するまで耐えます。\n\n弱い間はさらに：キャリアが待機中の接続を切らないようキープアライブを頻繁に送り、ジッターで良いノードを誤判定したり行き来したりしないよう速度判定を緩め、パケットロスでも解決できるようDNSに十分な時間を与えてキャッシュを保持し、UDPノードが全て失敗してTCPノードが正常ならUDP制限と判断して自動グループでTCP系ノードを優先します。判定は切替/途切れイベントと、多数のノードが同時に悪化する兆候から行い、単一ノードの故障では発動しません。\n\n手動設定の間隔・許容差・タイムアウトと手動選択のノードは変更しません。自動調整が不要ならオフにできます。オフでは切替処理が従来の動作に戻ります。",
    ),
    "guideWeakNetworkTitle": MessageLookupByLibrary.simpleMessage(
      "弱いネットワークへの適応",
    ),
    "harmonyFont": MessageLookupByLibrary.simpleMessage("フォント修復"),
    "harmonyFontDesc": MessageLookupByLibrary.simpleMessage(
      "表示異常を改善するため内蔵フォントを使用",
    ),
    "hasCacheChange": MessageLookupByLibrary.simpleMessage("変更をキャッシュしますか？"),
    "health": MessageLookupByLibrary.simpleMessage("健全性"),
    "healthAvailability": MessageLookupByLibrary.simpleMessage("可用率"),
    "healthCheckTimeout": MessageLookupByLibrary.simpleMessage("タイムアウト時間"),
    "healthCheckTimeoutDesc": MessageLookupByLibrary.simpleMessage(
      "ヘルスチェックのタイムアウト時間",
    ),
    "healthDeductionLine": m41,
    "healthDeductions": MessageLookupByLibrary.simpleMessage("減点の内訳"),
    "healthExcellent": MessageLookupByLibrary.simpleMessage("優秀"),
    "healthFair": MessageLookupByLibrary.simpleMessage("普通"),
    "healthGrade": m42,
    "healthInsufficient": MessageLookupByLibrary.simpleMessage("データ不足"),
    "healthLatencyDim": MessageLookupByLibrary.simpleMessage("通常の遅延"),
    "healthMedian": MessageLookupByLibrary.simpleMessage("中央値遅延"),
    "healthPoor": MessageLookupByLibrary.simpleMessage("不良"),
    "healthReachability": MessageLookupByLibrary.simpleMessage("現在の出口の到達性"),
    "healthReachabilityLine": m43,
    "healthReachabilityNone": MessageLookupByLibrary.simpleMessage(
      "現在の出口について、まだ判定の出た解除チェックがありません。これはチェック時点の出口の話で、特定ノードの話ではありません。",
    ),
    "healthSamples": m44,
    "healthScore": MessageLookupByLibrary.simpleMessage("健全性スコア"),
    "healthScored": m45,
    "healthSettings": MessageLookupByLibrary.simpleMessage("健康度設定"),
    "healthSort": MessageLookupByLibrary.simpleMessage("健全性順"),
    "healthStability": MessageLookupByLibrary.simpleMessage("安定性"),
    "healthThroughputNote": MessageLookupByLibrary.simpleMessage(
      "スループットは手動の速度テストでのみ測定し、自動では決して実行しません。自動切替は既存の自動グループ内のみで、手動選択を上書きしません。",
    ),
    "heapObjects": MessageLookupByLibrary.simpleMessage("ヒープオブジェクト"),
    "hideTimeoutProxies": MessageLookupByLibrary.simpleMessage("無効なノードを非表示"),
    "highPriority": MessageLookupByLibrary.simpleMessage("高優先度"),
    "highPriorityDesc": MessageLookupByLibrary.simpleMessage(
      "アプリとコアのプロセス優先度を向上",
    ),
    "highRefreshRate": MessageLookupByLibrary.simpleMessage("高リフレッシュレート"),
    "highRefreshRateDesc": MessageLookupByLibrary.simpleMessage(
      "最高リフレッシュレートを有効化",
    ),
    "historyEntries": MessageLookupByLibrary.simpleMessage("ログ/リクエスト履歴"),
    "historyHealth": MessageLookupByLibrary.simpleMessage("履歴の健全性"),
    "hitCount": m46,
    "homeBandOpacity": MessageLookupByLibrary.simpleMessage("パネルの不透明度"),
    "homeClear": MessageLookupByLibrary.simpleMessage("クリア"),
    "homeCustomBackground": MessageLookupByLibrary.simpleMessage("カスタム背景"),
    "homeDownloadLabel": MessageLookupByLibrary.simpleMessage("下り速度"),
    "homeDurationLabel": MessageLookupByLibrary.simpleMessage("接続時間"),
    "homeFollowDefault": MessageLookupByLibrary.simpleMessage("デフォルト"),
    "homeFontScale": MessageLookupByLibrary.simpleMessage("文字サイズ"),
    "homeGroupLabel": MessageLookupByLibrary.simpleMessage("ノード選択"),
    "homeIntranetFootnote": MessageLookupByLibrary.simpleMessage("半分マスク"),
    "homeLabelColor": MessageLookupByLibrary.simpleMessage("文字色"),
    "homeLayoutSettings": MessageLookupByLibrary.simpleMessage("レイアウト設定"),
    "homeMemoryFootnote": MessageLookupByLibrary.simpleMessage("コア使用量"),
    "homeModeLabel": MessageLookupByLibrary.simpleMessage("動作モード"),
    "homeModuleSpacing": MessageLookupByLibrary.simpleMessage("モジュール間隔"),
    "homePickImage": MessageLookupByLibrary.simpleMessage("画像を選択"),
    "homePowerHint": MessageLookupByLibrary.simpleMessage("長押しでコア再起動"),
    "homeResetItem": MessageLookupByLibrary.simpleMessage("リセット"),
    "homeSloganHint": MessageLookupByLibrary.simpleMessage(
      "Angela Mihomo を楽しんでください",
    ),
    "homeStatusLabel": MessageLookupByLibrary.simpleMessage("接続状態"),
    "homeSubscriptionLabel": MessageLookupByLibrary.simpleMessage(
      "現在のサブスクリプション",
    ),
    "homeSwitchOff": MessageLookupByLibrary.simpleMessage("オフ"),
    "homeSwitchOn": MessageLookupByLibrary.simpleMessage("オン"),
    "homeTrackWidth": MessageLookupByLibrary.simpleMessage("トラック幅"),
    "homeUploadLabel": MessageLookupByLibrary.simpleMessage("上り速度"),
    "homeZodiacLabel": MessageLookupByLibrary.simpleMessage("テーマ"),
    "host": MessageLookupByLibrary.simpleMessage("ホスト"),
    "hostsDesc": MessageLookupByLibrary.simpleMessage("プロファイルのHostsを追記"),
    "hotReload": MessageLookupByLibrary.simpleMessage("ホットリロード"),
    "hotReloadDesc": MessageLookupByLibrary.simpleMessage(
      "カーネルを動かしたまま、サブスクをより高速に切り替え",
    ),
    "hotkeyConflict": MessageLookupByLibrary.simpleMessage("ショートカットキーの競合"),
    "hotkeyManagement": MessageLookupByLibrary.simpleMessage("ショートカットキー管理"),
    "hotkeyManagementDesc": MessageLookupByLibrary.simpleMessage(
      "キーボードでアプリを操作",
    ),
    "hourGlass": MessageLookupByLibrary.simpleMessage("アワーグラス"),
    "hours": m47,
    "httpPortSniffer": MessageLookupByLibrary.simpleMessage("HTTPポート解析"),
    "icmpForwarding": MessageLookupByLibrary.simpleMessage("ICMP転送"),
    "icmpForwardingDesc": MessageLookupByLibrary.simpleMessage(
      "有効化するとICMP Pingをサポート",
    ),
    "icon": MessageLookupByLibrary.simpleMessage("アイコン"),
    "iconConfiguration": MessageLookupByLibrary.simpleMessage("アイコン設定"),
    "iconConfigurationDesc": MessageLookupByLibrary.simpleMessage(
      "プロキシグループのICONアイコンをカスタマイズ",
    ),
    "iconCount": m48,
    "iconSets": MessageLookupByLibrary.simpleMessage("アイコンセット"),
    "iconStyle": MessageLookupByLibrary.simpleMessage("アイコンスタイル"),
    "iconUrl": MessageLookupByLibrary.simpleMessage("アイコン URL"),
    "import": MessageLookupByLibrary.simpleMessage("インポート"),
    "importFailed": MessageLookupByLibrary.simpleMessage(
      "インポートに失敗しました。内容が完全で、対応している形式であることを確認してから再試行してください。",
    ),
    "importFile": MessageLookupByLibrary.simpleMessage("ファイルからインポート"),
    "importFromCode": MessageLookupByLibrary.simpleMessage("コードからインポート"),
    "importFromURL": MessageLookupByLibrary.simpleMessage("URLからインポート"),
    "importUrl": MessageLookupByLibrary.simpleMessage("URLからインポート"),
    "inUse": MessageLookupByLibrary.simpleMessage("現在使用中"),
    "inbound": MessageLookupByLibrary.simpleMessage("インバウンド"),
    "inboundWithUser": m49,
    "independentNodes": MessageLookupByLibrary.simpleMessage("独立ノード"),
    "infiniteTime": MessageLookupByLibrary.simpleMessage("無期限"),
    "init": MessageLookupByLibrary.simpleMessage("初期化"),
    "injectNode": MessageLookupByLibrary.simpleMessage("この設定に注入"),
    "injectNodeDesc": MessageLookupByLibrary.simpleMessage(
      "非マネージドモードでは現在の設定にのみ適用されます",
    ),
    "injectNodeEmpty": MessageLookupByLibrary.simpleMessage(
      "現在の設定の読み込み後にプロキシグループを選択できます",
    ),
    "inputCorrectHotkey": MessageLookupByLibrary.simpleMessage(
      "正しいショートカットキーを入力してください",
    ),
    "installTime": MessageLookupByLibrary.simpleMessage("インストール日時"),
    "intelligentSelected": MessageLookupByLibrary.simpleMessage("スマート選択"),
    "internalTraffic": MessageLookupByLibrary.simpleMessage("内部トラフィック"),
    "internet": MessageLookupByLibrary.simpleMessage("インターネット"),
    "interval": MessageLookupByLibrary.simpleMessage("間隔"),
    "intranetAndGateway": MessageLookupByLibrary.simpleMessage("LANとゲートウェイ"),
    "intranetIP": MessageLookupByLibrary.simpleMessage("ローカル IP"),
    "invalidIconSet": MessageLookupByLibrary.simpleMessage("有効なアイコンセットではありません"),
    "invalidIpFormat": MessageLookupByLibrary.simpleMessage(
      "IP または CIDR の形式が正しくありません。192.168.1.1 のようなアドレス、または 192.168.1.0/24 のような範囲を入力してください。",
    ),
    "invalidUrl": MessageLookupByLibrary.simpleMessage(
      "URLが無効です。完全な http:// または https:// アドレスを入力してください。",
    ),
    "ipAddress": MessageLookupByLibrary.simpleMessage("IP アドレス"),
    "ipClickBehavior": MessageLookupByLibrary.simpleMessage("表示切替"),
    "ipLookup": MessageLookupByLibrary.simpleMessage("IP 検索"),
    "ipLookupDesc": MessageLookupByLibrary.simpleMessage(
      "今の出口 IP がどの都市・事業者かを表示。任意の IP やドメインも調べられます",
    ),
    "ipLookupDescShort": MessageLookupByLibrary.simpleMessage(
      "出口IPや任意のアドレスを検索",
    ),
    "ipLookupDomesticExit": MessageLookupByLibrary.simpleMessage("国内ローカル IP"),
    "ipLookupHint": MessageLookupByLibrary.simpleMessage("IP またはドメイン"),
    "ipLookupInvalid": MessageLookupByLibrary.simpleMessage(
      "有効な IP またはドメインを入力してください",
    ),
    "ipLookupLocal": MessageLookupByLibrary.simpleMessage("ローカルネットワーク"),
    "ipLookupMine": MessageLookupByLibrary.simpleMessage("自分の IP"),
    "ipLookupProxyExit": MessageLookupByLibrary.simpleMessage("デフォルトノード IP"),
    "ipLookupResolveFailed": MessageLookupByLibrary.simpleMessage(
      "このドメインを解決できません",
    ),
    "ipLookupResult": MessageLookupByLibrary.simpleMessage("検索結果"),
    "ipPrivacyProtection": MessageLookupByLibrary.simpleMessage("IP表示を隠す"),
    "ipQueryFailed": MessageLookupByLibrary.simpleMessage(
      "クエリに失敗しました。ネットワークを確認して、もう一度お試しください。",
    ),
    "ipRiskAlert": MessageLookupByLibrary.simpleMessage("IP リスク警告"),
    "ipRiskAmountHigh": MessageLookupByLibrary.simpleMessage("多い"),
    "ipRiskAmountLow": MessageLookupByLibrary.simpleMessage("少ない"),
    "ipRiskAmountMedium": MessageLookupByLibrary.simpleMessage("中程度"),
    "ipRiskAnonymousVpn": MessageLookupByLibrary.simpleMessage("匿名 VPN"),
    "ipRiskBlacklist": MessageLookupByLibrary.simpleMessage("ブラックリスト登録"),
    "ipRiskCheck": MessageLookupByLibrary.simpleMessage("IP の純度を確認"),
    "ipRiskCommercialServer": MessageLookupByLibrary.simpleMessage("商用サーバー"),
    "ipRiskDatacenter": MessageLookupByLibrary.simpleMessage("データセンター"),
    "ipRiskDisclosure": MessageLookupByLibrary.simpleMessage(
      "有効にすると、現在の出口 IP を第三者サービス Scamalytics に送信してリスクスコアを照会します。無効の間は何も送信されません。",
    ),
    "ipRiskHigh": MessageLookupByLibrary.simpleMessage("高リスク"),
    "ipRiskHint": MessageLookupByLibrary.simpleMessage("確認する IP を入力"),
    "ipRiskHomeBroadband": MessageLookupByLibrary.simpleMessage("プレミアム住宅用 IP"),
    "ipRiskHostingOrProxy": MessageLookupByLibrary.simpleMessage(
      "データセンターまたはプロキシ",
    ),
    "ipRiskHostname": MessageLookupByLibrary.simpleMessage("ホスト名"),
    "ipRiskInvalid": MessageLookupByLibrary.simpleMessage(
      "有効なグローバル IP を入力してください",
    ),
    "ipRiskLow": MessageLookupByLibrary.simpleMessage("低リスク"),
    "ipRiskMedium": MessageLookupByLibrary.simpleMessage("中リスク"),
    "ipRiskNoteAmount": MessageLookupByLibrary.simpleMessage("観測トラフィック"),
    "ipRiskNoteAmountIsp": MessageLookupByLibrary.simpleMessage("事業者のトラフィック"),
    "ipRiskNoteConnection": MessageLookupByLibrary.simpleMessage("接続の種類"),
    "ipRiskNoteDirect": m50,
    "ipRiskNoteFootnote": MessageLookupByLibrary.simpleMessage(
      "この評価は Web トラフィックのみを対象としており、その他のトラフィックのリスクは異なる場合があります。",
    ),
    "ipRiskNoteGeneric": MessageLookupByLibrary.simpleMessage(
      "不正スコア（0〜100）は、この IP からの Web トラフィックのうち Scamalytics が不正を疑う割合を示します。",
    ),
    "ipRiskNoteIndirect": m51,
    "ipRiskNoteOwner": MessageLookupByLibrary.simpleMessage("所有者"),
    "ipRiskNoteProxying": MessageLookupByLibrary.simpleMessage(
      "他地域のトラフィックを中継している可能性があり、実際の利用者はどこにいてもおかしくありません",
    ),
    "ipRiskNoteShare": MessageLookupByLibrary.simpleMessage("不正の疑い"),
    "ipRiskNoteTitle": MessageLookupByLibrary.simpleMessage("不正スコアについて"),
    "ipRiskNoteWarningHigh": MessageLookupByLibrary.simpleMessage(
      "この IP からの Web トラフィックは、不正行為者によるものである可能性が高いです。",
    ),
    "ipRiskNoteWarningVeryHigh": MessageLookupByLibrary.simpleMessage(
      "この IP からの Web トラフィックは、不正行為者によるものである可能性が非常に高いです。",
    ),
    "ipRiskParseFailed": MessageLookupByLibrary.simpleMessage(
      "リスク結果を読み取れませんでした。しばらくしてからもう一度お試しください。",
    ),
    "ipRiskProxyType": MessageLookupByLibrary.simpleMessage("プロキシの種類"),
    "ipRiskPublicProxy": MessageLookupByLibrary.simpleMessage("公開プロキシ"),
    "ipRiskResidentialProxy": MessageLookupByLibrary.simpleMessage("住宅プロキシ"),
    "ipRiskScore": MessageLookupByLibrary.simpleMessage("不正スコア"),
    "ipRiskSearchRobot": MessageLookupByLibrary.simpleMessage("検索エンジンのクローラー"),
    "ipRiskServer": MessageLookupByLibrary.simpleMessage("サーバー"),
    "ipRiskShareAlmostAll": MessageLookupByLibrary.simpleMessage("ほぼすべて"),
    "ipRiskShareLittle": MessageLookupByLibrary.simpleMessage("ごくわずか"),
    "ipRiskShareSome": MessageLookupByLibrary.simpleMessage("一部"),
    "ipRiskSource": MessageLookupByLibrary.simpleMessage("データ提供元"),
    "ipRiskTorExit": MessageLookupByLibrary.simpleMessage("Tor 出口ノード"),
    "ipRiskVeryHigh": MessageLookupByLibrary.simpleMessage("非常に高いリスク"),
    "ipRiskWebProxy": MessageLookupByLibrary.simpleMessage("Web プロキシ"),
    "ipcidr": MessageLookupByLibrary.simpleMessage("IP / サブネットマスク"),
    "iperfAddressHint": MessageLookupByLibrary.simpleMessage(
      "サーバーアドレス（例：192.168.1.5）",
    ),
    "iperfAddressRequired": MessageLookupByLibrary.simpleMessage(
      "サーバーアドレスを入力してください",
    ),
    "iperfAddresses": MessageLookupByLibrary.simpleMessage("このデバイスのアドレス"),
    "iperfBandwidth": MessageLookupByLibrary.simpleMessage("送信レート"),
    "iperfBidir": MessageLookupByLibrary.simpleMessage("双方向"),
    "iperfClient": MessageLookupByLibrary.simpleMessage("クライアント"),
    "iperfCommands": MessageLookupByLibrary.simpleMessage("iperf3 コマンド"),
    "iperfConnecting": MessageLookupByLibrary.simpleMessage("接続中…"),
    "iperfDirection": MessageLookupByLibrary.simpleMessage("方向"),
    "iperfDone": MessageLookupByLibrary.simpleMessage("テスト完了"),
    "iperfDuration": MessageLookupByLibrary.simpleMessage("時間"),
    "iperfErrorBusy": MessageLookupByLibrary.simpleMessage(
      "サーバーは別のテストを実行中です。しばらくしてから再試行してください",
    ),
    "iperfErrorInterrupted": MessageLookupByLibrary.simpleMessage(
      "テストが中断されました",
    ),
    "iperfErrorListen": MessageLookupByLibrary.simpleMessage(
      "サーバーを起動できませんでした。他のアプリがこのポートを使っていないか確認するか、別のポートを選んで再試行してください。",
    ),
    "iperfErrorPortInUse": m52,
    "iperfErrorProtocol": MessageLookupByLibrary.simpleMessage(
      "応答が不正です。相手が iPerf3 サーバーではない可能性があります",
    ),
    "iperfErrorRefused": MessageLookupByLibrary.simpleMessage(
      "接続が拒否されました。相手側で iPerf3 サーバーが起動しているか確認してください",
    ),
    "iperfErrorServer": m53,
    "iperfErrorTimeout": MessageLookupByLibrary.simpleMessage(
      "接続がタイムアウトしました。アドレスとネットワークを確認してください",
    ),
    "iperfErrorUdp": MessageLookupByLibrary.simpleMessage(
      "UDP ハンドシェイクに失敗しました。ファイアウォールでブロックされている可能性があります",
    ),
    "iperfErrorUnreachable": MessageLookupByLibrary.simpleMessage(
      "サーバーに接続できません",
    ),
    "iperfFirewallTip": MessageLookupByLibrary.simpleMessage(
      "他のデバイスから接続できない場合は、システムのファイアウォールで AngelaMihomo コアの受信接続を許可してください。",
    ),
    "iperfLostPackets": m54,
    "iperfNoAddress": MessageLookupByLibrary.simpleMessage(
      "LAN アドレスが見つかりません。Wi-Fi または有線に接続しているか確認してください",
    ),
    "iperfParallel": MessageLookupByLibrary.simpleMessage("並列"),
    "iperfPeer": MessageLookupByLibrary.simpleMessage("相手"),
    "iperfPort": MessageLookupByLibrary.simpleMessage("ポート"),
    "iperfPortInvalid": MessageLookupByLibrary.simpleMessage(
      "1〜65535 のポートを入力してください",
    ),
    "iperfProtocol": MessageLookupByLibrary.simpleMessage("プロトコル"),
    "iperfReady": MessageLookupByLibrary.simpleMessage(
      "サーバーアドレスを入力するか QR コードをスキャンして開始",
    ),
    "iperfReceive": MessageLookupByLibrary.simpleMessage("受信"),
    "iperfResult": MessageLookupByLibrary.simpleMessage("テスト結果"),
    "iperfRetest": MessageLookupByLibrary.simpleMessage("再テスト"),
    "iperfRetransmits": MessageLookupByLibrary.simpleMessage("再送"),
    "iperfRtt": MessageLookupByLibrary.simpleMessage("往復遅延"),
    "iperfRunning": MessageLookupByLibrary.simpleMessage("テスト中"),
    "iperfScan": MessageLookupByLibrary.simpleMessage("スキャンして接続"),
    "iperfScanHint": MessageLookupByLibrary.simpleMessage(
      "別のデバイスの Angela Mihomo でスキャンするとワンタップで接続できます",
    ),
    "iperfScanInvalid": MessageLookupByLibrary.simpleMessage(
      "iPerf3 の接続用 QR コードではありません",
    ),
    "iperfScanned": m55,
    "iperfSeconds": m56,
    "iperfSend": MessageLookupByLibrary.simpleMessage("送信"),
    "iperfServer": MessageLookupByLibrary.simpleMessage("サーバー"),
    "iperfServerListening": m57,
    "iperfServerOff": MessageLookupByLibrary.simpleMessage("サーバーは停止中"),
    "iperfServerOffHint": MessageLookupByLibrary.simpleMessage(
      "起動後、他のデバイスから QR コードを読み取るかアドレスを入力して接続できます",
    ),
    "iperfServerStart": MessageLookupByLibrary.simpleMessage("サーバーを起動"),
    "iperfServerStop": MessageLookupByLibrary.simpleMessage("サーバーを停止"),
    "iperfServerTip": MessageLookupByLibrary.simpleMessage(
      "サーバーはこのページを開いている間だけ動作し、離れると自動で停止します。動作中は画面が消えません。",
    ),
    "iperfStart": MessageLookupByLibrary.simpleMessage("テスト開始"),
    "iperfStopFailed": MessageLookupByLibrary.simpleMessage(
      "iperfサーバーを停止できませんでした。ポートが使用中の可能性があります",
    ),
    "iperfStreams": m58,
    "iperfTest": MessageLookupByLibrary.simpleMessage("iPerf3 ツール"),
    "iperfTestDesc": MessageLookupByLibrary.simpleMessage(
      "端末同士の実速度を測ります。たとえば LAN 内のスマホと PC の速度（iperf3 互換）",
    ),
    "iperfTestDescShort": MessageLookupByLibrary.simpleMessage(
      "2台のデバイス間の実速度を測定",
    ),
    "iperfThroughput": MessageLookupByLibrary.simpleMessage("スループット"),
    "iperfTransferred": MessageLookupByLibrary.simpleMessage("転送量"),
    "iperfUdpUnavailable": MessageLookupByLibrary.simpleMessage(
      "UDP ポートが使用中のため、TCP テストのみ利用できます。",
    ),
    "iperfWaiting": MessageLookupByLibrary.simpleMessage("クライアントの接続を待機中"),
    "ipv6Desc": MessageLookupByLibrary.simpleMessage("IPv6トラフィックの受信を有効化"),
    "ipv6InboundDesc": MessageLookupByLibrary.simpleMessage("IPv6インバウンド通信を許可"),
    "isp": MessageLookupByLibrary.simpleMessage("プロバイダ"),
    "itemsCount": m59,
    "joinGroups": MessageLookupByLibrary.simpleMessage("プロキシグループに追加"),
    "just": MessageLookupByLibrary.simpleMessage("たった今"),
    "keepAliveIntervalDesc": MessageLookupByLibrary.simpleMessage(
      "TCP Keep-Alive間隔",
    ),
    "keepDockIcon": MessageLookupByLibrary.simpleMessage("Dockに常駐"),
    "keepDockIconDesc": MessageLookupByLibrary.simpleMessage(
      "Dock にアプリアイコンを表示",
    ),
    "key": MessageLookupByLibrary.simpleMessage("キー"),
    "lanSharing": MessageLookupByLibrary.simpleMessage("LAN共有"),
    "landingNode": MessageLookupByLibrary.simpleMessage("ランディングノード"),
    "landingNodeDesc": MessageLookupByLibrary.simpleMessage(
      "選択した前置プロキシ経由で接続し、選択したプロキシグループに追加します",
    ),
    "language": MessageLookupByLibrary.simpleMessage("言語"),
    "largeRuleSetTip": MessageLookupByLibrary.simpleMessage(
      "大きなルールセットはより多くのメモリを使用します",
    ),
    "lastEdit": MessageLookupByLibrary.simpleMessage("前回の編集"),
    "lastGenerated": MessageLookupByLibrary.simpleMessage("前回の生成"),
    "layout": MessageLookupByLibrary.simpleMessage("レイアウト"),
    "leftClickBehavior": MessageLookupByLibrary.simpleMessage("左クリック"),
    "legacyBackupCredentialsWarning": MessageLookupByLibrary.simpleMessage(
      "このバックアップは旧バージョンのものです。含まれる WebDAV 資格情報は軽く難読化されているだけで実際には暗号化されていないため、バックアップファイルを読める人は誰でも復元できます。古いバックアップファイルは平文のパスワードと同様に扱い、非公開にするか削除してください。古いバックアップを共有した可能性がある場合は WebDAV パスワードを変更してください。",
    ),
    "light": MessageLookupByLibrary.simpleMessage("ライト"),
    "limitedUnlock": MessageLookupByLibrary.simpleMessage("自作のみ"),
    "lineWrap": MessageLookupByLibrary.simpleMessage("折り返し"),
    "linkOpenFailed": MessageLookupByLibrary.simpleMessage(
      "リンクを開けませんでした。コピーしてブラウザで開いてください。",
    ),
    "listEmptyDesc": MessageLookupByLibrary.simpleMessage(
      "リストは空です。右下の + で追加してください。",
    ),
    "listen": MessageLookupByLibrary.simpleMessage("リスニング"),
    "liveConnections": MessageLookupByLibrary.simpleMessage("アクティブ接続"),
    "liveHeap": MessageLookupByLibrary.simpleMessage("ライブヒープ"),
    "loadingFailed": MessageLookupByLibrary.simpleMessage(
      "読み込みに失敗しました。もう一度お試しください。",
    ),
    "loadingTimedOut": MessageLookupByLibrary.simpleMessage(
      "読み込みがタイムアウトしました。接続を確認して再試行してください。",
    ),
    "local": MessageLookupByLibrary.simpleMessage("ローカル"),
    "localBackupDesc": MessageLookupByLibrary.simpleMessage("ローカルにデータをバックアップ"),
    "localFile": MessageLookupByLibrary.simpleMessage("ローカルファイル"),
    "localPing": MessageLookupByLibrary.simpleMessage("ローカル Ping"),
    "localPingAverage": MessageLookupByLibrary.simpleMessage("平均遅延"),
    "localPingBytes": m60,
    "localPingClosed": MessageLookupByLibrary.simpleMessage("ポート閉鎖"),
    "localPingCount": MessageLookupByLibrary.simpleMessage("回数"),
    "localPingDesc": MessageLookupByLibrary.simpleMessage(
      "プロキシを通さず、そのまま到達可否・遅延・パケットロスを測ります",
    ),
    "localPingDescShort": MessageLookupByLibrary.simpleMessage(
      "直接の遅延とパケットロスを測定",
    ),
    "localPingDone": MessageLookupByLibrary.simpleMessage("Ping 完了"),
    "localPingErrorDenied": MessageLookupByLibrary.simpleMessage(
      "このシステムでは ICMP を送信できません。TCP または UDP Ping を使用してください",
    ),
    "localPingErrorNetwork": MessageLookupByLibrary.simpleMessage(
      "Ping パケットを送信できません",
    ),
    "localPingErrorResolve": MessageLookupByLibrary.simpleMessage(
      "ドメインを解決できません",
    ),
    "localPingFailed": MessageLookupByLibrary.simpleMessage(
      "Ping を送信できませんでした。ネットワーク接続を確認してから再試行してください。",
    ),
    "localPingFrom": m61,
    "localPingGateway": MessageLookupByLibrary.simpleMessage("ゲートウェイ"),
    "localPingListLimit": m62,
    "localPingMax": MessageLookupByLibrary.simpleMessage("最長"),
    "localPingMin": MessageLookupByLibrary.simpleMessage("最短"),
    "localPingReady": MessageLookupByLibrary.simpleMessage("対象を選んで開始"),
    "localPingReceived": MessageLookupByLibrary.simpleMessage("受信"),
    "localPingResolving": MessageLookupByLibrary.simpleMessage("名前解決中"),
    "localPingResult": MessageLookupByLibrary.simpleMessage("Ping 結果"),
    "localPingRttSummary": m63,
    "localPingRunning": MessageLookupByLibrary.simpleMessage("Ping 実行中"),
    "localPingSent": MessageLookupByLibrary.simpleMessage("送信"),
    "localPingSize": MessageLookupByLibrary.simpleMessage("パケットサイズ"),
    "localPingStart": MessageLookupByLibrary.simpleMessage("Ping を開始"),
    "localPingStats": m64,
    "localPingSummary": m65,
    "localPingTargetHint": MessageLookupByLibrary.simpleMessage(
      "ドメインまたは IP アドレス",
    ),
    "localPingTcpTip": MessageLookupByLibrary.simpleMessage(
      "TCP Ping は接続確立までの時間を測ります。接続が拒否された場合もホストには到達しています",
    ),
    "localPingTimeout": MessageLookupByLibrary.simpleMessage("タイムアウト"),
    "localPingUdpTip": MessageLookupByLibrary.simpleMessage(
      "ポート 53 では DNS クエリを送信して応答を待ちます。他のポートは多くが応答しないため、タイムアウトでも不通とは限りません",
    ),
    "localPingUnreachable": MessageLookupByLibrary.simpleMessage("宛先に到達できません"),
    "localRecoveryDesc": MessageLookupByLibrary.simpleMessage("ファイルからデータを復元"),
    "locate": MessageLookupByLibrary.simpleMessage("位置"),
    "lockProxy": MessageLookupByLibrary.simpleMessage("ノードを固定"),
    "log": MessageLookupByLibrary.simpleMessage("ログ"),
    "logClearFailed": MessageLookupByLibrary.simpleMessage(
      "ログを完全に消去できませんでした。再起動後に再表示される場合があります",
    ),
    "logLevel": MessageLookupByLibrary.simpleMessage("ログレベル"),
    "logLevelDebugDesc": MessageLookupByLibrary.simpleMessage(
      "デバッグ出力を含む最も詳細なレベルです。トラブルシューティング用です。",
    ),
    "logLevelDebugHint": m66,
    "logLevelErrorDesc": MessageLookupByLibrary.simpleMessage("エラーのみ。"),
    "logLevelInfoDesc": MessageLookupByLibrary.simpleMessage(
      "通常の運行記録と、それより重大なもの。",
    ),
    "logLevelSilentDesc": MessageLookupByLibrary.simpleMessage(
      "コアのログを一切出しません。",
    ),
    "logLevelWarningDesc": MessageLookupByLibrary.simpleMessage("警告とエラーのみ。"),
    "logcat": MessageLookupByLibrary.simpleMessage("ログキャプチャ"),
    "logcatDesc": MessageLookupByLibrary.simpleMessage("有効にするとログエントリを表示"),
    "logs": MessageLookupByLibrary.simpleMessage("ログ"),
    "logsDesc": MessageLookupByLibrary.simpleMessage("キャプチャログの確認"),
    "logsTest": MessageLookupByLibrary.simpleMessage("ログテスト"),
    "loopback": MessageLookupByLibrary.simpleMessage("ループバック解除ツール"),
    "loopbackDesc": MessageLookupByLibrary.simpleMessage("UWPアプリのループバック制限を解除"),
    "loopbackLaunchFailed": MessageLookupByLibrary.simpleMessage(
      "ループバック解除ツールを起動できませんでした。管理者として実行して再試行してください",
    ),
    "loopbackProtection": MessageLookupByLibrary.simpleMessage("ループバック保護"),
    "loopbackProtectionDesc": MessageLookupByLibrary.simpleMessage(
      "エラーによるループバックを遮断",
    ),
    "loose": MessageLookupByLibrary.simpleMessage("ルーズ"),
    "managedBundled": m67,
    "managedMode": MessageLookupByLibrary.simpleMessage("マネージドモード"),
    "managedModeDesc": MessageLookupByLibrary.simpleMessage(
      "内蔵スクリプトでプロキシグループとルールを生成します。オフのときは購読内容どおりにルーティングします",
    ),
    "managedNodeTip": MessageLookupByLibrary.simpleMessage(
      "地域グループが存在しない場合は通常のノードとして使用されます。",
    ),
    "managedOptions": MessageLookupByLibrary.simpleMessage("デフォルトのオプション"),
    "managedOptionsDesc": m68,
    "managedRestoreTip": MessageLookupByLibrary.simpleMessage(
      "内蔵のスクリプトに戻し、すべての統合サブスクリプションを再生成しますか？",
    ),
    "managedVersion": MessageLookupByLibrary.simpleMessage("バージョン情報"),
    "manualInput": MessageLookupByLibrary.simpleMessage("手動入力"),
    "manualRefreshIp": MessageLookupByLibrary.simpleMessage("IPを再取得"),
    "maximize": MessageLookupByLibrary.simpleMessage("最大化"),
    "mediaBatchAll": MessageLookupByLibrary.simpleMessage("すべてのノード"),
    "mediaBatchAllDesc": MessageLookupByLibrary.simpleMessage(
      "DIRECT を除くすべてのノード",
    ),
    "mediaBatchGroup": MessageLookupByLibrary.simpleMessage("テスト"),
    "mediaBatchNoNodes": MessageLookupByLibrary.simpleMessage("検査できるノードがありません"),
    "mediaBatchScope": MessageLookupByLibrary.simpleMessage("検査範囲を選択"),
    "mediaBatchSummary": m69,
    "mediaBatchTest": MessageLookupByLibrary.simpleMessage("ノード一括検査"),
    "mediaUnlock": MessageLookupByLibrary.simpleMessage("ストリミング解禁"),
    "mediaUnlockColorfulIcons": MessageLookupByLibrary.simpleMessage(
      "既定でカラーアイコンを表示",
    ),
    "mediaUnlockColorfulIconsDesc": MessageLookupByLibrary.simpleMessage(
      "プラットフォームのアイコンをモノクロではなくブランドカラーで表示します。",
    ),
    "mediaUnlockDisplaySettings": MessageLookupByLibrary.simpleMessage("表示設定"),
    "mediaUnlockExtraDetails": MessageLookupByLibrary.simpleMessage(
      "IP の詳細情報を表示",
    ),
    "mediaUnlockExtraDetailsDesc": MessageLookupByLibrary.simpleMessage(
      "結果に地域や IP タイプなど、各プラットフォームの追加の詳細を表示します。",
    ),
    "mediaUnlockFailed": MessageLookupByLibrary.simpleMessage("確認に失敗"),
    "mediaUnlockMiscSettings": MessageLookupByLibrary.simpleMessage("その他の設定"),
    "mediaUnlockMoreStreamingPlatforms": MessageLookupByLibrary.simpleMessage(
      "その他のストリーミング解除項目",
    ),
    "mediaUnlockMoreStreamingPlatformsDesc":
        MessageLookupByLibrary.simpleMessage(
          "一般的なプラットフォームに加えて、拡張ストリーミングリストもチェックします。",
        ),
    "mediaUnlockPinnedSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "ウィジェットに最大3項目を固定",
    ),
    "mediaUnlockProxyFailed": MessageLookupByLibrary.simpleMessage(
      "チェック用チャネルを起動できませんでした。今回は未チェックです",
    ),
    "mediaUnlockRefreshByCategory": MessageLookupByLibrary.simpleMessage(
      "現在のカテゴリに基づいて部分更新",
    ),
    "mediaUnlockRefreshByCategoryDesc": MessageLookupByLibrary.simpleMessage(
      "すべてのプラットフォームを一度にではなく、カテゴリごとに更新します。",
    ),
    "mediaUnlockRefreshOnNodeChange": MessageLookupByLibrary.simpleMessage(
      "ノード変更時に自動更新",
    ),
    "mediaUnlockRefreshOnNodeChangeDesc": MessageLookupByLibrary.simpleMessage(
      "選択中のノードが変わったら、ロック解除チェックを自動で再実行します。",
    ),
    "mediaUnlockRunAll": MessageLookupByLibrary.simpleMessage("すべてテスト"),
    "mediaUnlockSelectLimit": MessageLookupByLibrary.simpleMessage(
      "最大3項目まで選択できます",
    ),
    "mediaUnlockTitle": MessageLookupByLibrary.simpleMessage("ストリミング解禁"),
    "mediaUnlocked": MessageLookupByLibrary.simpleMessage("ロック解除済み"),
    "memoryAlreadyOptimal": MessageLookupByLibrary.simpleMessage("メモリは最適な状態です"),
    "memoryAndRuntime": MessageLookupByLibrary.simpleMessage("メモリとランタイム"),
    "memoryFreed": m70,
    "memoryGcUnknown": MessageLookupByLibrary.simpleMessage(
      "メモリ整理を実行しましたが、結果を確認できませんでした",
    ),
    "memoryInfo": MessageLookupByLibrary.simpleMessage("メモリ情報"),
    "memoryInfoDesc": MessageLookupByLibrary.simpleMessage(
      "表示されているメモリ値はカーネル動的ヒープの占有量であり、アプリ全体のメモリ統計ではありません（参考値）。",
    ),
    "mergeProfile": MessageLookupByLibrary.simpleMessage("サブスクリプション統合"),
    "mergeProfileDesc": MessageLookupByLibrary.simpleMessage(
      "複数のサブスクリプションを統合し、ルーティング設定を一元管理します",
    ),
    "mergeProfileUnavailable": MessageLookupByLibrary.simpleMessage(
      "統合には2つ以上のプロファイルが必要です",
    ),
    "merged": MessageLookupByLibrary.simpleMessage("統合済み"),
    "mergedSubscriptionName": m71,
    "messageTest": MessageLookupByLibrary.simpleMessage("メッセージテスト"),
    "messageTestTip": MessageLookupByLibrary.simpleMessage("テストメッセージです。"),
    "min": MessageLookupByLibrary.simpleMessage("最小"),
    "minimize": MessageLookupByLibrary.simpleMessage("最小化"),
    "minimizeOnExit": MessageLookupByLibrary.simpleMessage("終了時に最小化"),
    "minimizeOnExitDesc": MessageLookupByLibrary.simpleMessage(
      "デフォルトのウィンドウ閉じる動作を変更",
    ),
    "minutes": m72,
    "mixedPort": MessageLookupByLibrary.simpleMessage("混合ポート (Mixed)"),
    "mode": MessageLookupByLibrary.simpleMessage("モード"),
    "modeDirectDesc": MessageLookupByLibrary.simpleMessage(
      "すべてのトラフィックをプロキシなしで直接送ります。",
    ),
    "modeExplicitApplyUncertain": m73,
    "modeExplicitNotApplied": MessageLookupByLibrary.simpleMessage(
      "ルールモード／システム明示ルールは適用されませんでした：有効なプロファイルがないか、TUN の準備ができません。",
    ),
    "modeGlobalDesc": MessageLookupByLibrary.simpleMessage(
      "すべてのトラフィックを選択したプロキシグループ経由で送ります。",
    ),
    "modeRuleDesc": MessageLookupByLibrary.simpleMessage(
      "ルールで振り分けます。各接続は一致したルールに従います。",
    ),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("モノクローム"),
    "months": m74,
    "more": MessageLookupByLibrary.simpleMessage("詳細"),
    "moreIpInfo": MessageLookupByLibrary.simpleMessage("詳細 IP 情報"),
    "mrsCopyRawLink": MessageLookupByLibrary.simpleMessage(
      "GitHub Raw リンクとしてコピー",
    ),
    "mrsCopyUrl": MessageLookupByLibrary.simpleMessage("URL をコピー"),
    "mrsLookup": MessageLookupByLibrary.simpleMessage("MRS 検索"),
    "mrsLookupDesc": MessageLookupByLibrary.simpleMessage(
      "ドメインや IP を入れると、どの振り分けルールに含まれるか分かります。なぜプロキシ経由か直接かを確認できます",
    ),
    "mrsLookupDescShort": MessageLookupByLibrary.simpleMessage(
      "ドメインを含むルールセットを検索",
    ),
    "mrsLookupHint": MessageLookupByLibrary.simpleMessage("ドメインまたは IP"),
    "mrsMissing": MessageLookupByLibrary.simpleMessage("内蔵 BundleMRS が見つかりません"),
    "mrsNoMatch": MessageLookupByLibrary.simpleMessage("一致するルールセットはありません"),
    "mrsPrepareFailed": MessageLookupByLibrary.simpleMessage(
      "内蔵ルールセットを読み込めませんでした。アプリを再起動してから再試行してください。",
    ),
    "mrsReferenced": MessageLookupByLibrary.simpleMessage("使用中"),
    "mrsResolveDns": MessageLookupByLibrary.simpleMessage("DNS ルールでドメインを解決"),
    "mrsResolveDnsDesc": MessageLookupByLibrary.simpleMessage(
      "オンにすると、ドメインを現在の DNS 設定で IP に解決し、その IP も照合します",
    ),
    "mrsRules": m75,
    "mrsTapAction": MessageLookupByLibrary.simpleMessage("タップ時の動作"),
    "mrsVia": m76,
    "mrsViewRules": MessageLookupByLibrary.simpleMessage("ルール一覧を表示"),
    "mtuCustomDesc": MessageLookupByLibrary.simpleMessage("MTU 値を手動で入力します。"),
    "mtuJumboDesc": MessageLookupByLibrary.simpleMessage(
      "ジャンボフレーム：パケット数は減りますが、リンク全体が 9000 に対応している必要があります。",
    ),
    "mtuMediumDesc": MessageLookupByLibrary.simpleMessage(
      "オーバーヘッドと互換性のバランスを取る大きめの MTU。",
    ),
    "name": MessageLookupByLibrary.simpleMessage("名前"),
    "nameSort": MessageLookupByLibrary.simpleMessage("名前順"),
    "nameserver": MessageLookupByLibrary.simpleMessage("ネームサーバー"),
    "nameserverDesc": MessageLookupByLibrary.simpleMessage("ドメイン名の解決"),
    "nameserverPolicy": MessageLookupByLibrary.simpleMessage("ネームサーバーポリシー"),
    "nameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "特定ドメイン用のDNSポリシーを指定",
    ),
    "natCopyResult": MessageLookupByLibrary.simpleMessage("結果をコピー"),
    "natDescBlocked": MessageLookupByLibrary.simpleMessage(
      "STUN 応答がありません。ファイアウォール、ISP、またはアウトバウンドが UDP をブロックしている可能性があります。",
    ),
    "natDescCone": MessageLookupByLibrary.simpleMessage(
      "ほとんどの P2P やオンライン対戦は問題なく使えます。このサーバーでは NAT1〜3 のどれかまでは判別できないため、別のサーバーで再測定すると正確になります。",
    ),
    "natDescFullCone": MessageLookupByLibrary.simpleMessage(
      "NAT1: 任意の外部ホストから到達可能。P2P・ゲーム・音声通話に最適です。",
    ),
    "natDescOpen": MessageLookupByLibrary.simpleMessage(
      "NAT がなく外部から直接到達できます。P2P やゲームに最適です。",
    ),
    "natDescPortRestricted": MessageLookupByLibrary.simpleMessage(
      "NAT3: 通信済みのアドレスとポートのみ応答可能。一部の P2P やゲームはリレーが必要な場合があります。",
    ),
    "natDescRestricted": MessageLookupByLibrary.simpleMessage(
      "NAT2: 通信したことのあるアドレスのみ応答可能。多くの P2P やゲームが利用できます。",
    ),
    "natDescSymmetric": MessageLookupByLibrary.simpleMessage(
      "NAT4: 宛先ごとに異なるポートが割り当てられます。P2P 直接接続は難しく、通常リレーが必要です。",
    ),
    "natDescUnknown": MessageLookupByLibrary.simpleMessage(
      "NAT タイプを判定できませんでした。",
    ),
    "natErrorUnavailable": MessageLookupByLibrary.simpleMessage(
      "STUN サーバーに接続できません",
    ),
    "natErrorUnsupported": MessageLookupByLibrary.simpleMessage(
      "選択中のアウトバウンドは UDP に対応していません",
    ),
    "natExternalIp": MessageLookupByLibrary.simpleMessage("外部 IP"),
    "natExternalPort": MessageLookupByLibrary.simpleMessage("外部ポート"),
    "natFiltering": MessageLookupByLibrary.simpleMessage("フィルタ動作"),
    "natLocalIp": MessageLookupByLibrary.simpleMessage("ローカル IP"),
    "natMapping": MessageLookupByLibrary.simpleMessage("マッピング動作"),
    "natMappingAddress": MessageLookupByLibrary.simpleMessage("アドレス依存"),
    "natMappingAddressPort": MessageLookupByLibrary.simpleMessage("アドレスとポート依存"),
    "natMappingDependent": MessageLookupByLibrary.simpleMessage("宛先依存"),
    "natMappingIndependent": MessageLookupByLibrary.simpleMessage("エンドポイント非依存"),
    "natPhaseBinding": MessageLookupByLibrary.simpleMessage("バインド"),
    "natPhaseFiltering": MessageLookupByLibrary.simpleMessage("フィルタ"),
    "natPhaseMapping": MessageLookupByLibrary.simpleMessage("マッピング"),
    "natPortPreserve": MessageLookupByLibrary.simpleMessage("ポート保持"),
    "natPreserved": MessageLookupByLibrary.simpleMessage("保持"),
    "natProxyTip": MessageLookupByLibrary.simpleMessage(
      "プロキシ経由の場合、結果はローカルネットワークではなくアウトバウンド側の NAT を表します。",
    ),
    "natRandomized": MessageLookupByLibrary.simpleMessage("ランダム"),
    "natReady": MessageLookupByLibrary.simpleMessage("下のボタンで検出を開始"),
    "natResult": MessageLookupByLibrary.simpleMessage("検出結果"),
    "natRetest": MessageLookupByLibrary.simpleMessage("再検出"),
    "natServer": MessageLookupByLibrary.simpleMessage("STUN サーバー"),
    "natServerCustom": MessageLookupByLibrary.simpleMessage("カスタムサーバー"),
    "natServerHint": MessageLookupByLibrary.simpleMessage(
      "ホスト:ポート (例: stun.example.com:3478)",
    ),
    "natServerInvalid": MessageLookupByLibrary.simpleMessage(
      "有効なホスト:ポートを入力してください",
    ),
    "natStart": MessageLookupByLibrary.simpleMessage("検出を開始"),
    "natTest": MessageLookupByLibrary.simpleMessage("NAT 検出"),
    "natTestDesc": MessageLookupByLibrary.simpleMessage(
      "NAT の種類を測ります。ゲームや P2P が直接つながるかはこれで決まります",
    ),
    "natTestDescShort": MessageLookupByLibrary.simpleMessage(
      "NATタイプとUDP到達性を確認",
    ),
    "natType": MessageLookupByLibrary.simpleMessage("NAT タイプ"),
    "natTypeBlocked": MessageLookupByLibrary.simpleMessage("UDP ブロック"),
    "natTypeCone": MessageLookupByLibrary.simpleMessage("コーン NAT"),
    "natTypeFullCone": MessageLookupByLibrary.simpleMessage("フルコーン NAT"),
    "natTypeOpen": MessageLookupByLibrary.simpleMessage("パブリック (NAT なし)"),
    "natTypePortRestricted": MessageLookupByLibrary.simpleMessage(
      "ポート制限コーン NAT",
    ),
    "natTypeRestricted": MessageLookupByLibrary.simpleMessage("制限コーン NAT"),
    "natTypeSymmetric": MessageLookupByLibrary.simpleMessage("シンメトリック NAT"),
    "natTypeUnknown": MessageLookupByLibrary.simpleMessage("不明"),
    "navBarHapticFeedback": MessageLookupByLibrary.simpleMessage(
      "モーションフィードバック",
    ),
    "navBarHapticFeedbackDesc": MessageLookupByLibrary.simpleMessage(
      "ボトムナビゲーションのアニメーションと触覚フィードバック",
    ),
    "navConnections": MessageLookupByLibrary.simpleMessage("セッション"),
    "navHome": MessageLookupByLibrary.simpleMessage("ホーム"),
    "navPalace": MessageLookupByLibrary.simpleMessage("テーマ"),
    "navTools": MessageLookupByLibrary.simpleMessage("ツール"),
    "network": MessageLookupByLibrary.simpleMessage("ネットワーク"),
    "networkDesc": MessageLookupByLibrary.simpleMessage("ネットワーク関連設定を変更"),
    "networkDetection": MessageLookupByLibrary.simpleMessage("ネットワーク検出"),
    "networkErrorRetryLater": MessageLookupByLibrary.simpleMessage(
      "ネットワークエラーが発生しました。後でもう一度お試しください",
    ),
    "networkFix": MessageLookupByLibrary.simpleMessage("ネットワーク修復"),
    "networkFixDesc": MessageLookupByLibrary.simpleMessage(
      "システムネットワーク検出アイコンの問題を修復",
    ),
    "networkFixFailed": MessageLookupByLibrary.simpleMessage(
      "ネットワーク修復の設定を適用できませんでした。下の元のメッセージを展開して表示またはコピーできます。",
    ),
    "networkInterface": MessageLookupByLibrary.simpleMessage("ネットワークインターフェース"),
    "networkMatch": MessageLookupByLibrary.simpleMessage("ネットワークマッチ"),
    "networkMatchHint": MessageLookupByLibrary.simpleMessage(
      "IP、CIDR または Gateway:IP/CIDR",
    ),
    "networkSpeed": MessageLookupByLibrary.simpleMessage("通信速度"),
    "networkSpeedNotification": MessageLookupByLibrary.simpleMessage("速度通知"),
    "networkSpeedNotificationDesc": MessageLookupByLibrary.simpleMessage(
      "通知バーに通信速度とサブスク情報を表示",
    ),
    "networkType": MessageLookupByLibrary.simpleMessage("ネットワークの種類"),
    "neutralScheme": MessageLookupByLibrary.simpleMessage("ニュートラル"),
    "newLogsCount": m77,
    "noAnimation": MessageLookupByLibrary.simpleMessage("デフォルト"),
    "noBackupFileFound": MessageLookupByLibrary.simpleMessage(
      "バックアップファイルが見つかりません",
    ),
    "noData": MessageLookupByLibrary.simpleMessage("データがありません"),
    "noHotKey": MessageLookupByLibrary.simpleMessage("ショートカットキーなし"),
    "noIcon": MessageLookupByLibrary.simpleMessage("アイコンなし"),
    "noImportableFiles": MessageLookupByLibrary.simpleMessage(
      "インポートできる設定ファイルが見つかりませんでした。対応：空でない .yaml、.yml、.json、.txt ファイル。",
    ),
    "noInfo": MessageLookupByLibrary.simpleMessage("情報なし"),
    "noMatchedLogs": MessageLookupByLibrary.simpleMessage("条件に一致するログはありません"),
    "noMoreInfoDesc": MessageLookupByLibrary.simpleMessage("これ以上の情報はありません"),
    "noNetwork": MessageLookupByLibrary.simpleMessage("ネットワークなし"),
    "noNetworkApp": MessageLookupByLibrary.simpleMessage("非通信アプリ"),
    "noNodePrefix": MessageLookupByLibrary.simpleMessage("接頭辞なし"),
    "noProxy": MessageLookupByLibrary.simpleMessage("プロキシなし"),
    "noProxyDesc": MessageLookupByLibrary.simpleMessage("プロファイルを作成または追加してください"),
    "noResolve": MessageLookupByLibrary.simpleMessage("IP解決なし"),
    "noSettingsAvailable": MessageLookupByLibrary.simpleMessage(
      "利用できる設定はありません",
    ),
    "noStatusAvailable": MessageLookupByLibrary.simpleMessage(
      "ステータスを取得できませんでした",
    ),
    "noUsageData": MessageLookupByLibrary.simpleMessage("使用量統計なし"),
    "node": MessageLookupByLibrary.simpleMessage("ノード"),
    "nodeAdd": MessageLookupByLibrary.simpleMessage("ノードを追加"),
    "nodeClipboardDesc": MessageLookupByLibrary.simpleMessage(
      "共有リンク、Base64、YAML 断片に対応",
    ),
    "nodeCopied": MessageLookupByLibrary.simpleMessage("コピーしました"),
    "nodeDefinition": MessageLookupByLibrary.simpleMessage("ノード定義（YAML）"),
    "nodeExclusion": MessageLookupByLibrary.simpleMessage("ノード除外"),
    "nodeExclusionDesc": MessageLookupByLibrary.simpleMessage(
      "指定キーワードに一致するノードを除外",
    ),
    "nodeExclusionPlaceholder": MessageLookupByLibrary.simpleMessage(
      "HK|香港|🇭🇰",
    ),
    "nodeExportAll": MessageLookupByLibrary.simpleMessage("すべてYAMLで書き出す"),
    "nodeFileDesc": MessageLookupByLibrary.simpleMessage("ファイルからノードを読み込む"),
    "nodeFrontProxy": MessageLookupByLibrary.simpleMessage("前置プロキシ"),
    "nodeFrontProxyHint": MessageLookupByLibrary.simpleMessage(
      "着地ノードはこのプロキシまたはグループ経由で接続します。空欄は直接接続",
    ),
    "nodeImport": MessageLookupByLibrary.simpleMessage("ノードを取り込む"),
    "nodeImportClipboard": MessageLookupByLibrary.simpleMessage("クリップボードから"),
    "nodeImportEmpty": MessageLookupByLibrary.simpleMessage("有効なノードが見つかりません"),
    "nodeImportFile": MessageLookupByLibrary.simpleMessage("ファイルから"),
    "nodeImportImage": MessageLookupByLibrary.simpleMessage("画像から読み取る"),
    "nodeImportNothing": MessageLookupByLibrary.simpleMessage(
      "取り込めるノードが見つかりませんでした",
    ),
    "nodeImportPaste": MessageLookupByLibrary.simpleMessage("テキストを貼り付け"),
    "nodeImportPasteHint": MessageLookupByLibrary.simpleMessage(
      "1行に1リンク、またはBase64・YAML",
    ),
    "nodeImportResultDesc": m78,
    "nodeImportResultTitle": MessageLookupByLibrary.simpleMessage("取り込み結果"),
    "nodeImportScan": MessageLookupByLibrary.simpleMessage("QRコードをスキャン"),
    "nodeImportSkipped": m79,
    "nodeInvalidDefinition": MessageLookupByLibrary.simpleMessage(
      "完全なノードではありません：名前、種類、サーバー、ポートが必須です",
    ),
    "nodeLibrary": MessageLookupByLibrary.simpleMessage("ノードライブラリ"),
    "nodeLibraryEmpty": MessageLookupByLibrary.simpleMessage(
      "ノードはまだありません。右上の + から最初のノードを取り込んでください",
    ),
    "nodeLibraryMountDesc": MessageLookupByLibrary.simpleMessage(
      "保存した単体ノード、前置プロキシと共有",
    ),
    "nodeManualDesc": MessageLookupByLibrary.simpleMessage(
      "共有リンク、Base64、YAML に対応",
    ),
    "nodeName": MessageLookupByLibrary.simpleMessage("ノード名"),
    "nodePrefix": MessageLookupByLibrary.simpleMessage("ノードの接頭辞"),
    "nodePrefixValue": m80,
    "nodeQrcodeDesc": MessageLookupByLibrary.simpleMessage("ノード共有 QR コードをスキャン"),
    "nodeRole": MessageLookupByLibrary.simpleMessage("ノードの用途"),
    "nodeShareUri": MessageLookupByLibrary.simpleMessage("ノードリンクをコピー"),
    "nodeShareYaml": MessageLookupByLibrary.simpleMessage("YAMLをコピー"),
    "nodeShareYamlOnly": MessageLookupByLibrary.simpleMessage(
      "この種類のノードにはリンク形式がありません。コピーしませんでした。YAMLを使ってください",
    ),
    "nodeSwitchFailedRestored": MessageLookupByLibrary.simpleMessage(
      "ノードの切り替えに失敗し、元のノードに戻しました。サブスクリプションを更新してから、もう一度切り替えてください。",
    ),
    "nodeTestFailed": MessageLookupByLibrary.simpleMessage("利用不可"),
    "nodesSort": MessageLookupByLibrary.simpleMessage("ノードの並び替え"),
    "none": MessageLookupByLibrary.simpleMessage("なし"),
    "notRecommended": MessageLookupByLibrary.simpleMessage("非推奨"),
    "notSelectedTip": MessageLookupByLibrary.simpleMessage("選択できないプロキシグループです"),
    "notUnlocked": MessageLookupByLibrary.simpleMessage("未解除"),
    "notificationHighPriority": MessageLookupByLibrary.simpleMessage("高優先度"),
    "notificationHighPriorityDesc": MessageLookupByLibrary.simpleMessage(
      "通知を高優先度（フォアグラウンド）に設定",
    ),
    "notificationHighPriorityTip": MessageLookupByLibrary.simpleMessage(
      "高優先度の通知は、一部のカスタムOSでバックグラウンド維持の問題を緩和できます。現在VPNが正常に動作している場合は無効のままにすることをお勧めします。有効にしますか？",
    ),
    "ntp": MessageLookupByLibrary.simpleMessage("NTP時刻同期"),
    "ntpDesc": MessageLookupByLibrary.simpleMessage("NTP時刻同期サービスを使用"),
    "ntpInterval": MessageLookupByLibrary.simpleMessage("更新間隔"),
    "ntpPort": MessageLookupByLibrary.simpleMessage("ポート"),
    "ntpServer": MessageLookupByLibrary.simpleMessage("サーバー"),
    "ntpStatus": MessageLookupByLibrary.simpleMessage("ステータス"),
    "ntpStatusDesc": MessageLookupByLibrary.simpleMessage("NTP時刻同期サービスを有効化"),
    "nullNodeDesc": MessageLookupByLibrary.simpleMessage(
      "ノードがありません。先に追加してください",
    ),
    "nullProfileDesc": MessageLookupByLibrary.simpleMessage(
      "プロファイルがありません。追加してください",
    ),
    "nullTip": m81,
    "nullUdpConnections": MessageLookupByLibrary.simpleMessage("UDP 接続はありません"),
    "numberRangeInvalid": m82,
    "numberTip": m83,
    "officialChannel": MessageLookupByLibrary.simpleMessage("公式チャンネル"),
    "officialWebsite": MessageLookupByLibrary.simpleMessage("公式サイト"),
    "oneColumn": MessageLookupByLibrary.simpleMessage("1列"),
    "onlinePanel": MessageLookupByLibrary.simpleMessage("オンラインパネル"),
    "onlyIcon": MessageLookupByLibrary.simpleMessage("アイコンのみ"),
    "onlyOtherApps": MessageLookupByLibrary.simpleMessage("サードパーティアプリのみ"),
    "onlyShow": m84,
    "onlyStatisticsProxy": MessageLookupByLibrary.simpleMessage("プロキシ通信のみ統計"),
    "onlyStatisticsProxyDesc": MessageLookupByLibrary.simpleMessage(
      "プロキシ経由の通信量のみカウント",
    ),
    "openDashboard": MessageLookupByLibrary.simpleMessage("Zashboardを開く"),
    "openRouterAdmin": MessageLookupByLibrary.simpleMessage("ゲートウェイを開く"),
    "openSettings": MessageLookupByLibrary.simpleMessage("設定を開く"),
    "operationFailedDetail": MessageLookupByLibrary.simpleMessage(
      "操作に失敗し、原因を特定できませんでした。下の元のメッセージを展開して表示またはコピーできます。",
    ),
    "operatorOrAsn": MessageLookupByLibrary.simpleMessage("組織 / ASN"),
    "options": MessageLookupByLibrary.simpleMessage("オプション"),
    "organizationDomain": MessageLookupByLibrary.simpleMessage("組織 / ドメイン"),
    "other": MessageLookupByLibrary.simpleMessage("その他"),
    "otherSettings": MessageLookupByLibrary.simpleMessage("拡張ツール"),
    "otherSettingsDesc": MessageLookupByLibrary.simpleMessage("拡張ツールの設定を変更"),
    "outboundMode": MessageLookupByLibrary.simpleMessage("アウトバウンドモード"),
    "override": MessageLookupByLibrary.simpleMessage("オーバーライド"),
    "overrideDesc": MessageLookupByLibrary.simpleMessage("プロキシ関連設定のオーバーライド"),
    "overrideDestination": MessageLookupByLibrary.simpleMessage("宛先アドレス上書き"),
    "overrideDestinationDesc": MessageLookupByLibrary.simpleMessage(
      "検出した実ドメインで経路選択",
    ),
    "overrideDns": MessageLookupByLibrary.simpleMessage("DNSオーバーライド"),
    "overrideDnsDesc": MessageLookupByLibrary.simpleMessage(
      "プロファイル内のDNS設定を上書き",
    ),
    "overrideExperimental": MessageLookupByLibrary.simpleMessage(
      "実験的機能オーバーライド",
    ),
    "overrideExperimentalDesc": MessageLookupByLibrary.simpleMessage(
      "プロファイル内の実験的設定を上書き",
    ),
    "overrideNtp": MessageLookupByLibrary.simpleMessage("NTPオーバーライド"),
    "overrideNtpDesc": MessageLookupByLibrary.simpleMessage(
      "プロファイル内のNTP設定を上書き",
    ),
    "overrideOriginRules": MessageLookupByLibrary.simpleMessage("元のルールを上書き"),
    "overrideSniffer": MessageLookupByLibrary.simpleMessage("スニッファーオーバーライド"),
    "overrideSnifferDesc": MessageLookupByLibrary.simpleMessage(
      "プロファイル内のスニッファー設定を上書き",
    ),
    "overrideTestUrl": MessageLookupByLibrary.simpleMessage("テストURL上書き"),
    "overrideTunnel": MessageLookupByLibrary.simpleMessage("トンネルオーバーライド"),
    "overrideTunnelDesc": MessageLookupByLibrary.simpleMessage(
      "プロファイル内のトンネル設定を上書き",
    ),
    "packageListPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "権限が拒否されました。アプリ一覧を取得できません。",
    ),
    "packageListPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "インストール済みアプリ一覧を取得する権限が必要です。許可しますか？",
    ),
    "palette": MessageLookupByLibrary.simpleMessage("パレット"),
    "parsePureIp": MessageLookupByLibrary.simpleMessage("IP直接接続の解析"),
    "parsePureIpDesc": MessageLookupByLibrary.simpleMessage("IP のみでも宛先を特定"),
    "password": MessageLookupByLibrary.simpleMessage("パスワード"),
    "paste": MessageLookupByLibrary.simpleMessage("貼り付け"),
    "pianoWave": MessageLookupByLibrary.simpleMessage("ピアノウェーブ"),
    "pin": MessageLookupByLibrary.simpleMessage("固定"),
    "pleaseBindWebDAV": MessageLookupByLibrary.simpleMessage("WebDAVを連携してください"),
    "pleaseCloseSystemProxyFirst": MessageLookupByLibrary.simpleMessage(
      "最初にシステムプロキシをオフにしてください",
    ),
    "pleaseCloseTunFirst": MessageLookupByLibrary.simpleMessage(
      "最初にTUNモードをオフにしてください",
    ),
    "pleaseEnterScriptName": MessageLookupByLibrary.simpleMessage(
      "スクリプト名を入力してください",
    ),
    "pleaseInputAdminPassword": MessageLookupByLibrary.simpleMessage(
      "管理者パスワードを入力してください",
    ),
    "pleaseUploadFile": MessageLookupByLibrary.simpleMessage(
      "ファイルをアップロードしてください",
    ),
    "pleaseUploadValidQrcode": MessageLookupByLibrary.simpleMessage(
      "有効なQRコード画像をアップロードしてください",
    ),
    "port": MessageLookupByLibrary.simpleMessage("ポート"),
    "portConflictTip": MessageLookupByLibrary.simpleMessage(
      "重複しないポート番号を入力してください",
    ),
    "portTip": m85,
    "pouringHourGlass": MessageLookupByLibrary.simpleMessage("ポーリングアワーグラス"),
    "pouringHourGlassRefined": MessageLookupByLibrary.simpleMessage(
      "リファインドグラス",
    ),
    "powerSwitch": MessageLookupByLibrary.simpleMessage("電源スイッチ"),
    "preferH3Desc": MessageLookupByLibrary.simpleMessage("DoHでHTTP/3を優先使用"),
    "pressKeyboard": MessageLookupByLibrary.simpleMessage("キーを入力してください"),
    "preview": MessageLookupByLibrary.simpleMessage("プレビュー"),
    "privacyCopyMasked": MessageLookupByLibrary.simpleMessage(
      "プライバシーモード中——元の値ではなくマスク済みの値をコピーしました。",
    ),
    "privacyMode": MessageLookupByLibrary.simpleMessage("プライバシーモード"),
    "privacyModeAlreadyOn": MessageLookupByLibrary.simpleMessage(
      "プライバシーモードは既にオンです。オフにするには上部のバナーをタップしてください。",
    ),
    "privacyModeDesc": MessageLookupByLibrary.simpleMessage(
      "機密情報を隠してスクリーンショット共有",
    ),
    "privacyModeOnBanner": MessageLookupByLibrary.simpleMessage(
      "プライバシーモード中——名前とアドレスを非表示。タップで解除。",
    ),
    "privacyModeTitleHint": MessageLookupByLibrary.simpleMessage(
      "長押しまたは右クリックでプライバシーモードに入る",
    ),
    "privacyPermInstallBody": MessageLookupByLibrary.simpleMessage(
      "このアプリは Android の REQUEST_INSTALL_PACKAGES 権限を、アプリ内でアップデートを選んだときにダウンロード済みで検証済みの更新パッケージをシステムインストーラーに渡すためだけに宣言しています。何かを黙ってインストールすることは決してありません：Android 自身の確認が表示され、拒否できます。この権限で他のパッケージをインストールすることはありません。",
    ),
    "privacyPermInstallTitle": MessageLookupByLibrary.simpleMessage(
      "アップデートのインストール（Android）",
    ),
    "privacyPermLocalNetworkBody": MessageLookupByLibrary.simpleMessage(
      "このアプリは Android の ACCESS_LOCAL_NETWORK 権限を、ルールで直接接続や内蔵 Tailscale 入口に振り分けられたときに、家庭用ルーター、NAS、プリンター、tailnet 内の別のデバイスなど、自分のローカルネットワーク内のデバイスへコアが到達できるよう宣言しています。ネットワークのスキャンや棚卸しには使わず、ローカルデバイスに関する情報がアップロードされたり、バックアップやログに書かれたりすることはありません。",
    ),
    "privacyPermLocalNetworkTitle": MessageLookupByLibrary.simpleMessage(
      "ローカルネットワークへのアクセス（Android）",
    ),
    "privacyPermissionsTitle": MessageLookupByLibrary.simpleMessage("権限について"),
    "privateIp": MessageLookupByLibrary.simpleMessage("プライベート / LAN IP アドレス"),
    "process": MessageLookupByLibrary.simpleMessage("プロセス"),
    "processPath": MessageLookupByLibrary.simpleMessage("プロセスパス"),
    "processPriorityFailed": MessageLookupByLibrary.simpleMessage(
      "プロセス優先度の設定に失敗しました。下の元のメッセージを展開して表示またはコピーできます。",
    ),
    "profile": MessageLookupByLibrary.simpleMessage("プロファイル"),
    "profileAndRules": MessageLookupByLibrary.simpleMessage("プロファイルとルール"),
    "profileAutoUpdateFailed": m86,
    "profileAutoUpdateFailedMore": m87,
    "profileAutoUpdateIntervalInvalidValidationDesc":
        MessageLookupByLibrary.simpleMessage("有効な時間を指定してください"),
    "profileAutoUpdateIntervalNullValidationDesc":
        MessageLookupByLibrary.simpleMessage("更新間隔を入力してください"),
    "profileCurrent": MessageLookupByLibrary.simpleMessage("使用中"),
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "プロファイルが変更されました。自動更新をオフにしますか？",
    ),
    "profileImportFailed": m88,
    "profileManage": MessageLookupByLibrary.simpleMessage("プロファイル管理"),
    "profileNameNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "設定名を入力してください",
    ),
    "profileParseErrorDesc": MessageLookupByLibrary.simpleMessage(
      "プロファイルを解析できませんでした。内容が破損しているか、対応していない形式の可能性があります。再インポートするか、プロバイダーから新しいものを取得してください。",
    ),
    "profileSwitchFailedReason": m89,
    "profileSwitchFailedRollbackReason": m90,
    "profileSwitchMode": MessageLookupByLibrary.simpleMessage("ネットワーク設定の切り替え"),
    "profileSyncSummary": m91,
    "profileSyncSummaryWithFailures": m92,
    "profileUpdateFailed": m93,
    "profileUrlInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "http:// または https:// で始まる完全な URL を入力してください。",
    ),
    "profileUrlNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "設定URLを入力してください",
    ),
    "profiles": MessageLookupByLibrary.simpleMessage("サブスク"),
    "profilesSort": MessageLookupByLibrary.simpleMessage("プロファイル並び替え"),
    "progress": MessageLookupByLibrary.simpleMessage("プロセス"),
    "project": MessageLookupByLibrary.simpleMessage("プロジェクト"),
    "projectLinks": MessageLookupByLibrary.simpleMessage("プロジェクトリンク"),
    "providerSideLoadEmpty": MessageLookupByLibrary.simpleMessage(
      "選択したファイルが空です。何も読み込まれていません",
    ),
    "providerSideLoadSeeded": m94,
    "providerSideLoaded": m95,
    "providerUpdated": m96,
    "providerVerifiedLatest": m97,
    "providers": MessageLookupByLibrary.simpleMessage("プロバイダー"),
    "providersCount": m98,
    "providersNoneToUpdate": MessageLookupByLibrary.simpleMessage(
      "更新できるプロバイダーはありません",
    ),
    "providersNoneToUpdateProxy": MessageLookupByLibrary.simpleMessage(
      "更新できるプロキシセットはありません",
    ),
    "providersNoneToUpdateRule": MessageLookupByLibrary.simpleMessage(
      "更新できるルールセットはありません",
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
    "provinceAndCity": MessageLookupByLibrary.simpleMessage("都道府県 / 都市"),
    "proxies": MessageLookupByLibrary.simpleMessage("プロキシ"),
    "proxiesCount": MessageLookupByLibrary.simpleMessage("プロキシノード"),
    "proxiesGuideTitle": MessageLookupByLibrary.simpleMessage("プロキシガイド"),
    "proxiesSetting": MessageLookupByLibrary.simpleMessage("プロキシ設定"),
    "proxy": MessageLookupByLibrary.simpleMessage("プロキシ"),
    "proxyChains": MessageLookupByLibrary.simpleMessage("プロキシチェーン"),
    "proxyGroup": MessageLookupByLibrary.simpleMessage("プロキシグループ"),
    "proxyGroupsCount": MessageLookupByLibrary.simpleMessage("プロキシグループ"),
    "proxyNameserver": MessageLookupByLibrary.simpleMessage("プロキシ用DNS"),
    "proxyNameserverDesc": MessageLookupByLibrary.simpleMessage("ノードのドメイン解決"),
    "proxyPort": MessageLookupByLibrary.simpleMessage("プロキシポート"),
    "proxyPortDesc": MessageLookupByLibrary.simpleMessage("Clashのリスニングポート設定"),
    "proxyProviderNodes": MessageLookupByLibrary.simpleMessage("プロバイダノード"),
    "proxyProviders": MessageLookupByLibrary.simpleMessage("プロキシプロバイダー"),
    "proxyProvidersCount": MessageLookupByLibrary.simpleMessage("プロキシセット"),
    "proxyTraffic": MessageLookupByLibrary.simpleMessage("プロキシトラフィック"),
    "pulse": MessageLookupByLibrary.simpleMessage("パルス"),
    "pulsingGrid": MessageLookupByLibrary.simpleMessage("パルスグリッド"),
    "pumpingHeart": MessageLookupByLibrary.simpleMessage("ハートビート"),
    "pureBlackMode": MessageLookupByLibrary.simpleMessage("ピュアブラックモード"),
    "pureBlackModeDesc": MessageLookupByLibrary.simpleMessage(
      "ダークモードで背景を純黒にします",
    ),
    "qrcode": MessageLookupByLibrary.simpleMessage("QRコード"),
    "qrcodeDesc": MessageLookupByLibrary.simpleMessage("QRコードをスキャンして設定をインポート"),
    "quicGoDisableEcn": MessageLookupByLibrary.simpleMessage("QUIC ECN無効化"),
    "quicGoDisableEcnDesc": MessageLookupByLibrary.simpleMessage(
      "QUIC の輻輳通知マークを無効化",
    ),
    "quicGoDisableGso": MessageLookupByLibrary.simpleMessage("QUIC GSO無効化"),
    "quicGoDisableGsoDesc": MessageLookupByLibrary.simpleMessage(
      "QUIC のセグメントオフロードを無効化",
    ),
    "quicPortSniffer": MessageLookupByLibrary.simpleMessage("QUICポート解析"),
    "quickResponse": MessageLookupByLibrary.simpleMessage("高速レスポンス"),
    "quickResponseDesc": MessageLookupByLibrary.simpleMessage(
      "ネットワーク変更時やノード切り替え時に接続を自動切断",
    ),
    "rainbowScheme": MessageLookupByLibrary.simpleMessage("レインボー"),
    "realTimeSpeed": MessageLookupByLibrary.simpleMessage("リアルタイム速度"),
    "reclaimableMemory": MessageLookupByLibrary.simpleMessage("回収可能"),
    "recordDelayHistory": MessageLookupByLibrary.simpleMessage("遅延履歴を記録"),
    "recordDelayHistoryDesc": MessageLookupByLibrary.simpleMessage(
      "直近7日分のテスト結果をこの端末にのみ保持",
    ),
    "recovery": MessageLookupByLibrary.simpleMessage("復元"),
    "recoveryAll": MessageLookupByLibrary.simpleMessage("すべてのデータを復元"),
    "recoveryDecryptedTip": MessageLookupByLibrary.simpleMessage(
      "現在のパスワードで復号して復元しました",
    ),
    "recoveryProfiles": MessageLookupByLibrary.simpleMessage("プロファイルのみ復元"),
    "recoveryStrategy": MessageLookupByLibrary.simpleMessage("復元戦略"),
    "recoveryStrategyCompatibleDesc": MessageLookupByLibrary.simpleMessage(
      "バックアップを現在のデータに統合し、残せるものは残します。",
    ),
    "recoveryStrategyDesc_compatible": MessageLookupByLibrary.simpleMessage(
      "既存を保持し、IDでバックアップを統合",
    ),
    "recoveryStrategyDesc_override": MessageLookupByLibrary.simpleMessage(
      "既存を消去し、バックアップで完全置換",
    ),
    "recoveryStrategyOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "現在のデータをバックアップで丸ごと置き換えます。",
    ),
    "recoveryStrategy_compatible": MessageLookupByLibrary.simpleMessage("互換"),
    "recoveryStrategy_override": MessageLookupByLibrary.simpleMessage("上書き"),
    "recoverySuccess": MessageLookupByLibrary.simpleMessage("復元成功"),
    "redirPort": MessageLookupByLibrary.simpleMessage("Redirポート"),
    "redo": MessageLookupByLibrary.simpleMessage("やり直し"),
    "refreshAppList": MessageLookupByLibrary.simpleMessage("アプリ一覧を更新"),
    "refreshAppListConfirm": MessageLookupByLibrary.simpleMessage(
      "アプリ一覧を更新しますか？",
    ),
    "regExp": MessageLookupByLibrary.simpleMessage("正規表現"),
    "regenerate": MessageLookupByLibrary.simpleMessage("再生成"),
    "regexInvalid": MessageLookupByLibrary.simpleMessage("正規表現の形式が無効です"),
    "regionGroups": MessageLookupByLibrary.simpleMessage("地域グループ"),
    "regionGroupsTip": MessageLookupByLibrary.simpleMessage(
      "該当ノードがない地域はグループを作成しません。どの地域にも該当しないノードは「其他节点」(その他のノード)に入ります",
    ),
    "regionName": MessageLookupByLibrary.simpleMessage("国/地域名"),
    "regionRegex": MessageLookupByLibrary.simpleMessage("マッチング正規表現"),
    "registerWarp": MessageLookupByLibrary.simpleMessage("Cloudflare WARP を登録"),
    "registerWarpDesc": MessageLookupByLibrary.simpleMessage(
      "WireGuard ランディングノードを作成",
    ),
    "registerWarpFailed": MessageLookupByLibrary.simpleMessage(
      "WARP の登録に失敗しました",
    ),
    "registerWarpTip": m108,
    "regularNode": MessageLookupByLibrary.simpleMessage("通常ノード"),
    "regularNodeDesc": MessageLookupByLibrary.simpleMessage(
      "直接接続し、選択したプロキシグループに追加します",
    ),
    "reject": MessageLookupByLibrary.simpleMessage("ブロック"),
    "relatedSettings": MessageLookupByLibrary.simpleMessage("関連設定"),
    "remainingTraffic": MessageLookupByLibrary.simpleMessage("残りデータ量"),
    "remote": MessageLookupByLibrary.simpleMessage("リモート"),
    "remoteBackupDesc": MessageLookupByLibrary.simpleMessage(
      "WebDAVへデータをバックアップ",
    ),
    "remoteDestination": MessageLookupByLibrary.simpleMessage("リモート宛先"),
    "remoteRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "WebDAVからデータを復元",
    ),
    "remove": MessageLookupByLibrary.simpleMessage("削除"),
    "rename": MessageLookupByLibrary.simpleMessage("名前変更"),
    "replace": MessageLookupByLibrary.simpleMessage("置換"),
    "replaceAll": MessageLookupByLibrary.simpleMessage("すべて置換"),
    "request": MessageLookupByLibrary.simpleMessage("リクエスト"),
    "reset": MessageLookupByLibrary.simpleMessage("リセット"),
    "resetIconCache": MessageLookupByLibrary.simpleMessage("アイコンキャッシュをリセット"),
    "resetIconCacheDesc": MessageLookupByLibrary.simpleMessage(
      "ローカルのアイコンキャッシュをリセットしますか？アプリがリモートリンクから自動的に再取得するため、この操作は安全です。",
    ),
    "resetTip": MessageLookupByLibrary.simpleMessage("本当にリセットしますか？"),
    "resizeTile": MessageLookupByLibrary.simpleMessage("タイルのサイズ変更"),
    "resourceBundled": MessageLookupByLibrary.simpleMessage("同梱"),
    "resourceChannel": MessageLookupByLibrary.simpleMessage("チャンネル"),
    "resources": MessageLookupByLibrary.simpleMessage("外部リソース"),
    "resourcesDesc": MessageLookupByLibrary.simpleMessage("外部リソースやルールセットを表示"),
    "respectRules": MessageLookupByLibrary.simpleMessage("ルールに従う"),
    "respectRulesDesc": MessageLookupByLibrary.simpleMessage("DNS も振り分けルールに従う"),
    "restart": MessageLookupByLibrary.simpleMessage("再起動"),
    "restartApp": MessageLookupByLibrary.simpleMessage("アプリ再起動"),
    "restartCoreDesc": MessageLookupByLibrary.simpleMessage("カーネルを手動で再起動しますか？"),
    "restartCoreFailedSolution": MessageLookupByLibrary.simpleMessage(
      "対処法：数秒待ってから再試行してください。繰り返し失敗する場合は、アプリを完全に終了して開き直してください。それでも直らない場合は、この表示のスクリーンショットを送ってください。",
    ),
    "restartCoreTitle": MessageLookupByLibrary.simpleMessage("カーネル再起動"),
    "restartTip": MessageLookupByLibrary.simpleMessage("TUNの再起動後に有効化されます"),
    "restore": MessageLookupByLibrary.simpleMessage("元に戻す"),
    "restoreBundled": MessageLookupByLibrary.simpleMessage("内蔵版に戻す"),
    "restoreDefaults": MessageLookupByLibrary.simpleMessage("既定に戻す"),
    "restoreInProgress": MessageLookupByLibrary.simpleMessage(
      "復元がすでに進行中です。完了するまでお待ちください。",
    ),
    "restoreStageApplying": MessageLookupByLibrary.simpleMessage(
      "バックアップを適用しています。アプリを開いたままにしてください…",
    ),
    "restoreStageDecrypting": MessageLookupByLibrary.simpleMessage(
      "バックアップを復号して読み取っています…",
    ),
    "restoreStageDownloading": m109,
    "restoreStageListing": MessageLookupByLibrary.simpleMessage(
      "サーバーからバックアップ一覧を取得しています…",
    ),
    "retry": MessageLookupByLibrary.simpleMessage("再試行"),
    "rightClickBehavior": MessageLookupByLibrary.simpleMessage("右クリック"),
    "ring": MessageLookupByLibrary.simpleMessage("リング"),
    "ripple": MessageLookupByLibrary.simpleMessage("リップル"),
    "rootDaemonWatch": MessageLookupByLibrary.simpleMessage("ルールウォッチドッグ"),
    "rootDaemonWatchDesc": MessageLookupByLibrary.simpleMessage(
      "ルートモードの実行中、アドレスやテザリング用インターフェースが変化したらそのルールを再適用し、異常終了後の残り物を片付けます。",
    ),
    "rootEbpfHelp": MessageLookupByLibrary.simpleMessage(
      "このカーネルは eBPF を公開していないため、BPF2SOCKS は実行できません。別のルートモードを選ぶか、eBPF が有効なカーネルを使ってください。",
    ),
    "rootGuide": MessageLookupByLibrary.simpleMessage("操作ガイド"),
    "rootGuideNotes": MessageLookupByLibrary.simpleMessage("注意事項"),
    "rootGuidePrereq": MessageLookupByLibrary.simpleMessage("前提条件"),
    "rootGuideScenes": MessageLookupByLibrary.simpleMessage("使う場面"),
    "rootGuideSteps": MessageLookupByLibrary.simpleMessage("有効化と切り替えの方法"),
    "rootGuideTroubles": MessageLookupByLibrary.simpleMessage("トラブルシューティング"),
    "rootNoRootHelp": MessageLookupByLibrary.simpleMessage(
      "ルート権限がありません：ルートマネージャー（Magisk、KernelSU、APatch）でこのアプリにスーパーユーザー権限を付与してから、再試行してください。",
    ),
    "rootStatusEbpfNo": MessageLookupByLibrary.simpleMessage("eBPF：未対応"),
    "rootStatusEbpfOk": MessageLookupByLibrary.simpleMessage("eBPF：対応"),
    "rootStatusNoRoot": MessageLookupByLibrary.simpleMessage("ルート権限：利用不可"),
    "rootStatusRooted": MessageLookupByLibrary.simpleMessage("ルート権限：付与済み"),
    "rotatingCircle": MessageLookupByLibrary.simpleMessage("ローテーション"),
    "rotatingPlain": MessageLookupByLibrary.simpleMessage("プレーンローテーション"),
    "routeAddCount": m110,
    "routeCategoryAi": MessageLookupByLibrary.simpleMessage("AI"),
    "routeCategoryDeveloper": MessageLookupByLibrary.simpleMessage("開発ツール"),
    "routeCategoryFinance": MessageLookupByLibrary.simpleMessage("金融・決済"),
    "routeCategoryGaming": MessageLookupByLibrary.simpleMessage("ゲーム"),
    "routeCategorySocial": MessageLookupByLibrary.simpleMessage("SNS・通信"),
    "routeCategoryStreaming": MessageLookupByLibrary.simpleMessage("ストリーミング"),
    "routeCategoryTech": MessageLookupByLibrary.simpleMessage("テック"),
    "routeNameInvalid": MessageLookupByLibrary.simpleMessage(
      "名前にカンマや改行は使用できません",
    ),
    "routeRemoveCount": m111,
    "routeTarget": MessageLookupByLibrary.simpleMessage("デフォルトの出口"),
    "routeTrace": MessageLookupByLibrary.simpleMessage("ルートトレース"),
    "routeTraceChain": MessageLookupByLibrary.simpleMessage("プロキシチェーン"),
    "routeTraceCheckedRules": MessageLookupByLibrary.simpleMessage("確認したルール"),
    "routeTraceDesc": MessageLookupByLibrary.simpleMessage(
      "ドメインがアプリ内でどう解決され、どのルールに当たって、最後はプロキシか直接かを通して見ます",
    ),
    "routeTraceDescShort": MessageLookupByLibrary.simpleMessage(
      "ドメインの解決とルーティングを追跡",
    ),
    "routeTraceDns": MessageLookupByLibrary.simpleMessage("DNS 解決"),
    "routeTraceDnsBy": m112,
    "routeTraceDnsIp": MessageLookupByLibrary.simpleMessage(
      "ターゲットは IP のため解決不要",
    ),
    "routeTraceDnsSkipped": MessageLookupByLibrary.simpleMessage(
      "照合中に IP 解決は不要でした",
    ),
    "routeTraceFinal": MessageLookupByLibrary.simpleMessage("最終アウトバウンド"),
    "routeTraceHint": MessageLookupByLibrary.simpleMessage("ドメイン、IP または URL"),
    "routeTraceHostsHit": m113,
    "routeTraceInput": MessageLookupByLibrary.simpleMessage("ターゲット"),
    "routeTraceModeDirect": MessageLookupByLibrary.simpleMessage(
      "ダイレクトモード: すべて直接接続",
    ),
    "routeTraceModeGlobal": MessageLookupByLibrary.simpleMessage(
      "グローバルモード: すべて GLOBAL を使用",
    ),
    "routeTraceNoMatch": MessageLookupByLibrary.simpleMessage(
      "一致するルールがなく DIRECT を使用",
    ),
    "routeTraceRules": MessageLookupByLibrary.simpleMessage("ルール照合"),
    "routeTraceRulesSummary": m114,
    "routeTraceRulesTotal": m115,
    "routeTraceSkipMissing": MessageLookupByLibrary.simpleMessage(
      "ターゲットがないためスキップ",
    ),
    "routeTraceSkipPass": MessageLookupByLibrary.simpleMessage("PASS でスキップ"),
    "routeTraceSkipUdp": MessageLookupByLibrary.simpleMessage("UDP 非対応のためスキップ"),
    "routeTraceStopped": MessageLookupByLibrary.simpleMessage(
      "プロキシが停止中のためルートを再現できません",
    ),
    "routeTraceTrigger": MessageLookupByLibrary.simpleMessage("DNS 解決を実行"),
    "routeTraceTruncated": MessageLookupByLibrary.simpleMessage(
      "最初の 3000 件のみ表示",
    ),
    "routeTraceUdpUnsupported": MessageLookupByLibrary.simpleMessage(
      "このアウトバウンドは UDP 非対応",
    ),
    "routeTraceViewRules": MessageLookupByLibrary.simpleMessage("確認したルールを表示"),
    "rule": MessageLookupByLibrary.simpleMessage("ルール"),
    "ruleAdded": MessageLookupByLibrary.simpleMessage("ルールを追加して適用しました"),
    "ruleAlreadyExists": MessageLookupByLibrary.simpleMessage("このルールは既にあります"),
    "ruleCount": m116,
    "ruleCountIncluded": m117,
    "ruleDescAnd": MessageLookupByLibrary.simpleMessage(
      "すべての子条件が一致：((A),(B))。",
    ),
    "ruleDescDomain": MessageLookupByLibrary.simpleMessage(
      "この完全なドメインだけに一致します。",
    ),
    "ruleDescDomainKeyword": MessageLookupByLibrary.simpleMessage(
      "この文字列を含むドメインに一致します。",
    ),
    "ruleDescDomainRegex": MessageLookupByLibrary.simpleMessage(
      "正規表現でドメインに一致します。",
    ),
    "ruleDescDomainSuffix": MessageLookupByLibrary.simpleMessage(
      "このドメインとすべてのサブドメインに一致します。",
    ),
    "ruleDescDscp": MessageLookupByLibrary.simpleMessage("DSCP 値に一致します。"),
    "ruleDescDstPort": MessageLookupByLibrary.simpleMessage("宛先ポートに一致します。"),
    "ruleDescGeoip": MessageLookupByLibrary.simpleMessage(
      "宛先 IP の国/地域コードに一致します。",
    ),
    "ruleDescGeosite": MessageLookupByLibrary.simpleMessage(
      "cn や google などの GeoSite カテゴリに一致します。",
    ),
    "ruleDescInName": MessageLookupByLibrary.simpleMessage("インバウンド名に一致します。"),
    "ruleDescInPort": MessageLookupByLibrary.simpleMessage(
      "インバウンド（待ち受け）ポートに一致します。",
    ),
    "ruleDescInType": MessageLookupByLibrary.simpleMessage(
      "SOCKS や TUN などのインバウンド種別に一致します。",
    ),
    "ruleDescInUser": MessageLookupByLibrary.simpleMessage(
      "インバウンドのユーザー名に一致します。",
    ),
    "ruleDescIpAsn": MessageLookupByLibrary.simpleMessage(
      "宛先 IP の ASN 番号に一致します。",
    ),
    "ruleDescIpCidr": MessageLookupByLibrary.simpleMessage(
      "203.0.113.0/24 のような IPv4 範囲に一致します。",
    ),
    "ruleDescIpCidr6": MessageLookupByLibrary.simpleMessage(
      "2001:db8::/32 のような IPv6 範囲に一致します。",
    ),
    "ruleDescIpSuffix": MessageLookupByLibrary.simpleMessage(
      "この末尾で終わる IP に一致します。",
    ),
    "ruleDescMatch": MessageLookupByLibrary.simpleMessage(
      "残りすべてに一致します（最終フォールバック）。",
    ),
    "ruleDescNetwork": MessageLookupByLibrary.simpleMessage(
      "tcp または udp のネットワーク種別に一致します。",
    ),
    "ruleDescNot": MessageLookupByLibrary.simpleMessage("子条件が一致しない場合：((A))。"),
    "ruleDescOr": MessageLookupByLibrary.simpleMessage(
      "いずれかの子条件が一致：((A),(B))。",
    ),
    "ruleDescProcessName": MessageLookupByLibrary.simpleMessage(
      "プロセス（アプリ）名に一致します。",
    ),
    "ruleDescProcessNameRegex": MessageLookupByLibrary.simpleMessage(
      "正規表現でプロセス名に一致します。",
    ),
    "ruleDescProcessPath": MessageLookupByLibrary.simpleMessage(
      "プロセスの完全なパスに一致します。",
    ),
    "ruleDescProcessPathRegex": MessageLookupByLibrary.simpleMessage(
      "正規表現でプロセスパスに一致します。",
    ),
    "ruleDescRuleSet": MessageLookupByLibrary.simpleMessage(
      "ルールプロバイダ（ルールセット）に一致します。",
    ),
    "ruleDescSrcGeoip": MessageLookupByLibrary.simpleMessage(
      "送信元 IP の国/地域コードに一致します。",
    ),
    "ruleDescSrcIpAsn": MessageLookupByLibrary.simpleMessage(
      "送信元 IP の ASN 番号に一致します。",
    ),
    "ruleDescSrcIpCidr": MessageLookupByLibrary.simpleMessage(
      "送信元 IP の範囲に一致します。",
    ),
    "ruleDescSrcIpSuffix": MessageLookupByLibrary.simpleMessage(
      "この末尾で終わる送信元 IP に一致します。",
    ),
    "ruleDescSrcPort": MessageLookupByLibrary.simpleMessage("送信元ポートに一致します。"),
    "ruleDescSubRule": MessageLookupByLibrary.simpleMessage(
      "一致した通信をサブルールセットへ渡します。",
    ),
    "ruleDescUid": MessageLookupByLibrary.simpleMessage(
      "アプリのユーザー ID（UID）に一致します。",
    ),
    "ruleDirectConfirmAction": MessageLookupByLibrary.simpleMessage("それでも直接接続"),
    "ruleDirectConsequence": MessageLookupByLibrary.simpleMessage(
      "直接接続：プロキシを通さず直接つなぎます。この宛先は国内・プライベート・テールネットと判定されており、直接接続は振り分けルールに合います。",
    ),
    "ruleDirectForeignWarning": MessageLookupByLibrary.simpleMessage(
      "警告：この宛先は国内と判定されていません。直接接続はプロキシを迂回し、あなたの実際のネットワークアドレスが宛先に直接見えます。中国国外の通信はプロキシ必須という振り分けもこのルールで上書きされます。それでも直接接続しますか？",
    ),
    "ruleDirectWarningTitle": MessageLookupByLibrary.simpleMessage(
      "プロキシを迂回しますか？",
    ),
    "ruleGroupConsequence": MessageLookupByLibrary.simpleMessage(
      "ポリシーグループ：この宛先の通信は選択したグループに渡され、グループの現在の選択に従います。",
    ),
    "ruleHits": MessageLookupByLibrary.simpleMessage("ルールヒット"),
    "ruleName": MessageLookupByLibrary.simpleMessage("ルール名"),
    "rulePreviewBody": m118,
    "rulePreviewTitle": MessageLookupByLibrary.simpleMessage("ルールのプレビュー"),
    "ruleProviderEntries": MessageLookupByLibrary.simpleMessage("ルール項目"),
    "ruleProviders": MessageLookupByLibrary.simpleMessage("ルールプロバイダー"),
    "ruleProvidersCount": MessageLookupByLibrary.simpleMessage("ルールセット"),
    "ruleRejectConsequence": MessageLookupByLibrary.simpleMessage(
      "拒否：この宛先をブロックします。接続は即座に切断され、アプリから到達できなくなります。",
    ),
    "ruleSendTo": MessageLookupByLibrary.simpleMessage("送信先"),
    "ruleSetFileMismatch": MessageLookupByLibrary.simpleMessage(
      "このルールセットに配信されたファイルが、プロファイルで宣言された種類と一致しません。購読または変換サービスが生成したファイル側の問題であることがほとんどです。対処法：提供元へ連絡するか、別のソースに切り替えて再同期してください。",
    ),
    "ruleSetMissing": m119,
    "ruleSets": MessageLookupByLibrary.simpleMessage("ルールセット"),
    "ruleSort": MessageLookupByLibrary.simpleMessage("ルールの順序"),
    "ruleTarget": MessageLookupByLibrary.simpleMessage("ルールターゲット"),
    "ruleTargetDirect": MessageLookupByLibrary.simpleMessage("直接接続"),
    "ruleTargetReject": MessageLookupByLibrary.simpleMessage("拒否"),
    "ruleTypeAnd": MessageLookupByLibrary.simpleMessage("AND"),
    "ruleTypeDomain": MessageLookupByLibrary.simpleMessage("ドメイン"),
    "ruleTypeDomainKeyword": MessageLookupByLibrary.simpleMessage("キーワード"),
    "ruleTypeDomainRegex": MessageLookupByLibrary.simpleMessage("正規表現"),
    "ruleTypeDomainSuffix": MessageLookupByLibrary.simpleMessage("サフィックス"),
    "ruleTypeDscp": MessageLookupByLibrary.simpleMessage("DSCP"),
    "ruleTypeDstPort": MessageLookupByLibrary.simpleMessage("宛先ポート"),
    "ruleTypeGeoip": MessageLookupByLibrary.simpleMessage("GeoIP"),
    "ruleTypeGeosite": MessageLookupByLibrary.simpleMessage("GeoSite"),
    "ruleTypeInName": MessageLookupByLibrary.simpleMessage("受信名"),
    "ruleTypeInPort": MessageLookupByLibrary.simpleMessage("受信ポート"),
    "ruleTypeInType": MessageLookupByLibrary.simpleMessage("受信タイプ"),
    "ruleTypeInUser": MessageLookupByLibrary.simpleMessage("受信ユーザー"),
    "ruleTypeIpAsn": MessageLookupByLibrary.simpleMessage("IP ASN"),
    "ruleTypeIpCidr": MessageLookupByLibrary.simpleMessage("IP範囲"),
    "ruleTypeIpCidr6": MessageLookupByLibrary.simpleMessage("IPv6範囲"),
    "ruleTypeIpSuffix": MessageLookupByLibrary.simpleMessage("IPサフィックス"),
    "ruleTypeMatch": MessageLookupByLibrary.simpleMessage("マッチ"),
    "ruleTypeNetwork": MessageLookupByLibrary.simpleMessage("ネットワーク"),
    "ruleTypeNot": MessageLookupByLibrary.simpleMessage("NOT"),
    "ruleTypeOr": MessageLookupByLibrary.simpleMessage("OR"),
    "ruleTypeProcessName": MessageLookupByLibrary.simpleMessage("プロセス名"),
    "ruleTypeProcessNameRegex": MessageLookupByLibrary.simpleMessage("名前正規表現"),
    "ruleTypeProcessPath": MessageLookupByLibrary.simpleMessage("プロセスパス"),
    "ruleTypeProcessPathRegex": MessageLookupByLibrary.simpleMessage("パス正規表現"),
    "ruleTypeRuleSet": MessageLookupByLibrary.simpleMessage("ルールセット"),
    "ruleTypeSrcGeoip": MessageLookupByLibrary.simpleMessage("送信元GeoIP"),
    "ruleTypeSrcIpAsn": MessageLookupByLibrary.simpleMessage("送信元ASN"),
    "ruleTypeSrcIpCidr": MessageLookupByLibrary.simpleMessage("送信元IP範囲"),
    "ruleTypeSrcIpSuffix": MessageLookupByLibrary.simpleMessage("送信元サフィックス"),
    "ruleTypeSrcPort": MessageLookupByLibrary.simpleMessage("送信元ポート"),
    "ruleTypeSubRule": MessageLookupByLibrary.simpleMessage("サブルール"),
    "ruleTypeUid": MessageLookupByLibrary.simpleMessage("UID"),
    "rulesCheckedCount": m120,
    "rulesCount": MessageLookupByLibrary.simpleMessage("ルーティング規則"),
    "rulesRemovedCount": m121,
    "rulesetCheckFailed": MessageLookupByLibrary.simpleMessage(
      "ルールセットのチェックに失敗しました",
    ),
    "runMode": MessageLookupByLibrary.simpleMessage("実行モード"),
    "runModeBpf2socks": MessageLookupByLibrary.simpleMessage("BPF2SOCKS（Root）"),
    "runModeBpf2socksDesc": MessageLookupByLibrary.simpleMessage(
      "eBPF が低オーバーヘッドでトラフィックをコアの SOCKS5 ポートに取り込みます。eBPF 対応カーネルが必要です。",
    ),
    "runModeDesc": MessageLookupByLibrary.simpleMessage(
      "Android 上でのプロキシの実行方法です。VPN モードはルート不要です。他のモードはコアをルートとして実行し、明示的に選ぶ必要があります。",
    ),
    "runModeTproxy": MessageLookupByLibrary.simpleMessage("TPROXY（Root）"),
    "runModeTproxyDesc": MessageLookupByLibrary.simpleMessage(
      "コアがルートとして動き、iptables がトラフィックを透過的に誘導します。VPN スロットは使いません。",
    ),
    "runModeTun2socks": MessageLookupByLibrary.simpleMessage("TUN2SOCKS（Root）"),
    "runModeTun2socksDesc": MessageLookupByLibrary.simpleMessage(
      "TUN デバイスがトラフィックをコアの SOCKS5 ポートへ送ります。TUN モードの調子が悪いときの代替です。",
    ),
    "runModeTunRoot": MessageLookupByLibrary.simpleMessage("TUN（Root）"),
    "runModeTunRootDesc": MessageLookupByLibrary.simpleMessage(
      "コアがルートとして動き、自身の TUN デバイスとルートを管理します。",
    ),
    "runModeVpn": MessageLookupByLibrary.simpleMessage("VPN モード"),
    "runModeVpnDesc": MessageLookupByLibrary.simpleMessage(
      "Android の VPN サービス経由で動きます。ルート不要で、これが既定です。",
    ),
    "runTime": MessageLookupByLibrary.simpleMessage("稼働時間"),
    "runningMode": MessageLookupByLibrary.simpleMessage("実行モード"),
    "runtimeConfig": MessageLookupByLibrary.simpleMessage("ランタイム設定"),
    "rustEngineGuideBody": MessageLookupByLibrary.simpleMessage(
      "何か：各接続がどのノードを使うかを決めるルール判定を、デフォルトで高速な Rust エンジンが行い、Go エンジンが常に横で検証します。\nデフォルト：オン。そのままで大丈夫です。設定の読み込みごとにまずプローブ検証を行い、Rust と Go の判定が完全に一致（不一致ゼロ）した場合のみ Rust が判定します。不一致やエンジン利用不可の場合は全体が自動で Go に戻り、理由がログに残ります。\n操作：1. 拡張ツールページで「Rust ルールエンジン」スイッチを見つけます。2. オフで純 Go、オンでデフォルトの置き換えに戻ります。3. 切替後はコアが自動で再読み込みされ、数秒で有効になります。アプリの再起動は不要です。\n変更すると：オフにしても振り分け結果は変わらず、判定速度が Go に戻るだけです。オンにすると再度プローブ検証を通ってから有効になります。既存の接続には影響せず、新しい接続から新しい状態で判定します。\nよくある問題：ログに Rust フォールバック警告が出たら、まず警告内の理由を確認してください。Rust を完全に止めたい場合はこのスイッチをオフにしてください。スイッチ状態はこのデバイスに保存され、バックアップ復元で勝手にオンになることはありません。",
    ),
    "rustEngineGuideTitle": MessageLookupByLibrary.simpleMessage(
      "Rust ルールエンジンの説明",
    ),
    "rustEngineSwitch": MessageLookupByLibrary.simpleMessage("Rust ルールエンジン"),
    "rustEngineSwitchDesc": MessageLookupByLibrary.simpleMessage(
      "ルール照合は Rust エンジンが担当",
    ),
    "rustEngineSwitchFailed": MessageLookupByLibrary.simpleMessage(
      "Rust エンジンのスイッチを保存できませんでした。状態は変わっていません。",
    ),
    "rustEngineSwitchOffToast": MessageLookupByLibrary.simpleMessage(
      "オフにしました：コア再読み込み後は全て純 Go が判定します。",
    ),
    "rustEngineSwitchOnToast": MessageLookupByLibrary.simpleMessage(
      "オンにしました：コア再読み込み後にまずプローブ検証を行い、不一致ゼロの場合のみ Rust が判定します。不合格なら自動で Go に戻ります。",
    ),
    "save": MessageLookupByLibrary.simpleMessage("保存"),
    "saveChanges": MessageLookupByLibrary.simpleMessage("変更を保存しますか？"),
    "saveTip": MessageLookupByLibrary.simpleMessage("保存してもよろしいですか？"),
    "script": MessageLookupByLibrary.simpleMessage("オーバーライドスクリプト"),
    "scriptDesc": MessageLookupByLibrary.simpleMessage(
      "JavaScript オーバーライドスクリプトを設定",
    ),
    "scriptFileEmpty": MessageLookupByLibrary.simpleMessage(
      "選択したスクリプトファイルは空です。何もインポートされませんでした。",
    ),
    "scriptOptAcademic": MessageLookupByLibrary.simpleMessage("学術・研究"),
    "scriptOptAddAllNodes": MessageLookupByLibrary.simpleMessage(
      "全ノードを振り分けグループに追加",
    ),
    "scriptOptAllowDirectQuic": MessageLookupByLibrary.simpleMessage(
      "直接QUICを許可",
    ),
    "scriptOptAutoSelect": MessageLookupByLibrary.simpleMessage("自動選択"),
    "scriptOptBlockForeignQuic": MessageLookupByLibrary.simpleMessage(
      "国外QUICをブロック",
    ),
    "scriptOptBlockWebRtc": MessageLookupByLibrary.simpleMessage("WebRTCをブロック"),
    "scriptOptFailover": MessageLookupByLibrary.simpleMessage("フェイルオーバー"),
    "scriptOptFilterHighMultiplier": MessageLookupByLibrary.simpleMessage(
      "高倍率ノードを除外",
    ),
    "scriptOptFilterLowMultiplier": MessageLookupByLibrary.simpleMessage(
      "低倍率ノードを除外",
    ),
    "scriptOptFilterNonRegion": MessageLookupByLibrary.simpleMessage(
      "地域外ノードを除外",
    ),
    "scriptOptForceTun": MessageLookupByLibrary.simpleMessage("TUNを強制"),
    "scriptOptHideRegionManualGroups": MessageLookupByLibrary.simpleMessage(
      "地域手動選択グループを非表示",
    ),
    "scriptOptHighLowMultiplierGroups": MessageLookupByLibrary.simpleMessage(
      "高低倍率グループを生成",
    ),
    "scriptOptLoadBalance": MessageLookupByLibrary.simpleMessage("負荷分散"),
    "scriptOptManualSelect": MessageLookupByLibrary.simpleMessage("手動選択"),
    "scriptOptMinimalCnGlobal": MessageLookupByLibrary.simpleMessage(
      "国内・国外のミニマル振り分け",
    ),
    "scriptOptMinimalMode": MessageLookupByLibrary.simpleMessage("ミニマルモード"),
    "scriptOptMultiplierGroups": MessageLookupByLibrary.simpleMessage(
      "倍率グループを生成",
    ),
    "scriptOptPreferCnDns": MessageLookupByLibrary.simpleMessage("国内DNS高速化を優先"),
    "scriptOptPreferIpv6Nodes": MessageLookupByLibrary.simpleMessage(
      "IPv6ノードを優先",
    ),
    "scriptOptProxyIpv4First": MessageLookupByLibrary.simpleMessage(
      "プロキシはIPv4優先",
    ),
    "scriptOptProxyIpv6First": MessageLookupByLibrary.simpleMessage(
      "プロキシはIPv6優先",
    ),
    "scriptOptRegionAutoGroups": MessageLookupByLibrary.simpleMessage(
      "地域自動選択グループを生成",
    ),
    "scriptOptRemoteTools": MessageLookupByLibrary.simpleMessage("リモート操作ツール"),
    "scriptOptResidentialGroups": MessageLookupByLibrary.simpleMessage(
      "住宅ノードグループを生成",
    ),
    "scriptOtherOptions": MessageLookupByLibrary.simpleMessage("その他の設定"),
    "scriptPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "スクリプトは割り当てたプロファイルでのみ実行されます（既定では未割り当て）。そのプロファイルの構成全体（ノードの資格情報を含む）を読み書きできますが、ネットワークやファイルにはアクセスできません。信頼できるスクリプトだけを割り当ててください。",
    ),
    "search": MessageLookupByLibrary.simpleMessage("検索"),
    "searchIcons": MessageLookupByLibrary.simpleMessage("アイコンを検索"),
    "searchRuleSets": MessageLookupByLibrary.simpleMessage("ルールセットを検索"),
    "searchServices": MessageLookupByLibrary.simpleMessage("サービス名で検索"),
    "seconds": MessageLookupByLibrary.simpleMessage("秒"),
    "secretCopied": MessageLookupByLibrary.simpleMessage(
      "パスワードをクリップボードにコピーしました",
    ),
    "selectAll": MessageLookupByLibrary.simpleMessage("すべて選択"),
    "selectBackupVersion": MessageLookupByLibrary.simpleMessage(
      "バックアップバージョンの選択",
    ),
    "selectIcon": MessageLookupByLibrary.simpleMessage("アイコンを選択"),
    "selected": MessageLookupByLibrary.simpleMessage("選択済み"),
    "selectedCountTitle": m122,
    "serviceReady": MessageLookupByLibrary.simpleMessage("サービス準備完了"),
    "serviceRunning": MessageLookupByLibrary.simpleMessage("サービス稼働中"),
    "serviceStartStopFailed": m123,
    "setcapFailedFallback": MessageLookupByLibrary.simpleMessage(
      "ファイルケーパビリティを付与できなかったため、setuid にフォールバックしました",
    ),
    "setcapNotInstalledFallback": MessageLookupByLibrary.simpleMessage(
      "setcap がインストールされていないため、setuid にフォールバックしました",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("設定"),
    "sharedAddress": MessageLookupByLibrary.simpleMessage("共有アドレス"),
    "show": MessageLookupByLibrary.simpleMessage("表示"),
    "showHiddenItems": MessageLookupByLibrary.simpleMessage("非表示のグループを表示"),
    "showMenu": MessageLookupByLibrary.simpleMessage("メニューを開く"),
    "showPanel": MessageLookupByLibrary.simpleMessage("ウィンドウを表示"),
    "showStartSwitch": MessageLookupByLibrary.simpleMessage("単独スイッチ表示"),
    "showStartSwitchDesc": MessageLookupByLibrary.simpleMessage(
      "ホーム画面に独立スイッチを表示",
    ),
    "shrink": MessageLookupByLibrary.simpleMessage("コンパクト"),
    "sidebarFlyout": MessageLookupByLibrary.simpleMessage("ホバーパネル"),
    "sidebarFlyoutDelay": MessageLookupByLibrary.simpleMessage("表示までの遅延"),
    "sidebarFlyoutDelayDesc": MessageLookupByLibrary.simpleMessage(
      "ナビゲーションにポインターを合わせてからフライアウトが開くまでの時間。",
    ),
    "sidebarFlyoutDesc": MessageLookupByLibrary.simpleMessage(
      "ナビゲーションのホバーカードを表示",
    ),
    "sidebarFlyoutEntries": MessageLookupByLibrary.simpleMessage("表示項目"),
    "sidebarFlyoutOutsideTools": MessageLookupByLibrary.simpleMessage(
      "「ツール」ページ以外でのみ表示",
    ),
    "sidebarToggle": MessageLookupByLibrary.simpleMessage("サイドバーの表示切替"),
    "silentLaunch": MessageLookupByLibrary.simpleMessage("サイレント起動"),
    "silentLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "画面を表示せずバックグラウンドで起動",
    ),
    "size": MessageLookupByLibrary.simpleMessage("サイズ"),
    "skipDomain": MessageLookupByLibrary.simpleMessage("除外ドメイン"),
    "skipDomainDesc": MessageLookupByLibrary.simpleMessage(
      "このリストのドメインは識別せず、そのまま通します",
    ),
    "skipDstAddress": MessageLookupByLibrary.simpleMessage("除外宛先IP"),
    "skipDstAddressDesc": MessageLookupByLibrary.simpleMessage(
      "これらの IP への接続は識別しません",
    ),
    "skipLocalAuth": MessageLookupByLibrary.simpleMessage("ローカル認証をスキップ"),
    "skipLocalAuthDesc": MessageLookupByLibrary.simpleMessage("ローカル端末の認証をスキップ"),
    "skipSrcAddress": MessageLookupByLibrary.simpleMessage("除外送信元IP"),
    "skipSrcAddressDesc": MessageLookupByLibrary.simpleMessage(
      "これらの IP からの接続は識別しません",
    ),
    "slow": MessageLookupByLibrary.simpleMessage("遅い"),
    "smartAutoStop": MessageLookupByLibrary.simpleMessage("スマート自動停止"),
    "smartAutoStopDesc": MessageLookupByLibrary.simpleMessage(
      "指定ネットワーク接続時にプロキシを停止",
    ),
    "smartAutoStopServiceRunning": MessageLookupByLibrary.simpleMessage(
      "スマート自動停止サービス稼働中",
    ),
    "smartDelayLaunch": MessageLookupByLibrary.simpleMessage("遅延起動"),
    "smartDelayLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "ネットワーク接続完了後に起動",
    ),
    "smartNetwork": MessageLookupByLibrary.simpleMessage("ネットワーク別に履歴を分離"),
    "smartNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "自宅Wi-Fiとモバイル通信で記録を分ける",
    ),
    "smartSensitivity": MessageLookupByLibrary.simpleMessage("切替感度"),
    "smartSensitivityActive": MessageLookupByLibrary.simpleMessage("敏感"),
    "smartSensitivityActiveDesc": MessageLookupByLibrary.simpleMessage(
      "より良いノードがあれば早く切替",
    ),
    "smartSensitivityBalanced": MessageLookupByLibrary.simpleMessage("バランス"),
    "smartSensitivityBalancedDesc": MessageLookupByLibrary.simpleMessage(
      "ほとんどのネットワークに推奨",
    ),
    "smartSensitivityLazy": MessageLookupByLibrary.simpleMessage("鈍感"),
    "smartSensitivityLazyDesc": MessageLookupByLibrary.simpleMessage(
      "めったに切り替えず、明確に良いときだけ",
    ),
    "smartTakeover": MessageLookupByLibrary.simpleMessage("スマート切替"),
    "smartTakeoverDesc": MessageLookupByLibrary.simpleMessage(
      "自動グループが単発最速でなく7日間の健全度で選択",
    ),
    "sniffHost": MessageLookupByLibrary.simpleMessage("スニッフィングしたホスト"),
    "sniffer": MessageLookupByLibrary.simpleMessage("スニッファー"),
    "snifferAddressHint": MessageLookupByLibrary.simpleMessage("1行に1アドレス"),
    "snifferDesc": MessageLookupByLibrary.simpleMessage("ドメインスニッフィングの設定変更"),
    "snifferDomainHint": MessageLookupByLibrary.simpleMessage("1行に1ドメイン"),
    "snifferPorts": MessageLookupByLibrary.simpleMessage("ポート"),
    "snifferPortsHint": MessageLookupByLibrary.simpleMessage(
      "例: 80, 8080-8880",
    ),
    "snifferStatus": MessageLookupByLibrary.simpleMessage("ステータス"),
    "snifferStatusDesc": MessageLookupByLibrary.simpleMessage(
      "スニッフィングサービスを有効化",
    ),
    "socksPort": MessageLookupByLibrary.simpleMessage("Socksポート"),
    "sort": MessageLookupByLibrary.simpleMessage("並び替え"),
    "source": MessageLookupByLibrary.simpleMessage("送信元"),
    "sourceIp": MessageLookupByLibrary.simpleMessage("送信元IP"),
    "specialProxy": MessageLookupByLibrary.simpleMessage("特殊プロキシ"),
    "specialRules": MessageLookupByLibrary.simpleMessage("特殊ルール"),
    "speedTest": MessageLookupByLibrary.simpleMessage("速度テスト"),
    "speedTestAgain": MessageLookupByLibrary.simpleMessage("再測定"),
    "speedTestChangeOutbound": MessageLookupByLibrary.simpleMessage(
      "アウトバウンドを変更",
    ),
    "speedTestClearHistoryTip": MessageLookupByLibrary.simpleMessage(
      "すべての測定履歴を削除しますか？",
    ),
    "speedTestConnecting": MessageLookupByLibrary.simpleMessage("接続中"),
    "speedTestConnections": MessageLookupByLibrary.simpleMessage("接続方式"),
    "speedTestConnectionsDesc": m124,
    "speedTestCoreStopped": MessageLookupByLibrary.simpleMessage("未起動・直接接続で測定"),
    "speedTestCredit": MessageLookupByLibrary.simpleMessage(
      "速度テストサーバーは公開されている第三者によって提供されています。Apple、Cloudflare、Speedtest by Ookla に感謝します。",
    ),
    "speedTestDataUsed": MessageLookupByLibrary.simpleMessage("使用データ量"),
    "speedTestDuration": MessageLookupByLibrary.simpleMessage("測定時間"),
    "speedTestErrorBlocked": MessageLookupByLibrary.simpleMessage(
      "速度テストを利用できません",
    ),
    "speedTestErrorBlockedDesc": m125,
    "speedTestErrorNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "アウトバウンドが利用可能か確認してから再試行してください。",
    ),
    "speedTestErrorRejected": MessageLookupByLibrary.simpleMessage(
      "ルールによりブロックされました",
    ),
    "speedTestErrorRejectedDesc": MessageLookupByLibrary.simpleMessage(
      "現在のルールでは測定ドメインが REJECT に割り当てられています。別のアウトバウンドを選んで再試行してください。",
    ),
    "speedTestErrorTimeout": MessageLookupByLibrary.simpleMessage(
      "速度テストがタイムアウトしました",
    ),
    "speedTestErrorUnavailable": MessageLookupByLibrary.simpleMessage(
      "速度テストサービスに接続できません",
    ),
    "speedTestExitNode": MessageLookupByLibrary.simpleMessage("出口ノード"),
    "speedTestFollowRules": MessageLookupByLibrary.simpleMessage("ルールに従う"),
    "speedTestHistory": MessageLookupByLibrary.simpleMessage("測定履歴"),
    "speedTestHistoryEmpty": MessageLookupByLibrary.simpleMessage("測定履歴はありません"),
    "speedTestHistoryRetention": MessageLookupByLibrary.simpleMessage(
      "14 日間保存",
    ),
    "speedTestJitter": MessageLookupByLibrary.simpleMessage("ジッター"),
    "speedTestLoadedLatency": MessageLookupByLibrary.simpleMessage("負荷時遅延"),
    "speedTestManual": MessageLookupByLibrary.simpleMessage("手動指定"),
    "speedTestMobileDataTip": MessageLookupByLibrary.simpleMessage(
      "モバイルデータ通信中です。1 回の測定で数百 MB を消費する場合があります。続行しますか？",
    ),
    "speedTestMultiThread": MessageLookupByLibrary.simpleMessage("マルチ"),
    "speedTestOutbound": MessageLookupByLibrary.simpleMessage("アウトバウンド"),
    "speedTestPacketLoss": MessageLookupByLibrary.simpleMessage("パケットロス"),
    "speedTestProbing": MessageLookupByLibrary.simpleMessage("アウトバウンドを検出中…"),
    "speedTestProtocol": MessageLookupByLibrary.simpleMessage("プロトコル"),
    "speedTestProtocolDesc": MessageLookupByLibrary.simpleMessage(
      "HTTP/3 は QUIC (UDP) を使用し、使えない場合は HTTP/2 に、HTTP/2 も使えない場合は HTTP/1.1 に切り替えます",
    ),
    "speedTestProtocolFallback": m126,
    "speedTestQuality": MessageLookupByLibrary.simpleMessage("ネットワーク品質"),
    "speedTestReady": MessageLookupByLibrary.simpleMessage("準備完了"),
    "speedTestRealtime": MessageLookupByLibrary.simpleMessage("リアルタイム速度"),
    "speedTestResponsiveness": MessageLookupByLibrary.simpleMessage("応答性"),
    "speedTestRoute": MessageLookupByLibrary.simpleMessage("ルーティング"),
    "speedTestServer": MessageLookupByLibrary.simpleMessage("測定サーバー"),
    "speedTestServerAutoDesc": MessageLookupByLibrary.simpleMessage(
      "Speedtest サーバーを自動選択",
    ),
    "speedTestSettings": MessageLookupByLibrary.simpleMessage("測定設定"),
    "speedTestSingleThread": MessageLookupByLibrary.simpleMessage("シングル"),
    "speedTestStart": MessageLookupByLibrary.simpleMessage("測定開始"),
    "speedTestStreams": m127,
    "speedTestSwitchProvider": m128,
    "speedTestUseSystemDns": MessageLookupByLibrary.simpleMessage(
      "システム DNS で解決",
    ),
    "speedTestUseSystemDnsDesc": MessageLookupByLibrary.simpleMessage(
      "有効にすると、選択した速度テストサーバーを常にシステム DNS で解決します。状況によって役立ちます",
    ),
    "spinningCircle": MessageLookupByLibrary.simpleMessage("スピンサークル"),
    "spinningLines": MessageLookupByLibrary.simpleMessage("スピンライン"),
    "squareCircle": MessageLookupByLibrary.simpleMessage("スクエアサークル"),
    "stackMode": MessageLookupByLibrary.simpleMessage("スタックモード"),
    "stageAttention": MessageLookupByLibrary.simpleMessage("要確認"),
    "stageDns": MessageLookupByLibrary.simpleMessage("DNS"),
    "stageExit": MessageLookupByLibrary.simpleMessage("出口 / 宛先"),
    "stageFailed": MessageLookupByLibrary.simpleMessage("ここで失敗"),
    "stageGroup": MessageLookupByLibrary.simpleMessage("ポリシーグループ"),
    "stageNode": MessageLookupByLibrary.simpleMessage("ノード / 真チェーン"),
    "stageOk": MessageLookupByLibrary.simpleMessage("正常"),
    "stageProcess": MessageLookupByLibrary.simpleMessage("プロセス / アプリ"),
    "stageRule": MessageLookupByLibrary.simpleMessage("ルール"),
    "stageUnknown": MessageLookupByLibrary.simpleMessage("証拠なし"),
    "standard": MessageLookupByLibrary.simpleMessage("標準"),
    "start": MessageLookupByLibrary.simpleMessage("開始"),
    "startSwitchOffLabel": MessageLookupByLibrary.simpleMessage("オフ時のテキスト"),
    "startSwitchOnLabel": MessageLookupByLibrary.simpleMessage("オン時のテキスト"),
    "startSwitchOutlined": MessageLookupByLibrary.simpleMessage("アウトライン"),
    "startSwitchPersonalized": MessageLookupByLibrary.simpleMessage(
      "表示のカスタマイズ",
    ),
    "startSwitchStyle": MessageLookupByLibrary.simpleMessage("スタイル"),
    "startSwitchTonal": MessageLookupByLibrary.simpleMessage("淡色"),
    "startTest": MessageLookupByLibrary.simpleMessage("レイテンシテスト"),
    "startVpn": MessageLookupByLibrary.simpleMessage("起動中..."),
    "status": MessageLookupByLibrary.simpleMessage("ステータス"),
    "statusDesc": MessageLookupByLibrary.simpleMessage("オフにするとシステムDNSを使用します"),
    "stop": MessageLookupByLibrary.simpleMessage("停止"),
    "stopVpn": MessageLookupByLibrary.simpleMessage("停止中..."),
    "storageAuditFailed": MessageLookupByLibrary.simpleMessage(
      "計測に失敗しました。再試行してください。",
    ),
    "storageAuditing": MessageLookupByLibrary.simpleMessage("ストレージを計測中…"),
    "storageCatGeo": MessageLookupByLibrary.simpleMessage("Geo データ"),
    "storageCatIconCache": MessageLookupByLibrary.simpleMessage("アイコンキャッシュ"),
    "storageCatLogs": MessageLookupByLibrary.simpleMessage("ログ"),
    "storageCatOther": MessageLookupByLibrary.simpleMessage("その他のデータ"),
    "storageCatProfiles": MessageLookupByLibrary.simpleMessage("プロファイル"),
    "storageCatProviders": MessageLookupByLibrary.simpleMessage("プロバイダーファイル"),
    "storageCatScripts": MessageLookupByLibrary.simpleMessage("スクリプト"),
    "storageCatSnapshots": MessageLookupByLibrary.simpleMessage("復旧スナップショット"),
    "storageCatTemp": MessageLookupByLibrary.simpleMessage("一時ファイル"),
    "storageCleared": m129,
    "storageClearing": MessageLookupByLibrary.simpleMessage("消去中…"),
    "storageEmpty": MessageLookupByLibrary.simpleMessage(
      "計測できるストレージ使用量はまだありません",
    ),
    "storageTotal": MessageLookupByLibrary.simpleMessage("合計"),
    "storageUsage": MessageLookupByLibrary.simpleMessage("ストレージ内訳"),
    "storageUsageDesc": MessageLookupByLibrary.simpleMessage(
      "項目ごとの容量、キャッシュ削除可",
    ),
    "storeFix": MessageLookupByLibrary.simpleMessage("ストア修復"),
    "storeFixDesc": MessageLookupByLibrary.simpleMessage(
      "Google Playストアのダウンロード問題を修復",
    ),
    "strictRoute": MessageLookupByLibrary.simpleMessage("厳格ルーティング"),
    "strictRouteDesc": MessageLookupByLibrary.simpleMessage(
      "TUNの厳格ルーティングモードを使用",
    ),
    "subRule": MessageLookupByLibrary.simpleMessage("サブルーール"),
    "subdomains": MessageLookupByLibrary.simpleMessage("サブドメイン"),
    "submit": MessageLookupByLibrary.simpleMessage("送信"),
    "subscriptionRemaining": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションの残り",
    ),
    "success": MessageLookupByLibrary.simpleMessage("成功"),
    "switchLabel": MessageLookupByLibrary.simpleMessage("スイッチ"),
    "switchToDomesticIp": MessageLookupByLibrary.simpleMessage("国内IPを取得"),
    "sync": MessageLookupByLibrary.simpleMessage("同期"),
    "syncAll": MessageLookupByLibrary.simpleMessage("すべて同期"),
    "syncDelayAnimation": MessageLookupByLibrary.simpleMessage(
      "アニメーションを他のページに同期",
    ),
    "syncFailed": MessageLookupByLibrary.simpleMessage(
      "同期に失敗しました。ネットワークと WebDAV のアドレス、ユーザー名、パスワードを確認してから再試行してください。",
    ),
    "system": MessageLookupByLibrary.simpleMessage("システム"),
    "systemApp": MessageLookupByLibrary.simpleMessage("システムアプリ"),
    "systemDns": MessageLookupByLibrary.simpleMessage("DNS"),
    "systemExplicitAdapt": MessageLookupByLibrary.simpleMessage("適応パス"),
    "systemExplicitAdaptDesc": MessageLookupByLibrary.simpleMessage(
      "トラフィックが止まったら直ちにチェックし、それを運んでいる手動グループだけを切り替えます。異なるチェックアドレスで 2 回の失敗が必要で、その後、詰まった接続は解放されます。自動グループは直結へフォールバックできなくなります。サブスクリプションは編集されません。",
    ),
    "systemExplicitApplyState": MessageLookupByLibrary.simpleMessage(
      "設定の適用が未確認",
    ),
    "systemExplicitApplyUnconfirmed": m130,
    "systemExplicitBlockAds": MessageLookupByLibrary.simpleMessage("広告をブロック"),
    "systemExplicitBlockAdsDesc": MessageLookupByLibrary.simpleMessage(
      "既定ではオフです。Mihomo の GEOSITE category-ads-all カテゴリで広告ドメインを拒否します。プロファイル内の同カテゴリの広告ルールだけを置き換え、無関係なルールは残ります。",
    ),
    "systemExplicitBlockTunUdp": MessageLookupByLibrary.simpleMessage(
      "VPN 内のすべての UDP をブロック",
    ),
    "systemExplicitBlockTunUdpDesc": MessageLookupByLibrary.simpleMessage(
      "既定ではオフです。ルーティングモードにかかわらず、このアプリの TUN に入る IPv4/IPv6 の UDP（UDP DNS を含む）を落とします。通話、動画、QUIC、ゲーム、DNS が失敗することがあります。TCP/TLS、偽装トラフィック、VPN 外のトラフィックは対象外です。VPN が停止しているときは無効です。",
    ),
    "systemExplicitBlockWebRtc": MessageLookupByLibrary.simpleMessage(
      "WebRTC/STUN/TURN をブロック",
    ),
    "systemExplicitBlockWebRtcDesc": MessageLookupByLibrary.simpleMessage(
      "既定ではオフです。stun/turn を含むホスト名と Google STUN をドメインで拒否し、さらに UDP 3478-3480、5349-5355、19302-19305 を拒否します。通話に支障が出ることがあります。偽装トラフィックは対象外のため、WebRTC をすべてブロックできるわけではありません。",
    ),
    "systemExplicitChinaDirect": MessageLookupByLibrary.simpleMessage(
      "中国の IP とドメインを直結",
    ),
    "systemExplicitChinaDirectDesc": MessageLookupByLibrary.simpleMessage(
      "Mihomo の GEOIP/GEOSITE 中国ルールを使います。プロファイル内の同カテゴリの中国 IP/ドメインルールだけを置き換え、無関係なルールは残ります。",
    ),
    "systemExplicitDirectExceptionModeDesc":
        MessageLookupByLibrary.simpleMessage(
          "中国直結、LAN 直結はルールモードでのみ機能します。グローバル/直結ルーティングとは矛盾します。切り替えると保存済みの選択が復元されます。傍受オプションはすべてのモードで機能し、影響を受けません。",
        ),
    "systemExplicitExceptionsInactive": MessageLookupByLibrary.simpleMessage(
      "直結の例外はこのモードでは有効ではありません",
    ),
    "systemExplicitExceptionsInactiveDesc": MessageLookupByLibrary.simpleMessage(
      "中国直結、LAN 直結はルールモードでのみ適用されます。傍受オプション（プライバシー、WebRTC、広告）はすべてのモードで有効なままです。",
    ),
    "systemExplicitInactive": MessageLookupByLibrary.simpleMessage(
      "ルーティングオプションは有効ではありません",
    ),
    "systemExplicitInactiveDesc": MessageLookupByLibrary.simpleMessage(
      "現在のモードはこれらのルールを迂回します。保存済みの選択はルールモードで再開されます。通知のプライバシーは有効なままです。",
    ),
    "systemExplicitInterceptionActive": MessageLookupByLibrary.simpleMessage(
      "傍受はこのモードで有効です",
    ),
    "systemExplicitInterceptionActiveDesc":
        MessageLookupByLibrary.simpleMessage(
          "プライバシー、WebRTC、広告ブロックはグローバル/直結モードでも機能し続けます。",
        ),
    "systemExplicitIntro": MessageLookupByLibrary.simpleMessage(
      "スクリプトとプロファイルの後に適用され、プロファイル自体は編集しません。ルーティングオプションはグローバルまたは直結モードで一時停止し、保存済みの選択はルールモードで再開されます。",
    ),
    "systemExplicitLanDirect": MessageLookupByLibrary.simpleMessage(
      "LAN の IP とドメインを直結",
    ),
    "systemExplicitLanDirectDesc": MessageLookupByLibrary.simpleMessage(
      "プライベート、ループバック、リンクローカルの各範囲に加え、.local、.lan、home.arpa に一致します。直結トラフィックはプロキシを迂回します。",
    ),
    "systemExplicitLastSwitch": MessageLookupByLibrary.simpleMessage("最後の切り替え"),
    "systemExplicitLimits": MessageLookupByLibrary.simpleMessage(
      "DNS と VPN 切断時の制限",
    ),
    "systemExplicitLimitsDesc": MessageLookupByLibrary.simpleMessage(
      "DNS は、このアプリの TUN を通りコアの DNS ハイジャックで処理されるトラフィックだけが対象です。システムの VPN 除外/迂回や、アプリが暗号化した DoH/DoT は一律にはカバーされません。VPN 切断時のロックダウンは、Android のシステム VPN 設定で有効にする必要があります（提供されていれば「常時接続」と「VPN なしの接続をブロック」）。このアプリがシステムのロックを強制することはできません。",
    ),
    "systemExplicitNoneYet": MessageLookupByLibrary.simpleMessage("まだありません"),
    "systemExplicitPrivacy": MessageLookupByLibrary.simpleMessage("プライバシー"),
    "systemExplicitPrivacyDesc": MessageLookupByLibrary.simpleMessage(
      "通知でプロファイル名を隠し、ローカル探索をブロックします。",
    ),
    "systemExplicitRecommend": MessageLookupByLibrary.simpleMessage(
      "おすすめの組み合わせ",
    ),
    "systemExplicitRecommendAlreadyOn": MessageLookupByLibrary.simpleMessage(
      "おすすめの組み合わせはすでにすべて有効です",
    ),
    "systemExplicitRecommendDesc": MessageLookupByLibrary.simpleMessage(
      "ワンタップでおすすめの組み合わせをオンにします：プライバシー保護、一般的な WebRTC リークのブロック、広告ブロックです。他のオプションは現在の状態を保ちます。システム DNS の自動設定は「設定 → ネットワーク」にあり、デスクトップでのみ有効です。",
    ),
    "systemExplicitRecommendEnabled": MessageLookupByLibrary.simpleMessage(
      "おすすめの組み合わせを有効化しました",
    ),
    "systemExplicitRuleModeDesc": MessageLookupByLibrary.simpleMessage(
      "このオプションにはルールモードが必要です。切り替えると、保存済みの明示ルーティングの選択が復元されます。",
    ),
    "systemExplicitRuleModeNotApplied": MessageLookupByLibrary.simpleMessage(
      "ルールモードが適用されませんでした。オプションは有効になっていません。",
    ),
    "systemExplicitRuleModeTitle": MessageLookupByLibrary.simpleMessage(
      "ルールモードに切り替えますか？",
    ),
    "systemExplicitSubtitle": MessageLookupByLibrary.simpleMessage(
      "適応パス、プライバシー、中国直結",
    ),
    "systemExplicitSwitch": MessageLookupByLibrary.simpleMessage("切り替え"),
    "systemExplicitTitle": MessageLookupByLibrary.simpleMessage("中国向け適応"),
    "systemExplicitTurnOnRecommended": MessageLookupByLibrary.simpleMessage(
      "おすすめをオンにする",
    ),
    "systemFont": MessageLookupByLibrary.simpleMessage("システムフォント"),
    "systemProxy": MessageLookupByLibrary.simpleMessage("システムプロキシ"),
    "systemProxyDesc": MessageLookupByLibrary.simpleMessage("TUN と併用が既定"),
    "systemProxyRecovered": MessageLookupByLibrary.simpleMessage(
      "異常終了で残ったシステムプロキシを解除しました",
    ),
    "tailscale": MessageLookupByLibrary.simpleMessage("Tailscale"),
    "tailscaleAcceptRoutes": MessageLookupByLibrary.simpleMessage(
      "サブネットルートを受け入れる",
    ),
    "tailscaleAcceptRoutesConflictNote": MessageLookupByLibrary.simpleMessage(
      "「サブネットルートを受け入れる」がオンで「プライベートネットワークをバイパス」もオンです：プライベートサブネットルートが迂回され、到達できない場合があります。",
    ),
    "tailscaleAcceptRoutesDesc": MessageLookupByLibrary.simpleMessage(
      "デバイスの向こうのネットワークに到達します。既定ではオフです。",
    ),
    "tailscaleAdvanced": MessageLookupByLibrary.simpleMessage("詳細"),
    "tailscaleApplyFailed": m131,
    "tailscaleAuthKey": MessageLookupByLibrary.simpleMessage("認証キー"),
    "tailscaleAuthKeyDesc": MessageLookupByLibrary.simpleMessage(
      "代替のログイン方法。めったに必要ありません。",
    ),
    "tailscaleAuthKeyEmpty": MessageLookupByLibrary.simpleMessage(
      "先に認証キーを貼り付けてからスイッチをオンにしてください。作成場所はガイド（ⓘ）にあります。",
    ),
    "tailscaleAuthKeyFormatWarn": MessageLookupByLibrary.simpleMessage(
      "Tailscale の認証キー（tskey-auth-...）らしくありません。そのまま保存しました。接続できない場合はキーを確認してください。",
    ),
    "tailscaleAuthKeyHint": MessageLookupByLibrary.simpleMessage(
      "認証キーを貼り付け（tskey-auth-...）",
    ),
    "tailscaleAuthKeyRetired": MessageLookupByLibrary.simpleMessage(
      "保存された Auth Key は退役済みで、再送されません。ブラウザでログインするか、キーを再保存してください。",
    ),
    "tailscaleCanExitNode": MessageLookupByLibrary.simpleMessage("出口ノードになれます"),
    "tailscaleChangeReconnect": MessageLookupByLibrary.simpleMessage(
      "この設定を変更すると Tailscale が再接続します。",
    ),
    "tailscaleChangeReconnectTitle": MessageLookupByLibrary.simpleMessage(
      "再接続しますか？",
    ),
    "tailscaleChangeRelogin": MessageLookupByLibrary.simpleMessage(
      "この設定を変更すると Tailscale が再接続し、再ログインが必要です。",
    ),
    "tailscaleConnectingHint": MessageLookupByLibrary.simpleMessage(
      "tailnet に接続中...",
    ),
    "tailscaleControlCustom": MessageLookupByLibrary.simpleMessage(
      "カスタム（下で URL を設定）",
    ),
    "tailscaleControlOfficial": MessageLookupByLibrary.simpleMessage(
      "公式（Tailscale）",
    ),
    "tailscaleControlOfflineHint": MessageLookupByLibrary.simpleMessage(
      "コントロールプレーンにまだ到達していないため、このデバイスは実際には接続されておらず、出口ノードも有効ではありません。インターネット通信は当面プロキシ経由です。回復しない場合は再度サインインしてください。",
    ),
    "tailscaleControlServer": MessageLookupByLibrary.simpleMessage("制御サーバー"),
    "tailscaleControlUrl": MessageLookupByLibrary.simpleMessage("制御サーバー URL"),
    "tailscaleControlUrlDesc": MessageLookupByLibrary.simpleMessage(
      "ログインサーバー。既定は公式です。",
    ),
    "tailscaleCurrentExitNode": MessageLookupByLibrary.simpleMessage(
      "現在の出口ノード",
    ),
    "tailscaleDesc": MessageLookupByLibrary.simpleMessage("あなたの tailnet に参加"),
    "tailscaleDisableConfirm": MessageLookupByLibrary.simpleMessage(
      "このデバイスは tailnet から切断されます。設定とログインは次回のために保持されます。",
    ),
    "tailscaleDisableConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Tailscale をオフにしますか？",
    ),
    "tailscaleEnable": MessageLookupByLibrary.simpleMessage("Tailscale に接続"),
    "tailscaleEnableDesc": MessageLookupByLibrary.simpleMessage(
      "あなたのデバイスネットワークに参加します。既定ではオフです。",
    ),
    "tailscaleEphemeral": MessageLookupByLibrary.simpleMessage("一時デバイス"),
    "tailscaleEphemeralDesc": MessageLookupByLibrary.simpleMessage(
      "既定ではオフ、デバイスは保持されます。そのままにしてください。",
    ),
    "tailscaleExitActiveDesc": m132,
    "tailscaleExitDialFailingDesc": MessageLookupByLibrary.simpleMessage(
      "出口は有効になっていません：出口経由の接続が連続して失敗しています。前段プロキシとネットワークを確認するか、「なし」を選んでプロキシ振り分けに戻してください。",
    ),
    "tailscaleExitGrantGuideAction": MessageLookupByLibrary.simpleMessage(
      "許可をコピー（デバイス名入力済み）",
    ),
    "tailscaleExitNode": MessageLookupByLibrary.simpleMessage("出口ノード"),
    "tailscaleExitNodeAllowLan": MessageLookupByLibrary.simpleMessage(
      "出口ノード：LAN アクセスを許可",
    ),
    "tailscaleExitNodeAllowLanDesc": MessageLookupByLibrary.simpleMessage(
      "ローカルネットワークに到達できます。既定ではオンです。",
    ),
    "tailscaleExitNodeClear": MessageLookupByLibrary.simpleMessage(
      "保存された出口ノードを消去",
    ),
    "tailscaleExitNodeDesc": MessageLookupByLibrary.simpleMessage(
      "任意。インターネット通信をプロキシの代わりにあなたの tailnet デバイスのいずれかから出します",
    ),
    "tailscaleExitNodeManual": MessageLookupByLibrary.simpleMessage("手動で入力"),
    "tailscaleExitNodeManualHint": MessageLookupByLibrary.simpleMessage(
      "デバイス名または tailnet IP",
    ),
    "tailscaleExitNodeMismatch": MessageLookupByLibrary.simpleMessage(
      "保存された出口ノードは現在使用中のものではありません。",
    ),
    "tailscaleExitNodeNoDevice": MessageLookupByLibrary.simpleMessage(
      "利用できるデバイスがありません",
    ),
    "tailscaleExitNodeNone": MessageLookupByLibrary.simpleMessage(
      "なし（tailnet アクセスのみ）",
    ),
    "tailscaleExitNodeNoneReason": MessageLookupByLibrary.simpleMessage(
      "オンラインのデバイスで出口ノードとして承認済みのものがまだありません。Tailscale 管理コンソール（Machines、Edit route settings、Use as exit node）で承認してから、もう一度確認してください。",
    ),
    "tailscaleExitNodeNotConnected": MessageLookupByLibrary.simpleMessage(
      "出口ノードのデバイスを見るには先に接続してください",
    ),
    "tailscaleExitNodeSwitching": MessageLookupByLibrary.simpleMessage(
      "切り替え中...",
    ),
    "tailscaleExitNotGrantedDesc": MessageLookupByLibrary.simpleMessage(
      "出口は有効になっていません：tailnet ポリシーがこのデバイスに出口経由のインターネット（autogroup:internet）を許可していないため、出口ルートが届きません。Tailscale 管理コンソールで出口デバイスの Use as exit node が有効か確認し、Access controls に宛先 autogroup:internet の grant を追加してください。許可されれば自動で有効になります。それまではプロキシ振り分けです。",
    ),
    "tailscaleExitPausedDesc": MessageLookupByLibrary.simpleMessage(
      "出口ノードが選択されていますが Tailscale は未接続です：インターネット通信は当面プロキシルーティングを使い、接続後に出口ノード経由になります。",
    ),
    "tailscaleExitRelayUnreachableDesc": MessageLookupByLibrary.simpleMessage(
      "中継に接続できないため、出口は有効になっていません：前段プロキシとネットワークを確認してください（別の前段ノードやネットワークを試す）。中継が回復すれば自動的に出口経由になります。",
    ),
    "tailscaleExitUnverifiedDesc": m133,
    "tailscaleFrontProxy": MessageLookupByLibrary.simpleMessage("前置プロキシ"),
    "tailscaleFrontProxyAuto": MessageLookupByLibrary.simpleMessage(
      "自動（デフォルトのプロキシグループ）",
    ),
    "tailscaleFrontProxyDesc": MessageLookupByLibrary.simpleMessage(
      "サーバーへの到達方法。既定のままにしてください。",
    ),
    "tailscaleFrontProxyDirect": MessageLookupByLibrary.simpleMessage(
      "直接（前置プロキシなし）",
    ),
    "tailscaleFrontProxyDirectFirst": MessageLookupByLibrary.simpleMessage(
      "直接優先、プロキシフォールバック（既定）",
    ),
    "tailscaleGroupLogin": MessageLookupByLibrary.simpleMessage("ログイン"),
    "tailscaleGroupRouting": MessageLookupByLibrary.simpleMessage("ルーティング"),
    "tailscaleGroupSelf": MessageLookupByLibrary.simpleMessage("このデバイス"),
    "tailscaleGuideAcceptRoutesBody": MessageLookupByLibrary.simpleMessage(
      "内容：別のデバイスが共有するローカルネットワーク全体（自宅のコンピューター経由の自宅 LAN など）にこのデバイスが到達できるかどうかです。\n既定：オフ。別のデバイスでサブネット共有を設定した場合だけオンにしてください。\n操作：1. 共有するデバイスでサブネットルートをアドバタイズします。2. 管理コンソールの Machines でルートを承認します。3. ここでこのスイッチをオンにします。\n変更の影響：共有サブネット内のアドレスにこのデバイスから到達できるようになります。接続中の変更は Tailscale を再接続します。\nよくある問題：共有ネットワークがまだ応答しない場合は、ルートが承認済みか、共有デバイスがオンラインかを確認してください。「プライベートネットワークをバイパス」もオンだとプライベートサブネットルートが迂回され到達できない場合があります。ページがこの組み合わせを警告します。",
    ),
    "tailscaleGuideAcceptRoutesTitle": MessageLookupByLibrary.simpleMessage(
      "サブネットルートを受け入れる",
    ),
    "tailscaleGuideControlServerBody": MessageLookupByLibrary.simpleMessage(
      "内容：デバイスネットワークを調整するサーバーが、Tailscale 公式か自前のサーバー（Headscale など）かです。\n既定：公式（Tailscale）。ほぼ全員そのままにします。\n操作：行をタップして「公式」を選ぶか、「カスタム」を選んでサーバーの https アドレスをサーバー提供どおり正確に入力します。\n変更の影響：サーバーを切り替えると再接続し、そのサーバーでの再ログインが必要です。他のサーバーのデバイスは見えなくなります。\nよくある問題：アドレスが間違っているとステータスはログイン前に止まります。「公式」に戻してください。自分で運用するか信頼できるカスタムサーバーだけを使ってください。デバイスネットワーク全体を調整します。",
    ),
    "tailscaleGuideControlServerTitle": MessageLookupByLibrary.simpleMessage(
      "制御サーバー",
    ),
    "tailscaleGuideCreateKeyBody": MessageLookupByLibrary.simpleMessage(
      "内容：ブラウザの代わりにキーでログインする代替方法です。ほとんどの人は必要ありません。\n既定：空欄。ブラウザログインが通常の方法です。\n操作：1. login.tailscale.com にログインします。2. Settings、Keys、Generate auth key の順に開きます。3. Reusable をオン、Ephemeral をオフにして生成し、キーをコピーします（一度だけ表示）。4. ここに戻り「認証キー」をタップして貼り付け、確定します。\n変更の影響：キーを保存すると Tailscale が再接続し、そのキーでログインします。一度ログインするとキーは役目を終え、二度と送信されません。再度使いたい場合だけ貼り直してください。\nよくある問題：期限切れ・失効・使用済みのキーではステータスが「ログインが必要」のままになります。ブラウザでログインするか、新しいキーを生成してください。キーはこのデバイス内でのみ暗号化して保存されます。",
    ),
    "tailscaleGuideCreateKeyTitle": MessageLookupByLibrary.simpleMessage(
      "代替：キーでログイン（めったに不要）",
    ),
    "tailscaleGuideEphemeralBody": MessageLookupByLibrary.simpleMessage(
      "内容：このデバイスがデバイス一覧で一時的なものかどうかです。\n既定：オフ。デバイスは保持されます。自分の電話やコンピューターにはこちらが適しています。オフのままにしてください。\n操作：後片付けしたくない使い捨てデバイスの場合だけオンにし、スイッチをタップして再接続を確認します。\n変更の影響：オンにすると、デバイスはオフライン時に一覧から消え、再接続のたびに全く新しいデバイスとなり、再度承認が必要になる場合があります。オン／オフの切り替えは再接続し、再ログインが必要です。\nよくある問題：このデバイスが何度も新規として現れて承認を求める場合、このスイッチがオンの可能性が高いです。オフにして一度再ログインしてください。",
    ),
    "tailscaleGuideEphemeralTitle": MessageLookupByLibrary.simpleMessage(
      "一時デバイス",
    ),
    "tailscaleGuideExitNodeAllowLanBody": MessageLookupByLibrary.simpleMessage(
      "内容：出口ノードがインターネット通信を運んでいる間、このデバイスがローカルネットワーク（ルーター画面、プリンター、NAS）に直接到達できるかどうかです。\n既定：オン。オンのままにしてください。\n操作：ステータス詳細ページで出口ノードが選択されている場合にのみ意味があります。ローカルアドレスまで出口ノード経由にしたい場合だけオフにしてください。\n変更の影響：オフにすると、出口ノード有効中はローカルデバイスに到達できなくなる場合があります。接続中の変更は Tailscale を再接続します。\nよくある問題：出口ノード選択後にルーター画面が開かなくなったら、これをオンに戻してください。出口ノード未選択時は影響しません。",
    ),
    "tailscaleGuideExitNodeAllowLanTitle": MessageLookupByLibrary.simpleMessage(
      "出口ノード：LAN アクセスを許可",
    ),
    "tailscaleGuideExitNodeBody": MessageLookupByLibrary.simpleMessage(
      "インターネット通信を自分のデバイスのいずれかから出すには：1. そのデバイスで「Run as exit node」を有効にします。2. 管理コンソールの Machines で、そのデバイスの Use as exit node を承認します。3. ここで「出口ノード」からそれを選びます。「なし」を選ぶとプロキシルーティングに戻ります。\n未認可と言われた場合（アクセスポリシーをカスタマイズした場合のみ）：Access controls に、このデバイスだけを認可する次の一行をそのまま追加してください：{\"src\": [\"this-device-name\"], \"dst\": [\"autogroup:internet\"], \"ip\": [\"*\"]} — 名前をこのページに表示されるデバイス名に置き換えて保存します。他は変わりません。\nデータの流れ：出口ノードを選ぶと、アプリは出口経由で公共 anycast リゾルバアドレス（1.1.1.1、8.8.8.8 など）へペイロードなしの TCP 接続を定期的に行い、出口が実際に通るか確認します。相手に見えるのは出口デバイスのアドレスだけで、通信内容やドメイン名は含まれません。出口を選ばなければ探査しません。",
    ),
    "tailscaleGuideExitNodeTitle": MessageLookupByLibrary.simpleMessage(
      "任意：出口ノード",
    ),
    "tailscaleGuideFrontProxyBody": MessageLookupByLibrary.simpleMessage(
      "内容：Tailscale 自身のサーバーへの接続（ログインとリレー）が通る道です。通常の通信の行き先は変わりません。\n既定：直接優先、プロキシフォールバック。まず直接接続を試み、約 1 秒で直接つながらなければデフォルトのプロキシグループが自動で引き継ぎます。先につながった方が使われるため、ログインはどちらでも動作します。\n操作：既定のままにしてください。理由が分かる場合だけ変更します：「自動（デフォルトのプロキシグループ）」は常にデフォルトのプロキシグループに乗り、「直接」はプロキシを一切使わず、グループやノードを選ぶと常にそれに乗ります。行をタップして選びます。接続中の変更は Tailscale を再接続します。\n変更の影響：ステータス詳細ページには設定だけでなく実際に使われている道（直接、またはプロキシ名）が表示されます。直接優先はログインが速くなる場合があり、直接が使えるときは Tailscale 自身の接続をプロキシから外します。\nよくある問題：変更後に「ログインが必要」や「接続中」で止まる場合、選んだ道ではサーバーに到達できません。「直接優先」に戻してください。直接が失敗するのはサーバーに直接到達できない場所だけであり、フォールバックはまさにそのためのものです。",
    ),
    "tailscaleGuideFrontProxyTitle": MessageLookupByLibrary.simpleMessage(
      "前置プロキシ：Tailscale 自身の接続方法",
    ),
    "tailscaleGuideHostnameBody": MessageLookupByLibrary.simpleMessage(
      "内容：デバイス一覧に表示される名前であり、他のデバイスがこのデバイスに到達するために使う名前です。\n既定：プラットフォームに基づく自動（angelamihomo-android など）。分かりやすい名前にしたい場合以外はそのままにしてください。\n操作：行をタップし、英字・数字・ハイフン（先頭と末尾はハイフン不可）で名前を入力して確定します。消去すると自動に戻ります。\n変更の影響：名前変更は Tailscale を再接続し再ログインが必要で、管理コンソールに新規エントリとして現れる場合があります。古いエントリはそこで削除できます。\nよくある問題：他のデバイスが使用中の名前にはサーバーがサフィックスを付けます。その後名前で到達できない場合は、ステータス詳細ページで新しい名前を確認してください。",
    ),
    "tailscaleGuideHostnameTitle": MessageLookupByLibrary.simpleMessage(
      "デバイス名",
    ),
    "tailscaleGuideLogoutBody": MessageLookupByLibrary.simpleMessage(
      "内容：このデバイスをデバイスネットワークからログアウトします。この行は接続中のみ表示されます。\n既定：設定するものはありません。再起動してもログインは保持されます。\n操作：「ログアウト」をタップして確認します。戻るにはスイッチをオンにしてブラウザで再ログインしてください。\n変更の影響：このデバイスは切断され、他のデバイスから到達できなくなります。ここの設定は保持されます。保存済みの認証キーはログアウト時に役目を終えるため、デバイスをこっそり再ログインさせることはありません。\nよくある問題：一時的な切断にログアウトは不要です。メインスイッチがそれを行い、ログインも保持します。アカウント切り替えやデバイスを他人に渡すときに「ログアウト」を使ってください。",
    ),
    "tailscaleGuideLogoutTitle": MessageLookupByLibrary.simpleMessage("ログアウト"),
    "tailscaleGuideMagicDnsBody": MessageLookupByLibrary.simpleMessage(
      "接続後はアドレスの代わりにデバイス名（my-pc.xxx.ts.net など）を使えます。名前が解決しない場合は、管理コンソールで MagicDNS がオンか、デバイスがオンラインかを確認してください。",
    ),
    "tailscaleGuideMagicDnsTitle": MessageLookupByLibrary.simpleMessage(
      "名前でデバイスに到達",
    ),
    "tailscaleGuideOverviewSubtitle": MessageLookupByLibrary.simpleMessage(
      "3ステップで接続 · 他は今まで通りプロキシ · 初期設定のままでOK",
    ),
    "tailscaleGuideOverviewTitle": MessageLookupByLibrary.simpleMessage(
      "自分のデバイスに接続、追加アプリ不要",
    ),
    "tailscaleGuidePasteBody": MessageLookupByLibrary.simpleMessage(
      "1. Tailscale スイッチをオンにします。2.「ブラウザで開いてログイン」をタップし、Tailscale アカウントでログインして確認します。3. 戻って「接続済み」を待ちます。デバイス名とルーティングは自動で、ルールを書く必要はありません。自分のデバイスは Tailscale 経由、それ以外はこれまでどおりプロキシを使います。",
    ),
    "tailscaleGuidePasteTitle": MessageLookupByLibrary.simpleMessage(
      "3 ステップで接続（推奨）",
    ),
    "tailscaleGuideSelfHostBody": MessageLookupByLibrary.simpleMessage(
      "内容：接続が常にリレー経由で遅延が高い場合は自前の DERP リレーを、公式アカウントを使いたくない場合は自前の Headscale 制御サーバーを運用できます。\n既定：どちらも不要です。公式リレーと公式サーバーがそのまま使えます。\n操作：DERP は公式 derper ドキュメントに従いドメインと証明書のあるサーバーにデプロイし、管理コンソールの DERP map に追加します。Headscale はそのドキュメントに従いデプロイし、ここで「制御サーバー」のカスタムを選んで https アドレスを入力し、ブラウザまたは auth key でログインします。\n変更の影響：自前 DERP はリレー経路だけを変え、デバイスの同一性は変わりません。制御サーバーの切り替えは別のデバイスネットワークへの移行です。そこで再ログインが必要で、元のネットワークのデバイスは見えません。\nよくある問題：自分で運用するか信頼できるサーバーだけを使ってください。デバイスネットワーク全体を調整します。バックアップにはこのデバイスのキーやログイン状態は含まれず、ログアウトで消去されます。デバイス変更や再インストール後は再ログインが必要です。デバイス名が同じならアドレスは通常変わりません。",
    ),
    "tailscaleGuideSelfHostTitle": MessageLookupByLibrary.simpleMessage(
      "自前 DERP / Headscale",
    ),
    "tailscaleGuideStatusBody": MessageLookupByLibrary.simpleMessage(
      "内容：このデバイスが今本当にデバイスネットワーク上にいるかどうかです。\n既定：設定するものはありません。数秒ごとに自動更新されます。\n操作：ステータス行をタップして詳細ページ（アカウント、通信量、このデバイス、出口ノード、全ピア）を開きます。ブラウザでログインしたら戻ってこの行を見てください。自動で「接続済み」に切り替わります。\n変更の影響：「接続済み」はコントロールプレーンに実際に到達し、デバイスが同期したことを意味します。「接続中」はまだ立ち上がり中です。「ログインが必要」はログインがないか拒否されたことを意味します。「承認待ち」は管理者が管理コンソールの Machines でこのデバイスを承認する必要があることを意味します。\nよくある問題：「接続中」のままの場合は、まずプロキシ自体が接続済みか確認してこのページを開き直してください。ここでは接続済みでも管理コンソールでオフラインと表示される場合は、コンソールを信じて詳細ページから再ログインしてください。",
    ),
    "tailscaleGuideStatusTitle": MessageLookupByLibrary.simpleMessage(
      "ステータス：その意味",
    ),
    "tailscaleGuideTitle": MessageLookupByLibrary.simpleMessage(
      "Tailscale ガイド",
    ),
    "tailscaleGuideTroubleBody": MessageLookupByLibrary.simpleMessage(
      "ログインしても何も起きない：新しいログインリンクを取得して開き直してください。\n承認待ち：Machines でこのデバイスを承認してください。\nタイムアウト：まずプロキシ自体を接続してから「今すぐ確認」をタップしてください。\nデバイスが応答しない：オンラインであることを確認してください。\nスイッチをオフにすると切断されます。次回はログイン不要です。",
    ),
    "tailscaleGuideTroubleTitle": MessageLookupByLibrary.simpleMessage(
      "接続できないとき",
    ),
    "tailscaleGuideUsesBody": MessageLookupByLibrary.simpleMessage(
      "まず2つを区別してください。自分のコンピューターへのアクセスに出口ノードは不要で、接続後はデバイス名かアドレスで直接アクセスできます。出口ノードの選択は、すべてのインターネット通信をそのデバイス経由で出すことです。デバイス名とアドレスはステータス詳細でそのデバイスをタップすると見えます。名前で開けないときはアドレスを試してください。\n1. コンピューターのローカルAIモデルを使う：コンピューターでOllama、LM Studioなどを起動し、設定で他のデバイスからのアクセスを許可します（127.0.0.1だけを待ち受けているとスマホから届きません）。ファイアウォールの確認は許可してください。スマホでは http://コンピューター名:11434（Ollama）、OpenAI互換APIなら http://コンピューター名:11434/v1 を入力します。LM Studioは通常ポート1234で、画面表示に従ってください。モデルはコンピューターで動き、スマホは質問と回答のやり取りだけなので、クラウドにデータは送られません。\n2. ファイル：コンピューターでフォルダーを共有し（Windows：フォルダーを右クリック→プロパティ→共有、Mac：システム設定→一般→共有→ファイル共有）、スマホのファイルマネージャーでSMB/ネットワークストレージを選び、smb://コンピューター名/共有名 とコンピューターのアカウント・パスワードを入力します。NASもデバイス名で同じように使えます。\n3. リモートデスクトップ：Windows Proの設定でリモートデスクトップを有効にし、スマホのリモートデスクトップアプリにコンピューター名を入れてコンピューターのアカウントでサインインします。Macは画面共有をオンにしてVNCアプリで接続します。コンピューターはスリープさせないでください。\n4. 家庭内LANのデバイス：コンピューターの先にあるルーター、プリンター、カメラ、NASは、コンピューターにサブネットルートを共有させ、ここで「サブネットルートを受け入れる」をオンにして（手順はその章）、いつものLANアドレスでアクセスします。\n5. 出口ノードは近いデバイスを優先：近くて安定してオンラインで、できれば有線のデバイス（そばのコンピューターなど）を選んでください。最終的な出口IPが遠方のサーバーと同じでも、最初の区間が短い分、速くて滑らかです。遠方のサーバーは予備に。普段の閲覧を最速にするなら「なし」でプロキシ振り分けに戻します。\n6. その他：開発中のWebサイトは http://コンピューター名:ポート でプレビュー、SSH、家庭のゲームサーバー、NASへの写真バックアップも、アドレスをデバイス名に替えるだけです。\n安全：自分のデバイスだけを接続し、共有とリモートデスクトップには強いパスワードを使い、不要な共有はオフにしてください。これらのサービスをルーターで公衆インターネットへポート転送しないでください。Tailscale経由で十分です。\n開けないときは順に確認：両デバイスがオンライン→サービスが起動し他デバイスを許可→ファイアウォールが許可→ポートが正しい→名前の代わりにアドレスを試す。",
    ),
    "tailscaleGuideUsesTitle": MessageLookupByLibrary.simpleMessage(
      "よくある使い方：ローカルAI、ファイル、リモートデスクトップ、家庭内LAN",
    ),
    "tailscaleGuideWhatBody": MessageLookupByLibrary.simpleMessage(
      "内容：Tailscale アプリをインストールしなくても、このデバイスがあなたのデバイスネットワークに参加し、自宅のコンピューターや他のデバイスに到達できるようになります。\n既定：オフ。オフの間は何も送信されません。\n操作：1.「Tailscale に接続」スイッチをオンにします。2. ステータス行をタップし、ブラウザのログインリンクを開いてログインします。3. 戻ってステータスが「接続済み」になるまで待ちます。\n変更の影響：オフにするとこのデバイスは切断されます。設定とログインは保持されるので、次回は再ログインなしで再接続します。接続中に設定を変えると、Tailscale が再接続するため先に確認が入ります。\nよくある問題：このデバイスですでに Tailscale アプリが動いている場合は、どちらか一方だけを使ってください。認証情報はこのデバイス内でのみ暗号化して保持され、バックアップには入らず、ログではマスクされます。",
    ),
    "tailscaleGuideWhatTitle": MessageLookupByLibrary.simpleMessage(
      "これで何ができるか",
    ),
    "tailscaleHealthWarning": MessageLookupByLibrary.simpleMessage("ヘルス警告"),
    "tailscaleHostname": MessageLookupByLibrary.simpleMessage("デバイス名"),
    "tailscaleHostnameAuto": MessageLookupByLibrary.simpleMessage("自動"),
    "tailscaleHostnameDesc": m134,
    "tailscaleIdleHint": MessageLookupByLibrary.simpleMessage(
      "Tailscale はオンですが、プロキシはまだ実行されていません。プロキシを起動するとこのページが接続します。",
    ),
    "tailscaleInvalidControlUrl": MessageLookupByLibrary.simpleMessage(
      "完全な http(s) URL を入力するか、Tailscale 用に空欄のままにしてください。",
    ),
    "tailscaleInvalidHostname": MessageLookupByLibrary.simpleMessage(
      "デバイス名には英字、数字、ハイフンが使えます。ハイフンで始まったり終わったりはできません。",
    ),
    "tailscaleKeyExpiryExpired": MessageLookupByLibrary.simpleMessage(
      "このデバイスのキーは期限切れです。再ログインするか、管理コンソールでキー期限を無効にしてください。",
    ),
    "tailscaleKeyExpirySoon": m135,
    "tailscaleLastDialFailure": m136,
    "tailscaleLogin": MessageLookupByLibrary.simpleMessage("ログイン"),
    "tailscaleLoginFailed": MessageLookupByLibrary.simpleMessage(
      "ログインリンクを取得できませんでした。ネットワークを確認して再試行するか、リンクをブラウザにコピーしてください。",
    ),
    "tailscaleLoginFrontPath": m137,
    "tailscaleLoginHint": MessageLookupByLibrary.simpleMessage(
      "ブラウザでログインを完了すると、このページは自動で接続します。認証キーは不要です。",
    ),
    "tailscaleLoginKeyHint": MessageLookupByLibrary.simpleMessage(
      "保存済み Auth Key でサインインしています。ログインが必要な状態が続く場合、キーが期限切れか失効している可能性があります。ブラウザでサインインするか、新しいキーを貼り付けてください。",
    ),
    "tailscaleLoginLink": MessageLookupByLibrary.simpleMessage("ブラウザログインリンク"),
    "tailscaleLoginLinkCopied": MessageLookupByLibrary.simpleMessage(
      "ログインリンクをコピーしました",
    ),
    "tailscaleLoginLinkCopy": MessageLookupByLibrary.simpleMessage(
      "ログインリンクをコピー",
    ),
    "tailscaleLoginLinkDesc": MessageLookupByLibrary.simpleMessage(
      "更新をタップしてログインリンクを取得し、開いてログインしてください",
    ),
    "tailscaleLoginLinkExpiredHint": MessageLookupByLibrary.simpleMessage(
      "リンクの期限が切れている場合は「新しいリンクを取得」をタップして別のリンクを取得してください。",
    ),
    "tailscaleLoginLinkGet": MessageLookupByLibrary.simpleMessage(
      "ログインリンクを取得／再取得",
    ),
    "tailscaleLoginLinkNotReady": MessageLookupByLibrary.simpleMessage(
      "ログインリンクはまだありません。先に「ログイン」をタップしてリンクを待ってからコピーしてください。",
    ),
    "tailscaleLoginLinkOpen": MessageLookupByLibrary.simpleMessage(
      "ブラウザで開いてログイン",
    ),
    "tailscaleLoginLinkReady": MessageLookupByLibrary.simpleMessage(
      "ログインリンクの準備ができました。コピーするか、「ログイン」をタップして開いてください。",
    ),
    "tailscaleLoginNewLink": MessageLookupByLibrary.simpleMessage("新しいリンクを取得"),
    "tailscaleLogout": MessageLookupByLibrary.simpleMessage("ログアウト"),
    "tailscaleLogoutConfirm": MessageLookupByLibrary.simpleMessage(
      "このデバイスは tailnet を離れ、再接続には再ログインが必要です。",
    ),
    "tailscaleLogoutFailed": m138,
    "tailscaleLogoutKeyWarn": MessageLookupByLibrary.simpleMessage(
      "一時デバイスでない状態で認証キーを使ってログインしています：ログアウトするとそのキーは使えなくなります。",
    ),
    "tailscaleMagicDnsSuffix": m139,
    "tailscaleOffHint": MessageLookupByLibrary.simpleMessage(
      "Tailscale はオフです。設定でオンにすると tailnet に参加できます。",
    ),
    "tailscaleOfflineCount": m140,
    "tailscaleOnlineCount": m141,
    "tailscalePeerAddresses": MessageLookupByLibrary.simpleMessage("アドレス"),
    "tailscalePeerDnsName": MessageLookupByLibrary.simpleMessage("ドメイン"),
    "tailscalePeerKeyExpiry": MessageLookupByLibrary.simpleMessage("キー期限"),
    "tailscalePeerLastSeen": MessageLookupByLibrary.simpleMessage("最終確認"),
    "tailscalePeerNotExit": MessageLookupByLibrary.simpleMessage(
      "出口ノードではありません",
    ),
    "tailscalePeerOffline": MessageLookupByLibrary.simpleMessage("オフライン"),
    "tailscalePeerOnline": MessageLookupByLibrary.simpleMessage("オンライン"),
    "tailscalePeerOs": MessageLookupByLibrary.simpleMessage("システム"),
    "tailscalePeerPathDirect": MessageLookupByLibrary.simpleMessage("直接接続"),
    "tailscalePeerPathPeerRelay": MessageLookupByLibrary.simpleMessage(
      "peer リレー経由",
    ),
    "tailscalePeerPathRelay": MessageLookupByLibrary.simpleMessage(
      "DERP リレー経由",
    ),
    "tailscalePeerPathUnknown": MessageLookupByLibrary.simpleMessage("経路未確立"),
    "tailscalePeerSubnetRoutes": MessageLookupByLibrary.simpleMessage(
      "サブネットルート",
    ),
    "tailscalePhaseFailed": MessageLookupByLibrary.simpleMessage("接続失敗"),
    "tailscalePhaseIdle": MessageLookupByLibrary.simpleMessage("未開始"),
    "tailscalePhaseNeedsApproval": MessageLookupByLibrary.simpleMessage("承認待ち"),
    "tailscalePhaseNeedsLogin": MessageLookupByLibrary.simpleMessage("ログインが必要"),
    "tailscalePingDerp": m142,
    "tailscalePingDirect": m143,
    "tailscalePingFailed": MessageLookupByLibrary.simpleMessage("Ping に失敗しました"),
    "tailscalePingPeerRelay": m144,
    "tailscalePinging": MessageLookupByLibrary.simpleMessage("Ping 中..."),
    "tailscaleReceived": MessageLookupByLibrary.simpleMessage("受信"),
    "tailscaleRelogin": MessageLookupByLibrary.simpleMessage("再度サインイン"),
    "tailscaleReloginConfirm": MessageLookupByLibrary.simpleMessage(
      "このデバイスをサインアウトし、ブラウザで新たにサインインします。保存済みのサインインが無効になった場合（キーの失効など）に使ってください。",
    ),
    "tailscaleSelfIp": m145,
    "tailscaleSent": MessageLookupByLibrary.simpleMessage("送信"),
    "tailscaleStatus": MessageLookupByLibrary.simpleMessage("ステータス"),
    "tailscaleStatusCheck": MessageLookupByLibrary.simpleMessage("今すぐ確認"),
    "tailscaleStatusConnected": MessageLookupByLibrary.simpleMessage("接続済み"),
    "tailscaleStatusConnecting": MessageLookupByLibrary.simpleMessage("接続中..."),
    "tailscaleStatusNeedsApproval": MessageLookupByLibrary.simpleMessage(
      "承認待ち：管理者が Tailscale 管理コンソールでこのデバイスを承認する必要があります。",
    ),
    "tailscaleStatusNeedsLogin": MessageLookupByLibrary.simpleMessage(
      "ログインが必要です：下のログインリンクを開いてログインしてください。その後このページは自動で接続します。",
    ),
    "tailscaleStatusNotRunning": MessageLookupByLibrary.simpleMessage(
      "まだ実行されていません：プロキシを起動してから、もう一度確認してください。",
    ),
    "tailscaleStatusOff": MessageLookupByLibrary.simpleMessage("オフ"),
    "tailscaleStatusUnreachable": MessageLookupByLibrary.simpleMessage(
      "接続を確認できませんでした（タイムアウト）。ネットワークと認証キーを確認して、もう一度確認してください。",
    ),
    "tailscaleSubnetRoutesCount": m146,
    "tailscaleTunOffNote": MessageLookupByLibrary.simpleMessage(
      "TUN がオフです：TUN をオンにするまで、他のアプリから tailnet アドレスに到達できない場合があります。",
    ),
    "tailscaleUseBrowserLogin": MessageLookupByLibrary.simpleMessage(
      "ブラウザログインを使う",
    ),
    "tcpConcurrent": MessageLookupByLibrary.simpleMessage("TCP並列接続"),
    "tcpConcurrentDesc": MessageLookupByLibrary.simpleMessage("TCPの同時並列接続を許可"),
    "testInterval": MessageLookupByLibrary.simpleMessage("テスト間隔"),
    "testIntervalDesc": MessageLookupByLibrary.simpleMessage(
      "自動グループがノードを再テストする間隔",
    ),
    "testTolerance": MessageLookupByLibrary.simpleMessage("遅延許容差"),
    "testToleranceDesc": MessageLookupByLibrary.simpleMessage(
      "他のノードがこれだけ速いときだけ切り替え",
    ),
    "testUrl": MessageLookupByLibrary.simpleMessage("テストURL"),
    "testing": MessageLookupByLibrary.simpleMessage("検出中"),
    "textScale": MessageLookupByLibrary.simpleMessage("テキスト倍率"),
    "textScaleDesc": MessageLookupByLibrary.simpleMessage(
      "アプリ全体の文字サイズを拡大縮小します。100% が設計サイズです。",
    ),
    "theme": MessageLookupByLibrary.simpleMessage("テーマ"),
    "themeColor": MessageLookupByLibrary.simpleMessage("テーマカラー"),
    "themeDesc": MessageLookupByLibrary.simpleMessage("テーマカラー関連の設定"),
    "themeMode": MessageLookupByLibrary.simpleMessage("テーマモード"),
    "thisMonth": MessageLookupByLibrary.simpleMessage("今月"),
    "thisWeek": MessageLookupByLibrary.simpleMessage("今週"),
    "threeBounce": MessageLookupByLibrary.simpleMessage("トリプルバウンス"),
    "threeColumns": MessageLookupByLibrary.simpleMessage("3列"),
    "threeInOut": MessageLookupByLibrary.simpleMessage("トリプルインアウト"),
    "tight": MessageLookupByLibrary.simpleMessage("タイト"),
    "time": MessageLookupByLibrary.simpleMessage("時間"),
    "timeoutLabel": MessageLookupByLibrary.simpleMessage("タイムアウト"),
    "tip": MessageLookupByLibrary.simpleMessage("ヒント"),
    "titleTooLong": MessageLookupByLibrary.simpleMessage("長すぎます（最大20文字）"),
    "tlsPortSniffer": MessageLookupByLibrary.simpleMessage("TLSポート解析"),
    "toastHideDetail": MessageLookupByLibrary.simpleMessage("元のメッセージを隠す"),
    "toastViewDetail": MessageLookupByLibrary.simpleMessage("元のメッセージを表示"),
    "today": MessageLookupByLibrary.simpleMessage("今日"),
    "todayTraffic": MessageLookupByLibrary.simpleMessage("今日のトラフィック"),
    "toggle": MessageLookupByLibrary.simpleMessage("切替"),
    "tonalSpotScheme": MessageLookupByLibrary.simpleMessage("トーナルスポット"),
    "tooManyRules": MessageLookupByLibrary.simpleMessage("ルールは最大5つまでです"),
    "toolAddRuleDesc": MessageLookupByLibrary.simpleMessage(
      "現在のプロファイルに自分のルーティングルールを1ページで追加",
    ),
    "toolAddRuleDescShort": MessageLookupByLibrary.simpleMessage(
      "ルーティングルールを追加",
    ),
    "toolHistoryClear": MessageLookupByLibrary.simpleMessage("履歴を消去"),
    "toolRuleMatchDesc": MessageLookupByLibrary.simpleMessage(
      "ドメインや IP がどのルールに一致し、どの出口を通るか確認",
    ),
    "toolRuleMatchDescShort": MessageLookupByLibrary.simpleMessage(
      "ドメインのルールと出口",
    ),
    "toolSpeedTestDesc": MessageLookupByLibrary.simpleMessage(
      "ダウンロード・アップロード速度と遅延を測定",
    ),
    "toolSpeedTestDescShort": MessageLookupByLibrary.simpleMessage(
      "ダウンロード・アップロード・遅延",
    ),
    "toolbox": MessageLookupByLibrary.simpleMessage("ツールボックス"),
    "toolboxDesc": MessageLookupByLibrary.simpleMessage(
      "ネットワーク診断・デバッグとユーティリティ",
    ),
    "toolboxEditTip": MessageLookupByLibrary.simpleMessage(
      "カード右側のハンドルをドラッグして並べ替え",
    ),
    "toolboxEditTipDesktop": MessageLookupByLibrary.simpleMessage(
      "ハンドルをドラッグして並べ替え",
    ),
    "toolboxEditTipTv": MessageLookupByLibrary.simpleMessage("ドラッグして並べ替え"),
    "tools": MessageLookupByLibrary.simpleMessage("ツール"),
    "toolsSectionApp": MessageLookupByLibrary.simpleMessage("アプリ"),
    "toolsSectionAppearance": MessageLookupByLibrary.simpleMessage("外観"),
    "toolsSectionDataPrivacy": MessageLookupByLibrary.simpleMessage(
      "データとプライバシー",
    ),
    "toolsSectionMesh": MessageLookupByLibrary.simpleMessage("メッシュネットワーク"),
    "totalTraffic": MessageLookupByLibrary.simpleMessage("総通信量"),
    "tproxyGuideNotes": MessageLookupByLibrary.simpleMessage(
      "TPROXY と VPN モードが同時に動くことは決してありません。モードの切り替えは常に完全な停止を経ます。プロキシを停止すると、このモードが追加した ANGELA のチェーン、ルール、ルートはすべて取り除かれます。何も残りません。LAN とプライベートアドレスは決して取り込まれません。",
    ),
    "tproxyGuidePrereq": MessageLookupByLibrary.simpleMessage(
      "このアプリにスーパーユーザー権限を付与したルート化済みデバイス（Magisk、KernelSU、APatch）と、カーネルに iptables の TPROXY ターゲットがあること（最近のカーネルのほとんどにあります）。追加モジュールは不要です。",
    ),
    "tproxyGuideScenes": MessageLookupByLibrary.simpleMessage(
      "別のアプリがすでに VPN スロットを占めているとき、またはテザリングでプロキシを共有するときに TPROXY を選んでください。TUN デバイスなしで、このデバイスと転送（ホットスポット）トラフィックの両方を取り込みます。",
    ),
    "tproxyGuideSteps": MessageLookupByLibrary.simpleMessage(
      "1. 設定を開き、実行モードを TPROXY (Root) にします。\n2. 戻って通常どおりプロキシを開始し、スーパーユーザーの確認が出たら許可します。\n3. 切り替えるときは、まずプロキシを停止してから別のモードを選び、再び開始します。",
    ),
    "tproxyGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "ルートエラーで開始に失敗する：スーパーユーザー許可がないか拒否されています。ルートマネージャーで再付与してください。\n接続できたのにトラフィックがない：一部のカーネルや他のファイアウォールアプリが mangle テーブルを書き換えます。他のプロキシ/ファイアウォールツールを止めて再試行してください。\n一部のアプリは透過経路を検出して接続を拒否します：ルールでそれらを除外するか、代わりに TUN (Root) を使ってください。",
    ),
    "tproxyPort": MessageLookupByLibrary.simpleMessage("Tproxyポート"),
    "trafficRanking": MessageLookupByLibrary.simpleMessage("ランキング"),
    "trafficStatsClearTip": MessageLookupByLibrary.simpleMessage(
      "すべての通信量統計を削除しますか？",
    ),
    "trafficStatsDesc": MessageLookupByLibrary.simpleMessage(
      "日・週・月ごとに、通信がどのサイト・アプリ・ノードに使われたか見られます",
    ),
    "trafficStatsDescShort": MessageLookupByLibrary.simpleMessage(
      "日・週・月ごとのトラフィック内訳",
    ),
    "trafficStatsDetail": MessageLookupByLibrary.simpleMessage("詳細を記録"),
    "trafficStatsDetailDesc": MessageLookupByLibrary.simpleMessage(
      "ドメイン・プロセス・ノード・ルール別に記録します。オフにすると合計のみ記録します",
    ),
    "trafficStatsDisabledTip": MessageLookupByLibrary.simpleMessage(
      "既定ではオフです。オフの間は合計のみ記録し、オンにするとサイト・アプリ・ノード別の明細を記録します。データはこの端末にのみ保存されます",
    ),
    "trafficStatsEnable": MessageLookupByLibrary.simpleMessage("通信量統計を有効化"),
    "trafficStatsEnableDesc": MessageLookupByLibrary.simpleMessage(
      "オンにすると、どのサイト・アプリ・ノードに通信したか記録します。オフでは合計のみ",
    ),
    "trafficStatsRetention": MessageLookupByLibrary.simpleMessage("データ保持期間"),
    "trafficStatsSiteIcon": MessageLookupByLibrary.simpleMessage("サイトアイコンを表示"),
    "trafficStatsSiteIconDesc": MessageLookupByLibrary.simpleMessage(
      "アイコンは各サイト自体から取得し、ローカルに保存します",
    ),
    "trafficTrend": MessageLookupByLibrary.simpleMessage("推移"),
    "trafficUsage": MessageLookupByLibrary.simpleMessage("通信量統計"),
    "trayClickBehavior": MessageLookupByLibrary.simpleMessage("トレイクリック動作"),
    "trayEnhancement": MessageLookupByLibrary.simpleMessage("トレイ拡張"),
    "trayEnhancementDesc": MessageLookupByLibrary.simpleMessage(
      "システムトレイメニューでプロキシグループを操作",
    ),
    "trayIconInvert": MessageLookupByLibrary.simpleMessage("トレイアイコン反転"),
    "trayIconInvertDesc": MessageLookupByLibrary.simpleMessage(
      "現在のトレイアイコンの色を反転設定",
    ),
    "tryManualRefresh": MessageLookupByLibrary.simpleMessage(
      "手動で再読み込みをお試しください",
    ),
    "tun": MessageLookupByLibrary.simpleMessage("仮想NIC (TUN)"),
    "tun2socksGuideNotes": MessageLookupByLibrary.simpleMessage(
      "取り込みに使うのはコアの SOCKS5 ポートだけで、コアの他の設定は変わりません。プロキシを停止するとヘルパーが止まり、その TUN デバイスは取り除かれます。このモードと VPN モードが同時に動くことはありません。",
    ),
    "tun2socksGuidePrereq": MessageLookupByLibrary.simpleMessage(
      "このアプリにスーパーユーザー権限を付与したルート化済みデバイス。同梱の hev-socks5-tunnel ヘルパー（MIT ライセンス）が TUN デバイスを作成します。他にインストールするものはありません。",
    ),
    "tun2socksGuideScenes": MessageLookupByLibrary.simpleMessage(
      "互換性のための代替です。TUN デバイスは hev-socks5-tunnel が提供し、トラフィックはその SOCKS5 ポートからコアに入ります。お使いのカーネルで TUN (Root) の調子が悪いとき、または取り込みをコアから切り離したいときに選んでください。",
    ),
    "tun2socksGuideSteps": MessageLookupByLibrary.simpleMessage(
      "1. 設定を開き、実行モードを TUN2SOCKS (Root) にします。\n2. 戻って通常どおりプロキシを開始し、スーパーユーザーの確認が出たら許可します。\n3. 切り替えるときは、まずプロキシを停止してから別のモードを選び、再び開始します。",
    ),
    "tun2socksGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "ヘルパーが起動時に終了する：アプリのログで hev-socks5-tunnel のメッセージを確認してください。通常は異常終了した実行の古い TUN デバイスが原因です。ウォッチドッグがそれを取り除くので、再び開始してください。\nUDP の多いアプリ（ゲーム、通話）が重く感じる：この経路は 1 ホップ余分です。TUN (Root) か TPROXY の方が軽量です。\nルートエラーで開始に失敗する：スーパーユーザー権限を再付与してください。",
    ),
    "tunDesc": MessageLookupByLibrary.simpleMessage("システムプロキシと併用が既定"),
    "tunEnableRequireAdmin": MessageLookupByLibrary.simpleMessage(
      "TUN仮想NIC機能の有効化には管理者（ROOT）権限が必要です",
    ),
    "tunRootGuideNotes": MessageLookupByLibrary.simpleMessage(
      "TUN (Root) と VPN モードが同時に動くことはありません。コアがルートとして動くため、Android の VPN アイコンやアプリごとの VPN コントロールは適用されません。プロキシを停止すると、コアが自身のデバイスとルートを撤去します。異常終了後の残りはウォッチドッグが片付けます。",
    ),
    "tunRootGuidePrereq": MessageLookupByLibrary.simpleMessage(
      "このアプリにスーパーユーザー権限を付与したルート化済みデバイス。コアが自身の TUN デバイスを作るため、VPN の許可ダイアログは関係ありません。",
    ),
    "tunRootGuideScenes": MessageLookupByLibrary.simpleMessage(
      "VPN モードに最も近いルート版です。コアがルート自体を管理する全デバイス取り込み（auto-route と auto-redirect）です。VPN モードが別の VPN アプリと競合するとき、または Android ではなくコアにルーティングを持たせたいときに選んでください。",
    ),
    "tunRootGuideSteps": MessageLookupByLibrary.simpleMessage(
      "1. 設定を開き、実行モードを TUN (Root) にします。\n2. 戻って通常どおりプロキシを開始し、スーパーユーザーの確認が出たら許可します。\n3. 切り替えるときは、まずプロキシを停止してから別のモードを選び、再び開始します。",
    ),
    "tunRootGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "ルートエラーで開始に失敗する：ルートマネージャーでスーパーユーザー権限を再付与してください。\n一部のトラフィックがプロキシを迂回する：競合するルートを持つ他のツールがないか確認してください。TUN 設定の strict-route で締められます。\nIPv6 リーク：設定で IPv6 を有効にするか、TUN 設定で IPv6 ルートを除外してください。",
    ),
    "tunStackGvisorDesc": MessageLookupByLibrary.simpleMessage(
      "gVisor ユーザー空間スタック：機能が豊富で、よく隔離されています。",
    ),
    "tunStackMipsDesc": MessageLookupByLibrary.simpleMessage(
      "オーバーヘッドの小さい軽量なユーザー空間スタック。これが既定です。",
    ),
    "tunStackMixedDesc": MessageLookupByLibrary.simpleMessage(
      "TCP はシステムスタック、UDP は gVisor 経由。",
    ),
    "tunStackSystemDesc": MessageLookupByLibrary.simpleMessage(
      "オペレーティングシステム内蔵のネットワークスタックを使います。",
    ),
    "tunStartFailed": MessageLookupByLibrary.simpleMessage(
      "TUN の起動に失敗しました：仮想アダプターを作成できず、現在トラフィックは TUN プロキシで保護されていません。管理者権限と TUN 設定を確認して再試行してください。下の元のメッセージを展開して表示またはコピーできます。",
    ),
    "tunVirtualAddress": MessageLookupByLibrary.simpleMessage(
      "TUN 仮想ネットワークアダプター",
    ),
    "tunnel": MessageLookupByLibrary.simpleMessage("トンネル"),
    "tunnelAddress": MessageLookupByLibrary.simpleMessage("バインドアドレス"),
    "tunnelAddressHint": MessageLookupByLibrary.simpleMessage(
      "例: 127.0.0.1:6553",
    ),
    "tunnelDesc": MessageLookupByLibrary.simpleMessage("ポートフォワーディングを使用"),
    "tunnelList": MessageLookupByLibrary.simpleMessage("転送リスト"),
    "tunnelNetwork": MessageLookupByLibrary.simpleMessage("プロトコル"),
    "tunnelNetworkHint": MessageLookupByLibrary.simpleMessage("例: tcp, udp"),
    "tunnelProxy": MessageLookupByLibrary.simpleMessage("プロキシ名"),
    "tunnelProxyHint": MessageLookupByLibrary.simpleMessage("例: proxy（任意）"),
    "tunnelTarget": MessageLookupByLibrary.simpleMessage("転送先アドレス"),
    "tunnelTargetHint": MessageLookupByLibrary.simpleMessage(
      "例: 114.114.114.114:53",
    ),
    "tvScanImport": MessageLookupByLibrary.simpleMessage("スキャン / LANインポート"),
    "tvScanImportDesc": MessageLookupByLibrary.simpleMessage(
      "スマホでスキャンまたはLAN経由でTVに設定をプッシュ",
    ),
    "tvScanManualUrl": MessageLookupByLibrary.simpleMessage(
      "スマホのブラウザに直接入力も可能：",
    ),
    "tvScanNoNetwork": MessageLookupByLibrary.simpleMessage(
      "利用可能なLANが見つかりません。Wi-Fiを確認してください",
    ),
    "tvScanStep1": MessageLookupByLibrary.simpleMessage(
      "スマホとTVが同じWi-Fiネットワークにあることを確認",
    ),
    "tvScanStep2": MessageLookupByLibrary.simpleMessage(
      "対応するカメラまたはブラウザでQRコードをスキャン",
    ),
    "tvScanStep3": MessageLookupByLibrary.simpleMessage(
      "Webページで購読URLを貼り付けまたは設定をアップロードしてプッシュ",
    ),
    "tvScanSuccess": MessageLookupByLibrary.simpleMessage(
      "設定がプッシュされました。インポート中...",
    ),
    "tvScanWaiting": MessageLookupByLibrary.simpleMessage("スマホからのプッシュを待機中..."),
    "twoColumns": MessageLookupByLibrary.simpleMessage("2列"),
    "unableToUpdateCurrentProfileDesc": MessageLookupByLibrary.simpleMessage(
      "現在のプロファイルを更新できません。ネットワークと、サブスクリプションリンクの有効期限を確認してから、もう一度更新してください。",
    ),
    "unauthorized": MessageLookupByLibrary.simpleMessage("未認証"),
    "undo": MessageLookupByLibrary.simpleMessage("元に戻す"),
    "unifiedDelay": MessageLookupByLibrary.simpleMessage("レイテンシの統一"),
    "unifiedDelayDesc": MessageLookupByLibrary.simpleMessage(
      "ハンドシェイク等の追加レイテンシを除外",
    ),
    "unknown": MessageLookupByLibrary.simpleMessage("不明"),
    "unlockProxy": MessageLookupByLibrary.simpleMessage("固定を解除"),
    "unlocked": MessageLookupByLibrary.simpleMessage("完了"),
    "unnamed": MessageLookupByLibrary.simpleMessage("無題"),
    "unpin": MessageLookupByLibrary.simpleMessage("固定解除"),
    "update": MessageLookupByLibrary.simpleMessage("更新"),
    "updateDownloadFailedReason": m147,
    "updateDownloading": MessageLookupByLibrary.simpleMessage("アップデートをダウンロード中"),
    "updateInstallLaunchFailed": m148,
    "updatePartialSummary": m149,
    "updatePartialSummaryDetailed": m150,
    "updatePaused": MessageLookupByLibrary.simpleMessage("一時停止中"),
    "updateTime": MessageLookupByLibrary.simpleMessage("更新日時"),
    "updateUnverifiedDownloadAnyway": MessageLookupByLibrary.simpleMessage(
      "ブラウザでダウンロードする",
    ),
    "updateUnverifiedDownloadTitle": MessageLookupByLibrary.simpleMessage(
      "検証できないダウンロード",
    ),
    "updateUnverifiedDownloadUnavailable": MessageLookupByLibrary.simpleMessage(
      "未検証ダウンロードの警告を表示できなかったため、警告なしに未検証ファイルをダウンロードしないよう、ダウンロードページは開きませんでした。後でもう一度アップデートを確認してください。繰り返し失敗する場合は、ご自身で GitHub のリリースページからパッケージを取得し、インストール前に入手元を確認してください。",
    ),
    "updateUnverifiedDownloadWarning": MessageLookupByLibrary.simpleMessage(
      "このリリースをアプリで検証できませんでした。アプリ内検証に必要な署名付きチェックサムマニフェスト、またはパッケージのダイジェストが不足しているため、アプリ内アップデートのようにファイルの完全性を確認できません。ブラウザでダウンロードする場合、ファイルの信頼性は GitHub のウェブサイトと TLS 接続だけに依存し、ダウンロードしたファイルが改ざんされていないことをアプリは保証できません。現在のネットワークや入手元を完全には信頼できない場合はキャンセルし、後でもう一度アップデートを確認してください。続行するとブラウザのダウンロードページが開きます。インストール前にご自身で入手元を確認してください。",
    ),
    "updateVerifyFailed": MessageLookupByLibrary.simpleMessage(
      "ダウンロードしたファイルが検証に失敗したため削除しました。もう一度ダウンロードしてください。繰り返し失敗する場合は、GitHub のリリースページからパッケージを取得してください。",
    ),
    "updateVerifying": MessageLookupByLibrary.simpleMessage("ダウンロードしたファイルを検証中"),
    "upload": MessageLookupByLibrary.simpleMessage("送信"),
    "uploadSpeed": MessageLookupByLibrary.simpleMessage("アップロード速度"),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
    "urlDesc": MessageLookupByLibrary.simpleMessage("URLから設定を取得"),
    "urlTip": m151,
    "usageExpiryLabel": MessageLookupByLibrary.simpleMessage("期限"),
    "usageRemainingLabel": MessageLookupByLibrary.simpleMessage("残り"),
    "usageStyle": MessageLookupByLibrary.simpleMessage("使用量の表示"),
    "usageStyleBar": MessageLookupByLibrary.simpleMessage("バー"),
    "usageStyleBarDesc": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションの使用量をプログレスバーで表示します。",
    ),
    "usageStyleConcentric": MessageLookupByLibrary.simpleMessage("同心リング"),
    "usageStyleConcentricDesc": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションの使用量を同心リングで表示します。",
    ),
    "usageStyleRing": MessageLookupByLibrary.simpleMessage("リング"),
    "usageStyleRingDesc": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションの使用量を 1 本のリングで表示します。",
    ),
    "usageTotalLabel": MessageLookupByLibrary.simpleMessage("合計"),
    "usageUsedLabel": MessageLookupByLibrary.simpleMessage("使用済み"),
    "useGlobalScriptOverride": MessageLookupByLibrary.simpleMessage(
      "プロファイルごとのスクリプト",
    ),
    "useHosts": MessageLookupByLibrary.simpleMessage("Hostsを使用"),
    "useHostsDesc": MessageLookupByLibrary.simpleMessage("まず hosts ファイルを参照"),
    "useSystemHosts": MessageLookupByLibrary.simpleMessage("システムHostsを使用"),
    "useSystemHostsDesc": MessageLookupByLibrary.simpleMessage(
      "OS 標準の hosts ファイルも一緒に使います",
    ),
    "userAuth": MessageLookupByLibrary.simpleMessage("ユーザー認証"),
    "userAuthEmpty": MessageLookupByLibrary.simpleMessage(
      "認証ユーザーが設定されていません。LAN接続には資格情報が不要です",
    ),
    "username": MessageLookupByLibrary.simpleMessage("ユーザー名"),
    "usernameCannotContainColon": MessageLookupByLibrary.simpleMessage(
      "ユーザー名にコロン（:）を含めることはできません",
    ),
    "value": MessageLookupByLibrary.simpleMessage("値"),
    "vibrantScheme": MessageLookupByLibrary.simpleMessage("バイブラント"),
    "view": MessageLookupByLibrary.simpleMessage("表示"),
    "viewDetailedIpData": MessageLookupByLibrary.simpleMessage("詳細なIPデータを見る"),
    "vpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "vpnDesc": MessageLookupByLibrary.simpleMessage("VPN関連の設定を変更"),
    "vpnEnableDesc": MessageLookupByLibrary.simpleMessage(
      "VpnServiceで通信をルーティング",
    ),
    "vpnStartFailed": MessageLookupByLibrary.simpleMessage(
      "VPN の起動に失敗しました。少し待って再試行してください。繰り返す場合はアプリを再起動してください。",
    ),
    "vpnSystemProxyDesc": MessageLookupByLibrary.simpleMessage("VPN と併用が既定"),
    "vpnSystemProxyGuideBody": MessageLookupByLibrary.simpleMessage(
      "スマートフォンではVPNとシステムプロキシの同時オンが通常の既定で、どちらか一方を選ぶものではありません。\n\nVPNはアプリの通信をコアへルーティングします。システムプロキシはさらにVPNへHTTPプロキシ（この端末の混合ポート）を付加し、システムHTTPプロキシを読むアプリはそれ経由でコアへ渡します。無視するアプリはVPN経由のままです。オフにしてもVPNは切れず、通信はVPNとルールのままです。\n\nAndroid 10以上のみ。VPNがオフでシステムプロキシのみオンのときは、ルートなしVPNサービスがプロキシを通知するだけで通信は捕捉しません（VPNアイコンは表示されます）。プロキシ対応アプリはコアを使い、それ以外は直通します。実行中の変更は再起動で反映されます。",
    ),
    "vpnSystemProxyGuideTitle": MessageLookupByLibrary.simpleMessage(
      "Androidのシステムプロキシ",
    ),
    "vpnTip": MessageLookupByLibrary.simpleMessage("VPN再起動後に有効化されます"),
    "wakelock": MessageLookupByLibrary.simpleMessage("画面常時点灯"),
    "wakelockDescription": MessageLookupByLibrary.simpleMessage(
      "画面の自動消灯を防ぐ画面ウェイクロックを有効にします（CPUウェイクは使用しません）。バックグラウンド処理を維持したい場合に便利です。",
    ),
    "wakelockToggleFailed": MessageLookupByLibrary.simpleMessage(
      "ウェイクマロックの切り替えに失敗しました。状態は変わっていません",
    ),
    "wanderingCubes": MessageLookupByLibrary.simpleMessage("ワンダリングキューブ"),
    "wave": MessageLookupByLibrary.simpleMessage("ウェーブ"),
    "waveSpinner": MessageLookupByLibrary.simpleMessage("ウェーブスピナー"),
    "weakNetwork": MessageLookupByLibrary.simpleMessage("弱いネットワークへの適応"),
    "weakNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "弱い電波やハンドオーバー時に自動調整し、途切れを防いで数秒で回復",
    ),
    "weakNetworkTierNormal": MessageLookupByLibrary.simpleMessage(
      "現在：通常のネットワーク",
    ),
    "weakNetworkTierWeak": MessageLookupByLibrary.simpleMessage(
      "現在：電波が弱い/切替中——接続を途切れさせないよう調整済み",
    ),
    "weakNetworkUdpRestricted": MessageLookupByLibrary.simpleMessage(
      "このネットワークは UDP が制限されているようです：自動グループで UDP ノードの優先度を下げています。TCP 系ノードが安定します",
    ),
    "webDAVConfiguration": MessageLookupByLibrary.simpleMessage("WebDAV設定"),
    "whitelist": MessageLookupByLibrary.simpleMessage("ホワイトリスト"),
    "whitelistMode": MessageLookupByLibrary.simpleMessage("ホワイトリストモード"),
    "windowMaximize": MessageLookupByLibrary.simpleMessage("ウィンドウを最大化"),
    "windowMinimize": MessageLookupByLibrary.simpleMessage("ウィンドウを最小化"),
    "windowPin": MessageLookupByLibrary.simpleMessage("ウィンドウを最前面に固定"),
    "windowRestore": MessageLookupByLibrary.simpleMessage("ウィンドウを元に戻す"),
    "writeToSystem": MessageLookupByLibrary.simpleMessage("システムへ適用"),
    "writeToSystemDesc": MessageLookupByLibrary.simpleMessage("管理者権限が必要です"),
    "xattrUnsupportedFallback": MessageLookupByLibrary.simpleMessage(
      "ファイルシステムがファイルケーパビリティ（xattr）に対応していないため、setuid にフォールバックしました",
    ),
    "years": m152,
    "zygiskEnhance": MessageLookupByLibrary.simpleMessage("Zygisk DNS 拡張"),
    "zygiskEnhanceDesc": MessageLookupByLibrary.simpleMessage(
      "システム DNS をアプリごとに振り分け、リゾルバのキャッシュを分離します。ルートと、拡張モジュールをインストールした Zygisk Next（または Magisk 内蔵 Zygisk）が必要です。",
    ),
    "zygiskGuideNotes": MessageLookupByLibrary.simpleMessage(
      "拡張はアプリの外にあります（Zygisk モジュール）。このアプリをアンインストールしても拡張は消えず、拡張を外してもアプリに影響はありません。トグルの変更は次回のプロキシ開始時に効きます。",
    ),
    "zygiskGuidePrereq": MessageLookupByLibrary.simpleMessage(
      "ルート化済みデバイス、Zygisk Next のインストール（または Magisk で Zygisk を有効化）、AsteriskEnhance 方式のモジュールのインストールと有効化、その後の再起動。このアプリが構成を検出します。モジュール自体はルートマネージャーからインストールします。",
    ),
    "zygiskGuideScenes": MessageLookupByLibrary.simpleMessage(
      "システム DNS が漏れるときや、アプリがプロキシ DNS を迂回するときに使います。拡張はシステムリゾルバをアプリごとに振り分け、各アプリのリゾルバキャッシュを分けて保つため、名前解決がトラフィックと同じ振り分けに従います。",
    ),
    "zygiskGuideSteps": MessageLookupByLibrary.simpleMessage(
      "1. ルートマネージャーで Zygisk Next と拡張モジュールをインストールし、両方を有効にして再起動します。\n2. ここに戻り、設定で Zygisk DNS 拡張をオンにします。ステータス行に Zygisk が検出されたと表示されるはずです。\n3. ルート実行モード（TPROXY、TUN2SOCKS、BPF2SOCKS のいずれか）を選んでプロキシを開始します。",
    ),
    "zygiskGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "ステータスが未検出と表示される：モジュールがインストール/有効化されていないか、インストール後に再起動していません。再起動して再確認してください。\n拡張がオンでも DNS が変わらない：手順 3 に挙げたルートモードにだけ適用されます。VPN モードと TUN (Root) は DNS を自分で管理します。\nオンにするとあるアプリがネットワークを失う：モジュールのアプリ一覧でそのアプリについて拡張をオフにするか、拡張自体を無効にしてください。",
    ),
    "zygiskStatusMissing": MessageLookupByLibrary.simpleMessage(
      "Zygisk が検出されません",
    ),
    "zygiskStatusOk": MessageLookupByLibrary.simpleMessage("Zygisk を検出しました"),
  };
}
