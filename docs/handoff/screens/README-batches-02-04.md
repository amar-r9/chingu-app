# Chingu V1 MVP — Engineer handoff

This folder contains the first 16 individual chat-first mobile mockups, their implementation specs, and reproducible renderers. The first four screens establish onboarding; screens 05–16 cover useful friend-like follow-through: movie suggestions, calendar availability, walks, dinner, grocery handoff, and memory controls.

## Screen index

| Batch | Screens | Flow |
|---|---:|---|
| 01 | 01–04 | Welcome, interests, memory choice, first chat |
| 02 | 05–08 | Chat home, movie invitation, movie options, movie feedback |
| 03 | 09–12 | Calendar choice, access review, availability, walk idea |
| 04 | 13–16 | Dinner suggestion, grocery app choice, order review handoff, memory and connections |

Every screen is a separate 1179 × 2556 PNG export with a 393 × 852 preview and a machine-readable `.spec.json`. Batch 01 files are in this folder; batches 02–04 are in their matching subfolders. Each batch folder includes a short handoff README.

## Deliverables and reproducibility

- `Chingu_MVP_Batches_02-04_Engineer_Handoff.zip` — complete remaining-batches package with referenced images, character animation states, specs, previews, and renderer.
- `PRE-GENERATION-HARD-RULE-CHECKLIST.md` — shared design constraints and final audit checklist.
- `render_welcome.py`, `render_batch_02_04.py`, `render_batch_05_16.py` — reproducible screen renderers.

The PNG is a visual reference. Rebuild text and interactive controls natively, with native platform bars, safe areas, keyboard handling, and Dynamic Type/font scaling. Use the shared 393 × 852 canvas as a responsive reference in iOS points and Android dp.

## Shared design rules

- White/warm surfaces, approved crimson `#A83D4A`, approved text and border tokens; no green as the primary accent.
- Center Chingu in the 72 × 72 logical-unit header frame. Activity is shown in the avatar and short header status only; preserve layout across states and honor reduced motion.
- Assistant copy 17/23, user 16/22, titles 16/20 semibold, descriptions 13/18, buttons 15/19 semibold, metadata 12/16.
- Interactive targets are at least 44 × 44 logical units. Keep message and card content scrollable on short screens and when font scaling increases.
- Ask before saving inferred preferences or connecting services. Show the provider and exact access purpose before authorization. Do not imply an order is placed before the user completes checkout.

## Screen 01 — Welcome chat

This is the first V1 screen. It is a chat-first welcome, not a separate marketing page: Chingu introduces itself, offers a few easy conversation starters, and leaves voice or text chat immediately available.

## Deliverables

- `01-welcome.png` — standalone 1179 × 2556 px, 3× reference export.
- `01-welcome-preview.png` — 393 × 852 px review image.
- `01-welcome-animated-preview.gif` — the same full-screen mockup with Chingu animated in the header.
- `01-welcome-animated-preview-still.png` — a still extracted from the animated composition for quick review.
- `01-welcome.spec.json` — machine-readable copy, tokens, layout, actions, accessibility notes, and asset references.
- `render_welcome.py` — reproducible renderer for the static image and the integrated animation preview.

## MVP batch 01

Each numbered screen is its own image; none are combined into a multi-screen sheet. The sequence is:

1. `01-welcome.png` — friendly introduction and conversation starters.
2. `02-interests.png` — select a few interests; selections are not saved as long-term memory yet.
3. `03-memory-choice.png` — optional, explicit consent to remember the selected interests; toggle starts off.
4. `04-first-chat.png` — first personalized invitation with movie, book, and gardening imagery.

Per-screen implementation details are in `01-welcome.spec.json`, `02-interests.spec.json`, `03-memory-choice.spec.json`, and `04-first-chat.spec.json`. The latter three screens are reproduced by `render_batch_02_04.py`.

## Cross-platform implementation

Treat the reference canvas as **393 × 852 logical units**: points on iOS and dp on Android. It is a shared design coordinate system, not a fixed device size. Build with native UI text, buttons, status bar, keyboard, and system insets. Use SF Pro/system UI on iOS and Roboto/system UI on Android. Do not draw the status bar into the app itself.

Anchor the header to the top safe area and the composer above the bottom safe area. The message area between them scrolls when the device is shorter, the keyboard opens, or Dynamic Type/font scaling increases. Keep 20 logical-unit side insets where possible. Let the quick-reply row wrap on narrow widths. Preserve Chingu’s centered 72 × 72 logical-unit frame through animation so its changing poses do not move the header.

The PNG is a visual reference. The engineer should recreate text and interactive controls natively rather than using the screenshot as a flattened screen.

## Screen content and actions

1. Chingu plays the existing `chingu-neutral-to-wave-expressive-transparent-v2.gif` animation in the centered header on entry. Hold its final frame afterward; use a static pose when reduced motion is enabled. The full-screen GIF is a looping review preview only.
2. The assistant introduces itself and asks what the user has been into lately.
3. Tapping **Movies**, **Books**, or **Food** opens screen 02 with that choice preselected. **Anything** starts an open-ended conversation. No interest is stored as long-term memory until the user opts in on screen 03.
4. The composer accepts typed input. When empty, its crimson microphone button starts voice chat only after the user taps it.
5. The plus button opens attachment options. No account or external-service connection is requested on this screen.

## Visual rules

- White screen, warm assistant bubbles, and crimson `#A83D4A` as the primary action color.
- Primary text `#35282A`; secondary text `#797171`; borders `#ECE6E4`; ivory surface `#FAF7F4`.
- Assistant text 17 logical units / 23 line height; screen title 16 / 20; supporting text 12 / 16; controls at least 44 × 44 logical units.
- Keep the Chingu art centered and retain the animation frame box at 72 × 72 logical units. The animation source is `../chingu-neutral-to-wave-expressive-transparent-v2.gif`; preserve its transparency and timing. Use frame playback in production if the app does not support transparent GIF playback.
- Use the full-width conversational bubbles shown in the reference and keep the same spacing, crimson accent, and friend-like copy style across iOS and Android.
