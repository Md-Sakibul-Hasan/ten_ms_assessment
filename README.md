# Notice Board - Flutter Assessment

A single-screen notices board built with Flutter. Students can browse bilingual
notices, filter them, open a notice in place, mark notices read optimistically,
and recover gracefully when a save fails.

The app uses a stateful Dio mock adapter, so no server, API keys, or network
connection are required.

## Features

- All, Unread, Exams, Classes, and General filters.
- Numeric unread count badge on the Unread filter, updated optimistically.
- Pull-to-refresh and a shimmer skeleton while the mock API responds.
- In-place expansion; there is no separate detail screen.
- Unread notices are bold and carry a `New` label; read notices fade back.
- Optimistic single read and mark-all-read with rollback and Retry snackbars.
- Read state persisted in SharedPreferences and restored after restart.
- Loading, empty, unread-empty, error, and save-rollback states.
- English and Bangla localization through easy_localization.
- Light and dark themes following the system mode.
- Attachment chips open their links; failures are handled with a snackbar.
- Debug-only failure menu for demonstrating error and rollback states.

## Run

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

The generated Riverpod/Freezed files are committed. The build_runner command is
only needed after changing annotated providers or models.

Quality gates:

```bash
flutter analyze
dart format --set-exit-if-changed lib test
flutter test
```

Current local status: `flutter analyze` is clean, formatting is clean, and all 5
automated tests pass.

## Mock API

The API is implemented by `MockNoticeApiAdapter`, a stateful `HttpClientAdapter`
wired into Dio. Data comes from `assets/mock/notices.json`.

| Method | Path | Response |
| --- | --- | --- |
| GET | `/notices` | `200 { server_time, notices: [...] }` |
| GET | `/notices?filter=unread` | `200 { server_time, notices: [...] }` with unread notices only |
| POST | `/notices/{id}/read` | `200 { id, is_read: true }` |
| POST | `/notices/read-all` | `200 { updated: <count> }` |

Delays:

- GET requests: 5 seconds, so the skeleton loading state remains visible.
- Save requests: 500 milliseconds, keeping optimistic updates responsive.

Read flags are kept in the mock adapter's memory for the session and persisted
locally under the `notices.read_ids` SharedPreferences key. The repository merges
persisted read ids over the server response, so read state survives a restart.

The data file contains 12 fictional bilingual notices across `classes`,
`general`, and `exams`, including two attachment links.

## Architecture

```text
lib/
  app/
    app.dart
    di/notices_di.dart
    router/app_router.dart
  core/
    constants/
    errors/
    localization/
    theme/
    utils/
  features/notices/
    data/
      datasources/       Dio and SharedPreferences implementations
      models/            Freezed wire models
      repositories/      Repository implementation
    domain/
      entities/          Freezed domain entity
      repositories/      Repository contract
    presentation/
      providers/         Riverpod controllers, filters, selectors
      screens/           NoticeBoardScreen
      utils/             Locale-aware notice accessors
      widgets/           Card, chips, skeleton, empty/error states
```

### Key decisions

- **Dio adapter at the transport boundary.** The rest of the data layer makes
  ordinary Dio calls and never knows the API is mocked. This keeps the mock
  realistic and easy to replace with a real backend.
- **Repository owns read-state merging.** Remote notice models are mapped to
  domain entities, then local read ids are merged in. Presentation only sees the
  domain contract.
- **Optimistic UI with rollback.** Opening an unread notice immediately updates
  the controller state. If the save fails, the controller restores the previous
  state and the screen shows a localized Retry snackbar. Mark all read uses the
  same snapshot-and-rollback pattern.
- **Double-tap protection.** Single reads use a pending-id set; mark-all uses a
  controller guard plus a screen-level in-flight flag.
- **Local filtering.** Filter chips never hit the API. Category filters are pure
  derivations of the current list.
- **One expanded notice at a time.** Expansion is a separate provider, which
  keeps the list interaction simple and avoids a detail route.
- **Localization and theming are first-class.** Visible strings come from
  `assets/translations/{en,bn}.json`; colors and spacing come from `AppColors`
  and `AppSpacing`. Bangla relative-time counts use Bangla digits.
- **Newest-first list.** The repository sorts notices by their sortable
  `published_at` value after loading.
- **Debug failure hooks are debug-only.** The bug menu is rendered only in debug
  builds and is not present in release builds.

## State verification

### Loading

Launch the app or hot-restart. The mock GET takes 5 seconds, so five shimmering
skeleton cards remain visible for the full delay.

### Empty

Temporarily replace the content of `assets/mock/notices.json` with:

```json
{ "notices": [] }
```

Hot-restart the app. The "No notices yet" empty state should appear. Revert the
JSON afterwards.

### Error

