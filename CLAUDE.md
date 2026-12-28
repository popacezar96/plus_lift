# Plus Lift

Gym log app built with Flutter. The user logs weight and reps for each exercise,
and the app suggests the load for the next session based on best e1RM
(estimated one-rep max).

## Product rules

- v1 is an offline gym log: exercises added by hand, gym sessions, and all data
  stored on the device. Load suggestions come after v1, so don't build them yet.
- Never delete old sessions automatically.
- Base the suggested load on the last 5 sessions of each exercise.
- Not decided yet, ask before choosing: e1RM formula, progression rule.
- State management may move from `ChangeNotifier` to Riverpod in the future.

## Platform

- Android is the only target for now. iOS may come later.
- App ID: `dev.cezar.plus_lift`. Don't change it.

## Commands

- `flutter analyze`: check for errors and lint problems
- `flutter test`: run the tests
- `dart format lib test`: format the code

After changing Dart code, run all three and report any failures.

## Scope

- Work freely in `lib/` and `test/`.
- Ask before editing `pubspec.yaml`, `android/` or `ios/`, and before adding a
  package. Say what the package is for.
- Never commit or push. The user does both.
- Never read or edit signing keys or secrets (`key.properties`, `*.jks`,
  `*.keystore`, `.env`).
- Do only what was asked. Suggest extra changes instead of making them.

## Keeping the README current

- When a change affects the app's structure, workflow, or roadmap, update
  `README.md` in the same task. Skip it for changes that don't affect these.

## Where to save notes

- This file is committed, so others may read it. Only put project rules and
  commands here.
- Put anything personal about the user in `CLAUDE.local.md`, which git ignores.
- If unsure which file fits, ask first.
