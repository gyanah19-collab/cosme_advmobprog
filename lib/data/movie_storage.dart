import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';
import '../core/constants/storage_keys.dart';

class MovieStorage {
  Future<Set<String>> loadFavoriteIds() async {
    final preferences = await SharedPreferences.getInstance();
    final savedIds = preferences.getStringList(StorageKeys.favoriteMovieIds);
    return (savedIds ?? <String>[]).toSet();
  }

  Future<List<String?>> loadTopFourIds() async {
    final preferences = await SharedPreferences.getInstance();
    final savedIds = preferences.getStringList(StorageKeys.topFourMovieIds) ?? [];

    final result = List<String?>.filled(AppConstants.topFourLimit, null);

    for (var index = 0;
        index < savedIds.length && index < AppConstants.topFourLimit;
        index++) {
      final id = savedIds[index].trim();
      result[index] = id.isEmpty ? null : id;
    }

    return result;
  }

  Future<void> saveFavoriteIds(Set<String> ids) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList(
      StorageKeys.favoriteMovieIds,
      ids.toList(),
    );
  }

  Future<void> saveTopFourIds(List<String?> ids) async {
    final preferences = await SharedPreferences.getInstance();
    final values = ids.map((id) => id ?? '').toList();
    await preferences.setStringList(StorageKeys.topFourMovieIds, values);
  }

  Future<void> clearAll() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(StorageKeys.favoriteMovieIds);
    await preferences.remove(StorageKeys.topFourMovieIds);
  }
}
