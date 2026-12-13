import '../../../core/network/api_client.dart';

/// The city the user typed (or looked up once) for nearby shows and events.
/// Chingu never tracks location in the background.
class PlaceApi {
  PlaceApi(this._client);

  final ApiClient _client;

  Future<String?> city() async {
    final data = await _client.get('/chingu/me/place');
    return data is Map ? _clean(data['city']) : null;
  }

  /// Null or empty clears it.
  Future<String?> setCity(String? city) async {
    final data = await _client.put(
      '/chingu/me/place',
      body: {'city': _clean(city)},
    );
    return data is Map ? _clean(data['city']) : _clean(city);
  }

  static String? _clean(Object? v) {
    final s = v is String ? v.trim() : '';
    return s.isEmpty ? null : s;
  }
}
