# Open Note

Copy text between your devices, instantly. Open a note by name on any device and whatever you type shows up everywhere that note is open. No sign-up.

[![CI](https://github.com/manesh-vm/open-note/actions/workflows/ci.yaml/badge.svg)](https://github.com/manesh-vm/open-note/actions/workflows/ci.yaml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
![Flutter](https://img.shields.io/badge/Flutter-web-02569B?logo=flutter)
![Firebase](https://img.shields.io/badge/Firebase-Firestore-FFCA28?logo=firebase&logoColor=black)

**Live: [note.weyem.in](https://note.weyem.in)**

<p align="center">
  <img src="docs/images/note-dark.png" width="49%" alt="A note open in dark mode, with the floating toolbar at the bottom">
  <img src="docs/images/note-light.png" width="49%" alt="The same note in light mode">
</p>

<p align="center">
  <img src="docs/images/welcome-dark.png" width="49%" alt="Welcome page in dark mode">
  <img src="docs/images/note-mobile-dark.png" width="19%" alt="A note on a phone">
</p>

## Features

- **Live sync across devices.** Edits are saved a few seconds after you stop typing and appear on every other open copy of the note.
- **Conflict-free merging.** If two devices edit at once, changes are merged into what you are typing instead of overwriting it, and your caret stays where it was.
- **Share in one tap.** Copy the link or scan a QR code to open the note on a phone.
- **Download as `.txt`**, copy all text, light and dark themes, responsive layout.
- **Honest sync status.** The toolbar shows Saved, Saving or Not saved, with a one-tap retry.
- **Private by design.** No accounts, no analytics, and no IP addresses are stored.

## How it works

```mermaid
flowchart LR
    A[Browser tab A] -- edit, 3 s debounce --> F[(Cloud Firestore<br/>notes/&lt;name&gt;)]
    F -- realtime snapshot --> B[Browser tab B]
    B -- three-way merge into local text --> B
```

The app talks to Firestore through a small `NotesRepository` interface. A `NoteSyncController` (a `ChangeNotifier` exposed with `provider`) owns the editor text, the debounce, the save state and the merge, so widgets stay thin. See [docs/architecture.md](docs/architecture.md).

## Tech stack

| Area | Choice |
| --- | --- |
| UI | Flutter (web), Material 3, bundled Inter font |
| State | `provider` + `ChangeNotifier` |
| Routing | `go_router` with canonical, validated note URLs |
| Backend | Cloud Firestore, Firebase Anonymous Auth, Firebase App Check (reCAPTCHA v3) |
| Merge | `diff_match_patch` three-way merge with caret mapping |
| Quality | Unit, widget and browser tests; Firestore rules tests in the emulator; GitHub Actions CI |
| Hosting | GitHub Pages, deployed from a version tag |

## Security

Anyone with a note's address can read and edit it, so the app says so and asks people not to store anything sensitive. Around that model the backend is locked down: notes can only be fetched by exact name (no listing, no deleting), writes must match an exact schema, size and rate limits apply, and clients must be signed in anonymously and pass App Check. Details and honest limits are in [docs/security-model.md](docs/security-model.md). To report a problem see [SECURITY.md](SECURITY.md).

## Getting started

You need the [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.38 or newer), plus Node.js, Java and the [Firebase CLI](https://firebase.google.com/docs/cli) for the emulators.

```bash
flutter pub get
tool/run_local.sh        # starts the Firebase emulators and runs the app on Chrome
```

`tool/run_local.sh` uses the Firebase **emulators**, so nothing touches production data. It also temporarily lets the page talk to localhost and restores `web/index.html` when you stop it.

```bash
flutter analyze
flutter test                                     # unit and widget tests
flutter test --platform chrome test/download_test.dart
tool/test_rules.sh                               # Firestore rules, in the emulator
```

## Project structure

```text
lib/
  core/                 bootstrap (Firebase, App Check, auth), router, theme and design tokens
  features/
    notes/
      data/             Note model, NotesRepository, Firestore implementation
      domain/           note-name rules, text merger (pure Dart)
      application/      NoteSyncController
      presentation/     note page, editor, floating toolbar, share sheet
    welcome/            welcome page and info sheets
  shared/               clipboard, download, adaptive sheet, app config
test/                   unit, widget and browser tests (with a fake repository)
test_rules/             Firestore security rules tests
tool/                   local run, rules test and icon scripts
docs/                   architecture, security model, decisions
```

## Deployment

Pushing a tag such as `v1.2.0` runs [`deploy.yaml`](.github/workflows/deploy.yaml): format check, analyze, tests, release build, then publish to GitHub Pages. One-time setup (Pages source, custom domain, the reCAPTCHA secret, Firebase console settings) is described in [docs/deployment.md](docs/deployment.md).

## Documentation

- [Architecture](docs/architecture.md)
- [Security model](docs/security-model.md)
- [Design decisions](docs/decisions.md)
- [Deployment](docs/deployment.md)
- [Changelog](CHANGELOG.md)

## License

[MIT](LICENSE) © Manesh Mohanan. The Inter font is included under the [SIL Open Font License](assets/fonts/OFL.txt).
