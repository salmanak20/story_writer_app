# Story AI App

Story AI App is a Flutter-based Android application for AI-assisted story writing.
It includes Firebase authentication and data storage, plus a backend-powered Gemini
integration for story generation, continuation, text enhancement, and chat.

## Included In This Repository

This repository is scoped to the Android app project only:

- `android/`
- `lib/`
- Flutter project files needed to build the Android app

Other generated or platform-specific folders are intentionally excluded.

## Requirements

- Flutter SDK
- Android Studio or Android SDK
- A running backend for Gemini requests
- Firebase config for Android

## Setup

1. Install Flutter dependencies:

```bash
flutter pub get
```

2. Add your Firebase Android config file at:

```text
android/app/google-services.json
```

3. Start the backend used by the app. By default, Android emulator builds expect:

```text
http://10.0.2.2:8787
```

You can override that at build time with:

```bash
flutter run --dart-define=GEMINI_BACKEND_URL=http://your-host:8787
```

## Run

```bash
flutter run
```
