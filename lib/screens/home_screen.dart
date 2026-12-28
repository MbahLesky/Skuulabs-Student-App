// Home: a greeting, the experiment to continue, the subjects, and what to try next.
import 'package:material_ui/material_ui.dart';

import '../data/catalog.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'experiment_screen.dart';
import 'welcome_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onSeeSubjects, required this.onSeeExperiments});
  final VoidCallback onSeeSubjects;
  final VoidCallback onSeeExperiments;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = state.profile!;
    final last = state.lastOpened == null ? null : experimentById(state.lastOpened!);
    // Something to start with when nothing has been opened yet: the first ready experiment
    final hero = last ?? experiments.firstWhere((e) => e.ready);
    final next = experiments.where((e) => e.id != hero.id && !state.tried(e.id)).toList()
      ..sort((a, b) => (b.ready ? 1 : 0) - (a.ready ? 1 : 0));

    return LabGround(
      child: SafeArea(
        child: ListView(padding: const EdgeInsets.fromLTRB(18, 18, 18, 24), children: [
          Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${p.className} · ${p.level}', style: const TextStyle(color: Lab.muted, fontSize: 13)),
                const SizedBox(height: 2),
                Text('Hi, ${p.name}', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
              ]),
            ),
            IconButton(
              key: const Key('editCard'),
              tooltip: 'Your lab card',
              iconSize: 26,
              style: IconButton.styleFrom(backgroundColor: Colors.white, minimumSize: const Size(48, 48)),
              onPressed: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const WelcomeScreen(editing: true))),
              icon: const Icon(Icons.badge_rounded, color: Lab.blue),
            ),
          ]),
          const SizedBox(height: 18),
          _HeroCard(experiment: hero, continuing: last != null),
          const SizedBox(height: 22),
          SectionTitle('Your subjects',
              trailing: TextButton(onPressed: onSeeSubjects, child: const Text('See all'))),
          SizedBox(
            height: 104,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              itemCount: subjects.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (_, i) => SizedBox(
                width: 86,
                child: LabCard(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  onTap: () => openSubject(context, subjects[i]),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    SubjectIcon(subjects[i], size: 38),
                    const SizedBox(height: 6),
                    Text(subjects[i].name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                  ]),
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          SectionTitle('Try next',
              trailing: TextButton(onPressed: onSeeExperiments, child: const Text('All experiments'))),
          RowsCard(children: [
            for (final e in next.take(3)) ExperimentRow(experiment: e, onTap: () => openExperiment(context, e)),
          ]),
        ]),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.experiment, required this.continuing});
  final Experiment experiment;
  final bool continuing;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('heroCard'),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
            begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF2563EB), Lab.blue, Color(0xFF1E3A8A)]),
        boxShadow: const [BoxShadow(color: Color(0x401D4ED8), blurRadius: 22, offset: Offset(0, 10))],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(continuing ? 'CONTINUE' : 'START HERE',
            style: const TextStyle(color: Color(0xFFBFD3FF), fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.2)),
        const SizedBox(height: 6),
        Text(experiment.title, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
        const SizedBox(height: 2),
        Text(experiment.subject.name, style: const TextStyle(color: Color(0xFFDCE6FF), fontSize: 14)),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () => continuing && experiment.ready ? openBench(context, experiment) : openExperiment(context, experiment),
          style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Lab.blue),
          icon: const Icon(Icons.play_arrow_rounded),
          label: Text(continuing ? 'Back to the bench' : 'Open the experiment'),
        ),
      ]),
    );
  }
}
