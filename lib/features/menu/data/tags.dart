/// 質問の選択肢と、レシピの JSON で使ってよい語彙。
///
/// タグの綴り揺れ（`鶏肉` と `とり肉` など）がこのアプリで最も起きやすい不具合な
/// ので、選択肢もレシピのタグもすべてここを唯一の出どころにする。
/// `assets/recipes.json` にここに無い文字列を書かないこと（test で検査している）。
library;

import 'package:flutter/material.dart' show IconData, Icons;

/// ジャンル。緩和のときも絶対に外さない唯一の条件。
enum Genre {
  japanese('和食', '出汁と醤油の、ほっとする味', Icons.rice_bowl_outlined),
  chinese('中華', '油と香りで、食べごたえを', Icons.ramen_dining_outlined),
  western('洋食', 'バターとハーブで、少し特別に', Icons.restaurant_outlined);

  const Genre(this.label, this.description, this.icon);
  final String label;
  final String description;
  final IconData icon;
}

/// 主菜のたんぱく源。
enum Protein {
  fish('魚', 'さかな・えび', Icons.set_meal_outlined),
  meat('肉', '鶏・豚・牛', Icons.kebab_dining_outlined),
  eggTofu('卵・豆腐', 'あっさり、お財布にも', Icons.egg_outlined);

  const Protein(this.label, this.description, this.icon);
  final String label;
  final String description;
  final IconData icon;
}

/// 入れたい野菜。レシピの `vegetables` はこの label だけを使う。
enum Vegetable {
  cabbage('キャベツ'),
  onion('玉ねぎ'),
  carrot('にんじん'),
  potato('じゃがいも'),
  eggplant('なす'),
  tomato('トマト'),
  pepper('ピーマン'),
  mushroom('きのこ'),
  spinach('ほうれん草'),
  radish('大根');

  const Vegetable(this.label);
  final String label;
}

/// かけられる時間（分以内）。
enum TimeBudget {
  quick(15, '15分で'),
  normal(30, '30分くらい'),
  slow(60, 'じっくり');

  const TimeBudget(this.maxMinutes, this.label);
  final int maxMinutes;
  final String label;
}

Genre? genreFromLabel(String v) =>
    Genre.values.where((e) => e.label == v).firstOrNull;
Protein? proteinFromLabel(String v) =>
    Protein.values.where((e) => e.label == v).firstOrNull;
Vegetable? vegetableFromLabel(String v) =>
    Vegetable.values.where((e) => e.label == v).firstOrNull;
