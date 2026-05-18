import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:async';

import 'package:weatherapp/app/modules/home/views/home_view.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fade;
  late Animation<double> _scale;

  double cloudX1 = -80;
  double cloudX2 = 120;
  double cloudX3 = -150;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );

    _fade = Tween(begin: 0.0, end: 1.0).animate(_controller);
    _scale = Tween(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    _controller.forward();

    /// ☁️ smooth cloud animation
    Future.doWhile(() async {
      await Future.delayed(const Duration(milliseconds: 16));

      if (!mounted) return false;

      setState(() {
        cloudX1 += 1.2;
        cloudX2 += 0.9;
        cloudX3 += 1.5;

        if (cloudX1 > 500) cloudX1 = -200;
        if (cloudX2 > 500) cloudX2 = -250;
        if (cloudX3 > 500) cloudX3 = -300;
      });

      return true;
    });

    /// ⏳ NAVIGATION
    Timer(const Duration(seconds: 6), () {
      Get.off(() => const HomeView());
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget cloud(double left, double top, double size, double opacity) {
    return Positioned(
      left: left,
      top: top,
      child: Opacity(
        opacity: opacity,
        child: Icon(
          Icons.cloud,
          size: size,
          color: Colors.white,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color.fromARGB(255, 41, 143, 187),
              Color.fromARGB(255, 10, 81, 105),
              Color(0xFF2C5364),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [

            /// ☁️ CLOUDS
            cloud(cloudX1, 100, 110, 0.20),
            cloud(cloudX2, 220, 140, 0.15),
            cloud(cloudX3, 350, 120, 0.10),

            /// 🌟 CENTER GLOW EFFECT
            Center(
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.white.withOpacity(0.15),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),

            /// MAIN CONTENT
            Center(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return Opacity(
                    opacity: _fade.value,
                    child: Transform.scale(
                      scale: _scale.value,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: const [

                          Icon(
                            Icons.cloud_queue,
                            size: 120,
                            color: Colors.white,
                          ),

                          SizedBox(height: 15),

                          Text(
                            "Weather App",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),

                          SizedBox(height: 6),

                          Text(
                            "Live Weather Updates",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}