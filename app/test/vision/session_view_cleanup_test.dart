import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the unused session screen has been removed', () {
    expect(File('lib/features/auth/presentation/views/session_view.dart').existsSync(), isFalse);
  });
}
