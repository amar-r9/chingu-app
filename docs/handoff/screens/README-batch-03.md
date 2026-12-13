# Batch 03 — Calendar availability and a walk

Screens 09–12 let the user choose a calendar provider, inspect the requested access, see a free/busy window without event details, and receive a gentle walk suggestion.

For each numbered screen, use the `.png` as the 3× visual reference, `-preview.png` for quick review, and `.spec.json` for copy, layout, controls, behavior, consent, and asset references. Recreate text and controls natively for iOS and Android. Shared tokens and responsive rules are in `../README.md`.

The provider is shown before authorization. Request only the named availability scope; do not silently widen access. Availability text must be generated from actual connected data. No route or calendar event is created until the user asks.
