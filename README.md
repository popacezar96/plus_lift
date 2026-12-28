# Plus Lift

An offline gym log for Android, built with Flutter. Record the weight and reps
for each exercise and keep a history of your gym sessions. All data is stored on
your device.

**Status:** early development. The features below are planned, not built yet.

## Basic structure

- **Exercise**: a movement you add by hand, such as "Bench press".
- **Session**: one gym visit, made up of the exercises you did.
- **Set**: the weight and reps logged for an exercise in a session.

## Roadmap

### v1: gym logger

- [ ] Add exercises by hand
- [ ] Create a gym session and add exercises to it
- [ ] Log weight and reps for each set
- [ ] View past sessions
- [ ] Store all data on the device, with no internet connection needed

### After v1

- [ ] Suggest the load for the next session, based on recent sessions

## Development

Requires the [Flutter SDK](https://docs.flutter.dev/get-started/install).

```sh
flutter pub get   # install dependencies
flutter run       # run on a connected device or emulator
flutter analyze   # check for errors and lint problems
flutter test      # run the tests
```
