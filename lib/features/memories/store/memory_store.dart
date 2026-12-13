import 'package:mobx/mobx.dart';

import '../../../core/network/api_exception.dart';
import '../data/memory_api.dart';
import '../data/memory_models.dart';

part 'memory_store.g.dart';

/// Screen 16: what the user asked Chingu to keep.
class MemoryStore = MemoryStoreBase with _$MemoryStore;

abstract class MemoryStoreBase with Store {
  MemoryStoreBase(this.api);

  final MemoryApi api;

  @observable
  ObservableList<Memory> memories = ObservableList<Memory>();

  @observable
  bool loading = false;

  @observable
  bool loaded = false;

  @observable
  String? error;

  /// Memory paused: no "Remember this?" questions and memories aren't used.
  @observable
  bool paused = false;

  @observable
  bool pauseBusy = false;

  /// Best effort: an older server without the setting reads as not paused.
  @action
  Future<void> loadSettings() async {
    try {
      paused = await api.paused();
    } on ApiException catch (_) {}
  }

  @action
  Future<void> setPaused(bool value) async {
    if (pauseBusy) return;
    final before = paused;
    paused = value;
    pauseBusy = true;
    try {
      paused = await api.setPaused(value);
    } on ApiException {
      paused = before;
      rethrow;
    } finally {
      pauseBusy = false;
    }
  }

  @action
  Future<void> load() async {
    loading = true;
    error = null;
    try {
      final list = await api.approved();
      memories = ObservableList.of(
        list.where((m) => m.status == MemoryStatus.approved),
      );
      loaded = true;
    } on ApiException catch (e) {
      error = e.message;
    } finally {
      loading = false;
    }
  }

  @action
  Future<void> edit(Memory memory, String text) async {
    final updated = await api.edit(memory.id, text);
    final i = memories.indexWhere((m) => m.id == memory.id);
    if (i >= 0) memories[i] = updated ?? memory.copyWith(text: text);
  }

  @action
  Future<void> forget(Memory memory) async {
    await api.forget(memory.id);
    memories.removeWhere((m) => m.id == memory.id);
  }

  @action
  Future<void> forgetAll() async {
    await api.forgetAll();
    memories.clear();
  }

  @action
  Future<void> deleteAllData() async {
    await api.deleteAllData();
    memories.clear();
  }

  @action
  void reset() {
    memories.clear();
    loaded = false;
    error = null;
    paused = false;
    pauseBusy = false;
  }
}
