# Chingu app

Flutter app for Chingu, built from the MVP design handoff (16 screens and the
character animations). Same structure as the Merai app: MobX + get_it +
go_router, `lib/config` per environment, `features/<name>/{data,store,view}`.

## Run it on the Mac

```bash
git clone https://github.com/amar-r9/chingu-app.git
cd chingu-app
flutter pub get
flutter run                      # staging API (dev)
flutter run -t lib/main_local.dart   # the copy on the PC via Tailscale
```

Built and tested with Flutter 3.38.5 / Dart 3.10. Newer stable versions work too.

The Web and iOS Google client IDs are already set. Android still needs its
OAuth client (package + SHA-1, below) before sign-in works there.

## Google sign-in setup (one time)

The app and the backend use the app ID **com.meraiapp.chingu** on both
platforms. In Google Cloud (signed in as amar@meraiapp.com), under
APIs & Services → Credentials, create three OAuth client IDs:

1. **Web application**: no settings needed. This is the "server client ID":
   Google puts it in the ID token, and the backend checks it.
2. **iOS**: bundle ID `com.meraiapp.chingu`.
3. **Android**: package `com.meraiapp.chingu` and the SHA-1 of the signing key.
   For the debug key on the Mac:
   `keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android`

Then put them in the app:

- `lib/config/environment.dart` → `GoogleClientIds.server` = the Web client ID,
  `GoogleClientIds.ios` = the iOS client ID. (Or pass
  `--dart-define=GOOGLE_SERVER_CLIENT_ID=... --dart-define=GOOGLE_IOS_CLIENT_ID=...`.)
- `ios/Flutter/GoogleSignIn.xcconfig` → `GOOGLE_REVERSED_CLIENT_ID` = the iOS
  client ID reversed, e.g. `com.googleusercontent.apps.1234-abcd`.

The Android client needs no code change; Google matches it by package + SHA-1.
The backend also needs the same client IDs (it returns `GOOGLE_SIGN_IN_OFF`
until they are set).

## What's where

| Screen | Code | Backend |
|---|---|---|
| Sign in with Google | `features/auth/view/sign_in_page.dart` | `POST /chingu/auth/google`, refresh, logout |
| 01 Welcome | `features/onboarding/view/welcome_page.dart` | none |
| 02 Interests | `features/onboarding/view/interests_page.dart` | none (picks stay in the session) |
| 03 Memory choice | `features/onboarding/view/memory_choice_page.dart` | `POST /chingu/memories` only if the toggle is on |
| 04 First chat | `features/onboarding/view/first_chat_page.dart` | none |
| 05 Chat home + live chat | `features/chat/view/chat_page.dart` | conversations, streamed messages (SSE) |
| 08 Memory consent | `features/chat/view/memory_proposal_card.dart` | `approve` / `DELETE` on the Yes / No buttons only |
| 16 Memories | `features/memories/view/memories_page.dart` | `GET/PATCH/DELETE /chingu/memories` |
| Settings | `features/settings/view/settings_page.dart` | forget all, delete data, sign out, delete account |
| 06, 07, 09–15 | `features/preview/view/preview_screen_page.dart` | none: sample content |

Screens 06, 07 and 09–15 need movie lookups, calendar and grocery handoff,
which the backend doesn't have in phase 0. They are built natively with the
spec's sample copy and reachable from Settings → "Preview upcoming screens"
(hidden in the prod config). In the live chat, Chingu answers those requests
in text.

### Consent rules the app keeps

- Interests are saved only if "Remember my interests" is on and the user
  taps Continue. Otherwise they go with each message as `sessionInterests`.
- A memory proposal is saved only when the user taps "Yes, remember".
- Nothing is booked, ordered or connected from the app.

### Animations

`core/animation/chingu_sprite.dart` plays the PNG sprite sheets from the
handover (2x sheets in `assets/chingu/`) with the frame timings from each
`animation.json` (`core/animation/chingu_animation.dart`). The header keeps a
fixed 72 × 72 frame. Reduced-motion shows a static pose.

| Animation | When |
|---|---|
| welcome wave | screen 01, once, holds the last frame |
| idle blink | chat visible |
| thinking | waiting for a reply (stops on the first words) |
| interests selected | each new pick on screen 02 |
| preference acknowledged | a reply that asks to remember something |
| memory saved | after a memory save succeeds |
| permission connected | screen 11 preview |

## Development

```bash
dart run build_runner build --delete-conflicting-outputs --force-jit   # after editing a MobX store
flutter analyze
flutter test                     # unit tests and flows against a fake backend
SCREENSHOTS=1 flutter test test/screenshots_test.dart --update-goldens   # PNG of every screen in test/screenshots/
```

API details: `D:\Chingu\backend\docs\FLUTTER_API.md` (base URL, envelope,
error codes, streaming, memories).
