// Experiments: every experiment, with a subject filter. Also the list for one subject.
import 'package:material_ui/material_ui.dart';

import '../data/catalog.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'experiment_screen.dart';

class ExperimentsScreen extends StatefulWidget {
  const ExperimentsScreen({super.key});
  @override
  State<ExperimentsScreen> createState() => _ExperimentsScreenState();
}

class _ExperimentsScreenState extends State<ExperimentsScreen> {
  String? _subject; // null = all

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final list = _subject == null ? experiments : experimentsIn(_subject!);
    return LabGround(
      child: SafeArea(
        child: ListView(padding: const EdgeInsets.fromLTRB(18, 18, 18, 24), children: [
          const Text('Experiments', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            child: Row(children: [
              _chip('All', null),
              for (final s in subjects) _chip(s.name, s.id),
            ]),
          ),
          const SizedBox(height: 14),
          RowsCard(children: [
            for (final e in list)
              ExperimentRow(experiment: e, tried: state.tried(e.id), onTap: () => openExperiment(context, e)),
          ]),
        ]),
      ),
    );
  }

  Widget _chip(String label, String? id) {
    final on = _subject == id;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: on,
        onSelected: (_) => setState(() => _subject = id),
        showCheckmark: false,
        labelStyle: TextStyle(fontFamily: Lab.font, fontWeight: FontWeight.w600, color: on ? Colors.white : Lab.ink),
        selectedColor: Lab.blue,
        backgroundColor: Colors.white,
        side: BorderSide.none,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        materialTapTargetSize: MaterialTapTargetSize.padded,
      ),
    );
  }
}

class SubjectExperimentsScreen extends StatelessWidget {
  const SubjectExperimentsScreen({super.key, required this.subject});
  final Subject subject;
  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(subject.name), backgroundColor: Lab.ground, surfaceTintColor: Colors.transparent),
      body: LabGround(
        child: ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 24), children: [
          RowsCard(children: [
            for (final e in experimentsIn(subject.id))
              ExperimentRow(experiment: e, tried: state.tried(e.id), onTap: () => openExperiment(context, e)),
          ]),
        ]),
      ),
    );
  }
}
