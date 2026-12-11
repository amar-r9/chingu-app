import 'package:mobx/mobx.dart';

import '../network/api_exception.dart';

part 'base_store.g.dart';

typedef OptionalSuccessCallback<T> = void Function(T result)?;
typedef OptionalErrorCallback = void Function(ApiException e)?;

/// Shared loading/error handling, as in Merai's BaseStore.
class BaseStore = BaseStoreBase with _$BaseStore;

abstract class BaseStoreBase with Store {
  @observable
  int loadingCount = 0;

  @computed
  bool get isLoading => loadingCount > 0;

  @observable
  String? errorMessage;

  @action
  void clearError() => errorMessage = null;

  @action
  Future<T?> runApi<T>({
    required Future<T> Function() call,
    OptionalSuccessCallback<T> onSuccess,
    OptionalErrorCallback onError,
  }) async {
    loadingCount++;
    errorMessage = null;
    try {
      final result = await call();
      onSuccess?.call(result);
      return result;
    } on ApiException catch (e) {
      errorMessage = e.message;
      onError?.call(e);
    } catch (e) {
      errorMessage = 'Something went wrong. Please try again.';
    } finally {
      loadingCount--;
    }
    return null;
  }
}
