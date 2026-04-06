import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:shared_preferences/shared_preferences.dart';

import '../data/game_setup_repository.dart';
import '../data/role_catalog.dart';
import 'game_setup_notifier.dart';
import 'game_setup_state.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden in main()');
});

final gameSetupRepositoryProvider = Provider<GameSetupRepository>((ref) {
  return SharedPreferencesGameSetupRepository(ref.watch(sharedPreferencesProvider));
});

final roleCatalogProvider = Provider<RoleCatalog>((ref) {
  return const AssetRoleCatalog();
});

final gameSetupNotifierProvider = StateNotifierProvider<GameSetupNotifier, GameSetupState>((ref) {
  return GameSetupNotifier(
    repository: ref.watch(gameSetupRepositoryProvider),
    roleCatalog: ref.watch(roleCatalogProvider),
  );
});
