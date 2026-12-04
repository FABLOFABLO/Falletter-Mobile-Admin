import 'dart:async';

import 'package:falletter_mobile_admin/core/components/modal/default_modal.dart';
import 'package:falletter_mobile_admin/core/components/modal/ui_model/default_modal_ui_model.dart';
import 'package:falletter_mobile_admin/core/constants/color.dart';
import 'package:falletter_mobile_admin/core/constants/textstyle.dart';
import 'package:falletter_mobile_admin/core/router/router_path.dart';
import 'package:falletter_mobile_admin/feature/auth/presentation/provider/admin_logout_provider.dart';
import 'package:falletter_mobile_admin/feature/auth/presentation/provider/admin_withdraw_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

enum _AccountAction { logout, withdraw }

class CustomAppBar extends ConsumerWidget {
  final String? leftAsset;
  final String? rightAsset;
  final String? title;

  final bool showBack;
  final bool showLogout;
  final bool showReport;
  final bool showWithdraw;

  final double height;
  final EdgeInsetsGeometry padding;

  final VoidCallback? onBack;

  const CustomAppBar({
    super.key,
    this.leftAsset,
    this.rightAsset,
    this.title,
    this.showBack = true,
    this.showLogout = false,
    this.showReport = false,
    this.showWithdraw = false,
    this.height = 40,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
    this.onBack,
  });

  void _showAccountModal(
    BuildContext context,
    WidgetRef ref,
    _AccountAction action,
  ) {
    void run() => unawaited(_runAccountAction(context, ref, action));

    showDialog(
      context: context,
      builder: (_) => action == _AccountAction.withdraw
          ? DefaultModal(
              model: DefaultModalUiModel.withdraw(),
              onConfirmWithdraw: run,
            )
          : DefaultModal(
              model: DefaultModalUiModel.logout(),
              onConfirmLogout: run,
            ),
    );
  }

  Future<void> _runAccountAction(
    BuildContext context,
    WidgetRef ref,
    _AccountAction action,
  ) async {
    final isWithdraw = action == _AccountAction.withdraw;

    try {
      if (isWithdraw) {
        await ref.read(adminWithdrawProvider.notifier).withdraw();
      } else {
        await ref.read(adminLogoutProvider.notifier).logout();
      }
      if (!context.mounted) return;
      context.go(RouterPath.splash);
    } catch (e, st) {
      debugPrint('$action 실패: $e\n$st');
      if (!context.mounted) return;
      final label = isWithdraw ? '회원탈퇴' : '로그아웃';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '$label 중 오류가 발생했어요. 잠시 후 다시 시도해주세요.',
            style: FalletterTextStyle.body2.copyWith(
              color: FalletterColor.white,
            ),
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: FalletterColor.black,
          elevation: 0,
        ),
      );
    }
  }

  Widget _icon({
    required String label,
    required Widget child,
    required VoidCallback onTap,
  }) {
    return Semantics(
      container: true,
      button: true,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(width: 40, height: 40, child: Center(child: child)),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SafeArea(
      child: SizedBox(
        height: height,
        child: Padding(
          padding: padding,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (title != null)
                Text(
                  title!,
                  style: FalletterTextStyle.title3,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              Align(
                alignment: Alignment.centerLeft,
                child: showBack
                    ? _icon(
                        label: '뒤로가기',
                        onTap: () {
                          if (onBack != null) {
                            onBack!();
                            return;
                          }
                          if (context.canPop()) context.pop();
                        },
                        child: const Icon(Symbols.arrow_back_ios, size: 22),
                      )
                    : const SizedBox(width: 40, height: 40),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (showReport)
                      _icon(
                        label: '신고 목록 열기',
                        onTap: () => context.push(RouterPath.report),
                        child: const Icon(
                          Symbols.e911_emergency,
                          color: FalletterColor.red,
                          weight: 600,
                        ),
                      ),
                    if (showLogout)
                      _icon(
                        label: '로그아웃 버튼',
                        onTap: () => _showAccountModal(
                          context,
                          ref,
                          _AccountAction.logout,
                        ),
                        child: Icon(
                          Symbols.logout,
                          size: 22,
                          color: FalletterColor.red,
                          weight: 600,
                        ),
                      ),
                    if (showWithdraw)
                      _icon(
                        label: '회원탈퇴 버튼',
                        onTap: () => _showAccountModal(
                          context,
                          ref,
                          _AccountAction.withdraw,
                        ),
                        child: Icon(
                          Symbols.person_remove_rounded,
                          size: 22,
                          color: FalletterColor.red,
                          weight: 600,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