Run a debug build and tap the bug icon in the app bar. Choose **Fail next load &
reload**. The app reloads, shows the skeleton for 5 seconds, then displays the
error state. Tap **Retry**; the failure was a one-shot hook, so the second load
succeeds.

Note: toggling the device's internet connection does not affect this app because
the API is an in-memory mock. Use the debug menu instead.

### Save rollback

Tap the bug icon and choose **Fail next save**. Open an unread notice. The `New`
label disappears immediately, then the item returns to unread after the failed
save and a snackbar offers Retry. The Retry action performs a real save on the
second attempt. The same hook also demonstrates mark-all-read rollback.

### Other checks

- Unread badge: the Unread chip shows a numeric count that decreases as notices
  are opened and disappears at zero. Bangla locale uses Bangla digits.
- Persistence: mark a notice read, stop and relaunch the app; it remains read.
- Attachments: expand `n_008` or `n_011` and tap the attachment chip. The link
  opens externally; failures show a localized snackbar.
- Filters: All/Unread/Exams/Classes/General all filter locally.
- Pull to refresh: drag the list, empty state, or error state.

## Screenshots and recording

The required phone screenshots and 30-second recording are not committed here.
This environment has no Android/iOS emulator or device (`flutter emulators`
reports none and `adb` is unavailable), so I could not capture real phone images
without fabricating them.

Use `docs/SCREENSHOTS.md` as the capture checklist. Required captures:

1. Loading skeleton (first launch, within 5 seconds).
2. Populated list with the unread badge.
3. Unread filter empty state after mark all read.
4. Notice opened in place.
5. Save-failed rollback snackbar.
6. Error state after the debug load failure.
7. A 30-second recording covering scroll, filters, open, rollback, and retry.

## What was cut / future improvements

- Swipe-to-read/unread with undo was not implemented. The mock API contract does
  not include an unread endpoint, and adding it was out of scope for the core.
- Real phone screenshots and the screen recording are blocked by the unavailable
  device/emulator.
- There is no in-app theme toggle; light/dark follows the OS setting.
- No real backend, pagination, push notifications, or offline cache beyond read
  flags.
- Automated coverage currently focuses on repository persistence and optimistic
  rollback. A fuller suite would add widget/integration tests and golden tests
  for every visual state.
- The debug failure hooks are deliberately limited to debug builds.

## AI usage log

The prompts below are the prompts available in this workspace, in the order they
were used. Earlier parts of this session were compacted out of context; their
scope is summarized first rather than inventing exact wording.

### Earlier compacted-session prompts (summarized)

1. Implement relative time formatting for notice cards, with locale-aware output
   and reuse of the existing notice card.
2. Remove the test suite and test configuration from the project.

### Prompt 1

```text
What did we do so far?
```

### Prompt 2

```text
Continue if you have next steps, or stop and ask for clarification if you are unsure how to proceed.
```

### Prompt 3

```text
commit these changes
```

### Prompt 4

