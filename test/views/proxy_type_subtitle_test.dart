import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/views/proxies/common.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Proxy proxy(String type, [String transport = '']) =>
      Proxy(name: 'fixture-node', type: type, transport: transport);

  test('protocol plus transport on the node card subtitle', () {
    expect(proxyTypeSubtitle(proxy('Vless', 'xhttp')), 'Vless·XHTTP');
    expect(proxyTypeSubtitle(proxy('Vless', 'ws')), 'Vless·WS');
    expect(proxyTypeSubtitle(proxy('Vmess', 'grpc')), 'Vmess·gRPC');
    expect(proxyTypeSubtitle(proxy('Trojan', 'ws')), 'Trojan·WS');
    expect(proxyTypeSubtitle(proxy('Vless', 'h2')), 'Vless·H2');
    expect(proxyTypeSubtitle(proxy('Vless', 'splithttp')), 'Vless·XHTTP');
  });

  test('no transport or plain TCP shows the protocol alone', () {
    expect(proxyTypeSubtitle(proxy('Vless')), 'Vless');
    expect(proxyTypeSubtitle(proxy('Vless', 'tcp')), 'Vless');
    expect(proxyTypeSubtitle(proxy('Shadowsocks')), 'Shadowsocks');
    expect(proxyTypeSubtitle(proxy('Direct')), 'Direct');
  });
}
