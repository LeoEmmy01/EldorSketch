import 'package:flutter/material.dart';
import '../../app/theme/app_theme.dart';
import '../../data/models/scene_snapshot.dart';

/// Normalised hit areas of editable scene elements.
final Map<String, List<Rect>> sceneRects = {
  'wall': [const Rect.fromLTRB(0, 0, 1, 0.68)],
  'floor': [const Rect.fromLTRB(0, 0.68, 1, 1)],
  'curtain': [const Rect.fromLTWH(0.07, 0.06, 0.24, 0.56)],
  'sofa': [const Rect.fromLTWH(0.27, 0.42, 0.52, 0.32)],
  'decor': [
    const Rect.fromLTWH(0.335, 0.46, 0.08, 0.11),
    const Rect.fromLTWH(0.655, 0.46, 0.08, 0.11)
  ],
  'lighting': [const Rect.fromLTWH(0.81, 0.24, 0.10, 0.52)],
};
const _hitOrder = ['decor', 'lighting', 'sofa', 'curtain', 'wall', 'floor'];

class SceneView extends StatelessWidget {
  const SceneView({super.key, required this.snapshot, this.selected, this.onSelect});
  final SceneSnapshot snapshot;
  final String? selected;
  final ValueChanged<String?>? onSelect;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (ctx, cons) {
      final paint = CustomPaint(
          size: Size.infinite, painter: RoomPainter(snapshot, selected));
      if (onSelect == null) return paint;
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (d) {
          final n = Offset(d.localPosition.dx / cons.maxWidth, d.localPosition.dy / cons.maxHeight);
          String? hit;
          for (final k in _hitOrder) {
            if (sceneRects[k]!.any((r) => r.contains(n))) {
              hit = k;
              break;
            }
          }
          onSelect!(hit);
        },
        child: paint,
      );
    });
  }
}

class RoomPainter extends CustomPainter {
  RoomPainter(this.s, this.selected);
  final SceneSnapshot s;
  final String? selected;

  static const floors = {
    'Oak': Color(0xFFC9A777),
    'Walnut': Color(0xFF7A5A40),
    'Pale ash': Color(0xFFE2D6C0),
    'Concrete': Color(0xFFB9B8B2),
  };

  Rect _r(Size z, Rect n) =>
      Rect.fromLTWH(n.left * z.width, n.top * z.height, n.width * z.width, n.height * z.height);
  RRect _rr(Size z, Rect n, double rad) =>
      RRect.fromRectAndRadius(_r(z, n), Radius.circular(rad * z.height));
  Paint _p(Color c) => Paint()..color = c;

