import 'package:flutter/material.dart';

/// Centralized Duber corner radius scale.
///
/// Permitted values: 6, 10, 14, 18, 24, 999 (pill).
class DuberRadii {
  DuberRadii._();

  static const double sm = 6.0;
  static const double md = 10.0;
  static const double lg = 14.0;
  static const double card = 18.0;
  static const double sheet = 24.0;
  static const double xl = 24.0;
  static const double pill = 999.0;

  static const Radius radiusSm = Radius.circular(sm);
  static const Radius radiusMd = Radius.circular(md);
  static const Radius radiusLg = Radius.circular(lg);
  static const Radius radiusCard = Radius.circular(card);
  static const Radius radiusSheet = Radius.circular(sheet);
  static const Radius radiusXl = Radius.circular(xl);
  static const Radius radiusPill = Radius.circular(pill);

  static const BorderRadius borderSm = BorderRadius.all(radiusSm);
  static const BorderRadius borderMd = BorderRadius.all(radiusMd);
  static const BorderRadius borderLg = BorderRadius.all(radiusLg);
  static const BorderRadius borderCard = BorderRadius.all(radiusCard);
  static const BorderRadius borderSheet = BorderRadius.all(radiusSheet);
  static const BorderRadius borderXl = BorderRadius.all(radiusXl);
  static const BorderRadius borderPill = BorderRadius.all(radiusPill);

  static const BorderRadius sheetTop = BorderRadius.vertical(top: radiusSheet);
  static const BorderRadius cardTop = BorderRadius.vertical(top: radiusCard);
}
