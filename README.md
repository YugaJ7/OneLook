<p align="center">
  <img src="docs/images/cover.png" alt="OneLook, your health in one look: the intro, the home screen and the weekly analysis on three phones">
</p>

<h1 align="center">OneLook</h1>

<p align="center">
  <strong>A wellness app that reminds you to drink, move and take your medication,<br>
  and shows what changed in your health from week to week.</strong>
</p>

<p align="center">
  <a href="https://github.com/YugaJ7/OneLook/releases/latest"><img src="https://img.shields.io/badge/Download-latest_APK-585CE5?labelColor=0F2851&logo=android&logoColor=white" alt="Download the latest APK"></a>
  <img src="https://img.shields.io/badge/Android-8.0%2B-585CE5?labelColor=0F2851" alt="Android 8.0 or newer">
  <img src="https://img.shields.io/badge/Flutter-3.47%2B-585CE5?labelColor=0F2851&logo=flutter&logoColor=white" alt="Flutter 3.47 or newer">
  <img src="https://img.shields.io/badge/Firebase-Auth_and_Firestore-585CE5?labelColor=0F2851&logo=firebase&logoColor=white" alt="Firebase Authentication and Cloud Firestore">
</p>

<p align="center">
  <a href="#features">Features</a> ·
  <a href="#download">Download</a> ·
  <a href="#getting-started">Getting started</a> ·
  <a href="#architecture">Architecture</a> ·
  <a href="docs/PRIVACY.md">Privacy</a>
</p>

OneLook puts water, supplements, medication, workouts and goals into one to-do list. It reminds you when something is due, stays quiet once it's done, and turns the data from your phone or watch into a short weekly summary. It's made for students and working professionals who want to keep a steady routine without juggling several apps.

## Screenshots

<div align="center">

| <img src="docs/images/home.png" width="180" alt="Home screen with health stats and today's to-do list"> | <img src="docs/images/supplement.png" width="180" alt="Form for adding a supplement or medication"> | <img src="docs/images/activity.png" width="180" alt="Form for adding an activity on chosen weekdays"> | <img src="docs/images/hydration.png" width="180" alt="Hydration screen with today's drinks and progress"> |
| :---: | :---: | :---: | :---: |
| **Home** | **Supplements** | **Activities** | **Hydration** |
| <img src="docs/images/breathing.png" width="180" alt="Breath training with a timer and breathing cue"> | <img src="docs/images/progress.png" width="180" alt="Progress tab with weekly charts"> | <img src="docs/images/analysis.png" width="180" alt="Weekly analysis in plain words"> | <img src="docs/images/heart.png" width="180" alt="Heart rate details with chart and tips"> |
| **Breath training** | **Progress** | **Weekly analysis** | **Heart rate** |

<sub>Names and figures are sample data.</sub>

</div>

## Features

**Reminders**

- Hydration, supplements, medication and fitness, for every day, chosen weekdays or an exact time
- Ten minutes before something is due and, if it's still open, half an hour after
- Water reminders are left out while you're ahead of your goal
- Separate notification channels for water, doses, activities and goals, so you decide what may interrupt you

**Tracking**

- Eight activities with a timer that keeps the right time in the background, progress and a calorie estimate
- Guided breath training with sound and vibration cues
- One tap for a glass of water, one tap for a dose
- Daily, weekly and monthly goals for steps, calories and exercise

**Health insights**

- Steps, distance, active calories, sleep, water, heart rate, breath rate, blood pressure and body temperature from Health Connect
- A weekly analysis in plain words that compares this week with the one before
- Weekly charts, and readings you can log by hand, including ECG results
- Weekly reports as a PDF or by e-mail

**Your data**

- Syncs between your phones and keeps working offline
- No ads and no analytics

## Download

