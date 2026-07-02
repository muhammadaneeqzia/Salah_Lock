# Adhan audio

## Your azan file

Place your recording here:

- **`azan.mp3`** — used everywhere (preview, notifications, all tone options)

After adding or replacing the file:

```bash
dart run tool/sync_adhan_android.dart
flutter run
```

This copies `azan.mp3` into `android/app/src/main/res/raw/` so prayer-time **notifications** play the same sound on Android.

## In the app

- **Profile → Notifications → Preview adhan** — plays `azan.mp3` via `audioplayers`
- **Scheduled adhan alerts** — use Android raw resource `azan` (same file)

Tone chips (Default / Classic / Short) all use the same `azan.mp3`; **Silent** vibrates only.
