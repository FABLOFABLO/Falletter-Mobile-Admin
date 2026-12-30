import 'package:dio/dio.dart';
import 'package:falletter_mobile_admin/core/error/app_error_type.dart';
import 'package:falletter_mobile_admin/core/error/app_exception.dart';
import 'package:falletter_mobile_admin/core/network/question_api.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<RequestOptions> requests;
  late int statusCode;
  late QuestionApi api;

  setUp(() {
    requests = [];
    statusCode = 204;
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost'))
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requests.add(options);
            final response = Response<dynamic>(
              requestOptions: options,
              statusCode: statusCode,
              data: options.method == 'GET'
                  ? [
                      {'id': 1},
                    ]
                  : null,
            );
            if (statusCode < 400) return handler.resolve(response);
            handler.reject(
              DioException.badResponse(
                statusCode: statusCode,
                requestOptions: options,
                response: response,
              ),
            );
          },
        ),
      );
    api = QuestionApi(dio);
  });

  test('상태를 쿼리로 보내 목록을 조회한다', () async {
    statusCode = 200;

    expect(await api.fetchQuestionsRaw(status: 'PENDING'), [
      {'id': 1},
    ]);
    expect(requests.single.path, '/admin/question/suggestion');
    expect(requests.single.queryParameters, {'status': 'PENDING'});
  });

  test('승인은 본문 없이 PATCH로 보낸다', () async {
    await api.approveQuestion(7);

    expect(requests.single.method, 'PATCH');
    expect(requests.single.path, '/admin/question/suggestion/7/approve');
    expect(requests.single.data, isNull);
  });

  test('반려는 사유를 본문에 담아 PATCH로 보낸다', () async {
    await api.rejectQuestion(id: 7, reason: '이미 있는 질문이에요.');

    expect(requests.single.method, 'PATCH');
    expect(requests.single.path, '/admin/question/suggestion/7/reject');
    expect(requests.single.data, {'reason': '이미 있는 질문이에요.'});
  });

  test('이미 처리된 제안이면 conflict 에러로 바꾼다', () async {
    statusCode = 409;

    await expectLater(
      api.approveQuestion(7),
      throwsA(
        isA<AppException>().having(
          (e) => e.type,
          'type',
          AppErrorType.conflict,
        ),
      ),
    );
  });
}
