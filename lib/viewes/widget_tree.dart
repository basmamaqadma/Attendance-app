import 'package:flutter/material.dart';
import 'package:sign_language/data/notifer.dart';
import 'package:sign_language/viewes/pages/attendance_page.dart';
import 'package:sign_language/viewes/pages/home_page.dart';
import 'package:sign_language/viewes/pages/profile_page.dart';
import 'package:sign_language/viewes/widgets/nav_bar_widget.dart';

List<Widget> pages = [HomePage(), AttendancePage(), ProfilePage()];

class WidgetTree extends StatelessWidget {
  const WidgetTree({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text("Attendace App", style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: ValueListenableBuilder(
        valueListenable: selctedPageNotifier,
        builder: (context, value, child) {
          return pages.elementAt(value);
        },
      ),
      bottomNavigationBar: NavBarWidget(),
    );
  }
}
