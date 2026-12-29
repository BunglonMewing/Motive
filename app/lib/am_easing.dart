// AM's curve editor for cubicBezier easing: the graph with its two white handles and the
// preset buttons beside it. Bounce, Steps and the overflow menu are left for later changes.
import 'package:flutter/material.dart';

import 'am_ui.dart';

/// Easing presets in AM's text form; values come from AM's own exports.
const amEasings = {
  'linear': 'Linear',
  'cubicBezier 0.42 0.0 0.58 1.0': 'Ease in-out',
  'cubicBezier 0.42 0.0 1.0 1.0': 'Ease in',
  'cubicBezier 0.0 0.0 0.58 1.0': 'Ease out',
};

/// The two control points of a cubic Bezier easing curve. [p1] leaves (0, 0) and [p2] leads
/// into (1, 1), as in CSS cubic-bezier.
class AmBezier {
  const AmBezier(this.p1, this.p2);

  final Offset p1, p2;

  /// The curve [easing] holds, or null when it is another easing type.
  static AmBezier? tryParse(String easing) {
    if (easing == 'linear') return const AmBezier(Offset(0, 0), Offset(1, 1));
    final m = RegExp(
      r'^cubicBezier\s+(\S+)\s+(\S+)\s+(\S+)\s+(\S+)$',
    ).firstMatch(easing.trim());
    if (m == null) return null;
    final v = [for (var i = 1; i <= 4; i++) double.tryParse(m.group(i)!)];
    if (v.any((x) => x == null || !x.isFinite)) return null;
    return AmBezier(Offset(v[0]!, v[1]!), Offset(v[2]!, v[3]!));
  }

  /// AM's text form, rounded to 4 decimals: `cubicBezier 0.42 0.0 0.58 1.0`.
  String get text {
    String n(double x) {
      final r = (x * 10000).round() / 10000;
      return (r == 0 ? 0.0 : r).toString();
    }

    return 'cubicBezier ${n(p1.dx)} ${n(p1.dy)} ${n(p2.dx)} ${n(p2.dy)}';
  }

  AmBezier withPoint(int i, Offset p) =>
      i == 0 ? AmBezier(p, p2) : AmBezier(p1, p);
}

/// Opens AM's curve editor for [easing]. [onEasing] gets a new value when a handle drag ends
/// and when a preset is picked.
Future<void> showAmEasingEditor(
  BuildContext anchor, {
  required String easing,
  required ValueChanged<String> onEasing,
}) => showDialog<void>(
  context: anchor,
  builder: (_) => AmEasingEditor(easing: easing, onEasing: onEasing),
);

class AmEasingEditor extends StatefulWidget {
  const AmEasingEditor({
    super.key,
    required this.easing,
    required this.onEasing,
  });

  final String easing;
  final ValueChanged<String> onEasing;

  @override
  State<AmEasingEditor> createState() => _AmEasingEditorState();
}

class _AmEasingEditorState extends State<AmEasingEditor> {
  late String _easing = widget.easing;

  // Another easing type (bounce, step, ...) shows as linear until a handle moves it.
  late AmBezier _curve =
      AmBezier.tryParse(widget.easing) ??
      const AmBezier(Offset(0, 0), Offset(1, 1));

  /// The value last handed to [AmEasingEditor.onEasing].
  late String _sent = widget.easing;
  int _active = -1, _drag = -1;
  int? _pointer;

  static Offset _unit(Offset at, Size size) => Offset(
    (at.dx / size.width).clamp(0.0, 1.0).toDouble(),
    (1 - at.dy / size.height).clamp(0.0, 1.0).toDouble(),
  );

  Offset _point(int i) => i == 0 ? _curve.p1 : _curve.p2;

  void _pick(Offset at, Size size) {
    final u = _unit(at, size);
    _active = (_point(0) - u).distance <= (_point(1) - u).distance ? 0 : 1;
  }

  void _move(Offset at, Size size) {
    if (_drag < 0) return;
    setState(() {
      _curve = _curve.withPoint(_drag, _unit(at, size));
      _easing = _curve.text;
    });
  }

  void _choose(String e) {
    final curve = AmBezier.tryParse(e);
    setState(() {
      _easing = e;
      if (curve != null) _curve = curve;
      _sent = e;
    });
    widget.onEasing(e);
  }

  void _finish() {
    _drag = -1;
    if (_easing != _sent) {
      _sent = _easing;
      widget.onEasing(_easing);
    }
    setState(() {});
  }

