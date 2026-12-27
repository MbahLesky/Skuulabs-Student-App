// First open: the learner fills in a "lab card" (name, level, class, language).
// No password and no email; it is saved on this phone only and can be changed later.
import 'package:material_ui/material_ui.dart';

import '../data/catalog.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key, this.editing = false});

  /// True when opened from Home to change the card, false on first open.
  final bool editing;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _name = TextEditingController();
  String? _level;
  String? _class;
  String _lang = 'en';
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    final p = AppScope.of(context).profile;
    if (p != null) {
      _name.text = p.name;
      _level = p.level;
      _class = p.className;
      _lang = p.lang;
    }
  }

  bool get _complete => _name.text.trim().isNotEmpty && _level != null && _class != null;

  Future<void> _save() async {
    final state = AppScope.of(context);
    await state.saveProfile(Profile(name: _name.text.trim(), level: _level!, className: _class!, lang: _lang));
    if (widget.editing && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widget.editing
          ? AppBar(title: const Text('Your lab card'), backgroundColor: Lab.ground, surfaceTintColor: Colors.transparent)
          : null,
      body: LabGround(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: ListView(padding: const EdgeInsets.fromLTRB(20, 24, 20, 24), children: [
                if (!widget.editing) ...[
                  Row(children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset('assets/brand/icon.png', width: 40, height: 40),
                    ),
                    const SizedBox(width: 10),
                    const Text('skuulabs',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Lab.blue)),
                  ]),
                  const SizedBox(height: 18),
                  const Text('Get your lab card', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  const Text('Three quick details. No password, no email.',
                      style: TextStyle(fontSize: 15, color: Lab.muted)),
                  const SizedBox(height: 20),
                ],
                LabCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('LAB CARD',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.2, color: Lab.muted)),
                    const SizedBox(height: 14),
                    _label('Your name'),
                    TextField(
                      key: const Key('name'),
                      controller: _name,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(hintText: 'First name'),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 16),
                    _label('Level'),
                    _choices(levels.keys.toList(), _level, (v) {
                      setState(() {
                        if (_level != v) _class = null; // classes differ by level
                        _level = v;
                      });
                    }),
                    if (_level != null) ...[
                      const SizedBox(height: 16),
                      _label('Class'),
                      _choices(levels[_level]!, _class, (v) => setState(() => _class = v)),
                    ],
                    const SizedBox(height: 16),
                    _label('Language for the experiments'),
                    _choices(const ['English', 'Français'], _lang == 'fr' ? 'Français' : 'English',
                        (v) => setState(() => _lang = v == 'Français' ? 'fr' : 'en')),
                  ]),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  key: const Key('enter'),
                  onPressed: _complete ? _save : null,
                  child: Text(widget.editing ? 'Save' : 'Enter the lab'),
                ),
                const SizedBox(height: 10),
                Text(
                  _complete ? 'Saved on this phone only. You can change it later.' : 'Add your name, level and class to go on.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13, color: Lab.muted),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(t, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
      );

  Widget _choices(List<String> options, String? selected, ValueChanged<String> pick) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final o in options)
            ChoiceChip(
              label: Text(o),
              selected: o == selected,
              onSelected: (_) => pick(o),
              showCheckmark: false,
              labelStyle: TextStyle(
                  fontFamily: Lab.font,
                  fontWeight: FontWeight.w600,
                  color: o == selected ? Colors.white : Lab.ink),
              selectedColor: Lab.blue,
              backgroundColor: Lab.soft,
              side: BorderSide.none,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              materialTapTargetSize: MaterialTapTargetSize.padded,
            ),
        ],
      );
}
