import 'package:falletter_mobile_admin/feature/students/domain/model/student_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:falletter_mobile_admin/core/network/admin_user_api.dart';
import 'package:falletter_mobile_admin/core/network/dio.dart';

final adminUserApiProvider = Provider<AdminUserApi>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return AdminUserApi(dioClient.dio);
});

const int _kPageSize = 50;

final studentsListProvider = FutureProvider<PageResponse<StudentSummary>>((
  ref,
) async {
  final api = ref.read(adminUserApiProvider);

  Future<PageResponse<StudentSummary>> fetchPage(int page) async {
    final json = await api.fetchStudentsRaw(page: page, size: _kPageSize);
    return PageResponse.fromJson(json, StudentSummary.fromJson);
  }

  // 검색·학년 필터가 받아온 목록 안에서 동작하므로 모든 페이지를 불러온다.
  final first = await fetchPage(0);
  final rest = await Future.wait([
    for (var page = 1; page < first.totalPages; page++) fetchPage(page),
  ]);

  // 불러오는 사이 목록이 바뀌면 페이지 간에 겹칠 수 있어 id로 중복을 제거한다.
  final studentsById = <int, StudentSummary>{
    for (final page in [first, ...rest])
      for (final student in page.content) student.id: student,
  };

  return PageResponse(
    totalElements: first.totalElements,
    totalPages: first.totalPages,
    size: first.size,
    number: first.number,
    content: studentsById.values.toList(),
  );
});

final studentDetailProvider =
FutureProvider.family<StudentDetail, int>((ref, userId) async {
  final api = ref.read(adminUserApiProvider);
  final json = await api.fetchStudentDetailRaw(userId);
  return StudentDetail.fromJson(json);
});

final userIdNameMapProvider = Provider<Map<int, String>>((ref) {
  final usersAsync = ref.watch(studentsListProvider);

  return usersAsync.maybeWhen(
    data: (page) => {
      for (final s in page.content) s.id: '${s.schoolNumber} ${s.name}',
    },
    orElse: () => const {},
  );
});