import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart' show LoopMode;
import 'package:material_ui/material_ui.dart';

import '../../design/ritm_theme.dart';
import '../../design/ritm_widgets.dart';
import '../library/library_store.dart';
import 'player_service.dart';

/// Полноэкранный плеер (design/Player).
class PlayerScreen extends StatelessWidget {
  const PlayerScreen({super.key, required this.handler, required this.store});
  final MusicAudioHandler handler;
  final LibraryStore store;

  static Route<void> route(MusicAudioHandler handler, LibraryStore store) => PageRouteBuilder(
        fullscreenDialog: true,
        transitionDuration: const Duration(milliseconds: 280),
        reverseTransitionDuration: const Duration(milliseconds: 220),
        pageBuilder: (_, __, ___) => PlayerScreen(handler: handler, store: store),
        transitionsBuilder: (_, animation, __, child) => SlideTransition(
          position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
          child: child,
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        body: StreamBuilder<MediaItem?>(
          stream: handler.mediaItem,
          initialData: handler.mediaItem.value,
          builder: (context, snapshot) {
            final item = snapshot.data;
            if (item == null) {
              // Очередь опустела (например, удалили играющий альбом) — закрываемся.
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (context.mounted) Navigator.of(context).maybePop();
              });
              return const SizedBox.shrink();
            }
            final track = store.trackById(item.id);
            final bottom = MediaQuery.paddingOf(context).bottom;
            return GestureDetector(
              // Свайп вниз сворачивает плеер.
              onVerticalDragEnd: (d) {
                if ((d.primaryVelocity ?? 0) > 300) Navigator.of(context).maybePop();
              },
              behavior: HitTestBehavior.opaque,
              child: Column(children: [
                RitmHeader(spacing: 12, children: [
                  RitmCircleButton(icon: Icons.keyboard_arrow_down_rounded, iconSize: 26, label: 'Свернуть плеер', onTap: () => Navigator.of(context).maybePop()),
                  Expanded(
                    child: Column(children: [
                      Text(handler.sourceLabel.toUpperCase(), style: RitmText.onest(11, 14, FontWeight.w600, color: RitmColors.textMuted, letterSpacing: .8)),
                      const SizedBox(height: 2),
                      Text(handler.sourceTitle ?? item.album ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: RitmText.label),
                    ]),
                  ),
                  const SizedBox(width: RitmSpace.tap),
                ]),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(40, 16, 40, 0),
                    child: LayoutBuilder(builder: (context, box) {
                      final size = box.biggest.shortestSide.clamp(120.0, 340.0);
                      return Center(child: RitmCover(bytes: track?.artwork, seed: item.album ?? item.title, size: size, radius: RitmRadii.playerCover));
                    }),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 28, 28, 0),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: RitmText.unbounded(20, 26, letterSpacing: -.5)),
                    const SizedBox(height: 4),
                    Text(item.artist ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: RitmText.onest(15, 20, FontWeight.w400, color: RitmColors.textMuted)),
                  ]),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 12, 28, 0),
                  child: _SeekBar(handler: handler, duration: item.duration ?? Duration.zero),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 10, 28, 0),
                  child: StreamBuilder<PlaybackState>(
                    stream: handler.playbackState,
                    builder: (_, snapshot) {
                      final state = snapshot.data;
                      final playing = state?.playing == true;
                      final shuffle = handler.shuffleEnabled;
                      final loop = handler.loopMode;
                      return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        RitmCircleButton(icon: Icons.shuffle_rounded, iconSize: 22, filled: false, label: shuffle ? 'Вперемешку: включено' : 'Вперемешку', color: shuffle ? RitmColors.orange : RitmColors.textMuted, onTap: handler.toggleShuffle),
                        RitmCircleButton(icon: Icons.skip_previous_rounded, iconSize: 36, size: 56, filled: false, label: 'Предыдущий трек', onTap: handler.skipToPrevious),
                        RitmPlayButton(playing: playing, size: 76, onTap: playing ? handler.pause : handler.play),
                        RitmCircleButton(icon: Icons.skip_next_rounded, iconSize: 36, size: 56, filled: false, label: 'Следующий трек', onTap: handler.skipToNext),
                        RitmCircleButton(
                          icon: loop == LoopMode.one ? Icons.repeat_one_rounded : Icons.repeat_rounded,
                          iconSize: 22,
                          filled: false,
                          label: switch (loop) { LoopMode.off => 'Повтор', LoopMode.all => 'Повтор очереди', LoopMode.one => 'Повтор трека' },
                          color: loop == LoopMode.off ? RitmColors.textMuted : RitmColors.orange,
                          onTap: handler.cycleRepeat,
                        ),
                      ]);
                    },
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(28, 20, 28, bottom > 0 ? bottom : 16),
                  child: Row(children: [
                    const SizedBox(width: RitmSpace.tap),
                    Expanded(
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: const ShapeDecoration(shape: StadiumBorder(), color: RitmColors.surface),
                          child: Text('${track?.format ?? item.extras?['format'] ?? 'AUDIO'} · на iPhone', style: RitmText.onest(12, 16, FontWeight.w600, color: RitmColors.textMuted, letterSpacing: .4)),
                        ),
                      ),
                    ),
                    RitmCircleButton(icon: Icons.queue_music_rounded, iconSize: 22, filled: false, label: 'Очередь', color: RitmColors.textMuted, onTap: () => _showQueue(context)),
                  ]),
                ),
              ]),
            );
          },
        ),
      );

  void _showQueue(BuildContext context) => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (context) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: .6,
          maxChildSize: .9,
          builder: (context, controller) => StreamBuilder<MediaItem?>(
            stream: handler.mediaItem,
          initialData: handler.mediaItem.value,
            builder: (context, current) {
              final items = handler.queue.value;
              return Column(children: [
                const SizedBox(height: 10),
                Container(width: 36, height: 4, decoration: const ShapeDecoration(shape: StadiumBorder(), color: RitmColors.elevated)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
                  child: Row(children: [
                    Expanded(child: Text('Очередь', style: RitmText.title)),
                    Text(plural(items.length, 'трек', 'трека', 'треков'), style: RitmText.caption),
                  ]),
                ),
                Expanded(
                  child: ListView.builder(
                    controller: controller,
                    padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.paddingOf(context).bottom + 12),
                    itemCount: items.length,
                    itemBuilder: (context, i) {
                      final q = items[i];
                      final active = q.id == current.data?.id;
                      return InkWell(
                        onTap: () => handler.skipToQueueItem(i),
                        child: Container(
                          height: 56,
                          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: RitmColors.hairline))),
                          child: Row(children: [
                            RitmCover(bytes: store.trackById(q.id)?.artwork, seed: q.album ?? q.title, size: 40),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(q.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: RitmText.onest(15, 20, active ? FontWeight.w700 : FontWeight.w500, color: active ? RitmColors.orange : RitmColors.text)),
                                Text(q.artist ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: RitmText.caption),
                              ]),
                            ),
                            if (q.duration != null) Text(formatDuration(q.duration!), style: RitmText.onest(13, 16, FontWeight.w400, color: RitmColors.textMuted, tabular: true)),
                          ]),
                        ),
                      );
                    },
                  ),
                ),
              ]);
            },
          ),
        ),
      );
}

