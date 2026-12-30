import 'package:falletter_mobile_admin/core/error/app_error_type.dart';
import 'package:falletter_mobile_admin/core/error/app_exception.dart';
import 'package:falletter_mobile_admin/core/network/dio.dart';
import 'package:falletter_mobile_admin/core/network/question_api.dart';
import 'package:falletter_mobile_admin/feature/question/data/repository/question_repository.dart';
import 'package:falletter_mobile_admin/feature/question/domain/model/question.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final questionApiProvider = Provider<QuestionApi>((ref) {
  return QuestionApi(ref.watch(dioClientProvider).dio);
});

final questionRepositoryProvider = Provider<QuestionRepository>((ref) {
  return QuestionRepository(api: ref.watch(questionApiProvider));
});

/// 상태별 질문 목록
final questionListProvider = FutureProvider.autoDispose
    .family<List<Question>, QuestionStatus>((ref, status) {
      return ref.watch(questionRepositoryProvider).fetchQuestions(status);
    });

/// 질문 상세. 목록에서 받은 [Question]을 초기 상태로 사용한다.
final questionDetailProvider = NotifierProvider.autoDispose
    .family<QuestionDetailNotifier, Question, Question>(
      QuestionDetailNotifier.new,
    );

class QuestionDetailNotifier
    extends AutoDisposeFamilyNotifier<Question, Question> {
  bool _isUpdating = false;

  @override
  Question build(Question arg) => arg;

  Future<void> approve() => _update(
    (repo) => repo.approve(state.id),
    (question) => question.copyWith(status: QuestionStatus.approved),
  );

  Future<void> reject(String reason) => _update(
    (repo) => repo.reject(state.id, reason),
    (question) => question.copyWith(
      status: QuestionStatus.rejected,
      rejectReason: reason,
    ),
  );

  Future<void> _update(
    Future<void> Function(QuestionRepository repo) request,
    Question Function(Question question) apply,
  ) async {
    if (_isUpdating) return;
    _isUpdating = true;
    // 요청 중에 화면을 나가도 목록 갱신까지 끝나도록 유지한다.
    final link = ref.keepAlive();
    try {
      await request(ref.read(questionRepositoryProvider));
      ref.invalidate(questionListProvider);
      state = apply(state);
    } on AppException catch (e) {
      // 다른 관리자가 먼저 처리했거나 삭제된 제안이면 목록이 오래된 것이다.
      if (e.type == AppErrorType.conflict || e.type == AppErrorType.notFound) {
        ref.invalidate(questionListProvider);
      }
      rethrow;
    } finally {
      _isUpdating = false;
      link.close();
    }
  }
}
