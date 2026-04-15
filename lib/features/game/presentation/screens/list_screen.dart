import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/gradient_scaffold.dart';
import '../../domain/role_faction.dart';
import '../../state/providers.dart';

class ListScreen extends ConsumerStatefulWidget {
  const ListScreen({super.key});

  @override
  ConsumerState<ListScreen> createState() => _ListScreenState();
}

class _ListScreenState extends ConsumerState<ListScreen> {
  final _player = AudioPlayer();

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final notifier = ref.read(gameSetupNotifierProvider.notifier);
      await notifier.refreshPersistedSetup();
      await _syncAudio(ref.read(gameSetupNotifierProvider).isNightPhase);
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _syncAudio(bool night) async {
    if (night) {
      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.play(AssetSource('audio/Night.mp3'));
    } else {
      await _player.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<bool>(
      gameSetupNotifierProvider.select((value) => value.isNightPhase),
      (previous, next) {
        if (previous == next) {
          return;
        }
        _syncAudio(next);
      },
    );

    final state = ref.watch(gameSetupNotifierProvider);
    final notifier = ref.read(gameSetupNotifierProvider.notifier);
    final setup = state.persistedSetup;
    final roles = setup?.roles ?? const [];

    var cityCount = 0;
    var mafiaCount = 0;
    var independentCount = 0;

    for (final role in roles) {
      switch (role.faction) {
        case RoleFaction.city:
          cityCount++;
        case RoleFaction.mafia:
          mafiaCount++;
        case RoleFaction.independent:
          independentCount++;
      }
    }

    if (roles.isEmpty) {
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
                        const Text(
                          'اطلاعات بازی آماده نیست',
                          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'هنوز اطلاعاتی ذخیره نشده. اول کارت‌ها را پخش کن.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Color(0xFFB8B8C5)),
                        ),
                        const SizedBox(height: 18),
                        FilledButton(
                          onPressed: () => context.go('/'),
                          child: const Text('برگشت به تنظیمات'),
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

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: GradientScaffold(
          dayMode: !state.isNightPhase,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'مدیریت بازی',
                      textAlign: TextAlign.right,
                      style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      color: Colors.white.withValues(alpha: 0.06),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                    ),
                    child: Text('کل ${roles.length}'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('حالت بازی', style: TextStyle(color: Color(0xFFB8B8C5))),
                  const Spacer(),
                  SegmentedButton<bool>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment<bool>(value: false, label: Text('روز')),
                      ButtonSegment<bool>(value: true, label: Text('شب')),
                    ],
                    selected: {state.isNightPhase},
                    onSelectionChanged: (selection) {
                      notifier.setNightPhase(selection.first);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _CountChip(label: 'شهر', count: cityCount, color: const Color(0xFF1FA2FF)),
                  _CountChip(label: 'مافیا', count: mafiaCount, color: const Color(0xFFF44336)),
                  if (setup?.includeIndependent ?? false)
                    _CountChip(label: 'مستقل', count: independentCount, color: const Color(0xFFC48CFF)),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'نقش‌ها از این صفحه منتقل شدند. برای دیدن جزئیات هر بازیکن روی دکمه مشاهده نقش‌ها بزن.',
                textAlign: TextAlign.right,
                style: TextStyle(color: Color(0xFFB8B8C5), fontSize: 12),
              ),
              const Spacer(),
              FilledButton(
                onPressed: () => context.go('/player-info'),
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
                child: const Text('مشاهده نقش‌ها'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => context.go('/last-move-card'),
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(54)),
                child: const Text('کارت حرکت آخر'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => context.go('/timer'),
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(54)),
                child: const Text('تایمر بازی'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CountChip extends StatelessWidget {
  const _CountChip({required this.label, required this.count, required this.color});

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w700)),
          const SizedBox(width: 8),
          Text('$count', style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
