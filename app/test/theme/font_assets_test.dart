import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/core/theme/font_license.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'font manifest bundles all Nunito weights without remote URLs',
    _manifest,
  );
  test(
    'Nunito OFL is available through the application license registry',
    _license,
  );
  for (final entry in _weights.entries) {
    test(
      'bundled Nunito ${entry.key} has weight ${entry.value}',
      () => _font(entry),
    );
  }
}

const _weights = {
  'Regular': 400,
  'SemiBold': 600,
  'Bold': 700,
  'ExtraBold': 800,
  'Black': 900,
};

Future<void> _manifest() async {
  final json =
      jsonDecode(await rootBundle.loadString('FontManifest.json'))
          as List<Object?>;
  final fonts = json.cast<Map<String, Object?>>();
  final nunito = fonts.singleWhere((font) => font['family'] == 'Nunito');
  final faces = (nunito['fonts']! as List<Object?>)
      .cast<Map<String, Object?>>();
  expect(faces.map((face) => face['weight']), _weights.values);
  expect(
    faces.map((face) => face['asset']),
    _weights.keys.map((name) => 'assets/fonts/Nunito-$name.ttf'),
  );
}

Future<void> _license() async {
  registerFontLicense();
  final entry = await LicenseRegistry.licenses.firstWhere(
    (e) => e.packages.contains('Nunito'),
  );
  final text = entry.paragraphs.map((p) => p.text).join('\n');
  expect(text, contains('SIL OPEN FONT LICENSE Version 1.1'));
  expect(text, contains('Nunito Project Authors'));
}

Future<void> _font(MapEntry<String, int> face) async {
  final data = await rootBundle.load('assets/fonts/Nunito-${face.key}.ttf');
  expect(data.getUint32(0), 0x00010000);
  expect(data.getUint16(_table(data, 0x4f532f32) + 4), face.value);
  expect(_family(data), startsWith('Nunito'));
}

int _table(ByteData data, int tag) {
  for (var i = 0; i < data.getUint16(4); i++) {
    final record = 12 + i * 16;
    if (data.getUint32(record) == tag) return data.getUint32(record + 8);
  }
  throw StateError('Required TrueType table is missing');
}

String _family(ByteData data) {
  final table = _table(data, 0x6e616d65);
  for (var i = 0; i < data.getUint16(table + 2); i++) {
    final record = table + 6 + i * 12;
    if (data.getUint16(record) != 3 || data.getUint16(record + 6) != 1) {
      continue;
    }
    final start =
        table + data.getUint16(table + 4) + data.getUint16(record + 10);
    return String.fromCharCodes([
      for (var j = 0; j < data.getUint16(record + 8); j += 2)
        data.getUint16(start + j),
    ]);
  }
  throw StateError('Required font family name is missing');
}
