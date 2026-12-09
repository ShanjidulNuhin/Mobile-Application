# StudentHub — Mobile Application

A cross-platform Flutter mobile productivity app for university students to manage tasks, weekly class timetables, academic profile details, and app preferences offline.

Repository: https://github.com/ShanjidulNuhin/Mobile-Application

## Features

- **Home Dashboard:** Daily overview with task statistics, today's scheduled classes, interactive task preview, and a daily summary sheet.
- **Tasks:** Create, edit, complete, filter (`All`, `Pending`, `Done`), set optional due dates, and delete tasks with Undo support.
- **Timetable:** Weekly schedule organized by weekday (`Mon`–`Sun`) with start/end time pickers, room locations, editing, and deletion.
- **Profile & Education:** Editable student profile (`Name`, `Role/Subtitle`) and academic details (`University`, `Department`, `Student ID`, `Current Semester`).
- **Settings:** Persistent Dark Mode toggle and daily reminder preference stored locally via `SharedPreferences`.

## Project Structure

```text
studenthub/
├── lib/
│   ├── main.dart
│   ├── models/
│   │   ├── student_class_schedule.dart
│   │   ├── student_profile.dart
│   │   └── student_task.dart
│   ├── screens/
│   │   ├── dashboard_screen.dart
│   │   ├── education_screen.dart
│   │   ├── profile_screen.dart
│   │   ├── settings_screen.dart
│   │   ├── tasks_screen.dart
│   │   └── timetable_screen.dart
│   ├── services/
│   │   └── student_hub_store.dart
│   └── widgets/
│       └── summary_card.dart
├── test/
│   └── widget_test.dart
└── pubspec.yaml
```

## How to Run

### Prerequisites
1. Install the [Flutter SDK](https://docs.flutter.dev/get-started/install) and ensure `flutter` is added to your system `PATH`.
2. Install [Android Studio](https://developer.android.com/studio) (with Android SDK & an Android Emulator) or connect a physical Android device with USB Debugging enabled.
3. Verify your setup:
   ```bash
   flutter doctor
   ```

### Run the App
```bash
cd studenthub
flutter pub get
flutter run
```

### Run Static Analysis & Tests
```bash
cd studenthub
flutter analyze
flutter test
```

### Build Android APK
```bash
cd studenthub
flutter build apk --release
```
