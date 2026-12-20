import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:investor_mobile_app_ui/main.dart';
import 'package:investor_mobile_app_ui/views/wallet/notification.dart';
import 'package:investor_mobile_app_ui/views/wallet/portfolio.dart';
import 'package:investor_mobile_app_ui/views/wallet/profile.dart';

void main() {
  testWidgets('demo profile links to local account details and wallet tabs', (
    tester,
  ) async {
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
    await tap(find.byIcon(Icons.menu));
    await tap(find.text('Account details'));
    expect(find.text('Not assigned to demo accounts.'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    await tap(find.byTooltip('Back'));
    await tap(find.text('Account activity'));
    expect(find.byType(NotificationView), findsOneWidget);
    await tap(find.byIcon(Icons.menu));
    await tap(find.text('Portfolio overview'));
    expect(find.byType(PortfolioView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('demo profile details fit a compact phone', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 720);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      MaterialApp(
        home: ProfileView(onOpenPortfolio: () {}, onOpenActivity: () {}),
      ),
    );
    await tester.tap(find.text('Account details'));
    await tester.pumpAndSettle();
    expect(find.text('Not assigned to demo accounts.'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
