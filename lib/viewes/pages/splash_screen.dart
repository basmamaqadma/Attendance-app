import 'package:animated_splash_screen/animated_splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:sign_language/viewes/pages/auth_page.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});
  get splash => null;
  @override
  Widget build(BuildContext context) {
    return AnimatedSplashScreen(
      splash: Column(
        children: [
          SizedBox(height: 50.0),
          Center(child: LottieBuilder.asset("assets/lotties/we.json")),
        ],
      ),
      nextScreen: AuthPage(),
      splashIconSize: 300,
      backgroundColor: const Color.fromARGB(255, 231, 231, 231),
    );
  }
}
