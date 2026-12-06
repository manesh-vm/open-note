# Changelog

All notable changes to this project are documented here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Changed
- Redesigned UI: minimal, editor-first layout with a floating toolbar, new welcome page, bottom sheets on mobile, new icons.
- Restructured the code into data, domain, application and presentation layers; state is managed with `provider`.
- The merge keeps the caret in the right place when another device edits the note.
- Inter is bundled instead of loaded at runtime.

### Added
- Unit, widget and browser tests, Firestore rules tests, and a CI workflow.
- Documentation: architecture, security model, decisions, deployment.
- Download the note as a `.txt` file.

### Security
- Firestore rules: get-only access, exact schema, size and rate limits, anonymous auth required.
- Removed IP address collection.

## [1.0.0]

- First public version: shared notes by name, saved to Firestore.
