import 'package:edu_app/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('app starts', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: EduApp()));
    await tester.pumpAndSettle();
    expect(find.text('Edu Learning'), findsOneWidget);
  });
}
