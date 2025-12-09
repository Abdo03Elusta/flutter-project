import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/weather_service.dart';

final forecastProvider = FutureProvider.family((ref, String city) async {
  final service = WeatherService();
  final data = await service.getFiveDaysForecast(city);
  return data;
});
