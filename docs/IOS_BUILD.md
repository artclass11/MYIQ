# iOS build and installation

The GitHub Actions workflow builds an **unsigned** iOS app bundle on a macOS runner. This checks that the iOS target compiles, but the artifact is not directly installable on a physical iPhone.

Apple requires code signing and a provisioning profile for device installation. To distribute MYIQ to iPhones, the repository owner must have an Apple Developer account and configure signing in Xcode or a protected GitHub Actions workflow.

## Local Xcode route

1. Download the repository and run `flutter create --platforms=ios --org com.artclass91 --project-name myiq .`.
2. Open `ios/Runner.xcworkspace` in Xcode on a Mac.
3. Select the Runner target, set a unique Bundle Identifier, select the Apple Developer Team, and configure automatic signing.
4. Connect an iPhone or choose an archive destination.
5. Use **Product → Archive** and distribute through TestFlight or the App Store.

## Important

- An Android APK cannot be installed on iOS. The equivalent iOS package is an IPA.
- Do not commit certificates, private keys, provisioning profiles, or signing passwords to the repository.
- TestFlight and App Store distribution are controlled by Apple and may require paid Apple Developer Program membership.
