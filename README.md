# SpaceNews Core

A Flutter application for space news with Firebase authentication and Firestore.

## Setup Instructions

### 1. Firebase Setup

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project
3. Add Android and/or iOS apps to your Firebase project
4. Download the configuration files:
   - For Android: `google-services.json` (place in `android/app/`)
   - For iOS: `GoogleService-Info.plist` (place in `ios/Runner/`)
5. Enable Email/Password authentication in Firebase Console
6. Enable Cloud Firestore in Firebase Console
7. Set up Firestore security rules (example for testing):

```rules
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    match /favorites/{favId} {
      allow read, write: if request.auth != null;
    }
  }
}
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Run the App

```bash
flutter run
```

## Features

- Splash Screen with 3-second delay
- User Registration and Login with Firebase Auth
- Password Reset
- Welcome Screen
- Home Screen with news from Spaceflight News API
- News Detail Screen with favorite functionality
- Favorites Screen using Firestore
- Notifications Screen
- Profile Screen
- Session management with SharedPreferences
