# UI

- 새 위젯을 만들기 전에 `core/components/`(앱바, 버튼, 모달, 카드, 입력창, 스낵바)를 확인한다.
- 색상은 `FalletterColor`, 글자는 `FalletterTextStyle`을 쓴다. 변형은 `copyWith`로 한다.
- 날짜는 `DateFormatter`로 표시한다.
- 조회 화면은 `AsyncValue.when`으로 로딩, 에러, 데이터를 모두 처리하고 빈 목록 문구도 넣는다.
- 목록은 `RefreshIndicator`로 새로고침할 수 있게 하고, 빈 목록에서도 당겨지도록 `AlwaysScrollableScrollPhysics`를 쓴다.
- 동작 실패는 `showErrorSnackBar(context, e)`로 알린다.
- `await` 뒤에 `context`를 쓰기 전에는 `context.mounted`(State 안에서는 `mounted`)를 확인한다.
- 경고, 정지, 삭제처럼 되돌리기 어려운 동작은 확인 모달을 먼저 띄운다.
- 이름과 제목은 길어질 수 있으므로 `Expanded`와 `TextOverflow.ellipsis`로 오버플로우를 막는다.
- 글자가 없는 아이콘 버튼에는 `Semantics` 라벨이나 `tooltip`을 넣는다. Maestro도 이 라벨로 버튼을 찾는다.
