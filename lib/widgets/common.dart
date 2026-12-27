// Small building blocks shared by the screens.
import 'package:material_ui/material_ui.dart';

import '../data/catalog.dart';
import '../theme.dart';

/// The bench-paper ground: pale blue with faint dots, as in the design.
class LabGround extends StatelessWidget {
  const LabGround({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _Dots(), child: SizedBox.expand(child: child));
}

class _Dots extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Lab.ground);
    final p = Paint()..color = Lab.dot;
    for (double y = 10; y < size.height; y += 20) {
      for (double x = 10; x < size.width; x += 20) {
        canvas.drawCircle(Offset(x, y), 1, p);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// A white card with a soft shadow and no outline.
class LabCard extends StatelessWidget {
  const LabCard({super.key, required this.child, this.padding = const EdgeInsets.all(18), this.onTap, this.color});
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color? color;
  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(22);
    return DecoratedBox(
      decoration: BoxDecoration(color: color ?? Colors.white, borderRadius: radius, boxShadow: Lab.shadow),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
            borderRadius: radius, onTap: onTap, child: Padding(padding: padding, child: child)),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 4, 10),
        child: Row(children: [
          Expanded(child: Text(text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
          ?trailing,
        ]),
      );
}

class SubjectIcon extends StatelessWidget {
  const SubjectIcon(this.subject, {super.key, this.size = 44});
  final Subject subject;
  final double size;
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: subject.tint, borderRadius: BorderRadius.circular(size * 0.32)),
        child: Icon(subject.icon, color: subject.tintInk, size: size * 0.55),
      );
}

class Pill extends StatelessWidget {
  const Pill(this.text, {super.key, this.bg = Lab.soft, this.fg = Lab.muted});
  final String text;
  final Color bg;
  final Color fg;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
        child: Text(text, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: fg)),
      );
}

/// One experiment in a list: subject icon, title, subject, and whether it opens yet.
class ExperimentRow extends StatelessWidget {
  const ExperimentRow({super.key, required this.experiment, required this.onTap, this.tried = false});
  final Experiment experiment;
  final VoidCallback onTap;
  final bool tried;
  @override
  Widget build(BuildContext context) {
    final e = experiment;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(children: [
            SubjectIcon(e.subject, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(e.title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                const SizedBox(height: 2),
                Text(e.subject.name, style: const TextStyle(color: Lab.muted, fontSize: 13)),
              ]),
            ),
            if (tried)
              const Pill('Done', bg: Lab.greenTint, fg: Lab.green)
            else if (!e.ready)
              const Pill('Soon')
            else
              const Icon(Icons.chevron_right_rounded, color: Lab.muted),
          ]),
        ),
      ),
    );
  }
}

/// A list of rows inside one card, with thin lines between them.
class RowsCard extends StatelessWidget {
  const RowsCard({super.key, required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => LabCard(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(height: 1, thickness: 1, color: Lab.line, indent: 66),
            children[i],
          ],
        ]),
      );
}
