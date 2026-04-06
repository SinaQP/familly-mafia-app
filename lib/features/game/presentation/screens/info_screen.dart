import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/gradient_scaffold.dart';
import '../../state/providers.dart';
import '../widgets/role_flip_card.dart';

class InfoScreen extends ConsumerStatefulWidget {
  const InfoScreen({super.key});

  @override
  ConsumerState<InfoScreen> createState() => _InfoScreenState();
}

class _InfoScreenState extends ConsumerState<InfoScreen> {
  final _controller = PageController(viewportFraction: 1);

  var _index = 0;
  var _flipped = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(gameSetupNotifierProvider.notifier).initializeRoles(),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int next, int total) {
    final normalized = ((next % total) + total) % total;
    _controller.animateToPage(
      normalized,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gameSetupNotifierProvider);
    final roles = state.availableRoles;

    if (roles.isEmpty) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final theme = themeForFaction(roles[_index].faction.value);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: GradientScaffold(
          padding: const EdgeInsets.fromLTRB(12, 20, 12, 16),
          child: Column(
            children: [
              const Text(
                '????? ??????',
                style: TextStyle(color: Color(0xFFB8B8C5), fontSize: 14),
              ),
              const SizedBox(height: 4),
              const Text(
                '????????',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: roles.length,
                  onPageChanged: (value) {
                    setState(() {
                      _index = value;
                      _flipped = false;
                    });
                  },
                  itemBuilder: (context, index) {
                    final role = roles[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: RoleFlipCard(
                        role: role,
                        isFlipped: _flipped && _index == index,
                        isActive: _index == index,
                        theme: themeForFaction(role.faction.value),
                        onFlip: () {
                          if (_index != index) {
                            return;
                          }
                          setState(() => _flipped = !_flipped);
                        },
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  IconButton.filledTonal(
                    onPressed: () => _goTo(_index - 1, roles.length),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < roles.length; i++)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: i == _index ? 22 : 9,
                            height: 9,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(999),
                              color: i == _index
                                  ? theme.dot
                                  : Colors.white.withValues(alpha: 0.3),
                            ),
                          ),
                      ],
                    ),
                  ),
                  IconButton.filledTonal(
                    onPressed: () => _goTo(_index + 1, roles.length),
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

