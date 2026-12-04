import 'package:audio_service/audio_service.dart';
import 'package:material_ui/material_ui.dart';

import '../../design/ritm_theme.dart';
import '../../design/ritm_widgets.dart';
import '../player/player_service.dart';
import 'album_screen.dart';
import 'library_store.dart';

enum _View { albums, artists, tracks }

/// Библиотека (design/Main): шапка, счётчики, чипы и три представления.
class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key, required this.store, required this.handler, required this.onImport});
  final LibraryStore store;
  final MusicAudioHandler handler;
  final VoidCallback onImport;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  _View _view = _View.albums;
  bool _searching = false;
  final _query = TextEditingController();
  final _focus = FocusNode();

  LibraryStore get store => widget.store;

  @override
  void dispose() {
    _query.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _toggleSearch() => setState(() {
        _searching = !_searching;
        if (_searching) {
          _focus.requestFocus();
        } else {
          _query.clear();
          _focus.unfocus();
        }
      });

  bool _matches(String q, List<String> fields) => q.isEmpty || fields.any((f) => f.toLowerCase().contains(q));

  void _openAlbum(Album album) => Navigator.of(context).push(ritmPage((_) => AlbumScreen(albumKey: album.key, store: store, handler: widget.handler)));

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([store, _query]),
        builder: (context, _) {
          final q = _query.text.trim().toLowerCase();
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            RitmHeader(children: [
              ClipRRect(borderRadius: BorderRadius.circular(9), child: Image.asset('assets/ritm-icon.png', width: 32, height: 32, fit: BoxFit.cover)),
              Expanded(child: Text('ritm', style: RitmText.unbounded(18, 24, letterSpacing: -.5))),
              RitmCircleButton(icon: _searching ? Icons.close_rounded : Icons.search_rounded, label: _searching ? 'Закрыть поиск' : 'Поиск', onTap: store.isEmpty ? null : _toggleSearch),
              RitmCircleButton(icon: Icons.add_rounded, iconSize: 24, label: 'Добавить музыку', onTap: store.busy ? null : widget.onImport),
            ]),
            if (_searching)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: const ShapeDecoration(shape: StadiumBorder(), color: RitmColors.surface),
                  alignment: Alignment.center,
                  child: TextField(
                    controller: _query,
                    focusNode: _focus,
                    textInputAction: TextInputAction.search,
                    cursorColor: RitmColors.orange,
                    style: RitmText.body,
                    decoration: InputDecoration.collapsed(hintText: 'Трек, альбом или исполнитель', hintStyle: RitmText.body.copyWith(color: RitmColors.textMuted)),
                  ),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Твоя музыка', style: RitmText.display),
                  const SizedBox(height: 6),
                  Text(_summary(), style: RitmText.subtitle),
                ]),
              ),
            if (store.busy) const Padding(padding: EdgeInsets.fromLTRB(20, 12, 20, 0), child: LinearProgressIndicator(minHeight: 2)),
            if (store.error != null) Padding(padding: const EdgeInsets.fromLTRB(20, 12, 20, 0), child: Text(store.error!, style: RitmText.caption.copyWith(color: RitmColors.orange))),
            if (!store.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(children: [
                  RitmChip(label: 'Альбомы', selected: _view == _View.albums, onTap: () => setState(() => _view = _View.albums)),
                  const SizedBox(width: 8),
                  RitmChip(label: 'Исполнители', selected: _view == _View.artists, onTap: () => setState(() => _view = _View.artists)),
                  const SizedBox(width: 8),
                  RitmChip(label: 'Треки', selected: _view == _View.tracks, onTap: () => setState(() => _view = _View.tracks)),
                ]),
              ),
            Expanded(
              child: !store.loaded
                  ? const SizedBox.shrink()
                  : store.isEmpty
                      ? _empty()
                      : switch (_view) {
                          _View.albums => _albums(q),
                          _View.artists => _artists(q),
                          _View.tracks => _tracks(q),
                        },
            ),
          ]);
        },
      );

  String _summary() => store.isEmpty
      ? 'Пока пусто'
      : '${plural(store.tracks.length, 'трек', 'трека', 'треков')} · ${plural(store.albums.length, 'альбом', 'альбома', 'альбомов')} · ${formatBytes(store.totalBytes)} на iPhone';

  Widget _nothingFound() => Center(child: Padding(padding: const EdgeInsets.all(32), child: Text('Ничего не нашлось', style: RitmText.subtitle)));

  Widget _albums(String q) {
    final sections = <MapEntry<String, List<Album>>>[];
    for (final entry in store.albumsByArtist.entries) {
      final albums = entry.value.where((a) => _matches(q, [a.title, a.artist])).toList();
      if (albums.isNotEmpty) sections.add(MapEntry(entry.key, albums));
    }
    if (sections.isEmpty) return _nothingFound();
    return ListView(padding: const EdgeInsets.only(bottom: 16), children: [
      for (final section in sections) ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
            Expanded(child: Text(section.key, maxLines: 1, overflow: TextOverflow.ellipsis, style: RitmText.title)),
            const SizedBox(width: 8),
            Text(plural(section.value.length, 'альбом', 'альбома', 'альбомов'), style: RitmText.onest(13, 16, FontWeight.w400, color: RitmColors.textMuted)),
          ]),
        ),
        SizedBox(
          height: 124 + 6 + 18 + 2 + 16,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: section.value.length,
            separatorBuilder: (_, __) => const SizedBox(width: RitmSpace.cards),
            itemBuilder: (context, i) => _AlbumCard(album: section.value[i], onTap: () => _openAlbum(section.value[i])),
          ),
        ),
      ],
    ]);
  }

  Widget _artists(String q) {
    final entries = store.albumsByArtist.entries.where((e) => _matches(q, [e.key])).toList();
    if (entries.isEmpty) return _nothingFound();
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 8, 8, 16),
      itemCount: entries.length,
      itemBuilder: (context, i) {
        final name = entries[i].key;
        final albums = entries[i].value;
        final tracks = albums.fold(0, (s, a) => s + a.tracks.length);
        return InkWell(
          onTap: () => Navigator.of(context).push(ritmPage((_) => _ArtistScreen(artist: name, store: store, handler: widget.handler))),
          child: Container(
            height: 68,
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: RitmColors.hairline))),
            child: Row(children: [
              RitmCover(bytes: albums.first.artwork, seed: albums.first.title, size: 48, radius: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: RitmText.body),
                  const SizedBox(height: 2),
                  Text('${plural(albums.length, 'альбом', 'альбома', 'альбомов')} · ${plural(tracks, 'трек', 'трека', 'треков')}', style: RitmText.caption),
                ]),
              ),
              const SizedBox(width: RitmSpace.tap, child: Icon(Icons.chevron_right_rounded, size: 22, color: RitmColors.textMuted)),
            ]),
          ),
        );
      },
    );
  }

  Widget _tracks(String q) {
    final tracks = store.tracks.where((t) => _matches(q, [t.title, t.artist, t.album])).toList();
    if (tracks.isEmpty) return _nothingFound();
    return StreamBuilder<MediaItem?>(
      stream: widget.handler.mediaItem,
      builder: (context, current) => ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        itemCount: tracks.length,
        itemBuilder: (context, i) {
          final track = tracks[i];
          final active = track.id == current.data?.id;
          return InkWell(
            onTap: () => widget.handler.playTracks(tracks, startIndex: i, from: q.isEmpty ? 'Все треки' : 'Поиск: ${_query.text.trim()}', label: 'Играет из библиотеки'),
            child: Container(
              height: 60,
              decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: RitmColors.hairline))),
              child: Row(children: [
                RitmCover(bytes: track.artwork, seed: track.album, size: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(track.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: RitmText.onest(15, 20, active ? FontWeight.w700 : FontWeight.w500, color: active ? RitmColors.orange : RitmColors.text)),
                    const SizedBox(height: 2),
                    Text('${track.artist} · ${track.album}', maxLines: 1, overflow: TextOverflow.ellipsis, style: RitmText.caption),
                  ]),
                ),
                if (track.duration != null) ...[
                  const SizedBox(width: 12),
                  Text(formatDuration(track.duration!), style: RitmText.onest(13, 16, FontWeight.w400, color: RitmColors.textMuted, tabular: true)),
                ],
              ]),
            ),
          );
        },
      ),
    );
  }

  Widget _empty() => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(color: RitmColors.surface, borderRadius: BorderRadius.circular(22)),
              child: const Icon(Icons.album_outlined, size: 34, color: RitmColors.orange),
            ),
            const SizedBox(height: 20),
            Text('Здесь будет твоя музыка', textAlign: TextAlign.center, style: RitmText.title),
            const SizedBox(height: 8),
            Text('Выбери файлы на iPhone или в iCloud Drive. Обложки и названия альбомов ritm возьмёт из тегов.', textAlign: TextAlign.center, style: RitmText.onest(14, 20, FontWeight.w400, color: RitmColors.textMuted)),
            const SizedBox(height: 24),
            SizedBox(width: 260, child: RitmPillButton(label: 'Добавить из «Файлов»', primary: true, onTap: store.busy ? null : widget.onImport)),
          ]),
        ),
      );
}

