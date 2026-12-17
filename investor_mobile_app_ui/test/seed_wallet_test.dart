import 'package:flutter_test/flutter_test.dart';
import 'package:investor_mobile_app_ui/wallet/seed_wallet.dart';

// Public 192-bit zero-entropy BIP-39 vector, never use it as a real wallet.
const _phrase =
    'abandon abandon abandon abandon abandon abandon abandon abandon abandon '
    'abandon abandon abandon abandon abandon abandon abandon abandon agent';
const _indexZero = 'GD4G3BGTZUMWWSJS4C2VYEUSPPI2SIXRXHPQINXGWLCGUFFFB4IVQERE';

void main() {
  test('recovers the public index-zero SEP-5 address from 18 words', () async {
    final address = await SeedWallet.recoverPublicIdentity(
      '  ${_phrase.replaceFirst(' ', '\n\t')}  ',
    );
    expect(address.accountId, _indexZero);
    expect(address.mnemonicWordCount, 18);
  });

  test('rejects other BIP-39 lengths and invalid 18-word checksums', () async {
    final invalid = [
      'abandon abandon abandon abandon abandon abandon abandon abandon abandon '
          'abandon abandon about',
      List.filled(18, 'abandon').join(' '),
      _phrase.replaceFirst('abandon', 'unknownword'),
      '$_phrase agent',
      '',
      List.filled(400, 'a').join(),
    ];
    for (final value in invalid) {
      await expectLater(
        SeedWallet.recoverPublicIdentity(value),
        throwsA(isA<InvalidRecoveryPhrase>()),
      );
    }
  });

  test(
    'uses the secure SDK generation path without exposing the phrase',
    () async {
      final result = await SeedWallet.createDemoIdentity();
      expect(result.mnemonicWordCount, 18);
      expect(result.accountId, matches(RegExp(r'^G[A-Z2-7]{55}$')));
    },
  );

  test(
    'fails closed after one generator failure without exposing it',
    () async {
      var calls = 0;
      Future<String> unavailable() async {
        calls++;
        throw UnsupportedError('Synthetic private error sentinel');
      }

      await expectLater(
        SeedWallet.createWithGeneratorForTest(unavailable),
        throwsA(
          isA<SeedCreationUnavailable>().having(
            (error) => error.toString(),
            'non-sensitive message',
            'Secure seed creation is unavailable.',
          ),
        ),
      );
      expect(calls, 1);
    },
  );

  test('fails closed if generation returns a malformed phrase', () async {
    await expectLater(
      SeedWallet.createWithGeneratorForTest(() async => 'not a seed'),
      throwsA(isA<SeedCreationUnavailable>()),
    );
  });
}
