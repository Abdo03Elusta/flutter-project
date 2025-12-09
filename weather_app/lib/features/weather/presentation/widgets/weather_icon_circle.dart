import 'package:flutter/material.dart';

class WeatherIconCircle extends StatelessWidget {
  final String icon;
  final List<Color> gradientColors;

  const WeatherIconCircle({
    super.key,
    required this.icon,
    required this.gradientColors,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180,
      height: 180,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Image.network(
        "https://openweathermap.org/img/wn/$icon@4x.png",
        width: 140,
        height: 140,
        color: Colors.white,
      ),
    );
  }
}
