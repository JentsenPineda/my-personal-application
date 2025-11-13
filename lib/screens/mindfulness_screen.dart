import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../location_service.dart';
import '../weather_service.dart';
import 'breathing_screen.dart';
import 'rain_screen.dart';
import 'affirmation_screen.dart';

class MindfulnessScreen extends StatefulWidget {
  const MindfulnessScreen({Key? key}) : super(key: key);

  @override
  State<MindfulnessScreen> createState() => _MindfulnessScreenState();
}

class _MindfulnessScreenState extends State<MindfulnessScreen> {
  String greeting = "Good afternoon";
  String weatherDescription = "Loading...";
  String temperature = "";

  @override
  void initState() {
    super.initState();
    _loadWeather();
  }

  Future<void> _loadWeather() async {
    try {
      // 📍 1. Check location permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          weatherDescription = "Location denied permanently";
          temperature = "";
        });
        return;
      }

      // 🛰 2. Get location
      final locationService = LocationService();
      final weatherService = WeatherService();

      Position pos = await locationService.getCurrentLocation();

      // 🌦 3. Get weather
      final weatherData =
          await weatherService.getWeather(pos.latitude, pos.longitude);

      setState(() {
        weatherDescription = weatherData['weather'][0]['main'];
        double temp = weatherData['main']['temp'];
        temperature = "${temp.toStringAsFixed(0)}°C";
      });
    } catch (e) {
      setState(() {
        weatherDescription = "Can't find city";
        temperature = "";
      });
      print("Weather error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Mindfulness Mode",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),

      // ✅ FIXED BODY
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            children: [
              // 🌤 Weather Card
              _buildInfoCard(
                context,
                title: greeting,
                subtitle: "$weatherDescription $temperature",
                backgroundColor: const Color(0xFFFFF4D9),
                icon: Icons.wb_sunny_outlined,
              ),
              const SizedBox(height: 14),

              // 🧘 Guided Breathing
              _buildInfoCard(
                context,
                title: "Guided Breathing",
                subtitle: "3 min",
                backgroundColor: const Color(0xFFE5F2FF),
                icon: Icons.spa_outlined,
                height: 240,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const GuidedBreathingScreen()),
                  );
                },
              ),
              const SizedBox(height: 14),

              // ☔ Rain + 💬 Affirmation (auto wraps to prevent overflow)
              Wrap(
                spacing: 14,
                runSpacing: 14,
                children: [
                  _buildInfoCard(
                    context,
                    title: "RAIN",
                    subtitle: "Light rain sounds",
                    backgroundColor: const Color(0xFFEDEBFF),
                    icon: Icons.cloud_outlined,
                    height: 130,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const RainScreen()),
                      );
                    },
                  ),
                  _buildInfoCard(
                    context,
                    title: "DAILY AFFIRMATION",
                    subtitle: "I am at peace\nwith my life.",
                    backgroundColor: const Color(0xFFEFFAEF),
                    icon: Icons.favorite_border,
                    height: 130,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const AffirmationScreen()),
                      );
                    },
                  ),
                ],
              ),

              const SizedBox(height: 30), // ✅ Space above bottom nav bar
            ],
          ),
        ),
      ),
    );
  }

  /// 📌 Reusable Card Widget
  Widget _buildInfoCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required Color backgroundColor,
    required IconData icon,
    double? height,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(14),
        ),
        height: height,
        width: double.infinity,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 36, color: Colors.black54),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
