import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:media_metadata/media_metadata.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class Track {
  const Track({
    required this.file,
    required this.title,
    required this.artist,
    required this.album,
    required this.sizeBytes,
    this.artwork,
    this.trackNumber,
    this.year,
    this.duration,
  });
  final File file;
  final String title;
  final String artist;
  final String album;
  final int sizeBytes;
  final Uint8List? artwork;
  final int? trackNumber;
  final int? year;
  final Duration? duration;

  String get id => file.path;
  String get albumKey => '$artist\u0000$album';

  /// Формат для плашки в плеере: FLAC, MP3, ALAC…
  String get format {
    final ext = p.extension(file.path).toLowerCase().replaceFirst('.', '');
    return switch (ext) { 'm4a' => 'M4A', '' => 'AUDIO', _ => ext.toUpperCase() };
  }
}

class Album {
  Album(this.artist, this.title, this.tracks)
      : artwork = tracks.where((t) => t.artwork != null).firstOrNull?.artwork,
        year = tracks.where((t) => t.year != null && t.year! > 0).firstOrNull?.year;
  final String artist;
  final String title;
  final List<Track> tracks;
  final Uint8List? artwork;
  final int? year;

  String get key => '$artist\u0000$title';
  Duration get duration => tracks.fold(Duration.zero, (sum, t) => sum + (t.duration ?? Duration.zero));
}

/// Локальная библиотека: файлы в приватной папке приложения + теги из метаданных.
class LibraryStore extends ChangeNotifier {
  static const extensions = ['mp3', 'flac', 'm4a', 'aac', 'wav', 'alac'];

  List<Track> _tracks = const [];
  List<Album> _albums = const [];
  bool loaded = false;
  bool busy = false;
  String? error;

  List<Track> get tracks => _tracks;
  List<Album> get albums => _albums;
  bool get isEmpty => _tracks.isEmpty;
  int get totalBytes => _tracks.fold(0, (sum, t) => sum + t.sizeBytes);

  Map<String, List<Album>> get albumsByArtist {
    final map = <String, List<Album>>{};
    for (final album in _albums) {
      map.putIfAbsent(album.artist, () => []).add(album);
    }
    return map;
  }

  Track? trackById(String id) => _tracks.where((t) => t.id == id).firstOrNull;
  Album? albumByKey(String key) => _albums.where((a) => a.key == key).firstOrNull;

  Future<Directory> _musicDirectory() async {
    final documents = await getApplicationDocumentsDirectory();
    return Directory(p.join(documents.path, 'MusicONE'))..createSync(recursive: true);
  }

  Future<void> load() async {
    final directory = await _musicDirectory();
    final files = directory.listSync().whereType<File>().where(
        (file) => extensions.contains(p.extension(file.path).toLowerCase().replaceFirst('.', '')));
    final tracks = <Track>[];
    for (final file in files) {
      Metadata? metadata;
      try {
        metadata = await MediaMetadata.read(file.path);
      } catch (_) {
        // Файл без читаемых тегов всё равно показываем — по имени файла.
      }
      tracks.add(Track(
        file: file,
        title: _nonempty(metadata?.title) ?? p.basenameWithoutExtension(file.path),
        artist: _nonempty(metadata?.albumArtist) ?? _nonempty(metadata?.artist) ?? 'Неизвестный исполнитель',
        album: _nonempty(metadata?.album) ?? 'Без альбома',
        sizeBytes: file.lengthSync(),
        artwork: metadata?.imageMetadata?.data,
        trackNumber: metadata?.trackNumber,
        year: metadata?.year,
        duration: metadata?.duration,
      ));
    }
    tracks.sort((a, b) {
      final artistOrder = a.artist.toLowerCase().compareTo(b.artist.toLowerCase());
      if (artistOrder != 0) return artistOrder;
      final albumOrder = a.album.toLowerCase().compareTo(b.album.toLowerCase());
      if (albumOrder != 0) return albumOrder;
      final numberOrder = (a.trackNumber ?? 999).compareTo(b.trackNumber ?? 999);
      return numberOrder != 0 ? numberOrder : a.title.toLowerCase().compareTo(b.title.toLowerCase());
    });
    final groups = <String, List<Track>>{};
    for (final track in tracks) {
      groups.putIfAbsent(track.albumKey, () => []).add(track);
    }
    _tracks = tracks;
    _albums = [for (final items in groups.values) Album(items.first.artist, items.first.album, items)];
    loaded = true;
    notifyListeners();
  }

  /// Импорт из «Файлов». Возвращает число добавленных файлов.
  Future<int> importFromFiles() async {
    if (busy) return 0;
    busy = true;
    error = null;
    notifyListeners();
    var added = 0;
    try {
      final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: extensions, allowMultiple: true);
      if (result == null) return 0;
      final directory = await _musicDirectory();
      for (final selected in result.files) {
        final sourcePath = selected.path;
        if (sourcePath == null) continue;
        final source = File(sourcePath);
        if (!await source.exists()) continue;
        var target = p.join(directory.path, p.basename(sourcePath));
        if (await File(target).exists()) {
          target = p.join(directory.path, '${p.basenameWithoutExtension(target)}-${DateTime.now().microsecondsSinceEpoch}${p.extension(target)}');
        }
        await source.copy(target);
        added++;
      }
      await load();
    } catch (e) {
      error = 'Не удалось импортировать файлы: $e';
    } finally {
      busy = false;
      notifyListeners();
    }
    return added;
  }

  Future<void> delete(Iterable<Track> tracks) async {
    for (final track in tracks.toList()) {
      try {
        await track.file.delete();
      } catch (_) {
        // Файла уже нет — библиотека всё равно перечитается ниже.
      }
    }
    await load();
  }

  String? _nonempty(String? value) => value == null || value.trim().isEmpty ? null : value.trim();
}

String formatBytes(int bytes) {
  const mb = 1024 * 1024;
  if (bytes >= 1024 * mb) return '${(bytes / (1024 * mb)).toStringAsFixed(1).replaceAll('.', ',')} ГБ';
  if (bytes >= mb) return '${(bytes / mb).round()} МБ';
  return '${(bytes / 1024).ceil()} КБ';
}
