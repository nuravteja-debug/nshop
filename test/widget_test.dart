import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nshoping/main.dart';

void main() {
  testWidgets('NShop Horology real empty state, signup, profile, and storefront test',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 884);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const NShopApp());
    await tester.pump(const Duration(milliseconds: 600));

    // Full-page centered watch landing page -> scroll to next timepiece
    expect(find.text('Chrono 38'), findsOneWidget);
    expect(find.text('Scroll for next timepiece'), findsOneWidget);
    await tester.drag(find.byType(PageView), const Offset(0, -500));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('Meridian 40'), findsOneWidget);

    await tester.tap(find.text('Sign in'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 500));

    // Login screen (Google only + Email, no demo credentials)
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('maya@nshop.studio'), findsNothing);

    // Create account
    await tester.tap(find.text('Create account'));
    await tester.pump(const Duration(milliseconds: 400));

    final authFields = find.byType(TextField);
    expect(authFields, findsNWidgets(3));
    await tester.enterText(authFields.at(0), 'Alex Rivera');
    await tester.enterText(authFields.at(1), 'alex@nshop.studio');
    await tester.enterText(authFields.at(2), 'secret123');

    await tester.tap(find.text('Create NShop account'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 500));

    // Post-login Profile Details screen (name, phone, address, city)
    expect(find.text('Complete your details'), findsOneWidget);
    final profileFields = find.byType(TextField);
    await tester.enterText(profileFields.at(1), '+1 415 555 0188');
    await tester.enterText(profileFields.at(2), '100 Market St');
    await tester.enterText(profileFields.at(3), 'San Francisco, CA');
    await tester.tap(find.text('Save & enter storefront'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 600));

    // Storefront with 10 watches + NSHOP HOROLOGY brand header
    expect(find.text('NSHOP HOROLOGY'), findsOneWidget);
    expect(find.text('10 ITEMS'), findsOneWidget);
    expect(find.text('Chrono 38'), findsOneWidget);

    // Saved tab starts empty (no fake demo wishlist)
    await tester.tap(find.text('Saved'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('No saved items'), findsOneWidget);

    // Settings tab shows real user name, email, phone, and no fake orders
    await tester.tap(find.text('Settings'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Alex Rivera'), findsOneWidget);
    expect(find.text('alex@nshop.studio'), findsOneWidget);
    expect(find.textContaining('+1 415 555 0188'), findsOneWidget);
    expect(find.text('No orders yet'), findsOneWidget);
  });
}
