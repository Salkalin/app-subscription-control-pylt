import 'package:flutter_riverpod/flutter_riverpod.dart';

class SettingsNotifier extends StateNotifier<Map<String, String>> {
  SettingsNotifier() : super({
    'notify_7days': 'false',
    'notify_3days': 'false',
    'notify_1day': 'false',
    'face_id': 'false',
    'timezone': 'Europe/Moscow',
  });

  void set(String key, String value) {
    state = {...state, key: value};
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, Map<String, String>>((ref) => SettingsNotifier());