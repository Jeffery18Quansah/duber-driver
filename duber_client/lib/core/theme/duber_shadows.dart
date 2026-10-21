import 'package:flutter/material.dart';

/// Centralized Duber shadows and elevations.
///
/// Duber uses a mostly flat design language with subtle, warm shadows only for
/// floating sheets or overlays that require separation from the map.
class DuberShadows {
  DuberShadows._();

  static const List<BoxShadow> none = [];

  static const List<BoxShadow> elevation1 = [
    BoxShadow(
      color: Color(0x1A000000),
      blurRadius: 4,
      offset: Offset(0, 1),
    ),
  ];

  static const List<BoxShadow> elevation2 = [
    BoxShadow(
      color: Color(0x24000000),
      blurRadius: 8,
      offset: Offset(0, 2),
    ),
  ];

  static const List<BoxShadow> elevation4 = [
    BoxShadow(
      color: Color(0x2E000000),
      blurRadius: 16,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> sheet = [
    BoxShadow(
      color: Color(0x1F000000),
      blurRadius: 16,
      offset: Offset(0, -2),
    ),
  ];
}
