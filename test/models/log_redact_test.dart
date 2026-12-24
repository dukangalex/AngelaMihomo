import 'package:angelamihomo/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('redactSensitiveText', () {
    test('订阅 URL 的查询令牌与路径被打码，主机保留', () {
      final out = redactSensitiveText(
        'Failed to fetch https://sub.example.com/api/v1/client/subscribe?token=abcdef123456',
      );
      expect(out, contains('https://sub.example.com/***'));
      expect(out, isNot(contains('abcdef123456')));
      expect(out, isNot(contains('subscribe')));
    });

    test('令牌在路径段里的订阅 URL 同样打码', () {
      final out = redactSensitiveText(
        'GET https://cdn.example.com/link/9f8e7d6c5b4a failed',
      );
      expect(out, contains('https://cdn.example.com/***'));
      expect(out, isNot(contains('9f8e7d6c5b4a')));
    });

    test('URL 里的 userinfo 被剔除', () {
      final out = redactSensitiveText(
        'WebDAV https://user:p4ssw0rd@dav.example.com:8080/remote.php/dav unreachable',
      );
      expect(out, contains('https://dav.example.com:8080/***'));
      expect(out, isNot(contains('p4ssw0rd')));
      expect(out, isNot(contains('user:')));
    });

    test('安装链接中编码与未编码的订阅地址都打码', () {
      final encoded = redactSensitiveText(
        'onAppLink: clash://install-config?url=https%3A%2F%2Fsub.example.com%2Fs%3Ftoken%3Ddeadbeef99&name=Test',
      );
      expect(encoded, isNot(contains('deadbeef99')));
      expect(encoded, contains('clash://***'));

      final plain = redactSensitiveText(
        'clash://install-config?url=https://sub.example.com/s?token=deadbeef99',
      );
      expect(plain, contains('clash://***'));
      expect(plain, isNot(contains('deadbeef99')));
      expect(plain, isNot(contains('sub.example.com')));
    });

    test('代理分享链接整体打码（载荷即凭据）', () {
      final vmess = redactSensitiveText(
        'imported vmess://eyJ2IjoiMiIsInBzIjoiTm9kZSJ9 done',
      );
      expect(vmess, contains('vmess://***'));
      expect(vmess, isNot(contains('eyJ2IjoiMiIsInBzIjoiTm9kZSJ9')));

      final vless = redactSensitiveText(
        'vless://b831381d-6324-4d53-ad4f-8cda48b30811@node.example.com:443?security=reality#Node',
      );
      expect(vless, 'vless://***');
      expect(vless, isNot(contains('b831381d')));
      expect(vless, isNot(contains('node.example.com')));
    });

    test('独立 UUID 与 YAML/JSON 片段中的凭据字段打码', () {
      final standalone = redactSensitiveText(
        'proxy id b831381d-6324-4d53-ad4f-8cda48b30811 rejected',
      );
      expect(standalone, isNot(contains('b831381d')));
      expect(standalone, contains('rejected'));

      final yaml = redactSensitiveText(
        '{name: HK-01, server: hk.example.com, port: 443, uuid: b831381d-6324-4d53-ad4f-8cda48b30811, password: p@ssw0rd}',
      );
      expect(yaml, isNot(contains('p@ssw0rd')));
      expect(yaml, isNot(contains('b831381d')));
      expect(yaml, contains('hk.example.com'));
      expect(yaml, contains('port: 443'));

      final json = redactSensitiveText(
        '{"password": "hunter2", "token": "tok12345"}',
      );
      expect(json, isNot(contains('hunter2')));
      expect(json, isNot(contains('tok12345')));
    });

    test('Authorization 凭据打码', () {
      final bearer = redactSensitiveText(
        'header Authorization: Bearer abcdef0123456789 sent',
      );
      expect(bearer, contains('Bearer ***'));
      expect(bearer, isNot(contains('abcdef0123456789')));

      final basic = redactSensitiveText(
        'Proxy-Authorization: Basic dXNlcjpwYXNz',
      );
      expect(basic, contains('Basic ***'));
      expect(basic, isNot(contains('dXNlcjpwYXNz')));
    });

    test('Dio 风格错误里的订阅 URL 打码', () {
      final out = redactSensitiveText(
        'DioException [connection error]: uri: https://sub.example.com/get?token=zzz999 failed',
      );
      expect(out, isNot(contains('zzz999')));
      expect(out, contains('https://sub.example.com/***'));
    });

    test('诊断必需信息保持原样', () {
      const dial =
          '[TCP] dial DIRECT mihomo --> 223.5.5.5:853 error: dial tcp 223.5.5.5:853: tun lifecycle is transitioning';
      expect(redactSensitiveText(dial), dial);
      expect(
        redactSensitiveText('Start initial provider bilibili'),
        'Start initial provider bilibili',
      );
      expect(redactSensitiveText(''), '');
    });

    test('DoH 查询 URL 保留端点主机、去掉查询载荷', () {
      final out = redactSensitiveText(
        '[DNS] https://doh.pub:443/dns-query?dns=AAABAAABAAAAAAAAA3d3 failed',
      );
      expect(out, contains('https://doh.pub:443/***'));
      expect(out, isNot(contains('AAABAAAB')));
    });

    test('邮箱/MAC/JWT/Cookie/更多分享链接/用户路径打码', () {
      final out = redactSensitiveText(
        'login user.name+tag@example.com mac AA:BB:CC:DD:EE:FF '
        'jwt eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxMjM0NTY3ODkwIn0.signaturepart '
        'Cookie: session=abc123secret; theme=dark '
        'socks5://user:pass@host.example.com:1080 '
        'path /home/alice/.config/app and C:\\Users\\alice\\AppData',
      );
      expect(out, isNot(contains('example.com')));
      expect(out, isNot(contains('AA:BB')));
      expect(out, isNot(contains('eyJhbGci')));
      expect(out, isNot(contains('abc123secret')));
      expect(out, isNot(contains('alice')));
      expect(out, contains('socks5://***'));
      expect(out, contains('/home/***/.config/app'));
      expect(out, contains(r'C:\Users\***\AppData'));
      expect(redactSensitiveText(out), out);
    });

    test('Cookie 每一对的值都打码，键名与标志保留', () {
      final out = redactSensitiveText(
        'Cookie: session=synth-session-1; theme=synth-theme; '
        'prefs=synth-prefs\n'
        'Set-Cookie: id=synth-id-2; Path=/synth; HttpOnly; Secure',
      );
      expect(out, isNot(contains('synth-session-1')));
      expect(out, isNot(contains('synth-theme')));
      expect(out, isNot(contains('synth-prefs')));
      expect(out, isNot(contains('synth-id-2')));
      expect(out, contains('session=***'));
      expect(out, contains('theme=***'));
      expect(out, contains('HttpOnly'));
      expect(redactSensitiveText(out), out);
    });

    test('Digest 全部凭据字段打码，算法与形状保留', () {
      final out = redactSensitiveText(
        'Authorization: Digest username="synth-user", '
        'realm="synth-realm", nonce="synth-nonce", '
        'uri="/synth/path", response="synth-response", '
        'opaque="synth-opaque", cnonce="synth-cnonce", '
        'qop=auth, nc=00000001, algorithm=MD5',
      );
      for (final secret in [
        'synth-user',
        'synth-realm',
        'synth-nonce',
        'synth/path',
        'synth-response',
        'synth-opaque',
        'synth-cnonce',
      ]) {
        expect(out, isNot(contains(secret)), reason: secret);
      }
      expect(out, contains('username=***'));
      expect(out, contains('algorithm=MD5'));
      expect(redactSensitiveText(out), out);
    });

    test('age 私钥与 Token scheme 打码', () {
      final out = redactSensitiveText(
        'key AGE-SECRET-KEY-1SYNTHSYNTHSYNTH header '
        'Authorization: Token synth-token-abcdef',
      );
      expect(out, isNot(contains('SYNTHSYNTH')));
      expect(out, isNot(contains('synth-token-abcdef')));
      expect(out, contains('Token ***'));
    });

    test('幂等：二次脱敏结果不变', () {
      const raw =
          'fetch https://sub.example.com/s?token=tok999 via vmess://eyJ2IjoiMiJ9 uuid b831381d-6324-4d53-ad4f-8cda48b30811';
      final once = redactSensitiveText(raw);
      expect(redactSensitiveText(once), once);
    });
  });

  group('Log 工厂统一脱敏', () {
    test('Log.app 打码订阅令牌', () {
      final log = Log.app(
        'update failed: https://sub.example.com/s?token=t0ken123',
      );
      expect(log.payload, isNot(contains('t0ken123')));
      expect(log.payload, contains('https://sub.example.com/***'));
    });

    test('Log.core 打码且保留模块拆分', () {
      final log = Log.core({
        'LogLevel': 'error',
        'Payload':
            '[Profile] fetch https://sub.example.com/x?token=t0ken123 failed',
        'time': 1760000000123,
      });
      expect(log.module, 'Profile');
      expect(log.payload, isNot(contains('t0ken123')));
      expect(log.payload, contains('https://sub.example.com/***'));
      expect(log.payload, startsWith('fetch'));
    });
  });

  group('redactLogForExport 导出脱敏', () {
    test('域名/IP/包名打码，时间与错误形状保留', () {
      const raw =
          '2026-12-14T19:04:08.602 warning core TCP '
          '198.18.0.1:45150(com.example.app) --> www.example.com:443 '
          'match RuleSet/google using Main[NodeA] '
          'dial DIRECT mihomo --> [2001:db8::1]:443 error: ip version error '
          'https://sub.example.net/path?token=<redacted>';
      final out = redactLogForExport(raw);
      expect(out, isNot(contains('example.com')));
      expect(out, isNot(contains('example.net')));
      expect(out, isNot(contains('198.18.0.1')));
      expect(out, isNot(contains('2001:db8')));
      expect(out, isNot(contains('com.example.app')));
      expect(out, contains('19:04:08'));
      expect(out, contains('ip version error'));
      expect(out, contains('RuleSet/google'));
      expect(redactLogForExport(out), out);
    });

    test('非常见后缀主机打码（与 TLD 无关）', () {
      const raw =
          'TCP ***(***) --> api.example.zzz:443 match RuleSet/geolocation-!cn '
          'dial tcp: lookup host.example.qqq: no such host '
          'https://node.example.sb/path';
      final out = redactLogForExport(raw);
      expect(out, isNot(contains('example.zzz')));
      expect(out, isNot(contains('example.qqq')));
      expect(out, isNot(contains('example.sb')));
      expect(out, contains('no such host'));
      expect(redactLogForExport(out), out);
    });

    test('括号内来源包名整段打码（任意结尾段）', () {
      const raw =
          '198.18.0.1:45150(org.example.messenger) --> ***:443 '
          '198.18.0.2:45151(com.example.mm) --> ***:443';
      final out = redactLogForExport(raw);
      expect(out, isNot(contains('messenger')));
      expect(out, isNot(contains('com.example')));
      expect(out, contains('(***)'));
      expect(redactLogForExport(out), out);
    });

    test('IPv6 双冒号结尾/开头形态打码，时钟保留', () {
      const raw =
          '2026-12-15T00:39:25 warning dial DIRECT mihomo --> '
          '2001:db8:1:: error: ip version error: 2001:db8:: '
          'does not match, peer fe80:: and ::1 unreachable';
      final out = redactLogForExport(raw);
      expect(out, isNot(contains('2001:db8')));
      expect(out, isNot(contains('fe80')));
      expect(out, isNot(contains('::1')));
      expect(out, contains('00:39:25'));
      expect(out, contains('ip version error'));
      expect(redactLogForExport(out), out);
    });

    test('节点名/组名/订阅名打码，DIRECT/REJECT 与规则名保留', () {
      const raw =
          'TCP *** --> ***:443 match RuleSet/google '
          'using My Group[HK Node 01] dial My Group[HK Node 01] --> ***:443 '
          'TCP *** --> ***:80 match Match using DIRECT '
          'TCP *** --> ***:443 match RuleSet/ads using REJECT[REJECT] '
          'auto update failed for profile My Subscription: timeout '
          '[AutoUpdate] Failed to update My Subscription: timeout '
          'switched to profile 1793192592372 (full rebuild) '
          'apply profile (reason: debounced-apply)';
      final out = redactLogForExport(raw);
      expect(out, isNot(contains('My Group')));
      expect(out, isNot(contains('HK Node')));
      expect(out, isNot(contains('My Subscription')));
      expect(out, contains('using ***[***]'));
      expect(out, contains('using DIRECT'));
      expect(out, contains('using REJECT[REJECT]'));
      expect(out, contains('RuleSet/google'));
      expect(out, contains('profile 1793192592372'));
      expect(out, contains('apply profile (reason: debounced-apply)'));
      expect(redactLogForExport(out), out);
    });

    test('切换被拒/测速失败/健康检查等行形的组名节点名打码', () {
      const raw =
          '[Proxy] Switch My Group to HK Node 01 refused by core: not found\n'
          'node switch refused for group My Group; selection rolled back\n'
          'Delay test failed for HK Node 01: timeout after 5s\n'
          'bundle member My Subscription: HTTP error code: 503\n'
          'Health Checking, proxy: HK Node 01, url: https://example.com/generate_204\n'
          'because My Group failed multiple times, activate health check\n'
          'ProxyGroup: My Group failed count: 3\n'
          'The group [My Group] with dialer-proxy configuration is not allowed\n'
          '[Rule] rematch cycle detected on HK Node 01\n'
          'Start initial provider My Subscription\n'
          'TCP 198.18.0.1:1234 --> www.example.com:443 match Match using My Group\n'
          'TCP 198.18.0.1:1234 --> www.example.com:80 match Match using DIRECT';
      final out = redactLogForExport(raw);
      expect(out, isNot(contains('My Group')));
      expect(out, isNot(contains('HK Node')));
      expect(out, isNot(contains('My Subscription')));
      expect(out, contains('Switch *** to *** refused by core: not found'));
      expect(out, contains('Delay test failed for ***: timeout'));
      expect(out, contains('using DIRECT'));
      expect(redactLogForExport(out), out);
    });

    test('合成样本导出残留为零，DIRECT/REJECT/规则名/错误形状保留', () {
      // Synthetic identifiers only — no real subscription, node,
      // group, domain or credential shapes from any user.
      const identifiers = [
        'Synth Group Alpha',
        'Synth Node 01',
        'Synth Subscription',
        'synth-node.example.invalid',
        'www.synth-site.example.invalid',
        '203.0.113.7',
        '2001:db8:abcd::9',
        'synth-token-123456',
        'synth-password-123456',
        'b831381d-6324-4d53-ad4f-8cda48b30811',
        'SynthSub-backup',
        'com.synth.messenger',
      ];
      const raw =
          '2026-12-20T01:02:03 warning [TCP] 198.18.0.1:45150(com.synth.messenger) '
          '--> www.synth-site.example.invalid:443 match RuleSet/google '
          'using Synth Group Alpha[Synth Node 01]\n'
          '[TCP] dial Synth Group Alpha[Synth Node 01] (match RuleSet/google) '
          '198.18.0.1:45151 --> 203.0.113.7:443 error: dial tcp 203.0.113.7:443: '
          'connect: connection refused\n'
          '[Proxy] Switch Synth Group Alpha to Synth Node 01 refused by core: '
          'proxy not found\n'
          'Delay test failed for Synth Node 01: timeout\n'
          'auto update failed for profile Synth Subscription: '
          'https://synth-node.example.invalid/sub?token=<redacted>\n'
          'password: synth-password-123456 uuid: '
          'b831381d-6324-4d53-ad4f-8cda48b30811 peer [2001:db8:abcd::9]:443\n'
          'saved /home/synthuser/Downloads/SynthSub-backup.zip\n'
          'TCP 198.18.0.1:1 --> www.synth-site.example.invalid:80 '
          'match Match using DIRECT\n'
          'TCP 198.18.0.1:2 --> www.synth-site.example.invalid:443 '
          'match RuleSet/ads using REJECT[REJECT]';
      final out = redactLogForExport(raw);
      final residual = [
        for (final id in identifiers)
          if (out.contains(id)) id,
      ];
      expect(residual, isEmpty, reason: 'export residual: $residual\n$out');
      expect(out, contains('using DIRECT'));
      expect(out, contains('using REJECT[REJECT]'));
      expect(out, contains('RuleSet/google'));
      expect(out, contains('connection refused'));
      expect(out, contains('01:02:03'));
      expect(redactLogForExport(out), out);
    });

    test('路径掩码到文件名级，裸文件名与规则名保留', () {
      const raw =
          'open /home/synthuser/Downloads/SynthSub-backup.zip and '
          r'C:\Users\synthuser\Documents\SynthSub-profile.yaml and '
          'profiles/1793192592372.yaml load config.yaml libmeta.so '
          'match RuleSet/google';
      final out = redactLogForExport(raw);
      expect(out, isNot(contains('SynthSub')));
      expect(out, isNot(contains('1793192592372')));
      expect(out, contains('***.zip'));
      expect(out, contains('***.yaml'));
      expect(out, contains('config.yaml'));
      expect(out, contains('libmeta.so'));
      expect(out, contains('RuleSet/google'));
      expect(redactLogForExport(out), out);
    });

    test('compatible provider 与 RUST-HOT target 三流都打码', () {
      // The same payload in bracket stream (in-memory line),
      // tab stream (runtime store) and raw copy shape.
      const raw =
          '2026-12-20 01:02:03.123 [info] [core] Start initial '
          'compatible provider Synth Group Alpha\n'
          '2026-12-20T01:02:03.123\tinfo\tcore\t\tStart initial '
          'compatible provider Synth Group Alpha\n'
          'Start initial compatible provider Synth Group Alpha\n'
          '2026-12-20 01:02:03.123 [info] [core/RUST-HOT] decision '
          '#12 rule=34 target=Synth Group Alpha stageA=1 resolved=2 '
          'fallbacks=0\n'
          '2026-12-20T01:02:03.123\tinfo\tcore\tRUST-HOT\tdecision '
          '#12 rule=34 target=Synth Group Alpha stageA=1 resolved=2 '
          'fallbacks=0\n'
          '[RUST-HOT] validation mismatch rule=34 '
          'rust-target=Synth Group Alpha go-matched=true '
          'go-target=Synth Group Beta\n'
          '[RUST-HOT] decision #13 rule=35 target=DIRECT stageA=1 '
          'resolved=0 fallbacks=0\n'
          '[RUST-SHADOW] mismatch go=34/Synth Group Alpha '
          'rust=35/Synth Group Beta\n'
          '[RUST-FAKEIP] probe mismatch go=34/Synth Group Alpha '
          'rust=35/DIRECT err=none\n'
          '[RUST-SHADOW] mismatch rust error go=34/Synth Group Alpha '
          'err=boom\n'
          '[RUST-HOT] rule provider Synth Provider updated, '
          'snapshot invalidated, re-probing';
      final out = redactLogForExport(raw);
      expect(out, isNot(contains('Synth Group')));
      expect(out, isNot(contains('Synth Provider')));
      expect(out, contains('Start initial compatible provider ***'));
      expect(out, contains('target=*** stageA=1'));
      expect(out, contains('rust-target=*** go-matched=true'));
      expect(out, contains('go-target=***'));
      expect(out, contains('target=DIRECT stageA=1'));
      expect(out, contains('go=34/*** rust=35/***'));
      expect(out, contains('rust=35/DIRECT'));
      expect(out, contains('01:02:03'));
      expect(redactLogForExport(out), out);
    });

    test('ip version error 完整 IPv6 与裸主机名打码', () {
      const raw =
          '[TCP] dial Synth Group Alpha[Synth Node 01] --> '
          '2001:db8:85a3:0:0:8a2e:370:7334:443 error: ip version '
          'error: 2001:db8:85a3:0:0:8a2e:370:7334 is an IPv6 '
          'address, IPv4 was requested\n'
          '[TCP] dial DIRECT mihomo --> synthbarehost:443 error: '
          'ip version error: synthbarehost is an IPv6 address, '
          'IPv4 was requested\n'
          'dial tcp: lookup synthbarehost: no such host\n'
          'dial tcp: lookup synthbarehost on 203.0.113.53:53: '
          'no such host\n'
          'dial tcp synthbarehost:443: connect: connection refused\n'
          '[TCP] 198.18.0.1:1234(synthproc, uid=10123) --> '
          'synthbarehost:443 match Match using DIRECT\n'
          'peer 2001:db8:abcd::9 and ::ffff:203.0.113.7 and '
          '2001:db8::203.0.113.7:443 '
          'and fe80::1%wlan0 and [fe80::1%wlan0]:443 unreachable.\n'
          'couldn\'t find ip: synthbarehost\n'
          '[ICMP] failed to connect to synthbarehost';
      final out = redactLogForExport(raw);
      expect(out, isNot(contains('2001:db8')));
      expect(out, isNot(contains('synthbarehost')));
      expect(out, isNot(contains('203.0.113')));
      expect(out, isNot(contains('fe80')));
      expect(out, isNot(contains('wlan0')));
      expect(out, isNot(contains('synthproc')));
      expect(out, contains('ip version error: *** is an IPv6'));
      expect(out, contains('lookup ***: no such host'));
      expect(out, contains('using DIRECT'));
      expect(out, contains('uid=10123'));
      expect(redactLogForExport(out), out);
    });

    test('stored selection 与 provider 名称行打码', () {
      const raw =
          '[APP] stored selection "Synth Node 01" in group '
          '"Synth Group Alpha" is an info node, landing on '
          '"Synth Node 02" instead\n'
          '2026-12-20T01:02:03.123\twarning\tcore\tAPP\tstored '
          'selection "Synth Node 01" is no longer a member of '
          'group "Synth Group Alpha", discarding it\n'
          '[APP] group "Synth Group Alpha" landed on info node '
          '"Synth Node 01", landing on "Synth Node 02" instead\n'
          '[Provider] Synth Subscription pull error: timeout\n'
          '2026-12-20 01:02:03.123 [warning] [core/Provider] '
          'Synth Subscription not updated for a long time, '
          'force refresh\n'
          '2026-12-20T01:02:03.123\tinfo\tcore\tProvider\t'
          "Synth Subscription's content update\n"
          '[Provider] Synth Subscription extract successful '
          'from bundle file\n'
          'initial proxy provider Synth Subscription error: boom\n'
          'initial rule provider Synth Provider error: boom\n'
          'Synth Provider provider is domain, only matching '
          'domain rules in fake-ip-filter';
      final out = redactLogForExport(raw);
      expect(out, isNot(contains('Synth Node')));
      expect(out, isNot(contains('Synth Group')));
      expect(out, isNot(contains('Synth Subscription')));
      expect(out, isNot(contains('Synth Provider')));
      expect(out, contains('stored selection "***" in group "***"'));
      expect(out, contains('landing on "***" instead'));
      expect(out, contains('*** pull error: timeout'));
      expect(out, contains('initial proxy provider *** error: boom'));
      expect(out, contains('*** provider is domain, only matching'));
      expect(redactLogForExport(out), out);
    });

    test('其余点名行形打码（适配器/监听/嗅探/DNS/缓存）', () {
      const raw =
          'Closing outdated proxy [Synth Node 01]\n'
          'Synth Node 01 UDP is not supported\n'
          'proxy adapter [Synth Node 01] UDP is not supported\n'
          'Synth Node 01 failed to get the second response from '
          'https://synth.example.invalid/x: boom\n'
          '[Rule] rematch proxy Synth Node 01 update metadata to '
          'rematch-name="Synth Group Alpha" sub-rule="synth-rule"\n'
          'Finished initial GeoIP rule CN => Synth Group Alpha, '
          'records: 123\n'
          '[CacheFile] read cache for key selected:Synth Group '
          'Alpha failed: boom\n'
          '[CacheFile] evict storage entry Synth Group Alpha to '
          'make room for Synth Group Beta\n'
          'Wrong protocol-param for Synth Node 01, only digits '
          'are expected before \':\'\n'
          'AnyTLS[synth-inbound] proxy listening at: '
          '203.0.113.7:443\n'
          'Tunnel(tcp/synth-tunnel) proxy Synth Node 01 '
          'listening at: 203.0.113.7:443\n'
          'Tunnel[synth-tunnel](tcp)proxy listening at: '
          '203.0.113.7:443\n'
          'Listener synth-inbound listen err: boom\n'
          '[Tailscale](Synth Node 01) start login failed: boom\n'
          '2026-12-20 01:02:03.123 [warning] [core/Tailscale] '
          '(Synth Node 01) start login failed: boom\n'
          '2026-12-20T01:02:03.123\twarning\tcore\tTailscale\t'
          '(Synth Node 01) start login failed: boom\n'
          'Auth success from 203.0.113.7:1234 -> synthuser\n'
          '[Sniffer] Skip sni[synthbarehost]\n'
          '[Sniffer] Skip sniffing[synthbarehost] due to '
          'multiple failures\n'
          '[Sniffer] Sniff tcp [198.18.0.1:1234]-->[synthbarehost] '
          'success, replace domain [synthbarehost]-->[synthother]\n'
          '[DNS] resolve synthbarehost A from 203.0.113.53:53\n'
          '[DNS] synthbarehost --> 203.0.113.7 from 203.0.113.53:53\n'
          '[DNS] cache hit synthbarehost --> 203.0.113.7, expire '
          'at 2026-12-20 01:02:03\n'
          '[DNS Server] Exchange ;synthbarehost.\tIN\t A failed: '
          'boom\n'
          'DNS [synth-policy] config with ecs: 203.0.113.0\n'
          '[DNS] system dns update to [synthbarehost '
          '203.0.113.53]\n'
          'health check url: synthbarehost/check exists\n'
          'skip invalid domain from rule provider: synthbarehost\n'
          'parse classical rule [PROCESS-NAME,synthproc,DIRECT] '
          'error: boom';
      final out = redactLogForExport(raw);
      for (final id in [
        'Synth Node',
        'Synth Group',
        'synth-inbound',
        'synth-tunnel',
        'synthuser',
        'synthbarehost',
        'synthother',
        'synth-policy',
        'synthproc',
        '203.0.113',
        'synth.example',
      ]) {
        expect(out, isNot(contains(id)), reason: '$id in:\n$out');
      }
      expect(out, contains('sub-rule="synth-rule"'));
      expect(out, contains('GeoIP rule CN => ***'));
      expect(out, contains('AnyTLS[***] proxy listening at: ***'));
      expect(out, contains('[Tailscale](***)'));
      expect(out, contains('[core/Tailscale] (***)'));
      expect(out, contains('Skip sni[***]'));
      expect(redactLogForExport(out), out);
    });

    test('合成样本全行形残留为零（邮箱/UUID/tskey/分享链接）', () {
      const identifiers = [
        'Synth Group Alpha',
        'Synth Node 01',
        'Synth Subscription',
        'synthbarehost',
        'synth-node.example.invalid',
        '203.0.113.7',
        '2001:db8:abcd::9',
        'synth@example.invalid',
        'b831381d-6324-4d53-ad4f-8cda48b30811',
        'tskey-auth-synthsecret123',
        'synthsecret123',
      ];
      const raw =
          '2026-12-20 01:02:03.123 [info] [core] Start initial '
          'compatible provider Synth Group Alpha\n'
          '[RUST-HOT] decision #1 rule=2 target=Synth Group Alpha '
          'stageA=1 resolved=2 fallbacks=0\n'
          '[APP] stored selection "Synth Node 01" in group '
          '"Synth Group Alpha" is an info node, landing on '
          '"Synth Node 01" instead\n'
          '[Provider] Synth Subscription pull error: '
          'https://synth-node.example.invalid/sub?token=x\n'
          '[TCP] dial DIRECT mihomo --> synthbarehost:443 error: '
          'ip version error: 2001:db8:abcd::9 is an IPv6 address, '
          'IPv4 was requested\n'
          'login synth@example.invalid uuid '
          'b831381d-6324-4d53-ad4f-8cda48b30811 key '
          'tskey-auth-synthsecret123 link '
          'vless://b831381d-6324-4d53-ad4f-8cda48b30811'
          '@synth-node.example.invalid:443#Synth Node 01\n'
          'TCP 198.18.0.1:1 --> synthbarehost:80 match Match '
          'using DIRECT\n'
          'TCP 198.18.0.1:2 --> 203.0.113.7:443 match RuleSet/ads '
          'using REJECT[REJECT]';
      final out = redactLogForExport(raw);
      final residual = [
        for (final id in identifiers)
          if (out.contains(id)) id,
      ];
      expect(residual, isEmpty, reason: 'export residual: $residual\n$out');
      expect(out, contains('using DIRECT'));
      expect(out, contains('using REJECT[REJECT]'));
      expect(out, contains('RuleSet/ads'));
      expect(out, contains('01:02:03'));
      expect(redactLogForExport(out), out);
    });

    test('combined11/12 新行形打码（fast retest/UDP entry/WG peer）', () {
      const raw =
          'ProxyGroup: Synth Group Alpha fast retest of '
          '🇯🇵 Synth Node 01 failed, switching away\n'
          '2026-12-21T01:02:03.123\twarning\tcore\tProxyGroup\t'
          'ProxyGroup: Synth Group Beta fast retest of '
          'Synth Node 02 failed, switching away\n'
          '[UDP](Synth Group Alpha) entry Synth Node 01 cannot '
          'relay UDP (boom); UDP picks skip it for 5m0s\n'
          '(Synth Group Alpha) entry Synth Node 01 cannot relay '
          'UDP (boom); UDP picks skip it for 5m0s\n'
          '[WG](Synth Node 01) peer(AbCd…WxYz) - Failed to send '
          'handshake initiation: boom\n'
          'peer(AbCd...WxYz) - Failed to send handshake '
          'initiation: boom\n'
          '[WG](Synth Node 01) endpoint synthbarehost '
          'resolution failed (boom), reusing last known address '
          '203.0.113.7';
      final out = redactLogForExport(raw);
      for (final id in [
        'Synth Group',
        'Synth Node',
        'AbCd',
        'WxYz',
        'synthbarehost',
        '203.0.113',
      ]) {
        expect(out, isNot(contains(id)), reason: '$id in:\n$out');
      }
      expect(
        out,
        contains(
          'ProxyGroup: *** fast retest of *** failed, '
          'switching away',
        ),
      );
      expect(out, contains('[UDP](***) entry *** cannot relay UDP'));
      expect(out, contains('(***) entry *** cannot relay UDP'));
      expect(out, contains('peer(***) - Failed to send handshake'));
      expect(redactLogForExport(out), out);
    });

    test('文件名/版本/规则名保留', () {
      const raw =
          'load config.yaml libmeta.so version 1.19.8-chain.36 '
          'match RuleSet/google geosite:cn using Main[NodeA]';
      final out = redactLogForExport(raw);
      expect(out, contains('config.yaml'));
      expect(out, contains('libmeta.so'));
      expect(out, contains('1.19.8-chain.36'));
      expect(out, contains('RuleSet/google'));
      expect(out, contains('geosite:cn'));
    });
  });
}
