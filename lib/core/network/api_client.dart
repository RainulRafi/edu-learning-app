import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/token_store.dart';

const _baseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://jobs-task-api.bornocode.com/api/v1',
);

final sessionExpiredProvider = Provider((ref) {
  final controller = StreamController<void>.broadcast();
  ref.onDispose(controller.close);
  return controller;
});

final dioProvider = Provider((ref) {
  final store = ref.read(tokenStoreProvider);
  final expired = ref.read(sessionExpiredProvider);
  final options = BaseOptions(
    baseUrl: _baseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 15),
  );
  final dio = Dio(options);
  final plain = Dio(options); // for refresh and retry, no interceptor

  Future<void> endSession() async {
    await store.clear();
    expired.add(null);
  }

  // Queued: only one refresh runs at a time (refresh tokens are single use)
  dio.interceptors.add(
    QueuedInterceptorsWrapper(
      onRequest: (request, handler) async {
        final token = await store.access;
        if (token != null) request.headers['Authorization'] = 'Bearer $token';
        handler.next(request);
      },
      onError: (error, handler) async {
        final request = error.requestOptions;
        final code = errorCode(error);
        const fatal = {'TOKEN_MISSING', 'TOKEN_INVALID', 'SESSION_REVOKED'};
        if (fatal.contains(code)) await endSession();
        if (code != 'TOKEN_EXPIRED') return handler.next(error);

        try {
          var token = await store.access;
          // Refresh only if no earlier request has done it already
          if (request.headers['Authorization'] == 'Bearer $token') {
            final response = await plain.post(
              '/auth/refresh',
              data: {'refreshToken': await store.refresh},
            );
            await store.save(response.data['data'] as Map<String, dynamic>);
            token = await store.access;
          }
          request.headers['Authorization'] = 'Bearer $token';
          handler.resolve(await plain.fetch(request));
        } on DioException catch (e) {
          // A network failure must not log the student out
          if (e.response?.statusCode == 401) await endSession();
          handler.next(e);
        }
      },
    ),
  );
  return dio;
});

String? errorCode(DioException e) {
  final body = e.response?.data;
  if (body is Map && body['error'] is Map) {
    return body['error']['code'] as String?;
  }
  return null;
}

String friendlyError(Object error) {
  if (error is! DioException) return 'Something went wrong. Try again.';
  final body = error.response?.data;
  if (body is Map && body['error'] is Map) {
    return body['error']['message'] as String;
  }
  return 'No connection. Check your internet and try again.';
}
