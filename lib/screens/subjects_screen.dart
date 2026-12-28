// Subjects: one card per subject, with how many of its experiments open in the app.
import 'package:material_ui/material_ui.dart';

import '../data/catalog.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'experiment_screen.dart';

class SubjectsScreen extends StatelessWidget {
  const SubjectsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return LabGround(
      child: SafeArea(
        child: ListView(padding: const EdgeInsets.fromLTRB(18, 18, 18, 24), children: [
          const Text('Subjects', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(state.profile?.level ?? '', style: const TextStyle(color: Lab.muted)),
          const SizedBox(height: 16),
          for (final s in subjects) ...[
            LabCard(
              onTap: () => openSubject(context, s),
              child: Row(children: [
                SubjectIcon(s, size: 52),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(s.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(_count(s), style: const TextStyle(color: Lab.muted, fontSize: 13)),
                  ]),
                ),
                const Icon(Icons.chevron_right_rounded, color: Lab.muted),
              ]),
            ),
            const SizedBox(height: 12),
          ],
        ]),
      ),
    );
  }

  static String _count(Subject s) {
    final all = experimentsIn(s.id);
    final ready = all.where((e) => e.ready).length;
    final word = all.length == 1 ? 'experiment' : 'experiments';
    return ready == 0 ? '${all.length} $word, coming soon' : '${all.length} $word · $ready ready';
  }
}
