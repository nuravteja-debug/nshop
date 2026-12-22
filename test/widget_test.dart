import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nshoping/main.dart';

void main() {
  testWidgets('NShop create account, storefront, bag, and settings test',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 884);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const NShopApp());
    await tester.pump(const Duration(milliseconds: 600));

    // Onboarding screen
    expect(find.text('Limited releases, never noisy.'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    // Verify only Continue with Google is shown (no Apple or Face ID)
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Apple'), findsNothing);
    expect(find.text('Sign in with Face ID'), findsNothing);

    // Switch to Create account mode and register a new user
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    expect(fields, findsNWidgets(3));
    await tester.enterText(fields.at(0), 'Alex Rivera');
    await tester.enterText(fields.at(1), 'alex@nshop.studio');
    await tester.enterText(fields.at(2), 'secret123');

    await tester.tap(find.text('Create NShop account'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    // Home storefront
    expect(find.text('Forest & Studio Essentials'), findsOneWidget);
    expect(find.text('Runner 01'), findsOneWidget);

    // Switch to Saved tab
    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.text('Wishlist'), findsOneWidget);
    expect(find.text('3 SAVED'), findsOneWidget);

    // Switch to Settings tab and verify newly created account profile
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Alex Rivera'), findsOneWidget);
    expect(find.text('alex@nshop.studio'), findsOneWidget);
    expect(find.text('TIER 1'), findsOneWidget);
  });
}
