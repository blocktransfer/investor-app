import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:investor_mobile_app_ui/main.dart';
import 'package:investor_mobile_app_ui/util/stockcard.dart';
import 'package:investor_mobile_app_ui/views/onboarding/new_user/why_bt_1.dart';
import 'package:investor_mobile_app_ui/views/onboarding/welcome.dart';
import 'package:investor_mobile_app_ui/views/wallet/assetview.dart';
import 'package:investor_mobile_app_ui/views/wallet/discover.dart';
import 'package:investor_mobile_app_ui/views/wallet/portfolio.dart';

void main() {
  Future<void> start(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(420, 900);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(const MyApp());
  }

  testWidgets(
    'existing-user preview opens portfolio, tabs and a fixture asset',
    (tester) async {
      await start(tester);
      expect(find.byType(TextField), findsNWidgets(2));
      expect(
        tester
            .widgetList<TextField>(find.byType(TextField))
            .every((field) => field.enabled == false),
        isTrue,
      );
      await tester.tap(find.text('Open demo portfolio'));
      await tester.pumpAndSettle();
      expect(find.byType(PortfolioView), findsOneWidget);

      await tester.tap(find.byIcon(Icons.insert_chart_outlined_rounded));
      await tester.pumpAndSettle();
      expect(find.byType(DiscoverView), findsOneWidget);
      await tester.tap(find.byIcon(Icons.pie_chart).first);
      await tester.pumpAndSettle();

      final fixture = find.widgetWithText(StockCard, 'DEMO');
      await tester.ensureVisible(fixture);
      await tester.tap(fixture);
      await tester.pumpAndSettle();
      expect(find.byType(AssetView), findsOneWidget);
      expect(find.text('DEMO'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('new-user preview continues from welcome to first intro', (
    tester,
  ) async {
    await start(tester);
    final newUser = find.text('New User? Create Account');
    await tester.ensureVisible(newUser);
    await tester.tap(newUser);
    await tester.pumpAndSettle();
    expect(find.byType(Welcome), findsOneWidget);
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(find.byType(WhyBTOne), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
