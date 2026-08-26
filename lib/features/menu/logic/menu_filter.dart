import '../data/recipe.dart';
import 'answers.dart';

/// 該当が無いときに外した条件。外した順に増える。
enum Relaxation {
  vegetables('野菜'),
  time('時間'),
  protein('主菜');

  const Relaxation(this.label);
  final String label;
}

/// 絞り込みの結果。何を外したかを画面に出せるよう、必ず一緒に返す。
class Suggestion {
  const Suggestion({required this.recipes, required this.relaxed});

  final List<Recipe> recipes;
  final Set<Relaxation> relaxed;

  bool get isEmpty => recipes.isEmpty;
}

/// 答えに合う献立を、おすすめ順に返す。
///
/// ジャンルだけは絶対に外さない（和食を選んだ人に中華を出さない）。
/// 該当が0件のときは 野菜 → 時間 → 主菜 の順に条件を外し、外した分を
/// [Suggestion.relaxed] に記録する。
Suggestion suggest(List<Recipe> all, Answers answers) {
  final genre = answers.genre;
  final byGenre = genre == null
      ? all
      : all.where((r) => r.genre == genre).toList();

  // 外す順序。前の段階を維持したまま、次の条件を足して外していく。
  const stages = [
    <Relaxation>{},
    {Relaxation.vegetables},
    {Relaxation.vegetables, Relaxation.time},
    {Relaxation.vegetables, Relaxation.time, Relaxation.protein},
  ];

  for (final relaxed in stages) {
    final matched = byGenre.where((recipe) {
      if (!relaxed.contains(Relaxation.protein) &&
          answers.protein != null &&
          recipe.protein != answers.protein) {
        return false;
      }
      if (!relaxed.contains(Relaxation.time) &&
          answers.time != null &&
          recipe.minutes > answers.time!.maxMinutes) {
        return false;
      }
      if (!relaxed.contains(Relaxation.vegetables) &&
          answers.vegetables.isNotEmpty &&
          !recipe.vegetables.any(answers.vegetables.contains)) {
        return false;
      }
      return true;
    }).toList();

    if (matched.isEmpty) continue;

    // 指定していない条件は「外した」ことにならない（おまかせを選んだ人に
    // 「野菜の条件は外しました」と言わない）。
    final reported = relaxed
        .where(
          (r) => switch (r) {
            Relaxation.vegetables => answers.vegetables.isNotEmpty,
            Relaxation.time => answers.time != null,
            Relaxation.protein => answers.protein != null,
          },
        )
        .toSet();

    matched.sort((a, b) {
      final byScore = _score(b, answers).compareTo(_score(a, answers));
      if (byScore != 0) return byScore;
      final byTime = a.minutes.compareTo(b.minutes);
      if (byTime != 0) return byTime;
      return a.id.compareTo(b.id); // 同点でも並びが揺れないように
    });
    return Suggestion(recipes: matched, relaxed: reported);
  }

  // ジャンルに1品でもあれば必ず上で返る。ここに来るのはデータが壊れているとき。
  return const Suggestion(recipes: [], relaxed: {});
}

/// 頼まれた条件にどれだけ寄っているか。大きいほど上に出る。
int _score(Recipe recipe, Answers answers) {
  var score = 0;
  score += recipe.vegetables.where(answers.vegetables.contains).length * 2;
  if (answers.protein != null && recipe.protein == answers.protein) score += 3;
  final time = answers.time;
  if (time != null && recipe.minutes <= time.maxMinutes) score += 1;
  return score;
}
