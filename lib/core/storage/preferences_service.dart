import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static const _themeMode = 'theme_mode';
  static const _locale = 'locale';
  static const _rememberMe = 'remember_me';
  static const _savedEmail = 'saved_email';

  final SharedPreferences _prefs;

  PreferencesService(this._prefs);

  Future<void> saveThemeMode(String mode) => _prefs.setString(_themeMode, mode);
  String getThemeMode() => _prefs.getString(_themeMode) ?? 'system';

  Future<void> saveLocale(String locale) => _prefs.setString(_locale, locale);
  String getLocale() => _prefs.getString(_locale) ?? 'en';

  Future<void> saveRememberMe({required bool value, String? email}) async {
    await _prefs.setBool(_rememberMe, value);
    if (value && email != null) {
      await _prefs.setString(_savedEmail, email);
    } else {
      await _prefs.remove(_savedEmail);
    }
  }

  bool getRememberMe() => _prefs.getBool(_rememberMe) ?? false;
  String? getSavedEmail() => _prefs.getString(_savedEmail);
}
