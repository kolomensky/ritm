import 'package:audio_service/audio_service.dart';
import 'package:material_ui/material_ui.dart';

import '../../design/ritm_theme.dart';
import '../../design/ritm_widgets.dart';
import '../library/library_store.dart';
import 'player_service.dart';

/// Mini player above the bottom navigation. Hidden until something is selected.
class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key, required this.handler, required this.store, required this.onOpen});
  final MusicAudioHandler handler;
  final LibraryStore store;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) => StreamBuilder<MediaItem?>(
        stream: handler.mediaItem,
          initialData: handler.mediaItem.value,
        builder: (context, snapshot) {
          final item = snapshot.data;
          if (item == null) return const SizedBox.shrink();
          final track = store.trackById(item.id);
          return Semantics(
            button: true,
            label: 'Open player',
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onOpen,
              child: Container(
                margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                height: 60,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: RitmColors.elevated,
                  borderRadius: BorderRadius.circular(RitmRadii.card),
                  border: Border.all(color: RitmColors.border),
                ),
                child: Stack(children: [
                  Padding(
                    padding: const EdgeInsets.all(7),
                    child: Row(children: [
                      RitmCover(bytes: track?.artwork, seed: item.album ?? item.title, size: 44),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: RitmText.label),
                          const SizedBox(height: 2),
                          Text(item.artist ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: RitmText.caption),
                        ]),
                      ),
                      const SizedBox(width: 12),
                      StreamBuilder<PlaybackState>(
                        stream: handler.playbackState,
                        builder: (_, state) {
                          final playing = state.data?.playing == true;
                          return RitmPlayButton(playing: playing, onTap: playing ? handler.pause : handler.play);
                        },
                      ),
                    ]),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: StreamBuilder<Duration>(
                      stream: handler.positionStream,
                      builder: (_, position) {
                        final total = item.duration?.inMilliseconds ?? 0;
                        final value = total <= 0 ? 0.0 : ((position.data?.inMilliseconds ?? 0) / total).clamp(0.0, 1.0);
                        return Align(
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(widthFactor: value, child: Container(height: 2, color: RitmColors.coral)),
                        );
                      },
                    ),
                  ),
                ]),
              ),
            ),
          );
        },
      );
}
