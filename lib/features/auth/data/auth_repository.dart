import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/storage/token_store.dart';

class AuthRepository {
  AuthRepository(this._dio, this._store);

  final Dio _dio;
  final TokenStore _store;

  Future<bool> hasSession() async => await _store.refresh != null;

  Future<void> login(String email, String password) async {
    final response = await _dio.post(
      '/auth/login',
      data: {'email': email, 'password': password},
    );
    await _store.save(response.data['data'] as Map<String, dynamic>);
  }

  Future<void> logout() async {
    try {
      await _dio.post('/auth/logout');
    } on DioException {
      // Offline logout still clears this phone
    } finally {
      await _store.clear();
    }
  }
}

final authRepositoryProvider = Provider(
  (ref) => AuthRepository(ref.read(dioProvider), ref.read(tokenStoreProvider)),
);
