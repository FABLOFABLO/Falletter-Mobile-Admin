import 'package:falletter_mobile_admin/feature/auth/data/repository/admin_auth_repository.dart';
import 'package:falletter_mobile_admin/feature/splash/presentation/provider/auth_status_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final adminWithdrawProvider =
    StateNotifierProvider<AdminWithdrawNotifier, AsyncValue<void>>(
      (ref) => AdminWithdrawNotifier(ref),
    );

class AdminWithdrawNotifier extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;

  AdminWithdrawNotifier(this._ref) : super(const AsyncData(null));

  Future<void> withdraw() async {
    state = const AsyncLoading();
    try {
      final repo = _ref.read(adminAuthRepositoryProvider);
      await repo.withdraw();
      final storage = _ref.read(tokenStorageProvider);
      await storage.clear();
      _ref.invalidate(authStatusProvider);
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }
}
