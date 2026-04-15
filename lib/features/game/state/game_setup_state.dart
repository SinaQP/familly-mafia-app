import 'dart:math';

import '../domain/game_setup.dart';
import '../domain/last_move_card.dart';
import '../domain/role.dart';
import '../domain/role_faction.dart';
import '../domain/role_id.dart';

class GameSetupState {
  const GameSetupState({
    this.loadingRoles = false,
    this.availableRoles = const [],
    this.playerCount,
    this.cityCount,
    this.mafiaCount,
    this.includeIndependent = false,
    this.selectedRoles = const {RoleId.citizen, RoleId.mafia},
    this.persistedSetup,
    this.dealDeck = const [],
    this.playerNames = const [],
    this.dealIndex = 0,
    this.dealRevealed = false,
    this.isNightPhase = false,
    this.lastMoveCards = const [],
  });

  final bool loadingRoles;
  final List<Role> availableRoles;
  final int? playerCount;
  final int? cityCount;
  final int? mafiaCount;
  final bool includeIndependent;
  final Set<RoleId> selectedRoles;
  final GameSetup? persistedSetup;
  final List<Role> dealDeck;
  final List<String> playerNames;
  final int dealIndex;
  final bool dealRevealed;
  final bool isNightPhase;
  final List<LastMoveCard> lastMoveCards;

  int get players => playerCount ?? 0;
  int get cityCountValue => cityCount ?? 0;
  int get mafiaCountValue => mafiaCount ?? 0;

  List<Role> get independentRoles =>
      availableRoles.where((role) => role.faction == RoleFaction.independent).toList(growable: false);

  int get independentCount => includeIndependent ? independentRoles.length : 0;

  bool get isPlayerCountSet => players > 0;

  bool get isTeamCountsReady {
    if (!isPlayerCountSet || cityCount == null || mafiaCount == null) {
      return false;
    }

    if (cityCountValue < 1 || mafiaCountValue < 1) {
      return false;
    }

    return cityCountValue + mafiaCountValue + independentCount == players;
  }

  int get citySpecialLimit => max(cityCountValue - 1, 0);
  int get mafiaSpecialLimit => max(mafiaCountValue - 1, 0);

  int get selectedCitySpecialCount {
    var count = 0;
    for (final role in availableRoles) {
      if (role.faction == RoleFaction.city && role.id != RoleId.citizen && selectedRoles.contains(role.id)) {
        count++;
      }
    }
    return count;
  }

  int get selectedMafiaSpecialCount {
    var count = 0;
    for (final role in availableRoles) {
      if (role.faction == RoleFaction.mafia && role.id != RoleId.mafia && selectedRoles.contains(role.id)) {
        count++;
      }
    }
    return count;
  }

  int get canSelectTotal => citySpecialLimit + mafiaSpecialLimit;

  int get selectedSpecialTotal => selectedCitySpecialCount + selectedMafiaSpecialCount;

  int get remainingSelectable => max(canSelectTotal - selectedSpecialTotal, 0);

  bool get roleSelectionEnabled => isTeamCountsReady;

  int get dealTotal => dealDeck.length;

  Role? get currentDealRole {
    if (dealDeck.isEmpty || dealIndex < 0 || dealIndex >= dealDeck.length) {
      return null;
    }
    return dealDeck[dealIndex];
  }

  String get currentDealName {
    if (playerNames.isEmpty || dealIndex < 0 || dealIndex >= playerNames.length) {
      return '';
    }
    return playerNames[dealIndex];
  }

  bool get canProceedDeal => currentDealName.trim().isNotEmpty;

  bool get areAllLastMoveCardsRevealed =>
      lastMoveCards.isNotEmpty &&
      lastMoveCards.every((item) => item.revealed);

  GameSetupState copyWith({
    bool? loadingRoles,
    List<Role>? availableRoles,
    int? playerCount,
    bool clearPlayerCount = false,
    int? cityCount,
    bool clearCityCount = false,
    int? mafiaCount,
    bool clearMafiaCount = false,
    bool? includeIndependent,
    Set<RoleId>? selectedRoles,
    GameSetup? persistedSetup,
    bool clearPersistedSetup = false,
    List<Role>? dealDeck,
    List<String>? playerNames,
    int? dealIndex,
    bool? dealRevealed,
    bool? isNightPhase,
    List<LastMoveCard>? lastMoveCards,
  }) {
    return GameSetupState(
      loadingRoles: loadingRoles ?? this.loadingRoles,
      availableRoles: availableRoles ?? this.availableRoles,
      playerCount: clearPlayerCount ? null : (playerCount ?? this.playerCount),
      cityCount: clearCityCount ? null : (cityCount ?? this.cityCount),
      mafiaCount: clearMafiaCount ? null : (mafiaCount ?? this.mafiaCount),
      includeIndependent: includeIndependent ?? this.includeIndependent,
      selectedRoles: selectedRoles ?? this.selectedRoles,
      persistedSetup: clearPersistedSetup ? null : (persistedSetup ?? this.persistedSetup),
      dealDeck: dealDeck ?? this.dealDeck,
      playerNames: playerNames ?? this.playerNames,
      dealIndex: dealIndex ?? this.dealIndex,
      dealRevealed: dealRevealed ?? this.dealRevealed,
      isNightPhase: isNightPhase ?? this.isNightPhase,
      lastMoveCards: lastMoveCards ?? this.lastMoveCards,
    );
  }
}
