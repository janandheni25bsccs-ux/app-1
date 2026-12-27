# CalendarCraft — Implementation Plan

## Goal (from Statement & Outcome)
**Statement:** A smart scheduling assistant that merges multiple calendars into one view, finds free slots for meetings, prevents double bookings and suggests ideal times based on user preferences. It blocks focus time automatically and shares a booking link so others can pick available slots.

**Outcome:** Users see all calendars in one view with no double bookings. Free-slot finding, automatic focus blocks and a booking link make scheduling effortless.

**MVP definition (this repo):** An offline-first Flutter app (Android + Web/Chrome) that demonstrates the full CalendarCraft experience using local persistence. "Calendars" are user-managed calendar sources (e.g., Work/Personal/Team) merged into one unified agenda; booking links are shareable in-app links/pages backed by local data (no external backend required for MVP).

## Screens (one line each)
1. **Onboarding / Preferences** — Set name, working hours, meeting duration defaults, focus-time preferences, and minimum buffer.
2. **Unified Calendar (Home/Dashboard)** — Merged day/week agenda from all enabled calendars with conflict warnings and quick actions.
3. **Find a Slot** — Pick attendees/calendars + duration; shows suggested free slots and prevents double-booking on confirm.
4. **Focus Blocks** — View/auto-generate focus blocks and manually add/edit/remove focus time.
5. **Booking Link** — Create/share a booking link (in-app share/copy) and preview the "public" booking page for selecting an available slot.
6. **Event Details / Editor** — Create or edit an event (title, calendar, time, attendees, notes) with conflict detection.
7. **Settings** — Manage calendar sources (add/toggle color/name), theme toggle, preferences, and demo-data reset.

## Bottom navigation items
- **Calendar** (Unified Calendar/Home)
- **Find Slot** (slot finder & suggestions)
- **Focus** (focus blocks)
- **Booking** (booking link & preview)
- **Settings** (sources/preferences)

(Event Details/Editor and Onboarding are pushed screens/modals, not bottom-nav tabs.)

## Data model (offline-first)
All data stored locally; no network required for core flows.

**Entities (Dart models, JSON-serializable):**
- `CalendarSource` — `id`, `name`, `colorHex`, `enabled`, `type` (work/personal/other).
- `Event` — `id`, `calendarId`, `title`, `start`, `end`, `location`, `notes`, `attendees` (list of names/emails), `isFocusBlock` (bool), `createdAt`.
- `UserPreferences` — `displayName`, `workdayStart`, `workdayEnd`, `preferredMeetingMinutes`, `bufferMinutes`, `focusBlockMinutesPerDay`, `focusPreferredWindow` (am/pm/any), `themeMode`.
- `BookingLink` — `id`, `slug`, `title`, `durationMinutes`, `availableWindowStart/End`, `isActive`, `createdAt`.
- `BookingRequest` (local demo) — `id`, `bookingLinkId`, `requesterName`, `slotStart`, `slotEnd`, `status`.

**Relationships:** `CalendarSource 1..* Event`; `BookingLink 1..* BookingRequest`.

**Conflict rule (double-booking prevention):** A slot is invalid if it overlaps any existing non-cancelled event in any enabled calendar (including focus blocks). Overlap check: `start < other.end && end > other.start`.

**Free-slot algorithm (local):**
1. Collect busy intervals from enabled calendars within selected date range + working hours.
2. Merge/sort intervals; subtract from working-hour windows.
3. Filter slots by duration + buffer; rank by preferences (earlier/later, proximity to focus window, least fragmentation).
4. Auto-suggest top 3 slots; block confirmation when conflict exists.

**Focus-block auto-generation:** For each weekday, reserve preferred window (or first available gap) for `focusBlockMinutesPerDay` if no conflict; mark as `isFocusBlock=true`.

