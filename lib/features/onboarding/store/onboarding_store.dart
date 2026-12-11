import 'package:mobx/mobx.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/secure_storage_service.dart';
import '../../memories/data/memory_api.dart';
import '../../memories/data/memory_models.dart';

part 'onboarding_store.g.dart';

/// Screens 01, 02 and 04. Picks are remembered when the user continues. (The
/// design's screen 03 asked first; Chingu no longer does.)
class OnboardingStore = OnboardingStoreBase with _$OnboardingStore;

abstract class OnboardingStoreBase with Store {
  OnboardingStoreBase({required this.memoryApi, required this.storage});

  final MemoryApi memoryApi;
  final SecureStorageService storage;

  static const options = [
    'Movies',
    'Books',
    'Food',
    'Music',
    'Walks',
    'Gardening',
  ];

  @observable
  ObservableList<String> selected = ObservableList<String>();

  /// True once the picks were saved as memories.
  @observable
  bool interestsSaved = false;

  @observable
  bool saving = false;

  @computed
  bool get hasSelection => selected.isNotEmpty;

  /// Picks that could not be saved, to send with each message instead.
  List<String> get sessionInterests =>
      interestsSaved ? const [] : List.of(selected);

  @action
  void preselect(String? topic) {
    if (topic != null && options.contains(topic) && !selected.contains(topic)) {
      selected.add(topic);
    }
  }

  /// Returns true when the topic is now selected.
  @action
  bool toggle(String topic) {
    if (selected.contains(topic)) {
      selected.remove(topic);
      return false;
    }
    selected.add(topic);
    return true;
  }

  @action
  void skipInterests() => selected.clear();

  /// Saves the picks. Never stands in the way: if it fails, they are sent
  /// along with this session's messages.
  @action
  Future<void> savePicks() async {
    if (!hasSelection || interestsSaved || saving) return;
    saving = true;
    try {
      await memoryApi.create([
        for (final t in selected)
          (text: 'likes ${t.toLowerCase()}', category: interestCategories[t]),
      ], source: 'ONBOARDING');
      interestsSaved = true;
    } on ApiException catch (_) {
    } finally {
      saving = false;
    }
  }

  String _doneKey(String userId) => 'onboarding_done_$userId';

  Future<bool> isOnboarded(String userId) => storage.readFlag(_doneKey(userId));
  Future<void> markOnboarded(String userId) =>
      storage.writeFlag(_doneKey(userId), true);

  @action
  void reset() {
    selected.clear();
    interestsSaved = false;
    saving = false;
  }
}
