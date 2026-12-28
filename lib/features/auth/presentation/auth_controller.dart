import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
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
    state = const AsyncData(true);
  }

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    state = const AsyncData(false);
  }
}

final authProvider = AsyncNotifierProvider<AuthController, bool>(
  AuthController.new,
);
