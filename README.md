# Daily Water Tracker App

A Flutter application designed to track daily water intake, featuring real-time synchronization, remote UI configuration and a fully automated CI/CD pipeline.

## Project Requirements

- **Flutter SDK:** 3.41.9 (or compatible)
- **Dart SDK:** ^3.8.0
- **State Management:** BLoC / Cubit
- **Backend:** Firebase Suite

## Key Implementations

- **Authentication:** Email/Password, Google, Apple and Facebook (dev only) social login via Firebase Auth.
- **Hydration Tracking:** Real-time water intake logging using Firestore with hydration coefficients for different drink types.
- **Dynamic UI:** Server-driven UI using Firebase Remote Config to toggle progress indicator styles (circular/linear) and display emergency information banners.
- **Messaging & Notifications:** Push notifications via FCM with support for topics (`reminder`) and custom routing logic for background/terminated states.
- **Deep Linking:** Sharing daily progress via verified HTTPS App Links hosted on Firebase Hosting.
- **Profile Management:** User profile updates and avatar uploads powered by Firebase Storage.
- **Observability:** Automatic screen tracking via Firebase Analytics and global error handling with Crashlytics, including non-fatal exceptions.
- **CI/CD:** Full automation via Codemagic — automatic Android release builds on push to `master` with delivery to Firebase App Distribution.

## Architecture & Tech Stack

- **Logic:** `flutter_bloc` / Cubit per feature.
- **Dependency Injection:** `get_it` for service registration.
- **Navigation:** `go_router` with integrated Analytics observer.
- **Service Layer:** Isolated Firebase services such as `AuthService`, `FirestoreService`, etc. for better maintainability and testing.

## Getting Started

### Run the App

The project supports `dev` and `prod` flavors.

**Android / iOS:**

```shell
flutter run --flavor dev
flutter run --flavor prod
```

**Web:**

```shell
flutter run --dart-define FLAVOR=dev
flutter run --dart-define FLAVOR=prod
```

## Local Configuration

For local development, create the following configuration files in the `assets/` folder.

Do not commit these files to Git:

- `config_development.json`
- `config_production.json`

Example structure:

```json
{
  "appName": "Daily Water Tracker",
  "apiBaseUrl": "https://your-api-url.com",
  "googleServerClientId": "YOUR_CLIENT_ID.apps.googleusercontent.com"
}
```

## Development Commands

### Generate Models & Assets

```shell
sh ./scripts/generate.sh
```

### Update Localization

```shell
sh ./scripts/generate_l10n.sh
```

### Generate Launcher Icons

```shell
flutter pub run flutter_launcher_icons -f flutter_launcher_icons-prod.yaml
```

## CI/CD Pipeline

Android release builds are automated through Codemagic.

- **Trigger:** Every push or merge to the `master` branch.
- **Signing:** Automated signing using secure environment variables, Base64 encoded.
- **Delivery:** Successfully built APKs are automatically uploaded to the Firebase App Distribution `internal-testers` group.

## Author

**Mykola Shchypailo**

Training IT-3387 · Extrawest.com