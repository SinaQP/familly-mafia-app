import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/game_setup.dart';
import '../domain/last_move_card.dart';

const mafiaStorageKey = 'mafia:setup';
const mafiaLastMoveCardsStorageKey = 'mafia:last-move-card';

abstract class GameSetupRepository {
  Future<void> saveSetup(GameSetup setup);
  Future<GameSetup?> loadSetup();
  Future<void> clearSetup();
  Future<void> saveLastMoveCards(List<LastMoveCard> cards);
  Future<List<LastMoveCard>?> loadLastMoveCards();
  Future<void> clearLastMoveCards();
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

  @override
  Future<void> saveLastMoveCards(List<LastMoveCard> cards) async {
    final serialized = cards.map((item) => item.toJson()).toList(growable: false);
    await _sharedPreferences.setString(
      mafiaLastMoveCardsStorageKey,
      jsonEncode(serialized),
    );
  }

  @override
  Future<List<LastMoveCard>?> loadLastMoveCards() async {
    final raw = _sharedPreferences.getString(mafiaLastMoveCardsStorageKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }

    try {
      final parsed = jsonDecode(raw) as List<dynamic>;
      return parsed
          .map((item) => LastMoveCard.fromJson(item as Map<String, dynamic>))
          .toList(growable: false);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> clearLastMoveCards() async {
    await _sharedPreferences.remove(mafiaLastMoveCardsStorageKey);
  }
}
