import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/city_provider.dart';
import '../providers/forecast_provider.dart';

class ForecastScreen extends ConsumerWidget {
  const ForecastScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final city = ref.watch(cityProvider);
    final forecastAsync = ref.watch(forecastProvider(city));

    return Scaffold(
      appBar: AppBar(
        title: Text("توقعات $city"),
        centerTitle: true,
        backgroundColor: Colors.lightBlue,
      ),
      body: forecastAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text("خطأ: $e")),
        data: (forecastData) {
          final rawList = forecastData["list"] as List;

          // فلترة توقعات الساعة 12 فقط لأي يوم
          final dailyForecasts = rawList.where((item) {
            final time = item["dt_txt"];
            return time.contains("12:00:00");
          }).toList();

          return ListView.builder(
            itemCount: dailyForecasts.length,
            itemBuilder: (context, index) {
              final item = dailyForecasts[index];
              final temp = item["main"]["temp"];
              final desc = item["weather"][0]["description"];
              final icon = item["weather"][0]["icon"];
              final date = item["dt_txt"];

              return Card(
                margin: const EdgeInsets.all(12),
                child: ListTile(
                  leading: Image.network(
                    "https://openweathermap.org/img/wn/$icon.png",
                    width: 40,
                  ),
                  title: Text("درجة الحرارة: $temp°"),
                  subtitle: Text(desc),
                  trailing: Text(date.split(" ")[0]), // نعرض التاريخ فقط
                ),
              );
            },
          );
        },
      ),
    );
  }
}
