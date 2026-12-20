import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:investor_mobile_app_ui/views/wallet/block_transfer_parent_view.dart';

void main() {
  testWidgets(
    'Discover shows stacked sections and drafts only the selected asset',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 800);
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        const MaterialApp(home: BlockTransferParentView()),
      );
      await tester.tap(find.byIcon(Icons.insert_chart_outlined_rounded));
      await tester.pumpAndSettle();
      expect(find.text('DEMO'), findsOneWidget);
      expect(find.text('No demo assets in this category.'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Public Stocks')).dy,
        lessThan(tester.getTopLeft(find.text('Private Stocks')).dy),
      );
      expect(
        tester.getTopLeft(find.text('Private Stocks')).dy,
        lessThan(tester.getTopLeft(find.text('Bonds')).dy),
      );
      await tester.ensureVisible(find.text('DEMO-PRIVATE'));
      await tester.tap(find.text('DEMO-PRIVATE'));
      await tester.pumpAndSettle();
      expect(find.text('Synthetic asset'), findsOneWidget);
      expect(find.text('\$24.0'), findsOneWidget);
      expect(find.text('No order-book data available.'), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('DEMO-PRIVATE'), findsOneWidget);
      expect(find.text('DEMO'), findsOneWidget);
      await tester.ensureVisible(find.text('DEMO-PRIVATE'));
      await tester.tap(find.text('DEMO-PRIVATE'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Trade'));
      await tester.pumpAndSettle();
      expect(find.text('DEMO-PRIVATE demo trade draft'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Synthetic asset'), findsOneWidget);
      await tester.tap(find.text('Trade'));
      await tester.pumpAndSettle();
      final inputs = find.byType(TextFormField);
      await tester.enterText(inputs.at(0), '2');
      await tester.enterText(inputs.at(1), '24');
      await tester.tap(find.text('Save demo draft'));
      await tester.pumpAndSettle();
      expect(find.text('Buy 2 DEMO-PRIVATE · Limit \$24'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
