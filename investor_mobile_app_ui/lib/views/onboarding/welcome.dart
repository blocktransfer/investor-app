import 'package:flutter/material.dart';

typedef OpenDemo = void Function(BuildContext context);

const _ink = Color(0xff261e3a);
const _mutedInk = Color(0xff554a6b);
const _purple = Color(0xff6036ad);
const _wash = Color(0xfff6f1ff);

enum _AccountKind {
  individual('Individual'),
  joint('Joint', showFlag: true),
  minor('Minor', showFlag: true),
  trust('Trust', showFlag: true),
  company('Company'),
  other('Other');

  const _AccountKind(this.label, {this.showFlag = false});

  final String label;
  final bool showFlag;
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

class _AccountType extends StatelessWidget {
  const _AccountType({required this.openDemo});

  final OpenDemo openDemo;

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xffac51ff);
    const pattern = 'asset/images/account-picker-pattern.png';
    const flag = 'asset/images/account-picker-flag.png';
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        fit: StackFit.expand,
        children: [
          for (final slot in const [
            (left: -228.0, top: -58.0, right: null, bottom: null),
            (left: null, top: -138.0, right: -288.0, bottom: null),
            (left: -358.0, top: null, right: null, bottom: -30.0),
            (left: null, top: null, right: -313.0, bottom: -33.0),
          ])
            Positioned(
              left: slot.left,
              top: slot.top,
              right: slot.right,
              bottom: slot.bottom,
              child: ExcludeSemantics(
                child: IgnorePointer(
                  child: Transform.flip(
                    flipX: true,
                    child: Image.asset(
                      pattern,
                      width: 435,
                      height: 279,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            ),
          const Positioned(
            right: 30,
            bottom: 131,
            width: 43,
            height: 67,
            child: IgnorePointer(child: ColoredBox(color: Colors.white)),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 17, 18, 16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: BackButton(
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ),
                      ExcludeSemantics(
                        child: Image.asset(
                          'asset/images/BT-Circle_Cut.png',
                          width: 72,
                          height: 72,
                        ),
                      ),
                      const SizedBox(height: 80),
                      Semantics(
                        header: true,
                        child: const Text(
                          'Select account type:',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 26, color: Colors.black),
                        ),
                      ),
                      const SizedBox(height: 54),
                      for (final kind in _AccountKind.values) ...[
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: purple,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(0, 61),
                            visualDensity: VisualDensity.standard,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 22,
                              vertical: 10,
                            ),
                            elevation: 3,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          onPressed: () => _open(context, switch (kind) {
                            _AccountKind.company || _AccountKind.other =>
                              _CompanyVerification(kind: kind),
                            _AccountKind.minor => _AccountPreview(
                              kind: kind,
                              openDemo: openDemo,
                            ),
                            _ => _ageStep(kind, openDemo),
                          }),
                          child: Row(
                            children: [
                              const SizedBox(width: 36),
                              Expanded(
                                child: Text(
                                  kind.label,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 36,
                                child: kind.showFlag
                                    ? ExcludeSemantics(
                                        child: Image.asset(
                                          flag,
                                          width: 36,
                                          height: 36,
                                        ),
                                      )
                                    : null,
                              ),
                            ],
                          ),
                        ),
                        if (kind != _AccountKind.other)
                          SizedBox(
                            height: kind == _AccountKind.individual ? 30 : 20,
                          ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

const _adult = '18 or older';
const _under18 = 'Under 18';
const _skip = 'Prefer not to answer';

Widget _ageStep(_AccountKind kind, OpenDemo openDemo) => _Question(
  step: 'NEW WALLET · STEP 2',
  title: 'Age verification',
  description:
      'Choose a fictional age group for this example. Do not enter your date of birth.',
  choices: const [_adult, _under18, _skip],
  next: (choice) => choice == _adult
      ? _citizenshipStep(kind, openDemo)
      : _AccountPreview(kind: kind, openDemo: openDemo, ageBlocked: true),
);

Widget _citizenshipStep(_AccountKind kind, OpenDemo openDemo) => _Question(
  step: 'NEW WALLET · STEP 3',
  title: 'Citizenship',
  description:
      'Choose a fictional example. This does not determine eligibility or tax status.',
  choices: const ['U.S. citizen', 'Not a U.S. citizen', _skip],
  next: (choice) => kind == _AccountKind.trust
      ? _trustStep(choice, openDemo)
      : _AccountPreview(kind: kind, openDemo: openDemo, citizenship: choice),
);

Widget _trustStep(String citizenship, OpenDemo openDemo) => _Question(
  step: 'NEW WALLET · STEP 4',
  title: 'Trust type',
  description:
      'Choose a fictional trust type. No documents or identifiers are needed for this preview.',
  choices: const ['Revocable trust', 'Irrevocable trust', 'Not sure'],
  next: (choice) => _AccountPreview(
    kind: _AccountKind.trust,
    openDemo: openDemo,
    citizenship: citizenship,
    trust: choice,
  ),
);

class _Question extends StatefulWidget {
  const _Question({
    required this.step,
    required this.title,
    required this.description,
    required this.choices,
    required this.next,
  });

  final String step;
  final String title;
  final String description;
  final List<String> choices;
  final Widget Function(String choice) next;

  @override
  State<_Question> createState() => _QuestionState();
}

class _QuestionState extends State<_Question> {
  String? _choice;

  @override
  Widget build(BuildContext context) {
    final choice = _choice;
    return _Page(
      step: widget.step,
      title: widget.title,
      description: widget.description,
      children: [
        RadioGroup<String>(
          groupValue: choice,
          onChanged: (value) => setState(() => _choice = value),
          child: Column(
            children: [
              for (final item in widget.choices)
                RadioListTile<String>(
                  value: item,
                  title: Text(item),
                  activeColor: _purple,
                ),
            ],
          ),
        ),
        _Primary(
          label: 'Continue',
          onPressed: choice == null
              ? null
              : () => _open(context, widget.next(choice)),
        ),
      ],
    );
  }
}

class _AccountPreview extends StatelessWidget {
  const _AccountPreview({
    required this.kind,
    required this.openDemo,
    this.ageBlocked = false,
    this.citizenship,
    this.trust,
  });

  final _AccountKind kind;
  final OpenDemo openDemo;
  final bool ageBlocked;
  final String? citizenship;
  final String? trust;

  @override
  Widget build(BuildContext context) {
    final individual = kind == _AccountKind.individual;
    return _Page(
      step: 'NEW WALLET · PREVIEW',
      title: ageBlocked
          ? 'Age preview stops here'
          : '${kind.label} account preview',
      description: ageBlocked
          ? 'This example can’t continue through the adult preview. Go back to change the fictional age group. No eligibility decision was made.'
          : individual
          ? 'The portfolio uses sample investment data. This does not create a wallet or open an account.'
          : '${kind.label} account setup is not available in this demo. You can change your selection or look around the sample portfolio.',
      artwork: individual && !ageBlocked
          ? Icons.check_circle_outline
          : Icons.info_outline,
      children: [
        if (citizenship != null) Text('Example citizenship: $citizenship'),
        if (trust != null) Text('Example trust: $trust'),
        _Primary(
          label: 'Open demo portfolio',
          onPressed: () => openDemo(context),
        ),
        if (ageBlocked || !individual)
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(ageBlocked ? 'Change age example' : 'Back one step'),
          ),
      ],
    );
  }
}

class _CompanyVerification extends StatelessWidget {
  const _CompanyVerification({required this.kind});

  final _AccountKind kind;

  @override
  Widget build(BuildContext context) {
    return _Page(
      step: 'NEW WALLET · STEP 2',
      title: 'Company Verification',
      description:
          'This screen previews the verification handoff for the ${kind.label} account type. Verification is not available in this demo.',
      artwork: Icons.business_outlined,
      children: [
        const Text(
          'Do not provide company details, email addresses, or documents. Nothing is collected or submitted.',
        ),
        _Primary(
          label: 'Back to account types',
          onPressed: () => Navigator.of(context).pop(),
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
