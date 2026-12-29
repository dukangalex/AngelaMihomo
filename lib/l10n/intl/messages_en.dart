// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a en locale. All the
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
  String get localeName => 'en';

  static String m0(log) => "Analyze Angela Mihomo (Mihomo) log: ${log}";

  static String m1(error) => "Auto backup failed: ${error}";

  static String m2(mode) => "Use the global default (currently: ${mode})";

  static String m3(count) => "Duplicates, skipped (${count})";

  static String m4(count) => "Not recognised, skipped (${count})";

  static String m5(count) => "Will add (${count})";

  static String m6(count, rejected) =>
      "Imported ${count} rules, ${rejected} not recognised";

  static String m7(count) =>
      "Reminder: ${count} rules may send foreign traffic direct. What to do is your call.";

  static String m8(count) => "${count} routing groups";

  static String m9(version) => "Version ${version}";

  static String m10(rule, target) => "Matches your rule: ${rule} -> ${target}";

  static String m11(count) =>
      "${count} more rules need kernel data (GEOIP/rule sets); not guessed here";

  static String m12(count) =>
      "The mode returns to as-authored and your ${count} rules here are cleared. You can undo this from change history.";

  static String m13(count) =>
      "${count} of your routing rules could not be applied (unknown target or rule set)";

  static String m14(count) => "${count} subscription rules";

  static String m15(count) => "${count} unparseable nodes dropped";

  static String m16(count) => "${count} failed";

  static String m17(message) => "Last generation failed: ${message}";

  static String m18(count) => "You can merge up to ${count} subscriptions";

  static String m19(count) => "${count} nodes";

  static String m20(proxies, duplicates, time) =>
      "${proxies} nodes · ${duplicates} duplicates removed · ${time}";

  static String m21(count) => "${count} profiles merged";

  static String m22(time) => "Updated ${time}";

  static String m23(age) => "Checked: ${age}";

  static String m24(value) => "Avg ${value}";

  static String m25(count) =>
      "${Intl.plural(count, one: 'day', other: 'days')}";

  static String m26(size, count, nodes) =>
      "${size} · ${count} records · ${nodes} nodes";

  static String m27(label) =>
      "This profile is part of \"${label}\". Deleting it removes it from the merged subscription.";

  static String m28(label) => "Delete selected ${label}?";

  static String m29(label) => "Delete current ${label}?";

  static String m30(reason) => "Fake-IP · ${reason}: will return the real IP";

  static String m31(reason, range) =>
      "Fake-IP · ${reason}: will return a virtual address from ${range}";

  static String m32(ips) => "Matched Hosts: will return ${ips}";

  static String m33(outbound) =>
      "Final outbound \"${outbound}\", the node resolves the domain";

  static String m34(outbound) =>
      "Final outbound \"${outbound}\", the node resolves the domain; Hosts not applied";

  static String m35(label) => "${label} cannot be empty";

  static String m36(label) => "${label} already exists";

  static String m37(name) => "Front ${name} is missing, connecting directly";

  static String m38(label) => "${label} updated";

  static String m39(count) => "${count} nodes";

  static String m40(latin, sign) => "${latin} · Guardian of ${sign}";

  static String m41(dimension, points) => "${dimension} −${points}";

  static String m42(grade) => "Grade ${grade}";

  static String m43(unlocked, limited, blocked, failed) =>
      "${unlocked} unlocked · ${limited} limited · ${blocked} blocked · ${failed} failed";

  static String m44(count) => "${count} tests";

  static String m45(scored, total) => "Scored ${scored} / ${total}";

  static String m46(count) =>
      "${Intl.plural(count, one: '${count} hit', other: '${count} hits')}";

  static String m47(count) =>
      "${Intl.plural(count, one: 'hour', other: 'hours')}";

  static String m48(count) => "${count} icons";

  static String m49(inbound, user) => "${inbound} (user ${user})";

  static String m50(score) =>
      "Scamalytics can see web traffic from this IP directly. The score of ${score} reflects the share of that traffic suspected to be fraudulent.";

  static String m51(score, isp) =>
      "Scamalytics can\'t see web traffic from this IP directly. The score of ${score} is estimated from the overall risk of IPs operated by ${isp}.";

  static String m52(port) => "Port ${port} is already in use. Try another port";

  static String m53(code) => "The server rejected the test (error ${code})";

  static String m54(lost, total) => "${lost}/${total} packets";

  static String m55(name) => "Scanned: ${name}";

  static String m56(value) => "${value} s";

  static String m57(port) => "Listening on port ${port}";

  static String m58(count) => "${count} streams";

  static String m59(count) => "${count}";

  static String m60(count) => "${count} bytes";

  static String m61(address) => "From ${address}";

  static String m62(count) =>
      "Showing the latest ${count}. Copy the result to see all";

  static String m63(min, avg, max, jitter) =>
      "Round trip: min ${min} / avg ${avg} / max ${max} / jitter ${jitter} ms";

  static String m64(target) => "Ping statistics for ${target}";

  static String m65(sent, received, lost, loss) =>
      "Sent ${sent}, received ${received}, lost ${lost} (${loss}% loss)";

  static String m66(level) =>
      "${level} mode is for network debugging; turn it off for daily use";

  static String m67(version) => "Built-in ${version}";

  static String m68(enabled, total) => "${enabled} of ${total} enabled";

  static String m69(done, total, unlocked) =>
      "${done}/${total} tested · ${unlocked} available";

  static String m70(size) => "Freed ${size}";

  static String m71(index) => "Merged subscription ${index}";

  static String m72(count) =>
      "${Intl.plural(count, one: 'minute', other: 'minutes')}";

  static String m73(error) =>
      "Rule mode / system explicit application state is uncertain: ${error}";

  static String m74(count) =>
      "${Intl.plural(count, one: 'month', other: 'months')}";

  static String m75(count) => "${count} entries";

  static String m76(ip) => "via ${ip}";

  static String m77(count) => "${count} new logs";

  static String m78(added, skipped) => "${added} added, ${skipped} skipped";

  static String m79(count) => "Skipped ${count} invalid nodes";

  static String m80(prefix) => "Node prefix: ${prefix}";

  static String m81(label) => "No ${label}";

  static String m82(min, max) => "Enter a whole number from ${min} to ${max}";

  static String m83(label) => "${label} must be a number";

  static String m84(label) => "Only ${label}";

  static String m85(label) =>
      "${label} must be between 1024 and 49151, 0 to disable";

  static String m86(name, reason) =>
      "Profile ${name} failed to update automatically. Reason: ${reason}. What to do: make sure the phone\'s network can open web pages and the subscription link has not expired (check with your provider); if you need it now, tap the profile\'s update button to update manually.";

  static String m87(count) => "And ${count} more also failed to update.";

  static String m88(statusCode) =>
      "Failed to import profile. Please check your network status or try resetting the subscription link ( HTTP error code: ${statusCode} )";

  static String m89(reason) =>
      "Couldn\'t switch profiles; the current profile is unchanged. Reason: ${reason}. What to do: re-import this profile, then switch again; for a subscription profile, update it to the latest content first; if it still fails, send us a screenshot of this message.";

  static String m90(reason) =>
      "Couldn\'t switch to the new profile, so the previous profile was restored. Reason: ${reason}. What to do: re-import this profile, then switch again; for a subscription profile, update it to the latest content first; if it still fails, send us a screenshot of this message.";

  static String m91(changed, unchanged, skipped) =>
      "Subscription sync finished: ${changed} updated, ${unchanged} already up to date, ${skipped} skipped";

  static String m92(changed, unchanged, skipped, failed) =>
      "Subscription sync finished: ${changed} updated, ${unchanged} already up to date, ${skipped} skipped, ${failed} failed";

  static String m93(name, reason) =>
      "Failed to update profile ${name}. Reason: ${reason}. What to do: make sure the phone\'s network can open web pages and the subscription link has not expired (check with your provider), then tap the profile\'s update button to retry.";

  static String m94(name) =>
      "${name} is a signed-bundle rule set; the uploaded content was not used and the signed version remains in effect";

  static String m95(name) => "${name} loaded";

  static String m96(name) => "${name} updated";

  static String m97(name) => "${name} is already up to date";

  static String m98(count) =>
      "${Intl.plural(count, one: '${count} provider', other: '${count} providers')}";

  static String m99(count) => "Providers updated (${count})";

  static String m100(count) => "Proxy sets updated (${count})";

  static String m101(count) => "Rule sets updated (${count})";

  static String m102(changed, verified) =>
      "Updated ${changed} providers, verified ${verified} up to date";

  static String m103(changed, verified) =>
      "Updated ${changed} proxy sets, verified ${verified} up to date";

  static String m104(changed, verified) =>
      "Updated ${changed} rule sets, verified ${verified} up to date";

  static String m105(count) => "Verified ${count} providers, all up to date";

  static String m106(count) => "Verified ${count} proxy sets, all up to date";

  static String m107(count) => "Verified ${count} rule sets, all up to date";

  static String m108(terms) =>
      "A new WARP device will be registered with Cloudflare. By continuing you agree to ${terms}.";

  static String m109(size) => "Downloading the backup (${size})…";

  static String m110(count) => "Add ${count}";

  static String m111(count) => "Remove ${count}";

  static String m112(index, time) => "Resolved by rule #${index} · ${time} ms";

  static String m113(ips) => "Hosts hit: ${ips}";

  static String m114(total, index) => "${total} rules, matched #${index}";

  static String m115(total) => "${total} rules";

  static String m116(count) => "${count} rules";

  static String m117(count, group) =>
      "${count} rules, included in the ${group} group";

  static String m118(rule) =>
      "${rule}\n\nIt will be added at the top of this profile\'s added rules (override on) and applied immediately. Nothing else changes.";

  static String m119(name) =>
      "Load failed: the profile references the rule set \"${name}\", but the final config does not contain it, so the kernel cannot load it. What to do: (1) if the subscription itself carries this reference, ask your provider for a complete config including the full rule-providers section, or import a different complete profile; (2) it may also be a leftover reference in DNS settings — go to More → Core Configuration → DNS, check fake-ip-filter and nameserver-policy, delete any entry containing \"${name}\", then try again.";

  static String m120(count) => "Rules ${count} checked";

  static String m121(count) => "${count} removed";

  static String m122(count) => "${count} items selected";

  static String m123(reason) =>
      "Couldn\'t start or stop the service. Reason: ${reason}. What to do: if the reason says a port is already in use, close the other proxy app using that port, or pick a different port in More → Core Configuration → General; if the reason points at the profile, switch to a profile that imports cleanly; if it still fails, fully quit the app, reopen it, and try again.";

  static String m124(count) =>
      "Multi uses ${count} parallel connections to saturate bandwidth";

  static String m125(provider) =>
      "The outbound may be blocking ${provider} speed tests. Switch the test source or the outbound.";

  static String m126(protocol, fallback) =>
      "${protocol} unavailable, fell back to ${fallback}";

  static String m127(count) => "${count} connections";

  static String m128(provider) => "Switch to ${provider}";

  static String m129(size) => "Freed ${size}";

  static String m130(error) =>
      "Could not confirm these settings were applied to the current profile: ${error}";

  static String m131(error) =>
      "Could not apply the Tailscale settings: ${error}";

  static String m132(name) =>
      "Exit active: internet traffic goes through ${name}; proxy routing is paused, LAN stays direct. Pick None to restore proxy routing";

  static String m133(name) =>
      "Exit ${name} selected, unverified: open any web page; this line shows \"Exit active\" once traffic is proven to ride the exit.";

  static String m134(name) => "Empty = automatic (${name}). Leave it.";

  static String m135(days) =>
      "This device key expires in ${days} days and the device will drop off. Disable key expiry for this device in the admin console, or sign in again before then.";

  static String m136(detail) => "Last connection attempt failed: ${detail}";

  static String m137(front) =>
      "Tailscale\'s own connection currently goes via: ${front}";

  static String m138(error) => "Could not log out: ${error}";

  static String m139(suffix) => "MagicDNS names end with .${suffix}";

  static String m140(count) => "Offline ${count}";

  static String m141(count) => "Online ${count}";

  static String m142(region, ms) => "Via DERP ${region} - ${ms} ms";

  static String m143(ms) => "Direct - ${ms} ms";

  static String m144(ms) => "Via peer relay - ${ms} ms";

  static String m145(ip) => "This device: ${ip}";

  static String m146(count) => "${count} subnet routes";

  static String m147(reason) =>
      "The update download failed. Reason: ${reason}. What to do: check the network, then try again from Check for updates; if it keeps failing, download the package from the GitHub release page instead.";

  static String m148(reason) =>
      "The installer could not be started. Reason: ${reason}. What to do: open the downloaded file yourself from the app cache folder, or download the package from the GitHub release page and install it manually.";

  static String m149(success, failed) =>
      "Update finished: ${success} succeeded, ${failed} failed";

  static String m150(changed, verified, failed) =>
      "Update finished: ${changed} updated, ${verified} verified up to date, ${failed} failed";

  static String m151(label) => "${label} must be a URL";

  static String m152(count) =>
      "${Intl.plural(count, one: 'year', other: 'years')}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("About"),
    "accessControl": MessageLookupByLibrary.simpleMessage("Access Control"),
    "accessControlAllowDesc": MessageLookupByLibrary.simpleMessage(
      "Only route selected apps through VPN",
    ),
    "accessControlDesc": MessageLookupByLibrary.simpleMessage(
      "App allowlist and blocklist",
    ),
    "accessControlNotAllowDesc": MessageLookupByLibrary.simpleMessage(
      "Exclude selected apps from VPN",
    ),
    "accessGuideAppListBody": MessageLookupByLibrary.simpleMessage(
      "To build the app list on the previous screen, this app declares Android\'s QUERY_ALL_PACKAGES permission, which lets it enumerate the apps installed on this device — their names and package names, nothing more. Per-app routing cannot work without it: the app has to know which apps exist before you can pick them, and the core has to match each connection to the app that made it. The installed-app list is read and used only on this device, for this feature alone. It is never uploaded, shared, or written into backups or logs.",
    ),
    "accessGuideAppListTitle": MessageLookupByLibrary.simpleMessage(
      "Why this app can see your installed apps",
    ),
    "accessGuideTitle": MessageLookupByLibrary.simpleMessage(
      "Per-App Routing Guide",
    ),
    "accessGuideWhatBody": MessageLookupByLibrary.simpleMessage(
      "Per-app routing lets you choose, app by app, whether an app\'s traffic goes through the proxy or connects directly. Turn on App Access Control, pick a mode — Allow list (only the apps you select use the VPN tunnel) or Block list (every app except the ones you select) — then tick the apps. Apps you do not select follow the mode\'s default. If the VPN is already running, changes to the switch, mode or lists take effect only after you reconnect — the page shows a reminder with a one-tap reconnect.",
    ),
    "accessGuideWhatTitle": MessageLookupByLibrary.simpleMessage(
      "What is per-app routing?",
    ),
    "accessPendingReconnect": MessageLookupByLibrary.simpleMessage(
      "Changes take effect after reconnecting",
    ),
    "accessReconnectNow": MessageLookupByLibrary.simpleMessage("Reconnect now"),
    "account": MessageLookupByLibrary.simpleMessage("Account"),
    "action": MessageLookupByLibrary.simpleMessage("Action"),
    "action_mode": MessageLookupByLibrary.simpleMessage("Switch Mode"),
    "action_proxy": MessageLookupByLibrary.simpleMessage("System Proxy"),
    "action_start": MessageLookupByLibrary.simpleMessage("Start/Stop"),
    "action_tun": MessageLookupByLibrary.simpleMessage("TUN"),
    "action_view": MessageLookupByLibrary.simpleMessage("Show/Hide"),
    "activeGoroutines": MessageLookupByLibrary.simpleMessage("Goroutines"),
    "add": MessageLookupByLibrary.simpleMessage("Add"),
    "addBundleMember": MessageLookupByLibrary.simpleMessage("Add members"),
    "addNode": MessageLookupByLibrary.simpleMessage("Add node"),
    "addNodeDesc": MessageLookupByLibrary.simpleMessage(
      "Clipboard, QR code, file or manual",
    ),
    "addProfile": MessageLookupByLibrary.simpleMessage("Add Profile"),
    "addRegion": MessageLookupByLibrary.simpleMessage("Add Region"),
    "addRoute": MessageLookupByLibrary.simpleMessage("Manage routes"),
    "addRule": MessageLookupByLibrary.simpleMessage("Add Rule"),
    "addRuleFromConnection": MessageLookupByLibrary.simpleMessage(
      "Add a rule for this target",
    ),
    "addRuleSet": MessageLookupByLibrary.simpleMessage("Add rule set"),
    "addTunnel": MessageLookupByLibrary.simpleMessage("Add Forwarding"),
    "addUser": MessageLookupByLibrary.simpleMessage("Add User"),
    "addedOriginRules": MessageLookupByLibrary.simpleMessage(
      "Append to Original Rules",
    ),
    "address": MessageLookupByLibrary.simpleMessage("Address"),
    "addressHelp": MessageLookupByLibrary.simpleMessage(
      "WebDAV server address",
    ),
    "addressTip": MessageLookupByLibrary.simpleMessage(
      "Enter a complete WebDAV address starting with http:// or https://.",
    ),
    "adminAutoLaunch": MessageLookupByLibrary.simpleMessage(
      "Admin Auto-Launch",
    ),
    "adminAutoLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "Auto-start with admin privileges",
    ),
    "advancedSettings": MessageLookupByLibrary.simpleMessage(
      "Advanced Settings",
    ),
    "ageCipherText": MessageLookupByLibrary.simpleMessage(
      "Cipher Text (-----BEGIN AGE ENCRYPTED FILE-----)",
    ),
    "ageDecryptFailed": MessageLookupByLibrary.simpleMessage(
      "Decryption failed. Check that the secret key matches this data and is complete, then try again.",
    ),
    "ageEncryptFailed": MessageLookupByLibrary.simpleMessage(
      "Encryption failed. Check that each recipient public key is complete and valid, then try again.",
    ),
    "ageFileTooLarge": MessageLookupByLibrary.simpleMessage(
      "File too large (8 MB max)",
    ),
    "ageGenerateKeyPair": MessageLookupByLibrary.simpleMessage("New Key Pair"),
    "ageInputRequired": MessageLookupByLibrary.simpleMessage(
      "Enter content or choose a file",
    ),
    "ageKeyGenerateTitle": MessageLookupByLibrary.simpleMessage(
      "Age Key Generation",
    ),
    "ageKeyHybridTip": MessageLookupByLibrary.simpleMessage(
      "Post-quantum hybrid key. Stronger, but the public key is much longer and requires age v1.3 or later.",
    ),
    "ageKeyPairGeneratedSuccess": MessageLookupByLibrary.simpleMessage(
      "X25519 Key pair generated, please keep it safe",
    ),
    "ageKeyType": MessageLookupByLibrary.simpleMessage("Key type"),
    "ageNotEncrypted": MessageLookupByLibrary.simpleMessage(
      "Content is not Age encrypted",
    ),
    "ageOutput": MessageLookupByLibrary.simpleMessage("Result"),
    "agePlainText": MessageLookupByLibrary.simpleMessage("Plain Text"),
    "agePrivateKeyLabel": MessageLookupByLibrary.simpleMessage(
      "Age Private Key",
    ),
    "agePrivateKeyRequired": MessageLookupByLibrary.simpleMessage(
      "Please enter a correct Age private key first",
    ),
    "agePublicKeyLabel": MessageLookupByLibrary.simpleMessage("Age Public Key"),
    "ageRecipientRequired": MessageLookupByLibrary.simpleMessage(
      "Add at least one recipient public key",
    ),
    "ageRecipients": MessageLookupByLibrary.simpleMessage(
      "Recipient Public Keys",
    ),
    "ageRecipientsHint": MessageLookupByLibrary.simpleMessage(
      "One age1… key per line, multiple allowed",
    ),
    "ageSecretKeyInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Please enter a valid Age secret key (must start with AGE-SECRET-KEY-)",
    ),
    "ageSecretKeyOptional": MessageLookupByLibrary.simpleMessage(
      "Age Secret Key (Optional)",
    ),
    "ageTabDecrypt": MessageLookupByLibrary.simpleMessage("Decrypt"),
    "ageTabEncrypt": MessageLookupByLibrary.simpleMessage("Encrypt"),
    "ageTabKeys": MessageLookupByLibrary.simpleMessage("Keys"),
    "ageTool": MessageLookupByLibrary.simpleMessage("Age Encrypt / Decrypt"),
    "ageToolDesc": MessageLookupByLibrary.simpleMessage(
      "Generate Age keys, encrypt text or configs for a chosen recipient, and decrypt what you receive",
    ),
    "ageToolDescShort": MessageLookupByLibrary.simpleMessage(
      "Keys to encrypt text and configs",
    ),
    "ageToolTip": MessageLookupByLibrary.simpleMessage(
      "Everything runs locally. Private keys are never stored or uploaded.",
    ),
    "ageUseForEncrypt": MessageLookupByLibrary.simpleMessage("Use to Encrypt"),
    "ageUseProfileKey": MessageLookupByLibrary.simpleMessage(
      "Use Current Profile Key",
    ),
    "ago": MessageLookupByLibrary.simpleMessage(" ago"),
    "agree": MessageLookupByLibrary.simpleMessage("Agree"),
    "allApps": MessageLookupByLibrary.simpleMessage("All Apps"),
    "allocatedMemory": MessageLookupByLibrary.simpleMessage("Allocated"),
    "allowBypass": MessageLookupByLibrary.simpleMessage("Allow Bypassing VPN"),
    "allowBypassDesc": MessageLookupByLibrary.simpleMessage(
      "Allow specific apps to bypass VPN",
    ),
    "allowDirectQuic": MessageLookupByLibrary.simpleMessage(
      "Allow direct QUIC",
    ),
    "allowDirectQuicDesc": MessageLookupByLibrary.simpleMessage(
      "Allow direct QUIC, block proxied QUIC",
    ),
    "allowLan": MessageLookupByLibrary.simpleMessage("Allow LAN"),
    "allowLanDesc": MessageLookupByLibrary.simpleMessage(
      "Allow LAN access to proxy",
    ),
    "alreadyInWhitelist": MessageLookupByLibrary.simpleMessage(
      "Already in whitelist",
    ),
    "alwaysShowTitleBar": MessageLookupByLibrary.simpleMessage("Title Buttons"),
    "alwaysShowTitleBarDesc": MessageLookupByLibrary.simpleMessage(
      "Always show top-right title bar buttons",
    ),
    "analyzeLogPrompt": m0,
    "app": MessageLookupByLibrary.simpleMessage("App"),
    "appAccessControl": MessageLookupByLibrary.simpleMessage(
      "App Access Control",
    ),
    "appAccessControlDesc": MessageLookupByLibrary.simpleMessage(
      "Choose per app whether it goes through the proxy or direct",
    ),
    "appDesc": MessageLookupByLibrary.simpleMessage("App-related settings"),
    "appearancePreview": MessageLookupByLibrary.simpleMessage(
      "Appearance preview",
    ),
    "application": MessageLookupByLibrary.simpleMessage("Application"),
    "applicationDesc": MessageLookupByLibrary.simpleMessage(
      "Modify application settings",
    ),
    "applyManaged": MessageLookupByLibrary.simpleMessage(
      "Apply to managed profiles",
    ),
    "applyManagedDesc": MessageLookupByLibrary.simpleMessage(
      "Applies to all profiles in managed mode at the same time",
    ),
    "authorized": MessageLookupByLibrary.simpleMessage("Authorized"),
    "auto": MessageLookupByLibrary.simpleMessage("Auto"),
    "autoBackup": MessageLookupByLibrary.simpleMessage("Auto Backup"),
    "autoBackupDesc": MessageLookupByLibrary.simpleMessage(
      "Auto back up on profile changes",
    ),
    "autoBackupFailed": m1,
    "autoBackupNeedsPassword": MessageLookupByLibrary.simpleMessage(
      "Auto backup skipped: set a backup password first (unencrypted uploads are blocked)",
    ),
    "autoBackupSuccess": MessageLookupByLibrary.simpleMessage(
      "Auto backed up to WebDAV",
    ),
    "autoCheckUpdate": MessageLookupByLibrary.simpleMessage(
      "Auto Check Updates",
    ),
    "autoCheckUpdateDesc": MessageLookupByLibrary.simpleMessage(
      "Check updates on app launch",
    ),
    "autoCloseConnections": MessageLookupByLibrary.simpleMessage(
      "Auto-Close Connections",
    ),
    "autoCloseConnectionsDesc": MessageLookupByLibrary.simpleMessage(
      "Close connections when switching nodes",
    ),
    "autoLaunch": MessageLookupByLibrary.simpleMessage("Auto Launch"),
    "autoLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "Launch on system startup",
    ),
    "autoLaunchFailed": MessageLookupByLibrary.simpleMessage(
      "The auto-launch setting did not take effect and was restored to the actual state",
    ),
    "autoLaunchStaleFailed": MessageLookupByLibrary.simpleMessage(
      "The auto-launch task still points at the old path and could not repair itself; toggle auto-launch off and on in settings and allow the prompt",
    ),
    "autoRun": MessageLookupByLibrary.simpleMessage("Auto Run"),
    "autoRunDesc": MessageLookupByLibrary.simpleMessage(
      "Connect on app launch",
    ),
    "autoScroll": MessageLookupByLibrary.simpleMessage("Auto Scroll"),
    "autoSetSystemDns": MessageLookupByLibrary.simpleMessage(
      "Auto Set System DNS",
    ),
    "autoStickyHeader": MessageLookupByLibrary.simpleMessage("Pin Expanded"),
    "autoUpdate": MessageLookupByLibrary.simpleMessage("Auto Update"),
    "autoUpdateDesc": MessageLookupByLibrary.simpleMessage(
      "Auto-update at the set interval",
    ),
    "autoUpdateInterval": MessageLookupByLibrary.simpleMessage(
      "Auto update interval (min)",
    ),
    "autonomousActivateCustom": MessageLookupByLibrary.simpleMessage(
      "Switch to Custom",
    ),
    "autonomousAddRule": MessageLookupByLibrary.simpleMessage("Add rule"),
    "autonomousBaseMode": MessageLookupByLibrary.simpleMessage("Base mode"),
    "autonomousBundleLocked": MessageLookupByLibrary.simpleMessage(
      "A bundle\'s managed routing is baked in; you can still layer custom rules on top",
    ),
    "autonomousCategoryScope": MessageLookupByLibrary.simpleMessage("Scope"),
    "autonomousCategoryTools": MessageLookupByLibrary.simpleMessage(
      "Import and export",
    ),
    "autonomousConditionDomain": MessageLookupByLibrary.simpleMessage("Domain"),
    "autonomousConditionDomainKeyword": MessageLookupByLibrary.simpleMessage(
      "Domain keyword",
    ),
    "autonomousConditionDomainRegex": MessageLookupByLibrary.simpleMessage(
      "Domain regex",
    ),
    "autonomousConditionDomainSuffix": MessageLookupByLibrary.simpleMessage(
      "Domain suffix",
    ),
    "autonomousConditionGeoip": MessageLookupByLibrary.simpleMessage(
      "Country / region (GEOIP)",
    ),
    "autonomousConditionGeosite": MessageLookupByLibrary.simpleMessage(
      "Site category (GEOSITE)",
    ),
    "autonomousConditionIpCidr": MessageLookupByLibrary.simpleMessage(
      "IP range (CIDR)",
    ),
    "autonomousConditionIpCidr6": MessageLookupByLibrary.simpleMessage(
      "IPv6 range (CIDR)",
    ),
    "autonomousConditionNetwork": MessageLookupByLibrary.simpleMessage(
      "Network (tcp/udp)",
    ),
    "autonomousConditionPackage": MessageLookupByLibrary.simpleMessage(
      "App package name",
    ),
    "autonomousConditionPort": MessageLookupByLibrary.simpleMessage("Port"),
    "autonomousConditionProcess": MessageLookupByLibrary.simpleMessage(
      "App / process",
    ),
    "autonomousConditionRuleSet": MessageLookupByLibrary.simpleMessage(
      "Rule set",
    ),
    "autonomousCurrentEffective": MessageLookupByLibrary.simpleMessage(
      "Currently effective",
    ),
    "autonomousCustom": MessageLookupByLibrary.simpleMessage("Custom routing"),
    "autonomousCustomDesc": MessageLookupByLibrary.simpleMessage(
      "Your rules first, the rest follows the base mode",
    ),
    "autonomousDiversionAction": MessageLookupByLibrary.simpleMessage(
      "Send to",
    ),
    "autonomousDiversionActionCurrent": MessageLookupByLibrary.simpleMessage(
      "Current selection",
    ),
    "autonomousDiversionActionGroup": MessageLookupByLibrary.simpleMessage(
      "A chosen group",
    ),
    "autonomousDiversionActionProxy": MessageLookupByLibrary.simpleMessage(
      "Proxy",
    ),
    "autonomousDiversionAddCondition": MessageLookupByLibrary.simpleMessage(
      "Add condition",
    ),
    "autonomousDiversionConditions": MessageLookupByLibrary.simpleMessage(
      "Conditions",
    ),
    "autonomousDiversionGroupAdd": MessageLookupByLibrary.simpleMessage(
      "Add routing group",
    ),
    "autonomousDiversionGroupEdit": MessageLookupByLibrary.simpleMessage(
      "Edit routing group",
    ),
    "autonomousDiversionGroupEmpty": MessageLookupByLibrary.simpleMessage(
      "No routing groups yet. Add one to send a set of traffic one way.",
    ),
    "autonomousDiversionGroupName": MessageLookupByLibrary.simpleMessage(
      "Group name",
    ),
    "autonomousDiversionGroups": MessageLookupByLibrary.simpleMessage(
      "Routing groups",
    ),
    "autonomousDiversionGroupsDesc": MessageLookupByLibrary.simpleMessage(
      "A named set of conditions with one destination. Order is priority.",
    ),
    "autonomousDiversionHidden": MessageLookupByLibrary.simpleMessage(
      "Hidden from the proxy page",
    ),
    "autonomousDiversionInvalid": MessageLookupByLibrary.simpleMessage(
      "Give the group a name, at least one condition, and a destination.",
    ),
    "autonomousDiversionLogic": MessageLookupByLibrary.simpleMessage(
      "Conditions must",
    ),
    "autonomousDiversionLogicAnd": MessageLookupByLibrary.simpleMessage(
      "All match (AND)",
    ),
    "autonomousDiversionLogicOr": MessageLookupByLibrary.simpleMessage(
      "Any matches (OR)",
    ),
    "autonomousDiversionTargetGroup": MessageLookupByLibrary.simpleMessage(
      "Chosen group",
    ),
    "autonomousDragToReorder": MessageLookupByLibrary.simpleMessage(
      "Drag to reorder",
    ),
    "autonomousDuplicateRule": MessageLookupByLibrary.simpleMessage(
      "An identical rule already exists",
    ),
    "autonomousEditRule": MessageLookupByLibrary.simpleMessage("Edit rule"),
    "autonomousExport": MessageLookupByLibrary.simpleMessage("Export rules"),
    "autonomousExported": MessageLookupByLibrary.simpleMessage(
      "Copied to clipboard",
    ),
    "autonomousFollowGlobal": MessageLookupByLibrary.simpleMessage(
      "Follow global",
    ),
    "autonomousFollowGlobalDesc": m2,
    "autonomousFromGlobal": MessageLookupByLibrary.simpleMessage(
      "From the global default",
    ),
    "autonomousGenerateRule": MessageLookupByLibrary.simpleMessage(
      "Create routing rule",
    ),
    "autonomousGenerateRuleDesc": MessageLookupByLibrary.simpleMessage(
      "Prefilled from this connection. Check it, choose where it goes, then save.",
    ),
    "autonomousGenerateRuleNoProfile": MessageLookupByLibrary.simpleMessage(
      "Select a profile first, then create a rule from a connection.",
    ),
    "autonomousGenerateRuleSaved": MessageLookupByLibrary.simpleMessage(
      "Rule added to this profile\'s custom routing",
    ),
    "autonomousGlobal": MessageLookupByLibrary.simpleMessage("Global default"),
    "autonomousGlobalDesc": MessageLookupByLibrary.simpleMessage(
      "Applies to every profile without its own choice",
    ),
    "autonomousGuideGroupsBody": MessageLookupByLibrary.simpleMessage(
      "What: one group matches several conditions at once and sends them one way. Default: presets are off. How: enable a preset or add your own group; order is priority. Effect: groups compile above your plain rules in custom mode. Trouble: a group pointing at a missing proxy group cannot carry traffic.",
    ),
    "autonomousGuideGroupsTitle": MessageLookupByLibrary.simpleMessage(
      "Diversion groups and presets",
    ),
    "autonomousGuideInboundBody": MessageLookupByLibrary.simpleMessage(
      "What: decide which apps enter the proxy at all. Default: follow the per-app setting. How: list package names on Android or process names on desktop, as accept-only or reject list. Effect: rejected apps go direct before any outbound rule. Trouble: a wrong name simply never matches.",
    ),
    "autonomousGuideInboundTitle": MessageLookupByLibrary.simpleMessage(
      "Inbound routing",
    ),
    "autonomousGuideManagedBody": MessageLookupByLibrary.simpleMessage(
      "What: before managed routing turns on, the preview lists what will adjust, what cannot be verified, and what stays untouched.\nDefault: unverifiable rules are left alone.\nHow: read the three buckets, then confirm or cancel — cancelling changes nothing.\nEffect: foreign direct traffic moves to proxy; China direct, manual choices and nodes stay.\nTrouble: a bundle profile\'s managed routing is baked in; layer custom rules on top instead.",
    ),
    "autonomousGuideManagedTitle": MessageLookupByLibrary.simpleMessage(
      "Managed preview",
    ),
    "autonomousGuideModesBody": MessageLookupByLibrary.simpleMessage(
      "What: Original runs the subscription exactly as written. Managed sends China direct and everything else via proxy, and only after you preview and confirm. Custom puts your rules first, with original or managed underneath.\nDefault: original — nothing is rewritten until you choose.\nHow: pick a mode on this page; a profile can follow the global default or keep its own choice.\nEffect: the choice is a layer you own; the subscription file itself is never edited.\nTrouble: if traffic looks wrong, check the currently effective mode at the top of the page first.",
    ),
    "autonomousGuideModesTitle": MessageLookupByLibrary.simpleMessage(
      "Modes: original, managed, custom",
    ),
    "autonomousGuidePackagesBody": MessageLookupByLibrary.simpleMessage(
      "What: a shareable bundle of groups and rules with fill-in parameters. Default: nothing installed is enabled for you. How: import YAML, read the preview, fill parameters, then enable. Effect: prepend, append or replace decides where it merges; replace and high-risk packages ask again. Trouble: exports never carry your parameter values.",
    ),
    "autonomousGuidePackagesTitle": MessageLookupByLibrary.simpleMessage(
      "Override packages",
    ),
    "autonomousGuidePriorityBody": MessageLookupByLibrary.simpleMessage(
      "What: your rules win first (this profile\'s, then the global ones), then the chosen mode, then the subscription fallback.\nDefault: a profile follows the global default until you set its own mode.\nHow: global rules are edited on the global page; on a profile page they show read-only.\nEffect: rules only run in Custom mode — in other modes they stay dormant, never deleted.\nTrouble: a rule that seems ignored is usually dormant; check the effective mode.",
    ),
    "autonomousGuidePriorityTitle": MessageLookupByLibrary.simpleMessage(
      "Priority and inheritance",
    ),
    "autonomousGuideRulesBody": MessageLookupByLibrary.simpleMessage(
      "What: each rule matches something (domain, IP, process, port) and sends it to a target: DIRECT, REJECT, or a proxy group that really exists in this profile.\nDefault: a new rule targets the profile\'s main proxy group when one is found, otherwise DIRECT.\nHow: add, edit, reorder or switch rules off; order is priority.\nEffect: enabled rules are placed before the subscription rules.\nTrouble: a target group that does not exist cannot carry traffic — pick from the suggested groups.",
    ),
    "autonomousGuideRulesTitle": MessageLookupByLibrary.simpleMessage(
      "Your rules and targets",
    ),
    "autonomousGuideSceneBody": MessageLookupByLibrary.simpleMessage(
      "What: when the Wi-Fi name or cellular state matches, switch a group, connect, or disconnect. Default: off, and nothing is read until you enable a scene. How: add a scene, grant the Wi-Fi permission if asked. Effect: the first matching scene wins; SSIDs stay on this device and logs are redacted. Trouble: without permission the SSID is shown as unreadable, never guessed.",
    ),
    "autonomousGuideSceneTitle": MessageLookupByLibrary.simpleMessage(
      "SSID scenes",
    ),
    "autonomousGuideSubscriptionBody": MessageLookupByLibrary.simpleMessage(
      "What: switch the subscription rules off globally, per profile, or one by one. Default: all on. How: use the switches; the subscription text itself is never edited. Effect: a disabled rule simply does not run. Trouble: turning rules off can send traffic the wrong way; only do it when you are sure.",
    ),
    "autonomousGuideSubscriptionTitle": MessageLookupByLibrary.simpleMessage(
      "Subscription rules switches",
    ),
    "autonomousGuideTitle": MessageLookupByLibrary.simpleMessage(
      "Autonomous routing guide",
    ),
    "autonomousGuideToolsBody": MessageLookupByLibrary.simpleMessage(
      "What: import shows a preview first — what will be added, duplicates and unrecognised lines — and only writes after you confirm. Test-a-match judges only your-rule layer and names what it cannot decide.\nDefault: nothing is written without confirmation.\nHow: export copies rules as JSON; every change lands in history.\nEffect: restore-original clears your rules here and returns to as-authored.\nTrouble: restore is undoable from change history.",
    ),
    "autonomousGuideToolsTitle": MessageLookupByLibrary.simpleMessage(
      "Import, test, history, restore",
    ),
    "autonomousHistory": MessageLookupByLibrary.simpleMessage("Change history"),
    "autonomousImport": MessageLookupByLibrary.simpleMessage("Import rules"),
    "autonomousImportConfirm": MessageLookupByLibrary.simpleMessage(
      "Import these rules",
    ),
    "autonomousImportDuplicates": m3,
    "autonomousImportHint": MessageLookupByLibrary.simpleMessage(
      "Paste rule lines, a YAML list, or exported JSON",
    ),
    "autonomousImportPreviewTitle": MessageLookupByLibrary.simpleMessage(
      "Preview import",
    ),
    "autonomousImportRejected": m4,
    "autonomousImportWillAdd": m5,
    "autonomousImported": m6,
    "autonomousInboundAndroidOnly": MessageLookupByLibrary.simpleMessage(
      "Per-app inbound control is available on Android only on this platform.",
    ),
    "autonomousInboundDesc": MessageLookupByLibrary.simpleMessage(
      "Decides which apps may enter the proxy at all, before outbound routing applies.",
    ),
    "autonomousInboundListHint": MessageLookupByLibrary.simpleMessage(
      "One per line",
    ),
    "autonomousInboundMode": MessageLookupByLibrary.simpleMessage(
      "Which apps enter",
    ),
    "autonomousInboundModeAccept": MessageLookupByLibrary.simpleMessage(
      "Only listed enter",
    ),
    "autonomousInboundModeFollow": MessageLookupByLibrary.simpleMessage(
      "Follow per-app setting",
    ),
    "autonomousInboundModeReject": MessageLookupByLibrary.simpleMessage(
      "Listed stay out",
    ),
    "autonomousInboundPackageDesc": MessageLookupByLibrary.simpleMessage(
      "Android package names, one per line.",
    ),
    "autonomousInboundPerAppDesc": MessageLookupByLibrary.simpleMessage(
      "Choose per app whether it uses the proxy or connects directly (Android).",
    ),
    "autonomousInboundProcessDesc": MessageLookupByLibrary.simpleMessage(
      "On desktop the identity is the process name. Listed processes are routed as a whole; this is the desktop equivalent of per-app control.",
    ),
    "autonomousInboundSection": MessageLookupByLibrary.simpleMessage(
      "Inbound routing",
    ),
    "autonomousInheritedRules": MessageLookupByLibrary.simpleMessage(
      "Inherited from global (read-only)",
    ),
    "autonomousInheritedRulesDesc": MessageLookupByLibrary.simpleMessage(
      "In Custom mode, global rules run after this profile\'s own rules. Edit them on the global page.",
    ),
    "autonomousLeakFound": m7,
    "autonomousLeakReminder": MessageLookupByLibrary.simpleMessage(
      "Direct-traffic reminder",
    ),
    "autonomousLeakReminderDesc": MessageLookupByLibrary.simpleMessage(
      "Only remind when foreign traffic may go direct; never auto-fix",
    ),
    "autonomousLegacyManagedOptionsDesc": MessageLookupByLibrary.simpleMessage(
      "Presets and targets used by managed routing.",
    ),
    "autonomousLegacyNoProfile": MessageLookupByLibrary.simpleMessage(
      "Open a profile\'s autonomous routing to edit its override rules.",
    ),
    "autonomousLegacyOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "The older override rules and managed options now live here, inside autonomous routing, instead of as separate systems.",
    ),
    "autonomousLegacyOverrideRulesDesc": MessageLookupByLibrary.simpleMessage(
      "Edit this profile\'s override rules (the former override page).",
    ),
    "autonomousLegacyOverrideTitle": MessageLookupByLibrary.simpleMessage(
      "Override and managed options",
    ),
    "autonomousManagedDesc": MessageLookupByLibrary.simpleMessage(
      "China direct, everything else proxy; preview before enabling",
    ),
    "autonomousModeSection": MessageLookupByLibrary.simpleMessage(
      "Routing mode",
    ),
    "autonomousMoreSettings": MessageLookupByLibrary.simpleMessage(
      "More routing settings",
    ),
    "autonomousMoreSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "Groups, packages, subscription rules, scenes and inbound apps.",
    ),
    "autonomousMoveDown": MessageLookupByLibrary.simpleMessage("Move down"),
    "autonomousMoveUp": MessageLookupByLibrary.simpleMessage("Move up"),
    "autonomousMyRules": MessageLookupByLibrary.simpleMessage("My rules"),
    "autonomousNoGroupsHint": MessageLookupByLibrary.simpleMessage(
      "No proxy groups found in this profile yet; DIRECT and REJECT still work.",
    ),
    "autonomousNoRules": MessageLookupByLibrary.simpleMessage(
      "No rules of yours yet",
    ),
    "autonomousOriginal": MessageLookupByLibrary.simpleMessage(
      "Use as authored",
    ),
    "autonomousOriginalDesc": MessageLookupByLibrary.simpleMessage(
      "Run the subscription exactly as written; no routing is rewritten",
    ),
    "autonomousOutboundDesc": MessageLookupByLibrary.simpleMessage(
      "Decides where traffic goes after it enters: mode, your rules, subscription rules and scenes.",
    ),
    "autonomousOutboundSection": MessageLookupByLibrary.simpleMessage(
      "Outbound routing",
    ),
    "autonomousOverridePackages": MessageLookupByLibrary.simpleMessage(
      "Override packages",
    ),
    "autonomousOverridePackagesDesc": MessageLookupByLibrary.simpleMessage(
      "A package is a set of routing groups with a few settings to fill in.",
    ),
    "autonomousPackageChanges": MessageLookupByLibrary.simpleMessage(
      "What changes",
    ),
    "autonomousPackageEmpty": MessageLookupByLibrary.simpleMessage(
      "No packages yet. Import one to get started.",
    ),
    "autonomousPackageExport": MessageLookupByLibrary.simpleMessage(
      "Export as YAML",
    ),
    "autonomousPackageGlobal": MessageLookupByLibrary.simpleMessage(
      "Use in all profiles",
    ),
    "autonomousPackageGroupsCount": m8,
    "autonomousPackageHighRiskConfirm": MessageLookupByLibrary.simpleMessage(
      "This package declares script or MITM capability. It will not run scripts or MITM here, but enable it anyway?",
    ),
    "autonomousPackageImport": MessageLookupByLibrary.simpleMessage(
      "Import package",
    ),
    "autonomousPackageImportHint": MessageLookupByLibrary.simpleMessage(
      "Paste the package YAML here",
    ),
    "autonomousPackageInstall": MessageLookupByLibrary.simpleMessage(
      "Install and enable",
    ),
    "autonomousPackageInstallOnly": MessageLookupByLibrary.simpleMessage(
      "Install without enabling",
    ),
    "autonomousPackageInstalled": MessageLookupByLibrary.simpleMessage(
      "Package installed",
    ),
    "autonomousPackageInvalid": MessageLookupByLibrary.simpleMessage(
      "That YAML could not be read as a package. Check the name and groups.",
    ),
    "autonomousPackageManagedPreset": MessageLookupByLibrary.simpleMessage(
      "Managed routing preset",
    ),
    "autonomousPackageMergeAppend": MessageLookupByLibrary.simpleMessage(
      "Applies after your rules",
    ),
    "autonomousPackageMergePosition": MessageLookupByLibrary.simpleMessage(
      "Where it applies",
    ),
    "autonomousPackageMergePrepend": MessageLookupByLibrary.simpleMessage(
      "Applies before your rules",
    ),
    "autonomousPackageMergeReplace": MessageLookupByLibrary.simpleMessage(
      "Replaces subscription rules",
    ),
    "autonomousPackageNoPermissions": MessageLookupByLibrary.simpleMessage(
      "None",
    ),
    "autonomousPackageParamMissing": MessageLookupByLibrary.simpleMessage(
      "Fill in the required settings first.",
    ),
    "autonomousPackageParams": MessageLookupByLibrary.simpleMessage("Settings"),
    "autonomousPackagePermissions": MessageLookupByLibrary.simpleMessage(
      "Permissions it asks for",
    ),
    "autonomousPackagePreview": MessageLookupByLibrary.simpleMessage(
      "Import preview",
    ),
    "autonomousPackagePreviewDesc": MessageLookupByLibrary.simpleMessage(
      "Check what will change before anything is installed.",
    ),
    "autonomousPackageProfile": MessageLookupByLibrary.simpleMessage(
      "Use in this profile",
    ),
    "autonomousPackageReplaceConfirm": MessageLookupByLibrary.simpleMessage(
      "This package replaces all subscription rules. Enable it?",
    ),
    "autonomousPackageRequired": MessageLookupByLibrary.simpleMessage(
      "Required",
    ),
    "autonomousPackageVersion": m9,
    "autonomousPerProfile": MessageLookupByLibrary.simpleMessage(
      "This profile",
    ),
    "autonomousPresetGroups": MessageLookupByLibrary.simpleMessage(
      "Preset groups",
    ),
    "autonomousPresetGroupsDesc": MessageLookupByLibrary.simpleMessage(
      "Switch each preset on or off on its own.",
    ),
    "autonomousPreviewAdjust": MessageLookupByLibrary.simpleMessage(
      "Will adjust (direct-only rules -> proxy)",
    ),
    "autonomousPreviewConfirm": MessageLookupByLibrary.simpleMessage(
      "Enable managed routing",
    ),
    "autonomousPreviewTitle": MessageLookupByLibrary.simpleMessage(
      "Preview before managed routing",
    ),
    "autonomousPreviewUncertain": MessageLookupByLibrary.simpleMessage(
      "Cannot verify here (may still be adjusted)",
    ),
    "autonomousPreviewUntouched": MessageLookupByLibrary.simpleMessage(
      "Untouched (China/private/intranet direct, reject/pass)",
    ),
    "autonomousPriority": MessageLookupByLibrary.simpleMessage(
      "Priority: your rules > chosen mode > fallback",
    ),
    "autonomousProbe": MessageLookupByLibrary.simpleMessage("Test a match"),
    "autonomousProbeHint": MessageLookupByLibrary.simpleMessage(
      "Enter a domain, IP, process or port",
    ),
    "autonomousProbeLayerNote": MessageLookupByLibrary.simpleMessage(
      "Only your-rule layer is judged here; the managed and subscription layers are not decided.",
    ),
    "autonomousProbeMatched": m10,
    "autonomousProbeNoMatch": MessageLookupByLibrary.simpleMessage(
      "No user rule matches; the chosen mode and subscription decide",
    ),
    "autonomousProbeUndecidable": m11,
    "autonomousProbeUndecidedLayer": MessageLookupByLibrary.simpleMessage(
      "Not decided at this layer (needs kernel data):",
    ),
    "autonomousQuestionGlobal": MessageLookupByLibrary.simpleMessage(
      "How should the global default route?",
    ),
    "autonomousQuestionProfile": MessageLookupByLibrary.simpleMessage(
      "How should this profile route?",
    ),
    "autonomousRestoreOriginal": MessageLookupByLibrary.simpleMessage(
      "Restore original",
    ),
    "autonomousRestoreOriginalDesc": m12,
    "autonomousRouting": MessageLookupByLibrary.simpleMessage(
      "Autonomous routing",
    ),
    "autonomousRoutingDesc": MessageLookupByLibrary.simpleMessage(
      "Your subscription, your call. Original mode changes nothing; managed and custom are your deliberate choices.",
    ),
    "autonomousRuleInvalid": MessageLookupByLibrary.simpleMessage(
      "The rule is incomplete or malformed",
    ),
    "autonomousRuleNote": MessageLookupByLibrary.simpleMessage("Note"),
    "autonomousRuleOptions": MessageLookupByLibrary.simpleMessage(
      "Options (e.g. no-resolve)",
    ),
    "autonomousRuleTarget": MessageLookupByLibrary.simpleMessage("Goes to"),
    "autonomousRuleType": MessageLookupByLibrary.simpleMessage("Type"),
    "autonomousRuleValue": MessageLookupByLibrary.simpleMessage("Match value"),
    "autonomousRulesDormant": MessageLookupByLibrary.simpleMessage(
      "These rules are dormant: they only run in Custom mode. Nothing is deleted.",
    ),
    "autonomousRulesNotApplied": m13,
    "autonomousSceneActionConnect": MessageLookupByLibrary.simpleMessage(
      "Connect",
    ),
    "autonomousSceneActionDirect": MessageLookupByLibrary.simpleMessage(
      "Direct",
    ),
    "autonomousSceneActionDisconnect": MessageLookupByLibrary.simpleMessage(
      "Disconnect",
    ),
    "autonomousSceneActionKeep": MessageLookupByLibrary.simpleMessage(
      "Keep current routing",
    ),
    "autonomousSceneActionProxy": MessageLookupByLibrary.simpleMessage("Proxy"),
    "autonomousSceneActionReject": MessageLookupByLibrary.simpleMessage(
      "Block",
    ),
    "autonomousSceneActionSwitchGroup": MessageLookupByLibrary.simpleMessage(
      "Switch a group",
    ),
    "autonomousSceneAdd": MessageLookupByLibrary.simpleMessage("Add scene"),
    "autonomousSceneCellular": MessageLookupByLibrary.simpleMessage("Cellular"),
    "autonomousSceneCellularAction": MessageLookupByLibrary.simpleMessage(
      "On cellular",
    ),
    "autonomousSceneCurrentNetwork": MessageLookupByLibrary.simpleMessage(
      "Current network",
    ),
    "autonomousSceneDesc": MessageLookupByLibrary.simpleMessage(
      "Switch routing by the Wi-Fi name you are on, or on cellular.",
    ),
    "autonomousSceneEdit": MessageLookupByLibrary.simpleMessage("Edit scene"),
    "autonomousSceneEmpty": MessageLookupByLibrary.simpleMessage(
      "No scenes yet. Add one to switch routing by Wi-Fi name.",
    ),
    "autonomousSceneEnable": MessageLookupByLibrary.simpleMessage(
      "Enable Wi-Fi scenes",
    ),
    "autonomousSceneEnableDesc": MessageLookupByLibrary.simpleMessage(
      "Off by default. Nothing switches until you turn this on and add a scene.",
    ),
    "autonomousSceneExcludeSsids": MessageLookupByLibrary.simpleMessage(
      "Excluded Wi-Fi names",
    ),
    "autonomousSceneInvalid": MessageLookupByLibrary.simpleMessage(
      "Give the scene a name and at least one Wi-Fi name.",
    ),
    "autonomousSceneName": MessageLookupByLibrary.simpleMessage("Scene name"),
    "autonomousSceneOffline": MessageLookupByLibrary.simpleMessage(
      "Offline / unknown",
    ),
    "autonomousSceneOnCellular": MessageLookupByLibrary.simpleMessage(
      "Also match on cellular",
    ),
    "autonomousScenePermission": MessageLookupByLibrary.simpleMessage(
      "Reading the current Wi-Fi name needs location / Wi-Fi permission on many systems. If permission is denied, scenes simply do not switch.",
    ),
    "autonomousScenePermissionDenied": MessageLookupByLibrary.simpleMessage(
      "Wi-Fi name cannot be read (permission denied or unavailable). Wi-Fi scenes will not switch; cellular scenes still work.",
    ),
    "autonomousScenePlatformNote": MessageLookupByLibrary.simpleMessage(
      "Platform differences: Android and iOS gate the Wi-Fi name behind location permission; desktop systems may not expose it at all. When the name cannot be read, routing stays as it is.",
    ),
    "autonomousSceneRequestPermission": MessageLookupByLibrary.simpleMessage(
      "Allow reading Wi-Fi name",
    ),
    "autonomousSceneSsidHint": MessageLookupByLibrary.simpleMessage(
      "One name per line",
    ),
    "autonomousSceneSsids": MessageLookupByLibrary.simpleMessage(
      "Wi-Fi names (SSID)",
    ),
    "autonomousSceneTargetGroup": MessageLookupByLibrary.simpleMessage(
      "Group to switch",
    ),
    "autonomousSceneTargetMember": MessageLookupByLibrary.simpleMessage(
      "Member to select (optional)",
    ),
    "autonomousSceneTitle": MessageLookupByLibrary.simpleMessage(
      "Wi-Fi scenes (SSID)",
    ),
    "autonomousSceneWifi": MessageLookupByLibrary.simpleMessage(
      "Wi-Fi network",
    ),
    "autonomousSceneWifiAction": MessageLookupByLibrary.simpleMessage(
      "On a matching Wi-Fi",
    ),
    "autonomousSearchDesc": MessageLookupByLibrary.simpleMessage(
      "Managed routing, custom rules or the original subscription — your call",
    ),
    "autonomousSelectedEffectiveHint": MessageLookupByLibrary.simpleMessage(
      "Takes effect as soon as you pick it. No saving needed.",
    ),
    "autonomousSubscriptionRuleDisabled": MessageLookupByLibrary.simpleMessage(
      "Disabled by you",
    ),
    "autonomousSubscriptionRules": MessageLookupByLibrary.simpleMessage(
      "Subscription rules",
    ),
    "autonomousSubscriptionRulesCount": m14,
    "autonomousSubscriptionRulesDesc": MessageLookupByLibrary.simpleMessage(
      "The subscription\'s own rules, read-only here. You can switch them off as a whole or one by one.",
    ),
    "autonomousSubscriptionRulesEmpty": MessageLookupByLibrary.simpleMessage(
      "No subscription rules were read for this profile yet.",
    ),
    "autonomousSubscriptionRulesEnable": MessageLookupByLibrary.simpleMessage(
      "Use subscription rules in this profile",
    ),
    "autonomousSubscriptionRulesEnableDesc":
        MessageLookupByLibrary.simpleMessage(
          "Off means this profile skips the subscription\'s rules; your own rules still apply.",
        ),
    "autonomousSubscriptionRulesErrorHint":
        MessageLookupByLibrary.simpleMessage(
          "Only disable a single rule when it clearly sends traffic the wrong way. If unsure, leave it on.",
        ),
    "autonomousSubscriptionRulesGlobalDisable":
        MessageLookupByLibrary.simpleMessage(
          "Disable subscription rules globally",
        ),
    "autonomousSubscriptionRulesGlobalDisableDesc":
        MessageLookupByLibrary.simpleMessage(
          "On means every profile skips subscription rules, whatever each profile says.",
        ),
    "autonomousSubscriptionRulesReadOnly": MessageLookupByLibrary.simpleMessage(
      "The subscription text is never edited. Disabling is only a local layer you can undo.",
    ),
    "autonomousToolsCategory": MessageLookupByLibrary.simpleMessage("Tools"),
    "autonomousToolsCategoryDesc": MessageLookupByLibrary.simpleMessage(
      "Try a target, see change history, import or export rules.",
    ),
    "autonomousUndo": MessageLookupByLibrary.simpleMessage(
      "Undo to before this",
    ),
    "back": MessageLookupByLibrary.simpleMessage("Back"),
    "backgroundWatermark": MessageLookupByLibrary.simpleMessage(
      "Background Watermark",
    ),
    "backgroundWatermarkDesc": MessageLookupByLibrary.simpleMessage(
      "Show the guardian line-art watermark at the lower-right of each station page.",
    ),
    "backup": MessageLookupByLibrary.simpleMessage("Backup"),
    "backupAndRecovery": MessageLookupByLibrary.simpleMessage(
      "Backup & Restore",
    ),
    "backupAndRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "Sync data via WebDAV or locally",
    ),
    "backupEnableAnyway": MessageLookupByLibrary.simpleMessage("Enable Anyway"),
    "backupEncryptedTip": MessageLookupByLibrary.simpleMessage(
      "Backup encrypted with AES-256",
    ),
    "backupExportAnyway": MessageLookupByLibrary.simpleMessage("Export Anyway"),
    "backupPassword": MessageLookupByLibrary.simpleMessage("Backup Password"),
    "backupPasswordDesc": MessageLookupByLibrary.simpleMessage(
      "AES-256 encrypted; blank for none",
    ),
    "backupPasswordRequired": MessageLookupByLibrary.simpleMessage(
      "This backup is encrypted, please enter the password",
    ),
    "backupPasswordTip": MessageLookupByLibrary.simpleMessage(
      "At least 12 characters; only English letters, digits and symbols are supported",
    ),
    "backupPasswordTooShort": MessageLookupByLibrary.simpleMessage(
      "Use at least 12 characters for the backup password, or leave it blank for no encryption.",
    ),
    "backupPasswordWrong": MessageLookupByLibrary.simpleMessage(
      "Incorrect backup password. Check the password and try again; without the password set when the backup was created, it cannot be restored.",
    ),
    "backupSuccess": MessageLookupByLibrary.simpleMessage("Backup Successful"),
    "backupUnencryptedLocalWarning": MessageLookupByLibrary.simpleMessage(
      "No backup password is set, so this backup file will not be encrypted. The backup contains your subscription URLs and account credentials — anyone who can read the file can read them. If the file may leave this device or be stored somewhere not fully trusted, cancel and set a backup password first.",
    ),
    "backupUnencryptedTip": MessageLookupByLibrary.simpleMessage(
      "This backup was not encrypted (no backup password set)",
    ),
    "backupUnencryptedTitle": MessageLookupByLibrary.simpleMessage(
      "Unencrypted Backup",
    ),
    "backupUnencryptedWarning": MessageLookupByLibrary.simpleMessage(
      "No backup password is set, so this backup will be sent without encryption. The backup contains your subscription URLs and account credentials — anyone able to read the file on the server can read them. If the storage is not fully trusted, cancel and set a backup password first.",
    ),
    "backupUploadAnyway": MessageLookupByLibrary.simpleMessage("Upload Anyway"),
    "basicConfig": MessageLookupByLibrary.simpleMessage("Core Configuration"),
    "basicConfigDesc": MessageLookupByLibrary.simpleMessage(
      "Global core settings",
    ),
    "batteryOptimization": MessageLookupByLibrary.simpleMessage(
      "Battery Optimization",
    ),
    "batteryOptimizationDesc": MessageLookupByLibrary.simpleMessage(
      "Request battery optimization whitelist",
    ),
    "bind": MessageLookupByLibrary.simpleMessage("Bind"),
    "blacklist": MessageLookupByLibrary.simpleMessage("Blacklist"),
    "blacklistMode": MessageLookupByLibrary.simpleMessage("Blacklist Mode"),
    "blockComment": MessageLookupByLibrary.simpleMessage("Comment"),
    "blockConnection": MessageLookupByLibrary.simpleMessage("Block connection"),
    "bpf2socksGuideNotes": MessageLookupByLibrary.simpleMessage(
      "BPF programs are detached when the proxy stops; the watchdog sweeps leftovers after a crash. The core own traffic is skipped by mark, exactly like the other root modes. This mode and VPN mode never run together.",
    ),
    "bpf2socksGuidePrereq": MessageLookupByLibrary.simpleMessage(
      "A rooted device with superuser rights granted to this app, and a kernel with eBPF enabled (the mode picker greys this mode out and says why when eBPF is missing).",
    ),
    "bpf2socksGuideScenes": MessageLookupByLibrary.simpleMessage(
      "The leanest capture path: eBPF programs on the interfaces hand traffic straight to the core SOCKS5 port, with no TUN device and no iptables chains. Pick it for the lowest overhead on kernels that support it.",
    ),
    "bpf2socksGuideSteps": MessageLookupByLibrary.simpleMessage(
      "1. Open Settings and set Run Mode to BPF2SOCKS (Root).\n2. Go back and start the proxy as usual; grant the superuser prompt if one appears.\n3. To switch away, stop the proxy first, then pick another mode and start again.",
    ),
    "bpf2socksGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "The option is greyed out: your kernel does not expose eBPF — use TPROXY or TUN (Root) instead; there is no app-side fix.\nLoader fails at start: check the app log; some vendor kernels restrict BPF loading even with root.\nTraffic from one interface is not captured: tethering interfaces appear and disappear; the watchdog re-attaches on changes — toggle the watchdog setting if it was off.",
    ),
    "builtIn": MessageLookupByLibrary.simpleMessage("Built-in"),
    "builtInManagedMode": MessageLookupByLibrary.simpleMessage("Built-in mode"),
    "builtInScript": MessageLookupByLibrary.simpleMessage("Built-in script"),
    "bundleAddUrl": MessageLookupByLibrary.simpleMessage("Subscription link"),
    "bundleAddUrlDesc": MessageLookupByLibrary.simpleMessage(
      "Import as a new subscription and add it",
    ),
    "bundleCheckFailed": MessageLookupByLibrary.simpleMessage(
      "Bundle check failed",
    ),
    "bundleCollapse": MessageLookupByLibrary.simpleMessage("Collapse members"),
    "bundleCollapseDesc": MessageLookupByLibrary.simpleMessage(
      "When enabled, only merged subscription info is shown in the list; tap the bottom-right corner of the card to expand or collapse",
    ),
    "bundleDedupTip": MessageLookupByLibrary.simpleMessage(
      "Identical nodes are kept once, earlier members first",
    ),
    "bundleDroppedDesc": m15,
    "bundleExpand": MessageLookupByLibrary.simpleMessage("Expand"),
    "bundleFailures": m16,
    "bundleMemberFailed": m17,
    "bundleMemberLimit": m18,
    "bundleMembers": MessageLookupByLibrary.simpleMessage("Members"),
    "bundleMembersDesc": MessageLookupByLibrary.simpleMessage(
      "Tap to change the node prefix, drag to reorder",
    ),
    "bundleNoMembers": MessageLookupByLibrary.simpleMessage(
      "Add at least one member",
    ),
    "bundlePendingImport": MessageLookupByLibrary.simpleMessage(
      "Pending import",
    ),
    "bundleProxies": m19,
    "bundleReportDesc": m20,
    "bundleSummary": m21,
    "bundleVerified": MessageLookupByLibrary.simpleMessage("Bundle verified"),
    "bundledRuleSetsRestored": MessageLookupByLibrary.simpleMessage(
      "Some bundled rule files did not match the signed bundle — their contents differed from the verified copy inside the bundle, possibly due to file corruption or tampering — so they were restored from the bundle, and the unverified copies were NOT used. Nothing needs to be done: this protection is automatic. If it keeps happening, reinstall the app from the official release.",
    ),
    "bypassDomain": MessageLookupByLibrary.simpleMessage("Bypass Domain"),
    "bypassDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Active only when System Proxy is on",
    ),
    "bypassDomainEmptyDesc": MessageLookupByLibrary.simpleMessage(
      "No bypass domains. Matching hosts will go through the system proxy. Tap below to restore the built-in defaults, or add your own with +.",
    ),
    "bypassDomainGuideBody": MessageLookupByLibrary.simpleMessage(
      "Hosts listed here skip the system proxy and connect directly; this only applies while System Proxy is on. The built-in defaults cover localhost and private LAN ranges so local services keep working. Use * as a wildcard, e.g. *.example.com. Clearing the list is respected and never refilled automatically; use Restore defaults to bring the built-in list back.",
    ),
    "bypassPrivateRoute": MessageLookupByLibrary.simpleMessage(
      "Bypass Private Network",
    ),
    "bypassPrivateRouteDesc": MessageLookupByLibrary.simpleMessage(
      "Automatically bypass private network IP addresses",
    ),
    "cacheAlgorithm": MessageLookupByLibrary.simpleMessage("Cache Algorithm"),
    "cacheAlgorithmArcDesc": MessageLookupByLibrary.simpleMessage(
      "Adaptive cache that balances recent and frequently used entries.",
    ),
    "cacheAlgorithmLruDesc": MessageLookupByLibrary.simpleMessage(
      "Evicts the least recently used entries first.",
    ),
    "cacheCorrupt": MessageLookupByLibrary.simpleMessage(
      "Cache corrupted. Clear it?",
    ),
    "cameraPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "Camera permission is off. Allow camera access for this app in system settings, then try scanning again.",
    ),
    "cameraPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "Camera permission is required to scan QR codes. Please grant it in settings.",
    ),
    "cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "cancelFilterSystemApp": MessageLookupByLibrary.simpleMessage(
      "Show System Apps",
    ),
    "cancelSelectAll": MessageLookupByLibrary.simpleMessage("Deselect All"),
    "categoryAi": MessageLookupByLibrary.simpleMessage("AI"),
    "categoryAll": MessageLookupByLibrary.simpleMessage("All"),
    "categoryChina": MessageLookupByLibrary.simpleMessage("China Direct"),
    "categoryCrypto": MessageLookupByLibrary.simpleMessage("Crypto"),
    "categoryDeveloper": MessageLookupByLibrary.simpleMessage("Developer"),
    "categoryGaming": MessageLookupByLibrary.simpleMessage("Gaming Center"),
    "categorySocial": MessageLookupByLibrary.simpleMessage("Social Platforms"),
    "categoryStreaming": MessageLookupByLibrary.simpleMessage("Streaming"),
    "chainAddExit": MessageLookupByLibrary.simpleMessage("Add exit"),
    "chainAttention": MessageLookupByLibrary.simpleMessage(
      "Chain settings need attention",
    ),
    "chainBadge": MessageLookupByLibrary.simpleMessage("Chain"),
    "chainChooseOtherProfile": MessageLookupByLibrary.simpleMessage(
      "Choose another profile",
    ),
    "chainChooseTarget": MessageLookupByLibrary.simpleMessage(
      "Choose a proxy or group",
    ),
    "chainCoreInternal": MessageLookupByLibrary.simpleMessage("Core internal"),
    "chainDiagnosis": MessageLookupByLibrary.simpleMessage("Chain diagnosis"),
    "chainEnable": MessageLookupByLibrary.simpleMessage("Enable"),
    "chainEnableDesc": MessageLookupByLibrary.simpleMessage(
      "True chained proxy, entry to exit",
    ),
    "chainEntry": MessageLookupByLibrary.simpleMessage("Entry"),
    "chainExit": MessageLookupByLibrary.simpleMessage("Exit"),
    "chainExitProfile": MessageLookupByLibrary.simpleMessage("Exit profile"),
    "chainExitScriptHint": MessageLookupByLibrary.simpleMessage(
      "Please do not enable a script on the exit profile.",
    ),
    "chainForm": MessageLookupByLibrary.simpleMessage("Chain form"),
    "chainFormDirect": MessageLookupByLibrary.simpleMessage(
      "Direct (entry → exit)",
    ),
    "chainFormUnsupported": MessageLookupByLibrary.simpleMessage(
      "Unsupported (self-built Cloudflare front → WireGuard/IPv6 exit)",
    ),
    "chainFormWarpRelay": MessageLookupByLibrary.simpleMessage(
      "Translation relay (entry → WARP relay → exit)",
    ),
    "chainIssueIncomplete": MessageLookupByLibrary.simpleMessage(
      "Choose both an entry and an exit before enabling the chain.",
    ),
    "chainIssueOtherProfile": MessageLookupByLibrary.simpleMessage(
      "Choose the exit from a different profile.",
    ),
    "chainIssueSameNode": MessageLookupByLibrary.simpleMessage(
      "Entry and exit cannot be the same proxy or group.",
    ),
    "chainIssueUnavailable": MessageLookupByLibrary.simpleMessage(
      "A selected proxy, group, or profile is unavailable. Choose again.",
    ),
    "chainLivePaths": MessageLookupByLibrary.simpleMessage("Live paths"),
    "chainLocalDevice": MessageLookupByLibrary.simpleMessage("This device"),
    "chainNoActive": MessageLookupByLibrary.simpleMessage(
      "No active connections",
    ),
    "chainNoEntry": MessageLookupByLibrary.simpleMessage("No entry choices"),
    "chainNoEntryDesc": MessageLookupByLibrary.simpleMessage(
      "The current profile has no available proxies or groups.",
    ),
    "chainNoExitChoices": MessageLookupByLibrary.simpleMessage(
      "No exit choices",
    ),
    "chainNoExitChoicesDesc": MessageLookupByLibrary.simpleMessage(
      "The selected profile has no available proxies or groups.",
    ),
    "chainNoExits": MessageLookupByLibrary.simpleMessage(
      "This profile has no available exits.",
    ),
    "chainNoOtherProfiles": MessageLookupByLibrary.simpleMessage(
      "No other profiles",
    ),
    "chainNoOtherProfilesDesc": MessageLookupByLibrary.simpleMessage(
      "Exit must come from another profile",
    ),
    "chainNoRecent": MessageLookupByLibrary.simpleMessage("No records yet"),
    "chainNotInProfile": MessageLookupByLibrary.simpleMessage(
      "not found in this profile",
    ),
    "chainNotInSelectedProfile": MessageLookupByLibrary.simpleMessage(
      "not found in the selected profile",
    ),
    "chainPath": MessageLookupByLibrary.simpleMessage("Chain Path"),
    "chainPathUnknown": MessageLookupByLibrary.simpleMessage("Path unknown"),
    "chainPublicNat64": MessageLookupByLibrary.simpleMessage(
      "IPv4 via public NAT64 gateways",
    ),
    "chainPublicNat64Desc": MessageLookupByLibrary.simpleMessage(
      "Off by default. When a pure-IPv6 chain exit has no NAT64 of its own, turning this on sends IPv4 destinations through third-party public NAT64 gateways (nat64.net and others), still entirely via the chain exit; the gateway can see the destination IPv4 address and the exit IPv6 address and may keep logs. Leave it off if that matters; IPv4 destinations then stay unreachable.",
    ),
    "chainRecentRecords": MessageLookupByLibrary.simpleMessage(
      "Recent records",
    ),
    "chainSettingsLoadFailed": MessageLookupByLibrary.simpleMessage(
      "The saved chain settings could not be read (the stored data may be corrupted), so chain landing is NOT in effect. What to do: reselect the entry and exit in the chain settings, or clear the chain settings and try again.",
    ),
    "chainStaleEntry": MessageLookupByLibrary.simpleMessage(
      "The group or node chosen as the chain entry is no longer in the current profile. Please reselect the entry in the chain settings.",
    ),
    "chainStaleExitProfile": MessageLookupByLibrary.simpleMessage(
      "The profile chosen as the chain exit no longer exists. Please reselect the exit profile in the chain settings.",
    ),
    "chainStaleExitSameProfile": MessageLookupByLibrary.simpleMessage(
      "The chain exit must be chosen from another profile. Please reselect the exit in the chain settings.",
    ),
    "chainStaleExitTarget": MessageLookupByLibrary.simpleMessage(
      "The group or node chosen as the chain exit is no longer in the exit profile. Please reselect the exit in the chain settings.",
    ),
    "chainTarget": MessageLookupByLibrary.simpleMessage("Target"),
    "chainTargetGroup": MessageLookupByLibrary.simpleMessage("Group"),
    "chainTargetProxy": MessageLookupByLibrary.simpleMessage("Proxy"),
    "chainTitle": MessageLookupByLibrary.simpleMessage("Chain"),
    "chainUpdatedAt": m22,
    "chainUserTraffic": MessageLookupByLibrary.simpleMessage("User traffic"),
    "chainWarnCfEntryWgUnsupported": MessageLookupByLibrary.simpleMessage(
      "Unsupported: self-built Cloudflare front + WireGuard/IPv6 exit. Cloudflare entries do not forward UDP, so the handshake cannot pass; the chain fell back to direct and may not connect. Use an airport / native-UDP entry as the front, or pair the Cloudflare front with a TCP exit.",
    ),
    "chainWarnEntryTcpOnly": MessageLookupByLibrary.simpleMessage(
      "TCP entry with a UDP exit: WARP relay enabled automatically. If the entry is a self-built Cloudflare front, pairing it with a WireGuard/IPv6 exit is unsupported (Cloudflare entries do not forward UDP); use an airport / native-UDP entry, or pair the Cloudflare front with a TCP exit.",
    ),
    "chainWarnIpv6OnlyOff": MessageLookupByLibrary.simpleMessage(
      "This combination cannot work yet: the exit is an IPv6-only tunnel, but the global IPv6 switch is off, so its server address cannot even resolve. Turn IPv6 on in settings first. Once on, IPv6 traffic uses the exit and IPv4 traffic is translated by NAT64 on the exit side, staying on the chain exit; if the exit network offers no NAT64, IPv4 destinations will be unreachable.",
    ),
    "chainWarnWarpRelayFailed": MessageLookupByLibrary.simpleMessage(
      "WARP relay registration failed; the chain fell back to direct and may not connect. If the entry is a self-built Cloudflare front, pairing it with a WireGuard/IPv6 exit is unsupported (Cloudflare entries do not forward UDP). Use an airport / native-UDP entry, or pair the Cloudflare front with a TCP exit; tap to retry manually — there is no automatic periodic retry.",
    ),
    "chainWarnWgNoUdp": MessageLookupByLibrary.simpleMessage(
      "This combination cannot work: the exit is WireGuard, which needs the entry to relay UDP, but the selected entry is TCP-only (such as Reality, AnyTLS, or a ws/xhttp transport). Pick a UDP-capable entry (Hysteria2, TUIC, or a node with UDP enabled).",
    ),
    "chainWarnWgUdpUnknown": MessageLookupByLibrary.simpleMessage(
      "Note: the exit is WireGuard, which needs the entry to relay UDP. Whether the selected entry relays UDP cannot be told from its config; if the exit times out, switch to a Hysteria2/TUIC entry or one with UDP enabled.",
    ),
    "chainWarpRelayRegisterFailed": MessageLookupByLibrary.simpleMessage(
      "WARP relay registration failed; fell back to direct, may not connect. If the entry is a self-built Cloudflare front, this combination is unsupported",
    ),
    "changeRoutingModeDesc": MessageLookupByLibrary.simpleMessage(
      "Global or direct mode pauses the system explicit direct exceptions (China direct, LAN direct). Interception options (privacy, WebRTC block, ad block) keep working in the new mode. Choices are kept and the exceptions resume in rule mode.",
    ),
    "changeRoutingModeTitle": MessageLookupByLibrary.simpleMessage(
      "Change routing mode?",
    ),
    "chasingDots": MessageLookupByLibrary.simpleMessage("Chasing Dots"),
    "checkError": MessageLookupByLibrary.simpleMessage("Check Failed"),
    "checkFailed": MessageLookupByLibrary.simpleMessage(
      "The check could not be completed. The network or the current outbound may be unavailable; wait a moment and try again.",
    ),
    "checkOrAddProfile": MessageLookupByLibrary.simpleMessage(
      "Please add a profile first",
    ),
    "checkUpdate": MessageLookupByLibrary.simpleMessage("Check for Updates"),
    "checkUpdateError": MessageLookupByLibrary.simpleMessage(
      "Already on the latest version",
    ),
    "checkUpdateFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t check for updates. Check your network connection and try again.",
    ),
    "checkUrlTip": MessageLookupByLibrary.simpleMessage(
      "Please check that the URL is correct",
    ),
    "checkedAgo": m23,
    "checking": MessageLookupByLibrary.simpleMessage("Checking..."),
    "chooseFront": MessageLookupByLibrary.simpleMessage(
      "Choose a node or group",
    ),
    "circle": MessageLookupByLibrary.simpleMessage("Circle"),
    "clear": MessageLookupByLibrary.simpleMessage("Clear"),
    "clearCache": MessageLookupByLibrary.simpleMessage("Clear cache"),
    "clearCacheDesc": MessageLookupByLibrary.simpleMessage(
      "Clear FakeIP and DNS cache?",
    ),
    "clearCacheTitle": MessageLookupByLibrary.simpleMessage("Clear Cache"),
    "clearData": MessageLookupByLibrary.simpleMessage("Clear app settings"),
    "clearDataDone": MessageLookupByLibrary.simpleMessage(
      "App settings cleared (subscription files kept)",
    ),
    "clearDataTipDesc": MessageLookupByLibrary.simpleMessage(
      "This resets all app settings to their defaults. Subscriptions, scripts and nodes are kept. Continue?",
    ),
    "clearDataTipTitle": MessageLookupByLibrary.simpleMessage(
      "Dangerous Operation",
    ),
    "clearDelayHistory": MessageLookupByLibrary.simpleMessage("Clear History"),
    "clearDelayHistoryTip": MessageLookupByLibrary.simpleMessage(
      "Delete all recorded delay history on this device? This cannot be undone.",
    ),
    "clearFilter": MessageLookupByLibrary.simpleMessage("Clear filters"),
    "clipboard": MessageLookupByLibrary.simpleMessage("Clipboard"),
    "clipboardDesc": MessageLookupByLibrary.simpleMessage(
      "Get profile link from clipboard",
    ),
    "clipboardExport": MessageLookupByLibrary.simpleMessage(
      "Export to Clipboard",
    ),
    "clipboardImport": MessageLookupByLibrary.simpleMessage(
      "Import from Clipboard",
    ),
    "clipboardReadFailed": MessageLookupByLibrary.simpleMessage(
      "Reading the clipboard failed. Expand the original message below to view or copy it.",
    ),
    "close": MessageLookupByLibrary.simpleMessage("Close"),
    "closeAll": MessageLookupByLibrary.simpleMessage("Close All"),
    "cloudflareTerms": MessageLookupByLibrary.simpleMessage(
      "the Cloudflare Terms of Service",
    ),
    "coexistAttention": MessageLookupByLibrary.simpleMessage("Needs attention"),
    "coexistExitDns": MessageLookupByLibrary.simpleMessage("Exit DNS"),
    "coexistExitDnsDesc": MessageLookupByLibrary.simpleMessage(
      "With an exit node chosen, name resolution follows the exit so answers match where traffic leaves.",
    ),
    "coexistMagicDnsDesc": MessageLookupByLibrary.simpleMessage(
      "Device names resolve through the tailnet resolver.",
    ),
    "coexistOff": MessageLookupByLibrary.simpleMessage("Off / not applicable"),
    "coexistOk": MessageLookupByLibrary.simpleMessage("In effect"),
    "coexistPacBypass": MessageLookupByLibrary.simpleMessage(
      "System-proxy bypass",
    ),
    "coexistPacBypassDesc": MessageLookupByLibrary.simpleMessage(
      "While the group network is on, its name (*.ts.net) and ranges (100.64.0.0/10, fd7a:115c:a1e0::/48) are added to the system-proxy bypass automatically; your own list is kept and restored when it is off.",
    ),
    "coexistTailnetRoute": MessageLookupByLibrary.simpleMessage(
      "Tailnet route",
    ),
    "coexistTailnetRouteDesc": MessageLookupByLibrary.simpleMessage(
      "Tailnet addresses go to the built-in entry, not the proxy node.",
    ),
    "coexistTunExclude": MessageLookupByLibrary.simpleMessage("TUN capture"),
    "coexistTunExcludeDesc": MessageLookupByLibrary.simpleMessage(
      "With TUN on, tailnet space is pulled in and routed to the entry; with TUN off, other apps may not reach tailnet addresses.",
    ),
    "coexistenceTitle": MessageLookupByLibrary.simpleMessage(
      "Coexistence check",
    ),
    "collapse": MessageLookupByLibrary.simpleMessage("Collapse"),
    "color": MessageLookupByLibrary.simpleMessage("Color"),
    "colorSchemes": MessageLookupByLibrary.simpleMessage("Color Schemes"),
    "columns": MessageLookupByLibrary.simpleMessage("Columns"),
    "compatible": MessageLookupByLibrary.simpleMessage("Compatible Mode"),
    "compatibleDesc": MessageLookupByLibrary.simpleMessage(
      "Enabling this mode may limit some features, but provides full Clash support",
    ),
    "concurrencyLimit": MessageLookupByLibrary.simpleMessage(
      "Concurrency Limit",
    ),
    "concurrencyLimitDesc": MessageLookupByLibrary.simpleMessage(
      "Maximum concurrent delay tests",
    ),
    "configProtectionFailed": MessageLookupByLibrary.simpleMessage(
      "Your credentials could not be encrypted for storage, so the configuration was not saved. The previously saved configuration is unchanged. Check that the system secure storage (keychain) is available, then try again.",
    ),
    "configRollbackNotice": MessageLookupByLibrary.simpleMessage(
      "The new configuration could not take effect, so the previous working configuration was kept",
    ),
    "confirm": MessageLookupByLibrary.simpleMessage("Confirm"),
    "congestionController": MessageLookupByLibrary.simpleMessage(
      "Congestion Controller",
    ),
    "connection": MessageLookupByLibrary.simpleMessage("Active"),
    "connectionCloseFailed": MessageLookupByLibrary.simpleMessage(
      "Failed to close the connection. Please retry.",
    ),
    "connections": MessageLookupByLibrary.simpleMessage("Connections"),
    "connectionsActive": MessageLookupByLibrary.simpleMessage("Active"),
    "connectionsClosed": MessageLookupByLibrary.simpleMessage("Closed"),
    "connectionsDesc": MessageLookupByLibrary.simpleMessage(
      "View active and closed connections",
    ),
    "connectionsSort": MessageLookupByLibrary.simpleMessage("Connections Sort"),
    "connectionsSortDefaultDesc": MessageLookupByLibrary.simpleMessage(
      "Newest connections first.",
    ),
    "connectionsSortRealTimeSpeedDesc": MessageLookupByLibrary.simpleMessage(
      "Fastest connections first, by current speed.",
    ),
    "connectionsSortTotalTrafficDesc": MessageLookupByLibrary.simpleMessage(
      "Connections with the most total traffic first.",
    ),
    "connectivity": MessageLookupByLibrary.simpleMessage("Connectivity:"),
    "connectivityAllReachable": MessageLookupByLibrary.simpleMessage(
      "All reachable",
    ),
    "connectivityDomesticTargets": MessageLookupByLibrary.simpleMessage(
      "Domestic checks",
    ),
    "connectivityExitTargets": MessageLookupByLibrary.simpleMessage(
      "Exit checks",
    ),
    "connectivityFailedRemedy": MessageLookupByLibrary.simpleMessage(
      "Could not connect — check the network and proxy state, make sure the core is running, then retry",
    ),
    "connectivityNoneReachable": MessageLookupByLibrary.simpleMessage(
      "None reachable",
    ),
    "connectivityNotTested": MessageLookupByLibrary.simpleMessage(
      "Not tested yet",
    ),
    "connectivityPartiallyReachable": MessageLookupByLibrary.simpleMessage(
      "Partially reachable",
    ),
    "connectivityTest": MessageLookupByLibrary.simpleMessage(
      "Connectivity test",
    ),
    "connectivityTestDesc": MessageLookupByLibrary.simpleMessage(
      "Check whether this node\'s route is working",
    ),
    "connectivityTesting": MessageLookupByLibrary.simpleMessage("Testing…"),
    "connectivityTimeoutRemedy": MessageLookupByLibrary.simpleMessage(
      "Timed out — check that the current exit node works, or switch nodes and retry",
    ),
    "connectivityUnreachable": MessageLookupByLibrary.simpleMessage(
      "Unreachable",
    ),
    "contactMe": MessageLookupByLibrary.simpleMessage("Contact Me"),
    "content": MessageLookupByLibrary.simpleMessage("Content"),
    "contentScheme": MessageLookupByLibrary.simpleMessage("Content"),
    "continent": MessageLookupByLibrary.simpleMessage("Continent"),
    "controlSecret": MessageLookupByLibrary.simpleMessage("Control Secret"),
    "controlSecretDesc": MessageLookupByLibrary.simpleMessage(
      "RESTful API access password",
    ),
    "converterConverting": MessageLookupByLibrary.simpleMessage("Converting…"),
    "converterDesc": MessageLookupByLibrary.simpleMessage(
      "Convert subscriptions into ready-to-use configs right on this device — no account, no token, no server in between.",
    ),
    "converterDescShort": MessageLookupByLibrary.simpleMessage(
      "Convert subscriptions on this device",
    ),
    "converterErrFetchFailed": MessageLookupByLibrary.simpleMessage(
      "The subscription address could not be opened. Check the network connection and the address, then try again.",
    ),
    "converterErrNoNodes": MessageLookupByLibrary.simpleMessage(
      "No usable nodes were found. Check that the sources are valid subscriptions and that the links are complete.",
    ),
    "converterErrSourcesRequired": MessageLookupByLibrary.simpleMessage(
      "Add at least one subscription source.",
    ),
    "converterErrTooBig": MessageLookupByLibrary.simpleMessage(
      "The subscription content is too large to convert on this device (limits: 32 MB per source, 64 MB in total). Remove some sources and try again.",
    ),
    "converterErrTooManyNodes": MessageLookupByLibrary.simpleMessage(
      "Too many nodes (over 20,000). Split the sources and convert them separately.",
    ),
    "converterErrUnrecognized": MessageLookupByLibrary.simpleMessage(
      "This content could not be recognized as a subscription. Paste a subscription link, a Clash or sing-box document, or node links.",
    ),
    "converterExpireLabel": MessageLookupByLibrary.simpleMessage(
      "Expiry date (optional)",
    ),
    "converterGuideChainBody": MessageLookupByLibrary.simpleMessage(
      "Earlier converter setups built chained configs (entry subscription → exit subscription) on a server. In this app, chaining is a native feature instead: import the subscriptions normally, then set up the chain in the app\'s chain settings — the landing group, entry and exit are chosen there and applied by the core directly. Converted subscriptions work with chains exactly like any other subscription.",
    ),
    "converterGuideChainTitle": MessageLookupByLibrary.simpleMessage(
      "About chains",
    ),
    "converterGuideDataBody": MessageLookupByLibrary.simpleMessage(
      "Everything happens on this device. The sources you paste, the nodes they contain and the converted config never leave the device, except for one thing: fetching your own subscription addresses, which is the same request any subscription update makes. No account, no token and no third-party service is involved, and nothing about your subscriptions is sent to the developer. The imported subscription stores its sources on the device so updates can re-convert locally; delete the subscription and its sources go with it.",
    ),
    "converterGuideDataTitle": MessageLookupByLibrary.simpleMessage(
      "Privacy & your data",
    ),
    "converterGuideErrorsBody": MessageLookupByLibrary.simpleMessage(
      "No usable nodes: every source failed to produce a node — the links may be incomplete, the subscriptions empty or expired, or in a format the converter does not read. Try opening a source link in a browser to check it answers.\\nAddress could not be opened: the device could not fetch a subscription at all. Check the network (the app fetches through the same guarded path as subscription downloads) and the address itself.\\nA source that answers with an error page is skipped after several tries with different client identities; if at least one source yields nodes, the conversion still succeeds with those.\\nConverted config rejected by the app: report the source to its provider — the converter only emits configs in the standard layout, so a rejection usually means the source itself was malformed.",
    ),
    "converterGuideErrorsTitle": MessageLookupByLibrary.simpleMessage(
      "When something goes wrong",
    ),
    "converterGuideImportBody": MessageLookupByLibrary.simpleMessage(
      "Fill in the sources — subscription links or individual node links, one per line (the | separator also works). Several sources merge into a single config. Or tap “Use an existing subscription” to start from a subscription already in the app. Give it a name if you like, then tap Convert & import. Supported inputs: subscription URLs (Clash YAML, sing-box JSON, base64 lists and proxy-provider documents are all detected automatically) and direct node links (Shadowsocks, VMess, VLESS, Trojan, Hysteria2, TUIC, AnyTLS and HTTP(S) proxy endpoints). The converted config carries the standard layout: region groups that pick automatically, service groups, the rule sets, and the default proxy leading with automatic selection.",
    ),
    "converterGuideImportTitle": MessageLookupByLibrary.simpleMessage(
      "Convert & import",
    ),
    "converterGuideRemovedBody": MessageLookupByLibrary.simpleMessage(
      "Earlier versions of this app could deploy the converter into your own Cloudflare account (one-click deploy). That option has been removed: conversion now runs entirely on this device — no account, no token, and nothing is sent anywhere except fetching your own subscriptions. If you deployed a converter with an earlier version, it keeps running in your own Cloudflare account and this app no longer connects to it. You can keep using its address in other apps, or delete it in the Cloudflare dashboard: Workers & Pages → subscription-chain-converter → Settings → Delete. Local conversion is unchanged.",
    ),
    "converterGuideRemovedTitle": MessageLookupByLibrary.simpleMessage(
      "Cloud deployment (removed)",
    ),
    "converterGuideTitle": MessageLookupByLibrary.simpleMessage(
      "Converter Guide",
    ),
    "converterGuideUsageBody": MessageLookupByLibrary.simpleMessage(
      "When a source subscription reports its own usage, the converter adds the reports of all sources together (the earliest expiry wins) and shows them on the imported subscription. The three optional fields are only fallbacks for sources that report nothing: total traffic (a plain number means GB; units like 1.5TB or 500GB work too), used traffic, and an expiry date (YYYY-MM-DD, taken as the end of that day, Beijing time). Leave them empty unless a source shows no usage and you want it displayed.",
    ),
    "converterGuideUsageTitle": MessageLookupByLibrary.simpleMessage(
      "Traffic & expiry",
    ),
    "converterGuideWhatBody": MessageLookupByLibrary.simpleMessage(
      "Some subscriptions need converting before this app can use them: formats differ, nodes need grouping, and traffic and expiry info has to be carried over. This converter runs entirely on this device — the same conversion the standalone converter service performs, done locally. There is no account to create, no token to paste and no server in between: you paste subscription links (or pick a subscription you already have), tap convert, and the result is imported as a normal subscription. Updating that subscription later re-runs the conversion on this device, so fresh nodes arrive with the same groups and rules.",
    ),
    "converterGuideWhatTitle": MessageLookupByLibrary.simpleMessage(
      "What is this?",
    ),
    "converterImport": MessageLookupByLibrary.simpleMessage("Convert & Import"),
    "converterImportButton": MessageLookupByLibrary.simpleMessage(
      "Convert & import",
    ),
    "converterImportDesc": MessageLookupByLibrary.simpleMessage(
      "Convert a subscription locally and import it",
    ),
    "converterImportDone": MessageLookupByLibrary.simpleMessage(
      "Converted and imported as a subscription.",
    ),
    "converterLocalNote": MessageLookupByLibrary.simpleMessage(
      "Conversion runs entirely on this device. Your sources are never uploaded anywhere — the only network requests fetch your own subscription addresses.",
    ),
    "converterNameLabel": MessageLookupByLibrary.simpleMessage(
      "Subscription name (optional)",
    ),
    "converterPickExisting": MessageLookupByLibrary.simpleMessage(
      "Use an existing subscription",
    ),
    "converterPreviewDroppedLabel": MessageLookupByLibrary.simpleMessage(
      "Dropped invalid nodes",
    ),
    "converterPreviewFailClosedDialerLabel":
        MessageLookupByLibrary.simpleMessage(
          "Chained nodes blocked (entry missing)",
        ),
    "converterPreviewGroupsLabel": MessageLookupByLibrary.simpleMessage(
      "Proxy groups",
    ),
    "converterPreviewNodesLabel": MessageLookupByLibrary.simpleMessage("Nodes"),
    "converterPreviewTitle": MessageLookupByLibrary.simpleMessage(
      "Conversion result",
    ),
    "converterReadinessDanglingMember": MessageLookupByLibrary.simpleMessage(
      "a group references a missing member",
    ),
    "converterReadinessDanglingProvider": MessageLookupByLibrary.simpleMessage(
      "a rule references a missing rule set",
    ),
    "converterReadinessDanglingTarget": MessageLookupByLibrary.simpleMessage(
      "a rule targets a missing group",
    ),
    "converterReadinessDuplicate": MessageLookupByLibrary.simpleMessage(
      "duplicate node names",
    ),
    "converterReadinessEmptyGroup": MessageLookupByLibrary.simpleMessage(
      "an empty group",
    ),
    "converterReadinessIssues": MessageLookupByLibrary.simpleMessage(
      "Readiness check found issues:",
    ),
    "converterReadinessMissingMatch": MessageLookupByLibrary.simpleMessage(
      "missing MATCH fallback rule",
    ),
    "converterReadinessNoProxies": MessageLookupByLibrary.simpleMessage(
      "no usable nodes",
    ),
    "converterReadinessOk": MessageLookupByLibrary.simpleMessage(
      "Readiness check: passed — nodes, groups and rule references are complete.",
    ),
    "converterSourcesHint": MessageLookupByLibrary.simpleMessage(
      "Subscription links or node links, one per line or separated by | — several merge into one config",
    ),
    "converterSourcesLabel": MessageLookupByLibrary.simpleMessage(
      "Subscription sources",
    ),
    "converterTitle": MessageLookupByLibrary.simpleMessage(
      "Subscription Converter",
    ),
    "converterTrafficLabel": MessageLookupByLibrary.simpleMessage(
      "Total traffic (optional)",
    ),
    "converterUsageHint": MessageLookupByLibrary.simpleMessage(
      "Only used when a source does not report usage itself — e.g. total 1.5TB, used 200GB, expiry 2027-01-01.",
    ),
    "converterUsedLabel": MessageLookupByLibrary.simpleMessage(
      "Used traffic (optional)",
    ),
    "copiedPackageName": MessageLookupByLibrary.simpleMessage(
      "Copied package name",
    ),
    "copiedToClipboard": MessageLookupByLibrary.simpleMessage(
      "Copied to clipboard",
    ),
    "copy": MessageLookupByLibrary.simpleMessage("Copy"),
    "copyEnvVar": MessageLookupByLibrary.simpleMessage(
      "Copy Environment Variable",
    ),
    "copyLink": MessageLookupByLibrary.simpleMessage("Copy Link"),
    "copySuccess": MessageLookupByLibrary.simpleMessage("Copy Successful"),
    "core": MessageLookupByLibrary.simpleMessage("Core"),
    "coreAuthorizeFailed": MessageLookupByLibrary.simpleMessage(
      "Core authorization could not be completed. Expand the original message below for the manual command.",
    ),
    "coreCapabilityNotEffective": MessageLookupByLibrary.simpleMessage(
      "Core authorization did not take effect: the running core lacks CAP_NET_ADMIN, TUN may fail",
    ),
    "coreConnected": MessageLookupByLibrary.simpleMessage("Connected"),
    "coreErrorUnknown": MessageLookupByLibrary.simpleMessage(
      "The core reported an error whose cause could not be identified. Expand the original message below to view or copy it.",
    ),
    "coreInfo": MessageLookupByLibrary.simpleMessage("Core Info"),
    "coreLostRestarting": MessageLookupByLibrary.simpleMessage(
      "The proxy core stopped unexpectedly and is restarting automatically. Traffic is not protected by the proxy until the restart completes.",
    ),
    "coreLostStopped": MessageLookupByLibrary.simpleMessage(
      "The proxy core has stopped and automatic restart could not run, so traffic is not protected by the proxy. Restart the core or the app manually.",
    ),
    "coreMasqueTunnelClosed": MessageLookupByLibrary.simpleMessage(
      "Connection failed: the MASQUE (WARP) tunnel connection was closed and data could not be sent. Try again in a moment; if it keeps happening, try another entry or exit node.",
    ),
    "coreMountNosuid": MessageLookupByLibrary.simpleMessage(
      "The core is on a filesystem mounted with nosuid, so file capabilities and setuid cannot take effect",
    ),
    "coreNodeConnectCanceled": MessageLookupByLibrary.simpleMessage(
      "Connection failed: this connection attempt was cancelled. Try again; if it keeps happening, try another entry or exit node.",
    ),
    "coreNodeConnectFailed": MessageLookupByLibrary.simpleMessage(
      "Connection failed: could not reach the server. Check your network, or try another node.",
    ),
    "coreNodeConnectRefused": MessageLookupByLibrary.simpleMessage(
      "Connection failed: the server refused the connection. The node may no longer work; try another node.",
    ),
    "coreNodeConnectTimeout": MessageLookupByLibrary.simpleMessage(
      "Connection failed: connecting to the server timed out. The node may be unavailable; try another node or retry later.",
    ),
    "coreNodeConnectionClosed": MessageLookupByLibrary.simpleMessage(
      "Connection failed: the connection to the node was closed before the data got through. Try again; if it keeps happening, try another entry or exit node.",
    ),
    "coreNodeDnsFailed": MessageLookupByLibrary.simpleMessage(
      "Connection failed: DNS resolution failed. Check your network and DNS settings, or try another node.",
    ),
    "coreNodeDnsTunTransition": MessageLookupByLibrary.simpleMessage(
      "Connection failed: the tunnel is switching and DNS resolution did not finish. Try again once the switch completes; if it keeps happening, check the node and your network.",
    ),
    "coreNodeTlsFailed": MessageLookupByLibrary.simpleMessage(
      "Connection failed: the secure connection (TLS) to the server could not be established. The node configuration may be wrong; check it or try another node.",
    ),
    "coreSocketError": MessageLookupByLibrary.simpleMessage(
      "The local connection to the core ran into a problem. Expand the original message below to view or copy it; if it keeps happening, restart the app.",
    ),
    "coreStatus": MessageLookupByLibrary.simpleMessage("Core Status"),
    "coreSuspended": MessageLookupByLibrary.simpleMessage("Suspended"),
    "coreWireGuardHandshakeFailed": MessageLookupByLibrary.simpleMessage(
      "Connection failed: the WireGuard exit handshake did not complete. Try again later, or switch the entry/exit node.",
    ),
    "coreWireGuardServerDnsFailed": MessageLookupByLibrary.simpleMessage(
      "Connection failed: the WireGuard exit server address could not be resolved. Check the exit configuration or try again later.",
    ),
    "coreXhttpTransportRejected": MessageLookupByLibrary.simpleMessage(
      "Connection failed: the entry node\'s transport was rejected by its server (the xhttp request was not accepted). Try another entry node, or check this node\'s transport settings.",
    ),
    "country": MessageLookupByLibrary.simpleMessage("Country"),
    "countryOrRegion": MessageLookupByLibrary.simpleMessage("Country / Region"),
    "crashTest": MessageLookupByLibrary.simpleMessage("Crash Test"),
    "create": MessageLookupByLibrary.simpleMessage("Create"),
    "creationTime": MessageLookupByLibrary.simpleMessage("Creation Time"),
    "cubeGrid": MessageLookupByLibrary.simpleMessage("Cube Grid"),
    "currentNode": MessageLookupByLibrary.simpleMessage("Current Node"),
    "currentNodeAvailable": MessageLookupByLibrary.simpleMessage(
      "Current node available",
    ),
    "currentNodeUnavailable": MessageLookupByLibrary.simpleMessage(
      "Current node unavailable",
    ),
    "currentNodeUnknown": MessageLookupByLibrary.simpleMessage(
      "Node status unknown",
    ),
    "currentRulesAutonomous": MessageLookupByLibrary.simpleMessage(
      "Current rules: autonomous routing",
    ),
    "currentRulesManaged": MessageLookupByLibrary.simpleMessage(
      "Current rules: managed mode",
    ),
    "currentSelection": MessageLookupByLibrary.simpleMessage("Current"),
    "currentTheme": MessageLookupByLibrary.simpleMessage("Current theme"),
    "custom": MessageLookupByLibrary.simpleMessage("Custom"),
    "customDashboardTitle": MessageLookupByLibrary.simpleMessage(
      "Custom Title",
    ),
    "customRuleSetUrl": MessageLookupByLibrary.simpleMessage(
      "Custom rule set URL",
    ),
    "customScriptOptions": MessageLookupByLibrary.simpleMessage(
      "Custom Rule Switch",
    ),
    "customUrl": MessageLookupByLibrary.simpleMessage("Custom URL"),
    "cut": MessageLookupByLibrary.simpleMessage("Cut"),
    "daemonGuideNotes": MessageLookupByLibrary.simpleMessage(
      "The watchdog only ever touches this app own chains, rules and programs; it never edits other apps firewall state. It stops together with the proxy.",
    ),
    "daemonGuidePrereq": MessageLookupByLibrary.simpleMessage(
      "Only a root mode running: the watchdog is part of every root mode and does nothing in VPN mode. No extra install.",
    ),
    "daemonGuideScenes": MessageLookupByLibrary.simpleMessage(
      "Leave it on whenever you use tethering or switch networks often: hotspot interfaces come and go, and without the watchdog the capture rules would silently miss the new interface.",
    ),
    "daemonGuideSteps": MessageLookupByLibrary.simpleMessage(
      "1. It is on by default (Settings: Rule Watchdog).\n2. While a root mode runs, it watches local addresses and tethering interfaces and re-applies the mode rules when they change.\n3. Turn it off only for debugging; the mode keeps working, but rule refresh on network changes stops.",
    ),
    "daemonGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "Rules look stale after a network change: check the watchdog is on, then stop and start the proxy once.\nLeftovers after a crash: the watchdog runs the mode cleanup at the next start; if anything still remains, stopping the proxy from the dashboard runs the same cleanup.",
    ),
    "dancingSquare": MessageLookupByLibrary.simpleMessage("Dancing Square"),
    "dark": MessageLookupByLibrary.simpleMessage("Dark"),
    "darkIcon": MessageLookupByLibrary.simpleMessage("Dark Icon"),
    "darkIconDesc": MessageLookupByLibrary.simpleMessage(
      "Manually switch dark app icon",
    ),
    "dashboard": MessageLookupByLibrary.simpleMessage("Home"),
    "dashboardAverage": m24,
    "dashboardTotal": MessageLookupByLibrary.simpleMessage("Total"),
    "dataAutoUpdate": MessageLookupByLibrary.simpleMessage("Data auto-update"),
    "dataAutoUpdateDesc": MessageLookupByLibrary.simpleMessage(
      "Update geo data and the built-in script daily",
    ),
    "davCredentialsNotRestored": MessageLookupByLibrary.simpleMessage(
      "The WebDAV user name and password in this backup could not be decrypted (the backup may come from another device or install). They were left empty; enter them again in the backup settings.",
    ),
    "davHttpWarning": MessageLookupByLibrary.simpleMessage(
      "This WebDAV address uses unencrypted HTTP: your user name, password and backup data would travel in plain text and could be read by others on the network path. Use an HTTPS address instead, or continue only on a network you fully trust.",
    ),
    "davUseHttpAnyway": MessageLookupByLibrary.simpleMessage("Use HTTP Anyway"),
    "days": m25,
    "defaultGateway": MessageLookupByLibrary.simpleMessage("Gateway"),
    "defaultNameserver": MessageLookupByLibrary.simpleMessage(
      "Default Nameserver",
    ),
    "defaultNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Resolve DNS servers",
    ),
    "defaultSort": MessageLookupByLibrary.simpleMessage("Default Sort"),
    "defaultText": MessageLookupByLibrary.simpleMessage("Default"),
    "delay": MessageLookupByLibrary.simpleMessage("Delay"),
    "delayAnimation": MessageLookupByLibrary.simpleMessage("Delay Animation"),
    "delayAnimationDesc": MessageLookupByLibrary.simpleMessage(
      "Customize animation during delay testing",
    ),
    "delayHistoryEmpty": MessageLookupByLibrary.simpleMessage(
      "No records yet. Run a delay test and the results will appear here.",
    ),
    "delayHistoryOff": MessageLookupByLibrary.simpleMessage("Recording is off"),
    "delayHistoryOffDesc": MessageLookupByLibrary.simpleMessage(
      "Turn it on and every delay test from now on is kept locally for 7 days, so you can see which nodes stay fast and stable. Nothing leaves this device.",
    ),
    "delayHistoryUsage": m26,
    "delaySort": MessageLookupByLibrary.simpleMessage("Sort by Delay"),
    "delete": MessageLookupByLibrary.simpleMessage("Delete"),
    "deleteMemberTip": m27,
    "deleteMultipTip": m28,
    "deleteTip": m29,
    "deleteTunnel": MessageLookupByLibrary.simpleMessage("Delete Forwarding"),
    "desc": MessageLookupByLibrary.simpleMessage(
      "Angela Mihomo is a cross-platform proxy client built on the Mihomo core, focused on chain proxying, system-level leak prevention, and an out-of-the-box experience. Open-sourced under GPL-3.0 and independently developed and released.",
    ),
    "destination": MessageLookupByLibrary.simpleMessage("Destination"),
    "destinationGeoIP": MessageLookupByLibrary.simpleMessage(
      "Destination GeoIP",
    ),
    "destinationIPASN": MessageLookupByLibrary.simpleMessage(
      "Destination IP ASN",
    ),
    "details": MessageLookupByLibrary.simpleMessage("Details"),
    "detectionTip": MessageLookupByLibrary.simpleMessage(
      "Third-party API result (for reference only)",
    ),
    "developerMode": MessageLookupByLibrary.simpleMessage("Developer Mode"),
    "developerModeDesc": MessageLookupByLibrary.simpleMessage(
      "Shows extra logging and debugging options; most people never need this",
    ),
    "developerModeEnableTip": MessageLookupByLibrary.simpleMessage(
      "Developer mode is enabled.",
    ),
    "diagnosisAdviceFailed": MessageLookupByLibrary.simpleMessage(
      "The record shows the break at the marked stage. The evidence line is the record\'s own words; fix that stage first, or add a rule below with preview.",
    ),
    "diagnosisAdviceUnknown": MessageLookupByLibrary.simpleMessage(
      "No stage has failure evidence in this record, so nothing is guessed. If the app still fails, run it again and check the newest connection.",
    ),
    "dialerIp4pConvert": MessageLookupByLibrary.simpleMessage(
      "Enable Dialer IP4P Conversion",
    ),
    "dialerIp4pConvertDesc": MessageLookupByLibrary.simpleMessage(
      "Convert IP4P addresses to plain IPv6",
    ),
    "direct": MessageLookupByLibrary.simpleMessage("Direct"),
    "directNameserver": MessageLookupByLibrary.simpleMessage(
      "Direct Nameserver",
    ),
    "directNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Resolve direct domains",
    ),
    "directNameserverFollowPolicy": MessageLookupByLibrary.simpleMessage(
      "Direct DNS Follows Policy",
    ),
    "directNameserverFollowPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "Direct DNS follows routing rules too",
    ),
    "disableQuic": MessageLookupByLibrary.simpleMessage("Disable QUIC"),
    "disableQuicDesc": MessageLookupByLibrary.simpleMessage(
      "Disable QUIC to mitigate specific network issues",
    ),
    "disableQuicManagedDesc": MessageLookupByLibrary.simpleMessage(
      "Disable QUIC has no effect with scripts enabled",
    ),
    "disabled": MessageLookupByLibrary.simpleMessage("Disabled"),
    "disclaimer": MessageLookupByLibrary.simpleMessage("Disclaimer"),
    "disclaimerDesc": MessageLookupByLibrary.simpleMessage(
      "This free open-source software is for non-commercial learning and personal use only. Proxy services are independent of this software. By agreeing, you acknowledge this; otherwise, please exit.",
    ),
    "discoverNewVersion": MessageLookupByLibrary.simpleMessage(
      "New Version Available",
    ),
    "discovery": MessageLookupByLibrary.simpleMessage("New Version Found"),
    "discussionGroup": MessageLookupByLibrary.simpleMessage("Discussion group"),
    "dnsCacheClearFailed": MessageLookupByLibrary.simpleMessage(
      "DNS cache could not be cleared; the core is not ready or refused the request",
    ),
    "dnsCacheCleared": MessageLookupByLibrary.simpleMessage(
      "FakeIP and DNS cache cleared",
    ),
    "dnsDesc": MessageLookupByLibrary.simpleMessage("DNS-related settings"),
    "dnsHijack": MessageLookupByLibrary.simpleMessage("DNS Hijack"),
    "dnsHijackDesc": MessageLookupByLibrary.simpleMessage(
      "Take over system DNS and route it to the core",
    ),
    "dnsIpv6Desc": MessageLookupByLibrary.simpleMessage(
      "Allow IPv6 addresses in DNS answers",
    ),
    "dnsMode": MessageLookupByLibrary.simpleMessage("DNS Mode"),
    "dnsModeFakeIpDesc": MessageLookupByLibrary.simpleMessage(
      "Hand out fake IPs and match rules by domain name. This is the default.",
    ),
    "dnsModeHostsDesc": MessageLookupByLibrary.simpleMessage(
      "Resolve names from the hosts configuration.",
    ),
    "dnsModeNormalDesc": MessageLookupByLibrary.simpleMessage(
      "Answer with real IPs and match rules by IP.",
    ),
    "dnsModeRedirHostDesc": MessageLookupByLibrary.simpleMessage(
      "Match rules by domain name like fake-ip, but answer with real IPs.",
    ),
    "dnsQuery": MessageLookupByLibrary.simpleMessage("DNS Lookup"),
    "dnsQueryCompare": MessageLookupByLibrary.simpleMessage("Compare"),
    "dnsQueryCompareDesc": MessageLookupByLibrary.simpleMessage(
      "Resolve with rules, system DNS and the chosen server side by side to spot pollution or routing differences",
    ),
    "dnsQueryDesc": MessageLookupByLibrary.simpleMessage(
      "Find which IP a domain really resolves to and compare DNS servers to spot pollution",
    ),
    "dnsQueryDescShort": MessageLookupByLibrary.simpleMessage(
      "Resolve a domain and compare DNS",
    ),
    "dnsQueryFakeIpOff": m30,
    "dnsQueryFakeIpOn": m31,
    "dnsQueryFilterBlackHit": MessageLookupByLibrary.simpleMessage(
      "in blacklist",
    ),
    "dnsQueryFilterBlackMiss": MessageLookupByLibrary.simpleMessage(
      "not in blacklist",
    ),
    "dnsQueryFilterRuleFake": MessageLookupByLibrary.simpleMessage(
      "rule says fake-ip",
    ),
    "dnsQueryFilterRuleReal": MessageLookupByLibrary.simpleMessage(
      "rule says real-ip",
    ),
    "dnsQueryFilterWhiteHit": MessageLookupByLibrary.simpleMessage(
      "in whitelist",
    ),
    "dnsQueryFilterWhiteMiss": MessageLookupByLibrary.simpleMessage(
      "not in whitelist",
    ),
    "dnsQueryHint": MessageLookupByLibrary.simpleMessage("Domain"),
    "dnsQueryHostsHit": m32,
    "dnsQueryNoRecords": MessageLookupByLibrary.simpleMessage("No records"),
    "dnsQueryNormalMode": MessageLookupByLibrary.simpleMessage(
      "Normal: will return the real IP, rules match by IP",
    ),
    "dnsQueryRedirHost": MessageLookupByLibrary.simpleMessage(
      "Redir-Host: will return the real IP, domain restored on connect",
    ),
    "dnsQueryServer": MessageLookupByLibrary.simpleMessage("DNS Server"),
    "dnsQueryServerHint": MessageLookupByLibrary.simpleMessage(
      "e.g. 1.1.1.1, https://cloudflare-dns.com/dns-query",
    ),
    "dnsQueryServerInvalid": MessageLookupByLibrary.simpleMessage(
      "Invalid DNS server",
    ),
    "dnsQueryStopped": MessageLookupByLibrary.simpleMessage(
      "Proxy is not running, \"Follow Rules\" is unavailable",
    ),
    "dnsQuerySystem": MessageLookupByLibrary.simpleMessage("System DNS"),
    "dnsQueryViaDirect": MessageLookupByLibrary.simpleMessage(
      "Final outbound DIRECT, resolved locally by the core and connected directly",
    ),
    "dnsQueryViaDirectHosts": MessageLookupByLibrary.simpleMessage(
      "Final outbound DIRECT, connects to the Hosts address",
    ),
    "dnsQueryViaProxy": m33,
    "dnsQueryViaProxyHosts": m34,
    "dnsQueryViaReject": MessageLookupByLibrary.simpleMessage(
      "Rejected by rules",
    ),
    "dnsResolution": MessageLookupByLibrary.simpleMessage("DNS Resolution"),
    "doYouWantToPass": MessageLookupByLibrary.simpleMessage(
      "Do you want to pass",
    ),
    "domain": MessageLookupByLibrary.simpleMessage("Domain"),
    "doubleBounce": MessageLookupByLibrary.simpleMessage("Double Bounce"),
    "download": MessageLookupByLibrary.simpleMessage("Downlink"),
    "downloadSpeed": MessageLookupByLibrary.simpleMessage("Download speed"),
    "dozeSuspend": MessageLookupByLibrary.simpleMessage("Doze Support"),
    "dozeSuspendDesc": MessageLookupByLibrary.simpleMessage(
      "Sync with system Doze mode",
    ),
    "dualRing": MessageLookupByLibrary.simpleMessage("Dual Ring"),
    "dualSwitchGuideBody": MessageLookupByLibrary.simpleMessage(
      "On desktop, both on together is the normal default — a division of labour, not duplication.\n\nApps that honour the system proxy connect straight to this device\'s mixed port, so the core receives the full domain name. Apps that ignore the proxy (games, UDP, their own network stack) are caught by TUN at the IP layer. Loopback traffic back to the local port does not enter TUN, so nothing circles or gets handled twice.\n\nSystem proxy only: apps that ignore the proxy bypass the core and go direct — they leak. TUN only: it works, but loses the direct-domain path; domains can only be recovered from the fake-ip mapping or sniffing, so rule matching is a notch less precise.\n\nAndroid differs: the system proxy can only be handed to apps through a VPN service (VpnService). With system proxy on and VPN off, a route-less VPN service is established just to advertise the proxy — it captures no traffic (the VPN icon still shows); proxy-aware apps use the core and the rest leak direct, the same as system-proxy-only on desktop. Not supported below Android 10.",
    ),
    "dualSwitchGuideTitle": MessageLookupByLibrary.simpleMessage(
      "TUN and system proxy: why both on",
    ),
    "dynamicColor": MessageLookupByLibrary.simpleMessage("Dynamic color"),
    "edit": MessageLookupByLibrary.simpleMessage("Edit"),
    "editRoute": MessageLookupByLibrary.simpleMessage("Edit route"),
    "editTunnel": MessageLookupByLibrary.simpleMessage("Edit Forwarding"),
    "editUser": MessageLookupByLibrary.simpleMessage("Edit User"),
    "emptyTip": m35,
    "enableOverride": MessageLookupByLibrary.simpleMessage("Enable Override"),
    "enableOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "Apply overrides before the core runs",
    ),
    "enableRecording": MessageLookupByLibrary.simpleMessage(
      "Turn on recording",
    ),
    "enableTraySpeed": MessageLookupByLibrary.simpleMessage("Tray Speed"),
    "enableTraySpeedDesc": MessageLookupByLibrary.simpleMessage(
      "Show network speed in menu bar",
    ),
    "enabled": MessageLookupByLibrary.simpleMessage("Enabled"),
    "endpointIndependentNat": MessageLookupByLibrary.simpleMessage(
      "NAT Enhancement",
    ),
    "endpointIndependentNatConfirmDesc": MessageLookupByLibrary.simpleMessage(
      "Enabling Endpoint-Independent NAT feature may slightly degrade performance. It is recommended to enable it only if necessary and you are familiar with it.",
    ),
    "endpointIndependentNatDesc": MessageLookupByLibrary.simpleMessage(
      "Optimize UDP/P2P application experience",
    ),
    "enhanceCatBackground": MessageLookupByLibrary.simpleMessage(
      "Background & keep-alive",
    ),
    "enhanceCatConnection": MessageLookupByLibrary.simpleMessage(
      "Connection & traffic",
    ),
    "enhanceCatEngine": MessageLookupByLibrary.simpleMessage(
      "Engine & performance",
    ),
    "enhanceCatSystem": MessageLookupByLibrary.simpleMessage(
      "System & notifications",
    ),
    "entries": MessageLookupByLibrary.simpleMessage(" entries"),
    "exclude": MessageLookupByLibrary.simpleMessage("Hide from Recents"),
    "excludeChina": MessageLookupByLibrary.simpleMessage("Exclude China"),
    "excludeChinaDesc": MessageLookupByLibrary.simpleMessage(
      "Allow China QUIC instead of blocking all",
    ),
    "excludeDesc": MessageLookupByLibrary.simpleMessage(
      "Hide app from recent tasks list",
    ),
    "existsTip": m36,
    "exit": MessageLookupByLibrary.simpleMessage("Exit"),
    "exitHealthConsistency": MessageLookupByLibrary.simpleMessage(
      "Exit consistency",
    ),
    "exitHealthConsistent": MessageLookupByLibrary.simpleMessage("Consistent"),
    "exitHealthDesc": MessageLookupByLibrary.simpleMessage(
      "Only contacts the Cloudflare and ip.sb trace echo endpoints to see the exit; ASN and country are judged from local databases on this device. Your exit is never sent to a third-party checkup site. Runs only when tapped.",
    ),
    "exitHealthFailed": MessageLookupByLibrary.simpleMessage(
      "Check failed: no probe answered. Make sure you are connected, then retry.",
    ),
    "exitHealthInconsistent": MessageLookupByLibrary.simpleMessage(
      "Inconsistent (sources see different countries)",
    ),
    "exitHealthIpv4Exit": MessageLookupByLibrary.simpleMessage("IPv4 exit"),
    "exitHealthIpv6Exit": MessageLookupByLibrary.simpleMessage("IPv6 exit"),
    "exitHealthIpv6Leak": MessageLookupByLibrary.simpleMessage("IPv6 leak"),
    "exitHealthLeakConfirmed": MessageLookupByLibrary.simpleMessage(
      "Leaking (IPv6 exit in another ASN and country)",
    ),
    "exitHealthNoAnswer": MessageLookupByLibrary.simpleMessage("No answer"),
    "exitHealthNoIpv4": MessageLookupByLibrary.simpleMessage(
      "No IPv4 exit to compare against",
    ),
    "exitHealthNoIpv6": MessageLookupByLibrary.simpleMessage("No IPv6 exit"),
    "exitHealthNoLeak": MessageLookupByLibrary.simpleMessage(
      "No leak (same ASN as the IPv4 exit)",
    ),
    "exitHealthRun": MessageLookupByLibrary.simpleMessage("Run check"),
    "exitHealthSourceCloudflare": MessageLookupByLibrary.simpleMessage(
      "Seen by Cloudflare",
    ),
    "exitHealthSourceIpSb": MessageLookupByLibrary.simpleMessage(
      "Seen by ip.sb",
    ),
    "exitHealthSuspicious": MessageLookupByLibrary.simpleMessage(
      "Suspicious (different ASN, same country)",
    ),
    "exitHealthTitle": MessageLookupByLibrary.simpleMessage(
      "Exit health check",
    ),
    "exitHealthUnknown": MessageLookupByLibrary.simpleMessage(
      "Cannot judge (ASN or country missing)",
    ),
    "expand": MessageLookupByLibrary.simpleMessage("Standard"),
    "experimental": MessageLookupByLibrary.simpleMessage("Experimental"),
    "experimentalDesc": MessageLookupByLibrary.simpleMessage(
      "Use with caution",
    ),
    "expirationTime": MessageLookupByLibrary.simpleMessage("Expiration Time"),
    "expired": MessageLookupByLibrary.simpleMessage("Expired"),
    "export": MessageLookupByLibrary.simpleMessage("Export"),
    "exportFile": MessageLookupByLibrary.simpleMessage("Export File"),
    "exportLogs": MessageLookupByLibrary.simpleMessage("Export Logs"),
    "exportSuccess": MessageLookupByLibrary.simpleMessage("Export Successful"),
    "expressiveScheme": MessageLookupByLibrary.simpleMessage("Expressive"),
    "externalController": MessageLookupByLibrary.simpleMessage(
      "External Controller",
    ),
    "externalControllerDesc": MessageLookupByLibrary.simpleMessage(
      "Off by default. When on, listens on 127.0.0.1 only and requires the secret below; other devices cannot connect.",
    ),
    "externalLink": MessageLookupByLibrary.simpleMessage("External Link"),
    "externalResources": MessageLookupByLibrary.simpleMessage(
      "External Resources",
    ),
    "fadingCircle": MessageLookupByLibrary.simpleMessage("Fading Circle"),
    "fadingCube": MessageLookupByLibrary.simpleMessage("Fading Cube"),
    "fadingFour": MessageLookupByLibrary.simpleMessage("Fading Four"),
    "fadingGrid": MessageLookupByLibrary.simpleMessage("Fading Grid"),
    "fakeIpDisableMapping": MessageLookupByLibrary.simpleMessage(
      "Disable FakeIP Mapping",
    ),
    "fakeIpDisableMappingDesc": MessageLookupByLibrary.simpleMessage(
      "Stop recording FakeIP domain mapping",
    ),
    "fakeIpFilterBlacklistDesc": MessageLookupByLibrary.simpleMessage(
      "Listed domains get real IPs; all others get fake IPs.",
    ),
    "fakeIpFilterMode": MessageLookupByLibrary.simpleMessage(
      "FakeIP Filter Mode",
    ),
    "fakeIpFilterModeDesc": MessageLookupByLibrary.simpleMessage(
      "Specify FakeIP filter mode",
    ),
    "fakeIpFilterRuleDesc": MessageLookupByLibrary.simpleMessage(
      "Use the filter list as rules to decide domain by domain.",
    ),
    "fakeIpFilterWhitelistDesc": MessageLookupByLibrary.simpleMessage(
      "Only listed domains get fake IPs; all others get real IPs.",
    ),
    "fakeipFilter": MessageLookupByLibrary.simpleMessage("FakeIP Filter"),
    "fakeipFilterDesc": MessageLookupByLibrary.simpleMessage(
      "Listed domains skip FakeIP",
    ),
    "fakeipRange": MessageLookupByLibrary.simpleMessage("FakeIP Range"),
    "fakeipRangeV6": MessageLookupByLibrary.simpleMessage("FakeIPv6 Range"),
    "fakeipTtl": MessageLookupByLibrary.simpleMessage("FakeIP TTL"),
    "fallback": MessageLookupByLibrary.simpleMessage("Fallback"),
    "fallbackConcurrent": MessageLookupByLibrary.simpleMessage(
      "Fallback Concurrent",
    ),
    "fallbackConcurrentDesc": MessageLookupByLibrary.simpleMessage(
      "Query default DNS and Fallback synchronously",
    ),
    "fallbackDesc": MessageLookupByLibrary.simpleMessage(
      "Usually offshore DNS",
    ),
    "fallbackDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Domains on this list are always resolved with the fallback DNS",
    ),
    "fallbackFilter": MessageLookupByLibrary.simpleMessage("Fallback Filter"),
    "fallbackIpcidrDesc": MessageLookupByLibrary.simpleMessage(
      "These ranges count as polluted; use fallback DNS",
    ),
    "fast": MessageLookupByLibrary.simpleMessage("Fast"),
    "fcmAndroidTip": MessageLookupByLibrary.simpleMessage(
      " Due to system permission reasons, on Android you may need to disable \"Allow bypass VPN\" in network settings to get more accurate results",
    ),
    "fcmOptimization": MessageLookupByLibrary.simpleMessage("FCM Optimization"),
    "fcmOptimizationDesc": MessageLookupByLibrary.simpleMessage(
      "Enhance FCM connection stability",
    ),
    "fcmTip": MessageLookupByLibrary.simpleMessage(
      "Firebase Cloud Messaging (FCM) is a cross-platform messaging solution. Its connection support depends on the device and network, so the results are for reference only.",
    ),
    "fidelityScheme": MessageLookupByLibrary.simpleMessage("Fidelity"),
    "file": MessageLookupByLibrary.simpleMessage("File"),
    "fileDesc": MessageLookupByLibrary.simpleMessage("Upload profile file"),
    "fileIsUpdate": MessageLookupByLibrary.simpleMessage(
      "File modified. Save changes?",
    ),
    "filterSystemApp": MessageLookupByLibrary.simpleMessage(
      "Filter System Apps",
    ),
    "findProcessAlwaysDesc": MessageLookupByLibrary.simpleMessage(
      "Look up the owning process for every connection; process rules match best, at slightly higher cost.",
    ),
    "findProcessMode": MessageLookupByLibrary.simpleMessage("Find Process"),
    "findProcessModeDesc": MessageLookupByLibrary.simpleMessage(
      "Enable process matching",
    ),
    "findProcessOffDesc": MessageLookupByLibrary.simpleMessage(
      "Never look up processes; process-name rules never match, at the lowest cost.",
    ),
    "findProcessStrictDesc": MessageLookupByLibrary.simpleMessage(
      "Look up the process only when a rule needs a process name. This is the default.",
    ),
    "flagged": MessageLookupByLibrary.simpleMessage("Flagged"),
    "flushDnsOnNetworkChange": MessageLookupByLibrary.simpleMessage(
      "Clear DNS Cache",
    ),
    "flushDnsOnNetworkChangeDesc": MessageLookupByLibrary.simpleMessage(
      "Clear the DNS cache when the network changes",
    ),
    "foldingCube": MessageLookupByLibrary.simpleMessage("Folding Cube"),
    "fontFamily": MessageLookupByLibrary.simpleMessage("Font"),
    "forceDnsMapping": MessageLookupByLibrary.simpleMessage(
      "Force DNS Mapping",
    ),
    "forceDnsMappingDesc": MessageLookupByLibrary.simpleMessage(
      "Map domains back to connections via DNS",
    ),
    "forceDomain": MessageLookupByLibrary.simpleMessage("Force Sniff Domain"),
    "forceDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Always inspect listed domains",
    ),
    "forceGCDesc": MessageLookupByLibrary.simpleMessage(
      "Force kernel garbage collection? Experimental, use with caution.",
    ),
    "forceGCTitle": MessageLookupByLibrary.simpleMessage(
      "Force Garbage Collection",
    ),
    "formatError": MessageLookupByLibrary.simpleMessage(
      "Invalid format. Check the field against its hint, fix it, and try again.",
    ),
    "fourColumns": MessageLookupByLibrary.simpleMessage("4 Columns"),
    "frontMissing": m37,
    "frontProxy": MessageLookupByLibrary.simpleMessage("Front proxy"),
    "frontUdpUnsupported": MessageLookupByLibrary.simpleMessage(
      "The current front node does not support UDP. Please check the configuration.",
    ),
    "fruitSaladScheme": MessageLookupByLibrary.simpleMessage("Fruit Salad"),
    "fullRestart": MessageLookupByLibrary.simpleMessage("Cold Restart"),
    "fullRestartDesc": MessageLookupByLibrary.simpleMessage(
      "Fully restarts the core for more thorough memory release",
    ),
    "gcStats": MessageLookupByLibrary.simpleMessage("GC Runs / CPU"),
    "general": MessageLookupByLibrary.simpleMessage("General"),
    "generalDesc": MessageLookupByLibrary.simpleMessage(
      "Modify global settings",
    ),
    "generate": MessageLookupByLibrary.simpleMessage("Generate"),
    "generateFromPrivateKey": MessageLookupByLibrary.simpleMessage(
      "Generate from private key",
    ),
    "generateSecret": MessageLookupByLibrary.simpleMessage("Generate"),
    "geoBuiltInResources": MessageLookupByLibrary.simpleMessage(
      "GEO Built-in Resources",
    ),
    "geoData": MessageLookupByLibrary.simpleMessage("GeoData"),
    "geoDataNotDownloaded": MessageLookupByLibrary.simpleMessage(
      "Not downloaded yet",
    ),
    "geoDataUpToDate": MessageLookupByLibrary.simpleMessage(
      "Geo data is up to date",
    ),
    "geoDataUpdate": MessageLookupByLibrary.simpleMessage("Update geo data"),
    "geoDataUpdateFailed": MessageLookupByLibrary.simpleMessage(
      "Geo data update failed. Check your network and try again.",
    ),
    "geoDataUpdated": MessageLookupByLibrary.simpleMessage("Geo data updated"),
    "geoDataVerifyFailed": MessageLookupByLibrary.simpleMessage(
      "The downloaded geo data failed verification and was discarded. Please try again.",
    ),
    "geoItemUpdated": m38,
    "geoSyncAllDone": MessageLookupByLibrary.simpleMessage(
      "All geo data synced",
    ),
    "geoSyncCancelled": MessageLookupByLibrary.simpleMessage(
      "City data sync was cancelled",
    ),
    "geoSyncFailed": MessageLookupByLibrary.simpleMessage(
      "Geo data sync failed",
    ),
    "geoSyncFailedRemedy": MessageLookupByLibrary.simpleMessage(
      "The items above could not be downloaded. Check that the proxy connection is working, then try again.",
    ),
    "geoUnsignedCustomSource": MessageLookupByLibrary.simpleMessage(
      "Custom source · unsigned (no project signature)",
    ),
    "geodataLoader": MessageLookupByLibrary.simpleMessage("GEO Low Memory"),
    "geodataLoaderDesc": MessageLookupByLibrary.simpleMessage(
      "Use GEO low memory loader",
    ),
    "geodataUse": MessageLookupByLibrary.simpleMessage("GEO Load"),
    "geoipCode": MessageLookupByLibrary.simpleMessage("GeoIP Code"),
    "geoipFilterDesc": MessageLookupByLibrary.simpleMessage(
      "Check fallback DNS by IP location",
    ),
    "gestureHintCollapseGroups": MessageLookupByLibrary.simpleMessage(
      "Double-click title to collapse all groups",
    ),
    "gestureHintCopy": MessageLookupByLibrary.simpleMessage(
      "Long-press or right-click to copy",
    ),
    "gestureHintDelete": MessageLookupByLibrary.simpleMessage(
      "Long-press to delete",
    ),
    "gestureHintDragMove": MessageLookupByLibrary.simpleMessage(
      "Long-press and drag to move",
    ),
    "gestureHintDragSort": MessageLookupByLibrary.simpleMessage(
      "Drag to reorder",
    ),
    "gestureHintEdit": MessageLookupByLibrary.simpleMessage(
      "Long-press to edit",
    ),
    "gestureHintExitDetail": MessageLookupByLibrary.simpleMessage(
      "Long-press for exit details",
    ),
    "gestureHintModeSheet": MessageLookupByLibrary.simpleMessage(
      "Long-press for mode settings",
    ),
    "gestureHintNodeActions": MessageLookupByLibrary.simpleMessage(
      "Long-press to preview, right-click for menu",
    ),
    "gestureHintProfileActions": MessageLookupByLibrary.simpleMessage(
      "Long-press to preview config, right-click for menu",
    ),
    "gestureHintRestartCore": MessageLookupByLibrary.simpleMessage(
      "Long-press to restart the core",
    ),
    "getOriginRules": MessageLookupByLibrary.simpleMessage("Original Rules"),
    "global": MessageLookupByLibrary.simpleMessage("Global"),
    "globalDelayTest": MessageLookupByLibrary.simpleMessage(
      "Global Linked Delay Test",
    ),
    "globalDelayTestDone": MessageLookupByLibrary.simpleMessage(
      "Test complete",
    ),
    "globalDelayTestFailed": MessageLookupByLibrary.simpleMessage("Failed"),
    "globalDelayTesting": MessageLookupByLibrary.simpleMessage("Testing"),
    "go": MessageLookupByLibrary.simpleMessage("Go"),
    "goDownload": MessageLookupByLibrary.simpleMessage("Download Now"),
    "groupNodeCount": m39,
    "groupOrderTip": MessageLookupByLibrary.simpleMessage(
      "Matched from top to bottom, drag to reorder",
    ),
    "guardianAphrodite": MessageLookupByLibrary.simpleMessage("Aphrodite"),
    "guardianApollo": MessageLookupByLibrary.simpleMessage("Apollo"),
    "guardianAres": MessageLookupByLibrary.simpleMessage("Ares"),
    "guardianArtemis": MessageLookupByLibrary.simpleMessage("Artemis"),
    "guardianAstraea": MessageLookupByLibrary.simpleMessage("Astraea"),
    "guardianHades": MessageLookupByLibrary.simpleMessage("Hades"),
    "guardianHermes": MessageLookupByLibrary.simpleMessage("Hermes"),
    "guardianKronos": MessageLookupByLibrary.simpleMessage("Kronos"),
    "guardianLine": m40,
    "guardianPoseidon": MessageLookupByLibrary.simpleMessage("Poseidon"),
    "guardianThemis": MessageLookupByLibrary.simpleMessage("Themis"),
    "guardianUranus": MessageLookupByLibrary.simpleMessage("Uranus"),
    "guardianZeus": MessageLookupByLibrary.simpleMessage("Zeus"),
    "guideAcademicBody": MessageLookupByLibrary.simpleMessage(
      "What it is: societies and conferences, research databases, journals and research tools (such as Hugging Face, Docker and Stack Overflow) get their own group, so journal sign-ins and research downloads can use a stable exit.\nDefault: the default proxy — works right after importing a subscription, nothing to set up.\nHow to use it: on the Proxies page tap the Academic group and pick a long-term stable node or region group; leave it alone and it follows the default proxy.\nWhat changes: only academic and research domains are affected; domestic academic sites still go direct and other routing is unchanged.\nCommon issues: if a journal complains about your region, switch this group to an exit in your institution region and refresh; if downloads are slow, switch to auto-select.",
    ),
    "guideAcademicTitle": MessageLookupByLibrary.simpleMessage(
      "Academic & Research Group",
    ),
    "guideClearHealthBody": MessageLookupByLibrary.simpleMessage(
      "What: deletes every recorded sample and the local history file. Use it when you change subscription or simply want a clean slate. It does not affect nodes, settings or the current connection.",
    ),
    "guideClearHealthTitle": MessageLookupByLibrary.simpleMessage(
      "Clear History",
    ),
    "guideCoexistenceBody": MessageLookupByLibrary.simpleMessage(
      "What: the built-in group network and the proxy share one TUN, one DNS path and one system-proxy setting. This list shows, per surface, which side currently wins: tailnet route, MagicDNS names, system-proxy bypass, TUN capture and exit DNS. Default: the entry is off every start; with it off, tailnet traffic stays direct and untouched. Turning the entry on routes tailnet addresses to it, resolves device names through it, and adds the tailnet name and ranges to the system-proxy bypass so browsers never hand them to the proxy port first; your own bypass list is kept untouched and restored exactly when the entry is off. If a row needs attention, its line says what to change; nothing here switches anything by itself.",
    ),
    "guideCoexistenceTitle": MessageLookupByLibrary.simpleMessage(
      "Coexistence Check",
    ),
    "guideConcurrencyBody": MessageLookupByLibrary.simpleMessage(
      "What: how many nodes a delay test measures at the same time. Default: maximum. Lower it if tests disturb your connection or your router struggles; higher is faster but bursts more traffic. It only affects testing, never normal use.",
    ),
    "guideConcurrencyTitle": MessageLookupByLibrary.simpleMessage(
      "Concurrency Limit",
    ),
    "guideDelayAnimationBody": MessageLookupByLibrary.simpleMessage(
      "What: how the delay number animates while a test runs. Default: pulse, synced. Purely visual — it changes nothing about testing or switching.",
    ),
    "guideDelayAnimationTitle": MessageLookupByLibrary.simpleMessage(
      "Delay Animation",
    ),
    "guideHistoryHealthBody": MessageLookupByLibrary.simpleMessage(
      "What: a 7-day record of your own delay-test results, summarised per node as a health score, availability and median delay. Tap a node to see its trend. The score needs at least 3 tests; availability counts most, then typical speed, then stability. Records stay on this device and are never uploaded. The detail also shows the A–F grade, where points were lost, p90 and stability, plus the current exit\'s reachability; throughput is only measured by the manual speed test. Smart takeover (off by default) lets auto groups pick by this health score with a lazy/balanced/active sensitivity; per-network separation keeps home Wi-Fi and mobile records apart.",
    ),
    "guideHistoryHealthTitle": MessageLookupByLibrary.simpleMessage(
      "History Health",
    ),
    "guideIconBody": MessageLookupByLibrary.simpleMessage(
      "What: assign icons to groups by name pattern. Default: built-in rules. Purely visual; clearing the icon cache only forces icons to download again.",
    ),
    "guideIconTitle": MessageLookupByLibrary.simpleMessage(
      "Icon Configuration",
    ),
    "guideIntervalBody": MessageLookupByLibrary.simpleMessage(
      "What: how often auto-select groups re-measure their nodes in the background. Default: each group\'s own setting (generated groups use 3 minutes). Shorter reacts faster to a dead node but costs more traffic and battery; longer is quieter. Chain entry/exit auto groups keep their protective minimum either way.",
    ),
    "guideIntervalTitle": MessageLookupByLibrary.simpleMessage("Test Interval"),
    "guideNodeExclusionBody": MessageLookupByLibrary.simpleMessage(
      "What: nodes whose names match this pattern are removed from every group. Default: empty, nothing excluded. Touch it only if your subscription carries nodes you never want used (for example a region you avoid). Changing it reapplies the profile; a group left empty refuses traffic instead of going direct.",
    ),
    "guideNodeExclusionTitle": MessageLookupByLibrary.simpleMessage(
      "Node Exclusion",
    ),
    "guidePrivacyModeBody": MessageLookupByLibrary.simpleMessage(
      "What: one switch masks subscription, node and group names, domains, IP addresses, exit city and account identifiers everywhere they are shown, so screenshots and screen-shares do not leak them. Default: off. It is display-only: the connection, stored settings and local diagnostics keep the real values, and turning it off restores the exact text. A banner stays visible while it is on so masked text is never mistaken for lost data. It resets when the app restarts. Shortcut: long-press the home title (right-click on desktop) to enter privacy mode; to leave, tap the banner at the top. Long-pressing again while it is on does not turn it off.",
    ),
    "guidePrivacyModeTitle": MessageLookupByLibrary.simpleMessage(
      "Privacy Mode",
    ),
    "guideRecordHealthBody": MessageLookupByLibrary.simpleMessage(
      "What: the switch that starts keeping test results. Default: off, nothing is recorded. Turning it on records manual, group, global and switch-triggered tests from that moment; older tests are not backfilled. Turning it off stops recording but keeps existing records until you clear them or they age out after 7 days.",
    ),
    "guideRecordHealthTitle": MessageLookupByLibrary.simpleMessage(
      "Record Delay History",
    ),
    "guideRuleTargetsBody": MessageLookupByLibrary.simpleMessage(
      "Adding a rule from a connection: Direct connects without the proxy (domestic, private and tailnet targets default to it; for a target not judged domestic you must confirm a warning first, because direct exposes your real network address). Reject blocks the target outright. A policy group hands the traffic to that group. The default is never GLOBAL: domestic targets default to Direct, others to the group the connection currently hits, or the default proxy group.",
    ),
    "guideTimeoutBody": MessageLookupByLibrary.simpleMessage(
      "What: a node that does not answer within this time counts as failed. Default: 5 seconds. Shorten it for quicker tests on good networks; lengthen it if slow-but-usable nodes keep showing as timed out.",
    ),
    "guideTimeoutTitle": MessageLookupByLibrary.simpleMessage("Timeout"),
    "guideToleranceBody": MessageLookupByLibrary.simpleMessage(
      "What: an auto group switches only when another node beats the current one by more than this. Default: each group\'s own setting (generated groups use 200 ms, which stops needless flapping). Smaller chases the fastest node and switches more often; larger stays put. Chain entry/exit auto groups keep their protective 200 ms floor.",
    ),
    "guideToleranceTitle": MessageLookupByLibrary.simpleMessage(
      "Delay Tolerance",
    ),
    "guideWeakNetworkBody": MessageLookupByLibrary.simpleMessage(
      "Purpose: stay smooth on a physically weak link — signal fading in the metro, tunnels, basements and high-speed rail; handovers between Wi-Fi and cellular, between cells, 5G/4G fallback and recovery, IP changes, intermittent dropouts, high delay, jitter and loss. Streams should not break, stalls stay short, and recovery after a tunnel or a switch takes seconds, with no manual reconnect. On by default; on a good network nothing changes.\n\nHow handovers are handled: a brief dropout that returns on the same network (in and out of a tunnel, signal briefly gone) keeps connections and the DNS cache — connections resume by retransmission, and the current node is pre-warmed. A real switch (Wi-Fi to cellular, or an outage that lasted too long) closes stale connections at once, flushes DNS and pre-warms the new path, recovering within seconds. If handovers flap too often at a signal edge, connections are no longer torn down on every flip; it rides it out until the link settles.\n\nWhile the link is weak it also: sends keep-alives more often so the carrier does not reap idle connections; widens delay-test judgement so jitter does not kill good nodes or bounce between them; gives DNS enough time to succeed through packet loss and keeps its cache through dropouts; and if every UDP node fails while TCP nodes work, treats the network as UDP-restricted and prefers TCP-carried nodes in auto groups. Judgement comes from handover/dropout events and many nodes degrading at once; one dead node never triggers it.\n\nYour manual interval, tolerance, timeout and manual node choices are never overridden. Turn it off if you do not want automatic adjustment; switching handling then returns to the legacy behaviour.",
    ),
    "guideWeakNetworkTitle": MessageLookupByLibrary.simpleMessage(
      "Weak-Network Adaptation",
    ),
    "harmonyFont": MessageLookupByLibrary.simpleMessage("Font Fix"),
    "harmonyFontDesc": MessageLookupByLibrary.simpleMessage(
      "Use built-in font to fix display issues",
    ),
    "hasCacheChange": MessageLookupByLibrary.simpleMessage(
      "Cache modifications?",
    ),
    "health": MessageLookupByLibrary.simpleMessage("Health"),
    "healthAvailability": MessageLookupByLibrary.simpleMessage("Availability"),
    "healthCheckTimeout": MessageLookupByLibrary.simpleMessage("Timeout"),
    "healthCheckTimeoutDesc": MessageLookupByLibrary.simpleMessage(
      "Node health check timeout",
    ),
    "healthDeductionLine": m41,
    "healthDeductions": MessageLookupByLibrary.simpleMessage(
      "Where points were lost",
    ),
    "healthExcellent": MessageLookupByLibrary.simpleMessage("Excellent"),
    "healthFair": MessageLookupByLibrary.simpleMessage("Fair"),
    "healthGrade": m42,
    "healthInsufficient": MessageLookupByLibrary.simpleMessage(
      "Not enough data yet",
    ),
    "healthLatencyDim": MessageLookupByLibrary.simpleMessage("Typical latency"),
    "healthMedian": MessageLookupByLibrary.simpleMessage("Median delay"),
    "healthPoor": MessageLookupByLibrary.simpleMessage("Poor"),
    "healthReachability": MessageLookupByLibrary.simpleMessage(
      "Current exit reachability",
    ),
    "healthReachabilityLine": m43,
    "healthReachabilityNone": MessageLookupByLibrary.simpleMessage(
      "No unlock check has produced a verdict for the current exit yet. This describes the exit at check time, not a single node.",
    ),
    "healthSamples": m44,
    "healthScore": MessageLookupByLibrary.simpleMessage("Health score"),
    "healthScored": m45,
    "healthSettings": MessageLookupByLibrary.simpleMessage("Health settings"),
    "healthSort": MessageLookupByLibrary.simpleMessage("Sort by Health"),
    "healthStability": MessageLookupByLibrary.simpleMessage("Stability"),
    "healthThroughputNote": MessageLookupByLibrary.simpleMessage(
      "Throughput is only measured by the manual speed test — it never runs on its own. Auto-switching stays inside existing auto groups and never overrides your manual choice.",
    ),
    "heapObjects": MessageLookupByLibrary.simpleMessage("Heap Objects"),
    "hideTimeoutProxies": MessageLookupByLibrary.simpleMessage(
      "Hide Unavailable Proxies",
    ),
    "highPriority": MessageLookupByLibrary.simpleMessage("High Priority"),
    "highPriorityDesc": MessageLookupByLibrary.simpleMessage(
      "Elevate app & core process priority",
    ),
    "highRefreshRate": MessageLookupByLibrary.simpleMessage(
      "High Refresh Rate",
    ),
    "highRefreshRateDesc": MessageLookupByLibrary.simpleMessage(
      "Enable max refresh rate",
    ),
    "historyEntries": MessageLookupByLibrary.simpleMessage(
      "Log / Request History",
    ),
    "historyHealth": MessageLookupByLibrary.simpleMessage("History Health"),
    "hitCount": m46,
    "homeBandOpacity": MessageLookupByLibrary.simpleMessage("Panel Opacity"),
    "homeClear": MessageLookupByLibrary.simpleMessage("Clear"),
    "homeCustomBackground": MessageLookupByLibrary.simpleMessage(
      "Custom Background",
    ),
    "homeDownloadLabel": MessageLookupByLibrary.simpleMessage("Downlink"),
    "homeDurationLabel": MessageLookupByLibrary.simpleMessage("Duration"),
    "homeFollowDefault": MessageLookupByLibrary.simpleMessage("Default"),
    "homeFontScale": MessageLookupByLibrary.simpleMessage("Text Size"),
    "homeGroupLabel": MessageLookupByLibrary.simpleMessage("Node"),
    "homeIntranetFootnote": MessageLookupByLibrary.simpleMessage("Half-masked"),
    "homeLabelColor": MessageLookupByLibrary.simpleMessage("Text Color"),
    "homeLayoutSettings": MessageLookupByLibrary.simpleMessage(
      "Layout Settings",
    ),
    "homeMemoryFootnote": MessageLookupByLibrary.simpleMessage("Core usage"),
    "homeModeLabel": MessageLookupByLibrary.simpleMessage("Running Mode"),
    "homeModuleSpacing": MessageLookupByLibrary.simpleMessage("Module Spacing"),
    "homePickImage": MessageLookupByLibrary.simpleMessage("Choose Image"),
    "homePowerHint": MessageLookupByLibrary.simpleMessage(
      "Long-press to restart core",
    ),
    "homeResetItem": MessageLookupByLibrary.simpleMessage("Reset"),
    "homeSloganHint": MessageLookupByLibrary.simpleMessage(
      "Have fun with Angela Mihomo",
    ),
    "homeStatusLabel": MessageLookupByLibrary.simpleMessage("Connection"),
    "homeSubscriptionLabel": MessageLookupByLibrary.simpleMessage(
      "Current subscription",
    ),
    "homeSwitchOff": MessageLookupByLibrary.simpleMessage("Off"),
    "homeSwitchOn": MessageLookupByLibrary.simpleMessage("On"),
    "homeTrackWidth": MessageLookupByLibrary.simpleMessage("Track Width"),
    "homeUploadLabel": MessageLookupByLibrary.simpleMessage("Uplink"),
    "homeZodiacLabel": MessageLookupByLibrary.simpleMessage("Theme"),
    "host": MessageLookupByLibrary.simpleMessage("Host"),
    "hostsDesc": MessageLookupByLibrary.simpleMessage(
      "Append hosts to current config",
    ),
    "hotReload": MessageLookupByLibrary.simpleMessage("Hot Reload"),
    "hotReloadDesc": MessageLookupByLibrary.simpleMessage(
      "Keeps the core running for faster profile switching",
    ),
    "hotkeyConflict": MessageLookupByLibrary.simpleMessage("Hotkey Conflict"),
    "hotkeyManagement": MessageLookupByLibrary.simpleMessage(
      "Hotkey Management",
    ),
    "hotkeyManagementDesc": MessageLookupByLibrary.simpleMessage(
      "Control app via keyboard",
    ),
    "hourGlass": MessageLookupByLibrary.simpleMessage("Hourglass"),
    "hours": m47,
    "httpPortSniffer": MessageLookupByLibrary.simpleMessage(
      "HTTP Port Sniffing",
    ),
    "icmpForwarding": MessageLookupByLibrary.simpleMessage("ICMP Forwarding"),
    "icmpForwardingDesc": MessageLookupByLibrary.simpleMessage(
      "Enable ICMP Ping",
    ),
    "icon": MessageLookupByLibrary.simpleMessage("Icon"),
    "iconConfiguration": MessageLookupByLibrary.simpleMessage("Icon Settings"),
    "iconConfigurationDesc": MessageLookupByLibrary.simpleMessage(
      "Customize proxy group ICON icons",
    ),
    "iconCount": m48,
    "iconSets": MessageLookupByLibrary.simpleMessage("Icon Sets"),
    "iconStyle": MessageLookupByLibrary.simpleMessage("Icon Style"),
    "iconUrl": MessageLookupByLibrary.simpleMessage("Icon URL"),
    "import": MessageLookupByLibrary.simpleMessage("Import"),
    "importFailed": MessageLookupByLibrary.simpleMessage(
      "Import failed. Check that the content is complete and in a supported format, then try again.",
    ),
    "importFile": MessageLookupByLibrary.simpleMessage("Import from File"),
    "importFromCode": MessageLookupByLibrary.simpleMessage("Import from Code"),
    "importFromURL": MessageLookupByLibrary.simpleMessage("Import from URL"),
    "importUrl": MessageLookupByLibrary.simpleMessage("Import from URL"),
    "inUse": MessageLookupByLibrary.simpleMessage("Current"),
    "inbound": MessageLookupByLibrary.simpleMessage("Inbound"),
    "inboundWithUser": m49,
    "independentNodes": MessageLookupByLibrary.simpleMessage(
      "Independent Nodes",
    ),
    "infiniteTime": MessageLookupByLibrary.simpleMessage("Never Expires"),
    "init": MessageLookupByLibrary.simpleMessage("Init"),
    "injectNode": MessageLookupByLibrary.simpleMessage(
      "Inject into this profile",
    ),
    "injectNodeDesc": MessageLookupByLibrary.simpleMessage(
      "Only applies to the current profile in non-managed mode",
    ),
    "injectNodeEmpty": MessageLookupByLibrary.simpleMessage(
      "Proxy groups become selectable after the current profile is loaded",
    ),
    "inputCorrectHotkey": MessageLookupByLibrary.simpleMessage(
      "Enter a valid hotkey",
    ),
    "installTime": MessageLookupByLibrary.simpleMessage("Install Time"),
    "intelligentSelected": MessageLookupByLibrary.simpleMessage("Smart Select"),
    "internalTraffic": MessageLookupByLibrary.simpleMessage("Internal traffic"),
    "internet": MessageLookupByLibrary.simpleMessage("Internet"),
    "interval": MessageLookupByLibrary.simpleMessage("Interval"),
    "intranetAndGateway": MessageLookupByLibrary.simpleMessage("LAN & Gateway"),
    "intranetIP": MessageLookupByLibrary.simpleMessage("Local IP"),
    "invalidIconSet": MessageLookupByLibrary.simpleMessage(
      "Not a valid icon set",
    ),
    "invalidIpFormat": MessageLookupByLibrary.simpleMessage(
      "Invalid IP or CIDR format. Enter an address like 192.168.1.1 or a range like 192.168.1.0/24.",
    ),
    "invalidUrl": MessageLookupByLibrary.simpleMessage(
      "Invalid URL. Enter a complete http:// or https:// address.",
    ),
    "ipAddress": MessageLookupByLibrary.simpleMessage("IP Address"),
    "ipClickBehavior": MessageLookupByLibrary.simpleMessage("Toggle Display"),
    "ipLookup": MessageLookupByLibrary.simpleMessage("IP Lookup"),
    "ipLookupDesc": MessageLookupByLibrary.simpleMessage(
      "See which city and provider your current exit IP belongs to, or look up any IP or domain",
    ),
    "ipLookupDescShort": MessageLookupByLibrary.simpleMessage(
      "Locate your exit IP or any address",
    ),
    "ipLookupDomesticExit": MessageLookupByLibrary.simpleMessage(
      "Domestic Local IP",
    ),
    "ipLookupHint": MessageLookupByLibrary.simpleMessage("IP or domain"),
    "ipLookupInvalid": MessageLookupByLibrary.simpleMessage(
      "Enter a valid IP or domain",
    ),
    "ipLookupLocal": MessageLookupByLibrary.simpleMessage("Local Network"),
    "ipLookupMine": MessageLookupByLibrary.simpleMessage("My IP"),
    "ipLookupProxyExit": MessageLookupByLibrary.simpleMessage(
      "Default Node IP",
    ),
    "ipLookupResolveFailed": MessageLookupByLibrary.simpleMessage(
      "Unable to resolve this domain",
    ),
    "ipLookupResult": MessageLookupByLibrary.simpleMessage("Results"),
    "ipPrivacyProtection": MessageLookupByLibrary.simpleMessage(
      "Hide IP Display",
    ),
    "ipQueryFailed": MessageLookupByLibrary.simpleMessage(
      "Query failed. Check your network and try again.",
    ),
    "ipRiskAlert": MessageLookupByLibrary.simpleMessage("IP Risk Alert"),
    "ipRiskAmountHigh": MessageLookupByLibrary.simpleMessage("High"),
    "ipRiskAmountLow": MessageLookupByLibrary.simpleMessage("Low"),
    "ipRiskAmountMedium": MessageLookupByLibrary.simpleMessage("Medium"),
    "ipRiskAnonymousVpn": MessageLookupByLibrary.simpleMessage(
      "Anonymizing VPN",
    ),
    "ipRiskBlacklist": MessageLookupByLibrary.simpleMessage("Blacklist flags"),
    "ipRiskCheck": MessageLookupByLibrary.simpleMessage("Check IP purity"),
    "ipRiskCommercialServer": MessageLookupByLibrary.simpleMessage(
      "Commercial server",
    ),
    "ipRiskDatacenter": MessageLookupByLibrary.simpleMessage("Datacenter"),
    "ipRiskDisclosure": MessageLookupByLibrary.simpleMessage(
      "When on, the app sends your current exit IP to the third-party service Scamalytics for a risk score. Nothing is sent while it is off.",
    ),
    "ipRiskHigh": MessageLookupByLibrary.simpleMessage("High risk"),
    "ipRiskHint": MessageLookupByLibrary.simpleMessage("Enter an IP to check"),
    "ipRiskHomeBroadband": MessageLookupByLibrary.simpleMessage(
      "Premium Residential IP",
    ),
    "ipRiskHostingOrProxy": MessageLookupByLibrary.simpleMessage(
      "Hosting or proxy",
    ),
    "ipRiskHostname": MessageLookupByLibrary.simpleMessage("Hostname"),
    "ipRiskInvalid": MessageLookupByLibrary.simpleMessage(
      "Enter a valid public IP",
    ),
    "ipRiskLow": MessageLookupByLibrary.simpleMessage("Low risk"),
    "ipRiskMedium": MessageLookupByLibrary.simpleMessage("Medium risk"),
    "ipRiskNoteAmount": MessageLookupByLibrary.simpleMessage(
      "Observed traffic",
    ),
    "ipRiskNoteAmountIsp": MessageLookupByLibrary.simpleMessage(
      "Operator traffic",
    ),
    "ipRiskNoteConnection": MessageLookupByLibrary.simpleMessage("Connection"),
    "ipRiskNoteDirect": m50,
    "ipRiskNoteFootnote": MessageLookupByLibrary.simpleMessage(
      "This assessment covers web traffic only; other traffic may carry a different risk.",
    ),
    "ipRiskNoteGeneric": MessageLookupByLibrary.simpleMessage(
      "The fraud score (0–100) reflects the share of web traffic from this IP that Scamalytics suspects to be fraudulent.",
    ),
    "ipRiskNoteIndirect": m51,
    "ipRiskNoteOwner": MessageLookupByLibrary.simpleMessage("Owner"),
    "ipRiskNoteProxying": MessageLookupByLibrary.simpleMessage(
      "May be relaying traffic from elsewhere; the actual user could be anywhere",
    ),
    "ipRiskNoteShare": MessageLookupByLibrary.simpleMessage("Suspected fraud"),
    "ipRiskNoteTitle": MessageLookupByLibrary.simpleMessage(
      "About the fraud score",
    ),
    "ipRiskNoteWarningHigh": MessageLookupByLibrary.simpleMessage(
      "Web traffic from this IP is likely to come from fraudsters.",
    ),
    "ipRiskNoteWarningVeryHigh": MessageLookupByLibrary.simpleMessage(
      "Web traffic from this IP is very likely to come from fraudsters.",
    ),
    "ipRiskParseFailed": MessageLookupByLibrary.simpleMessage(
      "The risk result could not be read. Please try again later.",
    ),
    "ipRiskProxyType": MessageLookupByLibrary.simpleMessage("Proxy type"),
    "ipRiskPublicProxy": MessageLookupByLibrary.simpleMessage("Public proxy"),
    "ipRiskResidentialProxy": MessageLookupByLibrary.simpleMessage(
      "Residential proxy",
    ),
    "ipRiskScore": MessageLookupByLibrary.simpleMessage("Fraud score"),
    "ipRiskSearchRobot": MessageLookupByLibrary.simpleMessage(
      "Search engine robot",
    ),
    "ipRiskServer": MessageLookupByLibrary.simpleMessage("Server"),
    "ipRiskShareAlmostAll": MessageLookupByLibrary.simpleMessage("Almost all"),
    "ipRiskShareLittle": MessageLookupByLibrary.simpleMessage("Very little"),
    "ipRiskShareSome": MessageLookupByLibrary.simpleMessage("Some"),
    "ipRiskSource": MessageLookupByLibrary.simpleMessage("Source"),
    "ipRiskTorExit": MessageLookupByLibrary.simpleMessage("Tor exit node"),
    "ipRiskVeryHigh": MessageLookupByLibrary.simpleMessage("Very high risk"),
    "ipRiskWebProxy": MessageLookupByLibrary.simpleMessage("Web proxy"),
    "ipcidr": MessageLookupByLibrary.simpleMessage("IP/CIDR"),
    "iperfAddressHint": MessageLookupByLibrary.simpleMessage(
      "Server address, e.g. 192.168.1.5",
    ),
    "iperfAddressRequired": MessageLookupByLibrary.simpleMessage(
      "Enter a server address",
    ),
    "iperfAddresses": MessageLookupByLibrary.simpleMessage("This device"),
    "iperfBandwidth": MessageLookupByLibrary.simpleMessage("Send rate"),
    "iperfBidir": MessageLookupByLibrary.simpleMessage("Both"),
    "iperfClient": MessageLookupByLibrary.simpleMessage("Client"),
    "iperfCommands": MessageLookupByLibrary.simpleMessage("iperf3 commands"),
    "iperfConnecting": MessageLookupByLibrary.simpleMessage("Connecting…"),
    "iperfDirection": MessageLookupByLibrary.simpleMessage("Direction"),
    "iperfDone": MessageLookupByLibrary.simpleMessage("Test complete"),
    "iperfDuration": MessageLookupByLibrary.simpleMessage("Duration"),
    "iperfErrorBusy": MessageLookupByLibrary.simpleMessage(
      "The server is busy with another test. Try again later",
    ),
    "iperfErrorInterrupted": MessageLookupByLibrary.simpleMessage(
      "The test was interrupted",
    ),
    "iperfErrorListen": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t start the server. Check that no other app is using this port, or pick another port, then try again.",
    ),
    "iperfErrorPortInUse": m52,
    "iperfErrorProtocol": MessageLookupByLibrary.simpleMessage(
      "Unexpected response. The other side may not be an iPerf3 server",
    ),
    "iperfErrorRefused": MessageLookupByLibrary.simpleMessage(
      "Connection refused. Make sure the iPerf3 server is running",
    ),
    "iperfErrorServer": m53,
    "iperfErrorTimeout": MessageLookupByLibrary.simpleMessage(
      "Connection timed out. Check the address and network",
    ),
    "iperfErrorUdp": MessageLookupByLibrary.simpleMessage(
      "UDP handshake failed. It may be blocked by a firewall",
    ),
    "iperfErrorUnreachable": MessageLookupByLibrary.simpleMessage(
      "Can\'t reach the server",
    ),
    "iperfFirewallTip": MessageLookupByLibrary.simpleMessage(
      "If other devices can\'t connect, allow incoming connections for the AngelaMihomo core in your system firewall.",
    ),
    "iperfLostPackets": m54,
    "iperfNoAddress": MessageLookupByLibrary.simpleMessage(
      "No LAN address found. Make sure Wi-Fi or Ethernet is connected",
    ),
    "iperfParallel": MessageLookupByLibrary.simpleMessage("Streams"),
    "iperfPeer": MessageLookupByLibrary.simpleMessage("Peer"),
    "iperfPort": MessageLookupByLibrary.simpleMessage("Port"),
    "iperfPortInvalid": MessageLookupByLibrary.simpleMessage(
      "Enter a port between 1 and 65535",
    ),
    "iperfProtocol": MessageLookupByLibrary.simpleMessage("Protocol"),
    "iperfReady": MessageLookupByLibrary.simpleMessage(
      "Enter a server address or scan a QR code to start",
    ),
    "iperfReceive": MessageLookupByLibrary.simpleMessage("Receive"),
    "iperfResult": MessageLookupByLibrary.simpleMessage("Result"),
    "iperfRetest": MessageLookupByLibrary.simpleMessage("Test again"),
    "iperfRetransmits": MessageLookupByLibrary.simpleMessage("Retransmits"),
    "iperfRtt": MessageLookupByLibrary.simpleMessage("RTT"),
    "iperfRunning": MessageLookupByLibrary.simpleMessage("Testing"),
    "iperfScan": MessageLookupByLibrary.simpleMessage("Scan to connect"),
    "iperfScanHint": MessageLookupByLibrary.simpleMessage(
      "Scan with Angela Mihomo on another device to connect in one tap",
    ),
    "iperfScanInvalid": MessageLookupByLibrary.simpleMessage(
      "This isn\'t an iPerf3 connection QR code",
    ),
    "iperfScanned": m55,
    "iperfSeconds": m56,
    "iperfSend": MessageLookupByLibrary.simpleMessage("Send"),
    "iperfServer": MessageLookupByLibrary.simpleMessage("Server"),
    "iperfServerListening": m57,
    "iperfServerOff": MessageLookupByLibrary.simpleMessage(
      "Server is not running",
    ),
    "iperfServerOffHint": MessageLookupByLibrary.simpleMessage(
      "Once started, other devices can scan the QR code or enter this device\'s address to connect",
    ),
    "iperfServerStart": MessageLookupByLibrary.simpleMessage("Start server"),
    "iperfServerStop": MessageLookupByLibrary.simpleMessage("Stop server"),
    "iperfServerTip": MessageLookupByLibrary.simpleMessage(
      "The server only runs while this page is open and stops when you leave. The screen stays on while it runs.",
    ),
    "iperfStart": MessageLookupByLibrary.simpleMessage("Start test"),
    "iperfStopFailed": MessageLookupByLibrary.simpleMessage(
      "Failed to stop the iperf server; the port may still be in use",
    ),
    "iperfStreams": m58,
    "iperfTest": MessageLookupByLibrary.simpleMessage("iPerf3 Tool"),
    "iperfTestDesc": MessageLookupByLibrary.simpleMessage(
      "Measure the real speed between two devices, e.g. phone and PC on your LAN (iperf3 compatible)",
    ),
    "iperfTestDescShort": MessageLookupByLibrary.simpleMessage(
      "Real speed between two devices",
    ),
    "iperfThroughput": MessageLookupByLibrary.simpleMessage("Throughput"),
    "iperfTransferred": MessageLookupByLibrary.simpleMessage("Data"),
    "iperfUdpUnavailable": MessageLookupByLibrary.simpleMessage(
      "The UDP port is in use, so only TCP tests are available.",
    ),
    "iperfWaiting": MessageLookupByLibrary.simpleMessage(
      "Waiting for a client",
    ),
    "ipv6Desc": MessageLookupByLibrary.simpleMessage(
      "Enable IPv6 traffic routing",
    ),
    "ipv6InboundDesc": MessageLookupByLibrary.simpleMessage(
      "Allow IPv6 inbound",
    ),
    "isp": MessageLookupByLibrary.simpleMessage("ISP"),
    "itemsCount": m59,
    "joinGroups": MessageLookupByLibrary.simpleMessage("Add to proxy groups"),
    "just": MessageLookupByLibrary.simpleMessage("Just now"),
    "keepAliveIntervalDesc": MessageLookupByLibrary.simpleMessage(
      "TCP keep-alive interval",
    ),
    "keepDockIcon": MessageLookupByLibrary.simpleMessage("Keep in Dock"),
    "keepDockIconDesc": MessageLookupByLibrary.simpleMessage(
      "Keep the app icon in the Dock",
    ),
    "key": MessageLookupByLibrary.simpleMessage("Key"),
    "lanSharing": MessageLookupByLibrary.simpleMessage("LAN Sharing"),
    "landingNode": MessageLookupByLibrary.simpleMessage("Landing node"),
    "landingNodeDesc": MessageLookupByLibrary.simpleMessage(
      "Connects through the chosen front proxy and joins the selected proxy groups",
    ),
    "language": MessageLookupByLibrary.simpleMessage("Language"),
    "largeRuleSetTip": MessageLookupByLibrary.simpleMessage(
      "Large rule sets use more memory",
    ),
    "lastEdit": MessageLookupByLibrary.simpleMessage("Last edited"),
    "lastGenerated": MessageLookupByLibrary.simpleMessage("Last generated"),
    "layout": MessageLookupByLibrary.simpleMessage("Layout"),
    "leftClickBehavior": MessageLookupByLibrary.simpleMessage("Left Click"),
    "legacyBackupCredentialsWarning": MessageLookupByLibrary.simpleMessage(
      "This backup comes from an older version: the WebDAV credentials in it were only lightly obscured, not really encrypted, so anyone who can read the backup file can recover them. Treat old backup files like plaintext passwords — keep them private or delete them, and change the WebDAV password if an old backup may have been shared.",
    ),
    "light": MessageLookupByLibrary.simpleMessage("Light"),
    "limitedUnlock": MessageLookupByLibrary.simpleMessage("Originals Only"),
    "lineWrap": MessageLookupByLibrary.simpleMessage("Wrap Lines"),
    "linkOpenFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t open the link. Copy it and open it in a browser.",
    ),
    "listEmptyDesc": MessageLookupByLibrary.simpleMessage(
      "This list is empty. Tap + at the bottom right to add an entry.",
    ),
    "listen": MessageLookupByLibrary.simpleMessage("Listen"),
    "liveConnections": MessageLookupByLibrary.simpleMessage("Live Connections"),
    "liveHeap": MessageLookupByLibrary.simpleMessage("Live Heap"),
    "loadingFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load. Please try again.",
    ),
    "loadingTimedOut": MessageLookupByLibrary.simpleMessage(
      "Loading timed out. Check the connection and try again.",
    ),
    "local": MessageLookupByLibrary.simpleMessage("Local"),
    "localBackupDesc": MessageLookupByLibrary.simpleMessage(
      "Backup data locally",
    ),
    "localFile": MessageLookupByLibrary.simpleMessage("Local File"),
    "localPing": MessageLookupByLibrary.simpleMessage("Local Ping"),
    "localPingAverage": MessageLookupByLibrary.simpleMessage("Average"),
    "localPingBytes": m60,
    "localPingClosed": MessageLookupByLibrary.simpleMessage("Port closed"),
    "localPingCount": MessageLookupByLibrary.simpleMessage("Count"),
    "localPingDesc": MessageLookupByLibrary.simpleMessage(
      "Without the proxy, test whether an address answers, its latency and packet loss",
    ),
    "localPingDescShort": MessageLookupByLibrary.simpleMessage(
      "Direct latency and packet loss",
    ),
    "localPingDone": MessageLookupByLibrary.simpleMessage("Ping finished"),
    "localPingErrorDenied": MessageLookupByLibrary.simpleMessage(
      "ICMP is not permitted on this system. Try TCP or UDP ping",
    ),
    "localPingErrorNetwork": MessageLookupByLibrary.simpleMessage(
      "Unable to send ping packets",
    ),
    "localPingErrorResolve": MessageLookupByLibrary.simpleMessage(
      "Could not resolve the domain",
    ),
    "localPingFailed": MessageLookupByLibrary.simpleMessage(
      "Could not send the ping. Check the network connection, then try again.",
    ),
    "localPingFrom": m61,
    "localPingGateway": MessageLookupByLibrary.simpleMessage("Gateway"),
    "localPingListLimit": m62,
    "localPingMax": MessageLookupByLibrary.simpleMessage("Max"),
    "localPingMin": MessageLookupByLibrary.simpleMessage("Min"),
    "localPingReady": MessageLookupByLibrary.simpleMessage(
      "Choose a target to start",
    ),
    "localPingReceived": MessageLookupByLibrary.simpleMessage("Received"),
    "localPingResolving": MessageLookupByLibrary.simpleMessage("Resolving"),
    "localPingResult": MessageLookupByLibrary.simpleMessage("Ping result"),
    "localPingRttSummary": m63,
    "localPingRunning": MessageLookupByLibrary.simpleMessage("Pinging"),
    "localPingSent": MessageLookupByLibrary.simpleMessage("Sent"),
    "localPingSize": MessageLookupByLibrary.simpleMessage("Packet size"),
    "localPingStart": MessageLookupByLibrary.simpleMessage("Start ping"),
    "localPingStats": m64,
    "localPingSummary": m65,
    "localPingTargetHint": MessageLookupByLibrary.simpleMessage(
      "Domain or IP address",
    ),
    "localPingTcpTip": MessageLookupByLibrary.simpleMessage(
      "TCP ping measures connection setup time. A refused connection also means the host is reachable",
    ),
    "localPingTimeout": MessageLookupByLibrary.simpleMessage(
      "Request timed out",
    ),
    "localPingUdpTip": MessageLookupByLibrary.simpleMessage(
      "Port 53 sends a DNS query and waits for the answer. Most other ports never reply, so a timeout does not mean the host is down",
    ),
    "localPingUnreachable": MessageLookupByLibrary.simpleMessage(
      "Destination unreachable",
    ),
    "localRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "Restore data from file",
    ),
    "locate": MessageLookupByLibrary.simpleMessage("Locate"),
    "lockProxy": MessageLookupByLibrary.simpleMessage("Lock Node"),
    "log": MessageLookupByLibrary.simpleMessage("Log"),
    "logClearFailed": MessageLookupByLibrary.simpleMessage(
      "Logs could not be fully cleared and may reappear after restart",
    ),
    "logLevel": MessageLookupByLibrary.simpleMessage("Log Level"),
    "logLevelDebugDesc": MessageLookupByLibrary.simpleMessage(
      "The most verbose level, including debug output; for troubleshooting.",
    ),
    "logLevelDebugHint": m66,
    "logLevelErrorDesc": MessageLookupByLibrary.simpleMessage("Errors only."),
    "logLevelInfoDesc": MessageLookupByLibrary.simpleMessage(
      "Routine running records and anything more severe.",
    ),
    "logLevelSilentDesc": MessageLookupByLibrary.simpleMessage(
      "No core logs at all.",
    ),
    "logLevelWarningDesc": MessageLookupByLibrary.simpleMessage(
      "Warnings and errors only.",
    ),
    "logcat": MessageLookupByLibrary.simpleMessage("Log Capture"),
    "logcatDesc": MessageLookupByLibrary.simpleMessage(
      "Show log capture entry",
    ),
    "logs": MessageLookupByLibrary.simpleMessage("Logs"),
    "logsDesc": MessageLookupByLibrary.simpleMessage("View captured logs"),
    "logsTest": MessageLookupByLibrary.simpleMessage("Logs Test"),
    "loopback": MessageLookupByLibrary.simpleMessage("Loopback Unlock"),
    "loopbackDesc": MessageLookupByLibrary.simpleMessage(
      "UWP loopback unlocking tool",
    ),
    "loopbackLaunchFailed": MessageLookupByLibrary.simpleMessage(
      "The loopback unlock tool could not start. Please run as administrator and retry.",
    ),
    "loopbackProtection": MessageLookupByLibrary.simpleMessage(
      "Loopback Protection",
    ),
    "loopbackProtectionDesc": MessageLookupByLibrary.simpleMessage(
      "Block loopback traffic from errors",
    ),
    "loose": MessageLookupByLibrary.simpleMessage("Loose"),
    "managedBundled": m67,
    "managedMode": MessageLookupByLibrary.simpleMessage("Managed mode"),
    "managedModeDesc": MessageLookupByLibrary.simpleMessage(
      "Generate proxy groups and rules with the built-in script; when off, routing follows the subscription as written",
    ),
    "managedNodeTip": MessageLookupByLibrary.simpleMessage(
      "When the region group does not exist, the node is used as a regular node.",
    ),
    "managedOptions": MessageLookupByLibrary.simpleMessage("Default options"),
    "managedOptionsDesc": m68,
    "managedRestoreTip": MessageLookupByLibrary.simpleMessage(
      "Restore the built-in script and regenerate all merged subscriptions?",
    ),
    "managedVersion": MessageLookupByLibrary.simpleMessage("Version"),
    "manualInput": MessageLookupByLibrary.simpleMessage("Manual input"),
    "manualRefreshIp": MessageLookupByLibrary.simpleMessage("Refresh IP"),
    "maximize": MessageLookupByLibrary.simpleMessage("Maximize"),
    "mediaBatchAll": MessageLookupByLibrary.simpleMessage("All nodes"),
    "mediaBatchAllDesc": MessageLookupByLibrary.simpleMessage(
      "Every node, excluding DIRECT",
    ),
    "mediaBatchGroup": MessageLookupByLibrary.simpleMessage("Test"),
    "mediaBatchNoNodes": MessageLookupByLibrary.simpleMessage(
      "No nodes to test",
    ),
    "mediaBatchScope": MessageLookupByLibrary.simpleMessage(
      "Choose what to test",
    ),
    "mediaBatchSummary": m69,
    "mediaBatchTest": MessageLookupByLibrary.simpleMessage("Batch Node Test"),
    "mediaUnlock": MessageLookupByLibrary.simpleMessage("Unlock Check"),
    "mediaUnlockColorfulIcons": MessageLookupByLibrary.simpleMessage(
      "Show colored icons by default",
    ),
    "mediaUnlockColorfulIconsDesc": MessageLookupByLibrary.simpleMessage(
      "Show platform icons in brand colors instead of monochrome.",
    ),
    "mediaUnlockDisplaySettings": MessageLookupByLibrary.simpleMessage(
      "Display Settings",
    ),
    "mediaUnlockExtraDetails": MessageLookupByLibrary.simpleMessage(
      "Show more IP details",
    ),
    "mediaUnlockExtraDetailsDesc": MessageLookupByLibrary.simpleMessage(
      "Show extra details for each platform in the results, such as region and IP type.",
    ),
    "mediaUnlockFailed": MessageLookupByLibrary.simpleMessage("Check failed"),
    "mediaUnlockMiscSettings": MessageLookupByLibrary.simpleMessage(
      "Misc Settings",
    ),
    "mediaUnlockMoreStreamingPlatforms": MessageLookupByLibrary.simpleMessage(
      "More Streaming Unlock Items",
    ),
    "mediaUnlockMoreStreamingPlatformsDesc":
        MessageLookupByLibrary.simpleMessage(
          "Also check the extended streaming list, beyond the common platforms.",
        ),
    "mediaUnlockPinnedSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "Pin up to 3 items on widget",
    ),
    "mediaUnlockProxyFailed": MessageLookupByLibrary.simpleMessage(
      "The check channel could not start; nothing was checked this round",
    ),
    "mediaUnlockRefreshByCategory": MessageLookupByLibrary.simpleMessage(
      "Partially refresh based on current category",
    ),
    "mediaUnlockRefreshByCategoryDesc": MessageLookupByLibrary.simpleMessage(
      "Refresh one category at a time instead of all platforms at once.",
    ),
    "mediaUnlockRefreshOnNodeChange": MessageLookupByLibrary.simpleMessage(
      "Auto refresh on node change",
    ),
    "mediaUnlockRefreshOnNodeChangeDesc": MessageLookupByLibrary.simpleMessage(
      "Re-run the unlock checks automatically when the selected node changes.",
    ),
    "mediaUnlockRunAll": MessageLookupByLibrary.simpleMessage("Test All"),
    "mediaUnlockSelectLimit": MessageLookupByLibrary.simpleMessage(
      "You can select up to 3 items",
    ),
    "mediaUnlockTitle": MessageLookupByLibrary.simpleMessage("Unlock Check"),
    "mediaUnlocked": MessageLookupByLibrary.simpleMessage("Unlocked"),
    "memoryAlreadyOptimal": MessageLookupByLibrary.simpleMessage(
      "Memory already optimal",
    ),
    "memoryAndRuntime": MessageLookupByLibrary.simpleMessage(
      "Memory & Runtime",
    ),
    "memoryFreed": m70,
    "memoryGcUnknown": MessageLookupByLibrary.simpleMessage(
      "Memory cleanup ran but the result could not be confirmed",
    ),
    "memoryInfo": MessageLookupByLibrary.simpleMessage("Memory"),
    "memoryInfoDesc": MessageLookupByLibrary.simpleMessage(
      "The current memory information value displayed is the dynamic stack memory usage of the core during runtime, not the complete APP memory statistics, for reference only.",
    ),
    "mergeProfile": MessageLookupByLibrary.simpleMessage("Subscription merge"),
    "mergeProfileDesc": MessageLookupByLibrary.simpleMessage(
      "Merge multiple subscriptions and manage routing in one place",
    ),
    "mergeProfileUnavailable": MessageLookupByLibrary.simpleMessage(
      "At least two profiles are needed to merge",
    ),
    "merged": MessageLookupByLibrary.simpleMessage("Merged"),
    "mergedSubscriptionName": m71,
    "messageTest": MessageLookupByLibrary.simpleMessage("Message Test"),
    "messageTestTip": MessageLookupByLibrary.simpleMessage(
      "This is a message.",
    ),
    "min": MessageLookupByLibrary.simpleMessage("Min"),
    "minimize": MessageLookupByLibrary.simpleMessage("Minimize"),
    "minimizeOnExit": MessageLookupByLibrary.simpleMessage("Minimize on Exit"),
    "minimizeOnExitDesc": MessageLookupByLibrary.simpleMessage(
      "Override default exit behavior",
    ),
    "minutes": m72,
    "mixedPort": MessageLookupByLibrary.simpleMessage("Mixed Port"),
    "mode": MessageLookupByLibrary.simpleMessage("Mode"),
    "modeDirectDesc": MessageLookupByLibrary.simpleMessage(
      "Send all traffic directly without any proxy.",
    ),
    "modeExplicitApplyUncertain": m73,
    "modeExplicitNotApplied": MessageLookupByLibrary.simpleMessage(
      "Rule mode / system explicit rules not applied: no active profile or TUN setup unavailable",
    ),
    "modeGlobalDesc": MessageLookupByLibrary.simpleMessage(
      "Send all traffic through the selected proxy group.",
    ),
    "modeRuleDesc": MessageLookupByLibrary.simpleMessage(
      "Route by rules: each connection follows the rule it matches.",
    ),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("Monochrome"),
    "months": m74,
    "more": MessageLookupByLibrary.simpleMessage("More"),
    "moreIpInfo": MessageLookupByLibrary.simpleMessage("More IP Information"),
    "mrsCopyRawLink": MessageLookupByLibrary.simpleMessage(
      "Copy as GitHub Raw link",
    ),
    "mrsCopyUrl": MessageLookupByLibrary.simpleMessage("Copy URL"),
    "mrsLookup": MessageLookupByLibrary.simpleMessage("MRS Lookup"),
    "mrsLookupDesc": MessageLookupByLibrary.simpleMessage(
      "Enter a domain or IP to see which routing rule sets cover it — and why a site goes via proxy or direct",
    ),
    "mrsLookupDescShort": MessageLookupByLibrary.simpleMessage(
      "See which rule sets cover a domain",
    ),
    "mrsLookupHint": MessageLookupByLibrary.simpleMessage("Domain or IP"),
    "mrsMissing": MessageLookupByLibrary.simpleMessage(
      "Bundled BundleMRS not found",
    ),
    "mrsNoMatch": MessageLookupByLibrary.simpleMessage("No rule set matched"),
    "mrsPrepareFailed": MessageLookupByLibrary.simpleMessage(
      "Failed to load the bundled rule sets. Restart the app and try again.",
    ),
    "mrsReferenced": MessageLookupByLibrary.simpleMessage("In use"),
    "mrsResolveDns": MessageLookupByLibrary.simpleMessage(
      "Resolve domains with DNS rules",
    ),
    "mrsResolveDnsDesc": MessageLookupByLibrary.simpleMessage(
      "When on, domains are resolved to IPs with the current DNS config and the IPs are matched too",
    ),
    "mrsRules": m75,
    "mrsTapAction": MessageLookupByLibrary.simpleMessage("Tap action"),
    "mrsVia": m76,
    "mrsViewRules": MessageLookupByLibrary.simpleMessage("View rules"),
    "mtuCustomDesc": MessageLookupByLibrary.simpleMessage(
      "Enter an MTU value manually.",
    ),
    "mtuJumboDesc": MessageLookupByLibrary.simpleMessage(
      "Jumbo frames: fewer packets, but the whole link must support 9000.",
    ),
    "mtuMediumDesc": MessageLookupByLibrary.simpleMessage(
      "A larger MTU that balances overhead and compatibility.",
    ),
    "name": MessageLookupByLibrary.simpleMessage("Name"),
    "nameSort": MessageLookupByLibrary.simpleMessage("Sort by Name"),
    "nameserver": MessageLookupByLibrary.simpleMessage("Nameserver"),
    "nameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Resolve domain names",
    ),
    "nameserverPolicy": MessageLookupByLibrary.simpleMessage(
      "Nameserver Policy",
    ),
    "nameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "Specify domain-specific nameservers",
    ),
    "natCopyResult": MessageLookupByLibrary.simpleMessage("Copy Result"),
    "natDescBlocked": MessageLookupByLibrary.simpleMessage(
      "No STUN reply. UDP may be blocked by a firewall, your ISP or the outbound node.",
    ),
    "natDescCone": MessageLookupByLibrary.simpleMessage(
      "Most P2P and online games work fine. This server can\'t tell exactly which of NAT1–3 you have; try another server for a precise result.",
    ),
    "natDescFullCone": MessageLookupByLibrary.simpleMessage(
      "NAT1: any external host can reach you. Best for P2P, gaming and voice calls.",
    ),
    "natDescOpen": MessageLookupByLibrary.simpleMessage(
      "No NAT in between. Peers can reach you directly, which is ideal for P2P and gaming.",
    ),
    "natDescPortRestricted": MessageLookupByLibrary.simpleMessage(
      "NAT3: only the exact address and port you contacted can reply. Some P2P or gaming may need a relay.",
    ),
    "natDescRestricted": MessageLookupByLibrary.simpleMessage(
      "NAT2: only addresses you contacted can reply. Most P2P and games work well.",
    ),
    "natDescSymmetric": MessageLookupByLibrary.simpleMessage(
      "NAT4: every destination gets a different mapped port. P2P is hard and usually needs a relay.",
    ),
    "natDescUnknown": MessageLookupByLibrary.simpleMessage(
      "Unable to determine the NAT type.",
    ),
    "natErrorUnavailable": MessageLookupByLibrary.simpleMessage(
      "Unable to reach the STUN server",
    ),
    "natErrorUnsupported": MessageLookupByLibrary.simpleMessage(
      "The selected outbound does not support UDP",
    ),
    "natExternalIp": MessageLookupByLibrary.simpleMessage("External IP"),
    "natExternalPort": MessageLookupByLibrary.simpleMessage("External Port"),
    "natFiltering": MessageLookupByLibrary.simpleMessage("Filtering"),
    "natLocalIp": MessageLookupByLibrary.simpleMessage("Local IP"),
    "natMapping": MessageLookupByLibrary.simpleMessage("Mapping"),
    "natMappingAddress": MessageLookupByLibrary.simpleMessage(
      "Address-dependent",
    ),
    "natMappingAddressPort": MessageLookupByLibrary.simpleMessage(
      "Address and port-dependent",
    ),
    "natMappingDependent": MessageLookupByLibrary.simpleMessage(
      "Destination-dependent",
    ),
    "natMappingIndependent": MessageLookupByLibrary.simpleMessage(
      "Endpoint-independent",
    ),
    "natPhaseBinding": MessageLookupByLibrary.simpleMessage("Binding"),
    "natPhaseFiltering": MessageLookupByLibrary.simpleMessage("Filtering"),
    "natPhaseMapping": MessageLookupByLibrary.simpleMessage("Mapping"),
    "natPortPreserve": MessageLookupByLibrary.simpleMessage(
      "Port Preservation",
    ),
    "natPreserved": MessageLookupByLibrary.simpleMessage("Preserved"),
    "natProxyTip": MessageLookupByLibrary.simpleMessage(
      "Through a proxy, the result reflects the outbound node side NAT, not your local network.",
    ),
    "natRandomized": MessageLookupByLibrary.simpleMessage("Randomized"),
    "natReady": MessageLookupByLibrary.simpleMessage(
      "Tap the button below to start",
    ),
    "natResult": MessageLookupByLibrary.simpleMessage("Result"),
    "natRetest": MessageLookupByLibrary.simpleMessage("Detect Again"),
    "natServer": MessageLookupByLibrary.simpleMessage("STUN Server"),
    "natServerCustom": MessageLookupByLibrary.simpleMessage("Custom Server"),
    "natServerHint": MessageLookupByLibrary.simpleMessage(
      "host:port, e.g. stun.example.com:3478",
    ),
    "natServerInvalid": MessageLookupByLibrary.simpleMessage(
      "Enter a valid host:port",
    ),
    "natStart": MessageLookupByLibrary.simpleMessage("Start Detection"),
    "natTest": MessageLookupByLibrary.simpleMessage("NAT Detection"),
    "natTestDesc": MessageLookupByLibrary.simpleMessage(
      "Find your NAT type — it decides whether games and P2P can connect directly",
    ),
    "natTestDescShort": MessageLookupByLibrary.simpleMessage(
      "NAT type and UDP connectivity",
    ),
    "natType": MessageLookupByLibrary.simpleMessage("NAT Type"),
    "natTypeBlocked": MessageLookupByLibrary.simpleMessage("UDP Blocked"),
    "natTypeCone": MessageLookupByLibrary.simpleMessage("Cone NAT"),
    "natTypeFullCone": MessageLookupByLibrary.simpleMessage("Full Cone NAT"),
    "natTypeOpen": MessageLookupByLibrary.simpleMessage("Open Internet"),
    "natTypePortRestricted": MessageLookupByLibrary.simpleMessage(
      "Port Restricted Cone NAT",
    ),
    "natTypeRestricted": MessageLookupByLibrary.simpleMessage(
      "Restricted Cone NAT",
    ),
    "natTypeSymmetric": MessageLookupByLibrary.simpleMessage("Symmetric NAT"),
    "natTypeUnknown": MessageLookupByLibrary.simpleMessage("Unknown"),
    "navBarHapticFeedback": MessageLookupByLibrary.simpleMessage(
      "Motion Feedback",
    ),
    "navBarHapticFeedbackDesc": MessageLookupByLibrary.simpleMessage(
      "Bottom navigation bar animation and haptic feedback",
    ),
    "navConnections": MessageLookupByLibrary.simpleMessage("Connections"),
    "navHome": MessageLookupByLibrary.simpleMessage("Home"),
    "navPalace": MessageLookupByLibrary.simpleMessage("Theme"),
    "navTools": MessageLookupByLibrary.simpleMessage("More"),
    "network": MessageLookupByLibrary.simpleMessage("Network"),
    "networkDesc": MessageLookupByLibrary.simpleMessage(
      "Modify network-related settings",
    ),
    "networkDetection": MessageLookupByLibrary.simpleMessage("Network"),
    "networkErrorRetryLater": MessageLookupByLibrary.simpleMessage(
      "Network error, please try again later",
    ),
    "networkFix": MessageLookupByLibrary.simpleMessage("Network Fix"),
    "networkFixDesc": MessageLookupByLibrary.simpleMessage(
      "Fix system network globe icon issue",
    ),
    "networkFixFailed": MessageLookupByLibrary.simpleMessage(
      "The network fix setting could not be applied. Expand the original message below to view or copy it.",
    ),
    "networkInterface": MessageLookupByLibrary.simpleMessage(
      "Network Interface",
    ),
    "networkMatch": MessageLookupByLibrary.simpleMessage("Network Match"),
    "networkMatchHint": MessageLookupByLibrary.simpleMessage(
      "Enter IP, CIDR or Gateway:IP/CIDR",
    ),
    "networkSpeed": MessageLookupByLibrary.simpleMessage("Network Speed"),
    "networkSpeedNotification": MessageLookupByLibrary.simpleMessage(
      "Speed in Notification",
    ),
    "networkSpeedNotificationDesc": MessageLookupByLibrary.simpleMessage(
      "Show speed and subscription info in notification bar",
    ),
    "networkType": MessageLookupByLibrary.simpleMessage("Network Type"),
    "neutralScheme": MessageLookupByLibrary.simpleMessage("Neutral"),
    "newLogsCount": m77,
    "noAnimation": MessageLookupByLibrary.simpleMessage("Default"),
    "noBackupFileFound": MessageLookupByLibrary.simpleMessage(
      "No backup file found",
    ),
    "noData": MessageLookupByLibrary.simpleMessage("No Data"),
    "noHotKey": MessageLookupByLibrary.simpleMessage("No Hotkeys"),
    "noIcon": MessageLookupByLibrary.simpleMessage("No Icon"),
    "noImportableFiles": MessageLookupByLibrary.simpleMessage(
      "No importable config files were found. Supported: non-empty .yaml, .yml, .json or .txt files.",
    ),
    "noInfo": MessageLookupByLibrary.simpleMessage("No Info"),
    "noMatchedLogs": MessageLookupByLibrary.simpleMessage("No matching logs"),
    "noMoreInfoDesc": MessageLookupByLibrary.simpleMessage("No more info"),
    "noNetwork": MessageLookupByLibrary.simpleMessage("No Network"),
    "noNetworkApp": MessageLookupByLibrary.simpleMessage("No Network App"),
    "noNodePrefix": MessageLookupByLibrary.simpleMessage("No prefix"),
    "noProxy": MessageLookupByLibrary.simpleMessage("No Proxy"),
    "noProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Please create or add a valid profile",
    ),
    "noResolve": MessageLookupByLibrary.simpleMessage("No Resolve"),
    "noSettingsAvailable": MessageLookupByLibrary.simpleMessage(
      "No settings available",
    ),
    "noStatusAvailable": MessageLookupByLibrary.simpleMessage("No Status"),
    "noUsageData": MessageLookupByLibrary.simpleMessage("No usage data"),
    "node": MessageLookupByLibrary.simpleMessage("Node"),
    "nodeAdd": MessageLookupByLibrary.simpleMessage("Add node"),
    "nodeClipboardDesc": MessageLookupByLibrary.simpleMessage(
      "Share links, Base64 and YAML snippets are supported",
    ),
    "nodeCopied": MessageLookupByLibrary.simpleMessage("Copied"),
    "nodeDefinition": MessageLookupByLibrary.simpleMessage(
      "Node definition (YAML)",
    ),
    "nodeExclusion": MessageLookupByLibrary.simpleMessage("Node Exclusion"),
    "nodeExclusionDesc": MessageLookupByLibrary.simpleMessage(
      "Exclude all matched nodes",
    ),
    "nodeExclusionPlaceholder": MessageLookupByLibrary.simpleMessage(
      "HK|Hong Kong|🇭🇰",
    ),
    "nodeExportAll": MessageLookupByLibrary.simpleMessage("Export all as YAML"),
    "nodeFileDesc": MessageLookupByLibrary.simpleMessage(
      "Read nodes from a file",
    ),
    "nodeFrontProxy": MessageLookupByLibrary.simpleMessage("Front proxy"),
    "nodeFrontProxyHint": MessageLookupByLibrary.simpleMessage(
      "Landing nodes dial through this proxy or group; empty means direct",
    ),
    "nodeImport": MessageLookupByLibrary.simpleMessage("Import nodes"),
    "nodeImportClipboard": MessageLookupByLibrary.simpleMessage(
      "From clipboard",
    ),
    "nodeImportEmpty": MessageLookupByLibrary.simpleMessage(
      "No valid nodes found",
    ),
    "nodeImportFile": MessageLookupByLibrary.simpleMessage("From file"),
    "nodeImportImage": MessageLookupByLibrary.simpleMessage("From QR image"),
    "nodeImportNothing": MessageLookupByLibrary.simpleMessage(
      "Nothing importable was found",
    ),
    "nodeImportPaste": MessageLookupByLibrary.simpleMessage("Paste text"),
    "nodeImportPasteHint": MessageLookupByLibrary.simpleMessage(
      "One link per line, a Base64 blob, or YAML",
    ),
    "nodeImportResultDesc": m78,
    "nodeImportResultTitle": MessageLookupByLibrary.simpleMessage(
      "Import result",
    ),
    "nodeImportScan": MessageLookupByLibrary.simpleMessage("Scan QR code"),
    "nodeImportSkipped": m79,
    "nodeInvalidDefinition": MessageLookupByLibrary.simpleMessage(
      "Not a complete node: a name, type, server and port are required",
    ),
    "nodeLibrary": MessageLookupByLibrary.simpleMessage("Node library"),
    "nodeLibraryEmpty": MessageLookupByLibrary.simpleMessage(
      "No nodes yet. Import the first one from the + menu",
    ),
    "nodeLibraryMountDesc": MessageLookupByLibrary.simpleMessage(
      "Saved single nodes, front proxies and sharing",
    ),
    "nodeManualDesc": MessageLookupByLibrary.simpleMessage(
      "Share links, Base64 and YAML are supported",
    ),
    "nodeName": MessageLookupByLibrary.simpleMessage("Node name"),
    "nodePrefix": MessageLookupByLibrary.simpleMessage("Node prefix"),
    "nodePrefixValue": m80,
    "nodeQrcodeDesc": MessageLookupByLibrary.simpleMessage(
      "Scan a node share QR code",
    ),
    "nodeRole": MessageLookupByLibrary.simpleMessage("Node role"),
    "nodeShareUri": MessageLookupByLibrary.simpleMessage("Copy node link"),
    "nodeShareYaml": MessageLookupByLibrary.simpleMessage("Copy YAML"),
    "nodeShareYamlOnly": MessageLookupByLibrary.simpleMessage(
      "This node type has no link form; nothing was copied. Use YAML instead",
    ),
    "nodeSwitchFailedRestored": MessageLookupByLibrary.simpleMessage(
      "Node switch failed; the previous node was restored. Update the subscription, then switch again.",
    ),
    "nodeTestFailed": MessageLookupByLibrary.simpleMessage("Unreachable"),
    "nodesSort": MessageLookupByLibrary.simpleMessage("Node Sorting"),
    "none": MessageLookupByLibrary.simpleMessage("None"),
    "notRecommended": MessageLookupByLibrary.simpleMessage("Not Recommended"),
    "notSelectedTip": MessageLookupByLibrary.simpleMessage(
      "Current proxy group cannot be selected.",
    ),
    "notUnlocked": MessageLookupByLibrary.simpleMessage("Not Unlocked"),
    "notificationHighPriority": MessageLookupByLibrary.simpleMessage(
      "High Priority",
    ),
    "notificationHighPriorityDesc": MessageLookupByLibrary.simpleMessage(
      "Foreground high-priority notification",
    ),
    "notificationHighPriorityTip": MessageLookupByLibrary.simpleMessage(
      "High-priority notifications can alleviate background core keep-alive issues on some customized systems. If your VPN service is currently running normally, it is recommended to keep this option disabled. Are you sure you want to enable it?",
    ),
    "ntp": MessageLookupByLibrary.simpleMessage("NTP"),
    "ntpDesc": MessageLookupByLibrary.simpleMessage("Use NTP time service"),
    "ntpInterval": MessageLookupByLibrary.simpleMessage("Update Interval"),
    "ntpPort": MessageLookupByLibrary.simpleMessage("Port"),
    "ntpServer": MessageLookupByLibrary.simpleMessage("Server"),
    "ntpStatus": MessageLookupByLibrary.simpleMessage("Status"),
    "ntpStatusDesc": MessageLookupByLibrary.simpleMessage(
      "Enable NTP time service",
    ),
    "nullNodeDesc": MessageLookupByLibrary.simpleMessage(
      "No nodes yet, add one first",
    ),
    "nullProfileDesc": MessageLookupByLibrary.simpleMessage(
      "No profile. Please add one.",
    ),
    "nullTip": m81,
    "nullUdpConnections": MessageLookupByLibrary.simpleMessage(
      "No UDP connections",
    ),
    "numberRangeInvalid": m82,
    "numberTip": m83,
    "officialChannel": MessageLookupByLibrary.simpleMessage("Official channel"),
    "officialWebsite": MessageLookupByLibrary.simpleMessage("Official website"),
    "oneColumn": MessageLookupByLibrary.simpleMessage("1 Column"),
    "onlinePanel": MessageLookupByLibrary.simpleMessage("Online Panel"),
    "onlyIcon": MessageLookupByLibrary.simpleMessage("Icon Only"),
    "onlyOtherApps": MessageLookupByLibrary.simpleMessage(
      "Third-Party Apps Only",
    ),
    "onlyShow": m84,
    "onlyStatisticsProxy": MessageLookupByLibrary.simpleMessage(
      "Proxy Traffic Only",
    ),
    "onlyStatisticsProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Only record proxy traffic",
    ),
    "openDashboard": MessageLookupByLibrary.simpleMessage("Open Zashboard"),
    "openRouterAdmin": MessageLookupByLibrary.simpleMessage("Open Gateway"),
    "openSettings": MessageLookupByLibrary.simpleMessage("Open Settings"),
    "operationFailedDetail": MessageLookupByLibrary.simpleMessage(
      "The operation failed and the cause could not be identified. Expand the original message below to view or copy it.",
    ),
    "operatorOrAsn": MessageLookupByLibrary.simpleMessage("Organization / ASN"),
    "options": MessageLookupByLibrary.simpleMessage("Options"),
    "organizationDomain": MessageLookupByLibrary.simpleMessage(
      "Organization / Domain",
    ),
    "other": MessageLookupByLibrary.simpleMessage("Other"),
    "otherSettings": MessageLookupByLibrary.simpleMessage("Enhanced Tools"),
    "otherSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "Modify enhanced tool settings",
    ),
    "outboundMode": MessageLookupByLibrary.simpleMessage("Outbound Mode"),
    "override": MessageLookupByLibrary.simpleMessage("Override"),
    "overrideDesc": MessageLookupByLibrary.simpleMessage(
      "Override proxy configurations",
    ),
    "overrideDestination": MessageLookupByLibrary.simpleMessage(
      "Override Destination",
    ),
    "overrideDestinationDesc": MessageLookupByLibrary.simpleMessage(
      "Route by the sniffed real domain",
    ),
    "overrideDns": MessageLookupByLibrary.simpleMessage("Override DNS"),
    "overrideDnsDesc": MessageLookupByLibrary.simpleMessage(
      "Override profile\'s DNS settings",
    ),
    "overrideExperimental": MessageLookupByLibrary.simpleMessage(
      "Override Experimental",
    ),
    "overrideExperimentalDesc": MessageLookupByLibrary.simpleMessage(
      "Override profile\'s Experimental settings",
    ),
    "overrideNtp": MessageLookupByLibrary.simpleMessage("Override NTP"),
    "overrideNtpDesc": MessageLookupByLibrary.simpleMessage(
      "Override profile\'s NTP settings",
    ),
    "overrideOriginRules": MessageLookupByLibrary.simpleMessage(
      "Override Original Rules",
    ),
    "overrideSniffer": MessageLookupByLibrary.simpleMessage("Override Sniffer"),
    "overrideSnifferDesc": MessageLookupByLibrary.simpleMessage(
      "Override profile\'s Sniffer settings",
    ),
    "overrideTestUrl": MessageLookupByLibrary.simpleMessage("Override Config"),
    "overrideTunnel": MessageLookupByLibrary.simpleMessage("Override Tunnel"),
    "overrideTunnelDesc": MessageLookupByLibrary.simpleMessage(
      "Override profile\'s Tunnel settings",
    ),
    "packageListPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "Permission denied. Cannot access app list.",
    ),
    "packageListPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "Permission to access installed apps is required. Grant now?",
    ),
    "palette": MessageLookupByLibrary.simpleMessage("Palette"),
    "parsePureIp": MessageLookupByLibrary.simpleMessage("Parse Pure IP"),
    "parsePureIpDesc": MessageLookupByLibrary.simpleMessage(
      "Identify targets even with IP only",
    ),
    "password": MessageLookupByLibrary.simpleMessage("Password"),
    "paste": MessageLookupByLibrary.simpleMessage("Paste"),
    "pianoWave": MessageLookupByLibrary.simpleMessage("Piano Wave"),
    "pin": MessageLookupByLibrary.simpleMessage("Pin"),
    "pleaseBindWebDAV": MessageLookupByLibrary.simpleMessage(
      "Please bind WebDAV",
    ),
    "pleaseCloseSystemProxyFirst": MessageLookupByLibrary.simpleMessage(
      "Please close System Proxy first",
    ),
    "pleaseCloseTunFirst": MessageLookupByLibrary.simpleMessage(
      "Please close TUN first",
    ),
    "pleaseEnterScriptName": MessageLookupByLibrary.simpleMessage(
      "Please enter a script name",
    ),
    "pleaseInputAdminPassword": MessageLookupByLibrary.simpleMessage(
      "Please enter the admin password",
    ),
    "pleaseUploadFile": MessageLookupByLibrary.simpleMessage(
      "Please upload a file",
    ),
    "pleaseUploadValidQrcode": MessageLookupByLibrary.simpleMessage(
      "Please upload a valid QR code",
    ),
    "port": MessageLookupByLibrary.simpleMessage("Port"),
    "portConflictTip": MessageLookupByLibrary.simpleMessage(
      "Please enter a different port",
    ),
    "portTip": m85,
    "pouringHourGlass": MessageLookupByLibrary.simpleMessage(
      "Pouring Hourglass",
    ),
    "pouringHourGlassRefined": MessageLookupByLibrary.simpleMessage(
      "Refined Hourglass",
    ),
    "powerSwitch": MessageLookupByLibrary.simpleMessage("Power"),
    "preferH3Desc": MessageLookupByLibrary.simpleMessage(
      "Prioritize DoH HTTP/3",
    ),
    "pressKeyboard": MessageLookupByLibrary.simpleMessage("Press a key"),
    "preview": MessageLookupByLibrary.simpleMessage("Preview"),
    "privacyCopyMasked": MessageLookupByLibrary.simpleMessage(
      "Privacy mode on — copied the masked value, not the original.",
    ),
    "privacyMode": MessageLookupByLibrary.simpleMessage("Privacy Mode"),
    "privacyModeAlreadyOn": MessageLookupByLibrary.simpleMessage(
      "Privacy mode is already on — tap the banner at the top to turn it off.",
    ),
    "privacyModeDesc": MessageLookupByLibrary.simpleMessage(
      "Mask sensitive info for screenshots",
    ),
    "privacyModeOnBanner": MessageLookupByLibrary.simpleMessage(
      "Privacy mode on — names and addresses are masked. Tap to turn off.",
    ),
    "privacyModeTitleHint": MessageLookupByLibrary.simpleMessage(
      "Long-press or right-click to enter privacy mode",
    ),
    "privacyPermInstallBody": MessageLookupByLibrary.simpleMessage(
      "This app declares Android\'s REQUEST_INSTALL_PACKAGES permission only so it can hand a downloaded, verified update package to the system installer when you choose to update in the app. It never installs anything silently: Android shows its own confirmation, and you can decline. No other package is installed by this permission.",
    ),
    "privacyPermInstallTitle": MessageLookupByLibrary.simpleMessage(
      "Install updates (Android)",
    ),
    "privacyPermLocalNetworkBody": MessageLookupByLibrary.simpleMessage(
      "This app declares Android\'s ACCESS_LOCAL_NETWORK permission so the core can reach devices on your own local network — for example a home router, NAS, printer or another device on your tailnet — when your rules send that traffic direct or through the built-in Tailscale entry. It is not used to scan or inventory your network, and nothing about your local devices is uploaded or written into backups or logs.",
    ),
    "privacyPermLocalNetworkTitle": MessageLookupByLibrary.simpleMessage(
      "Local network access (Android)",
    ),
    "privacyPermissionsTitle": MessageLookupByLibrary.simpleMessage(
      "Permissions",
    ),
    "privateIp": MessageLookupByLibrary.simpleMessage(
      "Private / LAN IP Address",
    ),
    "process": MessageLookupByLibrary.simpleMessage("Process"),
    "processPath": MessageLookupByLibrary.simpleMessage("Process Path"),
    "processPriorityFailed": MessageLookupByLibrary.simpleMessage(
      "Setting the process priority failed. Expand the original message below to view or copy it.",
    ),
    "profile": MessageLookupByLibrary.simpleMessage("Profile"),
    "profileAndRules": MessageLookupByLibrary.simpleMessage("Profile & Rules"),
    "profileAutoUpdateFailed": m86,
    "profileAutoUpdateFailedMore": m87,
    "profileAutoUpdateIntervalInvalidValidationDesc":
        MessageLookupByLibrary.simpleMessage("Please enter a valid interval"),
    "profileAutoUpdateIntervalNullValidationDesc":
        MessageLookupByLibrary.simpleMessage("Please enter update interval"),
    "profileCurrent": MessageLookupByLibrary.simpleMessage("Current"),
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "Profile modified. Disable auto-update?",
    ),
    "profileImportFailed": m88,
    "profileManage": MessageLookupByLibrary.simpleMessage("Profile management"),
    "profileNameNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Please enter a profile name",
    ),
    "profileParseErrorDesc": MessageLookupByLibrary.simpleMessage(
      "The profile could not be parsed. Its content may be damaged or in an unsupported format; re-import it, or get a fresh copy from your provider.",
    ),
    "profileSwitchFailedReason": m89,
    "profileSwitchFailedRollbackReason": m90,
    "profileSwitchMode": MessageLookupByLibrary.simpleMessage(
      "Profile Switching",
    ),
    "profileSyncSummary": m91,
    "profileSyncSummaryWithFailures": m92,
    "profileUpdateFailed": m93,
    "profileUrlInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Enter a complete URL starting with http:// or https://.",
    ),
    "profileUrlNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Please enter a profile URL",
    ),
    "profiles": MessageLookupByLibrary.simpleMessage("Profiles"),
    "profilesSort": MessageLookupByLibrary.simpleMessage("Profile Sorting"),
    "progress": MessageLookupByLibrary.simpleMessage("Progress"),
    "project": MessageLookupByLibrary.simpleMessage("Project"),
    "projectLinks": MessageLookupByLibrary.simpleMessage("Project Links"),
    "providerSideLoadEmpty": MessageLookupByLibrary.simpleMessage(
      "The selected file is empty; nothing was loaded",
    ),
    "providerSideLoadSeeded": m94,
    "providerSideLoaded": m95,
    "providerUpdated": m96,
    "providerVerifiedLatest": m97,
    "providers": MessageLookupByLibrary.simpleMessage("Providers"),
    "providersCount": m98,
    "providersNoneToUpdate": MessageLookupByLibrary.simpleMessage(
      "No providers to update",
    ),
    "providersNoneToUpdateProxy": MessageLookupByLibrary.simpleMessage(
      "No proxy sets to update",
    ),
    "providersNoneToUpdateRule": MessageLookupByLibrary.simpleMessage(
      "No rule sets to update",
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
    "provinceAndCity": MessageLookupByLibrary.simpleMessage("Province / City"),
    "proxies": MessageLookupByLibrary.simpleMessage("Proxies"),
    "proxiesCount": MessageLookupByLibrary.simpleMessage("Proxies"),
    "proxiesGuideTitle": MessageLookupByLibrary.simpleMessage("Proxies Guide"),
    "proxiesSetting": MessageLookupByLibrary.simpleMessage("Proxy Settings"),
    "proxy": MessageLookupByLibrary.simpleMessage("Proxy"),
    "proxyChains": MessageLookupByLibrary.simpleMessage("Proxy Chains"),
    "proxyGroup": MessageLookupByLibrary.simpleMessage("Proxy Group"),
    "proxyGroupsCount": MessageLookupByLibrary.simpleMessage("Proxy Groups"),
    "proxyNameserver": MessageLookupByLibrary.simpleMessage("Proxy Nameserver"),
    "proxyNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Resolve proxy node domains",
    ),
    "proxyPort": MessageLookupByLibrary.simpleMessage("Proxy Port"),
    "proxyPortDesc": MessageLookupByLibrary.simpleMessage(
      "Set the Clash listening port",
    ),
    "proxyProviderNodes": MessageLookupByLibrary.simpleMessage(
      "Provider Nodes",
    ),
    "proxyProviders": MessageLookupByLibrary.simpleMessage("Proxy Providers"),
    "proxyProvidersCount": MessageLookupByLibrary.simpleMessage(
      "Proxy Providers",
    ),
    "proxyTraffic": MessageLookupByLibrary.simpleMessage("Proxy traffic"),
    "pulse": MessageLookupByLibrary.simpleMessage("Pulse"),
    "pulsingGrid": MessageLookupByLibrary.simpleMessage("Pulsing Grid"),
    "pumpingHeart": MessageLookupByLibrary.simpleMessage("Pumping Heart"),
    "pureBlackMode": MessageLookupByLibrary.simpleMessage("Pure Black Mode"),
    "pureBlackModeDesc": MessageLookupByLibrary.simpleMessage(
      "Pure black page background in dark mode",
    ),
    "qrcode": MessageLookupByLibrary.simpleMessage("QR Code"),
    "qrcodeDesc": MessageLookupByLibrary.simpleMessage(
      "Scan QR code to import profile",
    ),
    "quicGoDisableEcn": MessageLookupByLibrary.simpleMessage(
      "Disable QUIC ECN",
    ),
    "quicGoDisableEcnDesc": MessageLookupByLibrary.simpleMessage(
      "QUIC without congestion marks",
    ),
    "quicGoDisableGso": MessageLookupByLibrary.simpleMessage(
      "Disable QUIC GSO",
    ),
    "quicGoDisableGsoDesc": MessageLookupByLibrary.simpleMessage(
      "QUIC without segmentation offload",
    ),
    "quicPortSniffer": MessageLookupByLibrary.simpleMessage(
      "QUIC Port Sniffing",
    ),
    "quickResponse": MessageLookupByLibrary.simpleMessage("Quick Response"),
    "quickResponseDesc": MessageLookupByLibrary.simpleMessage(
      "Close connections on network change or node switch",
    ),
    "rainbowScheme": MessageLookupByLibrary.simpleMessage("Rainbow"),
    "realTimeSpeed": MessageLookupByLibrary.simpleMessage("Real-time Speed"),
    "reclaimableMemory": MessageLookupByLibrary.simpleMessage("Reclaimable"),
    "recordDelayHistory": MessageLookupByLibrary.simpleMessage(
      "Record Delay History",
    ),
    "recordDelayHistoryDesc": MessageLookupByLibrary.simpleMessage(
      "Keep the last 7 days of test results on this device only",
    ),
    "recovery": MessageLookupByLibrary.simpleMessage("Restore"),
    "recoveryAll": MessageLookupByLibrary.simpleMessage("Restore All Data"),
    "recoveryDecryptedTip": MessageLookupByLibrary.simpleMessage(
      "Decrypted and restored with the current password",
    ),
    "recoveryProfiles": MessageLookupByLibrary.simpleMessage(
      "Restore Profiles Only",
    ),
    "recoveryStrategy": MessageLookupByLibrary.simpleMessage(
      "Recovery Strategy",
    ),
    "recoveryStrategyCompatibleDesc": MessageLookupByLibrary.simpleMessage(
      "Merge the backup into the current data, keeping what can be kept.",
    ),
    "recoveryStrategyDesc_compatible": MessageLookupByLibrary.simpleMessage(
      "Keep local items, merge backup by ID",
    ),
    "recoveryStrategyDesc_override": MessageLookupByLibrary.simpleMessage(
      "Clear local items and replace with backup",
    ),
    "recoveryStrategyOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "Replace the current data with the backup entirely.",
    ),
    "recoveryStrategy_compatible": MessageLookupByLibrary.simpleMessage(
      "Compatible",
    ),
    "recoveryStrategy_override": MessageLookupByLibrary.simpleMessage(
      "Override",
    ),
    "recoverySuccess": MessageLookupByLibrary.simpleMessage(
      "Restore Successful",
    ),
    "redirPort": MessageLookupByLibrary.simpleMessage("Redir Port"),
    "redo": MessageLookupByLibrary.simpleMessage("Redo"),
    "refreshAppList": MessageLookupByLibrary.simpleMessage("Refresh App List"),
    "refreshAppListConfirm": MessageLookupByLibrary.simpleMessage(
      "Refresh the app list?",
    ),
    "regExp": MessageLookupByLibrary.simpleMessage("RegExp"),
    "regenerate": MessageLookupByLibrary.simpleMessage("Regenerate"),
    "regexInvalid": MessageLookupByLibrary.simpleMessage(
      "Invalid regular expression",
    ),
    "regionGroups": MessageLookupByLibrary.simpleMessage("Region groups"),
    "regionGroupsTip": MessageLookupByLibrary.simpleMessage(
      "Regions without matching nodes are skipped; nodes that match no region go to 其他节点 (other nodes)",
    ),
    "regionName": MessageLookupByLibrary.simpleMessage("Region Name"),
    "regionRegex": MessageLookupByLibrary.simpleMessage("Matching Regex"),
    "registerWarp": MessageLookupByLibrary.simpleMessage(
      "Register Cloudflare WARP",
    ),
    "registerWarpDesc": MessageLookupByLibrary.simpleMessage(
      "Create a WireGuard landing node",
    ),
    "registerWarpFailed": MessageLookupByLibrary.simpleMessage(
      "WARP registration failed",
    ),
    "registerWarpTip": m108,
    "regularNode": MessageLookupByLibrary.simpleMessage("Regular node"),
    "regularNodeDesc": MessageLookupByLibrary.simpleMessage(
      "Connects directly and joins the selected proxy groups",
    ),
    "reject": MessageLookupByLibrary.simpleMessage("Block"),
    "relatedSettings": MessageLookupByLibrary.simpleMessage("Related Settings"),
    "remainingTraffic": MessageLookupByLibrary.simpleMessage("Remaining"),
    "remote": MessageLookupByLibrary.simpleMessage("Remote"),
    "remoteBackupDesc": MessageLookupByLibrary.simpleMessage(
      "Backup data to WebDAV",
    ),
    "remoteDestination": MessageLookupByLibrary.simpleMessage(
      "Remote Destination",
    ),
    "remoteRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "Restore data from WebDAV",
    ),
    "remove": MessageLookupByLibrary.simpleMessage("Remove"),
    "rename": MessageLookupByLibrary.simpleMessage("Rename"),
    "replace": MessageLookupByLibrary.simpleMessage("Replace"),
    "replaceAll": MessageLookupByLibrary.simpleMessage("Replace All"),
    "request": MessageLookupByLibrary.simpleMessage("Request"),
    "reset": MessageLookupByLibrary.simpleMessage("Reset"),
    "resetIconCache": MessageLookupByLibrary.simpleMessage("Reset Icon Cache"),
    "resetIconCacheDesc": MessageLookupByLibrary.simpleMessage(
      "Reset the local icon cache? This is safe, the app will fetch icons from their remote links again automatically.",
    ),
    "resetTip": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to reset?",
    ),
    "resizeTile": MessageLookupByLibrary.simpleMessage("Resize tile"),
    "resourceBundled": MessageLookupByLibrary.simpleMessage("Bundled"),
    "resourceChannel": MessageLookupByLibrary.simpleMessage("Channel"),
    "resources": MessageLookupByLibrary.simpleMessage("External Resources"),
    "resourcesDesc": MessageLookupByLibrary.simpleMessage(
      "View external resources and rule sets",
    ),
    "respectRules": MessageLookupByLibrary.simpleMessage("Respect Rules"),
    "respectRulesDesc": MessageLookupByLibrary.simpleMessage(
      "DNS follows the routing rules too",
    ),
    "restart": MessageLookupByLibrary.simpleMessage("Restart"),
    "restartApp": MessageLookupByLibrary.simpleMessage("Restart App"),
    "restartCoreDesc": MessageLookupByLibrary.simpleMessage(
      "Manually restart the core?",
    ),
    "restartCoreFailedSolution": MessageLookupByLibrary.simpleMessage(
      "What to do: wait a few seconds and try again; if it keeps failing, fully quit the app and reopen it; if it still fails, send us a screenshot of this message.",
    ),
    "restartCoreTitle": MessageLookupByLibrary.simpleMessage("Restart Core"),
    "restartTip": MessageLookupByLibrary.simpleMessage(
      "Restart TUN for changes to take effect",
    ),
    "restore": MessageLookupByLibrary.simpleMessage("Restore"),
    "restoreBundled": MessageLookupByLibrary.simpleMessage(
      "Restore built-in version",
    ),
    "restoreDefaults": MessageLookupByLibrary.simpleMessage("Restore defaults"),
    "restoreInProgress": MessageLookupByLibrary.simpleMessage(
      "A restore is already in progress. Please wait for it to finish.",
    ),
    "restoreStageApplying": MessageLookupByLibrary.simpleMessage(
      "Applying the backup, please keep the app open…",
    ),
    "restoreStageDecrypting": MessageLookupByLibrary.simpleMessage(
      "Decrypting and reading the backup…",
    ),
    "restoreStageDownloading": m109,
    "restoreStageListing": MessageLookupByLibrary.simpleMessage(
      "Fetching the backup list from the server…",
    ),
    "retry": MessageLookupByLibrary.simpleMessage("Retry"),
    "rightClickBehavior": MessageLookupByLibrary.simpleMessage("Right Click"),
    "ring": MessageLookupByLibrary.simpleMessage("Ring"),
    "ripple": MessageLookupByLibrary.simpleMessage("Ripple"),
    "rootDaemonWatch": MessageLookupByLibrary.simpleMessage("Rule Watchdog"),
    "rootDaemonWatchDesc": MessageLookupByLibrary.simpleMessage(
      "While a root mode runs, re-apply its rules when addresses or tethering interfaces change, and sweep leftovers after a crash.",
    ),
    "rootEbpfHelp": MessageLookupByLibrary.simpleMessage(
      "This kernel does not expose eBPF, so BPF2SOCKS cannot run. Pick another root mode, or use a kernel with eBPF enabled.",
    ),
    "rootGuide": MessageLookupByLibrary.simpleMessage("Operation Guide"),
    "rootGuideNotes": MessageLookupByLibrary.simpleMessage("Notes"),
    "rootGuidePrereq": MessageLookupByLibrary.simpleMessage("Prerequisites"),
    "rootGuideScenes": MessageLookupByLibrary.simpleMessage("When to use it"),
    "rootGuideSteps": MessageLookupByLibrary.simpleMessage(
      "How to enable and switch",
    ),
    "rootGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "Troubleshooting",
    ),
    "rootNoRootHelp": MessageLookupByLibrary.simpleMessage(
      "No root access: grant this app superuser rights in your root manager (Magisk, KernelSU or APatch), then try again.",
    ),
    "rootStatusEbpfNo": MessageLookupByLibrary.simpleMessage(
      "eBPF: not supported",
    ),
    "rootStatusEbpfOk": MessageLookupByLibrary.simpleMessage("eBPF: supported"),
    "rootStatusNoRoot": MessageLookupByLibrary.simpleMessage(
      "Root access: not available",
    ),
    "rootStatusRooted": MessageLookupByLibrary.simpleMessage(
      "Root access: granted",
    ),
    "rotatingCircle": MessageLookupByLibrary.simpleMessage("Rotating Circle"),
    "rotatingPlain": MessageLookupByLibrary.simpleMessage("Rotating Plain"),
    "routeAddCount": m110,
    "routeCategoryAi": MessageLookupByLibrary.simpleMessage("AI"),
    "routeCategoryDeveloper": MessageLookupByLibrary.simpleMessage("Developer"),
    "routeCategoryFinance": MessageLookupByLibrary.simpleMessage("Finance"),
    "routeCategoryGaming": MessageLookupByLibrary.simpleMessage("Gaming"),
    "routeCategorySocial": MessageLookupByLibrary.simpleMessage("Social"),
    "routeCategoryStreaming": MessageLookupByLibrary.simpleMessage("Streaming"),
    "routeCategoryTech": MessageLookupByLibrary.simpleMessage("Tech"),
    "routeNameInvalid": MessageLookupByLibrary.simpleMessage(
      "Name cannot contain commas or line breaks",
    ),
    "routeRemoveCount": m111,
    "routeTarget": MessageLookupByLibrary.simpleMessage("Default target"),
    "routeTrace": MessageLookupByLibrary.simpleMessage("Route Trace"),
    "routeTraceChain": MessageLookupByLibrary.simpleMessage("Proxy Chain"),
    "routeTraceCheckedRules": MessageLookupByLibrary.simpleMessage(
      "Checked Rules",
    ),
    "routeTraceDesc": MessageLookupByLibrary.simpleMessage(
      "Trace a domain through the app: how it resolves, which rule it hits, and whether it ends up proxied or direct",
    ),
    "routeTraceDescShort": MessageLookupByLibrary.simpleMessage(
      "Trace how a domain resolves and routes",
    ),
    "routeTraceDns": MessageLookupByLibrary.simpleMessage("DNS Resolution"),
    "routeTraceDnsBy": m112,
    "routeTraceDnsIp": MessageLookupByLibrary.simpleMessage(
      "The target is an IP, no resolution needed",
    ),
    "routeTraceDnsSkipped": MessageLookupByLibrary.simpleMessage(
      "No IP resolution was needed while matching",
    ),
    "routeTraceFinal": MessageLookupByLibrary.simpleMessage("Final Outbound"),
    "routeTraceHint": MessageLookupByLibrary.simpleMessage("Domain, IP or URL"),
    "routeTraceHostsHit": m113,
    "routeTraceInput": MessageLookupByLibrary.simpleMessage("Target"),
    "routeTraceModeDirect": MessageLookupByLibrary.simpleMessage(
      "Direct mode: all traffic goes direct",
    ),
    "routeTraceModeGlobal": MessageLookupByLibrary.simpleMessage(
      "Global mode: all traffic uses GLOBAL",
    ),
    "routeTraceNoMatch": MessageLookupByLibrary.simpleMessage(
      "No rule matched, using DIRECT",
    ),
    "routeTraceRules": MessageLookupByLibrary.simpleMessage("Rule Matching"),
    "routeTraceRulesSummary": m114,
    "routeTraceRulesTotal": m115,
    "routeTraceSkipMissing": MessageLookupByLibrary.simpleMessage(
      "Skipped, target not found",
    ),
    "routeTraceSkipPass": MessageLookupByLibrary.simpleMessage(
      "Skipped by PASS",
    ),
    "routeTraceSkipUdp": MessageLookupByLibrary.simpleMessage(
      "Skipped, no UDP support",
    ),
    "routeTraceStopped": MessageLookupByLibrary.simpleMessage(
      "Proxy is not running, route trace is unavailable",
    ),
    "routeTraceTrigger": MessageLookupByLibrary.simpleMessage("Triggered DNS"),
    "routeTraceTruncated": MessageLookupByLibrary.simpleMessage(
      "Only the first 3000 rules are shown",
    ),
    "routeTraceUdpUnsupported": MessageLookupByLibrary.simpleMessage(
      "This outbound does not support UDP",
    ),
    "routeTraceViewRules": MessageLookupByLibrary.simpleMessage(
      "View checked rules",
    ),
    "rule": MessageLookupByLibrary.simpleMessage("Rule"),
    "ruleAdded": MessageLookupByLibrary.simpleMessage("Rule added and applied"),
    "ruleAlreadyExists": MessageLookupByLibrary.simpleMessage(
      "This rule already exists",
    ),
    "ruleCount": m116,
    "ruleCountIncluded": m117,
    "ruleDescAnd": MessageLookupByLibrary.simpleMessage(
      "All sub-conditions must match: ((A),(B)).",
    ),
    "ruleDescDomain": MessageLookupByLibrary.simpleMessage(
      "Matches this exact domain only.",
    ),
    "ruleDescDomainKeyword": MessageLookupByLibrary.simpleMessage(
      "Matches domains containing this text.",
    ),
    "ruleDescDomainRegex": MessageLookupByLibrary.simpleMessage(
      "Matches domains by regular expression.",
    ),
    "ruleDescDomainSuffix": MessageLookupByLibrary.simpleMessage(
      "Matches this domain and all its subdomains.",
    ),
    "ruleDescDscp": MessageLookupByLibrary.simpleMessage(
      "Matches the DSCP value.",
    ),
    "ruleDescDstPort": MessageLookupByLibrary.simpleMessage(
      "Matches the destination port.",
    ),
    "ruleDescGeoip": MessageLookupByLibrary.simpleMessage(
      "Matches the destination IP\'s country/region code.",
    ),
    "ruleDescGeosite": MessageLookupByLibrary.simpleMessage(
      "Matches a GeoSite category, e.g. cn or google.",
    ),
    "ruleDescInName": MessageLookupByLibrary.simpleMessage(
      "Matches the inbound name.",
    ),
    "ruleDescInPort": MessageLookupByLibrary.simpleMessage(
      "Matches the inbound (listening) port.",
    ),
    "ruleDescInType": MessageLookupByLibrary.simpleMessage(
      "Matches the inbound type, e.g. SOCKS or TUN.",
    ),
    "ruleDescInUser": MessageLookupByLibrary.simpleMessage(
      "Matches the inbound user name.",
    ),
    "ruleDescIpAsn": MessageLookupByLibrary.simpleMessage(
      "Matches the destination IP\'s ASN number.",
    ),
    "ruleDescIpCidr": MessageLookupByLibrary.simpleMessage(
      "Matches an IPv4 range, e.g. 203.0.113.0/24.",
    ),
    "ruleDescIpCidr6": MessageLookupByLibrary.simpleMessage(
      "Matches an IPv6 range, e.g. 2001:db8::/32.",
    ),
    "ruleDescIpSuffix": MessageLookupByLibrary.simpleMessage(
      "Matches IPs ending with this suffix.",
    ),
    "ruleDescMatch": MessageLookupByLibrary.simpleMessage(
      "Matches everything else (final fallback).",
    ),
    "ruleDescNetwork": MessageLookupByLibrary.simpleMessage(
      "Matches the network type: tcp or udp.",
    ),
    "ruleDescNot": MessageLookupByLibrary.simpleMessage(
      "The sub-condition must not match: ((A)).",
    ),
    "ruleDescOr": MessageLookupByLibrary.simpleMessage(
      "Any sub-condition matches: ((A),(B)).",
    ),
    "ruleDescProcessName": MessageLookupByLibrary.simpleMessage(
      "Matches the process (app) name.",
    ),
    "ruleDescProcessNameRegex": MessageLookupByLibrary.simpleMessage(
      "Matches the process name by regular expression.",
    ),
    "ruleDescProcessPath": MessageLookupByLibrary.simpleMessage(
      "Matches the full process path.",
    ),
    "ruleDescProcessPathRegex": MessageLookupByLibrary.simpleMessage(
      "Matches the process path by regular expression.",
    ),
    "ruleDescRuleSet": MessageLookupByLibrary.simpleMessage(
      "Matches a rule provider (rule set).",
    ),
    "ruleDescSrcGeoip": MessageLookupByLibrary.simpleMessage(
      "Matches the source IP\'s country/region code.",
    ),
    "ruleDescSrcIpAsn": MessageLookupByLibrary.simpleMessage(
      "Matches the source IP\'s ASN number.",
    ),
    "ruleDescSrcIpCidr": MessageLookupByLibrary.simpleMessage(
      "Matches a source IP range.",
    ),
    "ruleDescSrcIpSuffix": MessageLookupByLibrary.simpleMessage(
      "Matches source IPs ending with this suffix.",
    ),
    "ruleDescSrcPort": MessageLookupByLibrary.simpleMessage(
      "Matches the source port.",
    ),
    "ruleDescSubRule": MessageLookupByLibrary.simpleMessage(
      "Hands matching traffic to a sub-rule set.",
    ),
    "ruleDescUid": MessageLookupByLibrary.simpleMessage(
      "Matches the app user ID (UID).",
    ),
    "ruleDirectConfirmAction": MessageLookupByLibrary.simpleMessage(
      "Go direct anyway",
    ),
    "ruleDirectConsequence": MessageLookupByLibrary.simpleMessage(
      "Direct: connects without the proxy. This target is judged domestic, private or tailnet, so direct fits the routing rules.",
    ),
    "ruleDirectForeignWarning": MessageLookupByLibrary.simpleMessage(
      "Warning: this target is not judged domestic. Going direct bypasses the proxy — your real network address is exposed to the target, and this rule overrides the rule that non-China traffic must use the proxy. Go direct anyway?",
    ),
    "ruleDirectWarningTitle": MessageLookupByLibrary.simpleMessage(
      "Bypass the proxy?",
    ),
    "ruleGroupConsequence": MessageLookupByLibrary.simpleMessage(
      "Policy group: traffic for this target goes to the selected group and follows its current choice.",
    ),
    "ruleHits": MessageLookupByLibrary.simpleMessage("Rule hits"),
    "ruleName": MessageLookupByLibrary.simpleMessage("Rule Name"),
    "rulePreviewBody": m118,
    "rulePreviewTitle": MessageLookupByLibrary.simpleMessage("Preview rule"),
    "ruleProviderEntries": MessageLookupByLibrary.simpleMessage("Rule Entries"),
    "ruleProviders": MessageLookupByLibrary.simpleMessage("Rule Providers"),
    "ruleProvidersCount": MessageLookupByLibrary.simpleMessage(
      "Rule Providers",
    ),
    "ruleRejectConsequence": MessageLookupByLibrary.simpleMessage(
      "Reject: blocks this target. Connections to it are cut immediately and apps cannot reach it.",
    ),
    "ruleSendTo": MessageLookupByLibrary.simpleMessage("Send to"),
    "ruleSetFileMismatch": MessageLookupByLibrary.simpleMessage(
      "The rule-set file served for this rule set does not match the type declared in the profile. The file generated by the subscription or converter is usually at fault. What to do: report it to the source, or switch to another source and sync again.",
    ),
    "ruleSetMissing": m119,
    "ruleSets": MessageLookupByLibrary.simpleMessage("Rule sets"),
    "ruleSort": MessageLookupByLibrary.simpleMessage("Rule Order"),
    "ruleTarget": MessageLookupByLibrary.simpleMessage("Rule Target"),
    "ruleTargetDirect": MessageLookupByLibrary.simpleMessage("Direct"),
    "ruleTargetReject": MessageLookupByLibrary.simpleMessage("Reject"),
    "ruleTypeAnd": MessageLookupByLibrary.simpleMessage("AND"),
    "ruleTypeDomain": MessageLookupByLibrary.simpleMessage("Domain"),
    "ruleTypeDomainKeyword": MessageLookupByLibrary.simpleMessage("Keyword"),
    "ruleTypeDomainRegex": MessageLookupByLibrary.simpleMessage("Regex"),
    "ruleTypeDomainSuffix": MessageLookupByLibrary.simpleMessage("Suffix"),
    "ruleTypeDscp": MessageLookupByLibrary.simpleMessage("DSCP"),
    "ruleTypeDstPort": MessageLookupByLibrary.simpleMessage("Dst Port"),
    "ruleTypeGeoip": MessageLookupByLibrary.simpleMessage("GeoIP"),
    "ruleTypeGeosite": MessageLookupByLibrary.simpleMessage("GeoSite"),
    "ruleTypeInName": MessageLookupByLibrary.simpleMessage("In Name"),
    "ruleTypeInPort": MessageLookupByLibrary.simpleMessage("In Port"),
    "ruleTypeInType": MessageLookupByLibrary.simpleMessage("In Type"),
    "ruleTypeInUser": MessageLookupByLibrary.simpleMessage("In User"),
    "ruleTypeIpAsn": MessageLookupByLibrary.simpleMessage("IP ASN"),
    "ruleTypeIpCidr": MessageLookupByLibrary.simpleMessage("IP Range"),
    "ruleTypeIpCidr6": MessageLookupByLibrary.simpleMessage("IPv6 Range"),
    "ruleTypeIpSuffix": MessageLookupByLibrary.simpleMessage("IP Suffix"),
    "ruleTypeMatch": MessageLookupByLibrary.simpleMessage("Match"),
    "ruleTypeNetwork": MessageLookupByLibrary.simpleMessage("Network"),
    "ruleTypeNot": MessageLookupByLibrary.simpleMessage("NOT"),
    "ruleTypeOr": MessageLookupByLibrary.simpleMessage("OR"),
    "ruleTypeProcessName": MessageLookupByLibrary.simpleMessage("Process Name"),
    "ruleTypeProcessNameRegex": MessageLookupByLibrary.simpleMessage(
      "Name Regex",
    ),
    "ruleTypeProcessPath": MessageLookupByLibrary.simpleMessage("Process Path"),
    "ruleTypeProcessPathRegex": MessageLookupByLibrary.simpleMessage(
      "Path Regex",
    ),
    "ruleTypeRuleSet": MessageLookupByLibrary.simpleMessage("Rule Set"),
    "ruleTypeSrcGeoip": MessageLookupByLibrary.simpleMessage("Src GeoIP"),
    "ruleTypeSrcIpAsn": MessageLookupByLibrary.simpleMessage("Src IP ASN"),
    "ruleTypeSrcIpCidr": MessageLookupByLibrary.simpleMessage("Src IP Range"),
    "ruleTypeSrcIpSuffix": MessageLookupByLibrary.simpleMessage(
      "Src IP Suffix",
    ),
    "ruleTypeSrcPort": MessageLookupByLibrary.simpleMessage("Src Port"),
    "ruleTypeSubRule": MessageLookupByLibrary.simpleMessage("Sub Rule"),
    "ruleTypeUid": MessageLookupByLibrary.simpleMessage("UID"),
    "rulesCheckedCount": m120,
    "rulesCount": MessageLookupByLibrary.simpleMessage("Rules"),
    "rulesRemovedCount": m121,
    "rulesetCheckFailed": MessageLookupByLibrary.simpleMessage(
      "Ruleset check failed",
    ),
    "runMode": MessageLookupByLibrary.simpleMessage("Run Mode"),
    "runModeBpf2socks": MessageLookupByLibrary.simpleMessage(
      "BPF2SOCKS (Root)",
    ),
    "runModeBpf2socksDesc": MessageLookupByLibrary.simpleMessage(
      "eBPF captures traffic into the core SOCKS5 port at low overhead. Needs an eBPF-capable kernel.",
    ),
    "runModeDesc": MessageLookupByLibrary.simpleMessage(
      "How the proxy runs on Android. VPN mode needs no root; the other modes run the core as root and must be picked explicitly.",
    ),
    "runModeTproxy": MessageLookupByLibrary.simpleMessage("TPROXY (Root)"),
    "runModeTproxyDesc": MessageLookupByLibrary.simpleMessage(
      "The core runs as root and iptables steers traffic to it transparently. Does not use the VPN slot.",
    ),
    "runModeTun2socks": MessageLookupByLibrary.simpleMessage(
      "TUN2SOCKS (Root)",
    ),
    "runModeTun2socksDesc": MessageLookupByLibrary.simpleMessage(
      "A TUN device feeds traffic into the core SOCKS5 port. A fallback when TUN mode misbehaves.",
    ),
    "runModeTunRoot": MessageLookupByLibrary.simpleMessage("TUN (Root)"),
    "runModeTunRootDesc": MessageLookupByLibrary.simpleMessage(
      "The core runs as root and manages its own TUN device and routes.",
    ),
    "runModeVpn": MessageLookupByLibrary.simpleMessage("VPN Mode"),
    "runModeVpnDesc": MessageLookupByLibrary.simpleMessage(
      "Runs through the Android VPN service. No root needed; this is the default.",
    ),
    "runTime": MessageLookupByLibrary.simpleMessage("Uptime"),
    "runningMode": MessageLookupByLibrary.simpleMessage("Running Mode"),
    "runtimeConfig": MessageLookupByLibrary.simpleMessage("Runtime Config"),
    "rustEngineGuideBody": MessageLookupByLibrary.simpleMessage(
      "What: rule matching — deciding which node each connection uses — is done by the faster Rust engine by default, with the Go engine always checking beside it.\nDefault: on; leave it alone. After each config load a probe check runs first: Rust decides only when its decisions match Go exactly (zero mismatches); any mismatch or an unavailable engine falls the whole set back to Go, with the reason in the log.\nHow: 1. Find the Rust Rule Engine switch on the Enhanced Tools page. 2. Turn it off for pure Go; turn it back on to restore the default replacement. 3. The core reloads automatically and the change applies within seconds; no app restart needed.\nEffect: turning it off does not change routing results, matching just returns to Go speed; turning it on re-runs the probe check before Rust decides. Existing connections are untouched; new ones follow the new state.\nTrouble: if the log shows a Rust fallback warning, read the reason in the warning first; to stop using Rust entirely, turn this switch off. The switch state is stored on this device; restoring a backup will not turn it on for you.",
    ),
    "rustEngineGuideTitle": MessageLookupByLibrary.simpleMessage(
      "Rust Rule Engine Guide",
    ),
    "rustEngineSwitch": MessageLookupByLibrary.simpleMessage(
      "Rust Rule Engine",
    ),
    "rustEngineSwitchDesc": MessageLookupByLibrary.simpleMessage(
      "Rust engine decides rule matching",
    ),
    "rustEngineSwitchFailed": MessageLookupByLibrary.simpleMessage(
      "The Rust engine switch could not be saved; nothing changed.",
    ),
    "rustEngineSwitchOffToast": MessageLookupByLibrary.simpleMessage(
      "Off: after the core reloads, pure Go decides everything.",
    ),
    "rustEngineSwitchOnToast": MessageLookupByLibrary.simpleMessage(
      "On: after the core reloads, a probe check runs first; Rust decides only with zero mismatches, otherwise Go takes over automatically.",
    ),
    "save": MessageLookupByLibrary.simpleMessage("Save"),
    "saveChanges": MessageLookupByLibrary.simpleMessage("Save changes?"),
    "saveTip": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to save?",
    ),
    "script": MessageLookupByLibrary.simpleMessage("Override Script"),
    "scriptDesc": MessageLookupByLibrary.simpleMessage(
      "Configure JavaScript override scripts",
    ),
    "scriptFileEmpty": MessageLookupByLibrary.simpleMessage(
      "The selected script file is empty; nothing was imported.",
    ),
    "scriptOptAcademic": MessageLookupByLibrary.simpleMessage(
      "Academic and research",
    ),
    "scriptOptAddAllNodes": MessageLookupByLibrary.simpleMessage(
      "Add all nodes to routing groups",
    ),
    "scriptOptAllowDirectQuic": MessageLookupByLibrary.simpleMessage(
      "Allow direct QUIC",
    ),
    "scriptOptAutoSelect": MessageLookupByLibrary.simpleMessage("Auto select"),
    "scriptOptBlockForeignQuic": MessageLookupByLibrary.simpleMessage(
      "Block foreign QUIC",
    ),
    "scriptOptBlockWebRtc": MessageLookupByLibrary.simpleMessage(
      "Block WebRTC",
    ),
    "scriptOptFailover": MessageLookupByLibrary.simpleMessage("Failover"),
    "scriptOptFilterHighMultiplier": MessageLookupByLibrary.simpleMessage(
      "Filter high-multiplier nodes",
    ),
    "scriptOptFilterLowMultiplier": MessageLookupByLibrary.simpleMessage(
      "Filter low-multiplier nodes",
    ),
    "scriptOptFilterNonRegion": MessageLookupByLibrary.simpleMessage(
      "Filter non-region nodes",
    ),
    "scriptOptForceTun": MessageLookupByLibrary.simpleMessage("Force TUN"),
    "scriptOptHideRegionManualGroups": MessageLookupByLibrary.simpleMessage(
      "Hide region manual-select groups",
    ),
    "scriptOptHighLowMultiplierGroups": MessageLookupByLibrary.simpleMessage(
      "Generate high/low multiplier groups",
    ),
    "scriptOptLoadBalance": MessageLookupByLibrary.simpleMessage(
      "Load balance",
    ),
    "scriptOptManualSelect": MessageLookupByLibrary.simpleMessage(
      "Manual select",
    ),
    "scriptOptMinimalCnGlobal": MessageLookupByLibrary.simpleMessage(
      "Minimal domestic/global routing",
    ),
    "scriptOptMinimalMode": MessageLookupByLibrary.simpleMessage(
      "Minimal mode",
    ),
    "scriptOptMultiplierGroups": MessageLookupByLibrary.simpleMessage(
      "Generate multiplier groups",
    ),
    "scriptOptPreferCnDns": MessageLookupByLibrary.simpleMessage(
      "Prefer domestic DNS acceleration",
    ),
    "scriptOptPreferIpv6Nodes": MessageLookupByLibrary.simpleMessage(
      "Prefer IPv6 nodes",
    ),
    "scriptOptProxyIpv4First": MessageLookupByLibrary.simpleMessage(
      "Proxy prefers IPv4",
    ),
    "scriptOptProxyIpv6First": MessageLookupByLibrary.simpleMessage(
      "Proxy prefers IPv6",
    ),
    "scriptOptRegionAutoGroups": MessageLookupByLibrary.simpleMessage(
      "Generate region auto-select groups",
    ),
    "scriptOptRemoteTools": MessageLookupByLibrary.simpleMessage(
      "Remote-control tools",
    ),
    "scriptOptResidentialGroups": MessageLookupByLibrary.simpleMessage(
      "Generate residential-node groups",
    ),
    "scriptOtherOptions": MessageLookupByLibrary.simpleMessage(
      "Other Settings",
    ),
    "scriptPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "A script runs only for profiles you assign it to (none by default). It can read and rewrite that profile\'s whole configuration, including node credentials, but has no network or file access. Only assign scripts you trust.",
    ),
    "search": MessageLookupByLibrary.simpleMessage("Search"),
    "searchIcons": MessageLookupByLibrary.simpleMessage("Search icons"),
    "searchRuleSets": MessageLookupByLibrary.simpleMessage("Search rule sets"),
    "searchServices": MessageLookupByLibrary.simpleMessage("Search services"),
    "seconds": MessageLookupByLibrary.simpleMessage("Seconds"),
    "secretCopied": MessageLookupByLibrary.simpleMessage(
      "Secret copied to clipboard",
    ),
    "selectAll": MessageLookupByLibrary.simpleMessage("Select All"),
    "selectBackupVersion": MessageLookupByLibrary.simpleMessage(
      "Select Backup Version",
    ),
    "selectIcon": MessageLookupByLibrary.simpleMessage("Select icon"),
    "selected": MessageLookupByLibrary.simpleMessage("Selected"),
    "selectedCountTitle": m122,
    "serviceReady": MessageLookupByLibrary.simpleMessage("Service Ready"),
    "serviceRunning": MessageLookupByLibrary.simpleMessage("Service Running"),
    "serviceStartStopFailed": m123,
    "setcapFailedFallback": MessageLookupByLibrary.simpleMessage(
      "Could not grant file capabilities, falling back to setuid",
    ),
    "setcapNotInstalledFallback": MessageLookupByLibrary.simpleMessage(
      "setcap is not installed, falling back to setuid",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("Settings"),
    "sharedAddress": MessageLookupByLibrary.simpleMessage("Shared Address"),
    "show": MessageLookupByLibrary.simpleMessage("Show"),
    "showHiddenItems": MessageLookupByLibrary.simpleMessage(
      "Show Hidden Groups",
    ),
    "showMenu": MessageLookupByLibrary.simpleMessage("Open Menu"),
    "showPanel": MessageLookupByLibrary.simpleMessage("Show Window"),
    "showStartSwitch": MessageLookupByLibrary.simpleMessage("Linkage Switch"),
    "showStartSwitchDesc": MessageLookupByLibrary.simpleMessage(
      "Show standalone switch on homepage",
    ),
    "shrink": MessageLookupByLibrary.simpleMessage("Compact"),
    "sidebarFlyout": MessageLookupByLibrary.simpleMessage("Hover Panel"),
    "sidebarFlyoutDelay": MessageLookupByLibrary.simpleMessage("Trigger Delay"),
    "sidebarFlyoutDelayDesc": MessageLookupByLibrary.simpleMessage(
      "How long the pointer hovers over the navigation before the flyout opens.",
    ),
    "sidebarFlyoutDesc": MessageLookupByLibrary.simpleMessage(
      "Show navigation settings hover card",
    ),
    "sidebarFlyoutEntries": MessageLookupByLibrary.simpleMessage("Entries"),
    "sidebarFlyoutOutsideTools": MessageLookupByLibrary.simpleMessage(
      "Only show outside the “Tools” page",
    ),
    "sidebarToggle": MessageLookupByLibrary.simpleMessage("Toggle sidebar"),
    "silentLaunch": MessageLookupByLibrary.simpleMessage("Silent Launch"),
    "silentLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "Start in the background",
    ),
    "size": MessageLookupByLibrary.simpleMessage("Size"),
    "skipDomain": MessageLookupByLibrary.simpleMessage("Skip Domain"),
    "skipDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Traffic for these domains is not inspected and passes as-is",
    ),
    "skipDstAddress": MessageLookupByLibrary.simpleMessage(
      "Skip Destination IP",
    ),
    "skipDstAddressDesc": MessageLookupByLibrary.simpleMessage(
      "Connections to these IPs are not inspected",
    ),
    "skipLocalAuth": MessageLookupByLibrary.simpleMessage(
      "Skip Local Authentication",
    ),
    "skipLocalAuthDesc": MessageLookupByLibrary.simpleMessage(
      "Allow local access without credentials",
    ),
    "skipSrcAddress": MessageLookupByLibrary.simpleMessage("Skip Source IP"),
    "skipSrcAddressDesc": MessageLookupByLibrary.simpleMessage(
      "Connections from these IPs are not inspected",
    ),
    "slow": MessageLookupByLibrary.simpleMessage("Slow"),
    "smartAutoStop": MessageLookupByLibrary.simpleMessage("Smart Auto-Stop"),
    "smartAutoStopDesc": MessageLookupByLibrary.simpleMessage(
      "Stop VPN on specific networks",
    ),
    "smartAutoStopServiceRunning": MessageLookupByLibrary.simpleMessage(
      "Smart Auto-Stop running",
    ),
    "smartDelayLaunch": MessageLookupByLibrary.simpleMessage("Smart Delay"),
    "smartDelayLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "Launch after network connected",
    ),
    "smartNetwork": MessageLookupByLibrary.simpleMessage(
      "Separate history per network",
    ),
    "smartNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "Home Wi-Fi and mobile data keep their own health records",
    ),
    "smartSensitivity": MessageLookupByLibrary.simpleMessage(
      "Switch sensitivity",
    ),
    "smartSensitivityActive": MessageLookupByLibrary.simpleMessage("Active"),
    "smartSensitivityActiveDesc": MessageLookupByLibrary.simpleMessage(
      "Switch sooner when a better node appears",
    ),
    "smartSensitivityBalanced": MessageLookupByLibrary.simpleMessage(
      "Balanced",
    ),
    "smartSensitivityBalancedDesc": MessageLookupByLibrary.simpleMessage(
      "Recommended for most networks",
    ),
    "smartSensitivityLazy": MessageLookupByLibrary.simpleMessage("Lazy"),
    "smartSensitivityLazyDesc": MessageLookupByLibrary.simpleMessage(
      "Switch rarely; only when clearly better",
    ),
    "smartTakeover": MessageLookupByLibrary.simpleMessage("Smart takeover"),
    "smartTakeoverDesc": MessageLookupByLibrary.simpleMessage(
      "Auto groups pick by 7-day health, not just the fastest test",
    ),
    "sniffHost": MessageLookupByLibrary.simpleMessage("Sniffed Host"),
    "sniffer": MessageLookupByLibrary.simpleMessage("Sniffer"),
    "snifferAddressHint": MessageLookupByLibrary.simpleMessage(
      "One address per line",
    ),
    "snifferDesc": MessageLookupByLibrary.simpleMessage(
      "Modify domain sniffer config",
    ),
    "snifferDomainHint": MessageLookupByLibrary.simpleMessage(
      "One domain per line",
    ),
    "snifferPorts": MessageLookupByLibrary.simpleMessage("Ports"),
    "snifferPortsHint": MessageLookupByLibrary.simpleMessage(
      "e.g.: 80, 8080-8880",
    ),
    "snifferStatus": MessageLookupByLibrary.simpleMessage("Status"),
    "snifferStatusDesc": MessageLookupByLibrary.simpleMessage(
      "Enable Sniffer service",
    ),
    "socksPort": MessageLookupByLibrary.simpleMessage("Socks Port"),
    "sort": MessageLookupByLibrary.simpleMessage("Sort"),
    "source": MessageLookupByLibrary.simpleMessage("Source"),
    "sourceIp": MessageLookupByLibrary.simpleMessage("Source IP"),
    "specialProxy": MessageLookupByLibrary.simpleMessage("Special Proxy"),
    "specialRules": MessageLookupByLibrary.simpleMessage("Special Rules"),
    "speedTest": MessageLookupByLibrary.simpleMessage("Speed Test"),
    "speedTestAgain": MessageLookupByLibrary.simpleMessage("Test Again"),
    "speedTestChangeOutbound": MessageLookupByLibrary.simpleMessage(
      "Change Outbound",
    ),
    "speedTestClearHistoryTip": MessageLookupByLibrary.simpleMessage(
      "Clear all speed test history?",
    ),
    "speedTestConnecting": MessageLookupByLibrary.simpleMessage("Connecting"),
    "speedTestConnections": MessageLookupByLibrary.simpleMessage("Connections"),
    "speedTestConnectionsDesc": m124,
    "speedTestCoreStopped": MessageLookupByLibrary.simpleMessage(
      "Not started · Direct test",
    ),
    "speedTestCredit": MessageLookupByLibrary.simpleMessage(
      "Speed test servers are provided by public third parties. Special thanks to Apple, Cloudflare and Speedtest by Ookla.",
    ),
    "speedTestDataUsed": MessageLookupByLibrary.simpleMessage("Data Used"),
    "speedTestDuration": MessageLookupByLibrary.simpleMessage("Test Duration"),
    "speedTestErrorBlocked": MessageLookupByLibrary.simpleMessage(
      "Speed test unavailable",
    ),
    "speedTestErrorBlockedDesc": m125,
    "speedTestErrorNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "Check whether the outbound is available, then retry.",
    ),
    "speedTestErrorRejected": MessageLookupByLibrary.simpleMessage(
      "Blocked by rules",
    ),
    "speedTestErrorRejectedDesc": MessageLookupByLibrary.simpleMessage(
      "The current rules route the test domain to REJECT. Choose another outbound and retry.",
    ),
    "speedTestErrorTimeout": MessageLookupByLibrary.simpleMessage(
      "Speed test timed out",
    ),
    "speedTestErrorUnavailable": MessageLookupByLibrary.simpleMessage(
      "Cannot reach the speed test service",
    ),
    "speedTestExitNode": MessageLookupByLibrary.simpleMessage("Exit Node"),
    "speedTestFollowRules": MessageLookupByLibrary.simpleMessage(
      "Follow Rules",
    ),
    "speedTestHistory": MessageLookupByLibrary.simpleMessage("Test History"),
    "speedTestHistoryEmpty": MessageLookupByLibrary.simpleMessage(
      "No test history yet",
    ),
    "speedTestHistoryRetention": MessageLookupByLibrary.simpleMessage(
      "Kept for 14 days",
    ),
    "speedTestJitter": MessageLookupByLibrary.simpleMessage("Jitter"),
    "speedTestLoadedLatency": MessageLookupByLibrary.simpleMessage(
      "Loaded Latency",
    ),
    "speedTestManual": MessageLookupByLibrary.simpleMessage("Manual"),
    "speedTestMobileDataTip": MessageLookupByLibrary.simpleMessage(
      "You are on mobile data. One test may use hundreds of MB. Continue?",
    ),
    "speedTestMultiThread": MessageLookupByLibrary.simpleMessage("Multi"),
    "speedTestOutbound": MessageLookupByLibrary.simpleMessage("Outbound"),
    "speedTestPacketLoss": MessageLookupByLibrary.simpleMessage("Packet Loss"),
    "speedTestProbing": MessageLookupByLibrary.simpleMessage(
      "Detecting outbound…",
    ),
    "speedTestProtocol": MessageLookupByLibrary.simpleMessage("Protocol"),
    "speedTestProtocolDesc": MessageLookupByLibrary.simpleMessage(
      "HTTP/3 runs over QUIC (UDP); if unavailable it falls back to HTTP/2, and to HTTP/1.1 if HTTP/2 is unavailable too",
    ),
    "speedTestProtocolFallback": m126,
    "speedTestQuality": MessageLookupByLibrary.simpleMessage("Network Quality"),
    "speedTestReady": MessageLookupByLibrary.simpleMessage("Ready"),
    "speedTestRealtime": MessageLookupByLibrary.simpleMessage(
      "Realtime Throughput",
    ),
    "speedTestResponsiveness": MessageLookupByLibrary.simpleMessage(
      "Responsiveness",
    ),
    "speedTestRoute": MessageLookupByLibrary.simpleMessage("Route Rule"),
    "speedTestServer": MessageLookupByLibrary.simpleMessage("Test Server"),
    "speedTestServerAutoDesc": MessageLookupByLibrary.simpleMessage(
      "Automatically select Speedtest server",
    ),
    "speedTestSettings": MessageLookupByLibrary.simpleMessage(
      "Speed Test Settings",
    ),
    "speedTestSingleThread": MessageLookupByLibrary.simpleMessage("Single"),
    "speedTestStart": MessageLookupByLibrary.simpleMessage("Start Test"),
    "speedTestStreams": m127,
    "speedTestSwitchProvider": m128,
    "speedTestUseSystemDns": MessageLookupByLibrary.simpleMessage(
      "Resolve with System DNS",
    ),
    "speedTestUseSystemDnsDesc": MessageLookupByLibrary.simpleMessage(
      "When enabled, the selected speed test server is always resolved with system DNS, which can help in some cases",
    ),
    "spinningCircle": MessageLookupByLibrary.simpleMessage("Spinning Circle"),
    "spinningLines": MessageLookupByLibrary.simpleMessage("Spinning Lines"),
    "squareCircle": MessageLookupByLibrary.simpleMessage("Square Circle"),
    "stackMode": MessageLookupByLibrary.simpleMessage("Stack Mode"),
    "stageAttention": MessageLookupByLibrary.simpleMessage("Check"),
    "stageDns": MessageLookupByLibrary.simpleMessage("DNS"),
    "stageExit": MessageLookupByLibrary.simpleMessage("Exit / target"),
    "stageFailed": MessageLookupByLibrary.simpleMessage("Failed here"),
    "stageGroup": MessageLookupByLibrary.simpleMessage("Policy group"),
    "stageNode": MessageLookupByLibrary.simpleMessage("Node / true chain"),
    "stageOk": MessageLookupByLibrary.simpleMessage("OK"),
    "stageProcess": MessageLookupByLibrary.simpleMessage("Process / app"),
    "stageRule": MessageLookupByLibrary.simpleMessage("Rule"),
    "stageUnknown": MessageLookupByLibrary.simpleMessage("No evidence"),
    "standard": MessageLookupByLibrary.simpleMessage("Standard"),
    "start": MessageLookupByLibrary.simpleMessage("Start"),
    "startSwitchOffLabel": MessageLookupByLibrary.simpleMessage(
      "Text when off",
    ),
    "startSwitchOnLabel": MessageLookupByLibrary.simpleMessage("Text when on"),
    "startSwitchOutlined": MessageLookupByLibrary.simpleMessage("Outlined"),
    "startSwitchPersonalized": MessageLookupByLibrary.simpleMessage(
      "Personalized Display",
    ),
    "startSwitchStyle": MessageLookupByLibrary.simpleMessage("Style"),
    "startSwitchTonal": MessageLookupByLibrary.simpleMessage("Tonal"),
    "startTest": MessageLookupByLibrary.simpleMessage("Delay Test"),
    "startVpn": MessageLookupByLibrary.simpleMessage("Starting..."),
    "status": MessageLookupByLibrary.simpleMessage("Status"),
    "statusDesc": MessageLookupByLibrary.simpleMessage(
      "Uses system DNS when disabled",
    ),
    "stop": MessageLookupByLibrary.simpleMessage("Stop"),
    "stopVpn": MessageLookupByLibrary.simpleMessage("Stopping..."),
    "storageAuditFailed": MessageLookupByLibrary.simpleMessage(
      "Measurement failed. Please retry.",
    ),
    "storageAuditing": MessageLookupByLibrary.simpleMessage(
      "Measuring storage…",
    ),
    "storageCatGeo": MessageLookupByLibrary.simpleMessage("Geo data"),
    "storageCatIconCache": MessageLookupByLibrary.simpleMessage("Icon cache"),
    "storageCatLogs": MessageLookupByLibrary.simpleMessage("Logs"),
    "storageCatOther": MessageLookupByLibrary.simpleMessage("Other data"),
    "storageCatProfiles": MessageLookupByLibrary.simpleMessage("Profiles"),
    "storageCatProviders": MessageLookupByLibrary.simpleMessage(
      "Provider files",
    ),
    "storageCatScripts": MessageLookupByLibrary.simpleMessage("Scripts"),
    "storageCatSnapshots": MessageLookupByLibrary.simpleMessage(
      "Recovery snapshots",
    ),
    "storageCatTemp": MessageLookupByLibrary.simpleMessage("Temp files"),
    "storageCleared": m129,
    "storageClearing": MessageLookupByLibrary.simpleMessage("Clearing…"),
    "storageEmpty": MessageLookupByLibrary.simpleMessage(
      "No measurable storage use yet",
    ),
    "storageTotal": MessageLookupByLibrary.simpleMessage("Total"),
    "storageUsage": MessageLookupByLibrary.simpleMessage("Storage usage"),
    "storageUsageDesc": MessageLookupByLibrary.simpleMessage(
      "Sizes by category; caches clearable",
    ),
    "storeFix": MessageLookupByLibrary.simpleMessage("Store Fix"),
    "storeFixDesc": MessageLookupByLibrary.simpleMessage(
      "Fix Play Store download issues",
    ),
    "strictRoute": MessageLookupByLibrary.simpleMessage("Strict Route"),
    "strictRouteDesc": MessageLookupByLibrary.simpleMessage(
      "Use TUN strict routing mode",
    ),
    "subRule": MessageLookupByLibrary.simpleMessage("Sub Rule"),
    "subdomains": MessageLookupByLibrary.simpleMessage("Subdomains"),
    "submit": MessageLookupByLibrary.simpleMessage("Submit"),
    "subscriptionRemaining": MessageLookupByLibrary.simpleMessage(
      "Subscription remaining",
    ),
    "success": MessageLookupByLibrary.simpleMessage("Success"),
    "switchLabel": MessageLookupByLibrary.simpleMessage("Switch"),
    "switchToDomesticIp": MessageLookupByLibrary.simpleMessage(
      "Get Domestic IP",
    ),
    "sync": MessageLookupByLibrary.simpleMessage("Sync"),
    "syncAll": MessageLookupByLibrary.simpleMessage("Sync All"),
    "syncDelayAnimation": MessageLookupByLibrary.simpleMessage(
      "Sync animation to other pages",
    ),
    "syncFailed": MessageLookupByLibrary.simpleMessage(
      "Sync failed. Check the network and the WebDAV address, user name and password, then try again.",
    ),
    "system": MessageLookupByLibrary.simpleMessage("System"),
    "systemApp": MessageLookupByLibrary.simpleMessage("System App"),
    "systemDns": MessageLookupByLibrary.simpleMessage("DNS"),
    "systemExplicitAdapt": MessageLookupByLibrary.simpleMessage(
      "Adaptive path",
    ),
    "systemExplicitAdaptDesc": MessageLookupByLibrary.simpleMessage(
      "If traffic stalls, check immediately and only switch the manual group carrying it. Two failures on different check addresses are required, then stuck connections are released. Automatic groups can no longer fall back to direct. The subscription is not edited.",
    ),
    "systemExplicitApplyState": MessageLookupByLibrary.simpleMessage(
      "Settings application unconfirmed",
    ),
    "systemExplicitApplyUnconfirmed": m130,
    "systemExplicitBlockAds": MessageLookupByLibrary.simpleMessage("Block ads"),
    "systemExplicitBlockAdsDesc": MessageLookupByLibrary.simpleMessage(
      "Off by default. Rejects ad domains via the Mihomo GEOSITE category-ads-all category. Replaces only same-category ad rules in the profile; unrelated rules remain.",
    ),
    "systemExplicitBlockTunUdp": MessageLookupByLibrary.simpleMessage(
      "Block all UDP inside VPN",
    ),
    "systemExplicitBlockTunUdpDesc": MessageLookupByLibrary.simpleMessage(
      "Off by default. Drops IPv4/IPv6 UDP entering this app’s TUN, including UDP DNS, regardless of routing mode. Calls, video, QUIC, games and DNS may fail. TCP/TLS, disguised traffic and traffic outside the VPN are not covered; inactive when VPN is stopped.",
    ),
    "systemExplicitBlockWebRtc": MessageLookupByLibrary.simpleMessage(
      "Block WebRTC/STUN/TURN",
    ),
    "systemExplicitBlockWebRtcDesc": MessageLookupByLibrary.simpleMessage(
      "Off by default. Rejects hostnames containing stun/turn and Google STUN by domain, plus UDP 3478-3480, 5349-5355 and 19302-19305. May disrupt calls; disguised traffic is not covered, so it cannot block all WebRTC.",
    ),
    "systemExplicitChinaDirect": MessageLookupByLibrary.simpleMessage(
      "China IPs and domains direct",
    ),
    "systemExplicitChinaDirectDesc": MessageLookupByLibrary.simpleMessage(
      "Uses Mihomo GEOIP/GEOSITE China rules. Replaces only same-category China IP/domain rules; unrelated rules remain.",
    ),
    "systemExplicitDirectExceptionModeDesc":
        MessageLookupByLibrary.simpleMessage(
          "China direct and LAN direct only work in rule mode; they contradict global/direct routing. Switching restores your saved choices. Interception options work in every mode and are unaffected.",
        ),
    "systemExplicitExceptionsInactive": MessageLookupByLibrary.simpleMessage(
      "Direct exceptions are not active in this mode",
    ),
    "systemExplicitExceptionsInactiveDesc":
        MessageLookupByLibrary.simpleMessage(
          "China direct and LAN direct only apply in rule mode. Interception options (privacy, WebRTC, ads) stay active in every mode.",
        ),
    "systemExplicitInactive": MessageLookupByLibrary.simpleMessage(
      "Routing options are not active",
    ),
    "systemExplicitInactiveDesc": MessageLookupByLibrary.simpleMessage(
      "The current mode bypasses these rules. Saved choices resume in rule mode; notification privacy remains enabled.",
    ),
    "systemExplicitInterceptionActive": MessageLookupByLibrary.simpleMessage(
      "Interception is active in this mode",
    ),
    "systemExplicitInterceptionActiveDesc":
        MessageLookupByLibrary.simpleMessage(
          "Privacy, WebRTC and ad blocking keep working in global/direct mode.",
        ),
    "systemExplicitIntro": MessageLookupByLibrary.simpleMessage(
      "Applied after scripts and the profile without editing it. Routing options pause in global or direct mode and saved choices resume in rule mode.",
    ),
    "systemExplicitLanDirect": MessageLookupByLibrary.simpleMessage(
      "LAN IPs and domains direct",
    ),
    "systemExplicitLanDirectDesc": MessageLookupByLibrary.simpleMessage(
      "Matches private, loopback and link-local ranges plus .local, .lan and home.arpa; direct traffic bypasses proxies.",
    ),
    "systemExplicitLastSwitch": MessageLookupByLibrary.simpleMessage(
      "Last switch",
    ),
    "systemExplicitLimits": MessageLookupByLibrary.simpleMessage(
      "DNS and VPN-disconnect limits",
    ),
    "systemExplicitLimitsDesc": MessageLookupByLibrary.simpleMessage(
      "DNS is handled only for traffic routed through this app’s TUN and core DNS hijack. System VPN exclusions/bypass and app-encrypted DoH/DoT are not universally covered. VPN-disconnect lockdown must be enabled in Android system VPN settings (“Always-on” and “Block connections without VPN”, if offered); this app cannot enforce that system lock.",
    ),
    "systemExplicitNoneYet": MessageLookupByLibrary.simpleMessage("None yet"),
    "systemExplicitPrivacy": MessageLookupByLibrary.simpleMessage("Privacy"),
    "systemExplicitPrivacyDesc": MessageLookupByLibrary.simpleMessage(
      "Hides the profile name in notifications and blocks local discovery.",
    ),
    "systemExplicitRecommend": MessageLookupByLibrary.simpleMessage(
      "Recommended combination",
    ),
    "systemExplicitRecommendAlreadyOn": MessageLookupByLibrary.simpleMessage(
      "The recommended combination is already fully enabled",
    ),
    "systemExplicitRecommendDesc": MessageLookupByLibrary.simpleMessage(
      "One tap turns on the recommended combination: privacy protection, blocking common WebRTC leaks, and ad blocking. Every other option keeps its current state. Auto-set system DNS stays in Settings \\u2192 Network and takes effect on desktop only.",
    ),
    "systemExplicitRecommendEnabled": MessageLookupByLibrary.simpleMessage(
      "Recommended combination enabled",
    ),
    "systemExplicitRuleModeDesc": MessageLookupByLibrary.simpleMessage(
      "This option needs rule mode. Switching restores saved explicit routing choices.",
    ),
    "systemExplicitRuleModeNotApplied": MessageLookupByLibrary.simpleMessage(
      "Rule mode was not applied; option not enabled.",
    ),
    "systemExplicitRuleModeTitle": MessageLookupByLibrary.simpleMessage(
      "Switch to rule mode?",
    ),
    "systemExplicitSubtitle": MessageLookupByLibrary.simpleMessage(
      "Adaptive path, privacy, China direct",
    ),
    "systemExplicitSwitch": MessageLookupByLibrary.simpleMessage("Switch"),
    "systemExplicitTitle": MessageLookupByLibrary.simpleMessage(
      "China adaptation",
    ),
    "systemExplicitTurnOnRecommended": MessageLookupByLibrary.simpleMessage(
      "Turn on recommended",
    ),
    "systemFont": MessageLookupByLibrary.simpleMessage("System Font"),
    "systemProxy": MessageLookupByLibrary.simpleMessage("System Proxy"),
    "systemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "On with TUN by default",
    ),
    "systemProxyRecovered": MessageLookupByLibrary.simpleMessage(
      "A leftover system proxy from an abnormal exit was cleared",
    ),
    "tailscale": MessageLookupByLibrary.simpleMessage("Tailscale"),
    "tailscaleAcceptRoutes": MessageLookupByLibrary.simpleMessage(
      "Accept Subnet Routes",
    ),
    "tailscaleAcceptRoutesConflictNote": MessageLookupByLibrary.simpleMessage(
      "Accept Subnet Routes is on while Bypass Private Routes is also on: private subnet routes may be bypassed and stay unreachable.",
    ),
    "tailscaleAcceptRoutesDesc": MessageLookupByLibrary.simpleMessage(
      "Reach networks behind devices. Off by default.",
    ),
    "tailscaleAdvanced": MessageLookupByLibrary.simpleMessage("Advanced"),
    "tailscaleApplyFailed": m131,
    "tailscaleAuthKey": MessageLookupByLibrary.simpleMessage("Auth Key"),
    "tailscaleAuthKeyDesc": MessageLookupByLibrary.simpleMessage(
      "Alternative sign-in, rarely needed.",
    ),
    "tailscaleAuthKeyEmpty": MessageLookupByLibrary.simpleMessage(
      "Paste an auth key first, then turn the switch on. The guide (i) shows where to create one.",
    ),
    "tailscaleAuthKeyFormatWarn": MessageLookupByLibrary.simpleMessage(
      "This does not look like a Tailscale auth key (tskey-auth-...). It was saved as-is; if connecting fails, check the key.",
    ),
    "tailscaleAuthKeyHint": MessageLookupByLibrary.simpleMessage(
      "Paste the auth key (tskey-auth-...)",
    ),
    "tailscaleAuthKeyRetired": MessageLookupByLibrary.simpleMessage(
      "The saved Auth Key is retired (spent after sign-in, failure, or logout) and will not be sent again. Sign in with the browser, or save a key again to use one.",
    ),
    "tailscaleCanExitNode": MessageLookupByLibrary.simpleMessage(
      "Can be exit node",
    ),
    "tailscaleChangeReconnect": MessageLookupByLibrary.simpleMessage(
      "Changing this setting will reconnect Tailscale.",
    ),
    "tailscaleChangeReconnectTitle": MessageLookupByLibrary.simpleMessage(
      "Reconnect?",
    ),
    "tailscaleChangeRelogin": MessageLookupByLibrary.simpleMessage(
      "Changing this setting will reconnect Tailscale and you will need to sign in again.",
    ),
    "tailscaleConnectingHint": MessageLookupByLibrary.simpleMessage(
      "Connecting to your tailnet...",
    ),
    "tailscaleControlCustom": MessageLookupByLibrary.simpleMessage(
      "Custom (set URL below)",
    ),
    "tailscaleControlOfficial": MessageLookupByLibrary.simpleMessage(
      "Official (Tailscale)",
    ),
    "tailscaleControlOfflineHint": MessageLookupByLibrary.simpleMessage(
      "The control plane has not been reached yet, so this device is not really connected and the exit node is not in effect. Internet traffic keeps using proxy routing meanwhile. If this does not clear, sign in again.",
    ),
    "tailscaleControlServer": MessageLookupByLibrary.simpleMessage(
      "Control Server",
    ),
    "tailscaleControlUrl": MessageLookupByLibrary.simpleMessage(
      "Control Server URL",
    ),
    "tailscaleControlUrlDesc": MessageLookupByLibrary.simpleMessage(
      "Sign-in server. Official by default.",
    ),
    "tailscaleCurrentExitNode": MessageLookupByLibrary.simpleMessage(
      "Current exit node",
    ),
    "tailscaleDesc": MessageLookupByLibrary.simpleMessage("Join your tailnet"),
    "tailscaleDisableConfirm": MessageLookupByLibrary.simpleMessage(
      "This device will disconnect from the tailnet. Your settings and sign-in are kept for next time.",
    ),
    "tailscaleDisableConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Turn off Tailscale?",
    ),
    "tailscaleEnable": MessageLookupByLibrary.simpleMessage(
      "Connect to Tailscale",
    ),
    "tailscaleEnableDesc": MessageLookupByLibrary.simpleMessage(
      "Join your device network. Off by default.",
    ),
    "tailscaleEphemeral": MessageLookupByLibrary.simpleMessage(
      "Ephemeral Device",
    ),
    "tailscaleEphemeralDesc": MessageLookupByLibrary.simpleMessage(
      "Off by default, device kept. Leave it.",
    ),
    "tailscaleExitActiveDesc": m132,
    "tailscaleExitDialFailingDesc": MessageLookupByLibrary.simpleMessage(
      "Exit not in effect: connections through the exit keep failing. Check the front proxy and network, or pick None to restore proxy routing.",
    ),
    "tailscaleExitGrantGuideAction": MessageLookupByLibrary.simpleMessage(
      "Copy the grant (device name filled in)",
    ),
    "tailscaleExitNode": MessageLookupByLibrary.simpleMessage("Exit Node"),
    "tailscaleExitNodeAllowLan": MessageLookupByLibrary.simpleMessage(
      "Exit Node: Allow LAN Access",
    ),
    "tailscaleExitNodeAllowLanDesc": MessageLookupByLibrary.simpleMessage(
      "Local network stays reachable. On by default.",
    ),
    "tailscaleExitNodeClear": MessageLookupByLibrary.simpleMessage(
      "Clear saved exit node",
    ),
    "tailscaleExitNodeDesc": MessageLookupByLibrary.simpleMessage(
      "Optional. Send internet traffic out through one of your tailnet devices instead of the proxy",
    ),
    "tailscaleExitNodeManual": MessageLookupByLibrary.simpleMessage(
      "Enter manually",
    ),
    "tailscaleExitNodeManualHint": MessageLookupByLibrary.simpleMessage(
      "Device name or tailnet IP",
    ),
    "tailscaleExitNodeMismatch": MessageLookupByLibrary.simpleMessage(
      "The saved exit node is not the one currently in use.",
    ),
    "tailscaleExitNodeNoDevice": MessageLookupByLibrary.simpleMessage(
      "No available device",
    ),
    "tailscaleExitNodeNone": MessageLookupByLibrary.simpleMessage(
      "None (tailnet access only)",
    ),
    "tailscaleExitNodeNoneReason": MessageLookupByLibrary.simpleMessage(
      "No online device is approved as an exit node yet. Approve one in the Tailscale admin console (Machines, then Edit route settings, then Use as exit node), then check again.",
    ),
    "tailscaleExitNodeNotConnected": MessageLookupByLibrary.simpleMessage(
      "Connect first to see exit node devices",
    ),
    "tailscaleExitNodeSwitching": MessageLookupByLibrary.simpleMessage(
      "Switching...",
    ),
    "tailscaleExitNotGrantedDesc": MessageLookupByLibrary.simpleMessage(
      "Exit not in effect: the tailnet policy has not granted this device internet through an exit node (no autogroup:internet), so no exit route reaches it. In the Tailscale admin console, confirm the exit device has Use as exit node on, and add a grant with destination autogroup:internet in Access controls. It will take effect automatically once granted; proxy routing meanwhile.",
    ),
    "tailscaleExitPausedDesc": MessageLookupByLibrary.simpleMessage(
      "Exit node selected but Tailscale is not connected: internet traffic uses proxy routing for now and will go through the exit node once connected.",
    ),
    "tailscaleExitRelayUnreachableDesc": MessageLookupByLibrary.simpleMessage(
      "Relay unreachable, exit not in effect: check the front proxy and network (try another front node or network); traffic will go through the exit automatically once the relay recovers.",
    ),
    "tailscaleExitUnverifiedDesc": m133,
    "tailscaleFrontProxy": MessageLookupByLibrary.simpleMessage("Front Proxy"),
    "tailscaleFrontProxyAuto": MessageLookupByLibrary.simpleMessage(
      "Automatic (proxy only, default proxy group)",
    ),
    "tailscaleFrontProxyDesc": MessageLookupByLibrary.simpleMessage(
      "How it reaches its server. Leave the default.",
    ),
    "tailscaleFrontProxyDirect": MessageLookupByLibrary.simpleMessage(
      "Direct (no front proxy)",
    ),
    "tailscaleFrontProxyDirectFirst": MessageLookupByLibrary.simpleMessage(
      "Direct first, proxy fallback (default)",
    ),
    "tailscaleGroupLogin": MessageLookupByLibrary.simpleMessage("Login"),
    "tailscaleGroupRouting": MessageLookupByLibrary.simpleMessage("Routing"),
    "tailscaleGroupSelf": MessageLookupByLibrary.simpleMessage("This Device"),
    "tailscaleGuideAcceptRoutesBody": MessageLookupByLibrary.simpleMessage(
      "What it is: whether this device can reach whole local networks that another device shares, for example your home LAN through a computer at home.\nDefault: off. Turn it on only if you set up subnet sharing on another device.\nHow to use it: 1. On the sharing device, advertise the subnet route. 2. Approve the route under Machines in the admin console. 3. Turn this switch on here.\nWhat changes: addresses in the shared subnet become reachable from this device. Changing it while connected reconnects Tailscale.\nCommon issues: if the shared network still does not respond, check the route is approved and the sharing device is online. If Bypass Private Routes is also on, private subnet routes may be bypassed and stay unreachable — the page warns about this combination.",
    ),
    "tailscaleGuideAcceptRoutesTitle": MessageLookupByLibrary.simpleMessage(
      "Accept Subnet Routes",
    ),
    "tailscaleGuideControlServerBody": MessageLookupByLibrary.simpleMessage(
      "What it is: which server coordinates your device network — Tailscale\'s official one, or your own self-hosted server (for example Headscale).\nDefault: Official (Tailscale). Almost everyone leaves this alone.\nHow to use it: tap the row and pick Official, or Custom and enter your server\'s https address exactly as your server provides it.\nWhat changes: switching servers reconnects and needs a fresh sign-in on that server; devices from the other server will not be visible.\nCommon issues: a wrong address leaves the status stuck before sign-in — switch back to Official. Only use a custom server you run or trust; it coordinates your whole device network.",
    ),
    "tailscaleGuideControlServerTitle": MessageLookupByLibrary.simpleMessage(
      "Control Server",
    ),
    "tailscaleGuideCreateKeyBody": MessageLookupByLibrary.simpleMessage(
      "What it is: an alternative sign-in using a key instead of the browser. Most people never need it.\nDefault: empty — browser login is the normal way.\nHow to use it: 1. Sign in at login.tailscale.com. 2. Open Settings, then Keys, then Generate auth key. 3. Turn Reusable on and Ephemeral off, generate, and copy the key (shown once). 4. Come back here, tap Auth Key, paste it, and confirm.\nWhat changes: saving a key reconnects Tailscale and signs in with that key. After it signs in once, the key is retired and never sent again; paste it again only if you want to use it again.\nCommon issues: a key that is expired, revoked, or already spent leaves the status at Needs Login — sign in with the browser instead, or generate a fresh key. The key is stored encrypted on this device only.",
    ),
    "tailscaleGuideCreateKeyTitle": MessageLookupByLibrary.simpleMessage(
      "Alternative: sign in with a key (rarely needed)",
    ),
    "tailscaleGuideEphemeralBody": MessageLookupByLibrary.simpleMessage(
      "What it is: whether this device is temporary in your device list.\nDefault: off — the device is kept, which is what you want for your own phone or computer. Leave it off.\nHow to use it: only turn it on for a throwaway device you do not want to clean up later; tap the switch and confirm the reconnect.\nWhat changes: with it on, the device disappears from the list when it goes offline, and every reconnect is a brand-new device that may need approval again. Turning it on or off reconnects and needs a fresh sign-in.\nCommon issues: if this device keeps reappearing as new and asking for approval, this switch is probably on — turn it off and sign in once more.",
    ),
    "tailscaleGuideEphemeralTitle": MessageLookupByLibrary.simpleMessage(
      "Ephemeral Device",
    ),
    "tailscaleGuideExitNodeAllowLanBody": MessageLookupByLibrary.simpleMessage(
      "What it is: while an exit node carries your internet traffic, whether this device can still reach your local network directly (router page, printer, NAS).\nDefault: on. Leave it on.\nHow to use it: it only matters when an exit node is selected on the status detail page. Turn it off only if you want even local addresses to go through the exit node.\nWhat changes: with it off, local devices may become unreachable while the exit node is active. Changing it while connected reconnects Tailscale.\nCommon issues: if the router page stops opening after picking an exit node, turn this back on. It has no effect when no exit node is selected.",
    ),
    "tailscaleGuideExitNodeAllowLanTitle": MessageLookupByLibrary.simpleMessage(
      "Exit Node: Allow LAN Access",
    ),
    "tailscaleGuideExitNodeBody": MessageLookupByLibrary.simpleMessage(
      "To send internet traffic out through one of your own devices: 1. Enable \"Run as exit node\" on that device. 2. Approve Use as exit node for it under Machines in the admin console. 3. Pick it under Exit Node here; pick None to return to proxy routing.\nIf it says not authorized (only when you customized access policy): in Access controls add exactly this, authorizing only this device: {\"src\": [\"this-device-name\"], \"dst\": [\"autogroup:internet\"], \"ip\": [\"*\"]} — replace the name with the device name shown on this page and save. Nothing else changes.\nData flow: once an exit node is selected, the app periodically makes payload-free TCP connects through the exit to public anycast resolver addresses (such as 1.1.1.1 and 8.8.8.8) to confirm the exit really carries traffic; the other side only sees the exit device\'s address, never your traffic content or domain names. No exit selected, no probes.",
    ),
    "tailscaleGuideExitNodeTitle": MessageLookupByLibrary.simpleMessage(
      "Optional: exit node",
    ),
    "tailscaleGuideFrontProxyBody": MessageLookupByLibrary.simpleMessage(
      "What it is: the road Tailscale\'s own connection to its server (sign-in and relay) takes. It does not change where your normal traffic goes.\nDefault: Direct first, proxy fallback. It tries to connect directly; if direct does not land within about a second, your default proxy group takes over automatically. Whichever lands first is used, so sign-in works either way.\nHow to use it: leave the default. Only change it if you know why: Automatic (proxy only) always rides the default proxy group; Direct never uses a proxy; picking a group or node always rides that one. Tap the row and choose; changing it while connected reconnects Tailscale.\nWhat changes: the status detail page shows the road actually in use (direct, or the proxy name), not just the setting. Direct-first can sign in faster and keeps Tailscale\'s own connection off your proxy when direct works.\nCommon issues: stuck on Needs Login or Connecting after changing this means the chosen road cannot reach the server — go back to Direct first. Direct only fails where the server is unreachable directly; that is exactly what the fallback is for.",
    ),
    "tailscaleGuideFrontProxyTitle": MessageLookupByLibrary.simpleMessage(
      "Front Proxy: how Tailscale itself connects",
    ),
    "tailscaleGuideHostnameBody": MessageLookupByLibrary.simpleMessage(
      "What it is: the name this device shows in your device list and the name other devices use to reach it.\nDefault: automatic, based on the platform (for example angelamihomo-android). Leave it unless you want a recognisable name.\nHow to use it: tap the row, type a name using letters, digits, and hyphens (not starting or ending with a hyphen), and confirm. Clear it to go back to automatic.\nWhat changes: renaming reconnects Tailscale and needs a fresh sign-in, and the device may appear as a new entry in the admin console; the old entry can be deleted there.\nCommon issues: a name already used by another device gets a suffix added by the server. If other devices cannot reach this one by name afterwards, check the new name on the status detail page.",
    ),
    "tailscaleGuideHostnameTitle": MessageLookupByLibrary.simpleMessage(
      "Device Name",
    ),
    "tailscaleGuideLogoutBody": MessageLookupByLibrary.simpleMessage(
      "What it is: signs this device out of your device network. The row only appears while connected.\nDefault: nothing to set; you stay signed in across restarts.\nHow to use it: tap Log Out and confirm. To come back, turn the switch on and sign in with the browser again.\nWhat changes: this device disconnects and other devices can no longer reach it. Your settings here are kept. A saved auth key is retired on logout, so it cannot silently sign the device back in.\nCommon issues: logging out is not needed to disconnect temporarily — the main switch does that and keeps the sign-in. Use Log Out when switching accounts or handing the device to someone else.",
    ),
    "tailscaleGuideLogoutTitle": MessageLookupByLibrary.simpleMessage(
      "Log Out",
    ),
    "tailscaleGuideMagicDnsBody": MessageLookupByLibrary.simpleMessage(
      "Once connected, use device names (like my-pc.xxx.ts.net) instead of addresses. If a name does not resolve, check MagicDNS is on in the admin console and the device is online.",
    ),
    "tailscaleGuideMagicDnsTitle": MessageLookupByLibrary.simpleMessage(
      "Reach devices by name",
    ),
    "tailscaleGuideOverviewSubtitle": MessageLookupByLibrary.simpleMessage(
      "Three steps to connect · everything else keeps your proxy · defaults just work",
    ),
    "tailscaleGuideOverviewTitle": MessageLookupByLibrary.simpleMessage(
      "Reach your own devices, no extra app",
    ),
    "tailscaleGuidePasteBody": MessageLookupByLibrary.simpleMessage(
      "1. Turn on the Tailscale switch. 2. Tap \"Open in browser and sign in\", sign in with your Tailscale account and confirm. 3. Come back and wait for \"Connected\". Device name and routing are automatic; no rules to write. Your own devices go via Tailscale, everything else keeps using your proxy.",
    ),
    "tailscaleGuidePasteTitle": MessageLookupByLibrary.simpleMessage(
      "Connect in three steps (recommended)",
    ),
    "tailscaleGuideSelfHostBody": MessageLookupByLibrary.simpleMessage(
      "What it is: if connections always relay with high latency, you can run your own DERP relay; if you do not want an official account, you can run your own Headscale control server.\nDefault: neither is needed — the official relays and server work out of the box.\nHow to use it: deploy DERP from the official derper docs on a server with a domain and certificate, then add it to the DERP map in the admin console. Deploy Headscale from its docs, then pick Custom under Control Server here, enter its https address, and sign in with the browser or an auth key.\nWhat changes: a self-hosted DERP only changes the relay path, not the device identity. Switching control servers means a different device network: sign in again there, and devices from the old network are not visible.\nCommon issues: only use a server you run or trust; it coordinates your whole device network. Backups never contain this device key or sign-in state, and logging out clears them; after switching devices or reinstalling, sign in again — with the same device name the address usually stays the same.",
    ),
    "tailscaleGuideSelfHostTitle": MessageLookupByLibrary.simpleMessage(
      "Self-hosted DERP / Headscale",
    ),
    "tailscaleGuideStatusBody": MessageLookupByLibrary.simpleMessage(
      "What it is: whether this device is really on your device network right now.\nDefault: nothing to set — it updates by itself every few seconds.\nHow to use it: tap the status row to open the detail page: account, traffic, this device, exit node, and every peer. After signing in in the browser, come back and watch this row; it flips to Connected by itself.\nWhat changes: Connected means the control plane was really reached and your devices synced. Connecting means it is still coming up. Needs Login means sign-in is missing or was rejected. Waiting for Approval means an admin must approve this device under Machines in the admin console.\nCommon issues: if it stays on Connecting, first make sure your proxy itself is connected, then reopen this page. If it says connected here but the device shows offline in the admin console, trust the console and sign in again from the detail page.",
    ),
    "tailscaleGuideStatusTitle": MessageLookupByLibrary.simpleMessage(
      "Status: what it means",
    ),
    "tailscaleGuideTitle": MessageLookupByLibrary.simpleMessage(
      "Tailscale Guide",
    ),
    "tailscaleGuideTroubleBody": MessageLookupByLibrary.simpleMessage(
      "Sign-in does nothing: get a fresh login link and open it again.\nWaiting for approval: approve this device under Machines.\nTimeout: get your proxy connected first, then tap Check now.\nA device does not respond: make sure it is online.\nTurning the switch off disconnects; next time no sign-in is needed.",
    ),
    "tailscaleGuideTroubleTitle": MessageLookupByLibrary.simpleMessage(
      "If it does not connect",
    ),
    "tailscaleGuideUsesBody": MessageLookupByLibrary.simpleMessage(
      "First, two different things: reaching your own computer needs no exit node — once connected, just use its device name or address. Choosing an exit node sends all your internet traffic out through that device. Tap a device on the status detail page to see its name and address; if the name fails, try the address.\n1. Use a local AI model on your computer: start Ollama, LM Studio, or similar on the computer and allow access from other devices in its settings (listening only on 127.0.0.1 means the phone cannot reach it); allow it in the firewall prompt. On the phone, enter http://computer-name:11434 (Ollama), or http://computer-name:11434/v1 for an OpenAI-compatible API. LM Studio commonly uses port 1234 — follow what its window shows. The model runs on the computer; the phone only sends questions and receives answers, nothing goes to a cloud service.\n2. Files: share a folder on the computer (Windows: right-click folder → Properties → Sharing; Mac: System Settings → General → Sharing → File Sharing), then in the phone\'s file manager choose SMB/network storage and enter smb://computer-name/share-name with the computer account and password. A NAS works the same way with its device name.\n3. Remote desktop: enable Remote Desktop in Windows Pro settings, install a remote desktop app on the phone, enter the computer name, and sign in with the computer account. On a Mac, turn on Screen Sharing and connect with a VNC app. Keep the computer awake.\n4. Home LAN devices: for a router, printer, camera, or NAS behind the computer, have the computer share its subnet route, then turn on \"Accept subnet routes\" here (see that chapter) and use their usual LAN addresses.\n5. Prefer a nearby exit node: pick a device that is close, reliably online, and ideally wired, such as the computer beside you. Even if the final exit IP is the same as a far-away server\'s, the short first leg makes it faster and smoother. Keep far servers as backup. For the fastest everyday browsing, choose \"None\" to restore proxy routing.\n6. More: preview a website you are developing at http://computer-name:port; SSH into the computer, join a home game server, or back up photos to a NAS — just replace the address with the device name.\nSafety: connect only your own devices; use strong passwords for sharing and remote desktop and turn off shares you no longer use; never port-forward these services to the public internet — Tailscale access is enough.\nIf it won\'t open, check in order: both devices online → service running and allowing other devices → firewall allows it → correct port → try the address instead of the name.",
    ),
    "tailscaleGuideUsesTitle": MessageLookupByLibrary.simpleMessage(
      "Everyday uses: local AI, files, remote desktop, home LAN",
    ),
    "tailscaleGuideWhatBody": MessageLookupByLibrary.simpleMessage(
      "What it is: without installing the Tailscale app, this device joins your own device network so you can reach your home computer and other devices.\nDefault: off. While off, nothing is sent.\nHow to use it: 1. Turn on the Connect to Tailscale switch. 2. Tap the status row, open the browser login link, and sign in. 3. Come back and wait until the status says Connected.\nWhat changes: turning it off disconnects this device; your settings and sign-in are kept, so next time it reconnects without signing in again. Changing settings while connected asks first, because Tailscale reconnects.\nCommon issues: if this device already runs the Tailscale app, use one or the other, not both. Credentials stay encrypted on this device only, never in backups, and are masked in logs.",
    ),
    "tailscaleGuideWhatTitle": MessageLookupByLibrary.simpleMessage(
      "What this does",
    ),
    "tailscaleHealthWarning": MessageLookupByLibrary.simpleMessage(
      "Health warning",
    ),
    "tailscaleHostname": MessageLookupByLibrary.simpleMessage("Device Name"),
    "tailscaleHostnameAuto": MessageLookupByLibrary.simpleMessage("Automatic"),
    "tailscaleHostnameDesc": m134,
    "tailscaleIdleHint": MessageLookupByLibrary.simpleMessage(
      "Tailscale is on but the proxy is not running yet. Start the proxy and this page will connect.",
    ),
    "tailscaleInvalidControlUrl": MessageLookupByLibrary.simpleMessage(
      "Enter a full http(s) URL, or leave it empty for Tailscale.",
    ),
    "tailscaleInvalidHostname": MessageLookupByLibrary.simpleMessage(
      "Device names use letters, digits and hyphens, and cannot start or end with a hyphen.",
    ),
    "tailscaleKeyExpiryExpired": MessageLookupByLibrary.simpleMessage(
      "This device key has expired. Sign in again, or disable key expiry in the admin console.",
    ),
    "tailscaleKeyExpirySoon": m135,
    "tailscaleLastDialFailure": m136,
    "tailscaleLogin": MessageLookupByLibrary.simpleMessage("Log In"),
    "tailscaleLoginFailed": MessageLookupByLibrary.simpleMessage(
      "Could not get a login link. Check the network and try again, or copy the link into a browser.",
    ),
    "tailscaleLoginFrontPath": m137,
    "tailscaleLoginHint": MessageLookupByLibrary.simpleMessage(
      "Finish signing in in the browser and this page connects automatically. No auth key needed.",
    ),
    "tailscaleLoginKeyHint": MessageLookupByLibrary.simpleMessage(
      "A saved Auth Key is being used to sign in. If this stays on Needs Login, the key may be expired or revoked — sign in with the browser, or paste a new key.",
    ),
    "tailscaleLoginLink": MessageLookupByLibrary.simpleMessage(
      "Browser Login Link",
    ),
    "tailscaleLoginLinkCopied": MessageLookupByLibrary.simpleMessage(
      "Login link copied",
    ),
    "tailscaleLoginLinkCopy": MessageLookupByLibrary.simpleMessage(
      "Copy login link",
    ),
    "tailscaleLoginLinkDesc": MessageLookupByLibrary.simpleMessage(
      "Tap refresh to get a login link, then open it and sign in",
    ),
    "tailscaleLoginLinkExpiredHint": MessageLookupByLibrary.simpleMessage(
      "If the link has expired, tap Get a new link to fetch another one.",
    ),
    "tailscaleLoginLinkGet": MessageLookupByLibrary.simpleMessage(
      "Get / re-get login link",
    ),
    "tailscaleLoginLinkNotReady": MessageLookupByLibrary.simpleMessage(
      "No login link yet. Tap Log In first, wait for the link, then copy it.",
    ),
    "tailscaleLoginLinkOpen": MessageLookupByLibrary.simpleMessage(
      "Open in browser and sign in",
    ),
    "tailscaleLoginLinkReady": MessageLookupByLibrary.simpleMessage(
      "Login link ready — copy it or tap Log In to open it.",
    ),
    "tailscaleLoginNewLink": MessageLookupByLibrary.simpleMessage(
      "Get a new link",
    ),
    "tailscaleLogout": MessageLookupByLibrary.simpleMessage("Log Out"),
    "tailscaleLogoutConfirm": MessageLookupByLibrary.simpleMessage(
      "This device will leave the tailnet and you will need to sign in again to reconnect.",
    ),
    "tailscaleLogoutFailed": m138,
    "tailscaleLogoutKeyWarn": MessageLookupByLibrary.simpleMessage(
      "You signed in with an auth key on a non-ephemeral device: logging out will make that key stop working.",
    ),
    "tailscaleMagicDnsSuffix": m139,
    "tailscaleOffHint": MessageLookupByLibrary.simpleMessage(
      "Tailscale is off. Turn it on in settings to join your tailnet.",
    ),
    "tailscaleOfflineCount": m140,
    "tailscaleOnlineCount": m141,
    "tailscalePeerAddresses": MessageLookupByLibrary.simpleMessage("Addresses"),
    "tailscalePeerDnsName": MessageLookupByLibrary.simpleMessage("Domain"),
    "tailscalePeerKeyExpiry": MessageLookupByLibrary.simpleMessage(
      "Key Expiry",
    ),
    "tailscalePeerLastSeen": MessageLookupByLibrary.simpleMessage("Last Seen"),
    "tailscalePeerNotExit": MessageLookupByLibrary.simpleMessage(
      "Not an exit node",
    ),
    "tailscalePeerOffline": MessageLookupByLibrary.simpleMessage("Offline"),
    "tailscalePeerOnline": MessageLookupByLibrary.simpleMessage("Online"),
    "tailscalePeerOs": MessageLookupByLibrary.simpleMessage("System"),
    "tailscalePeerPathDirect": MessageLookupByLibrary.simpleMessage("Direct"),
    "tailscalePeerPathPeerRelay": MessageLookupByLibrary.simpleMessage(
      "Via peer relay",
    ),
    "tailscalePeerPathRelay": MessageLookupByLibrary.simpleMessage(
      "Via DERP relay",
    ),
    "tailscalePeerPathUnknown": MessageLookupByLibrary.simpleMessage(
      "No path yet",
    ),
    "tailscalePeerSubnetRoutes": MessageLookupByLibrary.simpleMessage(
      "Subnet Routes",
    ),
    "tailscalePhaseFailed": MessageLookupByLibrary.simpleMessage(
      "Connection failed",
    ),
    "tailscalePhaseIdle": MessageLookupByLibrary.simpleMessage("Not started"),
    "tailscalePhaseNeedsApproval": MessageLookupByLibrary.simpleMessage(
      "Waiting for approval",
    ),
    "tailscalePhaseNeedsLogin": MessageLookupByLibrary.simpleMessage(
      "Needs login",
    ),
    "tailscalePingDerp": m142,
    "tailscalePingDirect": m143,
    "tailscalePingFailed": MessageLookupByLibrary.simpleMessage("Ping failed"),
    "tailscalePingPeerRelay": m144,
    "tailscalePinging": MessageLookupByLibrary.simpleMessage("Pinging..."),
    "tailscaleReceived": MessageLookupByLibrary.simpleMessage("Received"),
    "tailscaleRelogin": MessageLookupByLibrary.simpleMessage("Sign In Again"),
    "tailscaleReloginConfirm": MessageLookupByLibrary.simpleMessage(
      "This signs this device out and starts a fresh browser sign-in. Use it when the saved sign-in no longer works (for example a revoked key).",
    ),
    "tailscaleSelfIp": m145,
    "tailscaleSent": MessageLookupByLibrary.simpleMessage("Sent"),
    "tailscaleStatus": MessageLookupByLibrary.simpleMessage("Status"),
    "tailscaleStatusCheck": MessageLookupByLibrary.simpleMessage("Check now"),
    "tailscaleStatusConnected": MessageLookupByLibrary.simpleMessage(
      "Connected",
    ),
    "tailscaleStatusConnecting": MessageLookupByLibrary.simpleMessage(
      "Connecting...",
    ),
    "tailscaleStatusNeedsApproval": MessageLookupByLibrary.simpleMessage(
      "Waiting for approval: an admin must approve this device in the Tailscale admin console.",
    ),
    "tailscaleStatusNeedsLogin": MessageLookupByLibrary.simpleMessage(
      "Needs login: open the login link below and sign in; this page connects automatically afterwards.",
    ),
    "tailscaleStatusNotRunning": MessageLookupByLibrary.simpleMessage(
      "Not running yet: start the proxy, then check again.",
    ),
    "tailscaleStatusOff": MessageLookupByLibrary.simpleMessage("Off"),
    "tailscaleStatusUnreachable": MessageLookupByLibrary.simpleMessage(
      "Could not confirm the connection (timed out). Check the network and the auth key, then check again.",
    ),
    "tailscaleSubnetRoutesCount": m146,
    "tailscaleTunOffNote": MessageLookupByLibrary.simpleMessage(
      "TUN is off: tailnet addresses may not be reachable from other apps until TUN is turned on.",
    ),
    "tailscaleUseBrowserLogin": MessageLookupByLibrary.simpleMessage(
      "Use browser login",
    ),
    "tcpConcurrent": MessageLookupByLibrary.simpleMessage("TCP Concurrent"),
    "tcpConcurrentDesc": MessageLookupByLibrary.simpleMessage(
      "Allow concurrent TCP connections",
    ),
    "testInterval": MessageLookupByLibrary.simpleMessage("Test Interval"),
    "testIntervalDesc": MessageLookupByLibrary.simpleMessage(
      "How often auto groups re-test their nodes",
    ),
    "testTolerance": MessageLookupByLibrary.simpleMessage("Delay Tolerance"),
    "testToleranceDesc": MessageLookupByLibrary.simpleMessage(
      "Switch only when another node is this much faster",
    ),
    "testUrl": MessageLookupByLibrary.simpleMessage("Test URL"),
    "testing": MessageLookupByLibrary.simpleMessage("Testing"),
    "textScale": MessageLookupByLibrary.simpleMessage("Text Scaling"),
    "textScaleDesc": MessageLookupByLibrary.simpleMessage(
      "Scale the text size across the app; 100% is the design size.",
    ),
    "theme": MessageLookupByLibrary.simpleMessage("Theme"),
    "themeColor": MessageLookupByLibrary.simpleMessage("Theme Color"),
    "themeDesc": MessageLookupByLibrary.simpleMessage(
      "Set theme color options",
    ),
    "themeMode": MessageLookupByLibrary.simpleMessage("Theme Mode"),
    "thisMonth": MessageLookupByLibrary.simpleMessage("This Month"),
    "thisWeek": MessageLookupByLibrary.simpleMessage("This Week"),
    "threeBounce": MessageLookupByLibrary.simpleMessage("Three Bounce"),
    "threeColumns": MessageLookupByLibrary.simpleMessage("3 Columns"),
    "threeInOut": MessageLookupByLibrary.simpleMessage("Three In Out"),
    "tight": MessageLookupByLibrary.simpleMessage("Compact"),
    "time": MessageLookupByLibrary.simpleMessage("Time"),
    "timeoutLabel": MessageLookupByLibrary.simpleMessage("Timeout"),
    "tip": MessageLookupByLibrary.simpleMessage("Tip"),
    "titleTooLong": MessageLookupByLibrary.simpleMessage(
      "Title is too long, maximum 20 characters supported",
    ),
    "tlsPortSniffer": MessageLookupByLibrary.simpleMessage("TLS Port Sniffing"),
    "toastHideDetail": MessageLookupByLibrary.simpleMessage(
      "Hide original message",
    ),
    "toastViewDetail": MessageLookupByLibrary.simpleMessage(
      "View original message",
    ),
    "today": MessageLookupByLibrary.simpleMessage("Today"),
    "todayTraffic": MessageLookupByLibrary.simpleMessage("Today\'s traffic"),
    "toggle": MessageLookupByLibrary.simpleMessage("Toggle"),
    "tonalSpotScheme": MessageLookupByLibrary.simpleMessage("Tonal Spot"),
    "tooManyRules": MessageLookupByLibrary.simpleMessage("Max 5 rules allowed"),
    "toolAddRuleDesc": MessageLookupByLibrary.simpleMessage(
      "Add your own routing rule, all on one page",
    ),
    "toolAddRuleDescShort": MessageLookupByLibrary.simpleMessage(
      "Add a routing rule",
    ),
    "toolHistoryClear": MessageLookupByLibrary.simpleMessage("Clear history"),
    "toolRuleMatchDesc": MessageLookupByLibrary.simpleMessage(
      "Which rule a domain hits, and its exit",
    ),
    "toolRuleMatchDescShort": MessageLookupByLibrary.simpleMessage(
      "Rule and exit for a domain",
    ),
    "toolSpeedTestDesc": MessageLookupByLibrary.simpleMessage(
      "Measure download, upload and latency",
    ),
    "toolSpeedTestDescShort": MessageLookupByLibrary.simpleMessage(
      "Download, upload, latency",
    ),
    "toolbox": MessageLookupByLibrary.simpleMessage("Toolbox"),
    "toolboxDesc": MessageLookupByLibrary.simpleMessage(
      "Network diagnostics, debugging and utilities",
    ),
    "toolboxEditTip": MessageLookupByLibrary.simpleMessage(
      "Drag the handle on a card to rearrange",
    ),
    "toolboxEditTipDesktop": MessageLookupByLibrary.simpleMessage(
      "Drag the handle to rearrange",
    ),
    "toolboxEditTipTv": MessageLookupByLibrary.simpleMessage(
      "Drag to rearrange",
    ),
    "tools": MessageLookupByLibrary.simpleMessage("Tools"),
    "toolsSectionApp": MessageLookupByLibrary.simpleMessage("App"),
    "toolsSectionAppearance": MessageLookupByLibrary.simpleMessage(
      "Appearance",
    ),
    "toolsSectionDataPrivacy": MessageLookupByLibrary.simpleMessage(
      "Data & Privacy",
    ),
    "toolsSectionMesh": MessageLookupByLibrary.simpleMessage("Mesh Networking"),
    "totalTraffic": MessageLookupByLibrary.simpleMessage("Total Traffic"),
    "tproxyGuideNotes": MessageLookupByLibrary.simpleMessage(
      "TPROXY and VPN mode never run at the same time; switching modes always goes through a full stop first. Stopping the proxy removes every ANGELA chain, rule and route this mode added — nothing is left behind. LAN and private addresses are never captured.",
    ),
    "tproxyGuidePrereq": MessageLookupByLibrary.simpleMessage(
      "A rooted device (Magisk, KernelSU or APatch) with superuser rights granted to this app, and iptables with the TPROXY target in the kernel (most modern kernels have it). No extra module is needed.",
    ),
    "tproxyGuideScenes": MessageLookupByLibrary.simpleMessage(
      "Pick TPROXY when another app already holds the VPN slot, or when you share the proxy through tethering. It captures both this device and forwarded (hotspot) traffic without a TUN device.",
    ),
    "tproxyGuideSteps": MessageLookupByLibrary.simpleMessage(
      "1. Open Settings and set Run Mode to TPROXY (Root).\n2. Go back and start the proxy as usual; grant the superuser prompt if one appears.\n3. To switch away, stop the proxy first, then pick another mode and start again.",
    ),
    "tproxyGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "Start fails with a root error: the superuser grant is missing or was denied — re-grant it in your root manager.\nConnected but no traffic: some kernels or other firewall apps rewrite the mangle table; stop other proxy/firewall tools and retry.\nA few apps detect the transparent path and refuse to connect: exclude them in your rules, or use TUN (Root) instead.",
    ),
    "tproxyPort": MessageLookupByLibrary.simpleMessage("Tproxy Port"),
    "trafficRanking": MessageLookupByLibrary.simpleMessage("Ranking"),
    "trafficStatsClearTip": MessageLookupByLibrary.simpleMessage(
      "Clear all traffic statistics?",
    ),
    "trafficStatsDesc": MessageLookupByLibrary.simpleMessage(
      "See by day, week and month which sites, apps and nodes your traffic went to",
    ),
    "trafficStatsDescShort": MessageLookupByLibrary.simpleMessage(
      "Traffic by day, week and month",
    ),
    "trafficStatsDetail": MessageLookupByLibrary.simpleMessage(
      "Record details",
    ),
    "trafficStatsDetailDesc": MessageLookupByLibrary.simpleMessage(
      "Record domains, processes, nodes and rules. When off, only totals are kept",
    ),
    "trafficStatsDisabledTip": MessageLookupByLibrary.simpleMessage(
      "Off by default. While off, only totals are kept; when on, the breakdown by site, app and node is recorded. Data is stored on this device only",
    ),
    "trafficStatsEnable": MessageLookupByLibrary.simpleMessage(
      "Traffic statistics",
    ),
    "trafficStatsEnableDesc": MessageLookupByLibrary.simpleMessage(
      "Record which sites, apps and nodes your traffic goes to; when off, only totals are kept",
    ),
    "trafficStatsRetention": MessageLookupByLibrary.simpleMessage(
      "Data retention",
    ),
    "trafficStatsSiteIcon": MessageLookupByLibrary.simpleMessage(
      "Show site icons",
    ),
    "trafficStatsSiteIconDesc": MessageLookupByLibrary.simpleMessage(
      "Fetch icons from the sites themselves and cache them locally",
    ),
    "trafficTrend": MessageLookupByLibrary.simpleMessage("Trend"),
    "trafficUsage": MessageLookupByLibrary.simpleMessage("Traffic Usage"),
    "trayClickBehavior": MessageLookupByLibrary.simpleMessage(
      "Tray Click Behavior",
    ),
    "trayEnhancement": MessageLookupByLibrary.simpleMessage("Tray Enhancement"),
    "trayEnhancementDesc": MessageLookupByLibrary.simpleMessage(
      "Control proxy groups via tray menu",
    ),
    "trayIconInvert": MessageLookupByLibrary.simpleMessage("Invert Tray Icon"),
    "trayIconInvertDesc": MessageLookupByLibrary.simpleMessage(
      "Invert the current tray icon color",
    ),
    "tryManualRefresh": MessageLookupByLibrary.simpleMessage(
      "Please try manual refresh",
    ),
    "tun": MessageLookupByLibrary.simpleMessage("TUN"),
    "tun2socksGuideNotes": MessageLookupByLibrary.simpleMessage(
      "Only the core SOCKS5 port is used for capture; the rest of the core config is unchanged. Stopping the proxy stops the helper and removes its TUN device. This mode and VPN mode never run together.",
    ),
    "tun2socksGuidePrereq": MessageLookupByLibrary.simpleMessage(
      "A rooted device with superuser rights granted to this app. The bundled hev-socks5-tunnel helper (MIT licensed) creates the TUN device; nothing else to install.",
    ),
    "tun2socksGuideScenes": MessageLookupByLibrary.simpleMessage(
      "A compatibility fallback: the TUN device is provided by hev-socks5-tunnel and traffic enters the core through its SOCKS5 port. Pick it when TUN (Root) behaves badly on your kernel, or when you specifically want capture decoupled from the core.",
    ),
    "tun2socksGuideSteps": MessageLookupByLibrary.simpleMessage(
      "1. Open Settings and set Run Mode to TUN2SOCKS (Root).\n2. Go back and start the proxy as usual; grant the superuser prompt if one appears.\n3. To switch away, stop the proxy first, then pick another mode and start again.",
    ),
    "tun2socksGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "Helper exits at start: check the app log for the hev-socks5-tunnel message; usually a stale TUN device from a crashed run — the watchdog removes it, then start again.\nUDP-heavy apps (games, calls) feel laggy: this path adds one extra hop; TUN (Root) or TPROXY is leaner.\nStart fails with a root error: re-grant superuser rights.",
    ),
    "tunDesc": MessageLookupByLibrary.simpleMessage(
      "On with system proxy by default",
    ),
    "tunEnableRequireAdmin": MessageLookupByLibrary.simpleMessage(
      "Enabling the TUN virtual network adapter requires Administrator or ROOT privileges.",
    ),
    "tunRootGuideNotes": MessageLookupByLibrary.simpleMessage(
      "TUN (Root) and VPN mode never run at the same time. Because the core runs as root, the Android VPN icon and per-app VPN controls do not apply. Stopping the proxy lets the core tear down its device and routes; the watchdog sweeps anything left after a crash.",
    ),
    "tunRootGuidePrereq": MessageLookupByLibrary.simpleMessage(
      "A rooted device with superuser rights granted to this app. The core creates its TUN device itself, so no VPN permission dialog is involved.",
    ),
    "tunRootGuideScenes": MessageLookupByLibrary.simpleMessage(
      "The closest root equivalent of VPN mode: full-device capture with the core managing routes itself (auto-route and auto-redirect). Pick it when VPN mode conflicts with another VPN app, or when you want the core — not Android — to own routing.",
    ),
    "tunRootGuideSteps": MessageLookupByLibrary.simpleMessage(
      "1. Open Settings and set Run Mode to TUN (Root).\n2. Go back and start the proxy as usual; grant the superuser prompt if one appears.\n3. To switch away, stop the proxy first, then pick another mode and start again.",
    ),
    "tunRootGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "Start fails with a root error: re-grant superuser rights in your root manager.\nSome traffic bypasses the proxy: check that no other tool holds a conflicting route; strict-route in TUN settings tightens this.\nIPv6 leaks: enable IPv6 in settings, or exclude IPv6 routes in the TUN settings.",
    ),
    "tunStackGvisorDesc": MessageLookupByLibrary.simpleMessage(
      "The gVisor user-space stack: full-featured and well isolated.",
    ),
    "tunStackMipsDesc": MessageLookupByLibrary.simpleMessage(
      "A lightweight user-space stack with low overhead. This is the default.",
    ),
    "tunStackMixedDesc": MessageLookupByLibrary.simpleMessage(
      "TCP through the system stack, UDP through gVisor.",
    ),
    "tunStackSystemDesc": MessageLookupByLibrary.simpleMessage(
      "Use the network stack built into the operating system.",
    ),
    "tunStartFailed": MessageLookupByLibrary.simpleMessage(
      "TUN failed to start: the virtual adapter could not be created, so traffic is not protected by the TUN proxy. Check administrator permission and TUN settings, then retry; expand the original message below to view or copy it.",
    ),
    "tunVirtualAddress": MessageLookupByLibrary.simpleMessage(
      "TUN Virtual Network Adapter",
    ),
    "tunnel": MessageLookupByLibrary.simpleMessage("Tunnel"),
    "tunnelAddress": MessageLookupByLibrary.simpleMessage("Listen Address"),
    "tunnelAddressHint": MessageLookupByLibrary.simpleMessage(
      "e.g.: 127.0.0.1:6553",
    ),
    "tunnelDesc": MessageLookupByLibrary.simpleMessage(
      "Use traffic forwarding tunnel",
    ),
    "tunnelList": MessageLookupByLibrary.simpleMessage("Forwarding List"),
    "tunnelNetwork": MessageLookupByLibrary.simpleMessage("Network Protocol"),
    "tunnelNetworkHint": MessageLookupByLibrary.simpleMessage("e.g.: tcp, udp"),
    "tunnelProxy": MessageLookupByLibrary.simpleMessage("Proxy Name"),
    "tunnelProxyHint": MessageLookupByLibrary.simpleMessage(
      "e.g.: proxy (optional)",
    ),
    "tunnelTarget": MessageLookupByLibrary.simpleMessage("Target Address"),
    "tunnelTargetHint": MessageLookupByLibrary.simpleMessage(
      "e.g.: 114.114.114.114:53",
    ),
    "tvScanImport": MessageLookupByLibrary.simpleMessage("Scan / LAN Import"),
    "tvScanImportDesc": MessageLookupByLibrary.simpleMessage(
      "Scan QR or push profile to TV via LAN",
    ),
    "tvScanManualUrl": MessageLookupByLibrary.simpleMessage(
      "Or enter directly in phone browser:",
    ),
    "tvScanNoNetwork": MessageLookupByLibrary.simpleMessage(
      "No available LAN detected, please check Wi-Fi",
    ),
    "tvScanStep1": MessageLookupByLibrary.simpleMessage(
      "Ensure phone and TV are on the same Wi-Fi network",
    ),
    "tvScanStep2": MessageLookupByLibrary.simpleMessage(
      "Scan the QR code with a supported camera or browser",
    ),
    "tvScanStep3": MessageLookupByLibrary.simpleMessage(
      "Paste subscription URL or upload profile on the webpage and push",
    ),
    "tvScanSuccess": MessageLookupByLibrary.simpleMessage(
      "Profile received, importing...",
    ),
    "tvScanWaiting": MessageLookupByLibrary.simpleMessage(
      "Waiting for profile from phone...",
    ),
    "twoColumns": MessageLookupByLibrary.simpleMessage("2 Columns"),
    "unableToUpdateCurrentProfileDesc": MessageLookupByLibrary.simpleMessage(
      "Unable to update the current profile. Check the network and that the subscription link has not expired, then tap update again.",
    ),
    "unauthorized": MessageLookupByLibrary.simpleMessage("Unauthorized"),
    "undo": MessageLookupByLibrary.simpleMessage("Undo"),
    "unifiedDelay": MessageLookupByLibrary.simpleMessage("Unified Delay"),
    "unifiedDelayDesc": MessageLookupByLibrary.simpleMessage(
      "Exclude handshake delays from testing",
    ),
    "unknown": MessageLookupByLibrary.simpleMessage("Unknown"),
    "unlockProxy": MessageLookupByLibrary.simpleMessage("Unlock"),
    "unlocked": MessageLookupByLibrary.simpleMessage("Completed"),
    "unnamed": MessageLookupByLibrary.simpleMessage("Unnamed"),
    "unpin": MessageLookupByLibrary.simpleMessage("Unpin"),
    "update": MessageLookupByLibrary.simpleMessage("Update"),
    "updateDownloadFailedReason": m147,
    "updateDownloading": MessageLookupByLibrary.simpleMessage(
      "Downloading the update",
    ),
    "updateInstallLaunchFailed": m148,
    "updatePartialSummary": m149,
    "updatePartialSummaryDetailed": m150,
    "updatePaused": MessageLookupByLibrary.simpleMessage("Paused"),
    "updateTime": MessageLookupByLibrary.simpleMessage("Update Time"),
    "updateUnverifiedDownloadAnyway": MessageLookupByLibrary.simpleMessage(
      "Download in Browser Anyway",
    ),
    "updateUnverifiedDownloadTitle": MessageLookupByLibrary.simpleMessage(
      "Unverified Download",
    ),
    "updateUnverifiedDownloadUnavailable": MessageLookupByLibrary.simpleMessage(
      "The unverified-download warning could not be shown, so the download page was not opened — this avoids downloading an unverified file without any warning. Check for updates again later; if it keeps failing, get the package from the GitHub release page yourself and check the source before installing.",
    ),
    "updateUnverifiedDownloadWarning": MessageLookupByLibrary.simpleMessage(
      "The app could not verify this release: the signed checksum manifest or the package digest needed for in-app verification is missing, so the file\'s integrity cannot be checked the way an in-app update is. Downloading in the browser means trust rests only on the GitHub website and the TLS connection — the app cannot guarantee the downloaded file has not been tampered with. If you do not fully trust the current network or source, cancel and check for updates again later. If you continue, the browser download page will open; check the source yourself before installing.",
    ),
    "updateVerifyFailed": MessageLookupByLibrary.simpleMessage(
      "The downloaded file failed verification and was deleted. Download it again; if it keeps failing, get the package from the GitHub release page.",
    ),
    "updateVerifying": MessageLookupByLibrary.simpleMessage(
      "Verifying the downloaded file",
    ),
    "upload": MessageLookupByLibrary.simpleMessage("Uplink"),
    "uploadSpeed": MessageLookupByLibrary.simpleMessage("Upload speed"),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
    "urlDesc": MessageLookupByLibrary.simpleMessage("Get profile via URL"),
    "urlTip": m151,
    "usageExpiryLabel": MessageLookupByLibrary.simpleMessage("Expires"),
    "usageRemainingLabel": MessageLookupByLibrary.simpleMessage("Remaining"),
    "usageStyle": MessageLookupByLibrary.simpleMessage("Usage Style"),
    "usageStyleBar": MessageLookupByLibrary.simpleMessage("Bars"),
    "usageStyleBarDesc": MessageLookupByLibrary.simpleMessage(
      "Show subscription usage as a progress bar.",
    ),
    "usageStyleConcentric": MessageLookupByLibrary.simpleMessage(
      "Concentric Rings",
    ),
    "usageStyleConcentricDesc": MessageLookupByLibrary.simpleMessage(
      "Show subscription usage as concentric rings.",
    ),
    "usageStyleRing": MessageLookupByLibrary.simpleMessage("Rings"),
    "usageStyleRingDesc": MessageLookupByLibrary.simpleMessage(
      "Show subscription usage as a single ring.",
    ),
    "usageTotalLabel": MessageLookupByLibrary.simpleMessage("Total"),
    "usageUsedLabel": MessageLookupByLibrary.simpleMessage("Used"),
    "useGlobalScriptOverride": MessageLookupByLibrary.simpleMessage(
      "Script per Profile",
    ),
    "useHosts": MessageLookupByLibrary.simpleMessage("Use Hosts"),
    "useHostsDesc": MessageLookupByLibrary.simpleMessage(
      "Check the hosts file first",
    ),
    "useSystemHosts": MessageLookupByLibrary.simpleMessage("Use System Hosts"),
    "useSystemHostsDesc": MessageLookupByLibrary.simpleMessage(
      "Also apply the operating system\'s own hosts file",
    ),
    "userAuth": MessageLookupByLibrary.simpleMessage("User Authentication"),
    "userAuthEmpty": MessageLookupByLibrary.simpleMessage(
      "No authentication configured, LAN connections do not require credentials",
    ),
    "username": MessageLookupByLibrary.simpleMessage("Username"),
    "usernameCannotContainColon": MessageLookupByLibrary.simpleMessage(
      "Username cannot contain colons",
    ),
    "value": MessageLookupByLibrary.simpleMessage("Value"),
    "vibrantScheme": MessageLookupByLibrary.simpleMessage("Vibrant"),
    "view": MessageLookupByLibrary.simpleMessage("View"),
    "viewDetailedIpData": MessageLookupByLibrary.simpleMessage(
      "View Detailed IP Data",
    ),
    "vpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "vpnDesc": MessageLookupByLibrary.simpleMessage("VPN-related settings"),
    "vpnEnableDesc": MessageLookupByLibrary.simpleMessage(
      "Route traffic via VpnService",
    ),
    "vpnStartFailed": MessageLookupByLibrary.simpleMessage(
      "VPN failed to start. Try again in a moment; if it keeps happening, restart the app.",
    ),
    "vpnSystemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "On with VPN by default",
    ),
    "vpnSystemProxyGuideBody": MessageLookupByLibrary.simpleMessage(
      "On a phone, VPN and system proxy on together is the normal default — they are not alternatives.\n\nVPN routes app traffic into the core. System proxy additionally attaches an HTTP proxy (this device\'s mixed port) to the VPN, so apps that read the system HTTP proxy hand their requests to the core that way; apps may ignore it, and those still go through the VPN. Turning it off does not turn the VPN off — traffic still follows the VPN and its rules.\n\nAndroid 10+ only. With the VPN off and system proxy on, a route-less VPN service advertises the proxy without capturing traffic (the VPN icon still shows): proxy-aware apps use the core, the rest go direct. Changing it while running needs a restart to apply.",
    ),
    "vpnSystemProxyGuideTitle": MessageLookupByLibrary.simpleMessage(
      "System proxy on Android",
    ),
    "vpnTip": MessageLookupByLibrary.simpleMessage(
      "Restart VPN to apply changes",
    ),
    "wakelock": MessageLookupByLibrary.simpleMessage("Wakelock"),
    "wakelockDescription": MessageLookupByLibrary.simpleMessage(
      "Keeps the screen on and app active in the background without requiring special CPU wakelock permissions.",
    ),
    "wakelockToggleFailed": MessageLookupByLibrary.simpleMessage(
      "Failed to toggle the wake lock; the state is unchanged",
    ),
    "wanderingCubes": MessageLookupByLibrary.simpleMessage("Wandering Cubes"),
    "wave": MessageLookupByLibrary.simpleMessage("Wave"),
    "waveSpinner": MessageLookupByLibrary.simpleMessage("Wave Spinner"),
    "weakNetwork": MessageLookupByLibrary.simpleMessage(
      "Weak-Network Adaptation",
    ),
    "weakNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "Adjusts on weak signal and handovers to avoid breaks and recover in seconds",
    ),
    "weakNetworkTierNormal": MessageLookupByLibrary.simpleMessage(
      "Current: normal network",
    ),
    "weakNetworkTierWeak": MessageLookupByLibrary.simpleMessage(
      "Now: weak signal / handing over — adjusted to keep streams alive",
    ),
    "weakNetworkUdpRestricted": MessageLookupByLibrary.simpleMessage(
      "UDP looks restricted on this network: UDP nodes are deprioritised in auto groups; TCP-type nodes work better",
    ),
    "webDAVConfiguration": MessageLookupByLibrary.simpleMessage(
      "WebDAV Configuration",
    ),
    "whitelist": MessageLookupByLibrary.simpleMessage("Whitelist"),
    "whitelistMode": MessageLookupByLibrary.simpleMessage("Whitelist Mode"),
    "windowMaximize": MessageLookupByLibrary.simpleMessage("Maximize window"),
    "windowMinimize": MessageLookupByLibrary.simpleMessage("Minimize window"),
    "windowPin": MessageLookupByLibrary.simpleMessage("Pin window on top"),
    "windowRestore": MessageLookupByLibrary.simpleMessage("Restore window"),
    "writeToSystem": MessageLookupByLibrary.simpleMessage("Write to System"),
    "writeToSystemDesc": MessageLookupByLibrary.simpleMessage(
      "Requires administrator privileges",
    ),
    "xattrUnsupportedFallback": MessageLookupByLibrary.simpleMessage(
      "The filesystem does not support file capabilities, falling back to setuid",
    ),
    "years": m152,
    "zygiskEnhance": MessageLookupByLibrary.simpleMessage(
      "Zygisk DNS Enhancement",
    ),
    "zygiskEnhanceDesc": MessageLookupByLibrary.simpleMessage(
      "Split system DNS per app and isolate resolver caches. Needs root and Zygisk Next (or Magisk built-in Zygisk) with the enhancement module installed.",
    ),
    "zygiskGuideNotes": MessageLookupByLibrary.simpleMessage(
      "The enhancement lives outside the app (a Zygisk module): uninstalling this app does not remove it, and removing it does not affect the app. Changing the toggle takes effect on the next proxy start.",
    ),
    "zygiskGuidePrereq": MessageLookupByLibrary.simpleMessage(
      "A rooted device, Zygisk Next installed (or Zygisk enabled in Magisk), the AsteriskEnhance-style module installed and enabled, then a reboot. This app detects the setup; the module itself is installed from your root manager.",
    ),
    "zygiskGuideScenes": MessageLookupByLibrary.simpleMessage(
      "Use it when system DNS leaks or apps bypass the proxy DNS: the enhancement routes the system resolver per app and keeps each app resolver cache separate, so name resolution follows the same split as the traffic.",
    ),
    "zygiskGuideSteps": MessageLookupByLibrary.simpleMessage(
      "1. Install Zygisk Next and the enhancement module in your root manager, enable both, and reboot.\n2. Back here, open Settings and turn on Zygisk DNS Enhancement; the status line should say Zygisk detected.\n3. Pick a root run mode (TPROXY, TUN2SOCKS or BPF2SOCKS) and start the proxy.",
    ),
    "zygiskGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "Status says not detected: the module is not installed/enabled, or the device was not rebooted after installing — reboot and check again.\nEnhancement on but DNS unchanged: it only applies to the root modes listed in step 3; VPN mode and TUN (Root) manage DNS themselves.\nAn app loses network with it on: turn the enhancement off for that app in the module app list, or disable the enhancement entirely.",
    ),
    "zygiskStatusMissing": MessageLookupByLibrary.simpleMessage(
      "Zygisk not detected",
    ),
    "zygiskStatusOk": MessageLookupByLibrary.simpleMessage("Zygisk detected"),
  };
}
