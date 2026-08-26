import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabeyo/app.dart';
import 'package:tabeyo/features/menu/data/recipe_repository.dart';

/// 狭いスマホ（320px）と、文字サイズ200%でも画面が壊れないことを確かめる。
/// はみ出しがあれば Flutter がエラーを投げ、このテストが落ちる。
/// 提案画面の読み込み中はぐるぐる回るインジケーターが常時アニメーションし続ける
/// ため、pumpAndSettle は「アニメーションが終わるまで待つ」という前提が崩れて
/// 無限に待ってしまう。固定回数だけフレームを進める、有限の代わりを使う。
Future<void> pumpSettled(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  Future<void> walkThrough(WidgetTester tester) async {
    await tester.runAsync(() => const RecipeRepository().load());
    await tester.pumpWidget(const ProviderScope(child: TabeyoApp()));
    await pumpSettled(tester);

    for (final label in ['はじめる', '洋食', '肉', 'おまかせで進む', 'じっくり']) {
      await tester.ensureVisible(find.text(label));
      await pumpSettled(tester);
      await tester.tap(find.text(label));
      await pumpSettled(tester);
    }
    for (var i = 0; i < 20; i++) {
      if (find.text('こんな献立はいかがですか').evaluate().isNotEmpty) break;
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await pumpSettled(tester);
    }
    expect(find.text('こんな献立はいかがですか'), findsOneWidget);

    // 結果画面を最後までスクロールできる（下に隠れて終わらない）。
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -2000),
    );
    await pumpSettled(tester);
    expect(find.textContaining('加熱時間は目安です'), findsOneWidget);
  }

  testWidgets('320px 幅でも崩れない', (tester) async {
    tester.view.physicalSize = const Size(320 * 3, 640 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await walkThrough(tester);
  });

  testWidgets('文字サイズ200%でも崩れない', (tester) async {
    tester.view.physicalSize = const Size(375 * 3, 812 * 3);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(() {
      tester.view.reset();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });
    await walkThrough(tester);
  });
}
