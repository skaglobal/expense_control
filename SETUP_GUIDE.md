# Setup Guide - Personal Finance Control Tower

## Prerequisites

1. **Flutter SDK** (3.3.0 or higher)
   ```bash
   flutter --version
   ```

2. **Firebase CLI**
   ```bash
   npm install -g firebase-tools
   firebase --version
   ```

3. **Google Cloud Account** for OAuth

---

## Step-by-Step Setup

### 1. Firebase Project Setup

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add Project"
3. Enter project name: `personal-finance-tower`
4. Disable Google Analytics (optional for personal use)
5. Click "Create Project"

### 2. Enable Authentication

1. In Firebase Console, go to **Authentication**
2. Click "Get Started"
3. Click "Google" provider
4. Enable it
5. Add your email as a test user
6. Save

### 3. Create Firestore Database

1. In Firebase Console, go to **Firestore Database**
2. Click "Create Database"
3. Choose **Start in production mode**
4. Select your region
5. Click "Enable"

### 4. Get Firebase Configuration

#### For Web:

1. In Firebase Console, go to **Project Settings** (gear icon)
2. Scroll to "Your apps" section
3. Click the Web icon `</>`
4. Register app with nickname: "Finance Tower Web"
5. Copy the `firebaseConfig` object

#### For macOS:

1. In the same **Project Settings** page
2. Click "Add app" and select **iOS** (macOS uses iOS config)
3. Download `GoogleService-Info.plist`
4. Place it in `macos/Runner/`

### 5. Update Firebase Configuration in Code

Open `lib/main.dart` and replace the Firebase options:

```dart
await Firebase.initializeApp(
  options: const FirebaseOptions(
    apiKey: 'YOUR_API_KEY',              // From Firebase config
    appId: 'YOUR_APP_ID',                 // From Firebase config
    messagingSenderId: 'YOUR_SENDER_ID',  // From Firebase config
    projectId: 'YOUR_PROJECT_ID',         // From Firebase config
    storageBucket: 'YOUR_STORAGE_BUCKET', // From Firebase config
    authDomain: 'YOUR_AUTH_DOMAIN',       // From Firebase config (usually PROJECT_ID.firebaseapp.com)
  ),
);
```

### 6. Configure OAuth for Desktop (macOS)

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Select your Firebase project
3. Go to **APIs & Services** > **Credentials**
4. Click "Create Credentials" > "OAuth client ID"
5. Application type: **macOS**
6. Name: "Finance Tower macOS"
7. Bundle ID: `com.example.personalFinanceTower` (or your custom bundle ID)
8. Download the JSON file

Update `macos/Runner/Info.plist` with the OAuth client ID.

### 7. Deploy Firestore Rules

```bash
# Login to Firebase
firebase login

# Initialize Firebase in your project (if not already done)
firebase init firestore

# Deploy security rules
firebase deploy --only firestore:rules
```

### 8. Install Flutter Dependencies

```bash
flutter pub get
```

### 9. Run the Application

#### For Web:
```bash
flutter run -d chrome
```

#### For macOS:
```bash
flutter run -d macos
```

---

## Testing with Sample Data

After signing in, you can add sample data manually or use the seed data function:

Add this button to your Settings screen temporarily:

```dart
FilledButton(
  onPressed: () async {
    final uid = ref.read(authStateProvider).value?.uid;
    if (uid != null) {
      await SeedDataService(uid).seedSampleData();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Sample data added!')),
      );
    }
  },
  child: Text('Add Sample Data'),
)
```

---

## Deployment

### Deploy to Firebase Hosting (Web)

```bash
# Build web version
flutter build web

# Deploy to Firebase Hosting
firebase deploy --only hosting
```

Your app will be live at: `https://YOUR_PROJECT_ID.web.app`

---

## Troubleshooting

### Issue: "Auth domain not configured"
- Make sure you've added your domain to Firebase Authentication > Settings > Authorized domains

### Issue: "Permission denied on Firestore"
- Verify that firestore.rules are deployed
- Check that you're signed in
- Ensure uid field is correctly set on documents

### Issue: "Google Sign-In fails"
- For web: Check that authDomain is correct
- For macOS: Verify OAuth client ID in Google Cloud Console
- Ensure Google Sign-In is enabled in Firebase Console

### Issue: "No Firebase App"
- Make sure Firebase.initializeApp() is called before runApp()
- Verify all Firebase configuration values are correct

---

## Next Steps

1. Customize the design to your preference
2. Add more currency options
3. Create backup/export functionality
4. Add charts for trends over time
5. Set up automated monthly reports

---

## Security Reminders

- Never commit Firebase API keys to public repositories
- Use environment variables for sensitive data
- Regularly review Firestore security rules
- Enable 2FA on your Google account
- Monitor Firebase Console for unusual activity

---

Good luck with your personal finance tracking! 🚀
