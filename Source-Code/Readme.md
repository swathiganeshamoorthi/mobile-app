# CharitySync

CharitySync is a Flutter app starter for discovering community causes, saving
projects, and exploring a sample donation flow.

## Project structure

```text
.vscode/              Recommended extensions and Flutter launch config
lib/
  app/                 App setup, navigation shell, and theme
  core/                Shared utilities and reusable widgets
  features/
    causes/            Cause model, sample data, cause card, donation sheet
    explore/           Cause discovery screen
    home/              Home screen and category filtering
    auth/              Demo sign-in and account registration
    onboarding/        Welcome splash screen
    profile/           Profile screen
    saved/             Saved causes screen
  main.dart            Application entry point
test/
  app/                 App shell and cross-screen widget tests
```

Open the `Source-Code/` directory in VS Code to work on the Flutter project.
The app entry point is `lib/main.dart`; feature code lives under
`lib/features/`, while shared app setup lives under `lib/app/` and `lib/core/`.

## Run locally

Install the Flutter SDK, then from this directory run:

```shell
flutter create .
flutter pub get
flutter run
```

`flutter create .` generates the Android, iOS, and other platform runner folders
for platforms enabled in your Flutter installation. The app itself uses only
Flutter's built-in widgets and icons.

Run the widget tests with:

```shell
flutter test
```
