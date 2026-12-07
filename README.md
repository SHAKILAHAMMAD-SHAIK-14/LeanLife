# LeanLife – AI-Powered Wellness & Fitness App

**LeanLife** is an iOS wellness and fitness application built using SwiftUI. It helps users manage their nutrition, workouts, hydration, weight progress, and daily habits in one place, with support from an AI-powered fitness coach.

## 🚀 Features

- **Dashboard:** Track daily activity, calorie goals, and wellness progress.
- **Nutrition Tracking:** Monitor daily calorie intake and nutritional information.
- **Workout Tracking:** Manage workouts and monitor fitness activities.
- **Progress Tracking:** Follow weight changes and fitness progress.
- **AI Fitness Coach:** Get personalized wellness and fitness guidance.
- **Hydration Tracking:** Monitor daily water intake.
- **Habit Management:** Build and maintain healthy daily habits.
- **Privacy-Focused Design:** Local-first data storage with optional cloud synchronization.

## 🛠️ Technologies Used

| Technology | Purpose |
|---|---|
| Swift | Core programming language |
| SwiftUI | User interface development |
| Observation | State management |
| Firebase Authentication | User authentication |
| Cloud Firestore | Cloud data synchronization |
| Firebase Storage | Cloud file storage |
| Firebase Cloud Functions | Backend services |
| Gemini AI | AI-powered coaching |
| HealthKit | Health and fitness data integration |

*Some integrations are optional or part of the development roadmap.*

## 📱 App Modules

1. Today – Daily wellness dashboard.
2. Nutrition – Food and calorie tracking.
3. Workouts – Workout management.
4. Progress – Weight and fitness analytics.
5. AI Coach – Personalized fitness guidance.

## 📂 Project Structure

```text
LeanLife/
│
├── LeanLife/
│   ├── App/
│   ├── Models/
│   ├── Views/
│   ├── Services/
│   ├── Components/
│   ├── Assets.xcassets/
│   └── LeanLifeApp.swift
│
├── backend/
│   └── firebase/
│
├── LeanLife.xcodeproj
│
├── .gitignore
└── README.md
```

*The structure above is illustrative; your actual Xcode project may differ.*

## ⚙️ Installation & Setup

### Requirements

- macOS
- Xcode
- Swift
- An Apple Developer account for device deployment where required

### Steps

1. Clone this repository:

```bash
git clone https://github.com/YOUR-USERNAME/LeanLife.git
```

2. Open the project folder.

3. Open `LeanLife.xcodeproj` in Xcode.

4. Configure the required project settings and dependencies.

5. Configure Firebase if you want to use the cloud features.

6. Select an iPhone simulator or connected iPhone.

7. Click **Run (▶)** in Xcode.

## 🔥 Firebase Configuration

If you enable Firebase services:

1. Create a Firebase project.
2. Register your iOS application.
3. Add the required Firebase configuration file.
4. Configure Firebase Authentication and Firestore.
5. Configure Cloud Functions and required environment secrets for AI coaching.
6. Deploy the required backend services.

**Security:** Never commit private API keys, service-account credentials, or other secrets to GitHub.

## 🎯 Future Enhancements

- Apple Watch companion application.
- Apple Health and HealthKit integration.
- Global food database and barcode scanning.
- International language support.
- Advanced fitness analytics.
- Improved AI-powered nutrition recommendations.
- Smart workout tracking and reminders.

## 👨‍💻 Developer

Developed as a personal iOS application project using Swift and SwiftUI.

## 📄 License

This project is currently available for educational and portfolio purposes. Add a formal open-source license if you intend to permit reuse or redistribution.

---

**LeanLife – Build Healthy Habits. Track Your Progress. Live Better.**
