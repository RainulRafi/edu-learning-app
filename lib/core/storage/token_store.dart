import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStore {
  static const _storage = FlutterSecureStorage();

  Future<String?> get access => _storage.read(key: 'access');
  Future<String?> get refresh => _storage.read(key: 'refresh');

  Future<void> save(Map<String, dynamic> data) async {
    await _storage.write(key: 'access', value: data['accessToken'] as String);
    await _storage.write(key: 'refresh', value: data['refreshToken'] as String);
  }

  Future<void> clear() async {
    await _storage.delete(key: 'access');
    await _storage.delete(key: 'refresh');
  }
}

final tokenStoreProvider = Provider((ref) => TokenStore());
