import 'package:shared_preferences/shared_preferences.dart';

class FavoritesService {
  FavoritesService(this._preferences);

  final SharedPreferences _preferences;

  List<String> getIds(String username) =>
      _preferences.getStringList(_key(username)) ?? <String>[];

  bool contains(String username, String animeId) =>
      getIds(username).contains(animeId);

  Future<void> add(String username, String animeId) async {
    final ids = getIds(username);
    if (ids.contains(animeId)) return;
    ids.add(animeId);
    await _preferences.setStringList(_key(username), ids);
  }

  Future<void> remove(String username, String animeId) async {
    final ids = getIds(username)..remove(animeId);
    await _preferences.setStringList(_key(username), ids);
  }

  String _key(String username) => 'favorites:$username';
}
