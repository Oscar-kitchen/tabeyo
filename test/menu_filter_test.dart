import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tabeyo/features/menu/data/recipe.dart';
import 'package:tabeyo/features/menu/data/tags.dart';
import 'package:tabeyo/features/menu/logic/answers.dart';
import 'package:tabeyo/features/menu/logic/menu_filter.dart';

List<Recipe> loadRecipes() {
  final raw = File('assets/recipes.json').readAsStringSync();
  return [
    for (final item in json.decode(raw) as List<dynamic>)
      Recipe.fromJson(item as Map<String, dynamic>),
  ];
}

void main() {
  final recipes = loadRecipes();

  group('データの整合', () {
    test('必須項目がそろい、ID が重複しない', () {
      expect(recipes.length, greaterThanOrEqualTo(18));
      expect(recipes.map((r) => r.id).toSet().length, recipes.length);
      for (final r in recipes) {
        expect(r.name, isNotEmpty, reason: r.id);
        expect(r.note, isNotEmpty, reason: r.id);
        expect(r.tip, isNotEmpty, reason: r.id);
        expect(r.servings, greaterThan(0), reason: r.id);
        expect(r.minutes, greaterThan(0), reason: r.id);
        expect(r.ingredients.length, greaterThanOrEqualTo(3), reason: r.id);
        expect(r.steps.length, greaterThanOrEqualTo(3), reason: r.id);
        expect(
          r.ingredients.any((e) => e.trim().isEmpty),
          isFalse,
          reason: r.id,
        );
        expect(r.steps.any((e) => e.trim().isEmpty), isFalse, reason: r.id);
      }
    });

    test('ジャンル×主菜の9マスがすべて2品以上ある', () {
      for (final genre in Genre.values) {
        for (final protein in Protein.values) {
          final count = recipes
              .where((r) => r.genre == genre && r.protein == protein)
              .length;
          expect(
            count,
            greaterThanOrEqualTo(2),
            reason: '${genre.label}×${protein.label} が $count 品',
          );
        }
      }
    });
  });

  group('絞り込み', () {
    test('野菜おまかせを含む全組み合わせで必ず1品以上出る', () {
      var checked = 0;
      for (final genre in Genre.values) {
        for (final protein in Protein.values) {
          for (final time in TimeBudget.values) {
            for (final vegetables in [
              <Vegetable>{},
              ...Vegetable.values.map((v) => {v}),
              {Vegetable.cabbage, Vegetable.spinach},
            ]) {
              final result = suggest(
                recipes,
                Answers(
                  genre: genre,
                  protein: protein,
                  vegetables: vegetables,
                  time: time,
                ),
              );
              checked++;
              expect(
                result.isEmpty,
                isFalse,
                reason:
                    '${genre.label}/${protein.label}/${time.label}/'
                    '${vegetables.map((v) => v.label).join("・")} が0件',
              );
              // ジャンルだけは何があっても外さない。
              expect(
                result.recipes.every((r) => r.genre == genre),
                isTrue,
                reason: '${genre.label} を選んだのに別ジャンルが出た',
              );
            }
          }
        }
      }
      expect(checked, greaterThan(100));
    });

    test('条件に合う品があるときは何も外さない', () {
      final result = suggest(
        recipes,
        const Answers(
          genre: Genre.japanese,
          protein: Protein.meat,
          vegetables: {Vegetable.onion},
          time: TimeBudget.quick,
        ),
      );
      expect(result.relaxed, isEmpty);
      expect(result.recipes.first.minutes, lessThanOrEqualTo(15));
      expect(result.recipes.first.vegetables, contains(Vegetable.onion));
    });

    test('合う品が無いときは野菜から順に外し、外した分を報告する', () {
      final result = suggest(
        recipes,
        const Answers(
          genre: Genre.western,
          protein: Protein.fish,
          vegetables: {Vegetable.radish}, // 洋食の魚に大根は無い
          time: TimeBudget.quick,
        ),
      );
      expect(result.relaxed, contains(Relaxation.vegetables));
      expect(result.relaxed, isNot(contains(Relaxation.protein)));
      expect(result.recipes, isNotEmpty);
      expect(result.recipes.every((r) => r.protein == Protein.fish), isTrue);
    });

    test('同じ答えなら並び順が変わらない', () {
      const answers = Answers(
        genre: Genre.chinese,
        protein: Protein.eggTofu,
        time: TimeBudget.slow,
      );
      expect(
        suggest(recipes, answers).recipes.map((r) => r.id).toList(),
        suggest(recipes, answers).recipes.map((r) => r.id).toList(),
      );
    });
  });
}
