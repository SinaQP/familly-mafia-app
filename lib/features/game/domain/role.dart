import 'action_type.dart';
import 'role_faction.dart';
import 'role_id.dart';

class Role {
  const Role({
    required this.id,
    required this.name,
    required this.description,
    required this.imageAsset,
    required this.faction,
    required this.actions,
    this.player,
  });

  final RoleId id;
  final String name;
  final String description;
  final String imageAsset;
  final RoleFaction faction;
  final List<ActionType> actions;
  final String? player;

  Role copyWith({
    RoleId? id,
    String? name,
    String? description,
    String? imageAsset,
    RoleFaction? faction,
    List<ActionType>? actions,
    String? player,
  }) {
    return Role(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      imageAsset: imageAsset ?? this.imageAsset,
      faction: faction ?? this.faction,
      actions: actions ?? this.actions,
      player: player ?? this.player,
    );
  }

  factory Role.fromJson(Map<String, dynamic> json) {
    final imageValue = (json['image'] as String? ?? '').trim();
    final imageAsset = imageValue.startsWith('assets/')
        ? imageValue
        : 'assets/images/roles/$imageValue';

    return Role(
      id: RoleId.fromValue(json['id'] as String? ?? ''),
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      imageAsset: imageAsset,
      faction: RoleFaction.fromValue(json['faction'] as String? ?? ''),
      actions: ((json['actions'] as List?) ?? const [])
          .map((item) => ActionType.fromValue(item.toString()))
          .toList(growable: false),
      player: json['player'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id.value,
      'name': name,
      'description': description,
      'image': imageAsset,
      'faction': faction.value,
      'actions': actions.map((item) => item.value).toList(growable: false),
      'player': player,
    };
  }
}
