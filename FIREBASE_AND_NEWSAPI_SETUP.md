# Firebase & NewsAPI Step-by-Step Setup Guide

Follow these steps to connect **Newspulse** to your real Firebase Console project and live NewsAPI account before testing on Android.

---

## Part 1: Create & Configure the Firebase Project

1. Go to the **Firebase Console** (`https://console.firebase.google.com`) and click **Add project**.
2. Name the project `Newspulse` and finish project creation.
3. **Register Android App**:
   - Click the Android icon in Project Overview.
   - Enter Android package name: `com.newspulse.app` (matches `android/app/build.gradle.kts`).
   - Download `google-services.json` and save it to `android/app/google-services.json`.
4. **Generate `lib/firebase_options.dart`** (recommended):
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   Select your `Newspulse` Firebase project and check **android**.

---

## Part 2: Enable Required Firebase Services

1. **Firebase Authentication**:
   - Open **Build -> Authentication -> Get Started**.
   - Under **Sign-in method**, enable **Email/Password**.
   - Email Verification is sent automatically by `AuthService.signUpWithEmail()` via `user.sendEmailVerification()`.
2. **Cloud Firestore**:
   - Open **Build -> Firestore Database -> Create database** (Production mode).
   - Collections used by the app:
     - `users`: `{ userId, name, email, profileImage }`
     - `bookmarks`: `{ userId, articleTitle, articleImage, articleUrl, articleSource, articleDescription, savedAt }`
     - `categories`: `{ categoryId, categoryName }`
   - Copy the rules from `firebase/firestore.rules` into the **Rules** tab and publish.
   - Create the composite index from `firebase/firestore.indexes.json` (`bookmarks`: `userId` ASC, `savedAt` DESC).
3. **Firebase Realtime Database**:
   - Open **Build -> Realtime Database -> Create Database**.
   - Copy the rules from `firebase/database.rules.json` into **Rules** and publish.
   - Add an initial node at `/live_pulse/gold_usd` (or run `firebase/seed_categories.mjs`):
     ```json
     {
       "goldUsdPrice": "$2,684.40/oz",
       "goldChange": "+0.84%",
       "dollarIndex": "105.42 DXY",
       "dollarChange": "-0.18%",
       "breakingHeadline": "Gold steady near session highs ahead of central bank rate remarks.",
       "updatedAt": 1796195000000
     }
     ```
4. **Firebase Storage**:
   - Open **Build -> Storage -> Get Started**.
   - Copy the rules from `firebase/storage.rules` into **Rules** and publish.

---

## Part 3: Configure NewsAPI Key

1. Register for a free developer API key at `https://newsapi.org/register`.
2. In the Flutter project root, copy `.env.json.example` to `.env.json`:
   ```bash
   cp .env.json.example .env.json
   ```
3. Paste your API key into `.env.json`:
   ```json
   {
     "NEWS_API_KEY": "YOUR_ACTUAL_NEWSAPI_KEY"
   }
   ```
4. Never commit `.env.json` or `google-services.json` to public repositories.

---

## Part 4: Run in VS Code for Android Testing

1. Connect an Android device (USB Debugging enabled) or start an Android Emulator in VS Code.
2. Open the **Run and Debug** panel (`Ctrl+Shift+D` / `Cmd+Shift+D`) and select **Newspulse (Android Debug)** — this automatically loads `.env.json`.
3. Press **F5** to build and launch Newspulse on Android.
