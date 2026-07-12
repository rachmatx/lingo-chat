import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsState {
  final String? customApiKey;
  final String? customEndpoint;
  
  const SettingsState({
    this.customApiKey,
    this.customEndpoint,
  });

  SettingsState copyWith({
    String? customApiKey,
    String? customEndpoint,
  }) {
    return SettingsState(
      customApiKey: customApiKey ?? this.customApiKey,
      customEndpoint: customEndpoint ?? this.customEndpoint,
    );
  }
}

class SettingsController extends StateNotifier<SettingsState> {
  SettingsController() : super(const SettingsState()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    state = state.copyWith(
      customApiKey: prefs.getString('custom_api_key'),
      customEndpoint: prefs.getString('custom_endpoint'),
    );
  }

  Future<void> saveSettings({String? apiKey, String? endpoint}) async {
    final prefs = await SharedPreferences.getInstance();
    
    if (apiKey == null || apiKey.isEmpty) {
      await prefs.remove('custom_api_key');
    } else {
      await prefs.setString('custom_api_key', apiKey);
    }

    if (endpoint == null || endpoint.isEmpty) {
      await prefs.remove('custom_endpoint');
    } else {
      await prefs.setString('custom_endpoint', endpoint);
    }
    
    state = state.copyWith(
      customApiKey: apiKey?.isEmpty == true ? null : apiKey,
      customEndpoint: endpoint?.isEmpty == true ? null : endpoint,
    );
  }
}

final settingsProvider = StateNotifierProvider<SettingsController, SettingsState>((ref) {
  return SettingsController();
});
