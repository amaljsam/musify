import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/track.dart';
import '../models/album.dart';
import 'api_service.dart';
import 'auth_manager.dart';
import '../globals.dart';

class AudioManager extends ChangeNotifier {
  static final AudioManager _instance = AudioManager._internal();
  factory AudioManager() => _instance;
  AudioManager._internal() {
    _audioPlayer.onPlayerStateChanged.listen((state) {
      _playerState = state;
      notifyListeners();
    });
    _audioPlayer.onDurationChanged.listen((newDuration) {
      _totalDuration = newDuration;
      notifyListeners();
    });
    _audioPlayer.onPositionChanged.listen((newPosition) {
      _currentPosition = newPosition;
      notifyListeners();
    });
    _audioPlayer.onPlayerComplete.listen((event) {
      if (_isAutoplayOn || _isRepeatOn) {
        playNext();
      }
    });
  }

  final AudioPlayer _audioPlayer = AudioPlayer();
  final ApiService _apiService = ApiService();
  Track? _currentTrack;
  List<Track> _queue = [];
  List<Track> _originalQueue = [];
  List<Track> _history = [];
  List<Album> _albumHistory = [];
  int _currentIndex = -1;
  PlayerState _playerState = PlayerState.stopped;
  Duration _totalDuration = Duration.zero;
  Duration _currentPosition = Duration.zero;
  bool _isShuffleOn = false;
  bool _isRepeatOn = false;
  bool _isAutoplayOn = true; // Default value is now true

  Track? get currentTrack => _currentTrack;
  List<Track> get queue => _queue;
  List<Track> get history => _history;
  List<Album> get albumHistory => _albumHistory;
  int get currentIndex => _currentIndex;
  PlayerState get playerState => _playerState;
  bool get isPlaying => _playerState == PlayerState.playing;
  Duration get totalDuration => _totalDuration;
  Duration get currentPosition => _currentPosition;
  bool get hasNext => _currentIndex < _queue.length - 1;
  bool get hasPrevious => _currentIndex > 0;
  bool get isShuffleOn => _isShuffleOn;
  bool get isRepeatOn => _isRepeatOn;
  bool get isAutoplayOn => _isAutoplayOn;

  Future<bool> playQueue(List<Track> queue, int startIndex) async {
    if (!authManager.isLoggedIn) {
      return false; // Indicate that login is required
    }
    _originalQueue = List.from(queue);
    _queue = List.from(queue);
    _currentIndex = startIndex;

    if (_isShuffleOn) {
      _shuffleQueue();
    } else {
      await _playCurrent();
    }
    return true; // Indicate success
  }

  Future<void> _playCurrent() async {
    if (_currentIndex >= 0 && _currentIndex < _queue.length) {
      _currentTrack = _queue[_currentIndex];
      _addToHistory(_currentTrack!);
      if (_currentTrack!.previewUrl != null) {
        await _audioPlayer.stop();
        await _audioPlayer.play(UrlSource(_currentTrack!.previewUrl!));
      }
      notifyListeners();
    }
  }

  void _addToHistory(Track track) {
    if (authManager.isLoggedIn) {
      final album = Album(
        id: track.albumId,
        artistId: track.artistId,
        title: track.albumTitle,
        artistName: track.artistName,
        imageUrl: track.albumCoverUrl?.replaceAll('100x100', '600x600') ?? '',
      );
      firestoreService.addAlbumToHistory(authManager.currentUser!.uid, album);
    }

    _history.removeWhere((t) => t.id == track.id);
    _history.insert(0, track);
    if (_history.length > 50) {
      _history.removeLast();
    }

    notifyListeners();
  }

  void clearHistory() {
    _history.clear();
    _albumHistory.clear(); // This is now managed by Firestore for logged-in users
    if (authManager.isLoggedIn) {
      firestoreService.clearRecentlyPlayed(authManager.currentUser!.uid);
    }
    notifyListeners();
  }

  Future<void> playNext() async {
    if (hasNext) {
      _currentIndex++;
      await _playCurrent();
    } else if (_isRepeatOn) {
      _currentIndex = 0;
      await _playCurrent();
    } else if (_isAutoplayOn && _currentTrack != null) {
      try {
        final artistId = _currentTrack!.artistId;
        List<Track> relatedTracks = await _apiService.fetchArtistTopTracks(artistId);
        relatedTracks.removeWhere((newTrack) => _originalQueue.any((oldTrack) => oldTrack.id == newTrack.id));
        if (relatedTracks.isNotEmpty) {
          playQueue(relatedTracks, 0);
        }
      } catch (e) {
        print("Autoplay failed: $e");
      }
    }
  }

  Future<void> playPrevious() async {
    if (hasPrevious) {
      _currentIndex--;
      await _playCurrent();
    }
  }

  void setShuffle(bool enabled) {
    _isShuffleOn = enabled;
    if (_isShuffleOn) {
      _shuffleQueue();
    } else {
      _queue = List.from(_originalQueue);
      _currentIndex = _queue.indexWhere((track) => track.id == _currentTrack?.id);
    }
    notifyListeners();
  }

  void toggleShuffle() {
    setShuffle(!_isShuffleOn);
  }

  void _shuffleQueue() {
    if (_currentTrack != null) {
      List<Track> remainingTracks = List.from(_queue);
      remainingTracks.removeWhere((track) => track.id == _currentTrack!.id);
      remainingTracks.shuffle();
      _queue = [_currentTrack!, ...remainingTracks];
      _currentIndex = 0;
    }
  }

  void removeFromQueue(int trackId) {
    final indexToRemove = _queue.indexWhere((track) => track.id == trackId);
    if (indexToRemove == -1) return;

    _queue.removeAt(indexToRemove);
    _originalQueue.removeWhere((track) => track.id == trackId);

    if (_currentIndex == indexToRemove) {
      // If the removed track was the current one, play the next one or stop.
      if (_queue.isNotEmpty) {
        _currentIndex = indexToRemove % _queue.length; // Play next song in place
        _playCurrent();
      } else {
        _audioPlayer.stop();
        _currentTrack = null;
        _currentIndex = -1;
      }
    } else if (_currentIndex > indexToRemove) {
      // If the removed track was before the current one, decrement the index.
      _currentIndex--;
    }

    notifyListeners();
  }

  void toggleRepeat() {
    _isRepeatOn = !_isRepeatOn;
    notifyListeners();
  }

  void toggleAutoplay() {
    _isAutoplayOn = !_isAutoplayOn;
    notifyListeners();
  }

  Future<void> pause() async {
    await _audioPlayer.pause();
    notifyListeners();
  }

  Future<bool> resume() async {
    if (!authManager.isLoggedIn) {
      return false; // Indicate that login is required
    }
    await _audioPlayer.resume();
    notifyListeners();
    return true; // Indicate success
  }

  Future<void> seek(Duration position) async {
    await _audioPlayer.seek(position);
  }
}
