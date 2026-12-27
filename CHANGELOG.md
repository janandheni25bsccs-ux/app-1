# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [8b0995e] - 2026-12-27 15:21:14 IST

- **Progression**: `1cbe9f1` --> `8b0995e`
- **Old Commit Hash**: `1cbe9f1`
- **New Commit Hash**: `8b0995e`
- **Timestamp (IST)**: `2026-12-27 15:21:14 IST`
- **Commit Message**: `build(release): add CalendarCraft 1.0.0 APK and AAB`

### Progression Summary
Added the CalendarCraft 1.0.0 release binaries to apk/: CalendarCraft-1.0.0.apk (52,386,021 bytes / 49.96 MiB) and CalendarCraft-1.0.0.aab (51,799,458 bytes / 49.40 MiB).
Published on the user's explicit request, built from the committed M1-M6 Flutter app (package com.example.calendarcraft, version 1.0.0+1).
No source changes in this commit; the release build still uses the generated debug signing config.

### Keylogger Report
Ran setup/keylogger/Windows/check.ps1: BUILT no, RUNNING no, LOGGING no.
klog.exe was not compiled and no .log files exist in setup/keylogger/Windows/logs/.
No keylogger capture was available to compare against this commit; status is recorded exactly as reported by check.ps1.

---

## [1acff4d] - 2026-12-27 13:35:41 IST

- **Progression**: `050b375` --> `1acff4d`
- **Old Commit Hash**: `050b375`
- **New Commit Hash**: `1acff4d`
- **Timestamp (IST)**: `2026-12-27 13:35:41 IST`
- **Commit Message**: `feat(app): complete CalendarCraft M1-M6 with release builds and screenshots`

### Progression Summary
Added CalendarCraft, an offline-first Flutter scheduling app with seven destinations: Dashboard, My Calendars, Schedule Meeting, Availability, Focus Time, Booking Links and Settings.
Implemented M1-M6: merged calendars with conflict detection, ranked free-slot finder, double-booking prevention, automatic focus blocks with preferences, shareable booking links with a public booking page, and settings.
Added 8 test files (24 tests) and 6 development screenshots in assets/screenshots/; flutter analyze is clean and all tests pass.
Built the release web bundle served at localhost:8080 and release APK (49.96 MiB) and AAB (49.40 MiB) into apk/, left untracked as instructed.

### Keylogger Report
Ran setup/keylogger/Windows/check.ps1: BUILT no, RUNNING no, LOGGING no.
klog.exe was not compiled and no .log files exist in setup/keylogger/Windows/logs/.
No keylogger capture was available to compare against this commit; status is recorded exactly as reported by check.ps1.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
