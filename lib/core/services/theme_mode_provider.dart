import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Riverpod-ready theme mode state (persistence wired later).
final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.system);

final isDarkModeProvider = Provider<bool>((ref) {
  final mode = ref.watch(themeModeProvider);
  // Resolved at app level via [WidgetsBinding.instance.platformDispatcher]
  return mode == ThemeMode.dark;
});
