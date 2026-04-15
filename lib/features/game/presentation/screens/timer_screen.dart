import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/gradient_scaffold.dart';

enum _TimerMode { discussion, challenge }

class TimerScreen extends StatefulWidget {
  const TimerScreen({super.key});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  final _discussionController = TextEditingController();
  final _challengeController = TextEditingController();

  int? _configuredDiscussion;
  int? _configuredChallenge;
  _TimerMode? _activeMode;
  DateTime? _deadline;
  int? _remainingSeconds;
  String _validationMessage = '';
  Timer? _ticker;

  @override
  void dispose() {
    _ticker?.cancel();
    _discussionController.dispose();
    _challengeController.dispose();
    super.dispose();
  }

  int? _parseSeconds(String value) {
    if (value.trim().isEmpty) {
      return null;
    }

    final parsed = int.tryParse(value);
    if (parsed == null || parsed <= 0) {
      return null;
    }

    return parsed;
  }

  String _formatTime(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) {
      _syncRemainingTime();
    });
    _syncRemainingTime();
  }

  void _syncRemainingTime() {
    if (_deadline == null) {
      return;
    }

    final diff = _deadline!.difference(DateTime.now());
    final secondsLeft = diff.inMilliseconds <= 0 ? 0 : (diff.inMilliseconds / 1000).ceil();

    setState(() {
      _remainingSeconds = secondsLeft;
      if (secondsLeft == 0) {
        _deadline = null;
        _ticker?.cancel();
      }
    });
  }

  void _startTimer(_TimerMode mode) {
    var discussion = _configuredDiscussion;
    var challenge = _configuredChallenge;

    if (discussion == null || challenge == null) {
      final parsedDiscussion = _parseSeconds(_discussionController.text);
      final parsedChallenge = _parseSeconds(_challengeController.text);

      if (parsedDiscussion == null || parsedChallenge == null) {
        setState(() {
          _validationMessage = 'هر دو زمان را به صورت عدد صحیح و بزرگ‌تر از صفر وارد کن.';
        });
        return;
      }

      discussion = parsedDiscussion;
      challenge = parsedChallenge;

      setState(() {
        _configuredDiscussion = discussion;
        _configuredChallenge = challenge;
      });
    }

    final seconds = mode == _TimerMode.discussion ? discussion : challenge;

    setState(() {
      _activeMode = mode;
      _remainingSeconds = seconds;
      _deadline = DateTime.now().add(Duration(seconds: seconds));
      _validationMessage = '';
    });
    _startTicker();
  }

  void _restartCurrentTimer() {
    if (_activeMode == null || _configuredDiscussion == null || _configuredChallenge == null) {
      return;
    }

    final seconds = _activeMode == _TimerMode.discussion ? _configuredDiscussion : _configuredChallenge;
    if (seconds == null) {
      return;
    }

    setState(() {
      _remainingSeconds = seconds;
      _deadline = DateTime.now().add(Duration(seconds: seconds));
      _validationMessage = '';
    });
    _startTicker();
  }

  void _resetAll() {
    _ticker?.cancel();
    _discussionController.clear();
    _challengeController.clear();
    setState(() {
      _configuredDiscussion = null;
      _configuredChallenge = null;
      _activeMode = null;
      _deadline = null;
      _remainingSeconds = null;
      _validationMessage = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final parsedDiscussion = _parseSeconds(_discussionController.text);
    final parsedChallenge = _parseSeconds(_challengeController.text);
    final isConfigured = _configuredDiscussion != null && _configuredChallenge != null;
    final isRunning = _deadline != null;

    final currentModeLabel = switch (_activeMode) {
      _TimerMode.discussion => 'صحبت روز',
      _TimerMode.challenge => 'چالش',
      null => 'بدون تایمر فعال',
    };

    final displayedSeconds = _remainingSeconds ??
        (_activeMode == _TimerMode.discussion
            ? (_configuredDiscussion ?? parsedDiscussion ?? 0)
            : _activeMode == _TimerMode.challenge
                ? (_configuredChallenge ?? parsedChallenge ?? 0)
                : (parsedDiscussion ?? 0));

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: GradientScaffold(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    OutlinedButton(
                      onPressed: () => context.go('/list'),
                      child: const Text('بازگشت به لیست'),
                    ),
                    const Spacer(),
                    const Text(
                      'تایمر بازی',
                      style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'زمان صحبت روز و چالش را یک‌بار وارد کن، سپس هر کدام را خواستی اجرا یا دوباره از ابتدا شروع کن.',
                  textAlign: TextAlign.right,
                  style: TextStyle(color: Color(0xFFB8B8C5), height: 1.5),
                ),
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _NumericField(
                          label: 'زمان صحبت روزانه (ثانیه)',
                          hint: 'مثلاً 180',
                          controller: _discussionController,
                          enabled: !isConfigured,
                          onChanged: (value) {
                            final normalized = value.replaceAll(RegExp(r'\D'), '');
                            if (normalized == value) {
                              setState(() {});
                              return;
                            }
                            _discussionController
                              ..text = normalized
                              ..selection = TextSelection.collapsed(offset: normalized.length);
                            setState(() {});
                          },
                        ),
                        const SizedBox(height: 10),
                        _NumericField(
                          label: 'زمان چالش (ثانیه)',
                          hint: 'مثلاً 45',
                          controller: _challengeController,
                          enabled: !isConfigured,
                          onChanged: (value) {
                            final normalized = value.replaceAll(RegExp(r'\D'), '');
                            if (normalized == value) {
                              setState(() {});
                              return;
                            }
                            _challengeController
                              ..text = normalized
                              ..selection = TextSelection.collapsed(offset: normalized.length);
                            setState(() {});
                          },
                        ),
                        const SizedBox(height: 10),
                        Text(
                          isConfigured
                              ? 'زمان‌ها قفل شدند. برای وارد کردن زمان جدید از دکمه ریست استفاده کن.'
                              : 'تا وقتی هر دو زمان معتبر نباشند، تایمر شروع نمی‌شود.',
                          textAlign: TextAlign.right,
                          style: const TextStyle(color: Color(0xFFB8B8C5), fontSize: 12),
                        ),
                        if (_validationMessage.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            _validationMessage,
                            textAlign: TextAlign.right,
                            style: const TextStyle(color: Color(0xFFFFB4AB)),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  const Text(
                                    'حالت فعال',
                                    textAlign: TextAlign.right,
                                    style: TextStyle(color: Color(0xFFB8B8C5), fontSize: 12),
                                  ),
                                  Text(
                                    currentModeLabel,
                                    textAlign: TextAlign.right,
                                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(999),
                                color: isRunning ? const Color(0x263EBC65) : const Color(0x26A0A0B5),
                              ),
                              child: Text(
                                isRunning
                                    ? 'در حال اجرا'
                                    : (_activeMode != null && _remainingSeconds == 0 ? 'تمام شد' : 'آماده'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _formatTime(displayedSeconds),
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _MetaTile(
                                label: 'صحبت روز',
                                value: '${_configuredDiscussion ?? parsedDiscussion ?? 0} ثانیه',
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _MetaTile(
                                label: 'چالش',
                                value: '${_configuredChallenge ?? parsedChallenge ?? 0} ثانیه',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => _startTimer(_TimerMode.discussion),
                  child: const Text('شروع صحبت'),
                ),
                const SizedBox(height: 8),
                FilledButton.tonal(
                  onPressed: () => _startTimer(_TimerMode.challenge),
                  child: const Text('شروع چالش'),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: (_configuredDiscussion == null || _configuredChallenge == null || _activeMode == null)
                      ? null
                      : _restartCurrentTimer,
                  child: const Text('شروع مجدد تایمر جاری'),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _resetAll,
                  child: const Text('ریست'),
                ),
              ],
            ),
          ),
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
        Text(
          label,
          textAlign: TextAlign.right,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          enabled: enabled,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.right,
          onChanged: onChanged,
          decoration: InputDecoration(hintText: hint),
        ),
      ],
    );
  }
}

class _MetaTile extends StatelessWidget {
  const _MetaTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.white.withValues(alpha: 0.06),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(label, style: const TextStyle(color: Color(0xFFB8B8C5), fontSize: 12)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
