import 'dart:async';
import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import '../models/media_item_model.dart';
import 'music_engine_service.dart';

/// Background audio handler powered by `just_audio` + `audio_service`.
///
/// Manages Android media notification controls, lockscreen metadata, audio
/// focus interruptions, dynamic Music Engine stream resolution, playback speed,
/// repeat, and shuffle.
class ShrutiviAudioHandler extends BaseAudioHandler
    with QueueHandler, SeekHandler {
  final AudioPlayer _player = AudioPlayer();
  final MusicEngineService _musicEngine;

  List<ShrutiviTrack> _trackQueue = [];
  int _currentIndex = 0;
  bool _shuffleEnabled = false;
  AudioServiceRepeatMode _repeatMode = AudioServiceRepeatMode.none;

  final ValueNotifier<ShrutiviTrack?> currentTrackNotifier =
      ValueNotifier<ShrutiviTrack?>(null);
  final ValueNotifier<List<ShrutiviTrack>> queueNotifier =
      ValueNotifier<List<ShrutiviTrack>>([]);
  final ValueNotifier<String?> errorNotifier = ValueNotifier<String?>(null);
  final ValueNotifier<bool> isResolvingNotifier = ValueNotifier<bool>(false);

  void Function(ShrutiviTrack track)? onTrackStarted;

  ShrutiviAudioHandler({required MusicEngineService musicEngine})
      : _musicEngine = musicEngine {
    _initSessionAndListeners();
  }

  AudioPlayer get player => _player;
  bool get shuffleEnabled => _shuffleEnabled;
  AudioServiceRepeatMode get repeatMode => _repeatMode;

  Future<void> _initSessionAndListeners() async {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());

    session.interruptionEventStream.listen((event) {
      if (event.begin) {
        switch (event.type) {
          case AudioInterruptionType.duck:
            _player.setVolume(0.35);
            break;
          case AudioInterruptionType.pause:
          case AudioInterruptionType.unknown:
            pause();
            break;
        }
      } else {
        switch (event.type) {
          case AudioInterruptionType.duck:
            _player.setVolume(1.0);
            break;
          case AudioInterruptionType.pause:
            play();
            break;
          case AudioInterruptionType.unknown:
            break;
        }
      }
    });

    session.becomingNoisyEventStream.listen((_) {
      pause();
    });

    _player.playbackEventStream.listen(_broadcastPlaybackState);

    _player.processingStateStream.listen((state) {
      if (state == ProcessingState.completed) {
        _handleTrackCompleted();
      }
    });
  }

  void _broadcastPlaybackState(PlaybackEvent event) {
    final playing = _player.playing;
    final current = currentTrackNotifier.value;
    final isLive = current?.isLive ?? false;

    playbackState.add(
      playbackState.value.copyWith(
        controls: [
          MediaControl.skipToPrevious,
          if (playing) MediaControl.pause else MediaControl.play,
          MediaControl.skipToNext,
          MediaControl.stop,
        ],
        systemActions: isLive
            ? const {MediaAction.stop}
            : const {
                MediaAction.seek,
                MediaAction.seekForward,
                MediaAction.seekBackward,
              },
        androidCompactActionIndices: const [0, 1, 2],
        processingState: _mapProcessingState(_player.processingState),
        playing: playing,
        updatePosition: _player.position,
        bufferedPosition: _player.bufferedPosition,
        speed: _player.speed,
        queueIndex: _currentIndex,
      ),
    );
  }

  AudioProcessingState _mapProcessingState(ProcessingState state) {
    switch (state) {
      case ProcessingState.idle:
        return AudioProcessingState.idle;
      case ProcessingState.loading:
        return AudioProcessingState.loading;
      case ProcessingState.buffering:
        return AudioProcessingState.buffering;
      case ProcessingState.ready:
        return AudioProcessingState.ready;
      case ProcessingState.completed:
        return AudioProcessingState.completed;
    }
  }

  Future<void> playQueue(
    List<ShrutiviTrack> tracks, {
    int initialIndex = 0,
  }) async {
    if (tracks.isEmpty) return;
    _trackQueue = List<ShrutiviTrack>.from(tracks);
    _currentIndex = initialIndex.clamp(0, _trackQueue.length - 1);
    queueNotifier.value = List<ShrutiviTrack>.unmodifiable(_trackQueue);

    queue.add(_trackQueue.map(_toMediaItem).toList());
    await _loadAndPlayIndex(_currentIndex);
  }

  Future<void> playSingleTrack(ShrutiviTrack track) async {
    await playQueue([track], initialIndex: 0);
  }

  Future<void> _loadAndPlayIndex(int index) async {
    if (index < 0 || index >= _trackQueue.length) return;
    _currentIndex = index;
    var track = _trackQueue[index];
    errorNotifier.value = null;
    isResolvingNotifier.value = true;
    currentTrackNotifier.value = track;

    try {
      String? resolvedUrl = track.streamUrl;
      if (resolvedUrl.isEmpty && track.sourceType == 'music') {
        resolvedUrl = await _musicEngine.resolveAudioStreamUrl(track);
        if (resolvedUrl != null && resolvedUrl.isNotEmpty) {
          track = track.copyWith(streamUrl: resolvedUrl);
          _trackQueue[index] = track;
          currentTrackNotifier.value = track;
        }
      }

      if (resolvedUrl == null || resolvedUrl.isEmpty) {
        errorNotifier.value = 'Unable to resolve audio stream for "${track.title}".';
        isResolvingNotifier.value = false;
        return;
      }

      mediaItem.add(_toMediaItem(track));
      await _player.setAudioSource(
        AudioSource.uri(
          Uri.parse(resolvedUrl),
          headers: track.sourceType == 'music'
              ? null
              : const {'User-Agent': 'ShrutiviAudioApp/1.0'},
        ),
      );

      // Live radio should always run at 1.0x speed.
      if (track.isLive && _player.speed != 1.0) {
        await _player.setSpeed(1.0);
      }

      isResolvingNotifier.value = false;
      onTrackStarted?.call(track);
      await _player.play();
    } catch (e) {
      isResolvingNotifier.value = false;
      errorNotifier.value = 'Playback failed: ${e.toString()}';
    }
  }

  void _handleTrackCompleted() {
    if (_repeatMode == AudioServiceRepeatMode.one) {
      _player.seek(Duration.zero);
      _player.play();
      return;
    }
    if (_currentIndex < _trackQueue.length - 1 ||
        _repeatMode == AudioServiceRepeatMode.all ||
        _shuffleEnabled) {
      skipToNext();
    }
  }

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> stop() async {
    await _player.stop();
    await super.stop();
  }

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> setSpeed(double speed) => _player.setSpeed(speed);

  @override
  Future<void> skipToNext() async {
    if (_trackQueue.isEmpty) return;
    if (_shuffleEnabled && _trackQueue.length > 1) {
      final candidates = List.generate(_trackQueue.length, (i) => i)
        ..remove(_currentIndex);
      candidates.shuffle();
      await _loadAndPlayIndex(candidates.first);
      return;
    }

    final nextIndex = _currentIndex + 1;
    if (nextIndex < _trackQueue.length) {
      await _loadAndPlayIndex(nextIndex);
    } else if (_repeatMode == AudioServiceRepeatMode.all) {
      await _loadAndPlayIndex(0);
    }
  }

  @override
  Future<void> skipToPrevious() async {
    if (_trackQueue.isEmpty) return;
    if (_player.position.inSeconds > 4 &&
        !(currentTrackNotifier.value?.isLive ?? false)) {
      await seek(Duration.zero);
      return;
    }
    final prevIndex = _currentIndex - 1;
    if (prevIndex >= 0) {
      await _loadAndPlayIndex(prevIndex);
    } else if (_repeatMode == AudioServiceRepeatMode.all) {
      await _loadAndPlayIndex(_trackQueue.length - 1);
    }
  }

  @override
  Future<void> setRepeatMode(AudioServiceRepeatMode repeatMode) async {
    _repeatMode = repeatMode;
    playbackState.add(playbackState.value.copyWith(repeatMode: repeatMode));
  }

  @override
  Future<void> setShuffleMode(AudioServiceShuffleMode shuffleMode) async {
    _shuffleEnabled = shuffleMode != AudioServiceShuffleMode.none;
    playbackState.add(playbackState.value.copyWith(shuffleMode: shuffleMode));
  }

  MediaItem _toMediaItem(ShrutiviTrack track) {
    return MediaItem(
      id: track.id,
      title: track.title,
      artist: track.artist,
      album: 'Shrutivi • ${track.sourceLabel}',
      duration: track.durationSeconds > 0
          ? Duration(seconds: track.durationSeconds)
          : null,
      artUri: track.artworkUrl.startsWith('http')
          ? Uri.tryParse(track.artworkUrl)
          : null,
      extras: {'sourceType': track.sourceType, 'isLive': track.isLive},
    );
  }

  Future<void> disposeHandler() async {
    await _player.dispose();
    currentTrackNotifier.dispose();
    queueNotifier.dispose();
    errorNotifier.dispose();
    isResolvingNotifier.dispose();
  }
}
