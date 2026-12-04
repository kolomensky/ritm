import 'package:material_ui/material_ui.dart';

/// Палитра из design/Foundations.
abstract final class RitmColors {
  static const canvas = Color(0xFF100D10);
  static const surface = Color(0xFF1B171B);
  static const elevated = Color(0xFF282127);
  static const text = Color(0xFFF7F2F4);
  static const textMuted = Color(0xFFAAA1A6);
  static const pink = Color(0xFFFF174F);
  static const coral = Color(0xFFFF3D30);
  static const orange = Color(0xFFFF7818);

  /// Тёмный текст на градиенте: белый мелкий текст на розовом не проходит по контрасту.
  static const onGradient = Color(0xFF1A0508);
  static const hairline = Color(0x0FFFFFFF); // 6% белого
  static const border = Color(0x14FFFFFF); // 8% белого

  static const gradient = [pink, coral, orange];

  /// Градиент бренда 135°: только кнопка «играть», главный CTA и прогресс.
  static const brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: gradient,
    stops: [0, .55, 1],
  );
  static const progressGradient = LinearGradient(colors: [pink, orange]);
}

/// Радиусы из design/Foundations.
abstract final class RitmRadii {
  static const miniCover = 10.0;
  static const cover = 14.0;
  static const card = 18.0;
  static const albumCover = 20.0;
  static const playerCover = 28.0;
}

/// Поля экрана 20, между карточками 14, зона касания не меньше 44.
abstract final class RitmSpace {
  static const screen = 20.0;
  static const cards = 14.0;
  static const tap = 44.0;
}

abstract final class RitmText {
  static TextStyle onest(double size, double lineHeight, FontWeight weight,
          {Color color = RitmColors.text, double? letterSpacing, bool tabular = false}) =>
      TextStyle(
        fontFamily: 'Onest',
        fontSize: size,
        height: lineHeight / size,
        fontWeight: weight,
        fontVariations: [FontVariation.weight(weight.value.toDouble())],
        fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
        letterSpacing: letterSpacing,
        color: color,
      );

  static TextStyle unbounded(double size, double lineHeight, {double letterSpacing = 0, Color color = RitmColors.text}) =>
      TextStyle(
        fontFamily: 'Unbounded',
        fontSize: size,
        height: lineHeight / size,
        fontWeight: FontWeight.w700,
        fontVariations: const [FontVariation.weight(700)],
        letterSpacing: letterSpacing,
        color: color,
      );

  /// Display · Unbounded 700 · 26/32 — заголовок экрана.
  static final display = unbounded(26, 32, letterSpacing: -.8);

  /// Title · Onest 700 · 18/24 — раздел, исполнитель.
  static final title = onest(18, 24, FontWeight.w700);

  /// Body · Onest 500 · 15/20 — трек, строка списка.
  static final body = onest(15, 20, FontWeight.w500);

  /// Onest 600 · 14/18 — название альбома, строка мини-плеера.
  static final label = onest(14, 18, FontWeight.w600);

  /// Onest 400 · 14/18 — подзаголовок экрана.
  static final subtitle = onest(14, 18, FontWeight.w400, color: RitmColors.textMuted);

  /// Caption · Onest 400 · 12/16 — метаданные.
  static final caption = onest(12, 16, FontWeight.w400, color: RitmColors.textMuted);
}

ThemeData buildRitmTheme() {
  final base = ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    fontFamily: 'Onest',
    scaffoldBackgroundColor: RitmColors.canvas,
    colorScheme: ColorScheme.fromSeed(
      seedColor: RitmColors.coral,
      brightness: Brightness.dark,
      surface: RitmColors.surface,
      primary: RitmColors.orange,
      secondary: RitmColors.pink,
      onSurface: RitmColors.text,
    ),
  );
  return base.copyWith(
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.white.withValues(alpha: .04),
    dividerColor: RitmColors.hairline,
    textTheme: base.textTheme.apply(bodyColor: RitmColors.text, displayColor: RitmColors.text),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: RitmColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: RitmColors.elevated,
      contentTextStyle: RitmText.label,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(RitmRadii.card)),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: RitmColors.orange, linearTrackColor: RitmColors.elevated),
  );
}
