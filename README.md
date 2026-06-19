# Receipt Tracker

Receipt Tracker is a Flutter app for scanning receipt photos, extracting structured receipt data through a backend Gemini proxy, reviewing the extracted data, and saving transactions locally for dashboard analytics.

## Architecture

- Flutter presentation layer with Riverpod generated providers.
- Domain models use Freezed and JSON serialization.
- Data layer keeps Dio, Hive, and backend details behind repository interfaces.
- Gemini is never called from the app directly. The app posts a base64 image to a backend proxy, and the proxy reads `GEMINI_API_KEY` from its environment.
- Transactions are stored locally in Hive as JSON strings in a `Box<String>`, avoiding Hive adapters for Freezed models.

The backend proxy lives in the sibling `receipt_extraction_backend/` directory.

## Local Setup

Install Flutter dependencies and generate code:

```sh
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

Run the backend:

```sh
cd ../receipt_extraction_backend
npm install
GEMINI_API_KEY=your_key_here npm run dev
```

Run the app:

```sh
flutter run --dart-define=API_BASE_URL=http://localhost:3000
```

For Android emulators, use:

```sh
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000
```

## Android Release

Generate a release keystore locally:

```sh
keytool -genkey -v -keystore android/app/release-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias receipt_tracker
```

Create `android/key.properties` with:

```properties
storePassword=your_store_password
keyPassword=your_key_password
keyAlias=receipt_tracker
storeFile=release-keystore.jks
```

Build a release APK:

```sh
flutter build apk --release --dart-define=API_BASE_URL=https://your-backend.vercel.app
```

`android/key.properties`, `.env` files, and keystore files are ignored by git.

## Demo

Placeholder for a demo GIF or video.
