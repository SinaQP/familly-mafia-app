import 'package:flutter/material.dart';

class GradientScaffold extends StatelessWidget {
  const GradientScaffold({
    super.key,
    required this.child,
    this.padding,
    this.dayMode = false,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final bool dayMode;

  @override
  Widget build(BuildContext context) {
    final gradients = dayMode
        ? const [
            Color(0x2E1FA2FF),
            Color(0x1AE0102F),
            Color(0x14C48CFF),
          ]
        : const [
            Color(0x33E0102F),
            Color(0x1F1FA2FF),
            Color(0x19C48CFF),
          ];

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF060607),
        gradient: RadialGradient(
          center: const Alignment(-0.7, -0.8),
          radius: 1.5,
          colors: [gradients[0], Colors.transparent],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.9, -0.6),
                  radius: 1.3,
                  colors: [gradients[1], Colors.transparent],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, 1.1),
                  radius: 1.6,
                  colors: [gradients[2], Colors.transparent],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: padding ?? const EdgeInsets.all(16),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}
