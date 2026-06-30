# novel_translator_mobile

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Android staging distribution

This project can upload a staging APK to Firebase App Distribution. It defaults
to a debug APK because release signing has not been configured yet.

First-time setup:

```bash
firebase login
```

Create a tester group named `testers` in Firebase App Distribution, or choose a
different group at upload time:

```bash
FIREBASE_APP_DISTRIBUTION_GROUPS=qa ./scripts/distribute-staging.sh
```

Upload a staging build:

```bash
./scripts/distribute-staging.sh
```

Upload with custom release notes:

```bash
./scripts/distribute-staging.sh "Reader fixes for staging"
```

After release signing is configured, upload a release APK with:

```bash
FIREBASE_APP_DISTRIBUTION_BUILD_MODE=release ./scripts/distribute-staging.sh
```

## GitHub Actions staging CD

The `Staging CD` workflow builds an Android APK, uploads it to Firebase App
Distribution, and bumps `pubspec.yaml` automatically. By default it bumps the
patch version, for example `0.1.0+10` becomes `0.1.1+11`.

Create a GitHub environment named `staging`, then add these environment secrets
before running the workflow:

```text
ANDROID_GOOGLE_SERVICES_JSON
ANDROID_SECRETS_XML
APP_CONFIG_JSON
FIREBASE_SERVICE_ACCOUNT_JSON
```

Secret values should match the local gitignored files:

```text
android/app/google-services.json
android/app/src/main/res/values/secrets.xml
config/app-config.json
```

`FIREBASE_SERVICE_ACCOUNT_JSON` should be a Firebase/Google Cloud service
account JSON that can upload to Firebase App Distribution.

To upload staging from GitHub:

```text
GitHub -> Actions -> Staging CD -> Run workflow
```

Choose `patch` for normal staging uploads. Choose `minor` only when you want to
move from something like `0.1.x` to `0.2.0`.
