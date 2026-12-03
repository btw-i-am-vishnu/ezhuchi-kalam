import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings extends ChangeNotifier {
  AppSettings._();
  static final instance = AppSettings._();

  static const _gpsKey = 'gps_enabled';
  static const _languageKey = 'language_code';
  bool gpsEnabled = true;
  String languageCode = 'en';
  SharedPreferences? _preferences;

  Locale get locale => Locale(languageCode);

  Future<void> load() async {
    _preferences = await SharedPreferences.getInstance();
    gpsEnabled = _preferences?.getBool(_gpsKey) ?? true;
    languageCode = _preferences?.getString(_languageKey) ?? 'en';
    notifyListeners();
  }

  Future<void> setGpsEnabled(bool value) async {
    gpsEnabled = value;
    notifyListeners();
    await _preferences?.setBool(_gpsKey, value);
  }

  Future<void> setLanguage(String code) async {
    languageCode = code == 'ta' ? 'ta' : 'en';
    notifyListeners();
    await _preferences?.setString(_languageKey, languageCode);
  }
}
