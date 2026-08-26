import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'config/app_theme.dart';
import 'features/menu/logic/menu_providers.dart';
import 'features/menu/ui/home_page.dart';
import 'features/menu/ui/question_pages.dart';
import 'features/menu/ui/result_page.dart';

/// 質問から質問へは右へ進む横スライド、結果画面だけは少し大きめのフェードで
/// 「答えが出た」感を出す。派手にしすぎない程度の速さ（220ms）に留める。
CustomTransitionPage<void> _page(Widget child, {bool isResult = false}) {
  return CustomTransitionPage<void>(
    child: child,
    transitionDuration: const Duration(milliseconds: 220),
    reverseTransitionDuration: const Duration(milliseconds: 180),
    transitionsBuilder: (context, animation, _, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOut);
      if (isResult) {
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween(begin: 0.98, end: 1.0).animate(curved),
            child: child,
          ),
        );
      }
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0.03, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// URL 戦略は既定のハッシュのまま。GitHub Pages は深いパスを直に開くと 404 に
/// なるため `usePathUrlStrategy` は呼ばない。
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', pageBuilder: (_, _) => _page(const HomePage())),
      GoRoute(
        path: '/q/genre',
        pageBuilder: (_, _) => _page(const GenrePage()),
      ),
      GoRoute(
        path: '/q/protein',
        pageBuilder: (_, _) => _page(const ProteinPage()),
      ),
      GoRoute(
        path: '/q/vegetables',
        pageBuilder: (_, _) => _page(const VegetablesPage()),
      ),
      GoRoute(path: '/q/time', pageBuilder: (_, _) => _page(const TimePage())),
      GoRoute(
        path: '/result',
        pageBuilder: (_, _) => _page(const ResultPage(), isResult: true),
      ),
    ],
    // 途中の画面を直に開かれた・リロードされたときは、答えが消えているので
    // 答えが揃っている手前まで戻す。白い画面や空の結果を出さないため。
    redirect: (context, state) {
      final answers = ref.read(answersProvider);
      final path = state.uri.path;
      if (path == '/' || path == '/q/genre') return null;
      if (answers.genre == null) return '/q/genre';
      if (path == '/q/protein') return null;
      if (answers.protein == null) return '/q/protein';
      if (path == '/q/vegetables' || path == '/q/time') return null;
      if (answers.time == null) return '/q/time';
      return null;
    },
  );
});

class TabeyoApp extends ConsumerWidget {
  const TabeyoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: '今日、何食べよ',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) {
        // 文字サイズ200%でも読めるが、それ以上は行が崩れるので上限を置く。
        final scale = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 2);
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: scale),
          child: child!,
        );
      },
    );
  }
}