  @override
  void paint(Canvas canvas, Size z) {
    final wall = s.palette[0], sofa = s.palette[1], accent = s.palette[2];
    final floor = floors[s.options['floor']] ?? floors['Oak']!;

    canvas.drawRect(_r(z, sceneRects['wall']![0]), _p(wall));
    canvas.drawRect(_r(z, sceneRects['floor']![0]), _p(floor));
    final fy = z.height * .68;
    final line = Paint()
      ..color = Colors.black.withAlpha(24)
      ..strokeWidth = 1;
    for (var i = 1; i < 9; i++) {
      canvas.drawLine(Offset(z.width * i / 9, z.height),
          Offset(z.width * (0.5 + (i / 9 - 0.5) * 0.6), fy), line);
    }
    canvas.drawRect(Rect.fromLTWH(0, fy - z.height * .015, z.width, z.height * .015),
        _p(Color.lerp(wall, Colors.black, .12)!));

    // window + curtains
    final win = _r(z, const Rect.fromLTWH(0.12, 0.11, 0.14, 0.38));
    canvas.drawRect(win, _p(const Color(0xFFDCEBF4)));
    canvas.drawRect(
        win,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = Colors.white);
    canvas.drawLine(win.topCenter, win.bottomCenter, Paint()
      ..color = Colors.white
      ..strokeWidth = 2);
    final mat = s.options['curtain'];
    var cc = Color.lerp(wall, AppColors.forest, .14)!;
    if (mat == 'Velvet') cc = Color.lerp(cc, Colors.black, .25)!;
    final alpha = mat == 'Sheer' ? 140 : (mat == 'Linen' ? 235 : 255);
    final cp = _p(cc.withAlpha(alpha));
    canvas.drawRRect(_rr(z, const Rect.fromLTWH(0.07, 0.07, 0.055, 0.55), .01), cp);
    canvas.drawRRect(_rr(z, const Rect.fromLTWH(0.255, 0.07, 0.055, 0.55), .01), cp);
    canvas.drawLine(Offset(z.width * .06, z.height * .065), Offset(z.width * .32, z.height * .065),
        Paint()
          ..color = AppColors.forest
          ..strokeWidth = 3);

    // warm/cool light glow around the lamp
    final lamp = Offset(z.width * .86, z.height * .32);
    final lc = Color.lerp(const Color(0xFFCFE3FF), const Color(0xFFFFCE8C), s.warmth)!;
    canvas.drawCircle(
        lamp,
        z.width * .28,
        Paint()
          ..shader = RadialGradient(colors: [
            lc.withAlpha((30 + 90 * s.warmth).round()),
            lc.withAlpha(0)
          ]).createShader(Rect.fromCircle(center: lamp, radius: z.width * .28)));

    // rug, sofa, cushions
    canvas.drawRRect(_rr(z, const Rect.fromLTWH(0.22, 0.78, 0.62, 0.15), .04),
        _p(Color.lerp(sofa, AppColors.ivory, .6)!));
    final arm = _p(Color.lerp(sofa, Colors.black, .08)!);
    canvas.drawRRect(_rr(z, const Rect.fromLTWH(0.30, 0.42, 0.46, 0.18), .05), _p(sofa));
    canvas.drawRRect(_rr(z, const Rect.fromLTWH(0.28, 0.55, 0.50, 0.14), .04), _p(sofa));
    canvas.drawRRect(_rr(z, const Rect.fromLTWH(0.27, 0.49, 0.05, 0.22), .03), arm);
    canvas.drawRRect(_rr(z, const Rect.fromLTWH(0.74, 0.49, 0.05, 0.22), .03), arm);
    final leg = _p(const Color(0xFF3B2F25));
    canvas.drawRect(_r(z, const Rect.fromLTWH(0.30, 0.69, 0.012, 0.05)), leg);
    canvas.drawRect(_r(z, const Rect.fromLTWH(0.74, 0.69, 0.012, 0.05)), leg);
    canvas.drawRRect(_rr(z, const Rect.fromLTWH(0.335, 0.46, 0.08, 0.11), .02), _p(accent));
    canvas.drawRRect(_rr(z, const Rect.fromLTWH(0.655, 0.46, 0.08, 0.11), .02),
        _p(Color.lerp(accent, Colors.white, .25)!));

    // floor lamp
    canvas.drawLine(Offset(z.width * .86, z.height * .36), Offset(z.width * .86, z.height * .74),
        Paint()
          ..color = const Color(0xFF3B2F25)
          ..strokeWidth = 4);
    final shade = Path()
      ..moveTo(z.width * .82, z.height * .36)
      ..lineTo(z.width * .90, z.height * .36)
      ..lineTo(z.width * .885, z.height * .25)
      ..lineTo(z.width * .835, z.height * .25)
      ..close();
    canvas.drawPath(shade, _p(accent));

    // selection outline
    if (selected != null) {
      final o1 = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = Colors.white;
      final o2 = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..color = AppColors.forest;
      for (final r in sceneRects[selected]!) {
        final rr = _rr(z, r, .01).deflate(2);
        canvas.drawRRect(rr, o1);
        canvas.drawRRect(rr, o2);
      }
    }
  }

  @override
  bool shouldRepaint(covariant RoomPainter old) => true;
}
