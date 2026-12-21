import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:investor_mobile_app_ui/demo/market_data.dart';
import 'package:investor_mobile_app_ui/util/assetdata.dart';
import 'package:investor_mobile_app_ui/util/bidsandasks.dart';
import 'package:investor_mobile_app_ui/util/stockcard.dart';
import 'package:investor_mobile_app_ui/util/stockdata.dart';
import 'package:investor_mobile_app_ui/views/wallet/assetview.dart';
import 'package:investor_mobile_app_ui/views/wallet/block_transfer_parent_view.dart';

class _AsksOnly extends DemoMarketData {
  @override
  List<BidsAndAsks> bids() => [];
}

class _BidsOnly extends DemoMarketData {
  @override
  List<BidsAndAsks> asks() => [];
}

class _PriceSamples extends DemoMarketData {
  const _PriceSamples(this.samples);

  final List<StockData> samples;

  @override
  List<StockData> prices() => samples;
}

void main() {
  testWidgets('Portfolio asset has Back and does not save on return', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: BlockTransferParentView()));
    final holding = find.widgetWithText(StockCard, 'DEMO');
    await tester.ensureVisible(holding);
    await tester.tap(holding);
    await tester.pumpAndSettle();
    expect(find.text('Asset details'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(AssetView), findsNothing);
    expect(holding, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('absent or invalid sample prices are not displayed as zero', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AssetView(
          AssetData('DEMO', '0', ''),
          market: _PriceSamples([
            StockData(DateTime.utc(2026, 1, 1), double.nan),
            StockData(DateTime.utc(2026, 1, 2), -1),
          ]),
        ),
      ),
    );
    expect(find.text('No demo price available.'), findsOneWidget);
    expect(find.text('No demo price history'), findsOneWidget);
    expect(find.text(r'$0.0'), findsNothing);
    expect(find.textContaining('%'), findsNothing);
  });

  testWidgets('one sample has a price but no invented return', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AssetView(
          AssetData('DEMO', '0', ''),
          market: _PriceSamples([StockData(DateTime.utc(2026, 1, 1), 13)]),
        ),
      ),
    );
    expect(find.text(r'$13.0'), findsOneWidget);
    expect(find.textContaining('%'), findsNothing);
  });

  testWidgets('out-of-order samples use the latest price and signed change', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AssetView(
          AssetData('DEMO', '0', ''),
          market: _PriceSamples([
            StockData(DateTime.utc(2026, 1, 2), 9),
            StockData(DateTime.utc(2026, 1, 1), 12),
          ]),
        ),
      ),
    );
    expect(find.text(r'$9.0'), findsOneWidget);
    expect(find.text(r'- $3.00000000 (-25.000%)'), findsOneWidget);
  });

  for (final market in [_AsksOnly(), _BidsOnly()]) {
    testWidgets(
      'renders the available side of a short book: ${market.runtimeType}',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: AssetView(AssetData('DEMO', '10.00', ''), market: market),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('—'), findsOneWidget);
        expect(find.textContaining('5.000'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'asset draft validates separate values and reaches notifications only on save',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: BlockTransferParentView()),
      );
      final asset = find.widgetWithText(StockCard, 'DEMO');
      await tester.ensureVisible(asset);
      await tester.tap(asset);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Trade'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save demo draft'));
      await tester.pumpAndSettle();
      expect(
        find.text('Enter a positive number with up to 7 decimals.'),
        findsNWidgets(2),
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.byType(AssetView), findsOneWidget);

      await tester.tap(find.text('Trade'));
      await tester.pumpAndSettle();
      final inputs = find.byType(TextFormField);
      await tester.enterText(inputs.at(0), '3');
      await tester.enterText(inputs.at(1), '1.25');
      expect(find.text('3'), findsOneWidget);
      await tester.tap(find.text('Save demo draft'));
      await tester.pumpAndSettle();
      expect(find.text('Buy 3 DEMO · Limit \$1.25'), findsOneWidget);
      expect(find.byType(AssetView), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
