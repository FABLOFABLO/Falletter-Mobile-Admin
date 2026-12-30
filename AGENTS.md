# AGENTS.md

AI 코딩 에이전트가 이 저장소에서 작업할 때 따르는 공통 지침입니다.

## 프로젝트 개요

- DSM 학생용 익명 소통 서비스 Falletter의 관리자 앱 (Flutter, Android / iOS)
- 상태 관리 Riverpod, 라우팅 go_router, 네트워크 Dio
- 기능 소개와 전체 폴더 구조는 [README.md](README.md) 참고

## 명령어

```bash
flutter pub get      # 패키지 설치
flutter run          # 실행
flutter analyze      # 정적 분석
flutter test         # 단위 및 위젯 테스트
```

빌드하려면 `lib/config/app_env.dart`가 필요합니다. 없으면 `app_env_example.dart`를 복사해 만듭니다.

## 구조

- `lib/core/`: 여러 기능이 함께 쓰는 코드 (공통 위젯, 네트워크, 라우터, 테마 등)
- `lib/feature/<기능>/`: 필요에 따라 `data` / `domain` / `presentation` 계층으로 구성
- `test/`: `lib/`와 같은 폴더 구조
- `.maestro/`: E2E 테스트

## 코드 컨벤션

- 새 위젯을 만들기 전에 `lib/core/components/`에 쓸 수 있는 것이 있는지 확인
- 색상과 텍스트 스타일은 `lib/core/constants/`에 정의된 값 사용
- API 경로는 `lib/core/network/api_endpoints.dart`에서 관리
- 상수(`const`, `static final`) 등으로 메모리를 아낄 수 있으면 그 방법을 사용 ([상세 규칙](docs/architecture.md#메모리-절약))
- <!-- TODO: 네이밍, Provider 작성 방식 등 팀 규칙 추가 -->

## 테스트

- 작업을 마치기 전에 `flutter analyze`와 `flutter test` 실행
- <!-- TODO: 테스트 작성 기준 추가 -->

## 커밋

- `타입 : 내용` 형식, 내용은 한국어로 작성 (예: `feat : 학년 필터 추가`)
- 타입: `feat`, `fix`, `refactor`, `style`, `test`, `chore`, `docs`
- <!-- TODO: 브랜치 / PR 규칙 추가 -->

## 주의 사항

- `lib/config/app_env.dart`, `key.properties`, 계정 정보는 커밋하지 않기
- <!-- TODO: 건드리면 안 되는 파일이나 알려진 함정 추가 -->
