import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import 'ritm_theme.dart';

/// Круглая кнопка 44 на Surface: поиск, назад, действия.
class RitmCircleButton extends StatelessWidget {
  const RitmCircleButton({super.key, required this.icon, required this.label, this.onTap, this.filled = true, this.color, this.iconSize = 20, this.size = RitmSpace.tap});
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool filled;
  final Color? color;
  final double iconSize;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        child: Material(
          color: filled ? RitmColors.surface : Colors.transparent,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              width: size,
              height: size,
              child: Icon(icon, size: iconSize, color: onTap == null ? RitmColors.textMuted.withValues(alpha: .4) : (color ?? RitmColors.text)),
            ),
          ),
        ),
      );
}

/// Кнопка «играть/пауза» на градиенте бренда. Иконка белая.
class RitmPlayButton extends StatelessWidget {
  const RitmPlayButton({super.key, required this.playing, required this.onTap, this.size = RitmSpace.tap});
  final bool playing;
  final VoidCallback? onTap;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: playing ? 'Пауза' : 'Играть',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            width: size,
            height: size,
            decoration: const BoxDecoration(shape: BoxShape.circle, gradient: RitmColors.brandGradient),
            child: Icon(playing ? Icons.pause_rounded : Icons.play_arrow_rounded, color: Colors.white, size: size * .5),
          ),
        ),
      );
}

/// Кнопка-пилюля. primary — градиент и тёмный текст, иначе Elevated.
class RitmPillButton extends StatelessWidget {
  const RitmPillButton({super.key, required this.label, required this.onTap, this.icon, this.primary = false, this.height = 48});
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool primary;
  final double height;

  @override
  Widget build(BuildContext context) {
    final color = primary ? RitmColors.onGradient : RitmColors.text;
    final big = height >= 56;
    return Opacity(
      opacity: onTap == null ? .45 : 1,
      child: Material(
        color: Colors.transparent,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          height: height,
          decoration: BoxDecoration(
            gradient: primary ? RitmColors.brandGradient : null,
            color: primary ? null : RitmColors.elevated,
          ),
          child: InkWell(
            onTap: onTap,
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              if (icon != null) ...[Icon(icon, size: 18, color: color), const SizedBox(width: 8)],
              Flexible(
                child: Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: RitmText.onest(big ? 16 : 15, 20, primary ? FontWeight.w700 : FontWeight.w600, color: color)),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Чип-переключатель: выбранный — светлый, остальные — Surface.
class RitmChip extends StatelessWidget {
  const RitmChip({super.key, required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            alignment: Alignment.center,
            decoration: ShapeDecoration(shape: const StadiumBorder(), color: selected ? RitmColors.text : RitmColors.surface),
            child: Text(label, style: RitmText.onest(14, 18, selected ? FontWeight.w600 : FontWeight.w500, color: selected ? RitmColors.canvas : RitmColors.text)),
          ),
        ),
      );
}

/// Обложка. Если в тегах её нет — рисуем заглушку из макета: цветной фон и круг,
/// цвета и смещение выбираются по названию, чтобы альбомы различались.
class RitmCover extends StatelessWidget {
  const RitmCover({super.key, required this.bytes, required this.seed, required this.size, this.radius});
  final Uint8List? bytes;
  final String seed;
  final double size;
  final double? radius;

  static const _palette = [
    (Color(0xFF2B3A67), Color(0xFFF2C14E)),
    (Color(0xFFE8E1D5), Color(0xFFC8442B)),
    (Color(0xFF1F4D45), Color(0xFF9FD8C4)),
    (Color(0xFF5B2A86), Color(0xFFF29CB7)),
    (Color(0xFFD9A441), Color(0xFF27221C)),
    (Color(0xFF27221C), Color(0xFFE4572E)),
  ];
  static const _offsets = [(.44, .40), (-.22, .13), (.13, -.32), (.13, .50), (.48, -.24), (-.29, .45)];

  @override
  Widget build(BuildContext context) {
    final r = radius ?? (size >= 250 ? RitmRadii.playerCover : size >= 150 ? RitmRadii.albumCover : size >= 80 ? RitmRadii.cover : RitmRadii.miniCover);
    final hash = seed.codeUnits.fold<int>(7, (h, c) => (h * 31 + c) & 0x7fffffff);
    final (bg, fg) = _palette[hash % _palette.length];
    final (dx, dy) = _offsets[(hash ~/ 7) % _offsets.length];
    final placeholder = Stack(children: [
      Positioned(
        left: size * dx,
        top: size * dy,
        child: Container(width: size * .74, height: size * .74, decoration: BoxDecoration(shape: BoxShape.circle, color: fg)),
      ),
    ]);
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(r), color: bg),
      child: bytes == null ? placeholder : Image.memory(bytes!, fit: BoxFit.cover, gaplessPlayback: true, errorBuilder: (_, __, ___) => placeholder),
    );
  }
}

/// Шапка экрана: отступ под статус-бар и поля 20.
class RitmHeader extends StatelessWidget {
  const RitmHeader({super.key, required this.children, this.spacing = 10});
  final List<Widget> children;
  final double spacing;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(RitmSpace.screen, MediaQuery.paddingOf(context).top + 6, RitmSpace.screen, 0),
        child: Row(children: [
          for (var i = 0; i < children.length; i++) ...[if (i > 0) SizedBox(width: spacing), children[i]],
        ]),
      );
}

String formatDuration(Duration d) {
  final total = d.inSeconds < 0 ? 0 : d.inSeconds;
  final h = total ~/ 3600, m = (total % 3600) ~/ 60, s = total % 60;
  final ss = s.toString().padLeft(2, '0');
  return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$ss' : '$m:$ss';
}

/// Русское склонение: plural(3, 'трек', 'трека', 'треков') → «3 трека».
String plural(int n, String one, String few, String many) {
  final n10 = n % 10, n100 = n % 100;
  final word = (n10 == 1 && n100 != 11) ? one : (n10 >= 2 && n10 <= 4 && (n100 < 12 || n100 > 14)) ? few : many;
  return '$n $word';
}
