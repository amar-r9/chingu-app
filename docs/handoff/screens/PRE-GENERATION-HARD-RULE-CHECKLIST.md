# Chingu mockup hard-rule review

Run this review before delivering every individual screen. Review the full exported image and every relevant animation state, not just a cropped preview.

## Canvas and platforms

- One screen in each image; never combine screens into a contact sheet.
- Reference canvas is 393 × 852 logical units; export is 1179 × 2556 px at 3× in sRGB.
- Treat the canvas as a shared reference for iOS points and Android dp, not a fixed device size.
- Use native status/system bars, safe-area and display-cutout insets, keyboard handling, and gesture areas.
- Keep the content responsive on narrow/short screens and under larger text settings; allow the content area to scroll.
- Use a 4-unit spacing grid, common spacing values 8/12/16/20/24/32, and 20-unit side margins where possible.

## Visual system and text

- Apply the approved palette: white `#FFFFFF`; warm surface `#FFFEFD`; assistant bubble `#F6F2F1`; user bubble `#F3E2E3`; crimson `#A83D4A`; primary text `#35282A`; secondary text `#797171`; border `#ECE6E4`; ivory `#FAF7F4`.
- Do not use green as the primary accent.
- Use the native system font; preserve the agreed sizes and line heights: assistant 17/23, user 16/22, title 16/20 semibold, card title 16/20 semibold, card description 13/18, buttons 15/19 semibold, metadata 12/16.
- Keep messages left-aligned, readable, and concise; avoid clipped text, collisions, overflow, and awkward line breaks.
- Use warm, specific, friend-like copy. Make requests for approval clear before meaningful actions.

## Chingu and animation

- Use the supplied Chingu character art; preserve its proportions and transparent edges.
- In chat screens, center Chingu in the header using the fixed 72 × 72 logical-unit frame; keep the visible character near 64 units high.
- Keep a visible gap between the avatar and every label. Check the tallest/lowest pixels of every animation frame against text bounds; no frame may overlap the name, status, divider, or content.
- Put the activity animation and its short status label in the header only. Keep bubbles and composer in place as activity changes.
- Respect the supplied playback trigger/timing and reduced-motion fallback.

## Chat, controls, imagery, and final inspection

- Assistant bubbles align left; user bubbles align right. Use 22-unit corners, 16-unit padding, and about 12 units between messages.
- Keep interactive targets at least 44 × 44 logical units.
- For recommendation/shopping screens, include relevant product/media imagery. For service connection/use screens, show the correct provider mark and the access purpose.
- Before delivery, inspect the complete 393 × 852 preview and the full-resolution export. Check top/bottom safe areas, alignment, contrast, spelling, clipping, overlap, action labels, colors, image fit, and all animation frames.
- Confirm the PNG dimensions, color mode/profile, and that the machine-readable handoff matches the rendered screen.

## Welcome-screen review

- [x] Single welcome-chat screen; 393 × 852 reference and 1179 × 2556 3× export.
- [x] iOS/Android-neutral composition with safe-area anchored header and composer; no platform-specific app chrome baked into the design.
- [x] Existing Chingu transparent GIF centered in the 72 × 72 header frame; name moved down to provide a clear avatar-to-label gap.
- [x] Quick replies are 44 units high; composer controls are 44 × 44 units.
- [x] No external-service access requested on the welcome screen.
- [x] Final visual scan of the complete static screen and an animated frame; checked avatar-to-name spacing across all nine frames. Minimum measured gap: about 11 logical units.
- [x] Confirmed the full-screen exports are 1179 × 2556 and 393 × 852; PNGs are RGB with an embedded sRGB profile, and the machine-readable spec parses as valid JSON.

## Batch 01 audit

- [x] Screen 01 — centered Chingu, visible label gap, crimson/ivory palette, 17/23 assistant text, responsive composer, welcome animation checked frame-by-frame.
- [x] Screen 02 — multiple-choice interest controls are 48 units high, selected state uses the approved rose tint and a check mark, primary action is clear.
- [x] Screen 03 — memory is optional, toggle starts off, saved topics are listed, no calendar/email/account permission is requested, and the no-interest state is specified.
- [x] Screen 04 — recommendation starters use relevant film, book, and gardening imagery; cards have clear actions and no external service is implied.
- [x] All four screens use separate files, the same centered avatar frame and 11-unit minimum visible name gap, shared cross-platform layout, sRGB 3× PNG exports, valid specs, and a final full-screen visual review.

## Batches 02–04 audit

- [x] Screens 05–08 — chat and movie screens use standalone images, concise friend-like copy, relevant film imagery, clear choice actions, and explicit consent before saving a preference.
- [x] Screens 09–12 — calendar provider logos and access purpose are visible; the scope-review precedes authorization; free/busy does not show event titles; walk imagery is present; no route or event is created without a request.
- [x] Screens 13–16 — dinner and grocery imagery is present; the dinner preference is supplied by the user in the same chat; delivery handoff makes clear that no order has been placed; saved memories and connected apps have edit/manage controls.
- [x] Reviewed all 12 full-screen previews after final edits for clipping, overlap, spacing, color, imagery, copy, and safe areas. Adjusted the calendar disclosure and increased separation between its chat bubble and permission card.
- [x] Confirmed every screen has its own 393 × 852 preview, 1179 × 2556 export, embedded sRGB profile, and valid JSON spec. Specs document iOS/Android responsive behavior and native implementation requirements.
- [x] Character activity remains in the fixed centered header with a short status; composer and chat layout do not shift. Animation sources and reduced-motion fallback are identified in the handoff.
