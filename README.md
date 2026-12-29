<div align="center">

<img src="assets/svg/falletter_admin_logo.png" width="120" alt="Falletter Admin 로고" />

# Falletter Mobile Admin

DSM 학생을 위한 익명 소통 서비스 **Falletter**의 관리자 앱입니다.<br/>
선생님과 운영진이 커뮤니티, 학생, 신고, 공지를 모바일에서 바로 관리할 수 있습니다.

</div>

## 프로젝트 소개

**Falletter**는 DSM 학생들만을 위한 익명 소통과 맞춤형 연결 서비스입니다. 단순한 메시지 전달을 넘어, 학생들이 자유롭게 의견을 나누고 새로운 관계를 만들 수 있도록 돕습니다.

- 💌 **익명 편지**: 솔직한 마음을 전할 수 있는 공간
- 🎯 **맞춤형 연결**: 공감과 취향을 바탕으로 한 연결
- 💬 **커뮤니티**: 학교 안에서 이루어지는 자연스러운 소통
- 🔒 **DSM 인증**: 재학생만 이용할 수 있는 안전한 환경

**Falletter Mobile Admin**은 이 공간을 안전하게 운영하기 위한 관리자 앱입니다. 익명 서비스에서는 부적절한 글이나 신고에 빠르게 대응하는 것이 중요합니다. 그래서 선생님들이 PC 앞에 있지 않아도 커뮤니티와 학생을 직접 관리할 수 있도록 웹이 아닌 앱으로 만들었습니다.

## 주요 기능

| 화면 | 할 수 있는 일 |
|:---|:---|
| **레터** | 검사에서 반려된 레터 목록과 내용 확인 |
| **커뮤니티** | 게시글과 댓글 조회, 작성자 경고 및 정지, 게시글 삭제 |
| **학생 목록** | 학생 검색, 학년 필터, 가입 학생 수와 제재 내역 확인, 경고 및 정지 |
| **공지** | 공지 조회, 작성, 삭제 |
| **신고** | 대기중 / 반려 / 처리완료 상태별 조회, 커뮤니티 / 레터 분류, 신고 반려 및 처리 |
| **계정** | 이메일 인증을 통한 어드민 등록, 로그인, 자동 로그인, 로그아웃, 회원탈퇴 |

> 어드민으로 등록한 뒤 승인을 받아야 로그인할 수 있습니다.

## 기술 스택

| 분야 | 사용 기술 |
|:---|:---|
| 언어 / 프레임워크 | Dart, Flutter |
| 상태 관리 | Riverpod |
| 라우팅 | go_router |
| 네트워크 | Dio |
| 토큰 저장 | flutter_secure_storage |
| 테스트 | flutter_test, Maestro (E2E) |

## 시작하기

### 요구 사항

- Dart SDK 3.9.2 이상 3.x 버전이 포함된 Flutter
- Android Studio 또는 Xcode (iOS 15.0 이상)

### 설치 및 실행

1. 저장소를 클론합니다.

   ```bash
   git clone https://github.com/FABLOFABLO/Falletter-Mobile-Admin.git
   cd Falletter-Mobile-Admin
   ```

2. 환경 설정 파일을 만듭니다.

   ```bash
   cp lib/config/app_env_example.dart lib/config/app_env.dart
   ```

   `app_env.dart`의 `baseUrl`을 실제 서버 주소로 바꿔주세요. 이 파일은 `.gitignore`에 등록되어 있으며, 없으면 빌드되지 않습니다.

3. 패키지를 설치하고 실행합니다.

   ```bash
   flutter pub get
   flutter run
   ```

### 빌드

```bash
flutter build appbundle   # Android
flutter build ipa         # iOS
```

## 프로젝트 구조

기능(feature) 단위로 나누고, 각 기능은 필요에 따라 `data`, `domain`, `presentation` 계층을 가집니다.

```text
lib/
├── config/          # 서버 주소 등 환경 설정
├── core/
│   ├── components/  # 공통 위젯 (앱바, 버튼, 모달 등)
│   ├── constants/   # 색상, 텍스트 스타일
│   ├── error/       # 예외 타입, Dio 에러 변환
│   ├── network/     # Dio 클라이언트, API, 인증 인터셉터
│   ├── provider/    # 여러 기능이 함께 쓰는 Provider
│   ├── router/      # go_router 설정과 경로
│   ├── theme/       # 앱 테마
│   └── util/        # 날짜, 이메일, JWT 유틸
├── feature/
│   ├── auth/        # 어드민 등록, 토큰 관리, 로그아웃, 탈퇴
│   ├── community/   # 커뮤니티 관리
│   ├── inquiry/     # 회원가입 문의
│   ├── letter/      # 반려된 레터
│   ├── notice/      # 공지
│   ├── report/      # 신고
│   ├── signin/      # 로그인
│   ├── splash/      # 시작 화면, 자동 로그인
│   └── students/    # 학생 관리
└── main.dart
```

### 인증 처리

액세스 토큰이 만료되면 [`AuthInterceptor`](lib/core/network/auth_interceptor.dart)가 리프레시 토큰으로 갱신한 뒤 요청을 보냅니다. 서버가 401 또는 403을 응답하면 토큰을 갱신해 한 번만 재시도합니다.

## 테스트

### 단위 및 위젯 테스트

```bash
flutter test
```

### E2E 테스트

[Maestro](https://docs.maestro.dev)를 설치하고, 에뮬레이터나 시뮬레이터에 앱을 설치한 상태에서 실행합니다.

```bash
ADMIN_EMAIL=<아이디> ADMIN_PASSWORD=<비밀번호> ./.maestro/run.sh [android|ios|all]
```

- `ADMIN_EMAIL`에는 `@dsm.hs.kr` 앞부분만 입력합니다.
- 기기를 지정하려면 `ANDROID_DEVICE` 또는 `IOS_DEVICE` 환경 변수를 사용합니다.
- 결과는 `.maestro/reports/`에 저장됩니다.

## 커밋 컨벤션

`타입 : 내용` 형식으로 작성합니다. 예: `feat : 학년 필터 추가`

| 타입 | 설명 |
|:---|:---|
| `feat` | 기능 추가 |
| `fix` | 버그 수정 |
| `refactor` | 동작 변화 없는 코드 개선 |
| `style` | 코드 포맷 및 스타일 정리 |
| `test` | 테스트 추가 및 수정 |
| `chore` | 설정, 버전 등 기타 작업 |
