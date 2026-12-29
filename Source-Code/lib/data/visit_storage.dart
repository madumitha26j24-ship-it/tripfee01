import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';
import '../models/office_location.dart';
import '../models/office_visit.dart';

abstract class VisitStorage {
  Future<List<OfficeVisit>> loadVisits();
  Future<void> saveVisits(List<OfficeVisit> visits);
  Future<List<OfficeLocation>> loadOffices();
  Future<void> saveOffices(List<OfficeLocation> offices);
  Future<AppSettings> loadSettings();
  Future<void> saveSettings(AppSettings settings);
  Future<void> clearAll();
}

class SharedPreferencesVisitStorage implements VisitStorage {
  static const String _visitsKey = 'tripfee_visits_v1';
  static const String _officesKey = 'tripfee_offices_v1';
  static const String _settingsKey = 'tripfee_settings_v1';

  @override
  Future<List<OfficeVisit>> loadVisits() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_visitsKey);
    if (raw == null || raw.isEmpty) {
      return [];
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(OfficeVisit.fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<void> saveVisits(List<OfficeVisit> visits) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(visits.map((v) => v.toJson()).toList());
    await prefs.setString(_visitsKey, encoded);
  }

  @override
  Future<List<OfficeLocation>> loadOffices() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_officesKey);
    if (raw == null || raw.isEmpty) {
      return [];
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(OfficeLocation.fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<void> saveOffices(List<OfficeLocation> offices) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(offices.map((o) => o.toJson()).toList());
    await prefs.setString(_officesKey, encoded);
  }

  @override
  Future<AppSettings> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_settingsKey);
    if (raw == null || raw.isEmpty) {
      return const AppSettings();
    }
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return AppSettings.fromJson(decoded);
    } catch (_) {
      return const AppSettings();
    }
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_settingsKey, jsonEncode(settings.toJson()));
  }

  @override
  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_visitsKey);
    await prefs.remove(_officesKey);
    await prefs.remove(_settingsKey);
  }
}

class InMemoryVisitStorage implements VisitStorage {
  InMemoryVisitStorage({
    List<OfficeVisit>? initialVisits,
    List<OfficeLocation>? initialOffices,
    AppSettings initialSettings = const AppSettings(),
  }) : _visits = List<OfficeVisit>.from(initialVisits ?? const []),
       _offices = List<OfficeLocation>.from(initialOffices ?? const []),
       _settings = initialSettings;

  List<OfficeVisit> _visits;
  List<OfficeLocation> _offices;
  AppSettings _settings;

  @override
  Future<List<OfficeVisit>> loadVisits() async =>
      List<OfficeVisit>.from(_visits);

  @override
  Future<void> saveVisits(List<OfficeVisit> visits) async {
    _visits = List<OfficeVisit>.from(visits);
  }

  @override
  Future<List<OfficeLocation>> loadOffices() async =>
      List<OfficeLocation>.from(_offices);

  @override
  Future<void> saveOffices(List<OfficeLocation> offices) async {
    _offices = List<OfficeLocation>.from(offices);
  }

  @override
  Future<AppSettings> loadSettings() async => _settings;

  @override
  Future<void> saveSettings(AppSettings settings) async {
    _settings = settings;
  }

  @override
  Future<void> clearAll() async {
    _visits = [];
    _offices = [];
    _settings = const AppSettings();
  }
}
