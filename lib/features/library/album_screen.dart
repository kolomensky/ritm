import 'package:audio_service/audio_service.dart';
import 'package:material_ui/material_ui.dart';

import '../../design/ritm_theme.dart';
import '../../design/ritm_widgets.dart';
import '../player/player_service.dart';
import 'library_store.dart';

/// Экран альбома (design/Album).
class AlbumScreen extends StatelessWidget {
  const AlbumScreen({super.key, required this.albumKey, required this.store, required this.handler});
  final String albumKey;
  final LibraryStore store;
  final MusicAudioHandler handler;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final album = store.albumByKey(albumKey);
          if (album == null) {
            // Альбом удалили целиком — возвращаемся в библиотеку.
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted) Navigator.of(context).maybePop();
            });
            return const SizedBox.shrink();
          }
          final minutes = album.duration.inMinutes;
          final meta = [
            album.artist,
            if (album.year != null) '${album.year}',
            plural(album.tracks.length, 'трек', 'трека', 'треков'),
            if (minutes > 0) '$minutes мин',
          ].join(' · ');
          return Column(children: [
            RitmHeader(children: [
              RitmCircleButton(icon: Icons.chevron_left_rounded, iconSize: 26, label: 'Назад в библиотеку', onTap: () => Navigator.of(context).maybePop()),
              const Spacer(),
              RitmCircleButton(icon: Icons.more_horiz_rounded, label: 'Действия с альбомом', onTap: () => _albumActions(context, album)),
            ]),
            Expanded(
              child: StreamBuilder<MediaItem?>(
                stream: handler.mediaItem,
                builder: (context, current) => ListView(padding: const EdgeInsets.only(bottom: 12), children: [
                  const SizedBox(height: 12),
                  Center(child: RitmCover(bytes: album.artwork, seed: album.title, size: 180)),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: Column(children: [
                      Text(album.title, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: RitmText.unbounded(22, 28, letterSpacing: -.6)),
                      const SizedBox(height: 4),
                      Text(meta, textAlign: TextAlign.center, style: RitmText.subtitle),
                    ]),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                    child: Row(children: [
                      Expanded(child: RitmPillButton(label: 'Слушать', icon: Icons.play_arrow_rounded, primary: true, onTap: () => _play(album, 0))),
                      const SizedBox(width: 12),
                      Expanded(child: RitmPillButton(label: 'Вперемешку', icon: Icons.shuffle_rounded, onTap: () => handler.playTracks(album.tracks, shuffle: true, from: album.title))),
                    ]),
                  ),
                  for (var i = 0; i < album.tracks.length; i++) _row(context, album, i, album.tracks[i].id == current.data?.id),
                ]),
              ),
            ),
          ]);
        },
      );

  Future<void> _play(Album album, int index) => handler.playTracks(album.tracks, startIndex: index, from: album.title);

  Widget _row(BuildContext context, Album album, int i, bool active) {
    final track = album.tracks[i];
    final color = active ? RitmColors.orange : RitmColors.text;
    return InkWell(
      onTap: () => _play(album, i),
      child: Container(
        height: 52,
        margin: const EdgeInsets.only(left: 20, right: 8),
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: RitmColors.hairline))),
        child: Row(children: [
          SizedBox(width: 22, child: Text('${i + 1}'.padLeft(2, '0'), style: RitmText.onest(13, 16, FontWeight.w400, color: active ? RitmColors.orange : RitmColors.textMuted, tabular: true))),
          const SizedBox(width: 12),
          Expanded(child: Text(track.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: RitmText.onest(15, 20, active ? FontWeight.w700 : FontWeight.w500, color: color))),
          if (track.duration != null) ...[
            const SizedBox(width: 12),
            Text(formatDuration(track.duration!), style: RitmText.onest(13, 16, FontWeight.w400, color: RitmColors.textMuted, tabular: true)),
          ],
          RitmCircleButton(icon: Icons.more_horiz_rounded, iconSize: 18, filled: false, color: RitmColors.textMuted, label: 'Действия с треком', onTap: () => _trackActions(context, track)),
        ]),
      ),
    );
  }

  void _trackActions(BuildContext context, Track track) => showRitmActions(context, title: track.title, subtitle: '${track.format} · ${formatBytes(track.sizeBytes)} · на iPhone', actions: [
        RitmAction(Icons.delete_outline_rounded, 'Удалить с iPhone', destructive: true, () => _delete([track])),
      ]);

  void _albumActions(BuildContext context, Album album) => showRitmActions(context, title: album.title, subtitle: '${plural(album.tracks.length, 'трек', 'трека', 'треков')} · ${formatBytes(album.tracks.fold(0, (s, t) => s + t.sizeBytes))}', actions: [
        RitmAction(Icons.delete_outline_rounded, 'Удалить альбом с iPhone', destructive: true, () async {
          final ok = await confirmRitm(context, title: 'Удалить альбом?', message: '«${album.title}» и ${plural(album.tracks.length, 'файл', 'файла', 'файлов')} будут удалены с iPhone. Вернуть их можно только повторным импортом.', action: 'Удалить');
          if (ok) await _delete(album.tracks);
        }),
      ]);

  Future<void> _delete(List<Track> tracks) async {
    final ids = {for (final t in tracks) t.id};
    await handler.removeFromQueue(ids);
    await store.delete(tracks);
  }
}

class RitmAction {
  const RitmAction(this.icon, this.label, this.onTap, {this.destructive = false});
  final IconData icon;
  final String label;
  final Future<void> Function() onTap;
  final bool destructive;
}

/// Нижний лист с действиями над треком или альбомом.
void showRitmActions(BuildContext context, {required String title, String? subtitle, required List<RitmAction> actions}) {
  showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    builder: (sheet) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(child: Container(width: 36, height: 4, decoration: const ShapeDecoration(shape: StadiumBorder(), color: RitmColors.elevated))),
          const SizedBox(height: 16),
          Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: RitmText.title),
          if (subtitle != null) ...[const SizedBox(height: 2), Text(subtitle, style: RitmText.caption)],
          const SizedBox(height: 8),
          for (final action in actions)
            InkWell(
              onTap: () {
                Navigator.of(sheet).pop();
                action.onTap();
              },
              child: SizedBox(
                height: 52,
                child: Row(children: [
                  Icon(action.icon, size: 22, color: action.destructive ? RitmColors.coral : RitmColors.text),
                  const SizedBox(width: 14),
                  Text(action.label, style: RitmText.body.copyWith(color: action.destructive ? RitmColors.coral : RitmColors.text)),
                ]),
              ),
            ),
        ]),
      ),
    ),
  );
}

Future<bool> confirmRitm(BuildContext context, {required String title, required String message, required String action}) async {
  final result = await showDialog<bool>(
    context: context,
    useRootNavigator: true,
    builder: (dialog) => Dialog(
      backgroundColor: RitmColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: RitmText.title),
          const SizedBox(height: 8),
          Text(message, style: RitmText.onest(14, 20, FontWeight.w400, color: RitmColors.textMuted)),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(child: RitmPillButton(label: 'Отмена', onTap: () => Navigator.of(dialog).pop(false))),
            const SizedBox(width: 12),
            Expanded(child: RitmPillButton(label: action, primary: true, onTap: () => Navigator.of(dialog).pop(true))),
          ]),
        ]),
      ),
    ),
  );
  return result ?? false;
}
