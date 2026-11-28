# Russian–Uzbek — Language Learning App

A Flutter mobile application designed to help Uzbek-speaking users learn Russian through structured lessons, vocabulary practice, and interactive exercises.

The project focuses on a modular architecture, multilingual support, and a consistent learning experience across Android and iOS.

## Features

- **Structured lessons** — educational content organized into thematic sections.
- **Vocabulary practice** — learning Russian words and expressions through interactive exercises.
- **Knowledge testing** — dedicated test flows for practicing learned material.
- **Custom collections** — screens for creating personal learning collections.
- **Text-to-Speech** — functionality for spoken language content.
- **Multilingual interface** — Russian, English, and Uzbek localizations.
- **Application settings** — local persistence of user preferences.
- **Notifications** — notification service integration.

| Home                      | Lesson                       | Practice                    | Practice 2                   |
| ------------------------- | ---------------------------- | --------------------------- | ---------------------------- |
| ![](screenshots/home.png) | ![](screenshots/lessons.png) | ![](screenshots/lesson.png) | ![](screenshots/lesson2.png) |

## Tech Stack

| Category         | Technologies                                        |
| ---------------- | --------------------------------------------------- |
| Framework        | Flutter, Dart                                       |
| State management | Riverpod                                            |
| Architecture     | Layered architecture, Repository Pattern, Use Cases |
| Localization     | Flutter localization, ARB                           |
| Local storage    | Shared Preferences                                  |
| Platform support | Android, iOS                                        |

## Architecture

The application separates business logic, data access, and UI components into distinct layers.

```text
lib/
├── core/
│   ├── services/
│   └── theme/
├── data/
│   ├── datasources/
│   └── repositories/
├── domain/
│   ├── entities/
│   ├── repositories/
│   └── usecases/
├── presentation/
│   └── providers/
├── screens/
├── models/
├── l10n/
└── main.dart
```

**Domain layer** defines repository contracts, entities, and application use cases.

**Data layer** provides repository implementations and local data sources.

**Presentation layer** handles application state and interaction with the user interface.

**Core layer** contains shared services such as notifications, text-to-speech, and theming.

## Getting Started

### Requirements

- Flutter SDK
- Dart SDK
- Android Studio or Xcode
- Android emulator or physical device / iOS simulator

### Installation

Clone the repository:

```bash
git clone https://github.com/Rekill04/Russ_uzbk.git
cd Russ_uzbk
```

Install dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run
```

Build an Android APK:

```bash
flutter build apk --debug
```

Release builds require a locally configured Android signing key. Signing credentials are intentionally excluded from version control.

## Testing

The project contains Flutter test infrastructure.

Run tests using:

```bash
flutter test
```

## Project Status

Personal Flutter project focused on language-learning features and mobile application architecture.

## License

No open-source license has been specified. All rights are reserved unless a license is added.
