import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nshoping/main.dart';

void main() {
  testWidgets('NShop Horology opens on landing showcase with Skip, INR formatting, and auth',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 884);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const NShopApp());
    await tester.pump(const Duration(milliseconds: 800));

    // Opens first on the full-page scroll-animated landing showcase with Skip and INR price
    expect(find.text('Scroll for next timepiece'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Chrono 38'), findsOneWidget);
    expect(find.textContaining('₹32,000'), findsOneWidget);

    // Scroll vertically to reveal next watch with animated text
    await tester.drag(find.byType(PageView), const Offset(0, -500));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('Meridian 40'), findsOneWidget);
    expect(find.textContaining('₹48,000'), findsOneWidget);

    // Tap Skip to enter Home Product Storefront directly
    await tester.tap(find.text('Skip'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('NSHOP HOROLOGY'), findsOneWidget);
    expect(find.text('10 ITEMS'), findsOneWidget);
    expect(find.text('₹32,000'), findsOneWidget);

    // Return to 3D Showcase from storefront, then tap Sign in
    await tester.tap(find.text('3D Showcase'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Scroll for next timepiece'), findsOneWidget);

    // Tap Sign in from showcase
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

    // Verify your email sheet (Resend verification step)
    expect(find.text('Verify your email'), findsOneWidget);
    final previewFinder = find.textContaining('Offline preview code: ');
    expect(previewFinder, findsOneWidget);
    final previewText = tester.widget<Text>(previewFinder).data!;
    final code = previewText.replaceAll('Offline preview code: ', '').trim();
    await tester.enterText(find.byType(TextField).last, code);
    await tester.tap(find.text('Verify & create account'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    // Post-login Profile Details screen (name, phone, address, city)
    expect(find.text('Complete your details'), findsOneWidget);
    final profileFields = find.byType(TextField);
    await tester.enterText(profileFields.at(1), '9876543210');
    await tester.enterText(profileFields.at(2), '100 Market St');
    await tester.enterText(profileFields.at(3), 'San Francisco, CA');
    await tester.tap(find.text('Save & enter storefront'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 600));

    // Settings tab shows real user name, email, phone, and no fake orders
    await tester.tap(find.text('Settings'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Alex Rivera'), findsOneWidget);
    expect(find.text('alex@nshop.studio'), findsOneWidget);
    expect(find.textContaining('9876543210'), findsOneWidget);
    expect(find.text('No orders yet'), findsOneWidget);

    // Go back to Home and tap Heart to like & unlike without TweenSequence assertion
    await tester.tap(find.text('Home'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    final firstHeart = find.byIcon(Icons.favorite_border_rounded).first;
    await tester.ensureVisible(firstHeart);
    await tester.pump();
    await tester.tap(firstHeart);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byIcon(Icons.favorite_rounded), findsWidgets);
    await tester.tap(find.byIcon(Icons.favorite_rounded).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  });
}
