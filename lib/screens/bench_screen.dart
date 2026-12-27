// The bench: the existing sim, built as one offline HTML file in the sims repo, opened
// full screen in a web view. Nothing is rebuilt in the app. When the learner leaves, the app
// reads the readings from the sim so the experiment page can show them.
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../data/catalog.dart';
import '../state/app_state.dart';
import '../theme.dart';

/// Opens the bench and returns what the learner recorded (or null).
/// Tests replace this so they can run without a real web view.
typedef BenchOpener = Future<Run?> Function(BuildContext context, Experiment e, String lang);

Future<Run?> openRealBench(BuildContext context, Experiment e, String lang) {
  return Navigator.of(context).push<Run>(
    MaterialPageRoute(fullscreenDialog: true, builder: (_) => BenchScreen(experiment: e, lang: lang)),
  );
}

/// Puts the app's parameters into the page before the sim starts (the shell reads
/// window.SKUU_PARAMS first, see packages/shell/shell.js in the sims repo).
String withParams(String html, Map<String, Object> params) {
  final tag = '<script>window.SKUU_PARAMS=${jsonEncode(params)};</script>';
  final i = html.indexOf('<head>');
  if (i < 0) return tag + html;
  return html.replaceRange(i + 6, i + 6, tag);
}

/// Reads the pendulum's table. It uses the sim's read-only test helper (_debug.getState)
/// and its model, so the sims repo did not need to change for this first version.
const readResultsJs = '''
(function(){try{
var S=window.SKUU_SIM, M=window.SKUU_MODEL;
if(!S||!S._debug||!M) return 'null';
var s=S._debug.getState();
var rows=s.rows.filter(M.rowComplete).map(function(r){return {l:r.l,n:r.n,t:M.meanTime(r)};});
return JSON.stringify({readings:rows,g:s.result?s.result.g:null});
}catch(e){return 'null';}})()
''';

/// Turns what the page sent back into a run. Android returns the string JSON-encoded a
/// second time, so this decodes until it reaches the object.
Run? parseResults(Object? raw, DateTime at) {
  Object? v = raw;
  for (var i = 0; i < 3 && v is String; i++) {
    try {
      v = jsonDecode(v);
    } catch (_) {
      return null;
    }
  }
  if (v is! Map) return null;
  final readings = <Reading>[];
  for (final r in (v['readings'] as List? ?? const [])) {
    final m = r as Map;
    if (m['l'] is num && m['n'] is num && m['t'] is num) {
      readings.add(Reading(l: (m['l'] as num).toDouble(), n: (m['n'] as num).toInt(), t: (m['t'] as num).toDouble()));
    }
  }
  final g = v['g'];
  return Run(at: at, readings: readings, g: g is num ? g.toDouble() : null);
}

class BenchScreen extends StatefulWidget {
  const BenchScreen({super.key, required this.experiment, required this.lang});
  final Experiment experiment;
  final String lang;

  @override
  State<BenchScreen> createState() => _BenchScreenState();
}

class _BenchScreenState extends State<BenchScreen> {
  WebViewController? _web;
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final html = await rootBundle.loadString(widget.experiment.sim!);
    final c = WebViewController();
    try {
      await c.setJavaScriptMode(JavaScriptMode.unrestricted);
      await c.setBackgroundColor(Lab.ground);
    } catch (_) {
      // Not every platform has these (the web preview does not). The sim still opens.
    }
    await c.loadHtmlString(withParams(html, {'lang': widget.lang}));
    if (mounted) setState(() => _web = c);
  }

  Future<void> _leave() async {
    if (_leaving) return;
    _leaving = true;
    Run? run;
    try {
      run = parseResults(await _web?.runJavaScriptReturningResult(readResultsJs), DateTime.now());
    } catch (_) {
      run = null; // the platform can't read the page: keep nothing rather than guess
    }
    if (mounted) Navigator.of(context).pop(run);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: Scaffold(
        backgroundColor: Lab.ground,
        body: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 12, 4),
              child: Row(children: [
                TextButton.icon(
                  onPressed: _leave,
                  icon: const Icon(Icons.arrow_back_rounded),
                  label: const Text('Leave the bench'),
                  style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      foregroundColor: Lab.blue,
                      textStyle: const TextStyle(fontFamily: Lab.font, fontWeight: FontWeight.w600)),
                ),
                const Spacer(),
                Flexible(
                  child: Text(widget.experiment.title,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600, color: Lab.muted)),
                ),
              ]),
            ),
            Expanded(
              child: _web == null
                  ? const Center(child: CircularProgressIndicator())
                  : WebViewWidget(controller: _web!),
            ),
          ]),
        ),
      ),
    );
  }
}
