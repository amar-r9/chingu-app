/// The 18 animations from the handover package (`docs/handoff/animations`).
/// Frame timings are copied from each `animation.json`. Every sheet is a
/// horizontal strip of 9 equal frames (the 2x density sheet is bundled).
///
/// The first eight are character moments. The rest are scenes that loop in
/// the header while a matching idea is on screen, and stop when the user moves
/// on ([sceneFor]).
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
  ),

  // Scenes.
  movieNight(
    'assets/chingu/movie_night.png',
    [240, 140, 140, 180, 240, 180, 140, 180, 260],
    loop: true,
    semantics: 'Chingu settling in for a movie night',
  ),
  bookDiscovery(
    'assets/chingu/book_discovery.png',
    [200, 130, 130, 180, 200, 200, 180, 130, 250],
    loop: true,
    semantics: 'Chingu reading a book',
  ),
  liveShow(
    'assets/chingu/live_show.png',
    [240, 140, 140, 180, 260, 180, 140, 180, 260],
    loop: true,
    semantics: 'Chingu enjoying a live show',
  ),
  planningAMeetup(
    'assets/chingu/planning_a_meetup.png',
    [240, 140, 140, 200, 260, 180, 140, 180, 260],
    loop: true,
    semantics: 'Chingu planning a meetup',
  ),
  eveningWalk(
    'assets/chingu/evening_walk.png',
    [260, 130, 130, 200, 260, 180, 140, 160, 260],
    loop: true,
    semantics: 'Chingu on an evening walk',
  ),
  balconyGardening(
    'assets/chingu/balcony_gardening.png',
    [260, 140, 140, 200, 220, 180, 180, 140, 260],
    loop: true,
    semantics: 'Chingu tending balcony plants',
  ),
  cookingWithMusic(
    'assets/chingu/cooking_with_music.png',
    [220, 140, 140, 280, 260, 140, 180, 180, 220],
    loop: true,
    semantics: 'Chingu cooking with music on',
  ),
  groceryShopping(
    'assets/chingu/grocery_shopping.png',
    [300, 140, 140, 200, 300, 180, 140, 220, 300],
    loop: true,
    semantics: 'Chingu with a grocery list',
  ),
  foodOrdering(
    'assets/chingu/food_ordering.png',
    [260, 140, 140, 220, 360, 140, 140, 240, 260],
    loop: true,
    semantics: 'Chingu looking at food to order',
  ),

  /// Puts the headset on once (frames 0-6), then sways to the music (6, 7, 8,
  /// 7) on a loop.
  musicDiscovery(
    'assets/chingu/music_discovery_headset.png',
    [180, 160, 170, 180, 220, 160, 950, 260, 320, 320, 320],
    frames: [0, 1, 2, 3, 4, 5, 6, 6, 7, 8, 7],
    loopFrom: 7,
    loop: true,
    restFrame: 6,
    semantics: 'Chingu listening to music',
  );

  const ChinguAnimation(
    this.asset,
    this.frameDurationsMs, {
    required this.loop,
    required this.semantics,
    this.frames,
    this.loopFrom = 0,
    this.restFrame,
  });

  final String asset;

  /// How long each step shows, in order.
  final List<int> frameDurationsMs;
  final bool loop;
  final String semantics;

  /// Which sheet frame each step shows. Null means step i shows frame i.
  final List<int>? frames;

  /// The step a loop starts again from (after a play-once intro).
  final int loopFrom;
  final int? restFrame;

  /// Frames in the sheet.
  static const sheetFrames = 9;

  int get steps => frameDurationsMs.length;
  int get totalMs => frameDurationsMs.fold(0, (a, b) => a + b);
  int get _introMs => frameDurationsMs.take(loopFrom).fold(0, (a, b) => a + b);

  int _frame(int step) => frames?[step] ?? step;

  /// Frame shown for reduced motion, or after a one-shot finishes.
  int get restingFrame => restFrame ?? (loop ? _frame(0) : _frame(steps - 1));

  /// Which sheet frame is visible [elapsedMs] into the animation.
  int frameAt(int elapsedMs) {
    if (!loop && elapsedMs >= totalMs) return _frame(steps - 1);
    var t = elapsedMs;
    var from = 0;
    if (loop && t >= _introMs) {
      t = (t - _introMs) % (totalMs - _introMs);
      from = loopFrom;
    }
    for (var i = from; i < steps; i++) {
      t -= frameDurationsMs[i];
      if (t < 0) return _frame(i);
    }
    return _frame(steps - 1);
  }
}

/// The scene that fits what the chat is about, or null for none. Looks at the
/// user's message first, then Chingu's reply.
ChinguAnimation? sceneFor(String userText, [String reply = '']) {
  for (final text in [userText, reply]) {
    final t = text.toLowerCase();
    for (final (pattern, scene) in _scenes) {
      if (pattern.hasMatch(t)) return scene;
    }
  }
  return null;
}

/// The scene for a suggestion's kind (MOVIE, SHOW, SPORT, EVENT, BOOK,
/// PLAYLIST), or null.
ChinguAnimation? sceneForKind(String kind) => switch (kind) {
  'MOVIE' || 'SHOW' => ChinguAnimation.movieNight,
  'SPORT' || 'EVENT' => ChinguAnimation.liveShow,
  'BOOK' => ChinguAnimation.bookDiscovery,
  'PLAYLIST' => ChinguAnimation.musicDiscovery,
  _ => null,
};

final _scenes = <(RegExp, ChinguAnimation)>[
  (
    RegExp(r'\b(swiggy|zomato|order (in|food|dinner|lunch)|delivery|takeaway)'),
    ChinguAnimation.foodOrdering,
  ),
  (
    RegExp(r'\b(grocer\w*|zepto|blinkit|bigbasket|instamart|shopping list)'),
    ChinguAnimation.groceryShopping,
  ),
  (
    RegExp(r'\b(cook\w*|recipe\w*|dinner|lunch|breakfast|meal)'),
    ChinguAnimation.cookingWithMusic,
  ),
  (
    RegExp(r'\b(song\w*|music|playlist\w*|album\w*|spotify|listen\w*)'),
    ChinguAnimation.musicDiscovery,
  ),
  (
    RegExp(r'\b(book\w*|read|reading|novel\w*|author\w*|kindle)\b'),
    ChinguAnimation.bookDiscovery,
  ),
  (
    RegExp(
      r'\b(concert\w*|gig\w*|live (show|music)|stand-?up|comedy show|festival|match|cricket|football|stadium)',
    ),
    ChinguAnimation.liveShow,
  ),
  (
    RegExp(
      r'\b(film\w*|movie\w*|cinema|watch\w*|series|netflix|prime video|hotstar|mystery|thriller)',
    ),
    ChinguAnimation.movieNight,
  ),
  (RegExp(r'\b(walk\w*|stroll|hike|park)\b'), ChinguAnimation.eveningWalk),
  (
    RegExp(r'\b(garden\w*|plant\w*|herb\w*|balcony)'),
    ChinguAnimation.balconyGardening,
  ),
  (
    RegExp(
      r'\b(meet ?up|catch up|hang out|get together|calendar|free time|plans?\b)',
    ),
    ChinguAnimation.planningAMeetup,
  ),
];
