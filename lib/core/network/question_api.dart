import 'package:falletter_mobile_admin/core/error/app_error_type.dart';
import 'package:falletter_mobile_admin/core/error/app_exception.dart';
import 'package:flutter/foundation.dart';

/// TODO: 서버 API가 정해지면 Dio 요청으로 교체한다.
///
/// 지금은 디버그 빌드에서만 예시 데이터를 메모리에 두고 동작한다.
/// 예시 데이터가 배포되지 않도록 릴리즈 빌드에서는 에러를 던진다.
/// 필드 이름과 상태 값도 임시이므로 명세에 맞춰 바꿔야 한다.
class QuestionApi {
  late final List<Map<String, dynamic>> _samples = [
    _sample(1, '2301', '학생1', '급식 메뉴를 가장 잘 외울 것 같은 사람은?', 56),
    _sample(2, '2100', '학생2', '갑자기 유명해질 것 같은 사람은?', 54),
    _sample(3, '2400', '학생3', '혼자 망상을 가장 많이 할 것 같은 사람은?', 44),
    _sample(4, '2401', '학생4', '갑자기 전학 갈 것 같은 사람은?', 22),
  ];

  static Map<String, dynamic> _sample(
    int id,
    String schoolNumber,
    String name,
    String content,
    int minutesAgo,
  ) => {
    'id': id,
    'status': 'PENDING',
    'schoolNumber': schoolNumber,
    'name': name,
    'content': content,
    'createdAt': DateTime.now()
        .subtract(Duration(minutes: minutesAgo))
        .toIso8601String(),
  };

  /// [status]: PENDING | REJECTED | APPROVED
  Future<List<Map<String, dynamic>>> fetchQuestionsRaw({
    required String status,
  }) async {
    _ensureDebug();
    return _samples.where((e) => e['status'] == status).map(Map.of).toList();
  }

  Future<void> approveQuestion(int id) async {
    _ensureDebug();
    _find(id)['status'] = 'APPROVED';
  }

  Future<void> rejectQuestion({required int id, required String reason}) async {
    _ensureDebug();
    _find(id)
      ..['status'] = 'REJECTED'
      ..['rejectReason'] = reason;
  }

  Map<String, dynamic> _find(int id) =>
      _samples.firstWhere((e) => e['id'] == id);

  void _ensureDebug() {
    if (!kDebugMode) {
      throw AppException(AppErrorType.unknown, '질문 API가 아직 연결되지 않았습니다.');
    }
  }
}
