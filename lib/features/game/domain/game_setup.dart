import 'role.dart';

class GameSetup {
  const GameSetup({
    required this.playerCount,
    required this.cityCount,
    required this.mafiaCount,
    required this.includeIndependent,
    required this.independentCount,
    required this.roles,
  });

  final int playerCount;
  final int cityCount;
  final int mafiaCount;
  final bool includeIndependent;
  final int independentCount;
  final List<Role> roles;

  GameSetup copyWith({
    int? playerCount,
    int? cityCount,
    int? mafiaCount,
    bool? includeIndependent,
    int? independentCount,
    List<Role>? roles,
  }) {
    return GameSetup(
      playerCount: playerCount ?? this.playerCount,
      cityCount: cityCount ?? this.cityCount,
      mafiaCount: mafiaCount ?? this.mafiaCount,
      includeIndependent: includeIndependent ?? this.includeIndependent,
      independentCount: independentCount ?? this.independentCount,
      roles: roles ?? this.roles,
    );
  }

  factory GameSetup.fromJson(Map<String, dynamic> json) {
    return GameSetup(
      playerCount: json['playerCount'] as int? ?? 0,
      cityCount: json['cityCount'] as int? ?? 0,
      mafiaCount: json['mafiaCount'] as int? ?? 0,
      includeIndependent: json['includeIndependent'] as bool? ?? false,
      independentCount: json['independentCount'] as int? ?? 0,
      roles: ((json['roles'] as List?) ?? const [])
          .map((item) => Role.fromJson(item as Map<String, dynamic>))
          .toList(growable: false),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'playerCount': playerCount,
      'cityCount': cityCount,
      'mafiaCount': mafiaCount,
      'includeIndependent': includeIndependent,
      'independentCount': independentCount,
      'roles': roles.map((item) => item.toJson()).toList(growable: false),
    };
  }
}
