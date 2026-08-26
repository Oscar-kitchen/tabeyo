import '../data/tags.dart';

/// 4つの質問の答え。画面をまたいで持ち回る唯一の状態。
class Answers {
  const Answers({
    this.genre,
    this.protein,
    this.vegetables = const {},
    this.time,
  });

  final Genre? genre;
  final Protein? protein;

  /// 空 = 「おまかせ」。
  final Set<Vegetable> vegetables;
  final TimeBudget? time;

  bool get isComplete => genre != null && protein != null && time != null;

  Answers copyWith({
    Genre? genre,
    Protein? protein,
    Set<Vegetable>? vegetables,
    TimeBudget? time,
  }) => Answers(
    genre: genre ?? this.genre,
    protein: protein ?? this.protein,
    vegetables: vegetables ?? this.vegetables,
    time: time ?? this.time,
  );
}
