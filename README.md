# Personal Finance Control Tower

A calm, minimal financial dashboard built with Flutter for tracking personal finances without the complexity of traditional accounting apps.

## 🎯 What This Is

This is **NOT** a budgeting app.  
This is **NOT** an accounting app.  
This is **NOT** a transaction tracker.

This **IS** a personal financial cockpit that gives you:
- Instant overview of your financial health
- Track liquid cash and net worth
- Monitor recurring obligations
- Investment portfolio tracking
- Runway calculation (how many months you can survive)

## ✨ Features

- **Dashboard** - Executive summary with financial health indicator
- **Accounts** - Track all your bank accounts, credit cards, loans, and cash
- **Obligations** - Recurring monthly/quarterly/yearly payments
- **Investments** - Portfolio tracking with gain/loss calculations
- **Settings** - Configure base currency and preferences

## 🏗 Architecture

- **Frontend**: Flutter (Web + macOS)
- **State Management**: Riverpod
- **Backend**: Firebase (Auth + Firestore)
- **UI**: Material 3 with calm, neutral design

## 📁 Project Structure

```
lib/
├── core/
│   ├── models/          # Data models
│   ├── services/        # Auth service
│   ├── repositories/    # Firestore repositories
│   └── providers/       # Riverpod providers
├── screens/             # All app screens
├── widgets/             # Reusable widgets
└── main.dart           # App entry point
```

## 🚀 Setup

### 1. Prerequisites

- Flutter SDK (latest stable)
- Firebase account
- Google OAuth credentials

### 2. Firebase Configuration

1. Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com)
2. Enable Google Authentication
3. Create a Firestore database
4. Update `lib/main.dart` with your Firebase configuration:

```dart
await Firebase.initializeApp(
  options: const FirebaseOptions(
    apiKey: 'YOUR_API_KEY',
    appId: 'YOUR_APP_ID',
    messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    storageBucket: 'YOUR_STORAGE_BUCKET',
    authDomain: 'YOUR_AUTH_DOMAIN',
  ),
);
```

### 3. Firestore Security Rules

Deploy the security rules from `firestore.rules`:

```bash
firebase deploy --only firestore:rules
```

### 4. Install Dependencies

```bash
flutter pub get
```

### 5. Run the App

For web:
```bash
flutter run -d chrome
```

For macOS:
```bash
flutter run -d macos
```

## 🔐 Security

- Google Sign-In only (single user)
- Firestore rules ensure users can only access their own data
- No data sharing or collaboration features

## 📊 Data Model

### Collections:

1. **users** - User profile and preferences
2. **accounts** - Financial accounts (bank, credit, loans, etc.)
3. **obligations** - Recurring payments
4. **investments** - Investment portfolio

All collections (except users) use a `uid` field for user-specific queries.

## 🎨 Design Philosophy

- **Minimal** - No clutter, generous spacing
- **Calm** - Neutral tones, soft shadows
- **Focused** - Only show what matters
- **Fast** - Quick load, instant overview

## 💡 Usage

1. **Sign in** with Google
2. **Add accounts** - Your banks, credit cards, loans
3. **Add obligations** - Recurring bills and payments
4. **Add investments** (optional) - Track portfolio performance
5. **Check dashboard** - See your financial health at a glance

The app calculates:
- **Net Worth** = Sum of all accounts
- **Liquid Cash** = Sum of liquid accounts
- **30-Day Obligations** = Bills due in next 30 days
- **Runway** = Liquid Cash / Monthly Obligations

## 🛠 Customization

- Base currency in Settings
- Monthly safety threshold
- Mark accounts as liquid or non-liquid

## 📝 License

This is a personal project. Use at your own discretion.

---

Built with ❤️ using Flutter
