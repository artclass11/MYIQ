# MYIQ

A minimal, offline-first reasoning practice app for Android and iOS.

## What it does

- Short mixed reasoning sessions and focused category practice.
- Patterns, numbers, logic, words, and attention questions.
- Clear explanations and a review of every answer.
- Local progress history and personal bests. No account required.
- A calm Material 3 interface with no ads, tracking, or paid API dependency.

> **Important:** MYIQ is an educational practice tool. Its scores are session results, not clinical IQ scores or a substitute for a standardized psychological assessment.

## Download

- **Android APK:** [Download the latest APK](https://github.com/artclass11/MYIQ/releases/download/latest/MYIQ-android.apk)
- **iOS:** An iPhone-installable IPA requires Apple Developer signing and provisioning. The GitHub workflow validates/builds the unsigned iOS app; see [iOS build notes](docs/IOS_BUILD.md).

Every push to `main` builds an Android APK and uploads it as a GitHub Actions artifact. To publish a durable download, create and push a version tag such as `v1.0.0`; the workflow attaches `MYIQ-android.apk` to the GitHub Release.

## Development

Requires the Flutter stable SDK.

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

The Android and iOS platform folders are generated in CI using Flutter's project generator. To generate them locally:

```bash
flutter create --platforms=android,ios --org com.artclass91 --project-name myiq .
```

## Privacy

Test answers and progress are stored locally on the device using shared preferences. The app does not require sign-in and does not send test results to a server.

## License

MIT. See [LICENSE](LICENSE).
