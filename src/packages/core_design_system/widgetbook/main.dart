// Widgetbook Application Entry Point
// Run: dart run widgetbook/main.dart
// 
// For hot reload during development:
// dart run build_runner build --delete-conflicting-outputs
// then use Widgetbook Cloud or local generation

import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';

import 'widgetbook.directories.g.dart';

void main() {
  runApp(const WidgetbookApp());
}

class WidgetbookApp extends StatelessWidget {
  const WidgetbookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Widgetbook(
      directories: directories,
      appBuilder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Scaffold(
            body: child,
          ),
        );
      },
    );
  }
}
