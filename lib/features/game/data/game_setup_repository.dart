import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/game_setup.dart';

const mafiaStorageKey = 'mafia:setup';

abstract class GameSetupRepository {
  Future<void> saveSetup(GameSetup setup);
  Future<GameSetup?> loadSetup();
  Future<void> clearSetup();
}

class SharedPreferencesGameSetupRepository implements GameSetupRepository {
  const SharedPreferencesGameSetupRepository(this._sharedPreferences);

  final SharedPreferences _sharedPreferences;

  @override
  Future<void> saveSetup(GameSetup setup) async {
    await _sharedPreferences.setString(mafiaStorageKey, jsonEncode(setup.toJson()));
  }

  @override
  Future<GameSetup?> loadSetup() async {
    final raw = _sharedPreferences.getString(mafiaStorageKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }

    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return GameSetup.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> clearSetup() async {
    await _sharedPreferences.remove(mafiaStorageKey);
  }
}
