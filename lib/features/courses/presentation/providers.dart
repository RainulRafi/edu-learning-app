import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/course_repository.dart';

Duration? _noRetry(int count, Object error) => null;

final onlineProvider = StreamProvider<bool>((ref) async* {
  bool isOnline(List<ConnectivityResult> r) =>
      !r.contains(ConnectivityResult.none);
  final connectivity = Connectivity();
  yield isOnline(await connectivity.checkConnectivity());
  yield* connectivity.onConnectivityChanged.map(isOnline);
});

final coursesProvider = StreamProvider.autoDispose(
  (ref) => ref.read(courseRepositoryProvider).myCourses(),
  retry: _noRetry,
);

final lessonsProvider = StreamProvider.autoDispose.family(
  (ref, String courseId) =>
      ref.read(courseRepositoryProvider).lessons(courseId),
  retry: _noRetry,
);

final progressProvider = StreamProvider.autoDispose.family(
  (ref, String courseId) =>
      ref.read(courseRepositoryProvider).progress(courseId),
  retry: _noRetry,
);

final pendingProvider = FutureProvider.autoDispose(
  (ref) => ref.read(courseRepositoryProvider).pendingLessons(),
);

Future<void> syncNow(WidgetRef ref) async {
  final container = ProviderScope.containerOf(ref.context, listen: false);
  await container.read(courseRepositoryProvider).sync();
  container.invalidate(pendingProvider);
  container.invalidate(progressProvider);
  container.invalidate(coursesProvider);
}
