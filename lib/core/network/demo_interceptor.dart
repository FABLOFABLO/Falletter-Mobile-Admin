import 'package:dio/dio.dart';
import 'package:falletter_mobile_admin/core/network/api_endpoints.dart';
import 'package:flutter/foundation.dart';

/// 스토어 스크린샷용 예시 데이터.
/// 디버그 모드에서 `--dart-define=DEMO=true`로 실행할 때만 켜진다.
const bool isDemoMode = kDebugMode && bool.fromEnvironment('DEMO');

class DemoInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // 데모 중 실제 계정이 탈퇴되지 않도록 탈퇴 요청은 서버로 보내지 않는다.
    if (options.path == ApiEndpoints.withdraw) {
      handler.resolve(Response(requestOptions: options, statusCode: 200));
      return;
    }

    // 로그인/토큰 갱신 등 인증 요청만 실제 서버로 보낸다.
    if (options.path.contains('/auth/')) {
      handler.next(options);
      return;
    }

    // 그 외 요청은 실제 서버로 보내지 않는다.
    final data = options.method == 'GET'
        ? _get(options.path)
        : <String, dynamic>{};
    handler.resolve(
      Response(requestOptions: options, statusCode: 200, data: data),
    );
  }

  dynamic _get(String path) {
    final last = int.tryParse(path.split('/').last);

    if (path == '/admin/letter/unpassed') return _letters;
    if (path.startsWith('/admin/letter/unpassed/')) {
      return _byId(_letters, last);
    }
    if (path == '/admin/community/posts') return _posts;
    if (path.startsWith('/community/posts/')) {
      return <String, dynamic>{
        ..._byId(_posts, last),
        'comment': <Map<String, dynamic>>[],
      };
    }
    if (path == '/admin/user/all') {
      return <String, dynamic>{
        'totalElements': _students.length,
        'totalPages': 1,
        'size': 50,
        'number': 0,
        'content': _students,
      };
    }
    if (path.startsWith('/admin/user/')) {
      return <String, dynamic>{
        ..._byId(_students, last),
        'suspends': <Map<String, dynamic>>[],
      };
    }
    if (path == '/admin/notice') return _notices;
    if (path.startsWith('/admin/notice/')) return _byId(_notices, last);
    return <dynamic>[];
  }

  Map<String, dynamic> _byId(List<Map<String, dynamic>> list, int? id) =>
      list.firstWhere((e) => e['id'] == id, orElse: () => list.first);
}

String _ago(Duration d) => DateTime.now().subtract(d).toIso8601String();

String _utcAgo(Duration d) =>
    DateTime.now().toUtc().subtract(d).toIso8601String();

const _names = ['홍길동', '김하늘', '이바다', '박새롬', '최가온', '정다온', '한여름', '윤슬기'];

final _students = <Map<String, dynamic>>[
  for (var i = 0; i < _names.length; i++)
    <String, dynamic>{
      'id': i + 1,
      'schoolNumber': '24${(i + 1).toString().padLeft(2, '0')}',
      'name': _names[i],
      'profileImage': null,
      'gender': i.isEven ? 'MALE' : 'FEMALE',
      'warningCount': 0,
    },
];

final _letters = <Map<String, dynamic>>[
  for (var i = 0; i < 5; i++)
    <String, dynamic>{
      'id': i + 1,
      'content': '예시 레터 내용입니다.',
      'isPassed': false,
      'senderId': i + 1,
      'receptionId': i + 4,
      'createdAt': _ago(Duration(days: i)),
    },
];

Map<String, dynamic> _post(int id, String title, String content, int comments) =>
    <String, dynamic>{
      'id': id,
      'title': title,
      'content': content,
      'author': <String, dynamic>{'userId': id, 'name': _names[id - 1]},
      'createdAt': _ago(Duration(days: id - 1)),
      'commentCount': comments,
      'isDeleted': false,
    };

final _posts = <Map<String, dynamic>>[
  _post(1, '오늘 급식 맛있었어요', '다음에도 또 나왔으면 좋겠어요.', 3),
  _post(2, '분실물 찾아가세요', '2층 복도에서 파란색 필통을 주웠어요.', 1),
  _post(3, '동아리 부원 모집', '함께 앱을 만들 친구를 찾고 있어요.', 5),
  _post(4, '도서관 이용 시간 질문', '저녁에도 이용할 수 있나요?', 2),
  _post(5, '체육대회 응원해요', '모두 다치지 말고 즐겁게 참여해요.', 4),
  _post(6, '스터디 같이 하실 분', '방과 후에 자격증 공부를 해요.', 0),
];

Map<String, dynamic> _notice(int id, String title, String content) =>
    <String, dynamic>{
      'id': id,
      'title': title,
      'content': content,
      'authorName': _names[id - 1],
      'createdAt': _utcAgo(Duration(days: id - 1, hours: 1)),
    };

final _notices = <Map<String, dynamic>>[
  _notice(1, '커뮤니티 이용 안내', '서로를 존중하는 말을 사용해 주세요.'),
  _notice(2, '서비스 점검 안내', '점검 시간에는 일부 기능을 이용할 수 없습니다.'),
  _notice(3, '레터 작성 수칙', '개인정보가 담긴 내용은 작성하지 말아 주세요.'),
  _notice(4, '신고 기능 안내', '부적절한 게시글은 신고해 주세요.'),
];
