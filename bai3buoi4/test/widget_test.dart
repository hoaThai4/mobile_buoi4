import 'package:flutter_test/flutter_test.dart';

import 'package:library_management_app/app.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(MyApp());

    // Verify that login screen is shown
    expect(find.text('Đăng nhập'), findsOneWidget);
  });
}
