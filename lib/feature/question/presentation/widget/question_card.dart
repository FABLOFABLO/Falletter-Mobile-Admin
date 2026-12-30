import 'package:falletter_mobile_admin/core/constants/color.dart';
import 'package:falletter_mobile_admin/core/constants/textstyle.dart';
import 'package:falletter_mobile_admin/core/util/date_format.dart';
import 'package:falletter_mobile_admin/feature/question/domain/model/question.dart';
import 'package:flutter/material.dart';

class QuestionCard extends StatelessWidget {
  final Question question;
  final VoidCallback onTap;

  const QuestionCard({super.key, required this.question, required this.onTap});

  static final _metaStyle = FalletterTextStyle.body3.copyWith(
    height: 20 / 12,
    color: FalletterColor.gray200,
  );
  static final _contentStyle = FalletterTextStyle.subTitle2.copyWith(
    height: 20 / 16,
  );

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: FalletterColor.middleWhite,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Row(
              spacing: 8,
              children: [
                Flexible(
                  child: Text(
                    question.author,
                    style: _metaStyle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  DateFormatter.relative(question.createdAt),
                  style: _metaStyle,
                ),
              ],
            ),
            Text(
              question.displayText,
              style: _contentStyle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
