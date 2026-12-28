import 'package:dio/dio.dart';
import 'package:falletter_mobile_admin/core/network/admin_user_api.dart';
import 'package:falletter_mobile_admin/feature/students/presentation/provider/students_provider.dart';
import 'package:falletter_mobile_admin/feature/students/presentation/view/students_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAdminUserApi extends AdminUserApi {
  _FakeAdminUserApi() : super(Dio());

  static const _schoolNumbers = ['1101', '1102', '1103', '2101', '2102'];

  Map<String, dynamic> _student(int id) => {
    'id': id,
    'schoolNumber': _schoolNumbers[id],
    'name': '학생$id',
    'gender': 'MALE',
  };

  @override
  Future<Map<String, dynamic>> fetchStudentsRaw({
    required int page,
    required int size,
    List<String>? sort,
  }) async => {
    'totalElements': _schoolNumbers.length,
    'totalPages': 1,
    'content': [for (var id = 0; id < _schoolNumbers.length; id++) _student(id)],
  };

  @override
  Future<Map<String, dynamic>> fetchStudentDetailRaw(int userId) async =>
      _student(userId);
}

void main() {
  testWidgets('선택한 학년에 맞춰 가입 학생 수를 나눠서 표시한다', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          adminUserApiProvider.overrideWithValue(_FakeAdminUserApi()),
        ],
        child: const MaterialApp(home: FalletterStudentsView()),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> toggleGrade(int grade) async {
      await tester.tap(find.byTooltip('학년 필터'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('$grade학년').last);
      await tester.pumpAndSettle();
    }

    expect(find.text('가입 학생 5명'), findsOneWidget);

    await toggleGrade(1);
    expect(find.text('가입 학생 3명'), findsOneWidget);
    expect(find.text('1학년 3명'), findsOneWidget);

    await toggleGrade(2);
    expect(find.text('가입 학생 5명'), findsOneWidget);
    expect(find.text('1학년 3명'), findsOneWidget);
    expect(find.text('2학년 2명'), findsOneWidget);

    await toggleGrade(1);
    expect(find.text('가입 학생 2명'), findsOneWidget);

    await toggleGrade(2);
    await toggleGrade(3);
    expect(find.text('가입 학생 0명'), findsOneWidget);
    expect(find.text('3학년 0명'), findsOneWidget);
  });
}