## Local persistence approach (offline-first)
- **Primary:** `shared_preferences` for small settings + `localstorage`/JSON file abstraction is avoided for web portability; use **`hive` (Hive CE) / `hive_flutter`** boxes for structured local data (`calendars`, `events`, `preferences`, `booking_links`, `bookings`) OR a single JSON store via `shared_preferences` for simplicity.
- **Chosen for MVP (simple, web+android friendly):** `shared_preferences` storing JSON-encoded lists/maps for each collection + a small `StorageService` abstraction. This keeps dependencies light and works on Chrome and Android.
- **Seed data:** On first launch, load demo calendars/events so the merged view is immediately visible; flag `isSeeded`.
- **Repository layer:** `CalendarRepository` / `BookingRepository` expose CRUD + query methods; UI uses providers/notifiers (no direct storage calls from widgets).

## Theme (Material 3, light + dark)
- **Material 3** (`useMaterial3: true`) with a seed color (`teal`/`indigo` brand palette for CalendarCraft).
- **Light + dark** themes via `ThemeMode` persisted in preferences; toggle in Settings.
- Consistent components: `NavigationBar`, `Card`, `FilledButton`, `OutlinedButton`, `TimePickerDialog`, `DatePickerDialog`, `SnackBar` for conflict warnings.
- Accessible contrast, clear conflict color (red/amber) vs focus color (blue) vs calendar source colors.
- Responsive layout for Chrome (max-width content, adaptive padding).

## Folder-by-folder file structure for `lib/`
```
lib/
  main.dart                         # App entry, ProviderScope/ChangeNotifier wiring, MaterialApp
  app.dart                          # MaterialApp.router / MaterialApp config, theme mode wiring
  core/
    theme/
      app_theme.dart                # Material 3 light/dark ThemeData
    constants/
      app_constants.dart            # spacing, keys, default values
    utils/
      date_time_utils.dart          # formatting, overlap/merge helpers
      slot_finder.dart              # free-slot + suggestion algorithm
      id_utils.dart                 # id/slug generation
  models/
    calendar_source.dart
    event.dart
    user_preferences.dart
    booking_link.dart
    booking_request.dart
  services/
    storage_service.dart            # shared_preferences JSON persistence
    seed_data_service.dart          # first-run demo data
  repositories/
    calendar_repository.dart        # calendars + events CRUD/query/conflict checks
    booking_repository.dart         # booking links/requests
    preferences_repository.dart     # user prefs/theme
  state/
    app_state.dart                  # ChangeNotifier(s)/providers for app-wide state
  screens/
    onboarding/
      onboarding_screen.dart
    home/
      unified_calendar_screen.dart
    find_slot/
      find_slot_screen.dart
    focus/
      focus_blocks_screen.dart
    booking/
      booking_link_screen.dart
      booking_preview_screen.dart
    event/
      event_editor_screen.dart
    settings/
      settings_screen.dart
  widgets/
    calendar/
      event_card.dart
      agenda_timeline.dart
      calendar_filter_chips.dart
    common/
      app_empty_state.dart
      section_header.dart
      conflict_banner.dart
  navigation/
    app_router.dart                 # route names / Router config / bottom-nav shell
```

(Tests under `test/` for slot finder + conflict detection + model serialization.)

## Milestones M1–M6 (each a working, commit-ready increment)

