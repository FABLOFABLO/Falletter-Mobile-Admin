---
name: falletter-flutter
description: Falletter 관리자 앱의 Flutter 기술 스택(Riverpod, Dio, go_router, 공통 UI, 테스트) 사용 규칙. lib/, test/, .maestro/ 의 코드를 작성하거나 수정할 때, 새 기능이나 화면, API 연동, Provider, 라우트, 테스트를 추가할 때 사용한다.
---

# Falletter Flutter 개발 규칙

상세 규칙은 저장소의 `docs/`에 있다. **작업을 시작하기 전에 관련 문서를 읽고 따른다.** 새 기능을 만들 때는 `commit.md`를 뺀 모든 문서를 읽는다. 규칙을 바꿀 때는 이 파일이 아니라 `docs/`를 수정한다.

| 문서 | 내용 |
|:---|:---|
| [구조와 개발 순서](../../../docs/architecture.md) | 새 기능을 만드는 순서, 메모리 절약, 알려진 함정 |
| [API 연동](../../../docs/api.md) | Api와 Repository 작성, 에러 변환, 인증 처리 |
| [상태 관리](../../../docs/state-management.md) | Provider 종류 선택, Notifier 작성 |
| [라우팅](../../../docs/routing.md) | 경로 등록, 화면 이동, 인자 전달 |
| [UI](../../../docs/ui.md) | 공통 위젯, 색상과 글자, 로딩과 에러 처리 |
| [테스트](../../../docs/testing.md) | 필수 테스트, 가짜 Api, Maestro, 마치기 전 확인 |
| [커밋 컨벤션](../../../docs/commit.md) | 커밋 메시지 형식과 타입 |

## 핵심 규칙

- 새 코드만 이 기준을 따르고, 기존 코드는 요청받지 않으면 바꾸지 않는다.
- API는 `Api → Repository → Provider → View` 순서로 만들고, 요청은 `guardApi` / `guardListApi`로 감싼다.
- 상태는 `Notifier` / `AsyncNotifier`로 관리한다. 새 코드에 `StateNotifier`를 쓰지 않는다. Riverpod은 2.x이다.
- 색상은 `FalletterColor`, 글자는 `FalletterTextStyle`, 위젯은 `core/components/`를 먼저 쓴다.
- `const`, 상수 재사용, `ListView.builder`, `dispose`, `autoDispose`로 메모리를 아낀다.
- 새 기능에는 단위, 위젯, 기능, Maestro 테스트를 모두 작성한다.
- Maestro는 실제 서버에 연결되므로 데이터를 바꾸는 버튼을 누르지 않는다.
- 마치기 전에 `flutter analyze`와 `flutter test`를 실행한다.
