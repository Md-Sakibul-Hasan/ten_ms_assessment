# Screenshot and recording checklist

The required assets are **not** committed because this workspace had no Android
or iOS device/emulator available (`flutter emulators` reported none and `adb`
was unavailable). Use this checklist on a machine with a phone connected.

## One-time setup

```bash
flutter devices
flutter run -d <device-id>
```

Create an output folder:

```powershell
New-Item -ItemType Directory -Force -Path screenshots | Out-Null
```

Take screenshots with Flutter:

```bash
flutter screenshot --out screenshots/notice-loading.png
```

If `flutter screenshot` is not supported by the device, use the phone's hardware
screenshot shortcut and copy the image into `screenshots/`. For Android over
ADB:

```bash
adb shell screencap -p /sdcard/notice-loading.png
adb pull /sdcard/notice-loading.png screenshots/notice-loading.png
```

## Required captures

| # | File | State / action |
| --- | --- | --- |
| 1 | `01-loading.png` | Cold start; capture the shimmer skeleton within 5 seconds. |
| 2 | `02-list.png` | Loaded list; show the Unread chip badge and unread/read styling. |
| 3 | `03-expanded.png` | Tap an unread notice; card is expanded and `New` is gone. |
| 4 | `04-unread-empty.png` | Mark all read, switch to Unread, capture "You're all caught up". |
| 5 | `05-save-rollback.png` | Debug menu: **Fail next save**; open an unread notice; capture rollback snackbar. |
| 6 | `06-error.png` | Debug menu: **Fail next load & reload**; wait 5 seconds; capture the error state. |
| 7 | `07-empty.png` | Temporarily set `assets/mock/notices.json` to `{ "notices": [] }`, hot-restart, capture empty state, then revert. |

The debug menu is the bug icon in the app bar. It is available in debug builds
only. "Fail next save" is one-shot; tap Retry after the rollback to prove the
second attempt succeeds.

## 30-second recording

Use an Android device if possible:

```bash
adb shell screenrecord --time-limit 30 /sdcard/notice-demo.mp4
adb pull /sdcard/notice-demo.mp4 screenshots/notice-demo.mp4
```

Suggested sequence:

1. Start on the loading skeleton (2-3 seconds).
2. Scroll the loaded list, showing the unread badge.
3. Switch filters: All, Unread, Exams, Classes, General.
4. Open an unread notice and scroll its expanded body.
5. Trigger **Fail next save**, open another unread notice, show the rollback
   snackbar, then tap Retry.
6. Tap **Mark all read** and show the unread empty state.
7. Trigger **Fail next load & reload**, show the error state, and tap Retry.

Keep each action readable; the recording is meant to prove the states and the
rollback, not to rush through every notice.
