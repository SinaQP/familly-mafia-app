import 'dart:math';

import 'package:flutter_riverpod/legacy.dart' show StateNotifier;

import '../data/game_setup_repository.dart';
import '../data/role_catalog.dart';
import '../domain/game_setup.dart';
import '../domain/last_move_card.dart';
import '../domain/role.dart';
import '../domain/role_faction.dart';
import '../domain/role_id.dart';
import 'game_setup_state.dart';

const _lastMoveCardTitles = <String>[
  'حدس نقش',
  'سرگیجه',
  'آینه',
  'مانیساف',
  'دال',
];

const _lastMoveCardLabels = <String>[
  'کارت یک',
  'کارت دو',
  'کارت سه',
  'کارت چهار',
  'کارت پنج',
];

class GameSetupNotifier extends StateNotifier<GameSetupState> {
  GameSetupNotifier({
    required GameSetupRepository repository,
    required RoleCatalog roleCatalog,
  })  : _repository = repository,
        _roleCatalog = roleCatalog,
        super(const GameSetupState());

  final GameSetupRepository _repository;
  final RoleCatalog _roleCatalog;

  final _random = Random();

  Future<void> initializeRoles() async {
    if (state.availableRoles.isNotEmpty || state.loadingRoles) {
      return;
    }

    state = state.copyWith(loadingRoles: true);

    final roles = await _roleCatalog.loadRoles();
    state = state.copyWith(loadingRoles: false, availableRoles: roles);

    _normalizeSelections();
  }

  void setPlayerCountFromInput(String value) {
    final parsed = int.tryParse(value.trim());

    if (parsed == null || parsed <= 0) {
      state = state.copyWith(
        clearPlayerCount: true,
        clearCityCount: true,
        clearMafiaCount: true,
        includeIndependent: false,
      );
      _normalizeSelections();
      return;
    }

    state = state.copyWith(playerCount: parsed);
    _normalizeSelections();
  }

  void setCityCountFromInput(String value) {
    final parsed = int.tryParse(value.trim());

    if (parsed == null) {
      state = state.copyWith(clearCityCount: true);
    } else {
      state = state.copyWith(cityCount: parsed);
    }

    _normalizeSelections();
  }

  void setMafiaCountFromInput(String value) {
    final parsed = int.tryParse(value.trim());

    if (parsed == null) {
      state = state.copyWith(clearMafiaCount: true);
    } else {
      state = state.copyWith(mafiaCount: parsed);
    }

    _normalizeSelections();
  }

  void setIncludeIndependent(bool value) {
    state = state.copyWith(includeIndependent: value);
    _normalizeSelections();
  }

  void toggleRole(RoleId roleId) {
    if (!state.roleSelectionEnabled) {
      return;
    }

    if (roleId == RoleId.citizen || roleId == RoleId.mafia) {
      return;
    }

    Role? role;
    for (final item in state.availableRoles) {
      if (item.id == roleId) {
        role = item;
        break;
      }
    }
    if (role == null) {
      return;
    }

    if (role.faction == RoleFaction.independent) {
      return;
    }

    final next = <RoleId>{...state.selectedRoles};

    if (next.contains(roleId)) {
      next.remove(roleId);
      state = state.copyWith(selectedRoles: next);
      return;
    }

    if (role.faction == RoleFaction.city && state.selectedCitySpecialCount >= state.citySpecialLimit) {
      return;
    }

    if (role.faction == RoleFaction.mafia && state.selectedMafiaSpecialCount >= state.mafiaSpecialLimit) {
      return;
    }

    next.add(roleId);
    state = state.copyWith(selectedRoles: next);
  }

  Future<bool> submitSetup() async {
    if (!state.isTeamCountsReady) {
      return false;
    }

    final citizenRole = _roleById(RoleId.citizen);
    final mafiaRole = _roleById(RoleId.mafia);

    if (citizenRole == null || mafiaRole == null) {
      return false;
    }

    final independentSelected = state.includeIndependent
        ? state.availableRoles.where((role) => role.faction == RoleFaction.independent).toList(growable: false)
        : const <Role>[];

    final citySelected = state.availableRoles
        .where((role) => role.faction == RoleFaction.city && state.selectedRoles.contains(role.id))
        .toList();

    final mafiaSelected = state.availableRoles
        .where((role) => role.faction == RoleFaction.mafia && state.selectedRoles.contains(role.id))
        .toList();

    final cityRoster = citySelected.map((role) => role.copyWith(player: '')).toList();
    while (cityRoster.length < state.cityCountValue) {
      cityRoster.add(citizenRole.copyWith(player: ''));
    }

    final mafiaRoster = mafiaSelected.map((role) => role.copyWith(player: '')).toList();
    while (mafiaRoster.length < state.mafiaCountValue) {
      mafiaRoster.add(mafiaRole.copyWith(player: ''));
    }

    final independentRoster = independentSelected.map((role) => role.copyWith(player: '')).toList(growable: false);

    final combinedRoles = <Role>[
      ...cityRoster,
      ...mafiaRoster,
      ...independentRoster,
    ];

    final payload = GameSetup(
      playerCount: state.players,
      cityCount: state.cityCountValue,
      mafiaCount: state.mafiaCountValue,
      includeIndependent: state.includeIndependent,
      independentCount: state.independentCount,
      roles: combinedRoles.take(state.players).toList(growable: false),
    );

    await _repository.saveSetup(payload);
    await _repository.clearLastMoveCards();

    state = state.copyWith(persistedSetup: payload);
    return true;
  }

