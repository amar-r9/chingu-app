import 'package:mobx/mobx.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/secure_storage_service.dart';
import '../../memories/data/memory_api.dart';
import '../../memories/data/memory_models.dart';

part 'onboarding_store.g.dart';

/// Screens 01-04. Picks stay in this session only, unless the user turns on
/// "Remember my interests" on screen 03 and continues.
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

  /// Screen 03 toggle. Starts OFF and stays off until the user turns it on.
  @observable
  bool remember = false;

  /// True once the picks were saved as approved memories.
  @observable
  bool interestsSaved = false;

  @observable
  bool saving = false;

  @observable
  String? error;

  @computed
  bool get hasSelection => selected.isNotEmpty;

  /// Interests to send with each message this session (consent rule 2).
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
      if (selected.isEmpty) remember = false;
      return false;
    }
    selected.add(topic);
    return true;
  }

  @action
  void skipInterests() {
    selected.clear();
    remember = false;
  }

  @action
  void setRemember(bool value) => remember = value && hasSelection;

  /// "Continue" on screen 03. Saves only when the toggle is on.
  /// Returns true if the interests were saved.
  @action
  Future<bool> continueWithChoice() async {
    error = null;
    if (!remember || !hasSelection) return false;
    saving = true;
    try {
      await memoryApi.create([
        for (final t in selected)
          (text: 'likes ${t.toLowerCase()}', category: interestCategories[t]),
      ], source: 'ONBOARDING');
      interestsSaved = true;
      return true;
    } on ApiException catch (e) {
      error = e.message;
      rethrow;
    } finally {
      saving = false;
    }
  }

  /// "Continue without remembering": never saves, whatever the toggle says.
  @action
  void continueWithoutSaving() => remember = false;

  String _doneKey(String userId) => 'onboarding_done_$userId';

  Future<bool> isOnboarded(String userId) => storage.readFlag(_doneKey(userId));
  Future<void> markOnboarded(String userId) =>
      storage.writeFlag(_doneKey(userId), true);

  @action
  void reset() {
    selected.clear();
    remember = false;
    interestsSaved = false;
    saving = false;
    error = null;
  }
}
