import 'package:dio/dio.dart';
import 'package:falletter_mobile_admin/core/error/app_error_type.dart';
import 'package:falletter_mobile_admin/core/error/app_exception.dart';
import 'package:falletter_mobile_admin/core/network/question_api.dart';

class FakeQuestionApi extends QuestionApi {
  FakeQuestionApi() : super(Dio());

  bool fails = false;
  AppErrorType failure = AppErrorType.network;

  final List<Map<String, dynamic>> questions = [
    {
      'id': 1,
      'status': 'PENDING',
      'writerId': 10,
      'writerSchoolNumber': '2301',
      'writerName': '학생1',
      'question': '첫 번째 질문',
      'emoji': null,
      'rejectReason': null,
      'createdAt': '2026-01-01T09:00:00',
    },
  ];

  void _failIfNeeded() {
    if (fails) throw AppException(failure, '실패');
  }

  @override
  Future<List<Map<String, dynamic>>> fetchQuestionsRaw({
    required String status,
  }) async {
    _failIfNeeded();
    return questions.where((q) => q['status'] == status).toList();
  }

  @override
  Future<void> approveQuestion(int id) async {
    _failIfNeeded();
    questions.firstWhere((q) => q['id'] == id)['status'] = 'APPROVED';
  }

  @override
  Future<void> rejectQuestion({required int id, required String reason}) async {
    _failIfNeeded();
    questions.firstWhere((q) => q['id'] == id)
      ..['status'] = 'REJECTED'
      ..['rejectReason'] = reason;
  }
}