```text
This single file has the whole brief and the wireframe images. The starter data is in the Mock data section at the
end. Finishing the core well beats starting everything. Use AI tools as much as you like. You must be able to know about
every file and every design choice you submit.
Goal
A small notice board on a single screen. Students see notices, unread ones stand out, and tapping a notice opens it in
place and marks it read straight away. A failed save must roll back kindly.
Design direction
Mood: Calm, clear and scannable. Unread items are obvious at a glance and read items fade back.
Suggested palette: #0891B2 #E6F6FA #0F2530 #E5484D
Screens

1. Notices
2. Notice opened (in place)
3. Save failed (rollback)

States (every list or fetch screen needs these)

1. Loading State
Display skeleton placeholders.
Keep the Mock API call enabled with a 5-second delay.
Verify that skeleton loading remains visible during those 5 seconds.
2. Empty State
Comment out the Mock API response to trigger the empty state.
Verify that the empty-state UI appears correctly.
3. Error State
Display error message with a Retry action.
Turn off the internet connection to see this state.
Verify that the error state appears and Retry works after reconnecting.
Expected Result: All three states (Loading, Empty, and Error) should be properly implemented and visually verified.
UI/UX requirements for this project
Unread is obvious without colour alone
Tapping a notice opens it in place (the card expands to show the full text) and marks it read instantly. The unread badge
counts down at once.
A failed save rolls back kindly: the item becomes unread again and a snackbar offers Retry. No raw error.
Pull to refresh and skeletons. The Unread filter shows a friendly empty view ("You're all caught up").

Must have
Fetch notices through a repository from a mock API (the local JSON file, answered after 5sec delay). A Dio mock adapter is
a good way to do it, a plain fake class is fine too.
List with All / Unread filter chips and an unread count badge. Pull to refresh.
Optimistic mark-as-read (on open) and Mark all read, both with rollback if the mock save fails. Protect against double taps.
Tapping a notice expands it in place to show the full text. There is no separate detail screen. Read state survives an app
restart (local storage).
Bonus (optional)
Category filter chips.
Swipe to mark read or unread with undo.
Show an attachment chip when a notice has a link.
Data
Mock JSON with 12 notices in English and Bangla (category, time, read flag). There are no random errors: a small debug
switch makes the next load or save fail once, so you can show the error state and the rollback.
Stack and rules
Latest stable Flutter, Dart 3.
flutter_riverpod with riverpod_annotation codegen, go_router, dio, freezed.
Folders per feature: features/<name>/{data,domain,presentation} . Screens never import the data layer.
Bangla and English with easy_localization. No hard-coded user text.
Colours and spacing from the theme. Light and dark mode.
Mock data only. No real API keys.
Deliverables
Git repo with at least 3 meaningful commits.
flutter analyze clean, code formatted.
README: how to run, key decisions, what you cut, and what you would do with more time.
AI usage log in the README: All prompts in a file one by one.
Screenshots of every screen on one phone, plus a 30-second screen recording.
Mock API
You do not need a real server. Build a small fake API that answers after about half a second, so your loading state is visible.
Use a Dio mock adapter or a plain fake class, whichever you prefer.

Call Returns Notes
GET /notices 200 with { server_time, notices: [...] } All notices
GET /notices?filter=unread 200 with the same shape Only notices with is_read: false
POST /notices/{id}/read 200 with { id, is_read: true } Marks one notice as read
POST /notices/read-all 200 with { updated: <count> } Marks all notices as read

Keep the Read State
Keep the read flags in memory inside the mock API. After a successful read, the next GET returns the new state.
Also save the read flags in local storage, so they survive an app restart.
All data is fictional.

{
"notices": [
{
"id": "n_001",
"category": "classes",
"title_en": "Class rescheduled",
"title_bn": "ক্লা সে র সময় পরি বর্তন",
"body_en": "Tomorrow's Math class moves from 4 PM to 5 PM.",
"body_bn": "আগা মী কা লে র গণি ত ক্লা স বি কা ল ৪টা র বদলে ৫টা য় হবে ।",
"published_at": "09:45:00",
"is_read": false
},
{
"id": "n_002",
"category": "general",
"title_en": "Holiday notice",
"title_bn": "ছুটির বি জ্ঞপ্তি ",
"body_en": "Classes will be off on Monday for the national holiday.",
"body_bn": "জা তী য় ছুটির কা রণে সো মবা র ক্লা স বন্ধ থা কবে ।",
"published_at": "11:59:59",
"is_read": true
},
{
"id": "n_003",
"category": "exams",
"title_en": "Exam reminder",
"title_bn": "পরী ক্ষা র অনুস্মা রক",
"body_en": "Model Test 2 starts tomorrow at 10 AM. Be ready 10 minutes early.",
"body_bn": "মডে ল টে স্ট ২ আগা মী কা ল সকা ল ১০টা য় শুরু হবে । ১০ মি নি ট আগে প্রস্তুত থা কুন।",
"published_at": "16:00:01",
"is_read": false
},
{
"id": "n_004",
"category": "general",
"title_en": "App update available",
"title_bn": "অ্যা পে র নতুন সং স্করণ এসে ছে ",
"body_en": "Update the app to get the latest fixes and features.",
"body_bn": "সর্বশে ষ ফি ক্স ও ফি চা র পে তে অ্যা প আপডে ট করু ন।",
"published_at": "17:30:00",
"is_read": true
},
{
"id": "n_005",
"category": "classes",
"title_en": "Live class recording available",
"title_bn": "লা ইভ ক্লা সে র রে কর্ডিং পা ওয়া যাচ্ছে ",
"body_en": "Yesterday's English class recording is now available.",
"body_bn": "গতকা লে র ইং রে জি ক্লা সে র রে কর্ডিং এখন পা ওয়া যা চ্ছে ।",
"published_at": "19:00:00",
"is_read": true
}
]
} Please analyze the project and verify whether all the given requirements have been fully satisfied. Identify any missing, incomplete, or incorrectly implemented features, and provide a detailed assessment of the results.
```

### Prompt 5

```text
Add a numeric unread count badge (AppBar or Unread chip) bound to unreadCountProvider; it will count down immediately because the state is already optimistic.
2. Expose the debug failure hooks (debugFailNextLoad / debugFailNextSave) through a debug menu or long-press action, and document how to trigger loading, empty, error, and save-rollback states.
3. Replace the default README with run/codegen instructions, architecture and key decisions, what was cut, future improvements, state verification steps, and the complete AI prompt log.
4. Add screenshots for every state and a 30-second recording on a phone.
5. Fix the 2 analyzer infos and run dart format .; then commit or revert the pending filter-chip change.
6. Optional bonus work: add a General category filter, swipe read/unread with undo, make the attachment chip actionable, sort notices newest-first, and add regression tests for persistence and rollback.
```
