import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:stellar_flutter_sdk/stellar_flutter_sdk.dart' show Wallet;

/// The prototype returns only public data. It doesn't create a recoverable
/// wallet, persist a secret or expose a signing key.
final class SeedIdentity {
  const SeedIdentity._(this.accountId);

  final String accountId;
  int get mnemonicWordCount => SeedWallet.wordCount;
}

final class InvalidRecoveryPhrase implements Exception {
  const InvalidRecoveryPhrase();

  @override
  String toString() => 'Use a valid 18-word English BIP-39 phrase.';
}

final class SeedCreationUnavailable implements Exception {
  const SeedCreationUnavailable();

  @override
  String toString() => 'Secure seed creation is unavailable.';
}

abstract final class SeedWallet {
  static const wordCount = 18;
  static const _maxInputLength = 256;
  static final _whitespace = RegExp(r'\s+');
  static final _englishWord = RegExp(r'^[a-z]+$');

  /// Exercises local seed creation without returning, persisting or displaying
  /// a phrase. Never fund this demo address: recovery material is not retained.
  static Future<SeedIdentity> createDemoIdentity() =>
      _create(Wallet.generate18WordsMnemonic);

  /// Derives the first SEP-5 account from a supported local phrase.
  /// This returns a public identity only, not a logged-in wallet.
  static Future<SeedIdentity> recoverPublicIdentity(String phrase) async {
    if (phrase.length > _maxInputLength) throw const InvalidRecoveryPhrase();
    final words = phrase.trim().split(_whitespace);
    if (words.length != wordCount ||
        !words.every((word) => _englishWord.hasMatch(word))) {
      throw const InvalidRecoveryPhrase();
    }
    final mnemonic = words.join(' ');
    try {
      // Wallet.from checks the BIP-39 word list and checksum before deriving.
      final wallet = await Wallet.from(mnemonic);
      return SeedIdentity._(await wallet.getAccountId(index: 0));
    } catch (_) {
      // Don't surface SDK errors that could carry sensitive input.
      throw const InvalidRecoveryPhrase();
    }
  }

  static Future<SeedIdentity> _create(
    Future<String> Function() generate,
  ) async {
    try {
      return await recoverPublicIdentity(await generate());
    } catch (_) {
      // The pinned SDK's Random.secure() path may fail on unsupported
      // platforms. Never retry with a different source of randomness.
      throw const SeedCreationUnavailable();
    }
  }

  @visibleForTesting
  static Future<SeedIdentity> createWithGeneratorForTest(
    Future<String> Function() generate,
  ) => _create(generate);
}
