import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

String hexOf(Color c) =>
    '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

Color hexToColor(String h) =>
    Color(int.parse('FF${h.replaceAll('#', '')}', radix: 16));

/// Editable scene properties. palette[0]=Primary (walls), [1]=Secondary
/// (upholstery/cabinetry), [2]=Accent (cushions, decor, lampshade).
/// A live backend maps these same fields to segmentation/regional edits.
@immutable
class SceneSnapshot {
  const SceneSnapshot(
      {required this.palette, required this.options, this.warmth = 0.5});
  final List<Color> palette;
  final Map<String, String> options;
  final double warmth;

  static const defaultOptions = {
    'floor': 'Oak',
    'curtain': 'Linen',
    'wallFinish': 'Matte',
    'sofaMaterial': 'Linen',
    'decorStyle': 'Minimal',
  };

  factory SceneSnapshot.initial() => const SceneSnapshot(
      palette: [Color(0xFFEDE6D8), Color(0xFF8A7A62), Color(0xFF2F4A3A)],
      options: defaultOptions);

  SceneSnapshot copyWith(
          {List<Color>? palette,
          Map<String, String>? options,
          double? warmth}) =>
      SceneSnapshot(
          palette: palette ?? this.palette,
          options: options ?? this.options,
          warmth: warmth ?? this.warmth);

  @override
  bool operator ==(Object o) =>
      o is SceneSnapshot &&
      listEquals(palette, o.palette) &&
      mapEquals(options, o.options) &&
      warmth == o.warmth;

  @override
  int get hashCode => Object.hash(
      Object.hashAll(palette),
      Object.hashAll(options.entries.map((e) => '${e.key}=${e.value}')),
      warmth);
}
