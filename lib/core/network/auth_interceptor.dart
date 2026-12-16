import 'dart:async';
import 'package:dio/dio.dart';
import 'package:falletter_mobile_admin/core/network/auth_api.dart';
import 'package:falletter_mobile_admin/core/util/jwt_utils.dart';
import 'package:falletter_mobile_admin/feature/auth/data/datasource/token_storage.dart';

class AuthInterceptor extends Interceptor {
  final Dio _dio;
  final TokenStorage _storage;
  final AuthApi _authApi;

  AuthInterceptor({
    required Dio dio,
    required TokenStorage storage,
    required AuthApi authApi,
  }) : _dio = dio,
       _storage = storage,
       _authApi = authApi;

  /// 토큰 갱신 후 다시 보낸 요청에 붙이는 표시. 한 번만 재시도하기 위해 쓴다.
  static const _retriedKey = 'authRetried';

  bool _refreshing = false;
  final List<Completer<String>> _waiters = [];

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.path.contains('/auth/refresh')) {
      return handler.next(options);
    }

    final access = await _storage.readAccessToken();
    if (access != null && access.isNotEmpty && !JwtUtils.isExpired(access)) {
      options.headers['Authorization'] = 'Bearer $access';
      return handler.next(options);
    }

    // 액세스 토큰이 만료됐으면, 리프레시 토큰으로 먼저 갱신하고 보낸다.
    // 서버는 토큰 없는 요청에 401이 아니라 403을 돌려주기 때문이다.
    final refresh = await _storage.readRefreshToken();
    if (refresh != null && refresh.isNotEmpty && !JwtUtils.isExpired(refresh)) {
      try {
        final newAccess = await _getNewAccessToken(refresh);
        options.headers['Authorization'] = 'Bearer $newAccess';
      } catch (_) {
        await _storage.clear();
      }
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final status = err.response?.statusCode;
    final req = err.requestOptions;

    // 서버는 토큰이 없거나 잘못되면 403을 돌려주므로 401과 함께 처리한다.
    if (status != 401 && status != 403) return handler.next(err);

    if (req.path.contains('/auth/refresh')) {
      await _storage.clear();
      return handler.next(err);
    }

    // 로그인/회원가입 등 인증 요청의 실패나, 이미 재시도한 요청은 그대로 돌려준다.
    if (req.path.contains('/auth/') || req.extra[_retriedKey] == true) {
      return handler.next(err);
    }

    final refresh = await _storage.readRefreshToken();
    if (refresh == null || refresh.isEmpty || JwtUtils.isExpired(refresh)) {
      await _storage.clear();
      return handler.next(err);
    }

    final String newAccess;
    try {
      newAccess = await _getNewAccessToken(refresh);
    } catch (_) {
      await _storage.clear();
      return handler.next(err);
    }

    req.extra[_retriedKey] = true;
    req.headers['Authorization'] = 'Bearer $newAccess';

    try {
      final response = await _dio.fetch(req);
      return handler.resolve(response);
    } on DioException catch (e) {
      // 재시도도 실패했다면 (예: 진짜 권한 없음) 그 에러를 그대로 돌려준다.
      return handler.next(e);
    }
  }

  Future<String> _getNewAccessToken(String refreshToken) async {
    if (_refreshing) {
      final c = Completer<String>();
      _waiters.add(c);
      return c.future;
    }

    _refreshing = true;
    try {
      final data = await _authApi.refresh(refreshToken);

      final newAccess = data['accessToken'] as String;
      final newRefresh = data['refreshToken'] as String;

      await _storage.saveTokens(
        accessToken: newAccess,
        refreshToken: newRefresh,
      );

      for (final w in _waiters) {
        if (!w.isCompleted) w.complete(newAccess);
      }
      _waiters.clear();

      return newAccess;
    } catch (e) {
      for (final w in _waiters) {
        if (!w.isCompleted) w.completeError(e);
      }
      _waiters.clear();
      rethrow;
    } finally {
      _refreshing = false;
    }
  }
}