class _AlbumCard extends StatelessWidget {
  const _AlbumCard({required this.album, required this.onTap, this.size = 124});
  final Album album;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: size,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            RitmCover(bytes: album.artwork, seed: album.title, size: size, radius: RitmRadii.cover),
            const SizedBox(height: 6),
            Text(album.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: RitmText.label),
            const SizedBox(height: 2),
            Text([if (album.year != null) '${album.year}', plural(album.tracks.length, 'трек', 'трека', 'треков')].join(' · '), maxLines: 1, overflow: TextOverflow.ellipsis, style: RitmText.caption),
          ]),
        ),
      );
}

/// Альбомы одного исполнителя — сеткой в две колонки.
class _ArtistScreen extends StatelessWidget {
  const _ArtistScreen({required this.artist, required this.store, required this.handler});
  final String artist;
  final LibraryStore store;
  final MusicAudioHandler handler;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final albums = store.albumsByArtist[artist] ?? const <Album>[];
          if (albums.isEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted) Navigator.of(context).maybePop();
            });
          }
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            RitmHeader(children: [
              RitmCircleButton(icon: Icons.chevron_left_rounded, iconSize: 26, label: 'Назад в библиотеку', onTap: () => Navigator.of(context).maybePop()),
            ]),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(artist, maxLines: 2, overflow: TextOverflow.ellipsis, style: RitmText.display),
                const SizedBox(height: 6),
                Text(plural(albums.length, 'альбом', 'альбома', 'альбомов'), style: RitmText.subtitle),
              ]),
            ),
            Expanded(
              child: LayoutBuilder(builder: (context, box) {
                final size = (box.maxWidth - 40 - RitmSpace.cards) / 2;
                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: RitmSpace.cards, mainAxisSpacing: 18, mainAxisExtent: size + 44),
                  itemCount: albums.length,
                  itemBuilder: (context, i) => _AlbumCard(
                    album: albums[i],
                    size: size,
                    onTap: () => Navigator.of(context).push(ritmPage((_) => AlbumScreen(albumKey: albums[i].key, store: store, handler: handler))),
                  ),
                );
              }),
            ),
          ]);
        },
      );
}

/// Страница внутри вкладки: свой фон, чтобы при переходе не просвечивал предыдущий экран.
Route<T> ritmPage<T>(WidgetBuilder builder) => MaterialPageRoute<T>(builder: (context) => Material(color: RitmColors.canvas, child: builder(context)));
