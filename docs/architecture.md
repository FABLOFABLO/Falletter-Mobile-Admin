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

## 알려진 함정

- `adminUserApiProvider`가 `students_provider.dart`와 `sanction_action_provider.dart`에 각각 있다. 경고와 정지는 후자를 쓰므로, 테스트에서 화면이 쓰는 쪽을 override해야 한다.
- 서버는 토큰이 없거나 잘못된 요청에 401이 아니라 403을 돌려준다.