  Future<void> prepareDealDeck() async {
    final setup = await _repository.loadSetup();
    if (setup == null || setup.roles.isEmpty) {
      state = state.copyWith(
        clearPersistedSetup: true,
        dealDeck: const [],
        playerNames: const [],
        dealIndex: 0,
        dealRevealed: false,
      );
      return;
    }

    final shuffled = [...setup.roles];
    for (var i = shuffled.length - 1; i > 0; i--) {
      final j = _random.nextInt(i + 1);
      final temp = shuffled[i];
      shuffled[i] = shuffled[j];
      shuffled[j] = temp;
    }

    state = state.copyWith(
      persistedSetup: setup,
      dealDeck: shuffled,
      playerNames: shuffled.map((role) => role.player ?? '').toList(growable: false),
      dealIndex: 0,
      dealRevealed: false,
    );
  }

  void revealCurrentCard() {
    state = state.copyWith(dealRevealed: true);
  }

  void updateCurrentPlayerName(String value) {
    if (state.playerNames.isEmpty || state.dealIndex >= state.playerNames.length) {
      return;
    }

    final names = [...state.playerNames];
    names[state.dealIndex] = value;
    state = state.copyWith(playerNames: names);
  }

  void nextDealCard() {
    if (!state.canProceedDeal || state.dealIndex >= state.dealDeck.length - 1) {
      return;
    }

    state = state.copyWith(dealIndex: state.dealIndex + 1, dealRevealed: false);
  }

  Future<bool> saveDealAndFinish() async {
    if (!state.canProceedDeal || state.dealDeck.isEmpty || state.persistedSetup == null) {
      return false;
    }

    final updatedRoles = <Role>[];
    for (var i = 0; i < state.dealDeck.length; i++) {
      final name = i < state.playerNames.length ? state.playerNames[i].trim() : '';
      updatedRoles.add(state.dealDeck[i].copyWith(player: name));
    }

    final updated = state.persistedSetup!.copyWith(roles: updatedRoles);
    await _repository.saveSetup(updated);

    state = state.copyWith(persistedSetup: updated);
    return true;
  }

  Future<void> refreshPersistedSetup() async {
    final setup = await _repository.loadSetup();
    state = state.copyWith(persistedSetup: setup, clearPersistedSetup: setup == null);
  }

  void setNightPhase(bool isNight) {
    state = state.copyWith(isNightPhase: isNight);
  }

  Future<void> loadOrInitializeLastMoveCards() async {
    final stored = await _repository.loadLastMoveCards();
    if (stored != null && stored.length == _lastMoveCardLabels.length) {
      state = state.copyWith(lastMoveCards: stored);
      return;
    }

    final fresh = _buildLastMoveCards();
    await _repository.saveLastMoveCards(fresh);
    state = state.copyWith(lastMoveCards: fresh);
  }

  Future<void> revealLastMoveCard(int cardId) async {
    if (state.lastMoveCards.isEmpty) {
      return;
    }

    final next = state.lastMoveCards
        .map((item) => item.id == cardId && !item.revealed ? item.copyWith(revealed: true) : item)
        .toList(growable: false);

    state = state.copyWith(lastMoveCards: next);
    await _repository.saveLastMoveCards(next);
  }

  Future<void> refreshLastMoveCards() async {
    final fresh = _buildLastMoveCards();
    state = state.copyWith(lastMoveCards: fresh);
    await _repository.saveLastMoveCards(fresh);
  }

  Role? _roleById(RoleId roleId) {
    for (final role in state.availableRoles) {
      if (role.id == roleId) {
        return role;
      }
    }
    return null;
  }

  void _normalizeSelections() {
    final next = <RoleId>{...state.selectedRoles};

    next.add(RoleId.citizen);
    next.add(RoleId.mafia);

    final independentIds = state.independentRoles.map((role) => role.id).toSet();

    if (state.includeIndependent) {
      next.addAll(independentIds);
    } else {
      next.removeAll(independentIds);
    }

    final selectedCitySpecial = state.availableRoles
        .where(
          (role) => role.faction == RoleFaction.city && role.id != RoleId.citizen && next.contains(role.id),
        )
        .map((role) => role.id)
        .toList();

    final selectedMafiaSpecial = state.availableRoles
        .where(
          (role) => role.faction == RoleFaction.mafia && role.id != RoleId.mafia && next.contains(role.id),
        )
        .map((role) => role.id)
        .toList();

    if (selectedCitySpecial.length > state.citySpecialLimit) {
      final extra = selectedCitySpecial.length - state.citySpecialLimit;
      for (final id in selectedCitySpecial.reversed.take(extra)) {
        next.remove(id);
      }
    }

    if (selectedMafiaSpecial.length > state.mafiaSpecialLimit) {
      final extra = selectedMafiaSpecial.length - state.mafiaSpecialLimit;
      for (final id in selectedMafiaSpecial.reversed.take(extra)) {
        next.remove(id);
      }
    }

    state = state.copyWith(selectedRoles: next);
  }

  List<LastMoveCard> _buildLastMoveCards() {
    final titles = [..._lastMoveCardTitles];
    for (var i = titles.length - 1; i > 0; i--) {
      final j = _random.nextInt(i + 1);
      final temp = titles[i];
      titles[i] = titles[j];
      titles[j] = temp;
    }

    return List<LastMoveCard>.generate(
      _lastMoveCardLabels.length,
      (index) => LastMoveCard(
        id: index + 1,
        label: _lastMoveCardLabels[index],
        title: titles[index],
        revealed: false,
      ),
      growable: false,
    );
  }
}
