import 'package:flutter/material.dart';
import 'package:sign_language/data/auth_service.dart';
import 'package:sign_language/viewes/widgets/my_text_box.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  Future<void> onEdit(String n) async {}

  @override
  Widget build(BuildContext context) {
    final AuthService authService = AuthService();
    dynamic user;
    user = authService.getCurrentUserEmail();
    void signOut() async {
      authService.signOut();
    }

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          actions: <Widget>[
            IconButton(
              onPressed: signOut,
              icon: Icon(Icons.exit_to_app_rounded, color: Colors.grey[800]),
            ),
          ],
        ),
        body: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // const SizedBox(height: 20.0),

                // logo
                const Text(
                  "My Profile",
                  style: TextStyle(
                    fontFamily: "LXGWMarkerGothic",
                    fontSize: 30.0,
                  ),
                ),

                const SizedBox(height: 30),
                //profile picture
                Stack(
                  children: [
                    const CircleAvatar(
                      radius: 50,
                      backgroundImage: AssetImage('assets/images/user.png'),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: IconButton(
                        icon: Icon(Icons.camera_alt, size: 35),
                        onPressed: () {},
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // welcome back, you've been missed!
                Text(
                  user,
                  style: TextStyle(
                    color: const Color.fromARGB(255, 63, 63, 63),
                    fontSize: 16,
                  ),
                ),

                const SizedBox(height: 30),
                Padding(
                  padding: const EdgeInsets.only(left: 25.0),
                  child: Text(
                    "My Details",
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ),
                MyTextBox(
                  text: "basma maqadma",
                  sectionName: 'Name',
                  onPressed: () => onEdit('name'),
                ),
                //  const SizedBox(height: 10),
                MyTextBox(
                  text: "IT student",
                  sectionName: 'Bio',
                  onPressed: () => onEdit('bio'),
                ),
                const SizedBox(height: 100),

                // password textfield
              ],
            ),
          ),
        ),
      ),
    );
  }
}
