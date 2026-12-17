import 'package:flutter/material.dart';

/// Escala consistente de espaçamento e geometria arquitetônica do Na Régua.
class AppSpacing {
  AppSpacing._();

  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  static const EdgeInsets pageHorizontal = EdgeInsets.symmetric(horizontal: 20);
  static const EdgeInsets pagePadding = EdgeInsets.fromLTRB(20, 16, 20, 28);
}

/// Raios arquitetônicos precisos (evita bolhas excessivamente arredondadas).
class AppRadius {
  AppRadius._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 10;
  static const double lg = 14;
  static const double sheet = 20;

  static const BorderRadius tag = BorderRadius.all(Radius.circular(xs));
  static const BorderRadius chip = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius control = BorderRadius.all(Radius.circular(md));
  static const BorderRadius card = BorderRadius.all(Radius.circular(lg));
}
