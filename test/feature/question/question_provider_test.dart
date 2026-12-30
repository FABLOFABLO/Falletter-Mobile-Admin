import 'package:falletter_mobile_admin/core/error/app_error_type.dart';
import 'package:falletter_mobile_admin/core/error/app_exception.dart';
import 'package:falletter_mobile_admin/feature/question/domain/model/question.dart';
import 'package:falletter_mobile_admin/feature/question/presentation/provider/question_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_question_api.dart';

void main() {
  late FakeQuestionApi api;
  late ProviderContainer container;

  setUp(() {
    api = FakeQuestionApi();
    container = ProviderContainer(
      overrides: [questionApiProvider.overrideWithValue(api)],
    );
    addTearDown(container.dispose);
  });

  Future<List<Question>> fetch(QuestionStatus status) =>
      container.read(questionListProvider(status).future);

  test('응답을 질문 모델로 변환한다', () async {
    final question = (await fetch(QuestionStatus.pending)).single;

    expect(question.author, '2301 학생1');
    expect(question.content, '첫 번째 질문');
    expect(question.status, QuestionStatus.pending);
    expect(await fetch(QuestionStatus.approved), isEmpty);
  });

  test('이모지가 있으면 질문 앞에 붙여 표시한다', () async {
    api.questions.single['emoji'] = '✈️';

    final question = (await fetch(QuestionStatus.pending)).single;

    expect(question.displayText, '✈️ 첫 번째 질문');
    expect(
      question.copyWith(status: QuestionStatus.approved).displayText,
      '✈️ 첫 번째 질문',
    );
  });

  test('승인하면 상태가 바뀌고 목록을 다시 불러온다', () async {
    final question = (await fetch(QuestionStatus.pending)).single;
    final provider = questionDetailProvider(question);
    container.listen(provider, (_, __) {});
    container.listen(questionListProvider(QuestionStatus.pending), (_, __) {});

    await container.read(provider.notifier).approve();

    expect(container.read(provider).status, QuestionStatus.approved);
    expect(await fetch(QuestionStatus.pending), isEmpty);
    expect(await fetch(QuestionStatus.approved), hasLength(1));
  });

  test('반려하면 사유를 함께 저장한다', () async {
    final question = (await fetch(QuestionStatus.pending)).single;
    final provider = questionDetailProvider(question);
    container.listen(provider, (_, __) {});

    await container.read(provider.notifier).reject('부적절함');

    expect(container.read(provider).rejectReason, '부적절함');
    expect((await fetch(QuestionStatus.rejected)).single.rejectReason, '부적절함');
  });

  test('요청이 실패하면 대기중 상태를 유지하고 에러를 전달한다', () async {
    final question = (await fetch(QuestionStatus.pending)).single;
    final provider = questionDetailProvider(question);
    container.listen(provider, (_, __) {});
    api.fails = true;

    await expectLater(
      container.read(provider.notifier).approve(),
      throwsA(isA<AppException>()),
    );
    expect(container.read(provider).status, QuestionStatus.pending);
  });

  test('이미 처리된 질문이면 목록을 다시 불러온다', () async {
    final question = (await fetch(QuestionStatus.pending)).single;
    final provider = questionDetailProvider(question);
    container.listen(provider, (_, __) {});
    container.listen(questionListProvider(QuestionStatus.pending), (_, __) {});
    api
      ..fails = true
      ..failure = AppErrorType.conflict
      ..questions.single['status'] = 'APPROVED';

    await expectLater(
      container.read(provider.notifier).approve(),
      throwsA(isA<AppException>()),
    );
    api.fails = false;

    expect(await fetch(QuestionStatus.pending), isEmpty);
  });
}
