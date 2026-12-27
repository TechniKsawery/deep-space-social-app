import 'package:flutter/material.dart';

/// Ikony do wyboru przy dodawaniu posta. W bazie zapisany jest sam kod ikony.
const List<IconData> postIcons = [
  Icons.note_outlined,
  Icons.star_border,
  Icons.notifications_outlined,
  Icons.favorite_border,
  Icons.warning_amber_outlined,
  Icons.lightbulb_outline,
];

/// Zwraca ikonę z listy. Ikony muszą być stałymi, bo inaczej wersja
/// release (web, apk) się nie buduje.
IconData postIconFor(int codePoint) => postIcons.firstWhere(
      (icon) => icon.codePoint == codePoint,
      orElse: () => Icons.note_outlined,
    );
