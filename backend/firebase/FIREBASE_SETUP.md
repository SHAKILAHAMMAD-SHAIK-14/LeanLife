# LeanLife Firebase & Xcode Setup Guide

The LeanLife iOS app runs immediately in secure on-device persistence mode and automatically enables cloud sync, remote auth, push notifications, and Cloud Functions AI Coaching once you connect your Firebase project.

## 1. Create a Firebase Project
1. Open the [Firebase Console](https://console.firebase.google.com/) and create a project (e.g., **LeanLife**).
2. Add an **iOS app** with Bundle ID `com.practical.app` (or update `PRODUCT_BUNDLE_IDENTIFIER` in Xcode to match).
3. Download `GoogleService-Info.plist` and drag it into `app/app/` inside Xcode (ensure **Copy items if needed** and target **app** are checked).

## 2. Add Swift Package Dependencies in Xcode
In Xcode: **File → Add Package Dependencies...**
1. Add `https://github.com/firebase/firebase-ios-sdk` and select:
   - `FirebaseCore`
   - `FirebaseAuth`
   - `FirebaseFirestore`
   - `FirebaseStorage`
   - `FirebaseFunctions`
   - `FirebaseMessaging`
2. (Optional for Google Sign-In) Add `https://github.com/google/GoogleSignIn-iOS` (`GoogleSignIn`, `GoogleSignInSwift`) and add the `REVERSED_CLIENT_ID` from `GoogleService-Info.plist` under **Target → Info → URL Types**.

## 3. Enable Xcode Capabilities & Firebase Auth Providers
1. In Xcode **Target → Signing & Capabilities**:
   - Add **Sign in with Apple**.
   - Add **Push Notifications** and **Background Modes → Remote notifications** (for FCM).
2. In Firebase Console → **Authentication → Sign-in method**:
   - Enable **Email/Password**.
   - Enable **Apple** (and **Google** if configured).

## 4. Deploy Security Rules & AI Coach Cloud Function
From `backend/firebase/`:
```bash
firebase login
firebase init # Select Firestore, Storage, Functions (existing files are already prepared)
firebase functions:secrets:set GEMINI_API_KEY
firebase deploy --only firestore:rules,storage,functions
```
Never place `GEMINI_API_KEY` or service account credentials inside the iOS app bundle.
