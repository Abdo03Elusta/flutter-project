import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'features/weather/weather_app.dart';
import 'package:intl/date_symbol_data_local.dart';


void main() {
  WidgetsFlutterBinding.ensureInitialized(); 
 
  initializeDateFormatting('ar', null);
  runApp(const ProviderScope(child: WeatherApp()));
}
