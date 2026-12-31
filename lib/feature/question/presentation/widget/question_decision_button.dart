import 'package:falletter_mobile_admin/core/components/button/elevated_button.dart';
import 'package:falletter_mobile_admin/core/constants/color.dart';
import 'package:falletter_mobile_admin/core/constants/textstyle.dart';
import 'package:falletter_mobile_admin/feature/question/domain/model/question.dart';
import 'package:flutter/material.dart';

/// 대기중이면 거절/승인 버튼을, 이미 처리됐으면 결과 문구를 보여준다.
class QuestionDecisionButton extends StatelessWidget {
  final QuestionStatus status;
  final VoidCallback onReject;
  final VoidCallback onApprove;

  const QuestionDecisionButton({
    super.key,
    required this.status,
    required this.onReject,
    required this.onApprove,
  });

  @override
  Widget build(BuildContext context) {
    final resultMessage = status.resultMessage;

    if (resultMessage != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: Text(
            resultMessage,
            style: FalletterTextStyle.body2.copyWith(
              height: 20 / 14,
              color: FalletterColor.gray200,
            ),
          ),
        ),
      );
    }

    return Row(
      spacing: 14,
      children: [
        Expanded(
          child: CustomElevatedButton(
            textColor: FalletterColor.red,
            backgroundColor: FalletterColor.background,
            border: const BorderSide(color: FalletterColor.red),
            onPressed: onReject,
            child: const Text('거절'),
          ),
        ),
        Expanded(
          child: CustomElevatedButton(
            textColor: FalletterColor.middleWhite,
            backgroundColor: FalletterColor.black,
            onPressed: onApprove,
            child: const Text('승인'),
          ),
        ),
      ],
    );
  }
}
