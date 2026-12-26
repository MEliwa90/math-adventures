# Math Adventures / مغامرات الحساب

Offline Arabic (Egyptian) and English maths app for children aged 3-10, built with Flutter.
No internet permission, no ads, no accounts.

This repository is the first trial build for the owner's Samsung phone (Android 10, arm64).

## What is in this build

- Welcome screen with language choice (Arabic default, English optional) and an age picker (3-10).
- Lesson map for the chosen age: the 48 real lesson titles from the content pack, unlocked/locked state,
  stars and per-band progress.
- Working lessons for every age band, using the pack's Egyptian Arabic explanations:
  an animated explanation drawn in Flutter (ten-frame, number bond, add, subtract, count scenes),
  then three practice questions with kind feedback and a retry, then the stars screen.
- Progress saved locally with shared_preferences: stars per lesson, minutes per day, language, age.
- Parent dashboard (read-only): stars, lessons done, minutes today and this week, a 7-day bar chart,
  and the list of completed lessons.
- Voice: the four ready clips from the voice pack play where they exist; every empty slot stays silent.

## Not in this build

- The 21 remaining voice lines (slots exist, files are empty).
- Video lessons (the pack ships scripts, not files; the explanation is drawn in Flutter instead).
- Parent PIN gate, play-time limits, rewards shop, multi-child profiles.
- Release signing: this APK is signed with the debug key, which is fine for sideloading but not for Play.

## Build

GitHub Actions builds the APK on every push to `main` (`.github/workflows/build-apk.yml`):

1. `flutter create` generates the Android host project for the installed Flutter version.
2. `tools/patch_manifest.py` sets the Arabic app label and strips the INTERNET permission.
3. `flutter build apk --release`.
4. The APK is uploaded as a workflow artifact and attached to the `v0.1.0-trial` release.

`source.zip` is only the bootstrap import for the first commit; it is removed after it is unpacked.

## Layout

```
lib/main.dart              app entry, theme, RTL/LTR switch
lib/screens/               welcome, map, lesson explanation, practice, result, parent
lib/widgets/common.dart    sky/hills, wooden signs, glossy buttons, ten-frame, number bond, confetti
lib/data/lessons_repository.dart   loads assets/data/lessons_ar_en.json
lib/data/questions.dart    builds three practice questions per lesson from its topic
lib/data/progress_store.dart       shared_preferences persistence
lib/data/voice.dart        plays the ready voice clips, silent on empty slots
assets/data/               lessons_ar_en.json, voice_map.json
assets/voice/ar/           the four ready clips
assets/images/             Milo poses cropped from the approved design
```
