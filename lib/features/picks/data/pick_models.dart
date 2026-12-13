/// A real film Chingu found (screen 07). Never invented by the model.
class Movie {
  Movie({
    required this.id,
    required this.title,
    this.year,
    this.detail,
    this.overview,
    this.runtimeMinutes,
    this.rating,
    this.posterUrl,
    this.where,
    this.url,
    this.reason,
  });

  final String id;
  final String title;
  final int? year;
  final String? detail;
  final String? overview;
  final int? runtimeMinutes;
  final String? rating;
  final String? posterUrl;

  /// "Disney+ Hotstar", "In cinemas", or null when unknown.
  final String? where;
  final String? url;
  final String? reason;

  /// "2022 · 1 h 38 min · PG-13"
  String get facts => [
    if (year != null) '$year',
    if (runtimeMinutes != null && runtimeMinutes! > 0)
      runtimeMinutes! >= 60
          ? '${runtimeMinutes! ~/ 60} h ${runtimeMinutes! % 60} min'
          : '$runtimeMinutes min',
    ?rating,
  ].join(' · ');

  factory Movie.fromJson(Map<String, dynamic> j) => Movie(
    id: '${j['id']}',
    title: j['title'] as String? ?? '',
    year: (j['year'] as num?)?.toInt(),
    detail: j['detail'] as String?,
    overview: j['overview'] as String?,
    runtimeMinutes: (j['runtimeMinutes'] as num?)?.toInt(),
    rating: j['rating'] as String?,
    posterUrl: j['posterUrl'] as String?,
    where: j['where'] as String?,
    url: j['url'] as String?,
    reason: j['reason'] as String?,
  );
}

class Ingredient {
  Ingredient(this.name, this.quantity);

  final String name;
  final String? quantity;

  String get label =>
      quantity == null || quantity!.isEmpty ? name : '$name · $quantity';

  factory Ingredient.fromJson(Map<String, dynamic> j) =>
      Ingredient(j['name'] as String? ?? '', j['quantity'] as String?);
}

/// A dinner idea to cook at home (screen 13).
class Recipe {
  Recipe({
    required this.id,
    required this.title,
    this.detail,
    this.minutes,
    this.servings,
    this.ingredients = const [],
    this.steps = const [],
    this.imageUrl,
  });

  final String id;
  final String title;
  final String? detail;
  final int? minutes;
  final int? servings;
  final List<Ingredient> ingredients;
  final List<String> steps;
  final String? imageUrl;

  String get facts => [
    ?detail,
    if (minutes != null) '$minutes min',
    if (servings != null) 'serves $servings',
  ].join(' · ');

  factory Recipe.fromJson(Map<String, dynamic> j) => Recipe(
    id: '${j['id']}',
    title: j['title'] as String? ?? '',
    detail: j['detail'] as String?,
    minutes: (j['minutes'] as num?)?.toInt(),
    servings: (j['servings'] as num?)?.toInt(),
    ingredients: ((j['ingredients'] as List?) ?? const [])
        .whereType<Map>()
        .map((m) => Ingredient.fromJson(m.cast()))
        .toList(),
    steps: ((j['steps'] as List?) ?? const []).whereType<String>().toList(),
    imageUrl: j['imageUrl'] as String?,
  );
}

/// A grocery app Chingu hands the list to. Chingu never orders: the user
/// reviews and checks out in the app.
enum GroceryApp {
  zepto('Zepto', 'https://www.zeptonow.com/search?query='),
  blinkit('Blinkit', 'https://blinkit.com/s/?q='),
  bigbasket('BigBasket', 'https://www.bigbasket.com/ps/?q='),
  instamart(
    'Swiggy Instamart',
    'https://www.swiggy.com/instamart/search?query=',
  );

  const GroceryApp(this.label, this._search);

  final String label;
  final String _search;

  Uri search(String item) =>
      Uri.parse('$_search${Uri.encodeQueryComponent(item)}');
}
