import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final cityProvider = StateNotifierProvider<CityNotifier, String>((ref) {
  return CityNotifier();
});

class CityNotifier extends StateNotifier<String> {
  CityNotifier() : super("Tripoli") {
    _loadCity();
  }

  Future<void> _loadCity() async {
    final prefs = await SharedPreferences.getInstance();
    final savedCity = prefs.getString("preferred_city");
    if (savedCity != null) {
      state = savedCity;
    }
  }

  Future<void> setCity(String city) async {
    final prefs = await SharedPreferences.getInstance();
    state = city;
    await prefs.setString("preferred_city", city);
  }
}

