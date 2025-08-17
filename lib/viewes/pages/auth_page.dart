import 'package:flutter/material.dart';
import 'package:sign_language/viewes/pages/login_or_registerpage.dart';
import 'package:sign_language/viewes/widget_tree.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthPage extends StatelessWidget {
  const AuthPage({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final session = snapshot.hasData ? snapshot.data!.session : null;
        if (session != null) {
          return WidgetTree();
        } else {
          return LoginOrRegisterpage();
        }
      },
    );
  }
}