1. Download the APK from the [latest release](https://github.com/YugaJ7/OneLook/releases/latest) on your Android phone.
2. Open it. The first time, Android asks you to allow installs from your browser or file manager.
3. Sign up with your e-mail address.

You need Android 8.0 or newer. Health data needs Android 9 or newer and Health Connect, which is part of Android from version 14. On older versions, install it [from Google Play](https://play.google.com/store/apps/details?id=com.google.android.apps.healthdata). Any watch or app that shares its data with Health Connect works.

> [!NOTE]
> OneLook gives general information, not medical advice. Talk to a doctor about your health.

## Built with

| Area | Packages |
| --- | --- |
| App | [Flutter](https://flutter.dev) and Dart |
| State, navigation and dependencies | [GetX](https://pub.dev/packages/get) |
| Accounts and data | [firebase_auth](https://pub.dev/packages/firebase_auth), [cloud_firestore](https://pub.dev/packages/cloud_firestore) |
| Reminders | [flutter_local_notifications](https://pub.dev/packages/flutter_local_notifications), [timezone](https://pub.dev/packages/timezone) |
| Health data | [health](https://pub.dev/packages/health) |
| Reports | [pdf](https://pub.dev/packages/pdf), [share_plus](https://pub.dev/packages/share_plus) |

## Architecture

```mermaid
flowchart TB
    screens["Screens"] <--> controllers["Controllers"]
    health["Health Connect"] --> controllers
    controllers <--> repositories["Repositories"]
    controllers --> plan["Reminder plan"]
    repositories <--> firebase[("Firebase")]
    plan --> phone["Notifications"]
```

`TrackerController` keeps the signed-in user's data up to date for every screen. Whenever something changes, `ReminderController` asks `ReminderPlanner` for all reminders of the next two weeks and replaces what the phone had scheduled. That's why ticking off a dose also removes the reminder for it. At most 200 reminders are scheduled at a time, and supplements and medication get the first half of the places.

Reminder planning, goal progress and the weekly analysis are plain Dart classes that don't touch the UI, Firebase or the phone, which keeps them easy to test. Firestore, Health Connect and notifications sit behind small interfaces, so the tests replace them with in-memory versions.

```
lib/
├── binding/         Dependency setup
├── components/      Design system, charts, tiles and form fields
├── constants/       Colours and links
├── controllers/     State and actions, by feature
├── data/
│   ├── models/      Activities, supplements, goals, readings and more
│   ├── repository/  Firebase Authentication and Firestore
│   ├── services/    Notifications and health data
│   └── utils/       Reminder planning, progress and weekly analysis
├── routes/          Named routes, by feature
└── screens/         Screens, by feature
```

<details>
<summary>How the data is stored in Firestore</summary>

```
users/{uid}                      Name and e-mail address
├── activities/{id}              Planned activities
├── sessions/{id}                Finished exercises
├── supplements/{id}             Supplements and medication, with the doses taken
├── goals/{id}                   Step, calorie and exercise goals
├── hydration/plan               Daily goal, glass size and reminder hours
├── water/{id}                   Drinks
├── readings/{id}                Health readings logged by hand
└── settings/notifications       Notification settings
```

</details>

## Getting started

### Prerequisites

- [Flutter](https://docs.flutter.dev/get-started/install) 3.47 or newer
- Android SDK 37 and JDK 17 or newer
- An Android phone or emulator with Android 8.0 or newer
- The [Firebase CLI](https://firebase.google.com/docs/cli) and a Firebase project; the free plan is enough

### Setup

1. Get the code and the packages:

   ```sh
   git clone https://github.com/YugaJ7/OneLook.git
   cd OneLook
   flutter pub get
   ```

2. Create a project in the [Firebase console](https://console.firebase.google.com). Turn on **Email/Password** sign-in under Authentication and create a Cloud Firestore database.

3. Connect the app to your project:

   ```sh
   firebase login
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```

   Answer **no** when it offers to reuse the values in `firebase.json`, then choose your project and Android. This replaces `lib/firebase_options.dart` and `android/app/google-services.json`.

4. Publish these rules under Firestore → Rules, so that people can only reach their own data:

   ```
   rules_version = '2';
   service cloud.firestore {
     match /databases/{database}/documents {
       match /users/{userId}/{document=**} {
         allow read, write: if request.auth != null && request.auth.uid == userId;
       }
     }
   }
   ```

5. Start the app:

   ```sh
   flutter run
   ```

> [!IMPORTANT]
> The Firebase files in this repository belong to the published app. Use your own project for development, and leave your files out of pull requests.

### Test and build

```sh
flutter test                      # Unit, controller and widget tests
flutter analyze --no-fatal-infos  # Static analysis
flutter build apk --release       # build/app/outputs/flutter-apk/app-release.apk
```

More than 200 tests cover the planning rules, the controllers and the screens. They need neither a phone nor a Firebase project. The screens are also checked on phone sizes from 320 × 568 to 430 × 932, and with large text.

Release builds are signed with the debug key until you add [your own signing key](https://docs.flutter.dev/deployment/android#sign-the-app).

## Permissions and privacy

| Permission | Used for |
| --- | --- |
| Notifications | Showing reminders |
| Alarms & reminders | Reminders that come at the minute; without it, Android may delay them |
| Run at startup | Scheduling the reminders again after a restart |
| Health Connect, read only | Goals, charts and the weekly analysis |
| Internet | Your account and sync |

Data from Health Connect is analysed on your phone. Only the steps and breath rate measured during an exercise are saved with it. The [privacy page](docs/PRIVACY.md) has the details.

## Status

Version 1.0.0 is the first full release, made for Android phones. Good to know:

- **iOS:** the code is there, including Apple Health, but it hasn't been built or tested on an iPhone yet.
- **Sign-in:** e-mail and password only. Google and Facebook sign-in aren't available.
- **Tablets:** the layout is designed for phones.

## Contributing

Ideas, bug reports and pull requests are welcome. For a larger change, please [open an issue](https://github.com/YugaJ7/OneLook/issues) first. Run the tests and the analyzer before you open a pull request.

## Credits

The design is inspired by the minimalistic work of [Weronika Kołodziej-Teszbir](https://dribbble.com/weronika-kolodziej). The typeface is Noto Sans, under the [SIL Open Font License](assets/fonts/OFL.txt).

## Author

Built and maintained by [Yuga Jaiswal](https://github.com/YugaJ7). For questions and feedback, open an issue or get in touch on [LinkedIn](https://linkedin.com/in/yuga-jaiswal).
