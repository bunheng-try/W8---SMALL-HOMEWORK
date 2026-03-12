import 'dart:isolate';

import 'package:flutter/material.dart';
import '../../../../data/repositories/songs/song_repository.dart';
import '../../../states/player_state.dart';
import '../../../../model/songs/song.dart';

class LibraryViewModel extends ChangeNotifier {
  final SongRepository songRepository;
  final PlayerState playerState;
  List<Song>? _songs;
  bool _isloading = true;
  String? _error;

  LibraryViewModel({required this.songRepository, required this.playerState}) {
    playerState.addListener(notifyListeners);

    // init
    _init();
  }

  List<Song>? get songs => _songs;
  bool get isloading => _isloading;
  String? get error => _error;

  @override
  void dispose() {
    playerState.removeListener(notifyListeners);
    super.dispose();
  }

  void _init() async {
    // 1 - Fetch songs
    try {
      _isloading = true;
      notifyListeners();
      _songs = await songRepository.fetchSongs();
      _error = null;
      // 2 - notify listeners
    } catch (e) {
      _error = e.toString();
      _songs = null;
    }
    _isloading = false;
    notifyListeners();
  }

  bool isSongPlaying(Song song) => playerState.currentSong == song;

  void start(Song song) => playerState.start(song);
  void stop(Song song) => playerState.stop();
}
