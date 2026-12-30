# API 연동 (Dio)

흐름은 `Api → Repository → Provider → View`이다. Provider나 View에서 Dio를 직접 부르지 않는다.

- **Api**: 요청만 보내고 JSON을 그대로 돌려준다. 조회 메서드 이름은 `fetch...Raw`로 짓는다.
- **Repository**: JSON을 모델로 바꾼다.
- 모든 요청은 `guardApi`로 감싼다. `DioException`이 `AppException`으로 바뀐다.
- 목록 조회는 `guardListApi(empty: [], ...)`를 쓴다. 서버의 404를 빈 목록으로 처리한다.
- Dio는 `dioClientProvider`에서 가져온다. 새로 만들면 인증 토큰이 붙지 않는다.
- 토큰 첨부, 갱신, 재시도는 `AuthInterceptor`가 한다. 기능 코드에서 401/403을 따로 처리하지 않는다.

```dart
class ExampleApi {
  final Dio _dio;

  ExampleApi(this._dio);

  Future<List<Map<String, dynamic>>> fetchExamplesRaw() =>
      guardListApi(empty: [], () async {
        final res = await _dio.get(ApiEndpoints.example);
        final List data = res.data as List;
        return data.map((e) => (e as Map).cast<String, dynamic>()).toList();
      });

  Future<void> deleteExample(int id) => guardApi(() async {
    await _dio.delete(ApiEndpoints.exampleDetail(id.toString()));
  });
}

class ExampleRepository {
  final ExampleApi api;

  ExampleRepository({required this.api});

  Future<List<Example>> fetchExamples() async {
    final raw = await api.fetchExamplesRaw();
    return raw.map(Example.fromJson).toList();
  }

  Future<void> deleteExample(int id) => api.deleteExample(id);
}
```

모델은 `final` 필드와 `const` 생성자로 만들고 JSON 변환은 직접 작성한다. 이 프로젝트는 코드 생성(freezed, json_serializable, riverpod_generator)을 쓰지 않는다.

## 인증 처리

액세스 토큰이 만료되면 [`AuthInterceptor`](../lib/core/network/auth_interceptor.dart)가 리프레시 토큰으로 갱신한 뒤 요청을 보낸다. 서버가 401 또는 403을 응답하면 토큰을 갱신해 한 번만 재시도한다.
