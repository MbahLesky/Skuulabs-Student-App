// The four tabs: Home, Subjects, Experiments, Progress.
import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'experiments_screen.dart';
import 'home_screen.dart';
import 'progress_screen.dart';
import 'subjects_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => HomeShellState();
}

class HomeShellState extends State<HomeShell> {
  int tab = 0;
  void goTo(int i) => setState(() => tab = i);

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(onSeeSubjects: () => goTo(1), onSeeExperiments: () => goTo(2)),
      const SubjectsScreen(),
      const ExperimentsScreen(),
      const ProgressScreen(),
    ];
    return Scaffold(
      body: IndexedStack(index: tab, children: pages),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          backgroundColor: Colors.white,
          indicatorColor: Lab.tabOn,
          labelTextStyle: WidgetStateProperty.resolveWith((s) => TextStyle(
              fontFamily: Lab.font,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: s.contains(WidgetState.selected) ? Lab.blue : Lab.muted)),
          iconTheme: WidgetStateProperty.resolveWith(
              (s) => IconThemeData(color: s.contains(WidgetState.selected) ? Lab.blue : Lab.muted)),
        ),
        child: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: goTo,
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'Subjects'),
            NavigationDestination(icon: Icon(Icons.science_rounded), label: 'Experiments'),
            NavigationDestination(icon: Icon(Icons.insights_rounded), label: 'Progress'),
          ],
        ),
      ),
    );
  }
}