| Milestone | What it delivers (commit-ready increment) | Screenshot produced | Verification |
|---|---|---|---|
| **M1 — Scaffold & runnable app shell** | Create Flutter project in `Source-Code/` (`flutter create`), rename to CalendarCraft, add base dependencies, Material 3 light/dark theme, bottom-nav shell with placeholder screens, app runs on Chrome. | `01-shell-home.png` (running app shell on Chrome) | `flutter pub get`, `flutter analyze`, `flutter test`, `flutter run -d chrome --web-port=8080` |
| **M2 — Data layer & unified calendar view** | Models, storage service, seed demo data (multiple calendars), repository, merged agenda/day view showing all calendars with source colors and no-double-booking conflict indicators. | `02-unified-calendar.png` (merged calendars with events/conflict indicator) | `flutter analyze`, `flutter test` (model + overlap tests) |
| **M3 — Event editor & double-booking prevention** | Event details/editor screen, create/edit/delete events, conflict detection on save (block/warn), calendar filter toggles reflected in unified view. | `03-event-editor-conflict.png` (editor showing conflict prevention) | `flutter analyze`, `flutter test` (conflict detection tests) |
| **M4 — Free-slot finder & smart suggestions** | Find-a-slot screen: duration/calendar selection, free-slot computation from merged busy intervals, preference-based top suggestions, one-tap booking that respects no-double-booking rule. | `04-find-slot.png` (suggested free slots) | `flutter analyze`, `flutter test` (slot-finder tests) |
| **M5 — Focus blocks (auto) & preferences** | Preferences/onboarding flow, auto-generate focus blocks based on preferences, focus blocks screen (view/add/remove), focus blocks included in conflict checks. | `05-focus-blocks.png` (focus blocks on calendar) | `flutter analyze`, `flutter test` (focus generation tests) |
| **M6 — Booking link & polish** | Booking-link creation/share/copy, in-app booking preview page that picks available slots only, settings screen (theme toggle, calendar management, reset demo data), final polish/readme notes. | `06-booking-link.png` (booking link + slot picker preview) | `flutter analyze`, `flutter test`, web run smoke check |

## Which milestone produces which screenshot
- M1 → `assets/screenshots/01-shell-home.png`
- M2 → `assets/screenshots/02-unified-calendar.png`
- M3 → `assets/screenshots/03-event-editor-conflict.png`
- M4 → `assets/screenshots/04-find-slot.png`
- M5 → `assets/screenshots/05-focus-blocks.png`
- M6 → `assets/screenshots/06-booking-link.png`

(Additional screenshots may be added if useful; numbering stays in order.)

## Verification at each milestone
- **Every milestone:** `flutter pub get` (when deps change), `flutter analyze` (must be clean or only justified warnings documented), `flutter test` (unit/widget tests added per milestone).
- **UI milestones (M1–M6):** run on Chrome (`flutter run -d chrome --web-port=8080`), capture screenshot per rule.
- **M6 final:** confirm `flutter build web` or Chrome run works; Android build attempted only if Android SDK/device available (report if not).

## Risks / open questions
- **Flutter/ADB not installed on this machine (audit):** `flutter` and `adb` are missing on PATH. I cannot run/scaffold/build until Flutter is available. I will report blockers and continue with file-level work where possible; commands will be shown with real output when attempted.
- **No `origin` remote configured:** standing rule requires push to origin at each checkpoint — pushes will fail until a remote is provided. I will commit locally when approved and report the push blocker honestly.
- **Nested repo structure:** working inside `test-application 1/` (confirmed). Root workspace also has a `.git`; I must avoid committing from the wrong root.
- **"Booking link" in offline MVP:** no backend; link will be an in-app shareable route/slug and a booking preview screen that enforces availability locally. This satisfies the demo outcome but is not a public internet URL.
- **Calendar merge source:** real Google/Outlook sync is out of scope for offline MVP; we model multiple calendar sources locally and merge them (this matches "merges multiple calendars into one view" in-app).
- **Web persistence:** `shared_preferences` on web uses localStorage; acceptable for MVP but not durable storage.
- **Time zones/DST:** MVP uses local device time; document limitation.
- **Chrome screenshot automation:** depends on Chrome being focused/maximized and PowerShell UI access; if capture fails, I will record "screenshot not captured".

## Commit / workflow notes
- Work happens in `test-application 1/` (project root for this task).
- Do not write app code before STEP 2 approval.
- Each checkpoint: list changed files, propose commit message, wait for reply. On "yes"/custom message, use commit agent skill (`commit-progression-changelog-builder`) for primary commit + separate changelog commit, then push to origin (will report blocker if no remote).
- Never commit secrets or `android/local.properties`. Never force-push. Never invent results/screenshots/logs.
