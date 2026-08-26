import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'config/app_theme.dart';
import 'features/menu/logic/menu_providers.dart';
import 'features/menu/ui/home_page.dart';
import 'features/menu/ui/question_pages.dart';
import 'features/menu/ui/result_page.dart';

/// URL 戦略は既定のハッシュのまま。GitHub Pages は深いパスを直に開くと 404 に
/// なるため `usePathUrlStrategy` は呼ばない。
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (_, _) => const HomePage()),
      GoRoute(path: '/q/genre', builder: (_, _) => const GenrePage()),
      GoRoute(path: '/q/protein', builder: (_, _) => const ProteinPage()),
      GoRoute(path: '/q/vegetables', builder: (_, _) => const VegetablesPage()),
      GoRoute(path: '/q/time', builder: (_, _) => const TimePage()),
      GoRoute(path: '/result', builder: (_, _) => const ResultPage()),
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
