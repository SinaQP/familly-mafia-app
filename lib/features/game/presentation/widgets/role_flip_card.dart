import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../domain/role.dart';

class RoleFlipCard extends StatelessWidget {
  const RoleFlipCard({
    super.key,
    required this.role,
    required this.isFlipped,
    required this.isActive,
    required this.theme,
    required this.onFlip,
  });

  final Role role;
  final bool isFlipped;
  final bool isActive;
  final RoleCardTheme theme;
  final VoidCallback onFlip;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isActive ? onFlip : null,
      child: TweenAnimationBuilder<double>(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
        tween: Tween<double>(begin: 0, end: isFlipped ? 1 : 0),
        builder: (context, value, child) {
          final angle = value * math.pi;
          final showFront = value < 0.5;

          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0014)
              ..rotateY(angle),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.45),
                    blurRadius: 30,
                    offset: const Offset(0, 16),
                  ),
                ],
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: showFront
                      ? [const Color(0xFF171720), theme.deep]
                      : [theme.deep, const Color(0xFF0A0A11)],
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: const Alignment(0, -0.8),
                          radius: 1.2,
                          colors: [Colors.white.withValues(alpha: 0.06), Colors.transparent],
                        ),
                      ),
                    ),
                    if (showFront)
                      _FrontFace(role: role, onFlip: onFlip)
                    else
                      Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()..rotateY(math.pi),
                        child: _BackFace(role: role, theme: theme, onFlip: onFlip),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FrontFace extends StatelessWidget {
  const _FrontFace({required this.role, required this.onFlip});

  final Role role;
  final VoidCallback onFlip;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
      child: Column(
        children: [
          Text(
            role.name,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Image.asset(
              role.imageAsset,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => const Center(
                child: Icon(Icons.image_not_supported_outlined, size: 40),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomLeft,
            child: _RotateButton(onPressed: onFlip),
          ),
        ],
      ),
    );
  }
}

class _BackFace extends StatelessWidget {
  const _BackFace({required this.role, required this.theme, required this.onFlip});

  final Role role;
  final RoleCardTheme theme;
  final VoidCallback onFlip;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              color: Colors.white.withValues(alpha: 0.1),
              border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
            ),
            child: const Text('???????', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
          const SizedBox(height: 10),
          Text(
            role.name,
            style: TextStyle(
              color: theme.accent,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
            textAlign: TextAlign.right,
          ),
          const SizedBox(height: 10),
          Expanded(
            child: SingleChildScrollView(
              child: Text(
                role.description,
                textAlign: TextAlign.right,
                style: const TextStyle(
                  color: Color(0xFFE6E6EA),
                  height: 1.75,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomLeft,
            child: _RotateButton(onPressed: onFlip),
          ),
        ],
      ),
    );
  }
}

class _RotateButton extends StatelessWidget {
  const _RotateButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: Colors.white.withValues(alpha: 0.12),
        foregroundColor: Colors.white,
      ),
      icon: SvgPicture.asset(
        'assets/icons/rotate_icon.svg',
        width: 22,
        height: 22,
      ),
    );
  }
}

class RoleCardTheme {
  const RoleCardTheme({
    required this.accent,
    required this.deep,
    required this.dot,
  });

  final Color accent;
  final Color deep;
  final Color dot;
}

RoleCardTheme themeForFaction(String factionValue) {
  switch (factionValue) {
    case 'mafia':
      return const RoleCardTheme(
        accent: Color(0xFFE02633),
        deep: Color(0xFF120609),
        dot: Color(0xFFFF2B40),
      );
    case 'independent':
      return const RoleCardTheme(
        accent: Color(0xFF9B5CFF),
        deep: Color(0xFF130A20),
        dot: Color(0xFFC4B1FF),
      );
    default:
      return const RoleCardTheme(
        accent: Color(0xFF1F4EBF),
        deep: Color(0xFF050915),
        dot: Color(0xFF3F6BFF),
      );
  }
}

