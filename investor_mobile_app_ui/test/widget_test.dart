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

  Future<void> selectAccount(WidgetTester tester, String account) async {
    await tapText(tester, 'Preview a new wallet');
    await tapText(tester, account);
  }

  FilledButton continueButton(WidgetTester tester) => tester
      .widget<FilledButton>(find.widgetWithText(FilledButton, 'Continue'));

  testWidgets('keeps the adult path answers on Back', (tester) async {
    await start(tester);
    await tapText(tester, 'Preview a new wallet');
    await tapText(tester, 'Individual');
    expect(find.text('Age verification'), findsOneWidget);
    expect(continueButton(tester).onPressed, isNull);
    await tapText(tester, '18 or older');
    await tapText(tester, 'Continue');
    expect(find.text('Citizenship'), findsOneWidget);
    expect(continueButton(tester).onPressed, isNull);
    await tapText(tester, 'Not a U.S. citizen');
    await tapText(tester, 'Continue');
    expect(find.text('Individual account preview'), findsOneWidget);
    expect(
      find.text('Example citizenship: Not a U.S. citizen'),
      findsOneWidget,
    );
    expect(find.text('Trust type'), findsNothing);
    expect(find.byType(EditableText), findsNothing);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(continueButton(tester).onPressed, isNotNull);
    await tapText(tester, 'Continue');
    expect(
      find.text('Example citizenship: Not a U.S. citizen'),
      findsOneWidget,
    );
    await tapText(tester, 'Open demo portfolio');
    expect(find.byType(PortfolioView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('account picker places the four Figma pattern slots', (
    tester,
  ) async {
    await start(tester);
    tester.view.physicalSize = const Size(375, 812);
    await tapText(tester, 'Preview a new wallet');
    final buttons = find.byType(ElevatedButton);
    expect(buttons, findsNWidgets(6));
    expect(
      List.generate(6, (i) => tester.getSize(buttons.at(i)).height),
      everyElement(greaterThanOrEqualTo(61)),
    );
    final pattern = find.byWidgetPredicate(
      (widget) =>
          widget is Image &&
          (widget.image as AssetImage).assetName.endsWith(
            '/account-picker-pattern.png',
          ),
    );
    expect(pattern, findsNWidgets(4));
    expect(List.generate(4, (i) => tester.getRect(pattern.at(i))), const [
      Rect.fromLTWH(-228, -58, 435, 279),
      Rect.fromLTWH(228, -138, 435, 279),
      Rect.fromLTWH(-358, 563, 435, 279),
      Rect.fromLTWH(253, 566, 435, 279),
    ]);
  });

  for (final account in ['Company', 'Other']) {
    testWidgets('$account previews verification on a small screen', (
      tester,
    ) async {
      await start(tester);
      tester.view.physicalSize = const Size(320, 530);
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tapText(tester, 'Preview a new wallet');
      final buttons = tester.widgetList<ElevatedButton>(
        find.byType(ElevatedButton),
      );
      final labels = buttons.map((button) {
        final row = button.child! as Row;
        final label = (row.children[1] as Expanded).child as Text;
        final flag = (row.children[2] as SizedBox).child;
        expect(
          flag is ExcludeSemantics,
          ['Joint', 'Minor', 'Trust'].contains(label.data),
        );
        return label.data;
      });
      expect(labels, [
        'Individual',
        'Joint',
        'Minor',
        'Trust',
        'Company',
        'Other',
      ]);
      final assets = tester
          .widgetList<Image>(find.byType(Image))
          .map((widget) => (widget.image as AssetImage).assetName);
      expect(
        assets.where((name) => name.endsWith('/account-picker-flag.png')),
        hasLength(3),
      );
      expect(
        assets.where((name) => name.endsWith('/account-picker-pattern.png')),
        hasLength(4),
      );
      await tapText(tester, account);
      expect(find.text('Company Verification'), findsOneWidget);
      expect(find.byType(EditableText), findsNothing);
      expect(find.text('Age verification'), findsNothing);
      await tapText(tester, 'Back to account types');
      expect(find.text('Select account type:'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  for (final age in ['Under 18', 'Prefer not to answer']) {
    testWidgets('$age cannot advance through the adult preview', (
      tester,
    ) async {
      await start(tester);
      await selectAccount(tester, 'Joint');
      await tapText(tester, age);
      await tapText(tester, 'Continue');
      expect(find.text('Age preview stops here'), findsOneWidget);
      expect(find.text('Citizenship'), findsNothing);
      expect(find.byType(EditableText), findsNothing);
      await tapText(tester, 'Change age example');
      expect(find.text('Age verification'), findsOneWidget);
      expect(continueButton(tester).onPressed, isNotNull);
    });
  }

  testWidgets('trust has its own required choice and retains it on Back', (
    tester,
  ) async {
    await start(tester);
    final semantics = tester.ensureSemantics();
    await selectAccount(tester, 'Trust');
    expect(find.bySemanticsLabel('Under 18'), findsOneWidget);
    await tapText(tester, '18 or older');
    await tapText(tester, 'Continue');
    await tapText(tester, 'Prefer not to answer');
    await tapText(tester, 'Continue');
    expect(find.text('Trust type'), findsOneWidget);
    expect(continueButton(tester).onPressed, isNull);
    expect(find.bySemanticsLabel('Revocable trust'), findsOneWidget);
    semantics.dispose();
    await tapText(tester, 'Revocable trust');
    await tapText(tester, 'Continue');
    expect(find.text('Trust account preview'), findsOneWidget);
    expect(find.text('Example trust: Revocable trust'), findsOneWidget);
    expect(find.byType(EditableText), findsNothing);
    await tapText(tester, 'Back one step');
    expect(continueButton(tester).onPressed, isNotNull);
    await tapText(tester, 'Continue');
    expect(find.text('Example trust: Revocable trust'), findsOneWidget);
  });

  testWidgets('Minor remains a preview without an age or ID request', (
    tester,
  ) async {
    await start(tester);
    await selectAccount(tester, 'Minor');
    expect(find.text('Minor account preview'), findsOneWidget);
    expect(find.text('Age verification'), findsNothing);
    expect(find.byType(EditableText), findsNothing);
    await tapText(tester, 'Back one step');
    expect(find.text('Select account type:'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Welcome to BlockTransfer'), findsOneWidget);
  });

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

  testWidgets('joint path fits a compact phone without asking for real data', (
    tester,
  ) async {
    await start(tester);
    tester.view.physicalSize = const Size(320, 560);
    await tester.pumpAndSettle();
    await selectAccount(tester, 'Joint');
    await tapText(tester, '18 or older');
    await tapText(tester, 'Continue');
    await tapText(tester, 'U.S. citizen');
    await tapText(tester, 'Continue');
    expect(find.text('Joint account preview'), findsOneWidget);
    expect(find.byType(EditableText), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
