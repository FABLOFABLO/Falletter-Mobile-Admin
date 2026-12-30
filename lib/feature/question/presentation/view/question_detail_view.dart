import 'package:falletter_mobile_admin/core/components/app_bar/custom_app_bar.dart';
import 'package:falletter_mobile_admin/core/components/snackbar/error_snackbar.dart';
import 'package:falletter_mobile_admin/core/constants/color.dart';
import 'package:falletter_mobile_admin/feature/question/domain/model/question.dart';
import 'package:falletter_mobile_admin/feature/question/presentation/provider/question_provider.dart';
import 'package:falletter_mobile_admin/feature/question/presentation/widget/question_decision_button.dart';
import 'package:falletter_mobile_admin/feature/question/presentation/widget/question_text_box.dart';
import 'package:falletter_mobile_admin/feature/question/presentation/widget/reject_reason_modal.dart';
import 'package:falletter_mobile_admin/feature/report/presentation/widget/report_card.dart';
import 'package:falletter_mobile_admin/feature/report/presentation/widget/report_detail_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class QuestionDetailView extends ConsumerWidget {
  final Question question;

  const QuestionDetailView({super.key, required this.question});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = questionDetailProvider(this.question);
    final question = ref.watch(provider);
    final rejectReason = question.rejectReason;

    Future<void> run(Future<void> Function() action) async {
      try {
        await action();
      } catch (e) {
        if (context.mounted) showErrorSnackBar(context, e);
      }
    }

    Future<void> onReject() async {
      final reason = await showRejectReasonModal(context);
      if (reason == null || !context.mounted) return;
      await run(() => ref.read(provider.notifier).reject(reason));
    }

    return Scaffold(
      backgroundColor: FalletterColor.background,
      body: SafeArea(
        child: Column(
          children: [
            const CustomAppBar(showBack: true, title: '질문 승인 상세'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 22,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 32,
                  children: [
                    ReportSection(
                      label: '질문자',
                      child: ReportCard(studentInfo: question.author),
                    ),
                    ReportSection(
                      label: '제안 질문',
                      child: QuestionTextBox(text: question.displayText),
                    ),
                    if (question.status == QuestionStatus.rejected &&
                        rejectReason != null)
                      ReportSection(
                        label: '반려 사유',
                        child: QuestionTextBox(text: rejectReason),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
              child: QuestionDecisionButton(
                status: question.status,
                onReject: onReject,
                onApprove: () => run(ref.read(provider.notifier).approve),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
