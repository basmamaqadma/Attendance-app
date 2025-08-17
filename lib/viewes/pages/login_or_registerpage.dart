import 'package:flutter/material.dart';
import 'package:sign_language/viewes/pages/login_page.dart';
import 'package:sign_language/viewes/pages/register_page.dart';

class LoginOrRegisterpage extends StatefulWidget {
  const LoginOrRegisterpage({super.key});

  @override
  State<LoginOrRegisterpage> createState() => _LoginOrRegisterpageState();
}

class _LoginOrRegisterpageState extends State<LoginOrRegisterpage> {
  bool showLoginPage = true;
  void togglePage() {
    setState(() {
      showLoginPage = !showLoginPage;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (showLoginPage) {
      return LoginPage(onTap: togglePage);
    } else {
      return RegisterPage(onTap: togglePage);
    }
  }
}
