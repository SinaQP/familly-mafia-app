import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/gradient_scaffold.dart';
import '../../state/providers.dart';

class LastMoveCardScreen extends ConsumerStatefulWidget {
  const LastMoveCardScreen({super.key});

  @override
  ConsumerState<LastMoveCardScreen> createState() => _LastMoveCardScreenState();
}

class _LastMoveCardScreenState extends ConsumerState<LastMoveCardScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(gameSetupNotifierProvider.notifier).loadOrInitializeLastMoveCards(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gameSetupNotifierProvider);
    final notifier = ref.read(gameSetupNotifierProvider.notifier);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: GradientScaffold(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: const [
                        Text(
                          'کارت حرکت آخر',
                          textAlign: TextAlign.right,
                          style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'هر کارت در شروع مخفی است. روی هر کدام بزنی، اسم واقعی آن نمایش داده می‌شود.',
                          textAlign: TextAlign.right,
                          style: TextStyle(color: Color(0xFFB8B8C5), height: 1.5),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton(
                    onPressed: () => context.go('/list'),
                    child: const Text('بازگشت'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (state.areAllLastMoveCardsRevealed)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'همه کارت‌ها باز شدند. برای شروع دوباره، روی دکمه رفرش بزن.',
                          textAlign: TextAlign.right,
                          style: TextStyle(color: Color(0xFFB8B8C5)),
                        ),
                        const SizedBox(height: 10),
                        FilledButton(
                          onPressed: notifier.refreshLastMoveCards,
                          child: const Text('رفرش کارت‌ها'),
                        ),
                      ],
                    ),
                  ),
                ),
              if (state.lastMoveCards.isEmpty)
                const Expanded(
                  child: Center(child: CircularProgressIndicator()),
                )
              else
                Expanded(
                  child: GridView.builder(
                    itemCount: state.lastMoveCards.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 1.08,
                    ),
                    itemBuilder: (context, index) {
                      final card = state.lastMoveCards[index];
                      final revealed = card.revealed;

                      return ElevatedButton(
                        onPressed: revealed ? null : () => notifier.revealLastMoveCard(card.id),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.all(14),
                          backgroundColor: revealed ? const Color(0x1F3EBC65) : const Color(0x331F4EBF),
                          disabledBackgroundColor: const Color(0x1F3EBC65),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '#${card.id}',
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              revealed ? card.title : card.label,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              revealed ? 'کارت مشخص شد' : 'برای نمایش کارت بزن',
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 12, color: Color(0xFFB8B8C5)),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
