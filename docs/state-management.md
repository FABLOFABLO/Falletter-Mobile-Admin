# 상태 관리 (Riverpod 2.x)

| 상황 | 사용할 것 |
|:---|:---|
| Api, Repository 주입 | `Provider` |
| 조회만 하는 데이터 | `FutureProvider.autoDispose` (인자가 있으면 `.family`) |
| 입력값처럼 바뀌는 상태 | `Notifier` + `copyWith`가 있는 불변 상태 클래스 |
| 조회한 데이터를 직접 바꿔야 할 때 | `AsyncNotifier` |
| 삭제, 처리 같은 동작 | `Notifier<AsyncValue<void>>` |

- 새 코드에 `StateNotifier`를 쓰지 않는다.
- 버전이 2.x이므로 3.x 문법(`ref.mounted` 등)을 쓰지 않는다. autoDispose가 필요하면 `AutoDisposeNotifier` / `AutoDisposeAsyncNotifier`를 상속한다.
- `build`에서는 `ref.watch`, 버튼 콜백과 메서드 안에서는 `ref.read`를 쓴다.
- 데이터를 바꾼 뒤에는 관련 조회 Provider를 `ref.invalidate`한다.
- 동작이 실패하면 `AsyncError`로 바꾸고 `rethrow`해서 화면이 스낵바를 띄우게 한다.

```dart
final exampleApiProvider = Provider<ExampleApi>((ref) {
  return ExampleApi(ref.watch(dioClientProvider).dio);
});

final exampleRepositoryProvider = Provider<ExampleRepository>((ref) {
  return ExampleRepository(api: ref.watch(exampleApiProvider));
});

final exampleListProvider = FutureProvider.autoDispose<List<Example>>((ref) {
  return ref.watch(exampleRepositoryProvider).fetchExamples();
});

final exampleActionProvider =
    NotifierProvider<ExampleActionNotifier, AsyncValue<void>>(
      ExampleActionNotifier.new,
    );

class ExampleActionNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> delete(int id) async {
    if (state.isLoading) return;
    state = const AsyncLoading();
    try {
      await ref.read(exampleRepositoryProvider).deleteExample(id);
      ref.invalidate(exampleListProvider);
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }
}
```
