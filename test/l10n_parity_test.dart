import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _arb(String lang) =>
    jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync())
        as Map<String, dynamic>;

Set<String> _messages(Map<String, dynamic> arb) =>
    arb.keys.where((k) => !k.startsWith('@')).toSet();

void main() {
  test('app_en.arb tem exatamente as mesmas chaves de app_pt.arb', () {
    final pt = _messages(_arb('pt'));
    final en = _messages(_arb('en'));
    expect(pt.difference(en), isEmpty, reason: 'faltam em en');
    expect(en.difference(pt), isEmpty, reason: 'sobram em en');
  });

  test('nenhuma tradução en vazia', () {
    final en = _arb('en');
    for (final k in _messages(en)) {
      expect((en[k] as String).trim(), isNotEmpty, reason: k);
    }
  });
}