  Widget _preset(String key, String label) {
    final on = key == _easing;
    return Semantics(
      button: true,
      selected: on,
      child: Material(
        color: on ? AmColors.s9 : AmColors.s8,
        borderRadius: BorderRadius.circular(4),
        child: InkWell(
          borderRadius: BorderRadius.circular(4),
          onTap: on ? null : () => _choose(key),
          child: Container(
            height: 36,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 12,
                  color: on ? AmColors.y1 : AmColors.w1,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final presets = [
      for (final e in amEasings.entries) (e.key, e.value),
      if (!amEasings.containsKey(_easing)) (_easing, 'Custom'),
    ];
    return Dialog(
      backgroundColor: AmColors.a9,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 12, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Easing',
                      style: TextStyle(fontSize: 16, color: AmColors.w1),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Done'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Semantics(
                        label: 'Easing curve',
                        value: _easing,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LayoutBuilder(
                            builder: (context, box) {
                              final size = box.biggest;
                              return Listener(
                                key: const ValueKey('am-easing-graph'),
                                behavior: HitTestBehavior.opaque,
                                onPointerDown: (e) {
                                  _pointer = e.pointer;
                                  setState(() {
                                    _pick(e.localPosition, size);
                                    _drag = _active;
                                  });
                                },
                                onPointerMove: (e) {
                                  if (e.pointer == _pointer) {
                                    _move(e.localPosition, size);
                                  }
                                },
                                onPointerUp: (e) {
                                  if (e.pointer != _pointer) return;
                                  _pointer = null;
                                  _finish();
                                },
                                onPointerCancel: (e) {
                                  if (e.pointer != _pointer) return;
                                  _pointer = null;
                                  _finish();
                                },
                                child: CustomPaint(
                                  painter: _CurvePainter(
                                    _curve,
                                    _active,
                                    _drag >= 0,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 108,
                    child: Column(
                      children: [
                        for (final (i, p) in presets.indexed) ...[
                          if (i > 0) const SizedBox(height: 2),
                          _preset(p.$1, p.$2),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CurvePainter extends CustomPainter {
  _CurvePainter(this.c, this.active, this.dragging);

  final AmBezier c;
  final int active;
  final bool dragging;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = AmColors.a11);
    Offset at(Offset p) =>
        Offset(p.dx * size.width, (1 - p.dy) * size.height);

    final grid = Paint()
      ..color = const Color(0x14ffffff)
      ..strokeWidth = 1;
    for (var i = 1; i < 4; i++) {
      final d = i / 4;
      canvas.drawLine(
        Offset(size.width * d, 0),
        Offset(size.width * d, size.height),
        grid,
      );
      canvas.drawLine(
        Offset(0, size.height * d),
        Offset(size.width, size.height * d),
        grid,
      );
    }

    // Dotted unit bounds: the handles stay inside them while overshoot is off.
    final dots = Paint()..color = const Color(0x59ffffff);
    for (final (a, b) in [
      (Offset.zero, Offset(size.width, 0)),
      (Offset(size.width, 0), Offset(size.width, size.height)),
      (Offset(size.width, size.height), Offset(0, size.height)),
      (Offset(0, size.height), Offset.zero),
    ]) {
      final d = b - a, len = d.distance;
      final u = d / len;
      for (var s = 0.0; s < len; s += 5) {
        canvas.drawCircle(a + u * s, 1, dots);
      }
    }

    final start = at(Offset.zero), end = at(const Offset(1, 1));
    final p1 = at(c.p1), p2 = at(c.p2);
    final arm = Paint()
      ..color = const Color(0x99ffffff)
      ..strokeWidth = 1;
    canvas.drawLine(start, p1, arm);
    canvas.drawLine(end, p2, arm);

    final curve = Path()
      ..moveTo(start.dx, start.dy)
      ..cubicTo(p1.dx, p1.dy, p2.dx, p2.dy, end.dx, end.dy);
    canvas.drawPath(
      curve,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..color = AmColors.y1,
    );

    for (final (i, p) in [p1, p2].indexed) {
      final r = i == active ? (dragging ? 7.5 : 6.5) : 6.0;
      canvas.drawCircle(p, r, Paint()..color = AmColors.a11);
      canvas.drawCircle(
        p,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = i == active ? AmColors.y1 : AmColors.w1,
      );
    }
  }

  @override
  bool shouldRepaint(_CurvePainter old) =>
      old.c.p1 != c.p1 ||
      old.c.p2 != c.p2 ||
      old.active != active ||
      old.dragging != dragging;
}
