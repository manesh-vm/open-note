# open-note

Text sharing web app: copy text between browser tabs and devices. Open `/<note-name>` on any device and what you type appears everywhere that note is open. Anyone with the note URL can read and write it, so do not put sensitive data in it.

Built with Flutter (web), Firebase Anonymous Auth, App Check (reCAPTCHA v3) and Cloud Firestore.

## Local development

Run against the local Firebase emulators (needs the Firebase CLI and Java):

```bash
firebase emulators:start --only firestore,auth --project open-note-792d9
flutter run -d chrome --dart-define=USE_EMULATOR=true
```

The CSP in `web/index.html` blocks `localhost:8080` and `localhost:9099`; to try the emulator in a browser, temporarily add them to `connect-src` (do not commit that).

```bash
flutter analyze
flutter test
```

## Firestore rules

Rules live in `firestore.rules`. Deploy them with:

```bash
firebase deploy --only firestore:rules --project open-note-792d9
```

## Deployment

`.github/workflows/deploy.yaml` builds and publishes to GitHub Pages when a tag matching `v*` is pushed (or via "Run workflow").

One-time setup:
1. Repo Settings > Pages > Source: **GitHub Actions**.
2. Repo Settings > Pages > Custom domain: `note.weyem.in`, and enable Enforce HTTPS. DNS: a `note` CNAME record pointing to `manesh-vm.github.io`.
3. Repo Settings > Secrets and variables > Actions: add secret `RECAPTCHA_SITE_KEY_OPEN_NOTE` (the reCAPTCHA v3 site key).
4. In Firebase: enable Anonymous sign-in and enforce App Check for Firestore and Auth; add `note.weyem.in` to the authorized domains.

Release:

```bash
git tag v1.0.0 && git push origin v1.0.0
```
