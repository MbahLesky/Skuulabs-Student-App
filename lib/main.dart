// Skuulabs student app: virtual science labs for GCE learners, offline on the phone.
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/home_shell.dart';
import 'screens/welcome_screen.dart';
import 'state/app_state.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(SkuulabsApp(state: AppState(prefs)));
}

class SkuulabsApp extends StatelessWidget {
  const SkuulabsApp({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: MaterialApp(
        title: 'Skuulabs',
        debugShowCheckedModeBanner: false,
        theme: Lab.theme(),
        // First open shows the lab card; once it is filled in, the tabs.
        home: Builder(builder: (context) {
          return AppScope.of(context).profile == null ? const WelcomeScreen() : const HomeShell();
        }),
      ),
    );
  }
}
