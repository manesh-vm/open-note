# Deployment

The site is a static Flutter web build on GitHub Pages at <https://note.weyem.in>, backed by the Firebase project `open-note-792d9`.

## Release

```bash
git tag v1.2.0 && git push origin v1.2.0
```

[`deploy.yaml`](../.github/workflows/deploy.yaml) then checks formatting, analyzes, runs the tests, builds with `--base-href /` and publishes to GitHub Pages. It can also be started by hand from the Actions tab.

## One-time setup

### GitHub

1. **Settings > Pages > Source:** GitHub Actions.
2. **Settings > Pages > Custom domain:** `note.weyem.in`, and enable *Enforce HTTPS*. DNS needs a `note` CNAME record pointing to `manesh-vm.github.io`.
3. **Settings > Environments > github-pages:** allow deployments from the tag pattern `v*`.
4. **Settings > Secrets and variables > Actions:** add the secret `RECAPTCHA_SITE_KEY_OPEN_NOTE` (the reCAPTCHA v3 *site* key).

### Firebase and Google Cloud

1. Enable **Anonymous** sign-in (Authentication).
2. Create a reCAPTCHA v3 key for `note.weyem.in`, then register it under **App Check > Apps** with its *secret* key. Enforce App Check for Cloud Firestore and Authentication once the new build is live.
3. Add `note.weyem.in` to **Authentication > Settings > Authorized domains**.
4. Restrict the browser API key (Google Cloud > Credentials) to the HTTP referrer `note.weyem.in/*` and the APIs the app uses.
5. Deploy the rules:

```bash
firebase deploy --only firestore:rules --project open-note-792d9
```

## Local development

`tool/run_local.sh` runs everything against the Firebase emulators. See the README.
