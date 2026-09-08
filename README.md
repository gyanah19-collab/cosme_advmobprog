# cosme_longexam

Flutter Long Exam application using DummyJSON.

## Features

- Splash screen with persistent login session.
- DummyJSON API authentication for existing API users.
- Local Sign Up and Sign In using SharedPreferences.
- Profile posts loaded by user ID.
- Settings with saved dark-mode preference and Sign Out.
- Comments loaded per post and comments can be added.
- Clickable post Like button.

## Run

```bash
flutter clean
flutter pub get
flutter run
```

## Authentication note

DummyJSON is a mock API and does not persist users created by this application. New accounts are therefore stored locally with SharedPreferences. Existing DummyJSON users can still authenticate through the API.
