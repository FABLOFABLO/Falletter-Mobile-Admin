import 'package:falletter_mobile_admin/core/components/button/elevated_button.dart';
import 'package:falletter_mobile_admin/core/components/text_form_field/text_form_field.dart';
import 'package:falletter_mobile_admin/core/constants/color.dart';
import 'package:falletter_mobile_admin/core/constants/textstyle.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// 반려 사유를 입력받는다. 취소하면 null을 반환한다.
Future<String?> showRejectReasonModal(BuildContext context) {
  return showDialog<String>(
    context: context,
    builder: (_) => const RejectReasonModal(),
  );
}

class RejectReasonModal extends StatefulWidget {
  const RejectReasonModal({super.key});

  @override
  State<RejectReasonModal> createState() => _RejectReasonModalState();
}

class _RejectReasonModalState extends State<RejectReasonModal> {
  /// 서버가 받는 최대 길이
  static const _maxLength = 255;

  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final inputStyle = FalletterTextStyle.body4.copyWith(
      fontWeight: FontWeight.w400,
      height: 2,
    );

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        width: 300,
        decoration: BoxDecoration(
          color: FalletterColor.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: FalletterColor.black, width: 2),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(14, 20, 14, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '반려 사유',
                style: FalletterTextStyle.body1.copyWith(
                  fontWeight: FontWeight.w500,
                  height: 20 / 18,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                height: 212,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: FalletterColor.middleWhite,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: CustomTextFormField(
                  controller: _controller,
                  minLines: 9,
                  maxLines: 9,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(_maxLength),
                  ],
                  style: inputStyle,
                  decoration: InputDecoration(
                    hintText: '반려 사유를 작성해주세요',
                    hintStyle: inputStyle.copyWith(
                      color: FalletterColor.gray200,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                spacing: 20,
                children: [
                  Expanded(
                    child: CustomElevatedButton(
                      backgroundColor: FalletterColor.gray500,
                      textColor: FalletterColor.middleWhite,
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('취소'),
                    ),
                  ),
                  Expanded(
                    child: ValueListenableBuilder(
                      valueListenable: _controller,
                      builder: (context, value, _) {
                        final reason = value.text.trim();
                        return CustomElevatedButton(
                          textColor: FalletterColor.middleWhite,
                          onPressed: reason.isEmpty
                              ? null
                              : () => Navigator.of(context).pop(reason),
                          child: const Text('확인'),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
