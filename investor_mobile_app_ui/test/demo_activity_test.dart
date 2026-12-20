import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:investor_mobile_app_ui/main.dart';

void main() {
  testWidgets('confirmed demo draft appears in Notifications', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(420, 900);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(const MyApp());

    Future<void> tap(Finder target) async {
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tap(find.text('Open demo portfolio'));
    await tap(find.byIcon(Icons.messenger_outline_rounded));
    expect(find.text('No demo drafts yet.'), findsOneWidget);
    await tap(find.text('Go to Trade'));
    await tap(find.text('Create demo draft'));
    await tap(find.text('Save demo draft'));
    expect(
      find.text('Enter a positive number with up to 7 decimals.'),
      findsNWidgets(2),
    );
    await tap(find.text('Cancel'));
    await tap(find.byIcon(Icons.messenger_outline_rounded));
    expect(find.text('No demo drafts yet.'), findsOneWidget);
    await tap(find.text('Go to Trade'));
    await tap(find.text('Create demo draft'));
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '1.0000001');
    await tester.enterText(fields.at(1), '0.25');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tap(find.text('Save demo draft'));
    expect(find.text('Buy 1.0000001 AQUA · Limit \$0.25'), findsOneWidget);
    expect(find.text('Demo draft saved'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
