# Newspulse — Flutter Android News Application

Complete, runnable Flutter Android project built with Dart, Riverpod, Firebase (Authentication, Cloud Firestore, Realtime Database, Storage), and NewsAPI.

## Quick Start in VS Code

1. Open the extracted `newspulse_flutter_project` folder in **VS Code**.
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Configure **NewsAPI Key**:
   ```bash
   cp .env.json.example .env.json
   ```
   Open `.env.json` and paste your key from [newsapi.org](https://newsapi.org).
4. Configure **Firebase** (see `FIREBASE_AND_NEWSAPI_SETUP.md` for full step-by-step instructions):
   - Download `google-services.json` into `android/app/google-services.json`
   - Run `flutterfire configure` to populate `lib/firebase_options.dart`
   - Deploy `firebase/firestore.rules`, `firebase/database.rules.json`, and `firebase/storage.rules`
5. Launch on an Android Emulator or connected Android device via VS Code **Run and Debug** (`Newspulse (Android Debug)`), or run:
   ```bash
   flutter run --dart-define-from-file=.env.json
   ```
