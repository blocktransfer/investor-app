# BlockTransfer Investor App demo

This Flutter prototype is an offline preview, not an investment or account
service. It uses synthetic market figures and holdings. Do not enter real
identity, account, or recovery data. The demo does not create or import
accounts, submit trades, or make Stellar network requests.

Use Flutter 3.50.3 (Dart 3.14.3), the version pinned in CI:

    flutter pub get --enforce-lockfile
    flutter test --no-pub
    flutter build web --no-pub --no-web-resources-cdn

Run the preview locally with `flutter run -d chrome`. Widget tests exercise
onboarding, portfolio navigation, and the fixture asset from the app entry
point. The existing native Android and iOS project files are not validated by
this workflow.

### Local seed primitives (not connected to onboarding)

The demo has no wallet creation or recovery screen that accepts real phrases.
The local-only seed module exercises exactly 18 English BIP-39 words for both
generation and recovery, and derives the first Stellar public identity at
`m/44'/148'/0'`. It does not expose a secret key, export or persist a phrase,
connect to a provider, or sign a transaction. **Do not fund any identity
produced by the prototype.** The random phrase is discarded, so an address
produced by the creation probe cannot be recovered.

Source review: the exact `stellar_flutter_sdk` 3.14.0 package in the lockfile
routes `Wallet.generate18WordsMnemonic` through its 192-bit generator, whose
default uses [Dart's platform `Random.secure()`](https://api.dart.dev/dart-math/Random/Random.secure.html).
This module provides no fallback if secure generation fails.
[`Wallet.from`](https://pub.dev/documentation/stellar_flutter_sdk/latest/stellar_flutter_sdk/Wallet-class.html)
validates the BIP-39 word list and checksum; the app separately requires exactly
18 words, uses an empty BIP-39 passphrase, and does not implement arbitrary
account indices. The derivation test combines the public 192-bit
[Trezor BIP-39 vector](https://github.com/trezor/python-mnemonic/blob/master/vectors.json)
with [SEP-5](https://github.com/stellar/stellar-protocol/blob/master/ecosystem/sep-0005.md).

The tests exercise both generation and fail-closed handling; they do not
measure entropy quality or prove uniqueness. Secrets exist briefly in Dart/SDK
memory, and managed strings cannot be reliably wiped. Production persistence,
recovery UX, and a separate wallet security review are still needed.
