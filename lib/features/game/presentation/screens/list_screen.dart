import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/gradient_scaffold.dart';
import '../../domain/role_faction.dart';
import '../../state/providers.dart';
import '../widgets/faction_badge.dart';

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
    Future.microtask(
      () => ref.read(gameSetupNotifierProvider.notifier).refreshPersistedSetup(),
    );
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
    ref.listen<bool>(gameSetupNotifierProvider.select((value) => value.isNightPhase), (previous, next) {
      if (previous == next) {
        return;
      }
      _syncAudio(next);
    });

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
                        const Text('لیست آماده نیست', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 10),
                        const Text(
                          'هنوز اطلاعاتی ذخیره نشده. اول کارت‌ها رو پخش کن.',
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
                      'لیست بازیکن‌ها',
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
              const SizedBox(height: 10),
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
                      final isNight = selection.first;
                      notifier.setNightPhase(isNight);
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
                'نکته: این لیست فقط برای راوی/ادمین نمایش داده می‌شود.',
                textAlign: TextAlign.right,
                style: TextStyle(color: Color(0xFFB8B8C5), fontSize: 12),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: ListView.separated(
                  itemCount: roles.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final role = roles[index];
                    final playerName = (role.player ?? '').trim().isEmpty ? 'بازیکن ${index + 1}' : role.player!.trim();

                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Text('#${index + 1}', style: const TextStyle(color: Color(0xFFB8B8C5))),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    playerName,
                                    textAlign: TextAlign.right,
                                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                                  ),
                                ),
                                FactionBadge(faction: role.faction),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    width: 72,
                                    height: 92,
                                    color: const Color(0xFF161620),
                                    alignment: Alignment.center,
                                    child: Image.asset(
                                      role.imageAsset,
                                      width: 72,
                                      height: 92,
                                      fit: BoxFit.contain,
                                      errorBuilder: (context, error, stackTrace) => const Icon(
                                        Icons.image_not_supported_outlined,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        role.name,
                                        textAlign: TextAlign.right,
                                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        role.description,
                                        textAlign: TextAlign.right,
                                        style: const TextStyle(
                                          color: Color(0xFFB8B8C5),
                                          height: 1.6,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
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
