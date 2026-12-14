import 'dart:async';
import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import '../../models/media_item_model.dart';
import '../../services/audio_player_handler.dart';
import 'library_provider.dart';

/// Exposes reactive playback state, sleep timer, playback speed, equalizer
/// preset, shuffle, and repeat controls to the Shrutivi UI.
class PlayerProvider extends ChangeNotifier {
  final ShrutiviAudioHandler _handler;
  final LibraryProvider _library;

  Timer? _sleepTimer;
  Timer? _countdownTicker;
  DateTime? _sleepTargetTime;
  Duration? _sleepRemaining;
  double _playbackSpeed = 1.0;

  bool _isPlaying = false;
  bool _isBuffering = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;

  final List<StreamSubscription<dynamic>> _subs = [];

  PlayerProvider({
    required ShrutiviAudioHandler handler,
    required LibraryProvider library,
  })  : _handler = handler,
        _library = library {
    _handler.onTrackStarted = (track) {
      _library.recordHistory(track);
    };
    _bindListeners();
  }

  ShrutiviTrack? get currentTrack => _handler.currentTrackNotifier.value;
  List<ShrutiviTrack> get queue => _handler.queueNotifier.value;
  String? get errorMessage => _handler.errorNotifier.value;
  bool get isResolving => _handler.isResolvingNotifier.value;

  bool get isPlaying => _isPlaying;
  bool get isBuffering => _isBuffering || _handler.isResolvingNotifier.value;
  Duration get position => _position;
  Duration get duration => _duration;
  double get playbackSpeed => _playbackSpeed;
  bool get shuffleEnabled => _handler.shuffleEnabled;
  AudioServiceRepeatMode get repeatMode => _handler.repeatMode;
  Duration? get sleepTimerRemaining => _sleepRemaining;
  bool get hasSleepTimer => _sleepRemaining != null;
  String get eqPreset => _library.eqPreset;

  void _bindListeners() {
    _handler.currentTrackNotifier.addListener(notifyListeners);
    _handler.queueNotifier.addListener(notifyListeners);
    _handler.errorNotifier.addListener(notifyListeners);
    _handler.isResolvingNotifier.addListener(notifyListeners);

    _subs.add(
      _handler.player.playingStream.listen((playing) {
        _isPlaying = playing;
        notifyListeners();
      }),
    );

    _subs.add(
      _handler.player.processingStateStream.listen((state) {
        _isBuffering = state == ProcessingState.loading ||
            state == ProcessingState.buffering;
        notifyListeners();
      }),
    );

    _subs.add(
      _handler.player.positionStream.listen((pos) {
        _position = pos;
        notifyListeners();
      }),
    );

    _subs.add(
      _handler.player.durationStream.listen((dur) {
        if (dur != null) {
          _duration = dur;
          notifyListeners();
        } else if (currentTrack != null && currentTrack!.durationSeconds > 0) {
          _duration = Duration(seconds: currentTrack!.durationSeconds);
          notifyListeners();
        } else {
          _duration = Duration.zero;
          notifyListeners();
        }
      }),
    );
  }

  Future<void> playTrack(ShrutiviTrack track, {List<ShrutiviTrack>? queue}) async {
    if (queue != null && queue.isNotEmpty) {
      final index = queue.indexWhere((t) => t.id == track.id);
      await _handler.playQueue(queue, initialIndex: index >= 0 ? index : 0);
    } else {
      await _handler.playSingleTrack(track);
    }
  }

  Future<void> togglePlayPause() async {
    if (_isPlaying) {
      await _handler.pause();
    } else {
      await _handler.play();
    }
  }

  Future<void> skipNext() => _handler.skipToNext();
  Future<void> skipPrevious() => _handler.skipToPrevious();
  Future<void> seekTo(Duration position) => _handler.seek(position);

  Future<void> toggleShuffle() async {
    final next = _handler.shuffleEnabled
        ? AudioServiceShuffleMode.none
        : AudioServiceShuffleMode.all;
    await _handler.setShuffleMode(next);
    notifyListeners();
  }

  Future<void> cycleRepeatMode() async {
    final current = _handler.repeatMode;
    final AudioServiceRepeatMode next;
    switch (current) {
      case AudioServiceRepeatMode.none:
        next = AudioServiceRepeatMode.all;
        break;
      case AudioServiceRepeatMode.all:
        next = AudioServiceRepeatMode.one;
        break;
      case AudioServiceRepeatMode.one:
      case AudioServiceRepeatMode.group:
        next = AudioServiceRepeatMode.none;
        break;
    }
    await _handler.setRepeatMode(next);
    notifyListeners();
  }

  Future<void> setPlaybackSpeed(double speed) async {
    _playbackSpeed = speed;
    await _handler.setSpeed(speed);
    notifyListeners();
  }

  Future<void> setEqPreset(String preset) async {
    await _library.setEqPreset(preset);
    notifyListeners();
  }

  void startSleepTimer(Duration duration) {
    cancelSleepTimer(notify: false);
    _sleepTargetTime = DateTime.now().add(duration);
    _sleepRemaining = duration;

    _sleepTimer = Timer(duration, () async {
      await _handler.pause();
      cancelSleepTimer();
    });

    _countdownTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_sleepTargetTime == null) return;
      final diff = _sleepTargetTime!.difference(DateTime.now());
      if (diff.isNegative) {
        cancelSleepTimer();
      } else {
        _sleepRemaining = diff;
        notifyListeners();
      }
    });

    notifyListeners();
  }

  void cancelSleepTimer({bool notify = true}) {
    _sleepTimer?.cancel();
    _countdownTicker?.cancel();
    _sleepTimer = null;
    _countdownTicker = null;
    _sleepTargetTime = null;
    _sleepRemaining = null;
    if (notify) notifyListeners();
  }

  @override
  void dispose() {
    cancelSleepTimer(notify: false);
    for (final sub in _subs) {
      sub.cancel();
    }
    _handler.currentTrackNotifier.removeListener(notifyListeners);
    _handler.queueNotifier.removeListener(notifyListeners);
    _handler.errorNotifier.removeListener(notifyListeners);
    _handler.isResolvingNotifier.removeListener(notifyListeners);
    super.dispose();
  }
}
