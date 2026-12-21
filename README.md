# Tripora

A Flutter travel app for discovering destinations, saving favorites and planning trips. Built as a team project for the Mobile Programming course.

## Features

- **Authentication:** sign up, log in, log out, password reset and profile editing (Firebase Auth).
- **Explore:** featured destinations, categories and search using the Wikipedia and Wikimedia Commons APIs.
- **Favorites:** save and remove destinations (Cloud Firestore).
- **My Trips:** create, view, edit and delete planned trips in real time (Cloud Firestore).
- **Smart Trip Planner:** builds a day-by-day plan from built-in templates and saves it on the device (SharedPreferences).
- **Travel Chat:** real-time group chat with image sharing (Firestore and Firebase Storage).
- **Trip Media:** upload and delete trip photos (Firebase Storage).
- **Notifications:** device registration for chat notifications with Firebase Cloud Messaging (mobile only).
- **UI:** custom theme, animations, and a bottom bar that becomes a side rail on wide screens.

## Tech Stack

Flutter, Dart, Provider, Firebase (Auth, Firestore, Storage, Messaging), `http`, `shared_preferences`, `image_picker`, `url_launcher`.

## Project Structure

```
lib/
├── main.dart        # App entry point, providers and routes
├── theme.dart       # Colors and component styles
├── models/          # Data classes
├── providers/       # Shared state (navigation)
├── services/        # Firebase, API and storage logic
├── screens/         # App screens
├── widgets/         # Reusable widgets
└── utils/           # Responsive helpers and animations
```

`AuthProvider` is defined in `services/auth_logic.dart`.

## Getting Started

```bash
git clone https://github.com/haneenzaitoon/tripora.git
cd tripora
flutter pub get
flutter run
```

The app needs a Firebase project with Email/Password authentication, Firestore and Storage enabled. Its configuration is in `lib/firebase_options.dart`.

## Build the APK

```bash
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`
