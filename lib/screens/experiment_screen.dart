// One experiment: open the bench, and read the aim, steps, recorded values and tutorial.
import 'package:material_ui/material_ui.dart';

import '../data/catalog.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'experiments_screen.dart';

void openExperiment(BuildContext context, Experiment e) {
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => ExperimentScreen(experiment: e)));
}

void openSubject(BuildContext context, Subject s) {
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => SubjectExperimentsScreen(subject: s)));
}

/// Opens the bench, then keeps whatever readings came back.
Future<void> openBench(BuildContext context, Experiment e) async {
  final state = AppScope.of(context);
  await state.markOpened(e.id);
  if (!context.mounted) return;
  final run = await state.openBench(context, e, state.profile?.lang ?? 'en');
  if (run != null) await state.addRun(e.id, run);
}

class ExperimentScreen extends StatefulWidget {
  const ExperimentScreen({super.key, required this.experiment});
  final Experiment experiment;
  @override
  State<ExperimentScreen> createState() => _ExperimentScreenState();
}

class _ExperimentScreenState extends State<ExperimentScreen> {
  static const _tabs = ['About', 'Steps', 'Values', 'Tutorial'];
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final e = widget.experiment;
    final state = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(backgroundColor: Lab.ground, surfaceTintColor: Colors.transparent),
      body: LabGround(
        child: ListView(padding: const EdgeInsets.fromLTRB(18, 0, 18, 28), children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Pill(e.subject.name.toUpperCase(), bg: e.subject.tint, fg: e.subject.tintInk),
          ),
          const SizedBox(height: 8),
          Text(e.title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          if (e.ready) ...[
            FilledButton.icon(
              key: const Key('openBench'),
              onPressed: () => openBench(context, e),
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Open the bench'),
            ),
            const SizedBox(height: 8),
            Text('Full screen · works offline · ${e.steps.length} steps',
                textAlign: TextAlign.center, style: const TextStyle(color: Lab.muted, fontSize: 13)),
          ] else ...[
            const FilledButton(onPressed: null, child: Text('Coming to the app soon')),
            const SizedBox(height: 8),
            const Text('This bench is on its way to the app.',
                textAlign: TextAlign.center, style: TextStyle(color: Lab.muted, fontSize: 13)),
          ],
          const SizedBox(height: 18),
          _tabBar(),
          const SizedBox(height: 14),
          switch (_tab) {
            0 => _about(e),
            1 => _steps(e),
            2 => _values(e, state.latestRun(e.id)),
            _ => _tutorial(),
          },
        ]),
      ),
    );
  }

  Widget _tabBar() => Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: Lab.shadow),
        child: Row(children: [
          for (var i = 0; i < _tabs.length; i++)
            Expanded(
              child: Semantics(
                selected: i == _tab,
                button: true,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => setState(() => _tab = i),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 44),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                        color: i == _tab ? Lab.blue : Colors.transparent, borderRadius: BorderRadius.circular(12)),
                    child: Text(_tabs[i],
                        style: TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600, color: i == _tab ? Colors.white : Lab.muted)),
                  ),
                ),
              ),
            ),
        ]),
      );

  Widget _heading(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(t, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.1, color: Lab.muted)),
      );

  Widget _about(Experiment e) => LabCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _heading('AIM'),
          Text(e.aim, style: const TextStyle(fontSize: 15, height: 1.45)),
          if (e.equipment.isNotEmpty) ...[
            const SizedBox(height: 16),
            _heading('YOU WILL USE'),
            Wrap(spacing: 8, runSpacing: 8, children: [for (final x in e.equipment) Pill(x)]),
          ],
          if (e.outcome != null) ...[
            const SizedBox(height: 16),
            _heading('OUTCOME'),
            Text(e.outcome!, style: const TextStyle(fontSize: 15, height: 1.45)),
          ],
        ]),
      );

  Widget _steps(Experiment e) {
    if (e.steps.isEmpty) return const _Empty('The steps come with the bench.');
    return LabCard(
      child: Column(children: [
        for (var i = 0; i < e.steps.length; i++)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(border: i == 0 ? null : const Border(top: BorderSide(color: Lab.line))),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: const BoxDecoration(color: Lab.tabOn, shape: BoxShape.circle),
                child: Text('${i + 1}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Lab.blue)),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(e.steps[i], style: const TextStyle(fontSize: 15, height: 1.4))),
            ]),
          ),
      ]),
    );
  }

  Widget _values(Experiment e, Run? run) {
    if (run == null) {
      return _Empty(e.ready
          ? 'No values yet. Open the bench and record a reading: your table comes back here when you leave.'
          : 'Values will show here once this bench is in the app.');
    }
    const head = TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Lab.muted);
    const cell = TextStyle(fontSize: 15, fontFeatures: [FontFeature.tabularFigures()]);
    return LabCard(
      key: const Key('valuesCard'),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Your recorded values', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        Table(
          columnWidths: const {0: FlexColumnWidth(), 1: FlexColumnWidth(), 2: FlexColumnWidth(), 3: FlexColumnWidth()},
          children: [
            const TableRow(children: [
              Text('l (cm)', style: head),
              Text('n', style: head),
              Text('T (s)', style: head),
              Text('T² (s²)', style: head),
            ]),
            for (final r in run.readings)
              TableRow(children: [
                Padding(padding: const EdgeInsets.only(top: 8), child: Text(_fmt(r.l, 1), style: cell)),
                Padding(padding: const EdgeInsets.only(top: 8), child: Text('${r.n}', style: cell)),
                Padding(padding: const EdgeInsets.only(top: 8), child: Text(_fmt(r.period, 2), style: cell)),
                Padding(padding: const EdgeInsets.only(top: 8), child: Text(_fmt(r.period2, 2), style: cell)),
              ]),
          ],
        ),
        if (run.readings.isEmpty)
          const Padding(padding: EdgeInsets.only(top: 8), child: Text('No complete readings in this run.')),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: run.g != null ? Lab.greenTint : Lab.soft, borderRadius: BorderRadius.circular(14)),
          child: Row(children: [
            const Text('Your g', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(run.g != null ? '${_fmt(run.g!, 2)} m/s²' : 'Draw the line on the bench to find it',
                  textAlign: TextAlign.end,
                  style: TextStyle(fontWeight: FontWeight.w700, color: run.g != null ? Lab.green : Lab.muted)),
            ),
          ]),
        ),
        const SizedBox(height: 10),
        Text('Last run: ${_when(run.at)}', style: const TextStyle(color: Lab.muted, fontSize: 13)),
      ]),
    );
  }

  Widget _tutorial() => const LabCard(
        child: Column(children: [
          Icon(Icons.ondemand_video_rounded, size: 40, color: Lab.blue),
          SizedBox(height: 8),
          Text('Video tutorial coming soon', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          SizedBox(height: 4),
          Text('A teacher will walk you through this experiment.',
              textAlign: TextAlign.center, style: TextStyle(color: Lab.muted)),
          SizedBox(height: 10),
          Pill('COMING SOON', bg: Color(0xFFFEF3C7), fg: Color(0xFF92400E)),
        ]),
      );

  static String _fmt(double v, int d) => v.toStringAsFixed(d);
  static String _when(DateTime t) {
    final now = DateTime.now();
    final hm = '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    if (t.year == now.year && t.month == now.month && t.day == now.day) return 'today, $hm';
    return '${t.day}/${t.month}/${t.year}, $hm';
  }
}

class _Empty extends StatelessWidget {
  const _Empty(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => LabCard(
        child: Text(text, textAlign: TextAlign.center, style: const TextStyle(color: Lab.muted, fontSize: 15, height: 1.4)),
      );
}
