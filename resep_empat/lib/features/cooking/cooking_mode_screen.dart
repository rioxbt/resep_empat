import 'dart:async';

import 'package:flutter/material.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/format_utils.dart';
import '../../core/utils/portion_calculator.dart';
import '../../core/widgets/dk_buttons.dart';
import '../../core/widgets/dk_dialogs.dart';
import '../../data/models/cooking_step.dart';
import '../../data/models/recipe.dart';
import '../../data/models/recipe_ingredient.dart';
import '../../data/repositories/recipe_repository.dart';

enum _StepTimerState { idle, running, paused, done }

/// Mode memasak: satu langkah per layar, timer per langkah (mulai/jeda),
/// chip bahan yang diskalakan, dan wakelock saat layar terbuka.
/// Timer memakai Stopwatch agar akurat meski UI di-refresh.
class CookingModeScreen extends StatefulWidget {
  const CookingModeScreen({
    super.key,
    required this.recipe,
    required this.servings,
  });

  final Recipe recipe;
  final int servings;

  @override
  State<CookingModeScreen> createState() => _CookingModeScreenState();
}

class _CookingModeScreenState extends State<CookingModeScreen> {
  int _stepIndex = 0;
  bool _finished = false;
  bool _confirmedDone = false;

  final Map<int, Stopwatch> _watches = {};
  final Map<int, _StepTimerState> _states = {};

  Timer? _ticker;

  bool get _anyRunning =>
      _states.values.any((s) => s == _StepTimerState.running);

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (!mounted) return;
      if (_states.values.any((s) => s == _StepTimerState.running)) {
        setState(() {});
      }
      final slivers = _watches.keys.where((k) {
        final total = _totalFor(k);
        return _states[k] == _StepTimerState.running &&
            total >= Duration(minutes: widget.recipe.steps[k].timerMinutes ?? 0);
      }).toList();
      if (slivers.isNotEmpty) {
        for (final k in slivers) {
          _watches[k]!.stop();
          _states[k] = _StepTimerState.done;
        }
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Waktu habis — cek hasilnya lalu lanjut.')),
        );
      }
    });
    _enableWakelock();
  }

  Duration _totalFor(int step) {
    final watch = _watches[step];
    return watch == null ? Duration.zero : watch.elapsed;
  }

  Future<void> _enableWakelock() async {
    try {
      await WakelockPlus.enable();
    } catch (_) {
      // Wakelock tidak tersedia di beberapa platform — bukan masalah fatal.
    }
  }

  Future<void> _disableWakelock() async {
    try {
      await WakelockPlus.disable();
    } catch (_) {}
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _disableWakelock();
    super.dispose();
  }
// __COOKING_PART2__

  // ---------- Aksi timer ----------

  void _startTimer(int step) {
    final state = _states[step] ?? _StepTimerState.idle;
    if (state == _StepTimerState.running || state == _StepTimerState.done) {
      return;
    }
    final watch = _watches[step] ??= Stopwatch();
    watch.start();
    setState(() => _states[step] = _StepTimerState.running);
  }

  void _pauseTimer(int step) {
    final state = _states[step] ?? _StepTimerState.idle;
    if (state != _StepTimerState.running) return;
    _watches[step]!.stop();
    setState(() => _states[step] = _StepTimerState.paused);
  }

  void _resetTimer(int step) {
    _watches[step]?..stop()..reset();
    setState(() => _states[step] = _StepTimerState.idle);
  }

  // ---------- Navigasi langkah ----------

  void _goToStep(int index) {
    final total = widget.recipe.steps.length;
    if (index < 0 || index >= total) {
      if (index >= total) _showFinish();
      return;
    }
    setState(() {
      _stepIndex = index;
      _confirmedDone = false;
    });
  }

  Future<void> _showFinish() async {
    setState(() {
      _finished = true;
      _confirmedDone = false;
    });
  }

  void _markConfirmed() {
    setState(() => _confirmedDone = true);
  }

  /// Keluar dengan konfirmasi bila timer sedang berjalan atau di tengah
  /// memasak (belum menyentuh tombol "Selesai Memasak").
  Future<void> _exit() async {
    final inMiddle = !_finished &&
        (_stepIndex > 0 || _anyRunning || _states.isNotEmpty);
    if (inMiddle) {
      final ok = await showDkConfirmDialog(
        context,
        title: 'Keluar dari mode memasak?',
        message: 'Timer yang sedang berjalan akan berhenti saat kamu '
            'keluar. Lanjutkan keluar?',
        confirmLabel: 'Ya, keluar',
        cancelLabel: 'Lanjut memasak',
        destructive: true,
      );
      if (!ok || !mounted) return;
    }
    await _disableWakelock();
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final recipe = widget.recipe;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mode Memasak'),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            onPressed: _exit,
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
      body: _finished ? _buildFinished(recipe) : _buildStep(recipe),
    );
  }
  // ---------- UI: langkah aktif ----------

  Widget _buildStep(Recipe recipe) {
    final total = recipe.steps.length;
    final step = recipe.steps[_stepIndex];
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: (_stepIndex + 1) / total,
                      minHeight: 8,
                      backgroundColor: AppColors.surfacePressed,
                      valueColor: const AlwaysStoppedAnimation(AppColors.amber),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Langkah ${_stepIndex + 1} dari $total',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: Text(
                      step.instruction,
                      key: ValueKey<int>(_stepIndex),
                      style: const TextStyle(
                        fontSize: 25,
                        height: 1.35,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _StepIngredients(step: step, recipe: recipe),
                  if (step.hasTimer) ...[
                    const SizedBox(height: 22),
                    _TimerCard(
                      minutes: step.timerMinutes!,
                      label: step.timerLabel,
                      state: _states[_stepIndex] ?? _StepTimerState.idle,
                      elapsed: _totalFor(_stepIndex),
                      onStart: () => _startTimer(_stepIndex),
                      onPause: () => _pauseTimer(_stepIndex),
                      onReset: () => _resetTimer(_stepIndex),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
            child: Row(
              children: [
                Expanded(
                  child: DkOutlineButton(
                    label: 'Sebelumnya',
                    onPressed: _stepIndex == 0
                        ? null
                        : () => _goToStep(_stepIndex - 1),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: DkPrimaryButton(
                    label: _stepIndex == total - 1
                        ? 'Selesai Memasak'
                        : 'Langkah berikutnya',
                    onPressed: () => _goToStep(_stepIndex + 1),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  // ---------- UI: layar selesai ----------

  Widget _buildFinished(Recipe recipe) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                color: AppColors.successSoft,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.success, width: 1.6),
              ),
              child: const Icon(
                Icons.restaurant_rounded,
                size: 54,
                color: AppColors.success,
              ),
            ),
            const SizedBox(height: 22),
            Text(
              _confirmedDone
                  ? 'Selamat! ${recipe.title} siap disajikan.'
                  : 'Semua langkah sudah dilewati.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            Text(
              _confirmedDone
                  ? 'Makan dengan selera, dan catat masukanmu untuk '
                      'eksperimen masak berikutnya.'
                  : 'Sudah selesai memasak? Tandai di bawah lalu kembali.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                height: 1.5,
                color: AppColors.inkSoft,
              ),
            ),
            const SizedBox(height: 26),
            if (!_confirmedDone)
              DkPrimaryButton(
                label: 'Ya, sudah selesai',
                onPressed: _markConfirmed,
              )
            else
              DkPrimaryButton(
                label: 'Kembali ke resep',
                onPressed: () async {
                  await _disableWakelock();
                  if (!mounted) return;
                  Navigator.of(context).pop();
                },
              ),
            const SizedBox(height: 10),
            DkPillButton(
              label: 'Lihat langkah lagi',
              onTap: () => setState(() {
                _finished = false;
                _confirmedDone = false;
              }),
            ),
          ],
        ),
      ),
    );
  }
}
/// Chip bahan langkah ini, diskalakan mengikuti porsi target.
class _StepIngredients extends StatelessWidget {
  const _StepIngredients({required this.step, required this.recipe});

