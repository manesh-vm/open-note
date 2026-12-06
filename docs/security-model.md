# Security model

Open Note is a **capability-URL** app: whoever knows a note's name can read and change it. There are no accounts. This page says what that means, what the backend enforces, and what it cannot.

## What is protected

| Threat | Mitigation |
| --- | --- |
| Someone lists or scrapes all notes | Firestore rules allow `get` of a single document only. `list` is denied. |
| Someone deletes notes | `delete` is denied for everyone. |
| Writing junk or extra data | Writes must contain exactly `noteId`, `content` and `updatedOn`; `noteId` must equal the document id; `updatedOn` must be the server time; `content` must be a string. |
| Filling the database | Content is capped at 100,000 characters in the app and 400,000 in the rules (the rules count worst-case multi-byte text). |
| Hammering one note | At most one write per second per note (`request.time > resource.data.updatedOn + 1s`). |
| Bots using the API directly | Clients must be signed in anonymously and pass Firebase App Check (reCAPTCHA v3) once enforcement is turned on in the console. |
| Odd or hostile note names | Names are 3-64 characters of `a-z`, `0-9`, `-`, `_`, checked in the app, the router and the rules. |
| Leaking who edited | No IP address or user id is stored. The old IP field and the IP lookup service were removed. |
| Script injection | A Content-Security-Policy limits scripts and connections to the app and Firebase and Google endpoints. The referrer policy is `no-referrer`. |
| Reusing the Firebase web API key | The key is public by design; restrict it to the site's domain and the Firebase APIs in Google Cloud. |

The rules are tested in the emulator ([`test_rules/`](../test_rules/rules.test.mjs)) and run in CI.

## What it does not protect

- **Anyone with the address can read and edit a note.** The app says so in the welcome page's sheets and behind the note page's info button.
- **Names you choose are guessable.** "meeting" is easy to find. The "random name" button uses a cryptographically secure generator and 12 characters (about 4.7 x 10^18 possibilities), which is not practical to guess.
- **Notes do not expire.** Automatic deletion needs a Firestore TTL policy, which needs the paid Blaze plan, so it is not used. Delete old notes in the Firebase console.
- **Notes are not end-to-end encrypted.** They are encrypted in transit and at rest by Firebase, but Firebase and the project owner can read them.
- **Anonymous sign-in can be scripted** by someone determined. App Check enforcement, the rate limit and the size cap bound the damage; they do not remove it.

## Deliberate non-goals

Accounts, per-note passwords, end-to-end encryption and attachments. They would change what the app is: a zero-friction scratchpad.

## One-time console settings

These cannot be set from code. See [deployment.md](deployment.md).

1. Enable Anonymous sign-in.
2. Enforce App Check for Cloud Firestore and Authentication.
3. Restrict the browser API key to the site's domain and the Firebase APIs.
4. Deploy `firestore.rules`.
