import 'package:dio/dio.dart';
import 'package:edu_app/core/storage/local_store.dart';
import 'package:edu_app/features/courses/data/course_repository.dart';
import 'package:flutter_test/flutter_test.dart';

class MemoryStore extends LocalStore {
  final data = <String, dynamic>{};

  @override
  Future<dynamic> read(String key) async => data[key];

  @override
  Future<void> write(String key, Object value) async => data[key] = value;

  @override
  Future<void> delete(String key) async => data.remove(key);

  @override
  Future<Set<String>> keys() async => data.keys.toSet();
}

void main() {
  test('progress waits while offline and is sent later', () async {
    var online = false;
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) => online
              ? handler.resolve(
                  Response(
                    requestOptions: request,
                    data: {
                      'data': {'lessonId': 'l1'},
                    },
                  ),
                )
              : handler.reject(
                  DioException.connectionError(
                    requestOptions: request,
                    reason: 'offline',
                  ),
                ),
        ),
      );
    final repository = CourseRepository(dio, MemoryStore());

    await repository.saveCompleted('c1', 'l1', 0);
    await repository.sync();
    expect(await repository.pendingLessons(), {'l1'});

    online = true;
    await repository.sync();
    expect(await repository.pendingLessons(), isEmpty);
  });
}
