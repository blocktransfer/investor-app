import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:investor_mobile_app_ui/util/assetdata.dart';
import 'package:investor_mobile_app_ui/util/stockcard.dart';

import '../../util/price_sparkline.dart';
import '../../util/appcolors.dart';

import 'package:investor_mobile_app_ui/demo/market_data.dart';

import '../../util/stockdata.dart';

class PortfolioView extends StatefulWidget {
  const PortfolioView({
    super.key,
    this.market = const DemoMarketData(),
    this.onSaveDraft,
  });

  final MarketDataSnapshot market;
  final ValueChanged<String>? onSaveDraft;

  @override
  State<PortfolioView> createState() => _PortfolioViewState();
}

class _PortfolioViewState extends State<PortfolioView> {
  List<StockData> stockdataFinal = List.empty(growable: true);
  List<AssetData> holdingDataFinal = List.empty(growable: true);
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    createStockDataAndHoldingsPort();
  }

  void createStockDataAndHoldingsPort() {
    stockdataFinal = widget.market.prices();
    holdingDataFinal = widget.market.holdings();
    _isLoading = false;
  }

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    return Scaffold(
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
                            'Welcome back,',
                            style: TextStyle(color: Colors.black, fontSize: 15),
                          ),
                        ),
                        Align(
                          alignment: Alignment.topLeft,
                          child: Text(
                            'Mr. Test',
                            style: TextStyle(color: Colors.black, fontSize: 25),
                          ),
                        ),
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
                            'Balance',
                            style: TextStyle(color: Colors.black, fontSize: 15),
                          ),
                        ),
                        Align(
                          alignment: Alignment.topLeft,
                          child: Text(
                            '\$1,281,450.34',
                            style: TextStyle(
                              color: AppColors.purpleTheme,
                              fontSize: 25,
                            ),
                          ),
                        ),
                        Align(
                          alignment: Alignment.topLeft,
                          child: Text(
                            '+ \$12,455 (0.97%)',
                            style: TextStyle(color: Colors.black, fontSize: 15),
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
                            'Portfolio',
                            style: TextStyle(color: Colors.black, fontSize: 25),
                          ),
                        ),
                        _isLoading
                            ? Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.purpleTheme,
                                ),
                              )
                            : ListView.builder(
                                padding: EdgeInsets.only(top: 0),
                                physics: NeverScrollableScrollPhysics(),
                                shrinkWrap: true,
                                itemCount: holdingDataFinal.length,
                                itemBuilder: (context, index) {
                                  return StockCard(
                                    asset: holdingDataFinal[index],
                                    market: widget.market,
                                    onSaveDraft: widget.onSaveDraft,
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
        ],
      ),
    );
  }
}
