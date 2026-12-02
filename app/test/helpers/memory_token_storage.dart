import 'package:wish_bottle/core/storage/token_storage.dart';

class MemoryTokenStorage implements TokenStorage {
  String? token;
  bool failClear = false;
  int clearCalls = 0;
  @override
  Future<String?> read() async => token;
  @override
  Future<void> write(String token) async {
    this.token = token;
  }

  @override
  Future<void> clear() async {
    clearCalls++;
    if (failClear) throw StateError('Storage unavailable');
    token = null;
  }
}
