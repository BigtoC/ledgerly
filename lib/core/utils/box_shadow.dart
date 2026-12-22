import 'package:material_ui/material_ui.dart';

import 'color_palette.dart';

BoxShadow buildBoxShadow(double blurRadius) {
  final colorIndex =
      DateTime.now().millisecondsSinceEpoch % kCategoryColorPalette.length;
  final color = kCategoryColorPalette[colorIndex];
  return BoxShadow(
    color: color.withAlpha(31),
    blurRadius: blurRadius,
    offset: const Offset(0, 8),
  );
}
