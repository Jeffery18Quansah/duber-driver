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
      color: Color(0x080F172A),
      blurRadius: 4,
      offset: Offset(0, 1),
    ),
  ];

  static const List<BoxShadow> elevation2 = [
    BoxShadow(
      color: Color(0x0D0F172A),
      blurRadius: 10,
      offset: Offset(0, 3),
    ),
  ];

  static const List<BoxShadow> elevation4 = [
    BoxShadow(
      color: Color(0x120F172A),
      blurRadius: 18,
      offset: Offset(0, 6),
    ),
  ];

  static const List<BoxShadow> sheet = [
    BoxShadow(
      color: Color(0x140F172A),
      blurRadius: 16,
      offset: Offset(0, -4),
    ),
  ];
}
