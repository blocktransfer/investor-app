import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:investor_mobile_app_ui/main.dart';
import 'package:investor_mobile_app_ui/util/stockcard.dart';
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
      expect(find.byType(EditableText), findsNothing);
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

  Future<void> tapText(WidgetTester tester, String text) async {
    final target = find.text(text);
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  testWidgets('new wallet requires a selection and remembers it on back', (
    tester,
  ) async {
    await start(tester);
    await tapText(tester, 'Preview a new wallet');
    expect(find.text('Choose an account type'), findsOneWidget);
    for (final account in ['Individual', 'Trust', 'Minor', 'Joint']) {
      expect(find.text(account), findsOneWidget);
    }
    FilledButton continueButton() => tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Continue'),
    );
    expect(continueButton().onPressed, isNull);

    await tapText(tester, 'Individual');
    expect(continueButton().onPressed, isNotNull);
    await tapText(tester, 'Continue');
    expect(find.text('Individual account preview'), findsOneWidget);
    expect(find.byType(EditableText), findsNothing);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(continueButton().onPressed, isNotNull);
    await tapText(tester, 'Continue');
    expect(find.text('Individual account preview'), findsOneWidget);
    await tapText(tester, 'Open demo portfolio');
    expect(find.byType(PortfolioView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final account in ['Trust', 'Minor', 'Joint']) {
    testWidgets('$account shows an explicit non-setup preview', (tester) async {
      await start(tester);
      await tapText(tester, 'Preview a new wallet');
      await tapText(tester, account);
      await tapText(tester, 'Continue');
      expect(find.text('$account account preview'), findsOneWidget);
      expect(
        find.textContaining('account setup is not available'),
        findsOneWidget,
      );
      expect(find.byType(EditableText), findsNothing);
      await tapText(tester, 'Choose another account type');
      expect(find.text('Choose an account type'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Welcome to BlockTransfer'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'existing wallet cannot prompt for credentials or recovery words',
    (tester) async {
      await start(tester);
      await tapText(tester, 'I have an existing wallet');
      expect(find.text('Wallet import is not available'), findsOneWidget);
      expect(find.byType(EditableText), findsNothing);
      await tapText(tester, 'Back to welcome');
      expect(find.text('Welcome to BlockTransfer'), findsOneWidget);
      await tapText(tester, 'I have an existing wallet');
      await tapText(tester, 'Open demo portfolio');
      expect(find.byType(PortfolioView), findsOneWidget);
    },
  );

  testWidgets('account selection remains reachable on a compact phone', (
    tester,
  ) async {
    await start(tester);
    tester.view.physicalSize = const Size(320, 560);
    await tester.pumpAndSettle();
    await tapText(tester, 'Preview a new wallet');
    await tapText(tester, 'Joint');
    await tapText(tester, 'Continue');
    expect(find.text('Joint account preview'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
