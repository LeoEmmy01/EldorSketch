import 'package:flutter/material.dart';
import '../../app/theme/app_theme.dart';

class BeforeAfter extends StatefulWidget {
  const BeforeAfter({super.key, required this.before, required this.after});
  final Widget before, after;
  @override
  State<BeforeAfter> createState() => _BeforeAfterState();
}

class _WidthClipper extends CustomClipper<Rect> {
  _WidthClipper(this.f);
  final double f;
  @override
  Rect getClip(Size size) => Rect.fromLTWH(0, 0, size.width * f, size.height);
  @override
  bool shouldReclip(_WidthClipper old) => old.f != f;
}

class _BeforeAfterState extends State<BeforeAfter> {
  double pos = .5;

  Widget _tag(String t) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
            color: AppColors.ivory.withAlpha(230), borderRadius: BorderRadius.circular(20)),
        child: Text(t, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
      );

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (ctx, cons) {
      final w = cons.maxWidth;
      void move(double dx) => setState(() => pos = (dx / w).clamp(0.02, 0.98));
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanDown: (d) => move(d.localPosition.dx),
        onPanUpdate: (d) => move(d.localPosition.dx),
        child: Stack(fit: StackFit.expand, children: [
          widget.after,
          ClipRect(clipper: _WidthClipper(pos), child: widget.before),
          Positioned(top: 12, left: 12, child: _tag('Before')),
          Positioned(top: 12, right: 12, child: _tag('After')),
          Positioned(
            left: w * pos - 1,
            top: 0,
            bottom: 0,
            child: Container(width: 2, color: Colors.white),
          ),
          Positioned(
            left: w * pos - 18,
            top: cons.maxHeight / 2 - 18,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                  color: AppColors.ivory,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.forest, width: 1.5)),
              child: const RotatedBox(
                  quarterTurns: 1,
                  child: Icon(Icons.unfold_more, size: 18, color: AppColors.forest)),
            ),
          ),
        ]),
      );
    });
  }
}
