# 테스트

새 기능에는 아래 네 가지를 모두 작성한다. 테스트 이름은 한국어로, 기대하는 동작을 적는다.

| 종류 | 위치 | 확인할 것 |
|:---|:---|:---|
| 단위 테스트 | `test/feature/<기능>/<기능>_provider_test.dart` | 모델 변환, Provider 로직, 빈 값과 에러 |
| 위젯 테스트 | `test/feature/<기능>/<기능>_view_test.dart` | 로딩, 에러, 빈 목록, 데이터 표시 |
| 기능 테스트 | 위젯 테스트와 같은 파일 | 누르기, 입력 등 사용자 동작부터 결과 표시까지의 흐름 |
| Maestro E2E | `.maestro/flows/<번호>_<이름>.yaml` | 실제 앱에서의 핵심 흐름 |

## 단위, 위젯, 기능 테스트

- mock 패키지 없이 Api 클래스를 상속한 가짜 Api를 만들고, Api Provider를 override한다. Repository와 Provider는 실제 코드를 그대로 쓴다.
- 단위 테스트는 `ProviderContainer`, 위젯과 기능 테스트는 `ProviderScope`를 쓴다.
- 실제 서버에 요청하지 않는다.

```dart
class _FakeExampleApi extends ExampleApi {
  _FakeExampleApi() : super(Dio());

  @override
  Future<List<Map<String, dynamic>>> fetchExamplesRaw() async => [
    {'id': 1, 'title': '제목'},
  ];
}

void main() {
  test('응답을 모델 목록으로 변환한다', () async {
    final container = ProviderContainer(
      overrides: [exampleApiProvider.overrideWithValue(_FakeExampleApi())],
    );
    addTearDown(container.dispose);

    final result = await container.read(exampleListProvider.future);

    expect(result.single.title, '제목');
  });
}
```

## Maestro

- 새 flow는 `.maestro/config.yaml`의 `flowsOrder`에도 추가한다.
- 로그인이 필요하면 `../subflows/ensure_logged_in.yaml`로 시작한다.
- **실제 서버에 연결되므로 데이터를 바꾸는 버튼(저장, 삭제, 경고, 정지, 신고 처리)은 누르지 않는다.** 버튼이 활성화되는지까지만 확인한다.
- 실행에는 `ADMIN_EMAIL`, `ADMIN_PASSWORD` 환경 변수와 실행 중인 기기가 필요하다. 계정 정보를 파일에 적지 않는다. 실행할 수 없으면 작성만 하고 실행하지 못했다고 알린다.

### 실행 방법

[Maestro](https://docs.maestro.dev)를 설치하고, 에뮬레이터나 시뮬레이터에 앱을 설치한 상태에서 실행한다.

```bash
ADMIN_EMAIL=<아이디> ADMIN_PASSWORD=<비밀번호> ./.maestro/run.sh [android|ios|all]
```

- `ADMIN_EMAIL`에는 `@dsm.hs.kr` 앞부분만 입력한다.
- 기기를 지정하려면 `ANDROID_DEVICE` 또는 `IOS_DEVICE` 환경 변수를 사용한다.
- 결과는 `.maestro/reports/`에 저장된다.

## 마치기 전 확인

```bash
flutter analyze
flutter test
```

실패하면 고친 뒤 다시 실행한다. 이번 변경과 관계없는 기존 문제는 고치지 말고 알린다.
