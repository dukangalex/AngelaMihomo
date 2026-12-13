import 'package:angelamihomo/models/node.dart';
import 'package:flutter_test/flutter_test.dart';

ProxyNode _node(String? network, String? mode) {
  final proxy = <String, dynamic>{'name': 'n', 'type': 'vless'};
  if (network != null) proxy['network'] = network;
  if (mode != null) proxy['xhttp-opts'] = {'mode': mode};
  return ProxyNode(id: 'x', proxy: proxy);
}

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
