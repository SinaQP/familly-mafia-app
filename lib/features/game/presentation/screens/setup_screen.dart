import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/gradient_scaffold.dart';
import '../../domain/role.dart';
import '../../domain/role_faction.dart';
import '../../domain/role_id.dart';
import '../../state/game_setup_state.dart';
import '../../state/providers.dart';
import '../widgets/role_selection_card.dart';

class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({super.key});

  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  final _playerController = TextEditingController();
  final _cityController = TextEditingController();
  final _mafiaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(gameSetupNotifierProvider.notifier).initializeRoles(),
    );
  }

  @override
  void dispose() {
    _playerController.dispose();
    _cityController.dispose();
    _mafiaController.dispose();
    super.dispose();
  }

  void _syncController(TextEditingController controller, int? value) {
    final text = value?.toString() ?? '';
    if (controller.text == text) {
      return;
    }
    controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gameSetupNotifierProvider);
    final notifier = ref.read(gameSetupNotifierProvider.notifier);

    _syncController(_playerController, state.playerCount);
    _syncController(_cityController, state.cityCount);
    _syncController(_mafiaController, state.mafiaCount);

    final width = MediaQuery.sizeOf(context).width;
    final crossAxisCount = width > 1200
        ? 4
        : width > 900
            ? 3
            : 2;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: GradientScaffold(
          child: state.availableRoles.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'تنظیمات بازی',
                        textAlign: TextAlign.right,
                        style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 16),
                      _InputSection(
                        playerController: _playerController,
                        cityController: _cityController,
                        mafiaController: _mafiaController,
                        state: state,
                        onPlayerChanged: notifier.setPlayerCountFromInput,
                        onCityChanged: notifier.setCityCountFromInput,
                        onMafiaChanged: notifier.setMafiaCountFromInput,
                        onIndependentChanged: notifier.setIncludeIndependent,
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                const Text(
                                  'کدوم کاراکترها توی بازی باشن؟',
                                  textAlign: TextAlign.right,
                                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'شهروند ساده و مافیای ساده همیشه فعال هستند.',
                                  textAlign: TextAlign.right,
                                  style: TextStyle(color: Color(0xFFB7B7C4), fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0x221FA2FF),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: const Color(0x4429AAFF)),
                            ),
                            child: Column(
                              children: [
                                const Text('قابل انتخاب', style: TextStyle(fontSize: 11, color: Color(0xFFB8B8C5))),
                                Text(
                                  state.roleSelectionEnabled ? '${state.remainingSelectable}' : '0',
                                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      GridView.builder(
                        itemCount: state.availableRoles.length,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          childAspectRatio: 1.22,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                        itemBuilder: (context, index) {
                          final role = state.availableRoles[index];
                          final checked = _isChecked(state, role);
                          final disabled = _isDisabled(state, role);

                          return RoleSelectionCard(
                            role: role,
                            checked: checked,
                            disabled: disabled,
                            onChanged: (_) => notifier.toggleRole(role.id),
                          );
                        },
                      ),
                      const SizedBox(height: 18),
                      FilledButton(
                        onPressed: state.isTeamCountsReady
                            ? () async {
                                final ok = await notifier.submitSetup();
                                if (ok && context.mounted) {
                                  context.go('/deal');
                                }
                              }
                            : null,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(54),
                          backgroundColor: const Color(0xFFE0102F),
                        ),
                        child: const Text(
                          'تایید و پخش کارت‌ها',
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  bool _isChecked(GameSetupState state, Role role) {
    if (role.faction == RoleFaction.independent) {
      return state.includeIndependent;
    }
    return state.selectedRoles.contains(role.id);
  }

  bool _isDisabled(GameSetupState state, Role role) {
    final isMandatory = role.id == RoleId.citizen || role.id == RoleId.mafia;
    final isIndependent = role.faction == RoleFaction.independent;
    final isCitySpecial = role.faction == RoleFaction.city && role.id != RoleId.citizen;
    final isMafiaSpecial = role.faction == RoleFaction.mafia && role.id != RoleId.mafia;
    final active = state.selectedRoles.contains(role.id);

    final disabledBecauseFull = !active && ((isCitySpecial && state.selectedCitySpecialCount >= state.citySpecialLimit) ||
        (isMafiaSpecial && state.selectedMafiaSpecialCount >= state.mafiaSpecialLimit));

    return !state.roleSelectionEnabled || isMandatory || isIndependent || disabledBecauseFull;
  }
}

class _InputSection extends StatelessWidget {
  const _InputSection({
    required this.playerController,
    required this.cityController,
    required this.mafiaController,
    required this.state,
    required this.onPlayerChanged,
    required this.onCityChanged,
    required this.onMafiaChanged,
    required this.onIndependentChanged,
  });

  final TextEditingController playerController;
  final TextEditingController cityController;
  final TextEditingController mafiaController;
  final GameSetupState state;
  final ValueChanged<String> onPlayerChanged;
  final ValueChanged<String> onCityChanged;
  final ValueChanged<String> onMafiaChanged;
  final ValueChanged<bool> onIndependentChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _NumericField(
                    label: 'تعداد بازیکن',
                    hint: '3 تا 30',
                    controller: playerController,
                    enabled: true,
                    onChanged: onPlayerChanged,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _NumericField(
                    label: 'شهروند',
                    hint: 'حداقل 1',
                    controller: cityController,
                    enabled: state.isPlayerCountSet,
                    onChanged: onCityChanged,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _NumericField(
                    label: 'مافیا',
                    hint: 'حداقل 1',
                    controller: mafiaController,
                    enabled: state.isPlayerCountSet,
                    onChanged: onMafiaChanged,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SwitchListTile.adaptive(
              title: const Text('نقش مستقل'),
              subtitle: const Text('اگر نمی‌خوای مستقل‌ها باشند خاموش کن', style: TextStyle(fontSize: 12)),
              value: state.includeIndependent,
              onChanged: state.isPlayerCountSet ? onIndependentChanged : null,
              contentPadding: EdgeInsets.zero,
            ),
            if (!state.isTeamCountsReady)
              const Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'جمع شهر + مافیا + مستقل باید برابر تعداد بازیکن باشد.',
                  textAlign: TextAlign.right,
                  style: TextStyle(color: Color(0xFFFFB4AB), fontSize: 12),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NumericField extends StatelessWidget {
  const _NumericField({
    required this.label,
    required this.hint,
    required this.controller,
    required this.enabled,
    required this.onChanged,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final bool enabled;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          enabled: enabled,
          onChanged: onChanged,
          textAlign: TextAlign.right,
          decoration: InputDecoration(hintText: hint),
        ),
      ],
    );
  }
}
