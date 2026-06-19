import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../storage/preferences_service.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  final PreferencesService _prefs;

  ThemeCubit(this._prefs) : super(_loadInitial(_prefs));

  static ThemeMode _loadInitial(PreferencesService prefs) {
    return switch (prefs.getThemeMode()) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> setTheme(ThemeMode mode) async {
    final key = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await _prefs.saveThemeMode(key);
    emit(mode);
  }

  void toggle() => setTheme(
        state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light,
      );
}
