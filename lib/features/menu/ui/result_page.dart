import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../config/app_theme.dart';
import '../data/recipe.dart';
import '../logic/menu_filter.dart';
import '../logic/menu_providers.dart';
import 'widgets.dart';

/// 提案画面。1品だけを大きく出し、「別の案」で次の候補に送る。
class ResultPage extends ConsumerWidget {
  const ResultPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recipes = ref.watch(recipesProvider);
    final suggestion = ref.watch(suggestionProvider);
    final index = ref.watch(suggestionIndexProvider);

    return recipes.when(
      loading: () => const _Message(
        title: '献立を探しています',
        body: '少しだけお待ちください。',
        showRestart: false,
      ),
      error: (_, _) => const _Message(
        title: 'レシピを読み込めませんでした',
        body: '通信は使っていないので、再読み込みで直ることがあります。',
      ),
      data: (_) {
        if (suggestion == null || suggestion.isEmpty) {
          return const _Message(
            title: '提案できる献立が見つかりませんでした',
            body: 'お手数ですが、最初からやり直してください。',
          );
        }
        if (index >= suggestion.recipes.length) {
          return _Message(
            title: 'この条件の案は出しきりました',
            body:
                '${suggestion.recipes.length}品ぜんぶお見せしました。'
                '条件を変えると、また別の献立が出てきます。',
          );
        }
        return _Suggestion(
          recipe: suggestion.recipes[index],
          relaxed: suggestion.relaxed,
          position: index + 1,
          total: suggestion.recipes.length,
        );
      },
    );
  }
}

class _Suggestion extends ConsumerWidget {
  const _Suggestion({
    required this.recipe,
    required this.relaxed,
    required this.position,
    required this.total,
  });

  final Recipe recipe;
  final Set<Relaxation> relaxed;
  final int position;
  final int total;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final hasMore = position < total;

    return PageShell(
      bottom: Row(
        children: [
          Expanded(
            child: TextButton(
              onPressed: () {
                ref.read(answersProvider.notifier).reset();
                ref.read(suggestionIndexProvider.notifier).reset();
                context.go('/');
              },
              child: const Text('最初から'),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            flex: 2,
            child: hasMore
                ? FilledButton(
                    onPressed: () =>
                        ref.read(suggestionIndexProvider.notifier).next(),
                    child: Text('別の案を見る（あと${total - position}品）'),
                  )
                // 見終わったあと同じ品に戻しても行き止まりなので、条件を選び直す
                // 側へ送る。答えは残したまま最初の質問から。
                : OutlinedButton(
                    onPressed: () {
                      ref.read(suggestionIndexProvider.notifier).reset();
                      context.go('/q/genre');
                    },
                    child: Text(
                      total == 1 ? '条件を変えて探す' : '条件を変える（$total品ぜんぶ見ました）',
                    ),
                  ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ひとつ前の質問へ戻る導線。ブラウザの戻るだけに頼らない。
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => context.go('/q/time'),
              icon: const Icon(Icons.arrow_back, size: 18),
              label: const Text('時間を選び直す'),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          // 文字サイズを大きくすると1行に収まらないので、折り返して縦に並べる。
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.xs,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Text('こんな献立はいかがですか', style: theme.textTheme.bodySmall),
              Text('$position / $total 品目', style: theme.textTheme.bodySmall),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(recipe.name, style: theme.textTheme.displaySmall),
          const SizedBox(height: AppSpacing.sm),
          Text(recipe.note, style: theme.textTheme.bodyLarge),
          const SizedBox(height: AppSpacing.md),
          _MetaRow(recipe: recipe),
          if (relaxed.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            _RelaxedNotice(relaxed: relaxed),
          ],
          const SizedBox(height: AppSpacing.xl),
          _Section(
            title: '材料',
            trailing: '${recipe.servings}人分',
            child: Column(
              children: [
                for (final (index, item) in recipe.ingredients.indexed) ...[
                  if (index > 0) const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.sm + AppSpacing.xs,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(item, style: theme.textTheme.bodyMedium),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          _Section(
            title: '作り方',
            trailing: '${recipe.steps.length}手順',
            child: Column(
              children: [
                for (final (index, step) in recipe.steps.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 26,
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            '${index + 1}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: AppColors.accent,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(step, style: theme.textTheme.bodyMedium),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            decoration: BoxDecoration(
              color: AppColors.accentSoft,
              borderRadius: BorderRadius.circular(AppSpacing.radius),
            ),
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'おいしく作るために',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: AppColors.accent,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(recipe.tip, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            '加熱時間は目安です。食材の大きさや状態に応じてご判断ください。\n'
            '入力した内容は送信も保存もしていません。',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final labels = [
      '${recipe.minutes}分ほど',
      recipe.genre.label,
      recipe.protein.label,
      ...recipe.vegetables.map((v) => v.label),
    ];
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final label in labels)
          Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm + AppSpacing.xs,
              vertical: AppSpacing.xs + 2,
            ),
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                height: 1.4,
                color: AppColors.inkMuted,
              ),
            ),
          ),
      ],
    );
  }
}

/// 条件を外したときの断り。外したのに黙っているのが一番よくない。
class _RelaxedNotice extends StatelessWidget {
  const _RelaxedNotice({required this.relaxed});

  final Set<Relaxation> relaxed;

  @override
  Widget build(BuildContext context) {
    final names = relaxed.map((r) => r.label).join('と');
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
      ),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 18, color: AppColors.inkMuted),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'ぴったりの献立が無かったので、$namesの条件は外しました。',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.trailing,
    required this.child,
  });

  final String title;
  final String trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            Text(title, style: theme.textTheme.titleLarge),
            Text(trailing, style: theme.textTheme.bodySmall),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        const Divider(height: 1),
        const SizedBox(height: AppSpacing.sm),
        child,
      ],
    );
  }
}

/// 読み込み中・行き止まりのときに出す画面。白いままにしない。
class _Message extends ConsumerWidget {
  const _Message({
    required this.title,
    required this.body,
    this.showRestart = true,
  });

  final String title;
  final String body;
  final bool showRestart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return PageShell(
      bottom: showRestart
          ? FilledButton(
              onPressed: () {
                ref.read(answersProvider.notifier).reset();
                ref.read(suggestionIndexProvider.notifier).reset();
                context.go('/');
              },
              child: const Text('最初から選ぶ'),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpacing.xxl),
          Text(title, style: theme.textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.md),
          Text(body, style: theme.textTheme.bodyLarge),
        ],
      ),
    );
  }
}
