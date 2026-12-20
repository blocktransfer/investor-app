import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:investor_mobile_app_ui/demo/market_data.dart';
import 'package:investor_mobile_app_ui/util/assetdata.dart';
import 'package:investor_mobile_app_ui/util/bidsandasks.dart';
import 'package:investor_mobile_app_ui/util/stockcard.dart';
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

void main() {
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
