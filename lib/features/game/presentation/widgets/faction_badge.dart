import 'package:flutter/material.dart';

import '../../domain/role_faction.dart';

class FactionBadge extends StatelessWidget {
  const FactionBadge({
    super.key,
    required this.faction,
    this.small = false,
  });

  final RoleFaction faction;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final color = switch (faction) {
      RoleFaction.city => const Color(0xFF1FA2FF),
      RoleFaction.mafia => const Color(0xFFF44336),
      RoleFaction.independent => const Color(0xFFC48CFF),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 10 : 12,
        vertical: small ? 4 : 6,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: color.withValues(alpha: 0.14),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        faction.labelFa,
        style: TextStyle(
          color: color,
          fontSize: small ? 11 : 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

