import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AffirmationScreen extends StatefulWidget {
  const AffirmationScreen({super.key});

  @override
  State<AffirmationScreen> createState() => _AffirmationScreenState();
}

class _AffirmationScreenState extends State<AffirmationScreen> {
  final List<String> _quotes = [
    "I am capable of achieving great things.",
    "I choose to be positive and grateful today.",
    "I attract success and abundance into my life.",
    "I am growing and improving every day.",
    "I believe in myself and my abilities.",
    "I am calm, patient, and in control.",
    "Good things are coming my way.",
    "I deserve happiness and success.",
  ];

  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    final today = DateFormat('yyyyMMdd').format(DateTime.now());
    final seed = int.parse(today);
    _currentIndex = seed % _quotes.length;
  }

  void _showNextQuote() {
    setState(() {
      _currentIndex = (_currentIndex + 1) % _quotes.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Color(0xFF320A6B);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Daily Affirmation",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: backgroundColor,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: backgroundColor,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.format_quote,
                  size: 90,
                  color: Colors.white70,
                ),
                const SizedBox(height: 40),
                Text(
                  _quotes[_currentIndex],
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 50),
                ElevatedButton(
                  onPressed: _showNextQuote,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: backgroundColor,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    "Next",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
