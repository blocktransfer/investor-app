import 'package:flutter/material.dart';

class NotificationView extends StatelessWidget {
  const NotificationView({
    super.key,
    required this.drafts,
    required this.onOpenTrade,
  });

  final List<String> drafts;
  final VoidCallback onOpenTrade;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Notifications', style: Theme.of(context).textTheme.headlineSmall),
            const Text('Demo drafts are not submitted or retained after restart.'),
            if (drafts.isEmpty) const Text('No demo drafts yet.'),
            TextButton(onPressed: onOpenTrade, child: const Text('Go to Trade')),
            for (final draft in drafts)
              Card(child: ListTile(
                leading: const Icon(Icons.receipt_long_outlined),
                title: Text(draft),
                subtitle: const Text('Demo draft saved'),
              )),
          ],
        ),
      ),
    );
  }
}
