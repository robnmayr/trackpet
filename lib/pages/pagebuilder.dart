import 'package:flutter/material.dart';
import 'package:petrack/pages/main_pages/ai_page.dart';
import 'package:petrack/pages/main_pages/home_page.dart';
import 'package:petrack/pages/main_pages/pet_page.dart';
import 'package:petrack/pages/side_pages/trophy_page.dart';
import 'package:petrack/pages/side_pages/settings_page.dart';
import 'package:petrack/pages/side_pages/statistic_page.dart';
import 'package:sidebarx/sidebarx.dart';

class PageBuilder extends StatelessWidget {

  final SidebarXController controller;

  const PageBuilder({Key? key, required this.controller,}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        switch (controller.selectedIndex) {
          case 0:
            // return ListView.builder(
            //   padding: const EdgeInsets.only(top: 10),
            //   itemBuilder: (context, index) => Container(
            //     height: 100,
            //     width: double.infinity,
            //     margin: const EdgeInsets.only(bottom: 10, right: 10, left: 10),
            //     decoration: BoxDecoration(
            //       borderRadius: BorderRadius.circular(20),
            //       color: Theme.of(context).canvasColor,
            //       boxShadow: const [BoxShadow()],
            //     ),
            //   ),
            // );
            return Homepage(controller: controller,);
          case 1:
            return StatisticPage();
          case 2:
            return const AIPage();
          case 3:
            return const PetPage();
          case 4:
            return GraveyardPage();
          case 5:
            return const SettingsPage();
          default:
            return const Text("ERROR");
        }
      },
    );
  }
}
