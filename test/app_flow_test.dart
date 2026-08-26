import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabeyo/app.dart';
import 'package:tabeyo/features/menu/data/recipe_repository.dart';

/// 利用者の操作（最初の画面 → 4つの質問 → 提案）が最後まで繋がっているかを、
/// 実際の画面を通して確かめる。絞り込み関数のテストだけでは、押しても何も
/// 起きない不具合が見つからない。
/// 同梱 JSON の読み込みは実際のディスク I/O なので、擬似時間を進める pump では
/// 終わらない。runAsync で本物の待ち時間を挟みながら読み込み完了を待つ。
/// 先に本物の読み込みを1回済ませ、rootBundle のキャッシュに載せておく。
/// これをしないと、2件目以降のテストで読み込みが終わらないまま止まる。
Future<void> warmUpAssets(WidgetTester tester) async {
  await tester.runAsync(() => const RecipeRepository().load());
}

Future<void> pumpUntilLoaded(WidgetTester tester) async {
  for (var i = 0; i < 40; i++) {
    if (find.text('献立を探しています').evaluate().isEmpty &&
        find.text('こんな献立はいかがですか').evaluate().isNotEmpty) {
      return;
    }
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await pumpSettled(tester);
  }
  fail('レシピの読み込みが終わりませんでした');
}

/// 提案画面の読み込み中はぐるぐる回るインジケーターが常時アニメーションし続ける
/// ため、pumpAndSettle は「アニメーションが終わるまで待つ」という前提が崩れて
/// 無限に待ってしまう。固定回数だけフレームを進める、有限の代わりを使う。
Future<void> pumpSettled(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  // go_router は直前のテストが最後にいた URL をプラットフォーム側から引き継ぐ。
  // 各テストを「開いたばかりの状態」から始めるために毎回戻す。
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized()
            .platformDispatcher
            .defaultRouteNameTestValue =
        '/';
  });

  testWidgets('最初の画面から提案まで、押していけば献立が出る', (tester) async {
    await warmUpAssets(tester);
    await tester.pumpWidget(const ProviderScope(child: TabeyoApp()));
    await pumpSettled(tester);

    expect(find.text('今日、何食べよ'), findsOneWidget);

    await tester.tap(find.text('はじめる'));
    await pumpSettled(tester);
    expect(find.text('今日は、どの気分ですか'), findsOneWidget);

    await tester.tap(find.text('和食'));
    await pumpSettled(tester);
    expect(find.text('主役は何にしますか'), findsOneWidget);

    await tester.tap(find.text('肉'));
    await pumpSettled(tester);
    expect(find.text('入れたい野菜はありますか'), findsOneWidget);

    await tester.tap(find.text('玉ねぎ'));
    await pumpSettled(tester);
    await tester.tap(find.text('次へ（1品選択中）'));
    await pumpSettled(tester);
    expect(find.text('今日はどのくらい時間をかけられますか'), findsOneWidget);

    await tester.tap(find.text('15分で'));
    await pumpSettled(tester);
    await pumpUntilLoaded(tester);

    // 提案が出て、材料と作り方まで画面にある。
    expect(find.text('こんな献立はいかがですか'), findsOneWidget);
    expect(find.text('豚の生姜焼き'), findsOneWidget);
    expect(find.text('材料'), findsOneWidget);
    expect(find.text('作り方'), findsOneWidget);
    expect(find.textContaining('送信も保存もしていません'), findsOneWidget);
  });

  testWidgets('別の案を押すと違う献立に変わり、戻るで質問に戻れる', (tester) async {
    await warmUpAssets(tester);
    await tester.pumpWidget(const ProviderScope(child: TabeyoApp()));
    await pumpSettled(tester);
    await tester.tap(find.text('はじめる'));
    await pumpSettled(tester);
    await tester.tap(find.text('中華'));
    await pumpSettled(tester);
    await tester.tap(find.text('卵・豆腐'));
    await pumpSettled(tester);
    await tester.tap(find.text('おまかせで進む'));
    await pumpSettled(tester);
    await tester.tap(find.text('じっくり'));
    await pumpSettled(tester);
    await pumpUntilLoaded(tester);

    expect(find.text('1 / 5 品目'), findsOneWidget);
    final first = tester.widget<Text>(find.text('トマトと卵の炒めもの')).data;

    await tester.tap(find.textContaining('別の案を見る'));
    await pumpSettled(tester);
    expect(find.text('2 / 5 品目'), findsOneWidget);
    expect(find.text(first!), findsNothing);
  });

  testWidgets('条件を外したときは、外したことが画面に出る', (tester) async {
    await warmUpAssets(tester);
    await tester.pumpWidget(const ProviderScope(child: TabeyoApp()));
    await pumpSettled(tester);
    await tester.tap(find.text('はじめる'));
    await pumpSettled(tester);
    await tester.tap(find.text('洋食'));
    await pumpSettled(tester);
    await tester.tap(find.text('魚'));
    await pumpSettled(tester);
    // 野菜の札は画面の下にあることがある。見える位置まで運んでから押す。
    await tester.ensureVisible(find.text('大根'));
    await pumpSettled(tester);
    await tester.tap(find.text('大根')); // 洋食の魚に大根の献立は無い
    await pumpSettled(tester);
    await tester.tap(find.text('次へ（1品選択中）'));
    await pumpSettled(tester);
    await tester.tap(find.text('15分で'));
    await pumpSettled(tester);
    await pumpUntilLoaded(tester);

    expect(find.textContaining('野菜の条件は外しました'), findsOneWidget);
  });
}
