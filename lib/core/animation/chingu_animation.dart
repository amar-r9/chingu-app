/// The eight character-led animations from the handover package.
/// Frame timings are copied from each `animation.json`. Every sheet is a
/// horizontal strip of 9 equal frames (the 2x density sheet is bundled).
enum ChinguAnimation {
  welcomeWave(
    'assets/chingu/welcome_wave.png',
    [80, 90, 120, 100, 100, 100, 100, 120, 200],
    loop: false,
    semantics: 'Chingu waving hello',
  ),
  idleBlink(
    'assets/chingu/idle_blink.png',
    [1100, 1100, 90, 75, 90, 100, 1100, 1100, 1100],
    loop: true,
    semantics: 'Chingu',
  ),
  thinking(
    'assets/chingu/thinking.png',
    [200, 120, 120, 140, 320, 120, 120, 120, 200],
    loop: true,
    semantics: 'Chingu is thinking',
  ),
  interestsSelected(
    'assets/chingu/interests_selected.png',
    [150, 100, 100, 120, 180, 150, 120, 100, 200],
    loop: false,
    semantics: 'Chingu reacts to your choice',
  ),
  preferenceAcknowledged(
    'assets/chingu/preference_acknowledged.png',
    [150, 110, 110, 150, 220, 120, 120, 100, 180],
    loop: false,
    semantics: 'Chingu nods',
  ),
  summaryReview(
    'assets/chingu/summary_review.png',
    [140, 120, 120, 140, 260, 140, 120, 120, 180],
    loop: false,
    semantics: 'Chingu reviews the summary',
  ),
  memorySaved(
    'assets/chingu/memory_saved.png',
    [120, 100, 120, 150, 250, 140, 120, 130, 200],
    loop: false,
    semantics: 'Chingu saved that memory',
  ),
  permissionConnected(
    'assets/chingu/permission_connected.png',
    [140, 120, 130, 150, 240, 120, 120, 120, 180],
    loop: false,
    semantics: 'Connection confirmed',
  );

  const ChinguAnimation(
    this.asset,
    this.frameDurationsMs, {
    required this.loop,
    required this.semantics,
  });

  final String asset;
  final List<int> frameDurationsMs;
  final bool loop;
  final String semantics;

  int get frameCount => frameDurationsMs.length;
  int get totalMs => frameDurationsMs.fold(0, (a, b) => a + b);

  /// Frame shown for reduced motion, or after a one-shot finishes.
  int get restingFrame => loop ? 0 : frameCount - 1;

  /// Which frame is visible [elapsedMs] into the animation.
  int frameAt(int elapsedMs) {
    var t = loop ? elapsedMs % totalMs : elapsedMs;
    if (!loop && t >= totalMs) return frameCount - 1;
    for (var i = 0; i < frameCount; i++) {
      t -= frameDurationsMs[i];
      if (t < 0) return i;
    }
    return frameCount - 1;
  }
}
