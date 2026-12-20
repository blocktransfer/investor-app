import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:investor_mobile_app_ui/main.dart';
import 'package:investor_mobile_app_ui/demo/market_data.dart';
import 'package:investor_mobile_app_ui/util/assetdata.dart';
import 'package:investor_mobile_app_ui/util/stockcard.dart';
import 'package:investor_mobile_app_ui/views/wallet/portfolio.dart';
import 'package:investor_mobile_app_ui/views/wallet/assetview.dart';

class _LongHoldingMarket extends DemoMarketData {
  @override
  List<AssetData> holdings() => [
    AssetData('Illustrative long asset name', '123456789012345.00', ''),
  ];
}

void main() {
  testWidgets('long holding and exact balance fit at 320px with large text', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 800);
    tester.platformDispatcher.textScaleFactorTestValue = 1.75;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      MaterialApp(home: PortfolioView(market: _LongHoldingMarket())),
    );
    await tester.pumpAndSettle();

    final holding = find.widgetWithText(
      StockCard,
      'Illustrative long asset name',
    );
    await tester.ensureVisible(holding);
    expect(holding.hitTestable(), findsOneWidget);
    expect(find.text('123456789012345.00'), findsOneWidget);
    expect(find.text('Balance: 123456789012345.00'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final width in [320.0, 420.0]) {
    for (final scale in [1.0, 1.5]) {
      testWidgets(
        'demo portfolio fits at ${width.toInt()}px and ${scale}x text',
        (tester) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = Size(width, 800);
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.view.resetDevicePixelRatio);
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await tester.pumpWidget(const MyApp());
          final entry = find.text('Open demo portfolio');
          await tester.ensureVisible(entry);
          await tester.pumpAndSettle();
          await tester.tap(entry);
          await tester.pumpAndSettle();
          expect(find.byType(PortfolioView), findsOneWidget);
          final holding = find.widgetWithText(StockCard, 'DEMO');
          await tester.ensureVisible(holding);
          await tester.pumpAndSettle();
          expect(holding.hitTestable(), findsOneWidget);
          expect(tester.takeException(), isNull);
          await tester.tap(holding);
          await tester.pumpAndSettle();
          expect(find.byType(AssetView), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
