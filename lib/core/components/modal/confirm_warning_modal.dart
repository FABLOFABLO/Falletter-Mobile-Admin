import 'package:falletter_mobile_admin/core/components/modal/default_modal.dart';
import 'package:falletter_mobile_admin/core/components/modal/ui_model/default_modal_ui_model.dart';
import 'package:flutter/material.dart';

/// 경고를 주기 전에 확인을 받는다.
/// 확인을 눌렀고 화면이 아직 살아 있을 때만 true를 반환한다.
Future<bool> confirmWarning(BuildContext context) async {
  var confirmed = false;
  await showDialog<void>(
    context: context,
    builder: (_) => DefaultModal(
      model: DefaultModalUiModel.warn(),
      onConfirmWarn: () => confirmed = true,
    ),
  );
  return confirmed && context.mounted;
}
