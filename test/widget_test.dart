import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';

import 'package:getx_practice/main.dart';

void main() {
  testWidgets('App shows the login screen when logged out', (WidgetTester tester) async {
    await GetStorage.init();

    await tester.pumpWidget(const MyApp(isLoggedIn: false));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.widgetWithText(ElevatedButton, 'Log In'), findsOneWidget);
  });
}
