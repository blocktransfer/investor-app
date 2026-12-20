import 'package:flutter/material.dart';
import 'package:investor_mobile_app_ui/util/appcolors.dart';
import 'package:investor_mobile_app_ui/views/wallet/assetview.dart';

import '../demo/market_data.dart';
import 'assetdata.dart';

class StockCard extends StatelessWidget {
  final AssetData asset;
  final MarketDataSnapshot market;
  final ValueChanged<String>? onSaveDraft;

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    return GestureDetector(
      onTap: () async {
        final draft = await Navigator.of(context).push<String>(
          MaterialPageRoute<String>(
            builder: (context) => AssetView(asset, market: market),
          ),
        );
        if (context.mounted && draft != null) onSaveDraft?.call(draft);
      },
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: AppColors.purpleTheme, width: 1),
          ),
        ),
        width: width - 30,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: <Widget>[
            ElevatedButton(
              onPressed: () {},
              child: Icon(Icons.pie_chart, color: Colors.white),
              style: ElevatedButton.styleFrom(
                shape: CircleBorder(),
                padding: EdgeInsets.all(10),
                backgroundColor: Colors.blue, // <-- Button color
              ),
            ),
            Flexible(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Column(
                  children: <Widget>[
                    Text(
                      asset.getName(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.black, fontSize: 15),
                    ),
                    Text(
                      "Balance: ${asset.getBalances()}",
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.black, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              constraints: const BoxConstraints(minHeight: 35),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              width: 100,
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.circular(20),
              ),
              alignment: Alignment.center,
              child: Text(
                "${asset.getBalances()}",
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }

  const StockCard({
    super.key,
    required this.asset,
    this.market = const DemoMarketData(),
    this.onSaveDraft,
  });
}
