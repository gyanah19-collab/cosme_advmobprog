import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../data/movie_data.dart';
import '../data/movie_storage.dart';
import '../models/movie.dart';

class MovieProvider extends ChangeNotifier {
  MovieProvider({MovieStorage? storage}) : _storage = storage ?? MovieStorage();

  final MovieStorage _storage;

  final List<Movie> _allMovies = List.unmodifiable(MovieData.movies);
  Set<String> _favoriteIds = <String>{};
  List<String?> _topFourIds =
      List<String?>.filled(AppConstants.topFourLimit, null);

  bool _isLoading = true;
  bool _isInitialized = false;

  UnmodifiableListView<Movie> get allMovies => UnmodifiableListView(_allMovies);

  List<Movie> get favoriteMovies => _allMovies
      .where((movie) => _favoriteIds.contains(movie.id))
      .toList(growable: false);

  List<Movie?> get topFourMovies => _topFourIds
      .map((id) => id == null ? null : movieById(id))
      .toList(growable: false);

  int get favoriteCount => _favoriteIds.length;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  bool get hasFavorites => _favoriteIds.isNotEmpty;

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      final loadedFavorites = await _storage.loadFavoriteIds();
      final loadedTopFour = await _storage.loadTopFourIds();
      final validMovieIds = _allMovies.map((movie) => movie.id).toSet();

      _favoriteIds = loadedFavorites.intersection(validMovieIds);

      final seenTopFourIds = <String>{};
      _topFourIds = loadedTopFour.map((id) {
        if (id == null ||
            !_favoriteIds.contains(id) ||
            !validMovieIds.contains(id) ||
            seenTopFourIds.contains(id)) {
          return null;
        }

        seenTopFourIds.add(id);
        return id;
      }).toList(growable: false);

      while (_topFourIds.length < AppConstants.topFourLimit) {
        _topFourIds.add(null);
      }

      if (_topFourIds.length > AppConstants.topFourLimit) {
        _topFourIds = _topFourIds.take(AppConstants.topFourLimit).toList();
      }

      await _saveState();
    } catch (error, stackTrace) {
      debugPrint('Failed to load movie data: $error');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      _isLoading = false;
      _isInitialized = true;
      notifyListeners();
    }
  }

  Movie? movieById(String id) {
    for (final movie in _allMovies) {
      if (movie.id == id) return movie;
    }
    return null;
  }

  bool isFavorite(String movieId) => _favoriteIds.contains(movieId);

  bool isInTopFour(String movieId) => _topFourIds.contains(movieId);

  Future<void> toggleFavorite(Movie movie) async {
    if (isFavorite(movie.id)) {
      await removeFromFavorites(movie);
    } else {
      await addToFavorites(movie);
    }
  }

  Future<void> addToFavorites(Movie movie) async {
    if (_favoriteIds.add(movie.id)) {
      notifyListeners();
      await _storage.saveFavoriteIds(_favoriteIds);
    }
  }

  Future<void> removeFromFavorites(Movie movie) async {
    if (!_favoriteIds.remove(movie.id)) return;

    for (var index = 0; index < _topFourIds.length; index++) {
      if (_topFourIds[index] == movie.id) {
        _topFourIds[index] = null;
      }
    }

    notifyListeners();
    await _saveState();
  }

  Future<void> setTopFourMovie(int slotIndex, Movie movie) async {
    if (!_isValidSlot(slotIndex) || !isFavorite(movie.id)) return;

    for (var index = 0; index < _topFourIds.length; index++) {
      if (_topFourIds[index] == movie.id) {
        _topFourIds[index] = null;
      }
    }

    _topFourIds[slotIndex] = movie.id;
    notifyListeners();
    await _storage.saveTopFourIds(_topFourIds);
  }

  Future<void> removeFromTopFour(int slotIndex) async {
    if (!_isValidSlot(slotIndex) || _topFourIds[slotIndex] == null) return;

    _topFourIds[slotIndex] = null;
    notifyListeners();
    await _storage.saveTopFourIds(_topFourIds);
  }

  Future<void> swapTopFour(int sourceIndex, int targetIndex) async {
    if (!_isValidSlot(sourceIndex) ||
        !_isValidSlot(targetIndex) ||
        sourceIndex == targetIndex) {
      return;
    }

    final sourceMovie = _topFourIds[sourceIndex];
    _topFourIds[sourceIndex] = _topFourIds[targetIndex];
    _topFourIds[targetIndex] = sourceMovie;

    notifyListeners();
    await _storage.saveTopFourIds(_topFourIds);
  }

  Future<void> clearFavorites() async {
    _favoriteIds.clear();
    _topFourIds = List<String?>.filled(AppConstants.topFourLimit, null);
    notifyListeners();
    await _storage.clearAll();
  }

  bool _isValidSlot(int index) =>
      index >= 0 && index < AppConstants.topFourLimit;

  Future<void> _saveState() async {
    await _storage.saveFavoriteIds(_favoriteIds);
    await _storage.saveTopFourIds(_topFourIds);
  }
}
