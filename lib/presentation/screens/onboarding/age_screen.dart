import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/services/age_gate.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../providers/age_provider.dart';

/// Neutral age screen, shown before the home screen is used: once per
/// install on Android, once per device elsewhere (see ageAnswerStoresProvider).
///
/// Neutral in the FTC sense: it asks for the birth year without hinting at
/// which years unlock what, preselects neither a decade nor a year, and
/// cannot be skipped or answered again. Players under 13 get the game
/// without accounts or online features.
///
/// The year is picked in two taps, decade first: the wheel it replaces
/// started at the current year, so an adult had to spin through some 35
/// rows to reach their year.
class AgeScreen extends ConsumerStatefulWidget {
  const AgeScreen({super.key, this.now});

  /// Fixed date for tests; the real clock otherwise.
  final DateTime? now;

  @override
  ConsumerState<AgeScreen> createState() => _AgeScreenState();
}

class _AgeScreenState extends ConsumerState<AgeScreen> {
  /// Height of a decade or year button; HIG asks for at least 44 pt.
  static const double _buttonHeight = 48;

  int? _decade;
  int? _selected;
  bool _saving = false;

  DateTime get _now => widget.now ?? DateTime.now();

  late final List<int> _years = [
    for (var y = _now.year; y >= AgeGate.firstYear(_now); y--) y,
  ];

  /// Decades that hold at least one allowed year, newest first.
  late final List<int> _decades = {for (final y in _years) y - y % 10}.toList();

  Future<void> _continue() async {
    final selected = _selected;
    if (selected == null) return;
    setState(() => _saving = true);

    final group = AgeGate.groupFor(birthYear: selected, now: _now);
    await ref.read(ageGroupProvider.notifier).answer(group);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;

    return PopScope(
      canPop: false,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          body: Container(
            decoration: const BoxDecoration(
              // Same gradient as the home screen, so the first screen
              // already looks like Memoko.
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.primary, AppColors.primaryDark],
              ),
            ),
            child: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight - 40),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          children: [
                            ExcludeSemantics(
                              child: Image.asset(
                                'assets/images/memo_mascot.png',
                                height: 150,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Semantics(
                              header: true,
                              child: Text(
                                l10n.ageScreenTitle,
                                textAlign: TextAlign.center,
                                style: textTheme.headlineMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n.ageScreenBody,
                              textAlign: TextAlign.center,
                              style: textTheme.bodyLarge?.copyWith(
                                color: AppColors.textLightSecondary,
                              ),
                            ),
                            const SizedBox(height: 24),
                            _yearPicker(l10n),
                          ],
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _selected == null || _saving ? null : _continue,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: AppColors.primary,
                              disabledBackgroundColor: Colors.white.withValues(alpha: 0.35),
                              disabledForegroundColor: Colors.white.withValues(alpha: 0.8),
                              minimumSize: const Size.fromHeight(54),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: Text(
                              l10n.ageScreenContinue,
                              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Decade first, then the year inside it. Nothing is chosen until the
  /// player taps a year; "Change" goes back to the decades.
  Widget _yearPicker(AppLocalizations l10n) {
    // Buttons have a fixed height; very large text is capped so it fits.
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.4);
    final decade = _decade;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: scaler),
        child: AnimatedSize(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.topCenter,
          child: decade == null ? _decadeStep(l10n) : _yearStep(l10n, decade),
        ),
      ),
    );
  }

  Widget _decadeStep(AppLocalizations l10n) {
    return Column(
      key: const ValueKey('decades'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _prompt(l10n.ageScreenPickDecade),
        const SizedBox(height: 8),
        _buttonGrid(columns: 3, [
          for (final d in _decades)
            _Choice(
              label: _decadeLabel(d),
              selected: false,
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() {
                  _decade = d;
                  _selected = null;
                });
              },
            ),
        ]),
      ],
    );
  }

  Widget _yearStep(AppLocalizations l10n, int decade) {
    // Oldest first inside a decade reads like a calendar.
    final years = _years.where((y) => y - y % 10 == decade).toList().reversed;
    return Column(
      key: ValueKey('years$decade'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                _decadeLabel(decade),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimaryLight,
                ),
              ),
            ),
            TextButton(
              onPressed: () => setState(() {
                _decade = null;
                _selected = null;
              }),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                minimumSize: const Size(44, 44),
              ),
              child: Text(l10n.ageScreenChangeDecade),
            ),
          ],
        ),
        _prompt(l10n.ageScreenPickYear),
        const SizedBox(height: 8),
        // Four a row keeps the ten years to three rows, so "Continue" stays
        // on screen on a 768 pt tall phone.
        _buttonGrid(columns: 4, [
          for (final y in years)
            _Choice(
              label: '$y',
              selected: _selected == y,
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _selected = y);
              },
            ),
        ]),
      ],
    );
  }

  /// "1990 – 1999": digits read the same in every language.
  String _decadeLabel(int decade) => '$decade – ${decade + 9}';

  Widget _prompt(String text) => Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: AppColors.textSecondaryLight,
        ),
      );

  /// [columns] buttons a row.
  Widget _buttonGrid(List<_Choice> choices, {required int columns}) {
    const spacing = 8.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - (columns - 1) * spacing) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final c in choices)
              SizedBox(
                width: width,
                height: _buttonHeight,
                child: Semantics(
                  button: true,
                  selected: c.selected,
                  child: Material(
                    color: c.selected ? AppColors.primary : AppColors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: c.onTap,
                      // "2020 – 2029" is wider than a third of a small
                      // phone: shrink the label rather than cut it.
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              c.label,
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: c.selected ? Colors.white : AppColors.textPrimaryLight,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Choice {
  const _Choice({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;
}
