# Contributing

Thanks for helping with Recipedia. Issues labelled `good first issue` and `help wanted` are open to everyone. Comment on one before you start so work is not duplicated.

## Setup

Flutter app (Flutter with Dart 3.8 or newer):

```sh
mkdir -p assets/backend/credentials
touch assets/backend/credentials/.env
flutter pub get
flutter run
```

Web site:

```sh
cd webapp
npm install
npm run dev
```

## Before you open a pull request

Run the same checks CI runs.

```sh
flutter analyze --no-fatal-infos
flutter test
cd webapp && npm run lint && npm run build
```

## Pull requests

- Keep each pull request small and focused on one change.
- Link the issue it closes.
- Add or update tests when behavior changes.
- Follow the style of the surrounding code.
