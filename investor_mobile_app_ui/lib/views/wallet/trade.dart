import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../util/price_sparkline.dart';

import '../../util/appcolors.dart';
import 'trade-draft-dialog.dart';

class TradeView extends StatefulWidget {
  const TradeView({super.key, required this.onSave});

  final ValueChanged<String> onSave;

  @override
  State<TradeView> createState() => _TradeViewState();
}

class _TradeViewState extends State<TradeView> {
  Future<void> _review() async {
    final draft = await showTradeDraftDialog(context, 'AQUA');
    if (mounted && draft != null) widget.onSave(draft);
  }

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: Colors.white,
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
                            'Aqua',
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
                        const PriceSparkline(points: []),
                        FilledButton(
                          onPressed: _review,
                          child: const Text('Create demo draft'),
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
