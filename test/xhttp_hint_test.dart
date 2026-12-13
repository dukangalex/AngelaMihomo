import 'package:angelamihomo/models/node.dart';
import 'package:flutter_test/flutter_test.dart';

ProxyNode _node(String? network, String? mode) => ProxyNode(
  id: 'x',
  proxy: {
    'name': 'n',
    'type': 'vless',
    if (network != null) 'network': network,
    if (mode != null) 'xhttp-opts': {'mode': mode},
  },
);

void main() {
  test('xhttp stream modes hint, packet-up and others do not', () {
    expect(_node('xhttp', 'stream-up').needsXhttpPacketUpHint, isTrue);
    expect(_node('xhttp', 'stream-one').needsXhttpPacketUpHint, isTrue);
    expect(_node('splithttp', 'stream-up').needsXhttpPacketUpHint, isTrue);
    expect(_node('xhttp', 'packet-up').needsXhttpPacketUpHint, isFalse);
    expect(_node('xhttp', 'auto').needsXhttpPacketUpHint, isFalse);
    expect(_node('xhttp', null).needsXhttpPacketUpHint, isFalse);
    expect(_node('ws', 'stream-up').needsXhttpPacketUpHint, isFalse);
  });
}
