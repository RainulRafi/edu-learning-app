import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/storage/local_store.dart';
import 'models.dart';

import 'dart:math';

class CourseRepository {
  CourseRepository(this._dio, this._store);

  final Dio _dio;
  final LocalStore _store;
  bool _sending = false;
  bool _again = false;

  /// Shows the saved copy at once, then updates it from the server.
  Stream<dynamic> _cacheFirst(String path) async* {
    final cached = await _store.read(path);
    if (cached != null) yield cached;
    try {
      final response = await _getWithRetry(path);
      final Object fresh = response.data['data'];
      await _store.write(path, fresh);
      yield fresh;
    } on DioException {
      if (cached == null) rethrow;
    }
  }

  Stream<List<Course>> myCourses() => _cacheFirst('/me/courses?limit=100')
      .map((data) => [for (final item in data as List) Course.fromJson(item)]);

  Stream<List<Lesson>> lessons(String courseId) => _cacheFirst(
    '/courses/$courseId/lessons',
  ).map((data) => [for (final item in data as List) Lesson.fromJson(item)]);

  /// Server progress by lesson id.
  Stream<Map<String, dynamic>> progress(String courseId) =>
      _cacheFirst('/courses/$courseId/progress').map(
        (data) => {
          for (final p in data['lessons'] as List) p['lessonId'] as String: p,
        },
      );

  Future<Set<String>> pendingLessons() async => {
    for (final key in await _store.keys())
      if (key.startsWith('pending:')) key.substring('pending:'.length),
  };

  /// Saved on the phone first, so it survives a lost connection or app restart.
  Future<void> saveCompleted(
    String courseId,
    String lessonId,
    int positionSeconds,
  ) => _store.write('pending:$lessonId', {
    'courseId': courseId,
    'body': {
      'positionSeconds': positionSeconds,
      'completed': true,
      'clientUpdatedAt': DateTime.now().toUtc().toIso8601String(),
    },
  });

  /// Sends waiting progress. Only one run at a time.
  Future<void> sync() async {
    if (_sending) {
      _again = true;
      return;
    }
    _sending = true;
    try {
      do {
        _again = false;
        for (final lessonId in await pendingLessons()) {
          final item = await _store.read('pending:$lessonId');
          if (item == null) continue;
          try {
            final response = await _dio.put(
              '/lessons/$lessonId/progress',
              data: item['body'],
            );
            await _remember(item['courseId'], response.data['data']);
            await _store.delete('pending:$lessonId');
          } on DioException catch (e) {
            final status = e.response?.statusCode;
            // These can never succeed, so do not retry them forever
            if (status == 403 || status == 404 || status == 422) {
              await _store.delete('pending:$lessonId');
            } else {
              return; // offline or server trouble: try again later
            }
          }
        }
      } while (_again);
    } finally {
      _sending = false;
    }
  }

  /// Keeps the saved progress correct even if the network drops right after.
  Future<void> _remember(String courseId, dynamic saved) async {
    final key = '/courses/$courseId/progress';
    final cached = await _store.read(key);
    if (cached == null) return;
    (cached['lessons'] as List)
      ..removeWhere((p) => p['lessonId'] == saved['lessonId'])
      ..add(saved);
    await _store.write(key, cached);
  }

  Future<Response<dynamic>> _getWithRetry(String path) async {
    for (var attempt = 0; ; attempt++) {
      try {
        return await _dio.get(path);
      } on DioException catch (e) {
        final status = e.response?.statusCode;
        final temporary = status == null || status == 429 || status >= 500;
        if (!temporary || attempt == 2) rethrow;
        final wait = int.tryParse(
          e.response?.headers.value('retry-after') ?? '',
        );
        await Future<void>.delayed(
          Duration(
            seconds: wait ?? 1 << attempt,
            milliseconds: Random().nextInt(500),
          ),
        );
      }
    }
  }
}

final courseRepositoryProvider = Provider(
  (ref) =>
      CourseRepository(ref.read(dioProvider), ref.read(localStoreProvider)),
);