/// Полоса перемотки: трек 4, градиент прогресса, белый бегунок 14, зона касания 44.
class _SeekBar extends StatefulWidget {
  const _SeekBar({required this.handler, required this.duration});
  final MusicAudioHandler handler;
  final Duration duration;

  @override
  State<_SeekBar> createState() => _SeekBarState();
}

class _SeekBarState extends State<_SeekBar> {
  double? _drag; // 0..1, пока палец на полосе

  @override
  Widget build(BuildContext context) => StreamBuilder<Duration>(
        stream: widget.handler.positionStream,
        builder: (context, snapshot) {
          final totalMs = widget.duration.inMilliseconds;
          final position = snapshot.data ?? widget.handler.position;
          final played = totalMs <= 0 ? 0.0 : (position.inMilliseconds / totalMs).clamp(0.0, 1.0);
          final value = _drag ?? played;
          final shown = Duration(milliseconds: (value * totalMs).round());
          final timeStyle = RitmText.onest(12, 16, FontWeight.w400, color: RitmColors.textMuted, tabular: true);
          return Column(children: [
            LayoutBuilder(builder: (context, box) {
              final width = box.maxWidth;
              double at(double dx) => (dx / width).clamp(0.0, 1.0);
              void commit() {
                final v = _drag;
                if (v != null && totalMs > 0) widget.handler.seek(Duration(milliseconds: (v * totalMs).round()));
                setState(() => _drag = null);
              }

              return Semantics(
                slider: true,
                label: 'Перемотка',
                value: formatDuration(shown),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (d) => setState(() => _drag = at(d.localPosition.dx)),
                  onTapUp: (_) => commit(),
                  onHorizontalDragStart: (d) => setState(() => _drag = at(d.localPosition.dx)),
                  onHorizontalDragUpdate: (d) => setState(() => _drag = at(d.localPosition.dx)),
                  onHorizontalDragEnd: (_) => commit(),
                  onHorizontalDragCancel: () => setState(() => _drag = null),
                  child: SizedBox(
                    height: RitmSpace.tap,
                    child: Stack(alignment: Alignment.centerLeft, clipBehavior: Clip.none, children: [
                      Container(height: 4, decoration: const ShapeDecoration(shape: StadiumBorder(), color: RitmColors.elevated)),
                      Container(width: width * value, height: 4, decoration: const ShapeDecoration(shape: StadiumBorder(), gradient: RitmColors.progressGradient)),
                      Positioned(
                        left: width * value - 7,
                        child: Container(width: 14, height: 14, decoration: const BoxDecoration(shape: BoxShape.circle, color: RitmColors.text)),
                      ),
                    ]),
                  ),
                ),
              );
            }),
            Transform.translate(
              offset: const Offset(0, -10),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(formatDuration(shown), style: timeStyle),
                Text('−${formatDuration(widget.duration - shown)}', style: timeStyle),
              ]),
            ),
          ]);
        },
      );
}
