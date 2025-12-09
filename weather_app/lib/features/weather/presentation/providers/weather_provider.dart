import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/weather_service.dart';

final weatherProvider = FutureProvider.family((ref, String city) async {
  final service = WeatherService();
  final data = await service.getCurrentWeather(city);
  return data;
});
