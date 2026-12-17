import 'package:flutter/material.dart';
import 'package:investor_mobile_app_ui/views/onboarding/welcome.dart';
import 'package:investor_mobile_app_ui/views/wallet/block_transfer_parent_view.dart';

import 'demo/market_data.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.market = const DemoMarketData()});

  final MarketDataSnapshot market;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BlockTransfer',
      home: Welcome(
        openDemo: (context) => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => BlockTransferParentView(market: market),
          ),
        ),
      ),
    );
  }
}
