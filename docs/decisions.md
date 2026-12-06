# Design decisions

Short records of the choices that shaped the project.

## Cloud Firestore for storage and realtime updates

**Why:** document snapshots give realtime sync with no server code, and security rules can enforce the data shape and limits. **Trade-off:** reads and writes are metered, so abuse protection (App Check, rate limit, size cap) matters.

## Three-way merge with `diff_match_patch`

**Why:** plain last-write-wins loses text when two devices type close together. Replaying `base -> remote` onto the local text keeps both edits in the common case. **Trade-off:** it is a text merge, not a CRDT; overlapping edits in the exact same spot can still produce odd results. For a scratchpad this is the right amount of machinery.

## Ignore the echo of our own writes

Firestore delivers a local snapshot (`hasPendingWrites`) before the server confirms a write. Merging it would replay our own edit onto text that already contains it, so the controller ignores those snapshots.

## `provider` and `ChangeNotifier`

**Why:** the state is one small object per page. `provider` is enough, easy to read, and makes the repository injectable for tests. A larger solution would add ceremony without benefit.

## Repository interface

The sync logic never imports Firestore. Tests run it against an in-memory fake, including failure and offline cases.

## No expiry, no Blaze plan

Automatic deletion (Firestore TTL) requires billing. The project stays on the free plan, so notes do not expire. The size cap and rate limit bound storage growth, and the limitation is documented.

## URL is the secret

Zero-friction sharing was the goal, so notes are addressed by name. The security model page lists what that allows and what the backend still enforces.

## GitHub Pages with a version tag

A static Flutter web build needs no server. Deploying on a tag makes releases deliberate, and the same checks as CI run first.

## Bundled Inter font, conditional imports for browser APIs

The font is bundled so the UI looks the same everywhere and no font request leaves the page. Browser-only helpers (`package:web`) sit behind conditional exports so the app logic compiles and is tested on the Dart VM.
