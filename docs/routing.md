# 라우팅 (go_router)

- 경로는 `RouterPath`에 상수로 추가하고, 화면에서는 문자열 대신 상수를 쓴다.
- 하단 탭 화면은 `StatefulShellRoute`의 branch에 둔다.
- 하단 탭을 가리는 상세, 작성 화면은 하위 라우트로 두고 `parentNavigatorKey: _rootNavigatorKey`를 지정한다.
- 뒤로 돌아올 화면은 `context.push`, 로그인이나 로그아웃처럼 흐름을 바꿀 때는 `context.go`를 쓴다.
- 인자는 `extra`로 넘긴다. 받는 쪽의 `state.extra as 타입`과 타입을 맞춘다.
