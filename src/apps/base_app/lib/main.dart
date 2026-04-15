import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:base_app/app.dart';
import 'package:base_app/shared/utils/app_initializer.dart';

Future<void> main() async {
  await AppInitializer.initialize();

  runApp(
    const ProviderScope(
      child: App(),
    ),
  );
}
