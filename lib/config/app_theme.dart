import 'package:flutter/material.dart';

/// 画面の見た目の値はすべてここにある。画面ファイルの中で色やサイズを直に決めない。
///
/// 方向性は「温かいエディトリアル」。食べものが主役なので、面は生成りの紙、
/// 差し色はテラコッタ1色に絞り、区切りは影ではなく 1px の罫線と背景色の差で作る。
class AppColors {
  const AppColors._();

  /// 生成りの紙。真っ白より料理の写真も文字も落ち着く。
  static const background = Color(0xFFFBF7F2);
  static const surface = Color(0xFFFFFFFF);

  /// 面をわずかに沈ませたいとき（材料の欄など）。
  static const surfaceMuted = Color(0xFFF4EDE4);

  static const ink = Color(0xFF241C17); // 本文
  static const inkMuted = Color(0xFF6B5D53); // 補足（白背景で 5.3:1）
  static const line = Color(0xFFE7DED3);

  /// 差し色。白抜き文字とのコントラストは 5.2:1。
  static const accent = Color(0xFFB94A26);
  static const accentSoft = Color(0xFFFBEDE6);
}

/// 余白と角丸。4の倍数だけを使う。
class AppSpacing {
  const AppSpacing._();

  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
  static const xxl = 48.0;

  /// 本文の横幅。これ以上広げると1行が長すぎて読みにくい。
  static const contentMaxWidth = 560.0;

  static const radius = 14.0;
  static const radiusSmall = 10.0;
}

ThemeData buildAppTheme() {
  const fontFamily = 'NotoSansJP';
  const serif = 'TabeyoSerif';

  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: fontFamily,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme:
        ColorScheme.fromSeed(
          seedColor: AppColors.accent,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppColors.accent,
          onPrimary: Colors.white,
          surface: AppColors.surface,
          onSurface: AppColors.ink,
          outlineVariant: AppColors.line,
        ),
  );

  return base.copyWith(
    textTheme: base.textTheme
        .apply(bodyColor: AppColors.ink, displayColor: AppColors.ink)
        .copyWith(
          // 見出しは明朝。固定文とレシピ名だけに使う（同梱フォントはこの範囲）。
          displaySmall: const TextStyle(
            fontFamily: serif,
            fontSize: 30,
            height: 1.35,
            fontWeight: FontWeight.w600,
          ),
          headlineSmall: const TextStyle(
            fontFamily: serif,
            fontSize: 24,
            height: 1.4,
            fontWeight: FontWeight.w600,
          ),
          titleLarge: const TextStyle(
            fontSize: 19,
            height: 1.5,
            fontWeight: FontWeight.w600,
          ),
          titleMedium: const TextStyle(
            fontSize: 16,
            height: 1.5,
            fontWeight: FontWeight.w600,
          ),
          bodyLarge: const TextStyle(fontSize: 16, height: 1.75),
          bodyMedium: const TextStyle(fontSize: 14.5, height: 1.75),
          bodySmall: TextStyle(
            fontSize: 13,
            height: 1.6,
            color: AppColors.inkMuted,
          ),
          labelLarge: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
    dividerTheme: const DividerThemeData(
      color: AppColors.line,
      thickness: 1,
      space: 1,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        textStyle: const TextStyle(
          fontFamily: fontFamily,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.inkMuted,
        minimumSize: const Size(48, 48),
        textStyle: const TextStyle(fontFamily: fontFamily, fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        foregroundColor: AppColors.ink,
        side: const BorderSide(color: AppColors.line),
        textStyle: const TextStyle(
          fontFamily: fontFamily,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
        ),
      ),
    ),
  );
}
