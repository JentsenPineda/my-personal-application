import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';

class WeatherPage extends StatefulWidget {
  const WeatherPage({Key? key}) : super(key: key);

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  final String apiKey = '9d34a300020ed3b7e1d6262cd36d6f79';
  String city = 'Concepcion'; // default city
  Map<String, dynamic>? weatherData;
  List<dynamic> forecastData = [];

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    getLocationWeather(); // ✅ Auto detect location on startup
  }

  /// 📍 Auto detect location and fetch weather
  Future<void> getLocationWeather() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location services are disabled')),
        );
        fetchWeather(); // fallback
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Location permission denied')),
          );
          fetchWeather(); // fallback
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location permissions permanently denied')),
        );
        fetchWeather(); // fallback
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final lat = position.latitude;
      final lon = position.longitude;

      final weatherUrl = Uri.parse(
          'https://api.openweathermap.org/data/2.5/weather?lat=$lat&lon=$lon&appid=$apiKey&units=metric');
      final forecastUrl = Uri.parse(
          'https://api.openweathermap.org/data/2.5/forecast?lat=$lat&lon=$lon&appid=$apiKey&units=metric');

      final weatherResponse = await http.get(weatherUrl);
      final forecastResponse = await http.get(forecastUrl);

      if (weatherResponse.statusCode == 200 && forecastResponse.statusCode == 200) {
        final weatherJson = json.decode(weatherResponse.body);
        final forecastJson = json.decode(forecastResponse.body);

        final List<dynamic> list = forecastJson['list'] as List<dynamic>;
        final Map<String, List<dynamic>> grouped = {};
        for (var entry in list) {
          final date = (entry['dt_txt'] as String).split(' ')[0];
          grouped.putIfAbsent(date, () => []).add(entry);
        }

        final List<dynamic> daily = [];
        final sortedDates = grouped.keys.toList()..sort();
        for (var date in sortedDates) {
          final entries = grouped[date]!;
          var chosen = entries.firstWhere(
              (e) => (e['dt_txt'] as String).contains('12:00:00'),
              orElse: () => entries[0]);
          daily.add(chosen);
        }

        setState(() {
          city = weatherJson['name'];
          weatherData = weatherJson;
          forecastData = daily.take(5).toList();
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to get location: $e')),
      );
      fetchWeather();
    }
  }

  /// 🌍 Fetch weather by city name
  Future<void> fetchWeather([String? newCity]) async {
    setState(() {
      weatherData = null;
      forecastData = [];
    });

    final rawInput = (newCity != null && newCity.isNotEmpty) ? newCity.trim() : city.trim();
    final List<String> queries = [];

    if (rawInput.contains(',')) {
      queries.add(rawInput);
      queries.add('$rawInput,PH');
      queries.add(rawInput.split(',')[0].trim());
    } else {
      queries.add('$rawInput,PH');
      queries.add(rawInput);
    }

    bool succeeded = false;
    for (final q in queries) {
      final query = q.replaceAll(' ', '%20');
      final weatherUrl = Uri.parse(
          'https://api.openweathermap.org/data/2.5/weather?q=$query&appid=$apiKey&units=metric');
      final forecastUrl = Uri.parse(
          'https://api.openweathermap.org/data/2.5/forecast?q=$query&appid=$apiKey&units=metric');

      try {
        final weatherResponse = await http.get(weatherUrl);
        final forecastResponse = await http.get(forecastUrl);

        if (weatherResponse.statusCode == 200 && forecastResponse.statusCode == 200) {
          final weatherJson = json.decode(weatherResponse.body);
          final forecastJson = json.decode(forecastResponse.body);

          final List<dynamic> list = forecastJson['list'] as List<dynamic>;
          final Map<String, List<dynamic>> grouped = {};
          for (var entry in list) {
            final date = (entry['dt_txt'] as String).split(' ')[0];
            grouped.putIfAbsent(date, () => []).add(entry);
          }

          final List<dynamic> daily = [];
          final sortedDates = grouped.keys.toList()..sort();
          for (var date in sortedDates) {
            final entries = grouped[date]!;
            var chosen = entries.firstWhere(
                (e) => (e['dt_txt'] as String).contains('12:00:00'),
                orElse: () => entries[0]);
            daily.add(chosen);
          }

          setState(() {
            city = rawInput;
            weatherData = weatherJson;
            forecastData = daily.take(5).toList();
          });

          succeeded = true;
          break;
        }
      } catch (_) {}
    }

    if (!succeeded) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('City not found! Try adding ,COUNTRY')),
      );
    }
  }

  String _getWeatherIcon(String description) {
    final d = description.toLowerCase();
    if (d.contains('rain') || d.contains('drizzle')) return 'assets/rain.png';
    if (d.contains('storm') || d.contains('thunder')) return 'assets/storm.png';
    if (d.contains('cloud') && d.contains('sun')) return 'assets/partly.png';
    if (d.contains('cloud')) return 'assets/cloud.png';
    if (d.contains('clear') || d.contains('sun')) return 'assets/sun.png';
    return 'assets/partly.png';
  }

  @override
  Widget build(BuildContext context) {
    final temp = weatherData?['main']?['temp']?.toInt();
    final description = weatherData?['weather']?[0]?['description'] ?? '';
    final high = weatherData?['main']?['temp_max']?.toInt();
    final low = weatherData?['main']?['temp_min']?.toInt();
    final iconPath = _getWeatherIcon(description);

    return Scaffold(
      backgroundColor: const Color(0xFFEAF2FF),
      body: SafeArea(
        child: weatherData == null
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 🔍 Search bar
                      TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Search city...',
                          prefixIcon: const Icon(Icons.search),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        onSubmitted: (value) {
                          if (value.isNotEmpty) {
                            fetchWeather(value);
                          }
                        },
                      ),
                      const SizedBox(height: 20),

                      // 📍 City Name
                      Center(
                        child: Text(
                          '${weatherData?['name'] ?? city}',
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // ☀️ Weather icon centered
                      Center(
                        child: SizedBox(
                          height: 400,
                          child: Image.asset(
                            iconPath,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.cloud, size: 130, color: Colors.grey),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // 🌡️ Temperature and info
                      Padding(
                        padding: const EdgeInsets.only(left: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${temp ?? 0}',
                                  style: const TextStyle(
                                    fontSize: 80,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                                const Padding(
                                  padding: EdgeInsets.only(top: 12),
                                  child: Text(
                                    '°C',
                                    style: TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              description.toString().toUpperCase(),
                              style: const TextStyle(fontSize: 16, color: Colors.grey),
                            ),
                            Text(
                              'H: $high° | L: $low°',
                              style: const TextStyle(fontSize: 14, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // 🌤 TODAY + FORECAST ROW
                      Row(
                        children: [
                          // 🟦 TODAY
                          Expanded(
                            flex: 1,
                            child: Container(
                              height: 200,
                              margin: const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 6,
                                    offset: Offset(2, 2),
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Text(
                                    'Today',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Image.asset(
                                    _getWeatherIcon(description),
                                    height: 50,
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    '${temp ?? 0}°C',
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    description.toString().toUpperCase(),
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(color: Colors.grey),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // 🟨 FORECAST
                          Expanded(
                            flex: 2,
                            child: Container(
                              height: 200,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 6,
                                    offset: Offset(2, 2),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    '5-Day Forecast',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Expanded(
                                    child: ListView.separated(
                                      scrollDirection: Axis.horizontal,
                                      itemCount: forecastData.length,
                                      separatorBuilder: (context, _) => const SizedBox(width: 10),
                                      itemBuilder: (context, index) {
                                        final day = forecastData[index];
                                        final date = DateTime.parse(day['dt_txt']);
                                        final weekday = [
                                          'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'
                                        ][date.weekday % 7];
                                        final condition = day['weather'][0]['description'];
                                        final tempDay = day['main']['temp'].toInt();
                                        return Container(
                                          width: 65,
                                          decoration: BoxDecoration(
                                            color: Colors.blue[50],
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          padding: const EdgeInsets.symmetric(vertical: 8),
                                          child: Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                weekday,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 14,
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              Image.asset(
                                                _getWeatherIcon(condition),
                                                height: 28,
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                '$tempDay°C',
                                                style: const TextStyle(fontSize: 14),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 25),

                      // 📊 24-Hour Forecast (placeholder)
                      Container(
                        width: double.infinity,
                        height: 80,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.lightBlue[100],
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Center(
                          child: Text(
                            '24-Hour Forecast (Coming Soon)',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.black54,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
