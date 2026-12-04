import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';

import '../library/library_store.dart';

/// Player with a queue: background and lock screen via audio_service, audio via just_audio.
class MusicAudioHandler extends BaseAudioHandler with SeekHandler {
  final AudioPlayer _player = AudioPlayer();

  /// Where the queue plays from — the album title for the player header.
  String? sourceTitle;
  String sourceLabel = 'Playing from album';

  MusicAudioHandler() {
    _player.playbackEventStream.listen((_) => _publishState(), onError: (_) {});
    _player.shuffleModeEnabledStream.listen((_) => _publishState());
    _player.loopModeStream.listen((_) => _publishState());
    _player.currentIndexStream.listen((index) {
      if (index != null && index < queue.value.length) mediaItem.add(queue.value[index]);
    });
    _player.durationStream.listen((duration) {
      final item = mediaItem.value;
      if (item != null && duration != null && item.duration != duration) mediaItem.add(item.copyWith(duration: duration));
    });
    _player.processingStateStream.listen((state) async {
      // The queue finished: pause at the start instead of hanging in "completed".
      if (state == ProcessingState.completed) {
        await _player.pause();
        await _player.seek(Duration.zero, index: _player.effectiveIndices.firstOrNull ?? 0);
      }
    });
  }

  Stream<Duration> get positionStream => _player.positionStream;
  Duration get position => _player.position;
  bool get shuffleEnabled => _player.shuffleModeEnabled;
  LoopMode get loopMode => _player.loopMode;

  /// Replaces the queue and starts playing from [startIndex].
  Future<void> playTracks(List<Track> tracks, {int startIndex = 0, bool shuffle = false, String? from, String label = 'Playing from album'}) async {
    if (tracks.isEmpty) return;
    final items = [
      for (final t in tracks)
        MediaItem(id: t.id, title: t.title, artist: t.artist, album: t.album, duration: t.duration, extras: {'format': t.format}),
    ];
    sourceTitle = from;
    sourceLabel = label;
    queue.add(items);
    await _player.setShuffleModeEnabled(shuffle);
    await _player.setAudioSources(
      [for (final item in items) AudioSource.uri(Uri.file(item.id), tag: item)],
      initialIndex: shuffle ? null : startIndex,
      initialPosition: Duration.zero,
    );
    if (shuffle) await _player.shuffle();
    await play();
  }

  /// Removes files deleted from the library from the queue.
  Future<void> removeFromQueue(Set<String> ids) async {
    final items = [...queue.value];
    for (var i = items.length - 1; i >= 0; i--) {
      if (!ids.contains(items[i].id)) continue;
      items.removeAt(i);
      await _player.removeAudioSourceAt(i);
    }
    queue.add(items);
    if (items.isEmpty) {
      await _player.stop();
      mediaItem.add(null);
    }
  }

  Future<void> toggleShuffle() async {
    final enable = !_player.shuffleModeEnabled;
    if (enable) await _player.shuffle();
    await _player.setShuffleModeEnabled(enable);
  }

  /// Repeat cycle: off → queue → single track.
  Future<void> cycleRepeat() => _player.setLoopMode(switch (_player.loopMode) {
        LoopMode.off => LoopMode.all,
        LoopMode.all => LoopMode.one,
        LoopMode.one => LoopMode.off,
      });

  // just_audio completes play() only when playback stops,
  // so we do not await it: otherwise everything after play would hang until the track ends.
  @override
  Future<void> play() async {
    _player.play().catchError((Object _) {});
  }
  @override
  Future<void> pause() => _player.pause();
  @override
  Future<void> seek(Duration position) => _player.seek(position);
  @override
  Future<void> skipToNext() async {
    if (_player.hasNext) await _player.seekToNext();
  }

  @override
  Future<void> skipToPrevious() async {
    // As in familiar players: after three seconds, previous rewinds to the start of the track.
    if (_player.position > const Duration(seconds: 3) || !_player.hasPrevious) {
      await _player.seek(Duration.zero);
    } else {
      await _player.seekToPrevious();
    }
  }

  @override
  Future<void> skipToQueueItem(int index) async {
    await _player.seek(Duration.zero, index: index);
    await play();
  }

  @override
  Future<void> stop() async {
    await _player.stop();
    return super.stop();
  }

  void _publishState() {
    playbackState.add(PlaybackState(
      controls: [
        MediaControl.skipToPrevious,
        if (_player.playing) MediaControl.pause else MediaControl.play,
        MediaControl.skipToNext,
      ],
      systemActions: const {MediaAction.seek},
      androidCompactActionIndices: const [0, 1, 2],
      processingState: switch (_player.processingState) {
        ProcessingState.idle => AudioProcessingState.idle,
        ProcessingState.loading => AudioProcessingState.loading,
        ProcessingState.buffering => AudioProcessingState.buffering,
        ProcessingState.ready => AudioProcessingState.ready,
        ProcessingState.completed => AudioProcessingState.completed,
      },
      playing: _player.playing,
      updatePosition: _player.position,
      bufferedPosition: _player.bufferedPosition,
      speed: _player.speed,
      queueIndex: _player.currentIndex,
      shuffleMode: _player.shuffleModeEnabled ? AudioServiceShuffleMode.all : AudioServiceShuffleMode.none,
      repeatMode: switch (_player.loopMode) {
        LoopMode.off => AudioServiceRepeatMode.none,
        LoopMode.one => AudioServiceRepeatMode.one,
        LoopMode.all => AudioServiceRepeatMode.all,
      },
    ));
  }
}
