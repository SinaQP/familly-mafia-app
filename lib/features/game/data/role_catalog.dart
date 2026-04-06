import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/role.dart';

abstract class RoleCatalog {
  Future<List<Role>> loadRoles();
}

class AssetRoleCatalog implements RoleCatalog {
  const AssetRoleCatalog();

  static List<Role>? _cache;

  @override
  Future<List<Role>> loadRoles() async {
    if (_cache != null) {
      return _cache!;
    }

    final raw = await rootBundle.loadString('assets/data/roles.json');
    final decoded = jsonDecode(raw) as List<dynamic>;

    final roles = decoded
        .map((item) => Role.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);

    _cache = roles;
    return roles;
  }
}
