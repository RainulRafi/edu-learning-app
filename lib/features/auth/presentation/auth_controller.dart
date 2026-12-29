import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/storage/local_store.dart';
import '../../courses/data/course_repository.dart';
import '../data/auth_repository.dart';

class AuthController extends AsyncNotifier<bool> {
  @override
  Future<bool> build() {
    final sub = ref
        .read(sessionExpiredProvider)
        .stream
        .listen((_) => state = const AsyncData(false));
    ref.onDispose(sub.cancel);
    return ref.read(authRepositoryProvider).hasSession();
  }

  Future<void> login(String email, String password) async {
    await ref.read(authRepositoryProvider).login(email, password);
    await ref.read(localStoreProvider).claim(email.toLowerCase());
    state = const AsyncData(true);
  }

  Future<void> logout() async {
    final courses = ref.read(courseRepositoryProvider);
    await courses.sync();
    // Unsent progress is kept for this student's next login
    final unsent = await courses.pendingLessons();
    await ref.read(authRepositoryProvider).logout();
    if (unsent.isEmpty) await ref.read(localStoreProvider).clear();
    state = const AsyncData(false);
  }
}

final authProvider = AsyncNotifierProvider<AuthController, bool>(
  AuthController.new,
);
