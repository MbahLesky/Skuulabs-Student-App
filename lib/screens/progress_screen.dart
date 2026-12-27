// Progress: what the learner has done, by subject, and their recent runs.
import 'package:material_ui/material_ui.dart';

import '../data/catalog.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'experiment_screen.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final done = experiments.where((e) => state.tried(e.id)).length;
    final recent = <(Experiment, Run)>[
      for (final e in experiments)
        for (final r in state.runs[e.id] ?? const <Run>[]) (e, r),
    ]..sort((a, b) => b.$2.at.compareTo(a.$2.at));

    return LabGround(
      child: SafeArea(
        child: ListView(padding: const EdgeInsets.fromLTRB(18, 18, 18, 24), children: [
          const Text('Progress', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          LabCard(
            child: Row(children: [
              Text('$done', style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w700, color: Lab.blue)),
              const SizedBox(width: 14),
              Expanded(
                child: Text('of ${experiments.length} experiments done',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ),
            ]),
          ),
          const SizedBox(height: 18),
          const SectionTitle('By subject'),
          LabCard(
            child: Column(children: [
              for (final s in subjects) _subjectBar(s, state),
            ]),
          ),
          const SizedBox(height: 18),
          const SectionTitle('Recent runs'),
          if (recent.isEmpty)
            const LabCard(
              child: Text('Nothing yet. Open a bench and record a reading: it shows up here.',
                  textAlign: TextAlign.center, style: TextStyle(color: Lab.muted, height: 1.4)),
            )
          else
            RowsCard(children: [
              for (final (e, r) in recent.take(5))
                ListTile(
                  minTileHeight: 64,
                  leading: SubjectIcon(e.subject, size: 40),
                  title: Text(e.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    '${r.readings.length} ${r.readings.length == 1 ? 'reading' : 'readings'}'
                    '${r.g != null ? ' · g = ${r.g!.toStringAsFixed(2)} m/s²' : ''}',
                    style: const TextStyle(color: Lab.muted),
                  ),
                  onTap: () => openExperiment(context, e),
                ),
            ]),
        ]),
      ),
    );
  }

  Widget _subjectBar(Subject s, AppState state) {
    final all = experimentsIn(s.id);
    final done = all.where((e) => state.tried(e.id)).length;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(children: [
        SizedBox(width: 92, child: Text(s.name, style: const TextStyle(fontWeight: FontWeight.w600))),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: all.isEmpty ? 0 : done / all.length,
              minHeight: 10,
              backgroundColor: Lab.soft,
              color: s.tintInk,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text('$done/${all.length}', style: const TextStyle(color: Lab.muted, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}
