# PennyWise

A complete modern personal finance management application built with Flutter.

## Features
- **Authentication**: Email/password, Google Sign-In, Guest mode.
- **Dashboard**: Financial overview, animated charts, recent transactions.
- **Transactions**: Add, edit, delete incomes and expenses. Categories and notes.
- **Budgets & Savings**: Monthly budgets and savings goals tracking.
- **Analytics**: Pie and bar charts, weekly/monthly/yearly reports.
- **Settings**: Light/Dark/AMOLED modes, currency, and language selection.
- **Security**: Biometric authentication, AES-256 encryption.

## Technologies Used
- **Framework**: Flutter 3.41.8
- **State Management**: Riverpod
- **Navigation**: GoRouter
- **Backend**: Firebase (Auth, Firestore, Storage)
- **Local Storage**: Hive / SharedPreferences
- **Design**: Material 3, Clean Architecture

## Firebase Setup Instructions
1. Go to the [Firebase Console](https://console.firebase.google.com/).
2. Create a new project named "PennyWise".
3. Add an Android/iOS app in your Firebase project.
4. Download the `google-services.json` (for Android) and `GoogleService-Info.plist` (for iOS).
5. Place `google-services.json` in `android/app/`.
6. Place `GoogleService-Info.plist` in `ios/Runner/`.
7. Enable **Authentication** (Email/Password, Google).
8. Enable **Cloud Firestore** and start in production mode (configure rules appropriately).
9. Enable **Firebase Storage**.
10. Run `flutter pub get` and then `flutter run` to start the app.

## Folder Structure
We follow a Feature-based Clean Architecture:
```
lib/
  core/
    constants/
    routing/
    theme/
    utils/
    widgets/
  features/
    auth/
    dashboard/
    transactions/
    ...
```

## Running the App
```bash
flutter clean
flutter pub get
flutter run
```
