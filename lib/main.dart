import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:sign_language/firebase_options.dart';
import 'package:sign_language/viewes/pages/splash_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await Supabase.initialize(
    url:
        'https://vtlpgocreomvhvywigdy.supabase.co', // Replace with your Supabase project URL
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZ0bHBnb2NyZW9tdmh2eXdpZ2R5Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTI0ODE5ODIsImV4cCI6MjA2ODA1Nzk4Mn0.Ii8awLEXu4VwJ96NSX7OoC0ZgSgJ_iMLJ-LO81Xk7Ak', // Replace with your anon key
  );
  runApp(const MyWidget());
}

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});
  //Image.asset('assets/images/connect.png')
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sign Language',
      theme: ThemeData(
        primaryColor: const Color.fromARGB(255, 41, 41, 41),
        scaffoldBackgroundColor: Colors.white,
      ),
      home: SplashScreen(),
    );
  }
}
