import 'package:flutter/material.dart';
import 'package:fluttermoji/fluttermoji.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:hive/hive.dart';
import 'package:petrack/pages/side_pages/profile_page.dart';
import 'package:random_avatar/random_avatar.dart';
import 'package:sidebarx/sidebarx.dart';

import '../database/storage.dart';

class BetterDrawer extends StatelessWidget {

  final SidebarXController controller;

  const BetterDrawer({Key? key, required this.controller}) : super(key: key);

  @override
  Widget build(BuildContext context) {

    final Color drawerBackgroundColor = Theme.of(context).colorScheme.background;
    final Color selectedItemColor = Theme.of(context).colorScheme.primary;
    final Color dividerColor = Theme.of(context).colorScheme.primaryContainer;
    final Color itemColor = Theme.of(context).colorScheme.surface;

    return SidebarX(
      controller: controller,
      headerBuilder: (context, extended) => _header(itemColor, context),
      headerDivider: Divider(color: dividerColor,),
      theme: SidebarXTheme(
        padding: const EdgeInsets.only(top: 50, bottom: 30),
        decoration: BoxDecoration(
          color: drawerBackgroundColor,
          borderRadius: BorderRadius.circular(20),
        ),
        textStyle: TextStyle(color: itemColor),
        selectedTextStyle: TextStyle(color: selectedItemColor, fontWeight: FontWeight.bold),
        itemTextPadding: const EdgeInsets.only(left: 30),
        selectedItemTextPadding: const EdgeInsets.only(left: 30),
        itemDecoration: BoxDecoration(
          color: drawerBackgroundColor,
          borderRadius: BorderRadius.circular(10),
        ),
        selectedItemDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: drawerBackgroundColor,
          boxShadow: [BoxShadow(
            offset: const Offset(0, 2),
            blurRadius: 3,
            color: Colors.black.withOpacity(0.1)
          )]
        ),
        iconTheme: IconThemeData(
          color: itemColor,
          size: 20,
        ),
        selectedIconTheme: IconThemeData(
          color: selectedItemColor,
          size: 25,
        ),
      ),
      extendedTheme: SidebarXTheme(
        padding: const EdgeInsets.only(top: 50, bottom: 30),
        width: 200,
        decoration: BoxDecoration(
          color: drawerBackgroundColor,
        ),
      ),
      footerDivider: Divider(color: dividerColor,),
      items: const [
        SidebarXItem(icon: FontAwesomeIcons.house, label: "Home"),
        SidebarXItem(icon: FontAwesomeIcons.chartSimple, label: "Statistik"),
        SidebarXItem(icon: FontAwesomeIcons.robot, label: "C.U.R.T"),
        SidebarXItem(icon: FontAwesomeIcons.paw, label: "PET"),
        SidebarXItem(icon: FontAwesomeIcons.trophy, label: "Erfolge"),
        SidebarXItem(icon: FontAwesomeIcons.gear, label: "Einstellungen"),
      ],
    );
  }

  Widget _header(Color itemColor, BuildContext context) {

    Box userBox = Hive.box("userBox");

    final containerColor = Theme.of(context).colorScheme.primaryContainer;
    final lightContainerColor = Theme.of(context).colorScheme.secondaryContainer;

    return SizedBox(
      height: 150,
      width: 150,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: GestureDetector(
            onTap: () {
              Navigator.of(context).pop();
              Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfilePage()));
            },
            child: Container(
              height: 150,
              width: 150,
              decoration: BoxDecoration(
                  color: containerColor,
                  shape: BoxShape.circle,
                  // border: Border.all(width: 3, style: BorderStyle.solid, color: itemColor)
              ),
              child:
              // userBox.get("svgCode") == "0"
              //   ? Icon(Icons.person, size: 80, color: lightContainerColor)
              //   : RandomAvatar(userBox.get("svgCode"), height: 50, width: 50),
              ClipOval(
                child: FluttermojiCircleAvatar(
                  radius: 150,
                  backgroundColor: lightContainerColor,
                ),
              )
            ),
          ),
        ),
      ),
    );
  }
}