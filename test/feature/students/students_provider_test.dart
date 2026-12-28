import 'dart:math';

import 'package:dio/dio.dart';
import 'package:falletter_mobile_admin/core/network/admin_user_api.dart';
import 'package:falletter_mobile_admin/feature/students/presentation/provider/students_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAdminUserApi extends AdminUserApi {
  _FakeAdminUserApi(this.total) : super(Dio());

  final int total;
  final List<int> requestedPages = [];

  @override
  Future<Map<String, dynamic>> fetchStudentsRaw({
    required int page,
    required int size,
    List<String>? sort,
  }) async {
    requestedPages.add(page);
    return {
      'totalElements': total,
      'totalPages': (total / size).ceil(),
      'size': size,
      'number': page,
      'content': [
        for (var id = page * size; id < min(total, (page + 1) * size); id++)
          <String, dynamic>{'id': id, 'name': '학생$id'},
      ],
    };
  }
}

void main() {
  Future<void> expectAllLoaded(int total, List<int> pages) async {
    final api = _FakeAdminUserApi(total);
    final container = ProviderContainer(
      overrides: [adminUserApiProvider.overrideWithValue(api)],
    );
    addTearDown(container.dispose);

    final result = await container.read(studentsListProvider.future);

    expect(result.totalElements, total);
    expect(result.content.map((s) => s.id), List.generate(total, (i) => i));
    expect(api.requestedPages, pages);
  }

  test('50명이 넘으면 모든 페이지를 순서대로 합친다', () async {
    await expectAllLoaded(120, [0, 1, 2]);
  });

  test('50명 이하면 한 번만 요청한다', () async {
    await expectAllLoaded(50, [0]);
  });

  test('학생이 없으면 빈 목록을 반환한다', () async {
    await expectAllLoaded(0, [0]);
  });
}
