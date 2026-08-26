import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/recipe.dart';
import '../data/recipe_repository.dart';
import '../data/tags.dart';
import 'answers.dart';
import 'menu_filter.dart';

/// 同梱 JSON の読み込み。1回読んだら使い回す。
final recipesProvider = FutureProvider<List<Recipe>>(
  (ref) => const RecipeRepository().load(),
);

final answersProvider = NotifierProvider<AnswersNotifier, Answers>(
  AnswersNotifier.new,
);

class AnswersNotifier extends Notifier<Answers> {
  @override
  Answers build() => const Answers();

  void setGenre(Genre value) => state = state.copyWith(genre: value);
  void setProtein(Protein value) => state = state.copyWith(protein: value);
  void setTime(TimeBudget value) => state = state.copyWith(time: value);

  void toggleVegetable(Vegetable value) {
    final next = {...state.vegetables};
    next.contains(value) ? next.remove(value) : next.add(value);
    state = state.copyWith(vegetables: next);
  }

  void clearVegetables() => state = state.copyWith(vegetables: const {});

  void reset() => state = const Answers();
}

/// 「別の案」で何品目を見ているか。
final suggestionIndexProvider = NotifierProvider<SuggestionIndex, int>(
  SuggestionIndex.new,
);

class SuggestionIndex extends Notifier<int> {
  @override
  int build() => 0;

  void next() => state = state + 1;
  void reset() => state = 0;
}

/// 読み込みが終わっていれば絞り込み結果、まだなら null。
final suggestionProvider = Provider<Suggestion?>((ref) {
  final recipes = ref.watch(recipesProvider).valueOrNull;
  if (recipes == null) return null;
  return suggest(recipes, ref.watch(answersProvider));
});
