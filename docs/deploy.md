# 배포

[Shorebird](https://docs.shorebird.dev)로 배포한다. 스토어에 올리는 **release**와, 심사 없이 앱의 Dart 코드를 바꾸는 **patch** 두 가지가 있다.

## 어떤 방식으로 배포할지

| 변경 | 방식 |
|:---|:---|
| 화면, 문구, 색상, 로직, API 호출 | patch |
| Dart로만 된 패키지, 이미지, 기존 폰트 파일 | patch |
| 네이티브 코드가 있는 플러그인 추가 및 업데이트 | release |
| `android/`, `ios/`, 앱 아이콘, 권한, 새 폰트 굵기 | release |
| Flutter 버전 변경 | release |
| 앱의 용도를 바꾸거나 심사가 필요한 큰 새 기능 | release |

`shorebird patch`가 네이티브나 에셋 변경을 경고하면 무시하고 진행하지 않는다. release가 필요한 변경인지 먼저 확인한다.

## 배포 전 확인

- `lib/config/app_env.dart`의 `baseUrl`이 실제 서버 주소인지 확인한다. 이 파일은 git에 없고, 배포하는 컴퓨터의 값이 그대로 앱과 패치에 들어간다.
- `android/key.properties`가 있는지 확인한다. 없으면 debug 키로 서명되어 스토어에 올릴 수 없다.
- 커밋하지 않은 변경이 없는지 확인한다.
- `flutter analyze`와 `flutter test`를 통과해야 한다.

## release (스토어 배포)

1. `pubspec.yaml`의 빌드 번호를 올리고 커밋한다. 예: `1.0.0+5` → `1.0.0+6`
2. 업로드 없이 점검한다.

   ```bash
   shorebird release android --dry-run
   shorebird release ios --dry-run
   ```

3. release를 만든다.

   ```bash
   shorebird release android
   shorebird release ios
   ```

4. 만들어진 파일을 스토어에 직접 올린다. `shorebird release`는 스토어에 올려주지 않는다.
   - Android: `build/app/outputs/bundle/release/app-release.aab`
   - iOS: `build/ios/ipa/`의 ipa 파일
5. 배포한 커밋에 태그를 남긴다. 예: `v1.0.0+6`

**`flutter build`로 만든 파일은 스토어에 올리지 않는다.** 업데이터가 없어서 그 버전은 패치를 받지 못한다.

## patch (심사 없는 배포)

빌드 번호는 올리지 않는다. 패치는 지정한 버전에만 적용되므로, 사용 중인 버전이 여러 개면 각각 패치한다.

1. 배포한 버전의 태그를 기준으로 수정 사항을 준비한다. 태그 이후 네이티브 변경이 섞이지 않았는지 확인한다.
2. staging에 올린다.

   ```bash
   shorebird patch android --release-version=<버전> --track=staging
   shorebird patch ios --release-version=<버전> --track=staging
   ```

3. 실제 기기에서 확인한다. 패치는 첫 실행 때 내려받고, 앱을 완전히 종료한 뒤 다시 켜면 적용된다.

   ```bash
   shorebird preview --track staging --release-version <버전>
   ```

   - **실제 서버에 연결되므로 조회만 확인한다.** 저장, 삭제, 경고, 정지, 신고 처리 버튼은 누르지 않는다.
   - iOS는 시뮬레이터를 쓸 수 없고, 프로비저닝 프로파일에 등록된 실제 기기가 필요하다.

4. 문제가 없으면 전체 사용자에게 배포한다.

   ```bash
   shorebird patches set-track --release-version <버전> --patch-number <번호> --track stable
   ```

패치해도 스토어의 앱은 그대로여서, 새로 설치한 사용자는 첫 실행 때 옛 코드를 본다. 패치가 쌓이면 release를 새로 낸다.

## 롤백

```bash
shorebird patches rollback --release-version <버전> --patch-number <번호>
```

이전 패치나 원래 release로 돌아간다. 기기가 서버를 다시 확인한 뒤 적용되므로 즉시 반영되지는 않는다.

## Flutter 버전

릴리즈에 쓰는 Flutter 버전은 `shorebird.yaml`의 `flutter_version`에 고정한다. 로컬 Flutter도 같은 버전으로 맞춘다. 버전을 올리면 Gradle, AGP, Kotlin의 최소 버전도 함께 올라갈 수 있으므로 `--dry-run`으로 먼저 확인한다.

## 스토어 개인정보 항목

Shorebird는 익명 설치 ID와 패치 실패 정보를 수집한다. [스토어 개인정보 안내](https://docs.shorebird.dev/system/store-privacy-declarations/)를 참고해 App Store의 앱 개인정보와 Google Play의 데이터 보안 항목에 표시한다.
