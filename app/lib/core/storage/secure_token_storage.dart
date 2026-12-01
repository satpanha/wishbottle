import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../utils/constants.dart';
import 'token_storage.dart';

class SecureTokenStorage implements TokenStorage {
  const SecureTokenStorage(this.storage);
  final FlutterSecureStorage storage;

  @override
  Future<String?> read() => storage.read(key: tokenStorageKey);
  @override
  Future<void> write(String token) => storage.write(key: tokenStorageKey, value: token);
  @override
  Future<void> clear() => storage.delete(key: tokenStorageKey);
}
