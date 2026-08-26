import 'tags.dart';

/// 献立1品。`assets/recipes.json` の1要素に対応する。
class Recipe {
  const Recipe({
    required this.id,
    required this.name,
    required this.note,
    required this.genre,
    required this.protein,
    required this.vegetables,
    required this.minutes,
    required this.servings,
    required this.ingredients,
    required this.steps,
    required this.tip,
  });

  final String id;
  final String name;

  /// 一覧で料理名の下に出す1行。
  final String note;
  final Genre genre;
  final Protein protein;
  final Set<Vegetable> vegetables;

  /// 目安の所要時間（分）。
  final int minutes;
  final int servings;
  final List<String> ingredients;
  final List<String> steps;

  /// 仕上がりが変わるひとこと。
  final String tip;

  /// JSON が語彙どおりでないときは投げる。読み込み時に必ず気づくようにするため、
  /// 握り潰して既定値に落とさない。
  factory Recipe.fromJson(Map<String, dynamic> json) {
    T need<T>(String key) {
      final value = json[key];
      if (value == null) throw FormatException('$key がありません: ${json['id']}');
      if (value is! T) throw FormatException('$key の型が違います: ${json['id']}');
      return value;
    }

    final genre = genreFromLabel(need<String>('genre'));
    if (genre == null) {
      throw FormatException('genre が語彙にありません: ${json['genre']}');
    }
    final protein = proteinFromLabel(need<String>('protein'));
    if (protein == null) {
      throw FormatException('protein が語彙にありません: ${json['protein']}');
    }
    final vegetables = <Vegetable>{};
    for (final raw in need<List<dynamic>>('vegetables')) {
      final vegetable = vegetableFromLabel(raw as String);
      if (vegetable == null) {
        throw FormatException('vegetables が語彙にありません: $raw');
      }
      vegetables.add(vegetable);
    }

    return Recipe(
      id: need<String>('id'),
      name: need<String>('name'),
      note: need<String>('note'),
      genre: genre,
      protein: protein,
      vegetables: vegetables,
      minutes: need<int>('minutes'),
      servings: need<int>('servings'),
      ingredients: need<List<dynamic>>('ingredients').cast<String>(),
      steps: need<List<dynamic>>('steps').cast<String>(),
      tip: need<String>('tip'),
    );
  }
}
