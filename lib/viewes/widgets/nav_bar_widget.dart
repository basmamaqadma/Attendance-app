import 'package:flutter/material.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:sign_language/data/notifer.dart';

class NavBarWidget extends StatelessWidget {
  const NavBarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: selctedPageNotifier,
      builder: (context, selctedPage, child) {
        return Container(
          color: Colors.black,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 20.0,
              vertical: 20.0,
            ),
            child: GNav(
              backgroundColor: Colors.black,
              color: Colors.white,
              activeColor: Colors.white,
              tabBackgroundColor: Colors.grey.shade900,
              gap: 8,
              padding: EdgeInsets.all(16),
              tabs: [
                const GButton(icon: Icons.home, text: "Home"),
                GButton(
                  icon: Icons.assignment_turned_in_sharp,
                  text: "Attendance List",
                ),
                GButton(icon: Icons.person, text: "Profile"),
              ],
              onTabChange: (int value) {
                selctedPageNotifier.value = value;
              },
              selectedIndex: selctedPage,
            ),
          ),
        );
      },
    );
  }
}
