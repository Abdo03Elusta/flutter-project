import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../providers/city_provider.dart';
import '../providers/weather_provider.dart';
import '../providers/forecast_provider.dart';

import 'location_screen.dart';
import 'SettingsScreen.dart';

// Widgets
import '../widgets/small_stat_card.dart';
import '../widgets/forecast_row.dart';
import '../widgets/weather_icon_circle.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  // Weather-based gradient
  List<Color> _getWeatherGradient(String icon) {
    if (icon.contains('01')) return [const Color(0xFFFFCC33), const Color(0xFFE53935)];
    if (icon.contains('09') || icon.contains('10')) return [const Color(0xFF455A64), const Color(0xFF607D8B)];
    if (icon.contains('13')) return [const Color(0xFFCFD8DC), Colors.white];
    return [const Color(0xFFB0BEC5), const Color(0xFFCFD8DC)];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final city = ref.watch(cityProvider);
    final weatherAsync = ref.watch(weatherProvider(city));
    final forecastAsync = ref.watch(forecastProvider(city));

    return Scaffold(
      body: SafeArea(
        child: weatherAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text("خطأ: $e")),
          data: (weatherData) {
            final temp = weatherData["main"]["temp"].round();
            final desc = weatherData["weather"][0]["description"];
            final icon = weatherData["weather"][0]["icon"];
            final humidity = weatherData["main"]["humidity"];
            final feels = weatherData["main"]["feels_like"].round();
            final wind = weatherData["wind"]["speed"];

            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // TOP BAR
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(city, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.search, size: 28),
                              onPressed: () async {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const LocationScreen()),
                                );
                                if (result != null) {
                                  await ref.read(cityProvider.notifier).setCity(result);
                                  ref.refresh(weatherProvider(result));
                                  ref.refresh(forecastProvider(result));
                                }
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.settings, size: 28),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                                );
                              },
                            ),
                          ],
                        )
                      ],
                    ),

                    const SizedBox(height: 35),

                    // WEATHER ICON
                    Center(
                      child: WeatherIconCircle(
                        icon: icon,
                        gradientColors: _getWeatherGradient(icon),
                      ),
                    ),

                    const SizedBox(height: 30),

                    // TEMP
                    Center(
                      child: Text(
                        "$temp°",
                        style: const TextStyle(fontSize: 90, fontWeight: FontWeight.bold),
                      ),
                    ),

                    const SizedBox(height: 5),

                    Center(
                      child: Text(
                        desc,
                        style: TextStyle(
                          fontSize: 22,
                          color: Theme.of(context).textTheme.bodyLarge?.color?.withOpacity(0.7),
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),

                    // SMALL STATS
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SmallStatCard(icon: Icons.water_drop, title: "Humidity", value: "$humidity%"),
                        SmallStatCard(icon: Icons.air, title: "Wind", value: "$wind k/h"),
                        SmallStatCard(icon: Icons.thermostat, title: "Feels Like", value: "$feels°"),
                      ],
                    ),

                    const SizedBox(height: 40),

                    const Text(
                      "5-Day Forecast",
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),

                    const SizedBox(height: 15),

                    // FORECAST LIST
                    forecastAsync.when(
                      loading: () => const Center(child: Padding(
                        padding: EdgeInsets.only(top: 20),
                        child: CircularProgressIndicator(),
                      )),
                      error: (e, _) => Text("خطأ في جلب التوقعات: $e"),
                      data: (forecastData) {
                        final List list = forecastData["list"];
                        final Map<String, Map<String, dynamic>> daily = {};
                        int count = 0;

                        for (var item in list) {
                          final date = item["dt_txt"];
                          if (date.contains("12:00:00") && count < 5) {
                            final day = DateFormat('EEEE', 'ar').format(DateTime.parse(date));
                            daily[day] = {
                              "icon": item["weather"][0]["icon"],
                              "max": item["main"]["temp_max"].round(),
                              "min": item["main"]["temp_min"].round(),
                            };
                            count++;
                          }
                        }

                        return Column(
                          children: daily.entries.map((entry) {
                            return ForecastRow(
                              day: entry.key,
                              icon: entry.value["icon"],
                              temp: "${entry.value["max"]}° / ${entry.value["min"]}°",
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
