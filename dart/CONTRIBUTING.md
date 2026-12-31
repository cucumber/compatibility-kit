# Contributing to Cucumber Compatibility Kit for Dart

Read the repository root [CONTRIBUTING.md](../CONTRIBUTING.md) before making a
change.

## Setup

Install the supported [Dart SDK](https://dart.dev/get-dart) and
[Node.js](https://nodejs.org/). Fetch the dependencies and copy the samples
from this directory:

```sh
dart pub get
npm --prefix ../devkit ci
npm --prefix ../devkit run copy-to:dart
```

Repeat the last command after changing the [samples](../devkit/samples).

## Verification

Run these commands from the `dart/` directory before opening a pull request:

```sh
dart format --output=none --set-exit-if-changed .
dart analyze --fatal-infos
dart test
dart pub publish --dry-run
```
