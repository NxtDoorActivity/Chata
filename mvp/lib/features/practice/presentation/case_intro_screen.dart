import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/labels.dart';
import '../../../app/router.dart';
import '../../../core/theme/mvp_tokens.dart';
import '../../../core/widgets/section.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../learn/application/learn_providers.dart';
import '../../simulator/application/simulator_providers.dart';
import '../../simulator/domain/clinical_case.dart';
import '../../simulator/presentation/finding_labels.dart';

/// Patient introduction (spec §18.2). Shows presenting information only;
/// the diagnosis and examination findings are never part of this view.
class CaseIntroScreen extends ConsumerWidget {
  const CaseIntroScreen({super.key, required this.caseId});

  final String caseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final intro = ref.watch(clinicalCaseIntroProvider(caseId));

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: l.commonClose,
          icon: const Icon(Icons.close),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go(Routes.practice),
        ),
      ),
      body: intro.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(l.errorGeneric)),
        data: (c) => c == null
            ? Center(child: Text(l.lessonNotFound))
            : ContentWidth(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                  children: [
                    Text(c.topic, style: TextStyle(color: t.textSecondary)),
                    const SizedBox(height: 8),
                    Text(
                      c.title,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    if (c.isDemo) ...[
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: StatusPill(l.demoContentLabel),
                      ),
                    ],
                    const SizedBox(height: 20),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.person_outline, color: t.selection),
                                const SizedBox(width: 8),
                                Text(
                                  l.caseFictionalPatient,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            _Row(l.caseAge(c.ageYears), c.activity),
                            _Row(l.caseChiefComplaint, c.chiefComplaint),
                            _Row(l.caseDifficulty, l.difficulty(c.difficulty)),
                            _Row(
                              l.caseDuration,
                              l.minutesShort(c.estimatedMinutes),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      c.introduction,
                      style: const TextStyle(fontSize: 16, height: 1.5),
                    ),
                    const SizedBox(height: 24),
                    _Start(caseId: caseId),
                  ],
                ),
              ),
      ),
    );
  }
}

/// Begin or resume the encounter, if the case's findings are installed.
class _Start extends ConsumerWidget {
  const _Start({required this.caseId});

  final String caseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final facts = ref.watch(clinicalCaseProvider(caseId)).value;
    final active = ref.watch(activeCaseSessionProvider(caseId)).value;
    final last = ref.watch(caseHistoryProvider(caseId)).value?.firstOrNull;
    final intro = ref.watch(clinicalCaseIntroProvider(caseId)).value;
    if (facts == null) {
      return StatusPill(l.caseSimulatorPending, icon: Icons.construction);
    }
    final resuming = active != null && active.caseVersion == facts.version;
    final chosen =
        ref.watch(chosenDifficultyProvider(caseId)) ??
        CaseDifficulty.parse(intro?.difficulty);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.caseLevel, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        if (resuming)
          Text(l.difficulty(active.difficulty.name))
        else ...[
          SegmentedButton<CaseDifficulty>(
            segments: [
              for (final d in CaseDifficulty.values)
                ButtonSegment(value: d, label: Text(l.difficulty(d.name))),
            ],
            selected: {chosen},
            onSelectionChanged: (s) => ref
                .read(chosenDifficultyProvider(caseId).notifier)
                .choose(s.single),
          ),
          const SizedBox(height: 8),
          Text(
            difficultyHelp(l, chosen),
            style: TextStyle(color: context.tokens.textSecondary),
          ),
        ],
        const SizedBox(height: 16),
        if (last?.score case final score?) ...[
          Text(
            l.caseLastResult(l.percent((score * 100).round())),
            style: TextStyle(color: context.tokens.textSecondary),
          ),
          const SizedBox(height: 12),
        ],
        FilledButton(
          onPressed: () => context.push(Routes.encounter(caseId)),
          child: Text(resuming ? l.caseResume : l.caseBegin),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: TextStyle(color: context.tokens.textSecondary),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
