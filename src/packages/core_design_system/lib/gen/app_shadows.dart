import 'package:flutter/material.dart';

class AppShadows {
  AppShadows._();

  static const BoxShadow sm = BoxShadow(
    color: Color(0x1F000000),
    offset: Offset(1, 3),
    blurRadius: 1,
  );
  static const BoxShadow md = BoxShadow(
    color: Color(0x24000000),
    offset: Offset(2, 6),
    blurRadius: 2,
  );
  static const BoxShadow lg = BoxShadow(
    color: Color(0x29000000),
    offset: Offset(4, 12),
    blurRadius: 4,
  );
}
