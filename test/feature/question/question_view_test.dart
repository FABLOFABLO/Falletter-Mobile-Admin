import 'package:falletter_mobile_admin/core/components/button/elevated_button.dart';
import 'package:falletter_mobile_admin/core/router/app_router.dart';
import 'package:falletter_mobile_admin/core/router/router_path.dart';
import 'package:falletter_mobile_admin/feature/question/presentation/provider/question_provider.dart';
import 'package:falletter_mobile_admin/feature/splash/presentation/provider/auth_status_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_question_api.dart';

void main() {
  /// 실제 라우터로 승인 탭을 연다.
  Future<void> openQuestions(WidgetTester tester, FakeQuestionApi api) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final container = ProviderContainer(
      overrides: [
        questionApiProvider.overrideWithValue(api),
        authStatusProvider.overrideWith((ref) => Future.any([])),
      ],
    );
    addTearDown(container.dispose);
    final router = container.read(goRouterProvider)..go(RouterPath.question);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder tab(String label) => find.widgetWithText(Tab, label);
  Finder button(String label) =>
      find.widgetWithText(CustomElevatedButton, label);

  testWidgets('제목, 하단 탭, 대기중 질문을 표시한다', (tester) async {
    await openQuestions(tester, FakeQuestionApi());

    expect(find.text('질문 승인'), findsOneWidget);
    expect(find.text('공지'), findsOneWidget);
    expect(find.text('2301 학생1'), findsOneWidget);
    expect(find.text('첫 번째 질문'), findsOneWidget);
  });

  testWidgets('질문이 없으면 안내 문구를 표시한다', (tester) async {
    await openQuestions(tester, FakeQuestionApi());

    await tester.tap(tab('반려'));
    await tester.pumpAndSettle();

    expect(find.text('반려 질문이 없어요.'), findsOneWidget);
  });

  testWidgets('목록을 불러오지 못하면 다시 시도할 수 있다', (tester) async {
    final api = FakeQuestionApi()..fails = true;
    await openQuestions(tester, api);

    api.fails = false;
    await tester.tap(find.text('불러오지 못했습니다. 다시 시도'));
    await tester.pumpAndSettle();

    expect(find.text('첫 번째 질문'), findsOneWidget);
  });

  testWidgets('승인하면 결과를 보여주고 승인 탭으로 옮긴다', (tester) async {
    await openQuestions(tester, FakeQuestionApi());

    await tester.tap(find.text('첫 번째 질문'));
    await tester.pumpAndSettle();
    await tester.tap(button('승인'));
    await tester.pumpAndSettle();

    expect(find.text('승인된 질문입니다'), findsOneWidget);
    expect(button('승인'), findsNothing);

    await tester.tap(find.bySemanticsLabel('뒤로가기'));
    await tester.pumpAndSettle();
    expect(find.text('첫 번째 질문'), findsNothing);

    await tester.tap(tab('승인'));
    await tester.pumpAndSettle();
    expect(find.text('첫 번째 질문'), findsOneWidget);
  });

  testWidgets('사유를 입력해야 반려할 수 있다', (tester) async {
    await openQuestions(tester, FakeQuestionApi());
    await tester.tap(find.text('첫 번째 질문'));
    await tester.pumpAndSettle();

    await tester.tap(button('반려'));
    await tester.pumpAndSettle();
    expect(tester.widget<CustomElevatedButton>(button('확인')).onPressed, isNull);

    await tester.enterText(find.byType(TextField), '적절하지 않은 질문');
    await tester.pump();
    await tester.tap(button('확인'));
    await tester.pumpAndSettle();

    expect(find.text('반려된 질문입니다'), findsOneWidget);
    expect(find.text('적절하지 않은 질문'), findsOneWidget);
  });

  testWidgets('반려 사유는 255자까지만 입력된다', (tester) async {
    await openQuestions(tester, FakeQuestionApi());
    await tester.tap(find.text('첫 번째 질문'));
    await tester.pumpAndSettle();
    await tester.tap(button('반려'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '가' * 300);

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, hasLength(255));
  });

  testWidgets('반려를 취소하면 대기중으로 남는다', (tester) async {
    await openQuestions(tester, FakeQuestionApi());
    await tester.tap(find.text('첫 번째 질문'));
    await tester.pumpAndSettle();

    await tester.tap(button('반려'));
    await tester.pumpAndSettle();
    await tester.tap(button('취소'));
    await tester.pumpAndSettle();

    expect(button('반려'), findsOneWidget);
    expect(button('승인'), findsOneWidget);
  });

  testWidgets('승인에 실패하면 에러를 알리고 버튼을 유지한다', (tester) async {
    final api = FakeQuestionApi();
    await openQuestions(tester, api);
    await tester.tap(find.text('첫 번째 질문'));
    await tester.pumpAndSettle();

    api.fails = true;
    await tester.tap(button('승인'));
    await tester.pumpAndSettle();

    expect(find.byType(SnackBar), findsOneWidget);
    expect(button('승인'), findsOneWidget);
  });
}
