import 'package:flutter/material.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({
    super.key,
    required this.onOpenPortfolio,
    required this.onOpenActivity,
  });

  final VoidCallback onOpenPortfolio;
  final VoidCallback onOpenActivity;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Profile', style: Theme.of(context).textTheme.headlineSmall),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'Demo profile. No personal information or live account is connected.',
              ),
            ),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.account_circle_outlined),
                    title: const Text('Account details'),
                    subtitle: const Text(
                      'Demo account and service availability',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const _DemoAccountDetails(),
                      ),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.pie_chart_outline),
                    title: const Text('Portfolio overview'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: onOpenPortfolio,
                  ),
                  ListTile(
                    leading: const Icon(Icons.notifications_none),
                    title: const Text('Account activity'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: onOpenActivity,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DemoAccountDetails extends StatelessWidget {
  const _DemoAccountDetails();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Account details')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          ListTile(title: Text('Account'), subtitle: Text('Demo portfolio')),
          ListTile(
            title: Text('Federation address'),
            subtitle: Text('Not assigned to demo accounts.'),
          ),
          ListTile(
            title: Text('Contact details'),
            subtitle: Text('No email or physical address collected.'),
          ),
          ListTile(
            title: Text('Bank connections and tax documents'),
            subtitle: Text('Not available in the demo.'),
          ),
        ],
      ),
    );
  }
}
