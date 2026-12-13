# Chingu character-led mobile animations

This is the corrected handoff: every animation features Chingu. The earlier UI-only explorations are kept separately under [UI component prototypes](../ui-component-prototypes/README.md).

Each animation folder includes transparent 1×/2×/3× PNG sprite sheets, individual 3× frames, timing JSON, and looping GIF/WebP previews. Use PNG sheets or frames in the mobile app; the looping previews are for review only. Keep UI text, controls, and provider branding native.

## 01 · Welcome wave

**418 × 418 px per frame at 3× · 1.01 s; play once.** Chingu raises a paw, gives a small waggle, and settles.

- [Preview](01-welcome-wave/preview.gif) · [Package notes](01-welcome-wave/README.md) · [Timing JSON](01-welcome-wave/animation.json)

## 02 · Idle blink

**415 × 420 px per frame at 3× · ~5.9 s cycle; gentle loop.** Chingu blinks gently while the chat is active.

- [Preview](02-idle-blink/preview.gif) · [Package notes](02-idle-blink/README.md) · [Timing JSON](02-idle-blink/animation.json)

## 03 · Thinking / composing

**420 × 415 px per frame at 3× · 1.46 s; loop only while composing.** Chingu leans thoughtfully and brings a paw toward the chest while composing.

- [Preview](03-thinking-composing/preview.gif) · [Package notes](03-thinking-composing/README.md) · [Timing JSON](03-thinking-composing/animation.json)

## 04 · Interest selected

**418 × 418 px per frame at 3× · 1.22 s; play once.** Chingu perks up, glances toward the selected interest, and nods.

- [Preview](04-interests-selected/preview.gif) · [Package notes](04-interests-selected/README.md) · [Timing JSON](04-interests-selected/animation.json)

## 05 · Preference acknowledged

**415 × 420 px per frame at 3× · 1.26 s; play once.** Chingu listens and gives a warm nod; this is not a save state.

- [Preview](05-preference-acknowledged/preview.gif) · [Package notes](05-preference-acknowledged/README.md) · [Timing JSON](05-preference-acknowledged/animation.json)

## 06 · Summary review

**418 × 418 px per frame at 3× · 1.34 s; play once.** Chingu glances down, leans thoughtfully, then gives a small confirming nod.

- [Preview](06-summary-review/preview.gif) · [Package notes](06-summary-review/README.md) · [Timing JSON](06-summary-review/animation.json)

## 07 · Memory saved

**418 × 418 px per frame at 3× · 1.33 s; play once.** Chingu gives a restrained celebration after explicit save consent.

- [Preview](07-memory-saved/preview.gif) · [Package notes](07-memory-saved/README.md) · [Timing JSON](07-memory-saved/animation.json)

## 08 · Permission connected

**418 × 418 px per frame at 3× · 1.32 s; play once.** Chingu gives a gentle acknowledgment after a provider confirms success.

- [Preview](08-permission-connected/preview.gif) · [Package notes](08-permission-connected/README.md) · [Timing JSON](08-permission-connected/animation.json)

## Integration behavior

- Stop thinking motion as soon as the reply appears. Pause idle motion when the app is inactive.
- Show the memory reaction only after explicit save consent; show the connection reaction only after provider approval succeeds.
- Honor reduced-motion settings with the final static frame. Keep accessible status text and controls independent of animation.
