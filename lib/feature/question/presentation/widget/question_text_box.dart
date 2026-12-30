import 'package:falletter_mobile_admin/core/constants/color.dart';
import 'package:falletter_mobile_admin/core/constants/textstyle.dart';
import 'package:flutter/material.dart';

class QuestionTextBox extends StatelessWidget {
  final String text;

  const QuestionTextBox({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      decoration: BoxDecoration(
        color: FalletterColor.middleWhite,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: FalletterTextStyle.body3.copyWith(height: 20 / 12),
      ),
    );
  }
}
