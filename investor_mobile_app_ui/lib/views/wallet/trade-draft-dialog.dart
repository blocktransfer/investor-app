import 'package:flutter/material.dart';

Future<String?> showTradeDraftDialog(BuildContext context, String symbol) {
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

  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('$symbol demo trade draft'),
      content: Form(
        key: formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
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
                decoration: const InputDecoration(
                  labelText: 'Limit price (USD)',
                ),
                validator: validate,
                onSaved: (value) => limit = value!.trim(),
              ),
            ],
          ),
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
            Navigator.pop(context, '$side $quantity $symbol · Limit \$$limit');
          },
          child: const Text('Save demo draft'),
        ),
      ],
    ),
  );
}
