import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../config/app_theme.dart';
import '../data/tags.dart';
import '../logic/menu_providers.dart';
import 'widgets.dart';

/// 質問1 — ジャンル。
class GenrePage extends ConsumerWidget {
  const GenrePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(answersProvider).genre;
    return PageShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StepHeader(step: 1, onBack: () => context.go('/')),
          const QuestionTitle(question: '今日は、どの気分ですか'),
          for (final genre in Genre.values)
            ChoiceCard(
              label: genre.label,
              description: genre.description,
              icon: genre.icon,
              selected: selected == genre,
              onTap: () {
                ref.read(answersProvider.notifier).setGenre(genre);
                context.go('/q/protein');
              },
            ),
        ],
      ),
    );
  }
}

/// 質問2 — 主菜。
class ProteinPage extends ConsumerWidget {
  const ProteinPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(answersProvider).protein;
    return PageShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StepHeader(step: 2, onBack: () => context.go('/q/genre')),
          const QuestionTitle(question: '主役は何にしますか'),
          for (final protein in Protein.values)
            ChoiceCard(
              label: protein.label,
              description: protein.description,
              icon: protein.icon,
              selected: selected == protein,
              onTap: () {
                ref.read(answersProvider.notifier).setProtein(protein);
                context.go('/q/vegetables');
              },
            ),
        ],
      ),
    );
  }
}

/// 質問3 — 野菜（複数可・選ばなくてもよい）。
class VegetablesPage extends ConsumerWidget {
  const VegetablesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(answersProvider).vegetables;
    final notifier = ref.read(answersProvider.notifier);

    return PageShell(
      // 選んでいなければ「おまかせ」。同じ意味のボタンを2つ並べない。
      bottom: FilledButton(
        onPressed: () => context.go('/q/time'),
        child: Text(
          selected.isEmpty ? 'おまかせで進む' : '次へ（${selected.length}品選択中）',
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StepHeader(step: 3, onBack: () => context.go('/q/protein')),
          const QuestionTitle(
            question: '入れたい野菜はありますか',
            hint: 'いくつでも選べます。冷蔵庫にあるものを選んでください。',
          ),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final vegetable in Vegetable.values)
                SelectableChip(
                  label: vegetable.label,
                  selected: selected.contains(vegetable),
                  onTap: () => notifier.toggleVegetable(vegetable),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 質問4 — 時間。
class TimePage extends ConsumerWidget {
  const TimePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(answersProvider).time;
    return PageShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StepHeader(step: 4, onBack: () => context.go('/q/vegetables')),
          const QuestionTitle(question: '今日はどのくらい時間をかけられますか'),
          for (final time in TimeBudget.values)
            ChoiceCard(
              label: time.label,
              description: '${time.maxMinutes}分以内でできるもの',
              icon: Icons.timer_outlined,
              selected: selected == time,
              onTap: () {
                ref.read(answersProvider.notifier).setTime(time);
                ref.read(suggestionIndexProvider.notifier).reset();
                context.go('/result');
              },
            ),
        ],
      ),
    );
  }
}
