import 'package:dio/dio.dart';
import 'package:falletter_mobile_admin/core/error/dio_error_mapper.dart';
import 'package:falletter_mobile_admin/core/network/api_endpoints.dart';

class QuestionApi {
  final Dio _dio;

  QuestionApi(this._dio);

  /// 제안 질문 목록 조회 (최신순). [status]: PENDING | REJECTED | APPROVED
  Future<List<Map<String, dynamic>>> fetchQuestionsRaw({
    required String status,
  }) => guardListApi(empty: [], () async {
    final res = await _dio.get(
      ApiEndpoints.questionSuggestion,
      queryParameters: {'status': status},
    );
    final List data = res.data as List;
    return data.map((e) => (e as Map).cast<String, dynamic>()).toList();
  });

  /// 승인. 질문이 등록되고 제안자에게 브릭이 지급된다.
  Future<void> approveQuestion(int id) => guardApi(() async {
    await _dio.patch(ApiEndpoints.questionSuggestionApprove(id.toString()));
  });

  /// 반려. [reason]은 255자까지
  Future<void> rejectQuestion({required int id, required String reason}) =>
      guardApi(() async {
        await _dio.patch(
          ApiEndpoints.questionSuggestionReject(id.toString()),
          data: {'reason': reason},
        );
      });
}
