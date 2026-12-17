import 'package:flutter/material.dart';

typedef OpenDemo = void Function(BuildContext context);

const _ink = Color(0xff261e3a);
const _mutedInk = Color(0xff554a6b);
const _purple = Color(0xff6036ad);
const _wash = Color(0xfff6f1ff);

enum _AccountKind {
  individual('Individual', 'Preview a wallet for one account holder.'),
  trust('Trust', 'Account selection only; trust setup is not in this demo.'),
  minor('Minor', 'Account selection only; minor setup is not in this demo.'),
  joint('Joint', 'Account selection only; joint setup is not in this demo.');

  const _AccountKind(this.label, this.description);

  final String label;
  final String description;
}

void _open(BuildContext context, Widget page) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

class Welcome extends StatelessWidget {
  const Welcome({super.key, required this.openDemo});

  final OpenDemo openDemo;

  @override
  Widget build(BuildContext context) {
    return _Page(
      step: 'GET STARTED',
      title: 'Welcome to BlockTransfer',
      description: 'Choose how you’d like to get started.',
      artwork: Icons.account_balance_wallet_outlined,
      children: [
        _Primary(
          label: 'Preview a new wallet',
          onPressed: () => _open(context, _AccountType(openDemo: openDemo)),
        ),
        OutlinedButton(
          onPressed: () => _open(context, _ExistingWallet(openDemo: openDemo)),
          child: const Text('I have an existing wallet'),
        ),
        TextButton(
          onPressed: () => openDemo(context),
          child: const Text('Open demo portfolio'),
        ),
      ],
    );
  }
}

class _AccountType extends StatefulWidget {
  const _AccountType({required this.openDemo});

  final OpenDemo openDemo;

  @override
  State<_AccountType> createState() => _AccountTypeState();
}

class _AccountTypeState extends State<_AccountType> {
  _AccountKind? _kind;

  @override
  Widget build(BuildContext context) {
    final selection = _kind;
    return _Page(
      step: 'NEW WALLET · STEP 1 OF 2',
      title: 'Choose an account type',
      description: 'Explore the choices before previewing the next step.',
      children: [
        RadioGroup<_AccountKind>(
          groupValue: selection,
          onChanged: (choice) => setState(() => _kind = choice),
          child: Column(
            children: [
              for (final kind in _AccountKind.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Material(
                    color: _wash,
                    borderRadius: BorderRadius.circular(16),
                    child: RadioListTile<_AccountKind>(
                      value: kind,
                      title: Text(kind.label),
                      subtitle: Text(kind.description),
                      activeColor: _purple,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        _Primary(
          label: 'Continue',
          onPressed: selection == null
              ? null
              : () => _open(
                  context,
                  _AccountPreview(kind: selection, openDemo: widget.openDemo),
                ),
        ),
      ],
    );
  }
}

class _AccountPreview extends StatelessWidget {
  const _AccountPreview({required this.kind, required this.openDemo});

  final _AccountKind kind;
  final OpenDemo openDemo;

  @override
  Widget build(BuildContext context) {
    final individual = kind == _AccountKind.individual;
    return _Page(
      step: 'NEW WALLET · STEP 2 OF 2',
      title: '${kind.label} account preview',
      description: individual
          ? 'The portfolio uses sample investment data. This does not create a wallet or open an account.'
          : '${kind.label} account setup is not available in this demo. You can change your selection or look around the sample portfolio.',
      artwork: individual ? Icons.check_circle_outline : Icons.info_outline,
      children: [
        _Primary(
          label: 'Open demo portfolio',
          onPressed: () => openDemo(context),
        ),
        if (!individual)
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Choose another account type'),
          ),
      ],
    );
  }
}

class _ExistingWallet extends StatelessWidget {
  const _ExistingWallet({required this.openDemo});

  final OpenDemo openDemo;

  @override
  Widget build(BuildContext context) {
    return _Page(
      step: 'EXISTING WALLET',
      title: 'Wallet import is not available',
      description:
          'This is an offline demo. It won’t recover or connect to an existing wallet. Never enter a recovery phrase here.',
      artwork: Icons.lock_outline,
      children: [
        _Primary(
          label: 'Open demo portfolio',
          onPressed: () => openDemo(context),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Back to welcome'),
        ),
      ],
    );
  }
}

class _Primary extends StatelessWidget {
  const _Primary({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: _purple,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      ),
      onPressed: onPressed,
      child: Text(label),
    );
  }
}

class _Page extends StatelessWidget {
  const _Page({
    required this.step,
    required this.title,
    required this.description,
    required this.children,
    this.artwork,
  });

  final String step;
  final String title;
  final String description;
  final List<Widget> children;
  final IconData? artwork;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: _ink,
        title: const Text('BlockTransfer'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (artwork != null) ...[
                    Container(
                      height: 120,
                      decoration: BoxDecoration(
                        color: _wash,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: ExcludeSemantics(
                        child: Icon(artwork, color: _purple, size: 52),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                  Text(
                    step,
                    style: const TextStyle(
                      color: _purple,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 32,
                        height: 1.12,
                        fontWeight: FontWeight.w700,
                        color: _ink,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    description,
                    style: const TextStyle(color: _mutedInk, fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Offline demo · No personal information required',
                    style: TextStyle(color: _mutedInk),
                  ),
                  const SizedBox(height: 24),
                  for (final child in children) ...[
                    child,
                    const SizedBox(height: 10),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
