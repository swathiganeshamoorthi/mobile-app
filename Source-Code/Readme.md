# CharitySync

CharitySync is a Flutter app starter for discovering community causes, saving
projects, and recording donation pledges. Its responsive blue-and-white
home dashboard presents causes in a mobile list or a wider-screen grid. The
donation form saves pledge details to Firestore but does not process payments.

## Project structure

```text
.vscode/              Recommended extensions and Flutter launch config
lib/
  app/                 App setup, navigation shell, and theme
  core/                Shared utilities and reusable widgets
  features/
    causes/            Cause model, sample data, cause card
    donations/         Donation pledges, Firestore history, and form
    expenses/          Admin expense entry and Firestore expense history
    projects/          Donation projects, admin creation, and summaries
      data/             Firebase project repository
      domain/           Project repository contract
      presentation/     Public project browsing and admin form
    home/              Home screen and category filtering
    auth/              Firebase sign-in, registration, and user profiles
    onboarding/        Welcome splash screen
    profile/           Firebase-backed personal details and sign-out
    saved/             Saved causes screen
  main.dart            Application entry point
test/
  app/                 App shell and cross-screen widget tests
```

Open the `Source-Code/` directory in VS Code to work on the Flutter project.
The app entry point is `lib/main.dart`; feature code lives under
`lib/features/`, while shared app setup lives under `lib/app/` and `lib/core/`.

## Run locally

Install the Flutter SDK and Firebase CLI. Create or select a Firebase project,
then from this directory run:

```shell
flutter create .
firebase login
dart pub global activate flutterfire_cli
flutterfire configure
flutter pub get
firebase use --add
firebase deploy --only firestore:rules,firestore:indexes
flutter run
```

`flutter create .` generates the Android, iOS, and other platform runner folders
for platforms enabled in your Flutter installation. The app itself uses only
Flutter's built-in widgets and icons.

In the Firebase Console, enable **Authentication → Email/Password** and create a
Cloud Firestore database. `flutterfire configure` connects the generated mobile
platforms to your Firebase project. The app uses Firebase Authentication for
sign-in and account creation, and stores each user's name and phone number in
`users/{uid}`. `firestore.rules` restricts profile access to its signed-in owner,
publishes administrator-created projects in the `projects` collection, and
restricts project creation to administrators. Donation pledges are saved in
`donations` with the signed-in user as owner; only that user can read their
pledges. Administrators can read all pledge records for project financial
summaries; other signed-in users can read only their own pledges. The Firestore
index sorts personal pledge history by date. Administrators can record project
expenses, review expense history, and view combined pledged and expense totals
by project. Expense records are restricted to administrators and cannot be
modified or deleted from the app. Deploy the rules and index before using
registration, project administration, expenses, the donation form, donation
history, or project summaries.

Project creation requires the Firebase custom claim `admin: true`. Assign the
claim only from a trusted server or administrator environment using the Firebase
Admin SDK; never grant it from the mobile app. For example, in a trusted Node.js
Admin SDK environment:

```javascript
await getAuth().setCustomUserClaims(uid, { admin: true });
```

After granting the claim, have the administrator sign out and back in so Firebase
refreshes the ID token. Firestore rules independently enforce the admin claim for
project creation; regular signed-in users cannot create or modify projects.

Run the widget tests with:

```shell
flutter test
```
