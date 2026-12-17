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
