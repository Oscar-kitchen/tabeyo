import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../config/app_theme.dart';
import '../logic/menu_providers.dart';
import 'widgets.dart';

/// 最初の画面。初めて開いた人が「何ができるか」をここで理解できるようにする。
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    // 一覧を先に読み始めておく（結果画面で待たせないため）。
    ref.watch(recipesProvider);

    return PageShell(
      bottom: FilledButton(
        onPressed: () {
          ref.read(answersProvider.notifier).reset();
          ref.read(suggestionIndexProvider.notifier).reset();
          context.go('/q/genre');
        },
        child: const Text('はじめる'),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpacing.xxl),
          Text('今日、何食べよ', style: theme.textTheme.displaySmall),
          const SizedBox(height: AppSpacing.md),
          Text(
            '4つの質問に答えるだけで、今日の献立をひとつ提案します。'
            '材料と作り方まで出るので、そのまま買い物に行けます。',
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: AppSpacing.xl),
          const _Steps(),
          const SizedBox(height: AppSpacing.xl),
          Text('入力した内容は送信も保存もしません。登録もいりません。', style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _Steps extends StatelessWidget {
  const _Steps();

  static const _items = [
    ('1', 'ジャンルを選ぶ', '和食・中華・洋食'),
    ('2', '主菜を選ぶ', '魚・肉・卵や豆腐'),
    ('3', '入れたい野菜', 'おまかせでも大丈夫'),
    ('4', 'かけられる時間', '15分・30分・じっくり'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radius),
        border: Border.all(color: AppColors.line),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: Column(
        children: [
          for (final (index, (number, title, hint)) in _items.indexed) ...[
            if (index > 0) const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    number,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: AppColors.accent,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: theme.textTheme.titleMedium),
                        Text(hint, style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
