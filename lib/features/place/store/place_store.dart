import 'package:mobx/mobx.dart';

import '../../../core/network/api_exception.dart';
import '../data/place_api.dart';
import '../data/place_lookup.dart';

part 'place_store.g.dart';

/// The user's city for nearby shows: typed in, or looked up once.
class PlaceStore = PlaceStoreBase with _$PlaceStore;

abstract class PlaceStoreBase with Store {
  PlaceStoreBase({required this.api, required this.lookup});

  final PlaceApi api;
  final PlaceLookup lookup;

  @observable
  String? city;

  @observable
  bool loaded = false;

  @observable
  bool busy = false;

  /// Best effort: an older server reads as "no city".
  @action
  Future<void> load() async {
    try {
      city = await api.city();
    } on ApiException catch (_) {
    } finally {
      loaded = true;
    }
  }

  @action
  Future<void> save(String? value) async {
    busy = true;
    try {
      city = await api.setCity(value);
    } finally {
      busy = false;
    }
  }

  /// One-time lookup; returns the city name for the user to confirm.
  Future<String> lookupOnce() => lookup.cityOnce();

  @action
  void reset() {
    city = null;
    loaded = false;
    busy = false;
  }
}
