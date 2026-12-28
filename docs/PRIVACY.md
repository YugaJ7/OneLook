# Privacy

This page describes what the OneLook app stores and where.

## What is stored

- **Account:** your name and e-mail address, and a sign-in managed by Firebase Authentication. The app never sees or stores your password itself.
- **What you enter:** activities, supplements and medication, goals, finished exercises, your hydration plan and drinks, and the health readings you log.
- **Notification settings:** so that they are the same on all your phones.

This data is kept in Google Cloud Firestore. The database rules only let you read and change your own data. Copies are kept on your phone so the app works offline.

## Data from your phone or watch

If you allow it, the app reads your steps, distance, active calories, sleep, water, heart rate, breath rate, blood pressure and body temperature from Health Connect (Android) or Apple Health (iOS). They are read to show and compare your progress. This happens on your phone, and they are not copied to the database. The steps and breath rate measured during an exercise are the exception: they are saved with that exercise.

You can withdraw access at any time in Health Connect or Apple Health.

## Kept only on your phone

- Scheduled reminders.
- Reports. A report leaves your phone only when you share it.

## Sharing

The app has no advertising and no analytics, and it doesn't sell data. Google processes the account and database as the provider of Firebase.

## Deleting data

You can delete activities, supplements and goals in the app. To have your account and everything in it deleted, open an issue at <https://github.com/YugaJ7/OneLook/issues>. Issues are public, so don't include personal details.

## Not medical advice

The app compares readings with typical ranges for healthy adults. It doesn't diagnose anything. Talk to a doctor about your health.
