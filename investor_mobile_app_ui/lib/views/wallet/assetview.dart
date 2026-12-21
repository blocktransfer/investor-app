import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:investor_mobile_app_ui/util/assetdata.dart';
import 'package:investor_mobile_app_ui/util/bidsandasks.dart';

import '../../util/price_sparkline.dart';

import '../../demo/market_data.dart';
import '../../util/appcolors.dart';
import 'trade-draft-dialog.dart';

import 'dart:math' as math;

import '../../util/stockdata.dart';

class AssetView extends StatefulWidget {
  final AssetData assetData;
  const AssetView(
    this.assetData, {
    super.key,
    this.market = const DemoMarketData(),
    this.showDiscoveryContext = false,
  });
  final MarketDataSnapshot market;
  final bool showDiscoveryContext;

  @override
  AssetViewState createState() => AssetViewState();
}

class AssetViewState extends State<AssetView> {
  List<StockData> stockdataFinal = List.empty(growable: true);
  List<BidsAndAsks> bids = List.empty(growable: true);
  List<BidsAndAsks> asks = List.empty(growable: true);
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    createStockDataAndOrderBook();
  }

  void createStockDataAndOrderBook() {
    stockdataFinal =
        widget.market
            .prices()
            .where((point) => point.sales.isFinite && point.sales >= 0)
            .toList()
          ..sort((a, b) => a.minute.compareTo(b.minute));
    asks = widget.market.asks();
    bids = widget.market.bids();
  }

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    final last = stockdataFinal.isEmpty ? null : stockdataFinal.last.sales;
    final first = stockdataFinal.length < 2 ? null : stockdataFinal.first.sales;
    final delta = first != null && last != null ? last - first : null;
    final percent = first != null && first > 0 && delta != null
        ? delta / first * 100
        : null;
    final change = delta != null && percent != null && percent.isFinite
        ? '${delta < 0 ? '-' : '+'} \$${delta.abs().toStringAsFixed(8)} '
              '(${percent.toStringAsFixed(3)}%)'
        : null;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.showDiscoveryContext ? 'Synthetic asset' : 'Asset details',
        ),
      ),
      backgroundColor: AppColors.grayPortfolio,
      body: Stack(
        children: [
          Align(
            alignment: Alignment.topCenter,
            child: Container(
              /*decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(50.0)),*/
              child: Image.asset('asset/images/bc_small2.png', width: width),
            ),
          ),
          SingleChildScrollView(
            child: Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(
                    left: 15.0,
                    right: 15.0,
                    top: 50,
                  ),
                  child: Center(),
                ),
                Card(
                  child: SizedBox(
                    width: width - 30,
                    child: Column(
                      children: <Widget>[
                        Align(
                          alignment: Alignment.topLeft,
                          child: Text(
                            widget.assetData.assetName,
                            style: TextStyle(color: Colors.black, fontSize: 20),
                          ),
                        ),
                        Align(
                          alignment: Alignment.topLeft,
                          child: Text(
                            last == null
                                ? 'No demo price available.'
                                : '\$$last',
                            style: TextStyle(
                              color: AppColors.purpleTheme,
                              fontSize: last == null ? 16 : 25,
                            ),
                          ),
                        ),
                        if (change != null)
                          Align(
                            alignment: Alignment.topLeft,
                            child: Text(
                              change,
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 20,
                              ),
                            ),
                          ),
                        _isLoading
                            ? Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.purpleTheme,
                                ),
                              )
                            : PriceSparkline(points: stockdataFinal),
                      ],
                    ),
                  ),
                ),
                Card(
                  child: SizedBox(
                    width: width - 30,
                    child: Column(
                      children: <Widget>[
                        Align(
                          alignment: Alignment.topLeft,
                          child: Text(
                            'Order Book',
                            style: TextStyle(color: Colors.black, fontSize: 25),
                          ),
                        ),
                        _isLoading
                            ? Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.purpleTheme,
                                ),
                              )
                            : bids.isEmpty && asks.isEmpty
                            ? const Text('No order-book data available.')
                            : ListView.builder(
                                physics: NeverScrollableScrollPhysics(),
                                padding: EdgeInsets.only(top: 10),
                                shrinkWrap: true,
                                itemCount: math.max(asks.length, bids.length),
                                itemBuilder: (context, index) {
                                  return Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: <Widget>[
                                      Padding(
                                        padding: EdgeInsets.only(
                                          bottom: 10,
                                          right: 10,
                                        ),
                                        child: Container(
                                          height: 35,
                                          width: (width - 60) / 2,
                                          decoration: BoxDecoration(
                                            color: Colors.green,
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                          ),
                                          child: Align(
                                            alignment: Alignment.center,
                                            child: Text(
                                              index < bids.length
                                                  ? '${bids[index].price.toStringAsFixed(3)} x ${bids[index].amount.toStringAsFixed(3)}'
                                                  : '—',
                                              style: TextStyle(
                                                color: Colors.black,
                                                fontSize: 15,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      Padding(
                                        padding: EdgeInsets.only(
                                          bottom: 10,
                                          left: 10,
                                        ),
                                        child: Container(
                                          height: 35,
                                          width: (width - 60) / 2,
                                          decoration: BoxDecoration(
                                            color: Colors.orange,
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                          ),
                                          child: Align(
                                            alignment: Alignment.center,
                                            child: Text(
                                              index < asks.length
                                                  ? '${asks[index].amount.toStringAsFixed(3)} x ${asks[index].price.toStringAsFixed(3)}'
                                                  : '—',
                                              style: TextStyle(
                                                color: Colors.black,
                                                fontSize: 15,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(left: 15, right: 15, bottom: 15.0),
              child: Container(
                height: 50,
                width: width - 60,
                decoration: BoxDecoration(
                  color: AppColors.purpleTheme,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: TextButton(
                  onPressed: () {
                    _reviewTrade();
                  },
                  child: Text(
                    'Trade',
                    style: TextStyle(color: Colors.white, fontSize: 25),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _reviewTrade() async {
    final draft = await showTradeDraftDialog(
      context,
      widget.assetData.assetName.toUpperCase(),
    );
    if (mounted && draft != null) Navigator.pop(context, draft);
  }
}
