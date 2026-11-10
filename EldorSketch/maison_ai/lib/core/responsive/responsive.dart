import 'package:flutter/material.dart';

enum ScreenSize { mobile, tablet, desktop }

class Responsive {
  static ScreenSize of(double width) =>
      width < 640 ? ScreenSize.mobile : (width < 1024 ? ScreenSize.tablet : ScreenSize.desktop);
}

class ResponsiveBuilder extends StatelessWidget {
  const ResponsiveBuilder({super.key, required this.builder});
  final Widget Function(BuildContext, ScreenSize, BoxConstraints) builder;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
      builder: (c, cons) => builder(c, Responsive.of(cons.maxWidth), cons));
}