  final CookingStep step;
  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final ingredients = RecipeRepository.ingredientsForStep(
      recipe,
      step,
      targetServings: recipe.baseServings,
    );
    if (ingredients.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final ing in ingredients)
          Chip(
            label: Text(_ingredientLabel(ing)),
            labelStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
            backgroundColor: AppColors.surface,
            side: const BorderSide(color: AppColors.amber, width: 1.3),
            visualDensity: VisualDensity.compact,
          ),
      ],
    );
  }

  String _ingredientLabel(RecipeIngredient ing) {
    if (!ing.scalable || ing.qty <= 0) return ing.name;
    final qty = PortionCalculator.quantityText(ing.qty);
    final unit = ing.unit.isEmpty ? '' : ' ${ing.unit}'.trim();
    return '$qty$unit · ${ing.name}';
  }
}

/// Kartu timer sesuai desain: label, waktu besar berjalan, tombol
/// Mulai/Jeda, dan status "Waktu habis" berwarna hijau.
class _TimerCard extends StatelessWidget {
  const _TimerCard({
    required this.minutes,
    required this.state,
    required this.elapsed,
    required this.onStart,
    required this.onPause,
    required this.onReset,
    this.label,
  });

  final int minutes;
  final String? label;
  final _StepTimerState state;
  final Duration elapsed;
  final VoidCallback onStart;
  final VoidCallback onPause;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final total = Duration(minutes: minutes);
    final done = state == _StepTimerState.done;
    final remaining = total - elapsed;
    final running = state == _StepTimerState.running;
    final dark = done || running;
    final fg = dark ? Colors.white : AppColors.ink;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: done
            ? AppColors.successSoft
            : dark
                ? AppColors.ink
                : AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: done ? AppColors.success : AppColors.line,
          width: 1.3,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                done
                    ? Icons.check_circle_rounded
                    : running
                        ? Icons.timer_rounded
                        : Icons.timer_outlined,
                size: 22,
                color: done ? AppColors.success : fg,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  done
                      ? 'Waktu habis — cek, lalu lanjut langkah berikutnya'
                      : (label == null || label!.isEmpty)
                          ? 'Timer $minutes menit'
                          : 'Timer $minutes menit — $label',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: done ? AppColors.ink : fg,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            FormatUtils.clock(done ? total : remaining),
            style: TextStyle(
              fontSize: 44,
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
              color: done ? AppColors.ink : fg,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: done
                    ? const SizedBox.shrink()
                    : DkPrimaryButton(
                        label: running ? 'Jeda' : 'Mulai',
                        onPressed: running ? onPause : onStart,
                      ),
              ),
              if (state == _StepTimerState.paused ||
                  state == _StepTimerState.done) ...[
                if (!done) const SizedBox(width: 12),
                Expanded(
                  child: DkOutlineButton(
                    label: 'Reset',
                    onPressed: onReset,
                    expanded: true,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

