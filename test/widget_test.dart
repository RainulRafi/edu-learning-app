import 'package:edu_app/core/storage/token_store.dart';
import 'package:edu_app/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class EmptyTokenStore extends TokenStore {
  @override
  Future<String?> get access async => null;

  @override
  Future<String?> get refresh async => null;
}

void main() {
  testWidgets('shows login without a session', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [tokenStoreProvider.overrideWithValue(EmptyTokenStore())],
        child: const EduApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Sign in'), findsWidgets);
  });
}
