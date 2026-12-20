import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../util/price_sparkline.dart';

import '../../util/appcolors.dart';

class TradeView extends StatefulWidget {
  const TradeView({super.key, required this.onSave});

  final ValueChanged<String> onSave;

  @override
  State<TradeView> createState() => _TradeViewState();
}

class _TradeViewState extends State<TradeView> {
  Future<void> _review() async {
    final formKey = GlobalKey<FormState>();
    String side = 'Buy', quantity = '', limit = '';
    String? validate(String? value) {
      final input = value?.trim() ?? '';
      if (!RegExp(r'^(0|[1-9][0-9]{0,11})(\.[0-9]{1,7})?$').hasMatch(input) ||
          !input.contains(RegExp(r'[1-9]'))) {
        return 'Enter a positive number with up to 7 decimals.';
      }
      return null;
    }
    final draft = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('AQUA demo trade draft'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Text('Practice only. Nothing is submitted or executed.'),
              DropdownButtonFormField<String>(
                initialValue: 'Buy',
                items: const [
                  DropdownMenuItem(value: 'Buy', child: Text('Buy')),
                  DropdownMenuItem(value: 'Sell', child: Text('Sell')),
                ],
                onChanged: (value) => side = value ?? 'Buy',
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Quantity'),
                validator: validate,
                onSaved: (value) => quantity = value!.trim(),
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Limit price (USD)'),
                validator: validate,
                onSaved: (value) => limit = value!.trim(),
              ),
            ]),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final form = formKey.currentState!;
              if (!form.validate()) return;
              form.save();
              Navigator.pop(context, '$side $quantity AQUA · Limit \$$limit');
            },
            child: const Text('Save demo draft'),
          ),
        ],
      ),
    );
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
