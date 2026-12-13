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

## Google Calendar setup (one time)

Same Google Cloud project as the sign-in. No code change is needed.

1. APIs & Services → Library: enable **Google Calendar API**.
2. Google Auth Platform → Data Access: add the scope
   `https://www.googleapis.com/auth/calendar.events`.
3. Audience → Test users: add the Google accounts that will try it. Google must
   verify the app before anyone else can connect without a warning.

## Outlook calendar setup (one time)

In the Microsoft Entra admin center (entra.microsoft.com), signed in with the
Chingu Microsoft account: App registrations → New registration.

1. Name "Chingu". Supported accounts: **any organizational directory and
   personal Microsoft accounts**.
2. Authentication → Add a platform → **Mobile and desktop applications** →
   custom redirect URI `msauth.com.meraiapp.chingu://auth`.
3. API permissions → Microsoft Graph → Delegated: `User.Read`,
   `Calendars.ReadWrite`, `offline_access` (no admin consent needed).
4. Copy the **Application (client) ID** into
   `lib/config/environment.dart` → `MicrosoftClientIds.app` (or pass
   `--dart-define=MICROSOFT_CLIENT_ID=...`).

Until then the Outlook row says it isn't set up yet.

## What's where

| Screen | Code | Backend |
|---|---|---|
| Sign in with Google | `features/auth/view/sign_in_page.dart` | `POST /chingu/auth/google`, refresh, logout |
| 01 Welcome | `features/onboarding/view/welcome_page.dart` | none |
| 02 Interests | `features/onboarding/view/interests_page.dart` | none (picks stay in the session) |
| 03 Memory choice | `features/onboarding/view/memory_choice_page.dart` | `POST /chingu/memories` only if the toggle is on |
| 04 First chat | `features/onboarding/view/first_chat_page.dart` | none |
| 05 Chat home + live chat | `features/chat/view/chat_page.dart` | conversations, streamed messages (SSE), `GET /chingu/suggestions` |
| 08 "Remember this?" card | `features/chat/view/memory_proposal_card.dart` | `approve` / `DELETE` on the Yes / No buttons only |
| "Add to your calendar?" card | `features/chat/view/memory_proposal_card.dart` | `POST /chingu/calendar/proposals/{id}/confirm` / `DELETE` on Add / Not now |
| Calendar and suggestion cards | `features/chat/view/action_cards.dart` | Undo: `POST /chingu/calendar/events/{id}/undo` |
| Connect Google Calendar (Memories and Settings) | `features/calendar/` | the token goes along with each message |
| 16 Memories | `features/memories/view/memories_page.dart` | `GET/PATCH/DELETE /chingu/memories` |
| Settings | `features/settings/view/settings_page.dart` | pause memory (`GET/PUT /chingu/me/memory-settings`), forget all, delete data, sign out, delete account |
| 06, 07, 09–15 | `features/preview/view/preview_screen_page.dart` | none: sample content |

Screens 06, 07 and 09–15 are still sample content,
built natively with the spec's copy and reachable from Settings → "Preview upcoming screens"
(hidden in the prod config).

### Rules the app keeps

- Nothing is remembered until the user says yes. In chat, Chingu asks
  "Remember this?" and only the **Yes, remember** button saves it (typing
  "yes" does not). Onboarding interests are saved only if the user turns on
  "Remember my interests" on screen 03. Saved memories can be edited or
  deleted under Memories.
- An older `memory_saved` card (from replies before consent came back) still
  shows as "Remembered" with Undo.
- The calendar is used only after the user taps Connect and allows it at
  Google. Chingu reads free/busy times only. It never adds an event on its
  own: it shows "Add to your calendar?" and only **Add to calendar** writes it
  (`POST /chingu/calendar/proposals/{id}/confirm`). Added events show with
  Undo. Chingu never invites other people.
- **Voice:** the mic listens only while the user has tapped it (on-device
  speech recognition). The words fill the box; nothing is sent until the user
  taps Send.
- **Your city** (Settings) is typed in, or looked up once with "Use my
  location once" (coarse, turned into a city name on the phone; the
  coordinates never leave it). Saved with `PUT /chingu/me/place`. No
  background location.
- **Reminders:** Chingu only proposes ("Remind you?"). **Set reminder** asks
  for notification permission, records the yes
  (`POST /chingu/reminders/{id}/confirm`) and schedules a local notification.
  Set reminders are scheduled again after a reinstall
  (`GET /chingu/reminders?status=SET`).
- **Outlook:** Microsoft sign-in on the phone (PKCE); the refresh token stays
  in the keychain and a short-lived token goes with each message as
  `outlookToken`. Same free/busy and ask-before-adding rules as Google.
- **Pause memory** (Settings) stops "Remember this?" questions and the use of
  saved memories until it's turned off. Nothing is deleted.
- Nothing is bought, booked or sent to other people.

### Animations

`core/animation/chingu_sprite.dart` plays the PNG sprite sheets from the
handover (2x sheets in `assets/chingu/`) with the frame timings from each
`animation.json` (`core/animation/chingu_animation.dart`). The header keeps a
fixed 72 × 72 frame. Reduced-motion shows a static pose.

| Animation | When |
|---|---|
| welcome wave | screen 01, once, holds the last frame |
| idle blink | chat visible, when no scene fits |
| thinking | waiting for a reply (stops on the first words) |
| interests selected | each new pick on screen 02 |
| summary review | screen 03 opens, once |
| preference acknowledged | a "Remember this?" question arrives |
| memory saved | after the user taps Yes, remember (or turns memory on at screen 03) |
| permission connected | Google confirms the calendar connection |

Scenes loop in the header while a matching idea is on screen and stop when
the user sends the next message (`sceneFor` / `sceneForKind` in
`chingu_animation.dart`): movie night (films, shows), book discovery, music
discovery (headset on once, then a 6-7-8-7 sway), live show (gigs, sport),
planning a meetup (plans, any "Add to your calendar?" card), evening walk,
balcony gardening, cooking with music (dinner, recipes), grocery shopping,
food ordering. The preview screens 06-15 use the scene of their story. The
handoff's timing files and screen specs are in `docs/handoff/`.

## Development

```bash
dart run build_runner build --delete-conflicting-outputs --force-jit   # after editing a MobX store
flutter analyze
flutter test                     # unit tests and flows against a fake backend
SCREENSHOTS=1 flutter test test/screenshots_test.dart --update-goldens   # PNG of every screen in test/screenshots/
```

API details: `D:\Chingu\backend\docs\FLUTTER_API.md` (base URL, envelope,
error codes, streaming, memories).
