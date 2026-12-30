import 'package:falletter_mobile_admin/core/components/tab_bar/custom_tab_bar.dart';
import 'package:falletter_mobile_admin/core/constants/color.dart';
import 'package:falletter_mobile_admin/core/constants/textstyle.dart';
import 'package:falletter_mobile_admin/core/router/router_path.dart';
import 'package:falletter_mobile_admin/feature/question/domain/model/question.dart';
import 'package:falletter_mobile_admin/feature/question/presentation/provider/question_provider.dart';
import 'package:falletter_mobile_admin/feature/question/presentation/widget/question_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class QuestionListView extends ConsumerStatefulWidget {
  const QuestionListView({super.key});

  @override
  ConsumerState<QuestionListView> createState() => _QuestionListViewState();
}

class _QuestionListViewState extends ConsumerState<QuestionListView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: QuestionStatus.values.length,
      vsync: this,
    )..addListener(_onTabChanged);
  }

  void _onTabChanged() => setState(() {});

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final status = QuestionStatus.values[_tabController.index];
    final questionsAsync = ref.watch(questionListProvider(status));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          const SizedBox(height: 19),
          CustomTabBar(
            controller: _tabController,
            labels: [for (final s in QuestionStatus.values) s.label],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: questionsAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: FalletterColor.white),
              ),
              error: (_, __) => Center(
                child: TextButton(
                  onPressed: () => ref.invalidate(questionListProvider(status)),
                  child: const Text('불러오지 못했습니다. 다시 시도'),
                ),
              ),
              data: (questions) => _buildList(status, questions),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(QuestionStatus status, List<Question> questions) {
    return RefreshIndicator(
      color: FalletterColor.black,
      backgroundColor: FalletterColor.middleWhite,
      strokeWidth: 2.5,
      displacement: 28,
      edgeOffset: 8,
      onRefresh: () async {
        ref.invalidate(questionListProvider(status));
        try {
          await ref.read(questionListProvider(status).future);
        } catch (_) {
          // 실패는 목록 자리의 에러 화면이 보여준다.
        }
      },
      child: questions.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                const SizedBox(height: 200),
                Center(
                  child: Text(
                    '${status.label} 질문이 없어요.',
                    style: FalletterTextStyle.body2,
                  ),
                ),
              ],
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 20),
              itemCount: questions.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final question = questions[index];
                return QuestionCard(
                  question: question,
                  onTap: () =>
                      context.push(RouterPath.questionDetail, extra: question),
                );
              },
            ),
    );
  }
}
