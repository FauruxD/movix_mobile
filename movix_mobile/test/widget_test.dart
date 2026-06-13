import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movix_mobile/main.dart';

void main() {
  testWidgets('Movix app renders home shell', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MovixApp()));
    await tester.pump();

    expect(find.text('MOVIX'), findsOneWidget);
  });
}
