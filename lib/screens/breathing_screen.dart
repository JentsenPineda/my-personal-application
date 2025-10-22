import 'package:flutter/material.dart';

class GuidedBreathingScreen extends StatefulWidget {
  const GuidedBreathingScreen({super.key});

  @override
  State<GuidedBreathingScreen> createState() => _GuidedBreathingScreenState();
}

class _GuidedBreathingScreenState extends State<GuidedBreathingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _breathingAnimation;
  bool _isBreathing = false;
  bool _isInhaling = true;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );

    _breathingAnimation = Tween<double>(begin: 120, end: 240).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.forward) {
        setState(() => _isInhaling = true);
      } else if (status == AnimationStatus.reverse) {
        setState(() => _isInhaling = false);
      }
    });
  }

  void _startBreathing() {
    setState(() => _isBreathing = true);
    _controller.repeat(reverse: true);
  }

  void _stopBreathing() {
    setState(() => _isBreathing = false);
    _controller.stop();
    _controller.reset();
  }

  String _getBreathingText() {
    if (!_isBreathing) return "";
    return _isInhaling ? "Breathe in" : "Exhale";
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final backgroundColor = const Color(0xFF320A6B);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Guided Breathing",
          style: TextStyle(
            color: Colors.white, // ✅ Title color white
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: backgroundColor,
        iconTheme: const IconThemeData(color: Colors.white), // white icons too
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: backgroundColor,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedBuilder(
                animation: _breathingAnimation,
                builder: (context, child) {
                  return Container(
                    width: _breathingAnimation.value,
                    height: _breathingAnimation.value,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const SweepGradient(
                        colors: [
                          Colors.red,
                          Colors.orange,
                          Colors.yellow,
                          Colors.green,
                          Colors.blue,
                          Colors.indigo,
                          Colors.purple,
                          Colors.red, // loops the rainbow
                        ],
                      ),
                    ),
                    child: Center(
                      child: Container(
                        width: _breathingAnimation.value - 20,
                        height: _breathingAnimation.value - 20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.1),
                        ),
                        child: Center(
                          child: Text(
                            _getBreathingText(),
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: _isBreathing ? _stopBreathing : _startBreathing,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isBreathing ? Colors.red : Colors.white,
                  foregroundColor:
                      _isBreathing ? Colors.white : backgroundColor,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  _isBreathing ? "Stop" : "Start",
                  style: const TextStyle(fontSize: 18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
