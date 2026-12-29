# Tasky

A simple and focused task management app built with Flutter to help users organize their daily tasks, track progress, and manage their personal productivity.

## Screenshots

| Onboarding | Sign In | Home |
|:---:|:---:|:---:|
| <img src="assets/screenshots/onboarding.png" alt="Onboarding" width="240"> | <img src="assets/screenshots/sign_in.png" alt="Sign In" width="240"> | <img src="assets/screenshots/home.png" alt="Home" width="240"> |

| Tasks | Profile |
|:---:|:---:|
| <img src="assets/screenshots/tasks.png" alt="Tasks" width="240"> | <img src="assets/screenshots/profile.png" alt="Profile" width="240"> |

## Features

- Onboarding experience for new users.
- Create, edit, delete, and restore tasks.
- Mark tasks as completed or pending.
- Highlight important tasks.
- Add due dates and specific times.
- Repeat tasks daily, weekly, monthly, or on a custom schedule.
- Get reminders through local notifications.
- Search, filter, and sort tasks.
- Organize tasks by due date.
- Track task progress through statistics.
- Manage personal profile and avatar.
- Customize app appearance with Light, Dark, or System themes.
- Switch between Arabic and English.
- Use the app offline as a guest, with no account needed.
- Create an account to sync tasks and profile across devices (optional).
- Reset a forgotten password with a code sent by email.
- Sign out on all devices, or delete the account and its data from the app.

## Tech Stack

- **Flutter** & **Dart**
- **Provider** – State management
- **Clean Architecture** – Project architecture
- **SQLite (sqflite)** – Local database
- **SharedPreferences** – Local settings and onboarding state
- **Supabase** – Authentication, cloud sync, and avatar storage
- **Flutter Secure Storage** – Encrypted storage for the sign-in session
- **Flutter Local Notifications** – Task reminders
- **UUID** – Unique task identifiers
- **Flutter ScreenUtil** – Responsive UI
- **Flutter SVG** – SVG assets
- **Image Picker** – Profile image selection

## Architecture

Tasky follows Clean Architecture to separate responsibilities and keep the code organized, maintainable, and easier to extend.

```text
lib/
├── app/
│   └── di/
│       └── app_dependencies.dart
│
├── core/
│   ├── constants/
│   ├── enums/
│   ├── errors/
│   ├── extensions/
│   ├── services/
│   ├── theme/
│   ├── utils/
│   └── validators/
│
├── data/
│   ├── constants/
│   ├── datasources/
│   │   ├── local/
│   │   └── remote/
│   ├── models/
│   ├── repositories/
│   └── services/
│
├── domain/
│   ├── entities/
│   ├── repositories/
│   └── usecases/
│       ├── auth/
│       ├── notifications/
│       ├── onboarding/
│       ├── profile/
│       ├── settings/
│       ├── sync/
│       └── tasks/
│
├── l10n/
│
└── presentation/
    ├── app/
    ├── controllers/
    ├── formatters/
    ├── screens/
    │   ├── about/
    │   ├── auth/
    │   ├── home/
    │   ├── main/
    │   ├── notifications/
    │   ├── onboarding/
    │   ├── privacy/
    │   ├── profile/
    │   ├── repeat/
    │   ├── settings/
    │   ├── splash/
    │   ├── sync/
    │   ├── tasks/
    │   └── welcome/
    └── widgets/
```

### Layer Responsibilities

- **Core:** Shared utilities, constants, themes, enums, validation, and error handling.
- **Data:** Local and remote data sources, models, database operations, and repository implementations.
- **Domain:** Business entities, repository contracts, and use cases.
- **Presentation:** Screens, widgets, controllers, and UI state management.
- **App:** Dependency injection and application setup.
- **L10n:** Arabic and English translations.

## Data Storage

Tasky works offline first: data is stored on the device. When a signed-in user turns on sync, their tasks, profile, and avatar are also stored in Supabase.

| Data | On the device | In the cloud (with sync) |
|---|---|---|
| Tasks | SQLite | Supabase database |
| User Profile | SQLite | Supabase database |
| Profile Avatar | Local file storage | Supabase private storage |
| Sign-in Session | Secure storage | – |
| App Settings | SharedPreferences | – |
| Onboarding Status | SharedPreferences | – |

Each account can only access its own data.

## Getting Started

### Prerequisites

- Flutter SDK
- Dart SDK
- Android Studio or VS Code

### Installation

1. Clone the repository:

```bash
git clone https://github.com/Mh06a/taskyApp.git
```

2. Navigate to the project directory:

```bash
cd taskyApp
```

3. Install dependencies:

```bash
flutter pub get
```

4. Run the application:

```bash
flutter run
```

## Project Status

Version 3.0.0, currently in testing. Tasky is a personal project built to practice Flutter development, application architecture, state management, local storage, cloud sync, and UI development.

## Author

**Mansour Hussein**

- GitHub: [Mh06a](https://github.com/Mh06a)
