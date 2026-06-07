import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:novel_translator_mobile/app.dart';

void main() {
  testWidgets('App boots into the home screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: App()),
    );
    await tester.pumpAndSettle();

    // go_router lands on the home route, which renders the Novels app bar.
    expect(find.text('Novels'), findsOneWidget);
  });
}
