// The bench's plain helpers: passing parameters in, and reading the table back out.
import 'package:flutter_test/flutter_test.dart';
import 'package:skuulabs_student/screens/bench_screen.dart';

void main() {
  final at = DateTime(2026, 12, 27);

  test('parameters go in right after <head>, before any sim script', () {
    final html = withParams('<html><head><script>sim()</script></head></html>', {'lang': 'fr'});
    expect(html, '<html><head><script>window.SKUU_PARAMS={"lang":"fr"};</script><script>sim()</script></head></html>');
  });

  test('a page without <head> still gets the parameters', () {
    expect(withParams('<p>x</p>', {'lang': 'en'}), startsWith('<script>window.SKUU_PARAMS'));
  });

  test('reads readings and g (iOS style: the plain JSON string)', () {
    final run = parseResults('{"readings":[{"l":40,"n":20,"t":25.4}],"g":9.71}', at)!;
    expect(run.readings.single.l, 40);
    expect(run.readings.single.period, closeTo(1.27, 1e-9));
    expect(run.g, 9.71);
  });

  test('reads Android style: the string JSON-encoded a second time', () {
    final run = parseResults(r'"{\"readings\":[{\"l\":60,\"n\":10,\"t\":15.5}],\"g\":null}"', at)!;
    expect(run.readings.single.n, 10);
    expect(run.g, isNull);
  });

  test('no sim, broken text or half rows: nothing is invented', () {
    expect(parseResults('null', at), isNull);
    expect(parseResults('not json', at), isNull);
    expect(parseResults(null, at), isNull);
    final run = parseResults('{"readings":[{"l":40,"n":null,"t":25}],"g":null}', at)!;
    expect(run.readings, isEmpty);
    expect(run.isEmpty, isTrue);
  });
}
