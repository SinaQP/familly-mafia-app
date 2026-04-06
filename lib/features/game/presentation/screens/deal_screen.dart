import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/gradient_scaffold.dart';
import '../../state/providers.dart';
import '../widgets/faction_badge.dart';

class DealScreen extends ConsumerStatefulWidget {
  const DealScreen({super.key});

  @override
  ConsumerState<DealScreen> createState() => _DealScreenState();
}

class _DealScreenState extends ConsumerState<DealScreen> {
  final _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(gameSetupNotifierProvider.notifier).prepareDealDeck(),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _syncName(String value) {
    if (_nameController.text == value) {
      return;
    }

    _nameController.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gameSetupNotifierProvider);
    final notifier = ref.read(gameSetupNotifierProvider.notifier);

    final role = state.currentDealRole;
    if (role != null) {
      _syncName(state.currentDealName);
    }

    if (role == null) {
      return Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          body: GradientScaffold(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('???????? ???? ???', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 10),
                        const Text(
                          '??? ?? ???? ??? ??????? ???? ?? ????? ??? ? ????? ??.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Color(0xFFB8B8C5)),
                        ),
                        const SizedBox(height: 18),
                        FilledButton(
                          onPressed: () => context.go('/'),
                          child: const Text('?????'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    final progressValue = ((state.dealIndex + 1) / state.dealTotal * 100).round();
    final remaining = (state.dealTotal - (state.dealIndex + 1)).clamp(0, 9999);
    final isLast = state.dealIndex == state.dealTotal - 1;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: GradientScaffold(
          child: Column(
            children: [
              Row(
                children: [
                  Text('?????? ????? ${state.dealIndex + 1}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  const Spacer(),
                  Text('??????????: $remaining', style: const TextStyle(color: Color(0xFFB8B8C5))),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  minHeight: 8,
                  value: state.dealTotal == 0 ? 0 : (state.dealIndex + 1) / state.dealTotal,
                  backgroundColor: Colors.white.withValues(alpha: 0.1),
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Text('$progressValue%', style: const TextStyle(color: Color(0xFFB8B8C5))),
                  const Spacer(),
                  Text('${state.dealIndex + 1}/${state.dealTotal}', style: const TextStyle(color: Color(0xFFB8B8C5))),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Stack(
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                FactionBadge(faction: role.faction),
                                const Spacer(),
                                const Text('???? ??? ???? ?????? ???? ?? ????? ??', style: TextStyle(color: Color(0xFFB8B8C5))),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Expanded(
                              child: Image.asset(
                                role.imageAsset,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) => const Icon(Icons.image_not_supported_outlined),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              role.name,
                              textAlign: TextAlign.right,
                              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 8),
                            Expanded(
                              child: SingleChildScrollView(
                                child: Text(
                                  role.description,
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(color: Color(0xFFB8B8C5), height: 1.7),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _nameController,
                              enabled: state.dealRevealed,
                              textAlign: TextAlign.right,
                              onChanged: notifier.updateCurrentPlayerName,
                              decoration: const InputDecoration(
                                labelText: '??? ??????',
                                hintText: '????: ???',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (!state.dealRevealed)
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.78),
                            borderRadius: BorderRadius.circular(22),
                          ),
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('???? ???????? ??', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                              const SizedBox(height: 10),
                              const Text(
                                '???? ????? ??? ??? ???? ???? ???? ??????? ???? ?? ???.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Color(0xFFB8B8C5), height: 1.6),
                              ),
                              const SizedBox(height: 16),
                              FilledButton(
                                onPressed: notifier.revealCurrentCard,
                                style: FilledButton.styleFrom(backgroundColor: const Color(0xFFE0102F)),
                                child: const Text('?????? ???'),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: !state.dealRevealed || !state.canProceedDeal
                    ? null
                    : () async {
                        if (!isLast) {
                          notifier.nextDealCard();
                          return;
                        }

                        final ok = await notifier.saveDealAndFinish();
                        if (ok && context.mounted) {
                          context.go('/list');
                        }
                      },
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(54),
                  backgroundColor: const Color(0xFFE0102F),
                ),
                child: Text(isLast ? '?????' : '????', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(height: 6),
              Text(
                !state.dealRevealed
                    ? '??? ??? ?? ???? ??'
                    : (!state.canProceedDeal
                        ? '??? ?? ???? ?? ??'
                        : (isLast ? '??? ?? ????????? ????? ?? ?' : '???????? ??? ???? ?')),
                style: const TextStyle(color: Color(0xFFB8B8C5)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
