import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../config/app_theme.dart';
import '../data/recipe.dart';
import '../logic/menu_filter.dart';
import '../logic/menu_providers.dart';
import 'widgets.dart';

/// 提案画面。1品だけを大きく出し、「別の案」で次の候補に送る。
///
/// 候補を出しきったら行き止まりにせず、最初の1品目から周回する。何周目かは
/// 画面に小さく出す（黙って同じ品を繰り返すと壊れて見えるため）。
class ResultPage extends ConsumerWidget {
  const ResultPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recipes = ref.watch(recipesProvider);
    final suggestion = ref.watch(suggestionProvider);
    final tapCount = ref.watch(suggestionIndexProvider);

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
        final total = suggestion.recipes.length;
        final index = tapCount % total;
        final lap = tapCount ~/ total;
        return _Suggestion(
          key: ValueKey(tapCount),
          recipe: suggestion.recipes[index],
          relaxed: suggestion.relaxed,
          position: index + 1,
          total: total,
          lap: lap,
        );
      },
    );
  }
}

class _Suggestion extends ConsumerWidget {
  const _Suggestion({
    super.key,
    required this.recipe,
    required this.relaxed,
    required this.position,
    required this.total,
    required this.lap,
  });

  final Recipe recipe;
  final Set<Relaxation> relaxed;
  final int position;
  final int total;
  final int lap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return PageShell(
      // 横幅の狭い端末でもボタンの文字が折り返さないよう、左右均等ではなく
      // 左ボタンをやや狭く、余白も詰めて確保する。
      bottom: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              ),
              onPressed: () {
                ref.read(suggestionIndexProvider.notifier).reset();
                context.go('/q/genre');
              },
              child: const Text('条件を変える'),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            flex: 2,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              ),
              onPressed: () =>
                  ref.read(suggestionIndexProvider.notifier).next(),
              icon: const Icon(Icons.refresh, size: 18),
              label: Text(total == 1 ? 'もう一度見る' : '別の案を見る'),
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ひとつ前の質問へ戻る導線。ブラウザの戻るだけに頼らない。
          // 文字サイズを大きくすると横に並びきらないので、折り返す。
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            runSpacing: AppSpacing.xs,
            children: [
              TextButton.icon(
                onPressed: () => context.go('/q/time'),
                icon: const Icon(Icons.arrow_back, size: 18),
                label: const Text('時間を選び直す'),
              ),
              TextButton(
                onPressed: () {
                  ref.read(answersProvider.notifier).reset();
                  ref.read(suggestionIndexProvider.notifier).reset();
                  context.go('/');
                },
                child: const Text('最初から'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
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
          if (lap >= 1) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              '$total品を一巡しました。気分が変わらなければ「条件を変える」もどうぞ。',
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.accent,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          _GenreTag(genre: recipe.genre.label),
          const SizedBox(height: AppSpacing.sm),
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
          _SourceLink(recipe: recipe),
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

/// 料理名の上の、ジャンルの小さな札。結果画面が何ジャンルか一目でわかるように。
class _GenreTag extends StatelessWidget {
  const _GenreTag({required this.genre});

  final String genre;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.accent,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Text(
        genre,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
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

/// 同じ料理の作り方をもっと見たい人向けの外部リンク。
///
/// レシピ本文は自分の言葉で書いているので「引用元」ではなく、実在する
/// 人気レシピサイトへの比較用リンク。押すと新しいタブで開き、このアプリの
/// 画面遷移や状態は変えない。
class _SourceLink extends StatelessWidget {
  const _SourceLink({required this.recipe});

  final Recipe recipe;

  Future<void> _open(BuildContext context) async {
    final opened = await launchUrl(
      Uri.parse(recipe.sourceUrl),
      webOnlyWindowName: '_blank',
    );
    // ポップアップブロックなどで開けなかった場合、押しても何も起きなかった
    // ように見せない。
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('リンクを開けませんでした。ポップアップの許可をご確認ください。')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
        onTap: () => _open(context),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.line),
            borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              const Icon(
                Icons.open_in_new,
                size: 16,
                color: AppColors.inkMuted,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  '同じ料理の作り方をもっと見る（${recipe.sourceName}）',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: AppColors.ink),
                ),
              ),
            ],
          ),
        ),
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
          if (!showRestart) ...[
            const SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: AppColors.accent,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
          Text(title, style: theme.textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.md),
          Text(body, style: theme.textTheme.bodyLarge),
        ],
      ),
    );
  }
}
