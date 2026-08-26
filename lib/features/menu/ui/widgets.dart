import 'package:flutter/material.dart';

import '../../../config/app_theme.dart';

/// どの画面も同じ横幅・同じ余白に収める器。
class PageShell extends StatelessWidget {
  const PageShell({super.key, required this.child, this.bottom});

  final Widget child;

  /// 画面下に固定したいボタンなど。
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.contentMaxWidth,
            ),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.md,
                      AppSpacing.lg,
                      AppSpacing.xl,
                    ),
                    child: child,
                  ),
                ),
                if (bottom != null)
                  Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: AppColors.background,
                      border: Border(
                        top: BorderSide(color: AppColors.line, width: 1),
                      ),
                    ),
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.md,
                      AppSpacing.lg,
                      AppSpacing.md,
                    ),
                    child: bottom,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 質問の上に出す「2 / 4」と細い進捗線。
class StepHeader extends StatelessWidget {
  const StepHeader({super.key, required this.step, required this.onBack});

  static const totalSteps = 4;

  final int step;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SizedBox(
              width: 48,
              height: 48,
              child: IconButton(
                onPressed: onBack,
                icon: const Icon(Icons.arrow_back, size: 20),
                color: AppColors.inkMuted,
                tooltip: 'ひとつ前に戻る',
              ),
            ),
            const Spacer(),
            Text(
              '$step / $totalSteps',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: LinearProgressIndicator(
            value: step / totalSteps,
            minHeight: 3,
            backgroundColor: AppColors.line,
            valueColor: const AlwaysStoppedAnimation(AppColors.accent),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
      ],
    );
  }
}

/// 質問文と、その下の補足。
class QuestionTitle extends StatelessWidget {
  const QuestionTitle({super.key, required this.question, this.hint});

  final String question;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(question, style: theme.textTheme.headlineSmall),
        if (hint != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(hint!, style: theme.textTheme.bodySmall),
        ],
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }
}

/// 選択肢1つ。押せる範囲は行全体（高さ 72 以上）。
class ChoiceCard extends StatefulWidget {
  const ChoiceCard({
    super.key,
    required this.label,
    required this.description,
    required this.onTap,
    this.selected = false,
    this.icon,
  });

  final String label;
  final String description;
  final VoidCallback onTap;
  final bool selected;

  /// 選択肢を一目で見分けやすくする小さな絵柄。無くても成立する。
  final IconData? icon;

  @override
  State<ChoiceCard> createState() => _ChoiceCardState();
}

class _ChoiceCardState extends State<ChoiceCard> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selected = widget.selected;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovering = true),
        onExit: (_) => setState(() => _hovering = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          transform: Matrix4.translationValues(0, _hovering ? -1 : 0, 0),
          child: Material(
            color: selected ? AppColors.accentSoft : AppColors.surface,
            borderRadius: BorderRadius.circular(AppSpacing.radius),
            child: InkWell(
              onTap: widget.onTap,
              borderRadius: BorderRadius.circular(AppSpacing.radius),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                constraints: const BoxConstraints(minHeight: 72),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppSpacing.radius),
                  border: Border.all(
                    color: selected
                        ? AppColors.accent
                        : (_hovering ? AppColors.inkMuted : AppColors.line),
                    width: selected ? 2 : 1,
                  ),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.md,
                ),
                child: Row(
                  children: [
                    if (widget.icon != null) ...[
                      Container(
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.accent
                              : AppColors.surfaceMuted,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusSmall,
                          ),
                        ),
                        child: Icon(
                          widget.icon,
                          size: 20,
                          color: selected ? Colors.white : AppColors.inkMuted,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(widget.label, style: theme.textTheme.titleLarge),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            widget.description,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Icon(
                      Icons.chevron_right,
                      size: 20,
                      color: selected ? AppColors.accent : AppColors.inkMuted,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 野菜を選ぶときの札。複数選べる。
class SelectableChip extends StatelessWidget {
  const SelectableChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.accentSoft : AppColors.surface,
      borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
        child: Container(
          // alignment は付けない。Wrap の中では幅いっぱいまで広がってしまい、
          // 札が1行に1つずつ並んでしまう（2026-08-26 に画面で確認）。
          constraints: const BoxConstraints(minHeight: 48, minWidth: 96),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
            border: Border.all(
              color: selected ? AppColors.accent : AppColors.line,
              width: selected ? 2 : 1,
            ),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected) ...[
                const Icon(Icons.check, size: 16, color: AppColors.accent),
                const SizedBox(width: AppSpacing.xs),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.4,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: selected ? AppColors.accent : AppColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
