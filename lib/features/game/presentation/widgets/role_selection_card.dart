import 'package:flutter/material.dart';

import '../../domain/role.dart';
import 'faction_badge.dart';

class RoleSelectionCard extends StatelessWidget {
  const RoleSelectionCard({
    super.key,
    required this.role,
    required this.checked,
    required this.disabled,
    required this.onChanged,
  });

  final Role role;
  final bool checked;
  final bool disabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFFE0102F);

    return Opacity(
      opacity: disabled ? 0.55 : 1,
      child: InkWell(
        onTap: disabled ? null : () => onChanged(!checked),
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: checked ? accent.withValues(alpha: 0.12) : const Color(0x5514141B),
            border: Border.all(
              color: checked ? accent.withValues(alpha: 0.5) : const Color(0x33FFFFFF),
              width: 1.1,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        role.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                        textAlign: TextAlign.right,
                      ),
                    ),
                    Checkbox(
                      value: checked,
                      onChanged: disabled ? null : (_) => onChanged(!checked),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Spacer(),
                    FactionBadge(faction: role.faction, small: true),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          role.description,
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            color: Color(0xFFB8B8C5),
                            fontSize: 12,
                            height: 1.45,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset(
                          role.imageAsset,
                          width: 56,
                          height: 78,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 56,
                              height: 78,
                              color: const Color(0xFF171722),
                              alignment: Alignment.center,
                              child: const Icon(Icons.image_not_supported_outlined),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

