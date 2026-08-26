import 'dart:convert';

import 'package:flutter/services.dart';

import 'recipe.dart';

/// 同梱した JSON からレシピを読む。通信もデータベースも使わない。
class RecipeRepository {
  const RecipeRepository({this.assetPath = 'assets/recipes.json'});

  final String assetPath;

  Future<List<Recipe>> load([AssetBundle? bundle]) async {
    final raw = await (bundle ?? rootBundle).loadString(assetPath);
    final list = json.decode(raw) as List<dynamic>;
    return [
      for (final item in list) Recipe.fromJson(item as Map<String, dynamic>),
    ];
  }
}
