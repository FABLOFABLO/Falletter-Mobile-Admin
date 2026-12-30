import 'package:falletter_mobile_admin/core/network/question_api.dart';
import 'package:falletter_mobile_admin/feature/question/domain/model/question.dart';

class QuestionRepository {
  final QuestionApi api;

  QuestionRepository({required this.api});

  Future<List<Question>> fetchQuestions(QuestionStatus status) async {
    final raw = await api.fetchQuestionsRaw(status: status.apiValue);
    return raw.map(Question.fromJson).toList();
  }

  Future<void> approve(int id) => api.approveQuestion(id);

  Future<void> reject(int id, String reason) =>
      api.rejectQuestion(id: id, reason: reason);
}
