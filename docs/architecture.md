# 구조와 개발 순서

기능(feature) 단위로 나누고, 각 기능은 필요에 따라 `data`, `domain`, `presentation` 계층을 가진다. 전체 폴더 구조는 [README](../README.md#프로젝트-구조)에 있다.

기존 코드에는 여러 방식이 섞여 있다. **새 코드는 이 문서들의 기준을 따르고, 기존 코드는 필요할 때만 바꾼다.**

## 새 기능을 만드는 순서

1. `core/network/api_endpoints.dart`에 경로 추가
2. `core/network/<기능>_api.dart`에 요청 작성
3. `feature/<기능>/domain/model/`에 모델 작성
4. `feature/<기능>/data/repository/`에 Repository 작성
5. `feature/<기능>/presentation/provider/`에 Provider 작성
6. `feature/<기능>/presentation/view/`, `widget/`에 화면 작성
7. `core/router/`에 경로와 라우트 등록
8. 테스트 작성 후 [마치기 전 확인](testing.md#마치기-전-확인) 실행

참고할 기존 코드는 `feature/report/`(계층 구조)와 `feature/signin/`(Notifier)이다.

## 메모리 절약

같은 동작을 더 적은 메모리로 할 수 있으면 그 방법을 쓴다.

- 값이 바뀌지 않는 위젯과 객체는 `const`로 만든다. 직접 만드는 위젯에도 가능하면 `const` 생성자를 둔다.
- 여러 번 쓰는 고정 값(목록, 라벨, 크기, 정규식)은 `build`나 반복문 안에서 새로 만들지 않고 `static const`, `static final`, 최상위 상수로 한 번만 만든다.
- `copyWith`로 만든 고정 스타일도 목록 항목처럼 여러 번 그려지는 위젯에서는 `static final`로 빼서 재사용한다.
- 길이가 정해지지 않은 목록은 `ListView.builder`나 `ListView.separated`로 보이는 항목만 만든다.
- `TextEditingController`, `FocusNode`, `TabController`, `Timer`, 구독은 `dispose`에서 정리한다.
- 화면을 나가면 필요 없는 데이터는 `autoDispose` Provider로 관리한다.
- 큰 이미지는 `cacheWidth`나 `cacheHeight`로 표시할 크기에 맞춰 불러온다.

효과가 거의 없는데 코드를 읽기 어렵게 만드는 최적화는 하지 않는다.

## 알려진 함정

- `adminUserApiProvider`가 `students_provider.dart`와 `sanction_action_provider.dart`에 각각 있다. 경고와 정지는 후자를 쓰므로, 테스트에서 화면이 쓰는 쪽을 override해야 한다.
- 서버는 토큰이 없거나 잘못된 요청에 401이 아니라 403을 돌려준다.
