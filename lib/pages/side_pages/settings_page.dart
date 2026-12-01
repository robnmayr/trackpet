import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get_instance/get_instance.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import 'package:petrack/utils/firebase/firebase_services.dart';

import '../../database/storage.dart';
import '../../main.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool isLeft1 = false;
  bool isLeft2 = true;
  bool isLeft3 = false;

  // String time = "18:00";
  DateTime time = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, 18, 00);

  void openDatePicker(){
  }

  String formatTime(DateTime time) {
    String formattedTime = DateFormat.Hm().format(time);
    return formattedTime;
  }

  void _showDialog(Widget child) {
    showCupertinoModalPopup<void>(
      context: context,
      builder: (BuildContext context) => Container(
        height: 216,
        padding: const EdgeInsets.only(top: 6.0),
        // The Bottom margin is provided to align the popup above the system
        // navigation bar.
        margin: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        // Provide a background color for the popup.
        color: CupertinoColors.systemBackground.resolveFrom(context),
        // Use a SafeArea widget to avoid system overlaps.
        child: SafeArea(
          top: false,
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    final Color backgroundColor = Theme.of(context).colorScheme.background;
    final Color containerColor = Theme.of(context).colorScheme.primaryContainer;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Scaffold.of(context).openDrawer(),
          splashRadius: 25,
          icon: Icon(
              Icons.menu_rounded,
              color: Theme.of(context).colorScheme.primary
          ),
        ),
        title: Text("Einstellungen", style: Theme.of(context).textTheme.titleMedium),
        backgroundColor: Theme.of(context).colorScheme.background,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _headline("Account Einstellungen", context),
            _actionContainer("Terms & Conditions", (){}, containerColor, TermsConditionsPage(), context),
            _actionContainer("Privacy Policy", (){}, containerColor, const PrivacyPage(), context),
            _actionContainer("Credits", (){}, containerColor, const CreditsPage(), context),
            const SizedBox(height: 20),
            _headline("Allgemeine Einstellungen", context),
            messageContainer("Erinnerungszeit", containerColor),
            _slideButtonContainer("Auto-Schritt-Tracking", containerColor, context, isLeft2),
            _slideButtonContainer("Vibrationen", containerColor, context, isLeft1),
            _slideButtonContainer("UI Sound", containerColor, context, isLeft2),
            _slideButtonContainer("Darkmode", containerColor, context, isLeft3),
            const SizedBox(height: 30),
            _logOutButton(context)
          ],
        ),
      ),
    );
  }

  Widget _headline(String title, BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall,
      ),
    );
  }

  Widget _actionContainer(String title, VoidCallback onPress, Color color, Widget page, BuildContext context) {
    return Container(
      height: 90,
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12)
      ),
      child: InkWell(
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => page)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: Theme.of(context).textTheme.labelMedium),
            const Icon(Icons.arrow_right)

          ],
        ),
      ),
    );
  }

  Widget slideButton(BuildContext context, bool isLeft) {
    return GestureDetector(
      onTap: () {
        setState(() {
          isLeft = !isLeft;
        });
      },
      child: Stack(
        children: [
          Container(
            height: 50,
            width: 100,
            decoration: BoxDecoration(
              color: isLeft ? Theme.of(context).colorScheme.secondaryContainer : Theme.of(context).colorScheme.primary,
              borderRadius: BorderRadius.circular(25)
            ),
          ),
          AnimatedPositioned(
            top: 0,
            bottom: 0,
            left: isLeft ? 5 : 55,
            duration: const Duration(milliseconds: 100),
            child: Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                shape: BoxShape.circle
              ),
            )
          )
        ],
      ),
    );
  }

  Widget _logOutButton(BuildContext context) {

    Box userBox = Hive.box("userBox");

    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: ElevatedButton(
          onPressed: () {
            // sign user out
            print("signig out...");
            FirebaseAuth.instance.signOut();
            controller.selectIndex(0);

            // remove Data from local Database
            Future.delayed(const Duration(milliseconds: 500), () {
              userBox.deleteAll(userBox.keys);
              userBox.delete("email");
              userBox.delete("name");
              userBox.delete("age");
              userBox.delete("height");
              userBox.delete("weight");
              userBox.delete("activityNiveau");
              userBox.delete("svgCode");
              userBox.delete("lastOpened");

              userBox.delete("petName");
              userBox.delete("petType");
              userBox.delete("petGender");
              userBox.delete("petBirthdate");
              userBox.delete("petDailyPetAmount");
              userBox.delete("petHunger");
              userBox.delete("petLastPet");
              userBox.delete("petPortraitAsset");
              userBox.delete("petHappyBodyAsset");
              userBox.delete("petBodyAsset");

              userBox.delete("petHat");
              userBox.delete("petGlasses");
              userBox.delete("petChain");

              userBox.delete("inventoryData");
              userBox.delete("waterData");
              userBox.delete("stepData");
            });
          },
          style: ElevatedButton.styleFrom(
            shape: const StadiumBorder(),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.logout_rounded, size: 30, color: Colors.white),
              const SizedBox(width: 5),
              Text("Abmelden", style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),)
            ],
          )
      ),
    );
  }

  Widget _slideButtonContainer(String title, Color color, BuildContext context, bool isLeft) {
    return Container(
      height: 90,
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
          color: color,
        borderRadius: BorderRadius.circular(12)
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: Theme.of(context).textTheme.labelMedium),
          slideButton(context, isLeft)
        ],
      ),
    );
  }

  Widget messageContainer(String title, Color color) {
    return Container(
      height: 90,
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12)
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: Theme.of(context).textTheme.labelMedium),
          GestureDetector(
            onTap: () => _showDialog(
              CupertinoDatePicker(
                initialDateTime: time,
                mode: CupertinoDatePickerMode.time,
                use24hFormat: true,
                onDateTimeChanged: (DateTime newTime) {
                  setState(() {
                    time = newTime;
                  });
                }
              )
            ),
            child: Container(
              height: 50,
              width: 100,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(25)
              ),
              alignment: Alignment.center,
              child: Text(formatTime(time), style: Theme.of(context).textTheme.labelMedium),
            ),
          )
        ],
      ),
    );
  }
}

class TermsConditionsPage extends StatelessWidget {
  TermsConditionsPage({Key? key}) : super(key: key);

  FirebaseService _firebaseService = FirebaseService();
  Box userBox = Hive.box("userBox");

  void addSpecificCosmetic(int index) {
    Map<String, dynamic> newAccessory = {
      "name": availableAccessoriesList[index].name,
      "type": availableAccessoriesList[index].type,
      "imagePath": availableAccessoriesList[index].imagePath,
      "price": availableAccessoriesList[index].price,
      "rarity": availableAccessoriesList[index].rarity,
    };

    _firebaseService.updateInventoryData(userBox.get("email"), newAccessory);
    userBox.get("inventoryData")[newAccessory["type"]].add(newAccessory);

  }

  void addAllCosmetics() {

    List<Map<String, dynamic>> list = [];

    for(int i = 0; i < availableAccessoriesList.length; i++) {
      Map<String, dynamic> newAccessory = {
        "name": availableAccessoriesList[i].name,
        "type": availableAccessoriesList[i].type,
        "imagePath": availableAccessoriesList[i].imagePath,
        "price": availableAccessoriesList[i].price,
        "rarity": availableAccessoriesList[i].rarity,
      };

      list.add(newAccessory);

      userBox.get("inventoryData")[newAccessory["type"]].add(newAccessory);
      print(userBox.get("inventoryData")["hat"].first["name"]);
    }
    print(list);

    _firebaseService.addMoreAccessories(userBox.get("email"), list);
  }

  void removeAllCosmetics() {
    _firebaseService.deleteInventory(userBox.get("email"));

    // TODO: wearing Item auch resetten

    userBox.get("inventoryData")["hat"].clear();
    userBox.get("inventoryData")["glasses"].clear();
    userBox.get("inventoryData")["chain"].clear();
  }

  void resetHunger() {
    _firebaseService.updatePetHunger(userBox.get("email"), 1.0, DateTime.now().toString());
    userBox.put("petHunger", 1.0);
  }

  @override
  Widget build(BuildContext context) {

    final Color backgroundColor = Theme.of(context).colorScheme.background;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          splashRadius: 25,
          icon: Icon(
              CupertinoIcons.back,
              color: Theme.of(context).colorScheme.primary
          ),
        ),
        backgroundColor: Theme.of(context).colorScheme.background,
        elevation: 0,
      ),
      // body: const Center(
      //   child: Text("Terms & Conditions"),
      body: Center(
        child: Column(
          children: [
            ElevatedButton(
              onPressed: addAllCosmetics,
              child: Text("Unlock all Cosmetics")
            ),
            ElevatedButton(
              onPressed: () => addSpecificCosmetic(14),
              child: Text("Unlock specific Cosmetics")
            ),
            ElevatedButton(
              onPressed: removeAllCosmetics,
              child: Text("Remove all Cosmetics")
            ),
            ElevatedButton(
                onPressed: resetHunger,
                child: Text("Reset Hunger")
            ),
          ],
        ),
      ),
    );
  }
}

class PrivacyPage extends StatelessWidget {
  const PrivacyPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {

    final Color backgroundColor = Theme.of(context).colorScheme.background;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          splashRadius: 25,
          icon: Icon(
              CupertinoIcons.back,
              color: Theme.of(context).colorScheme.primary
          ),
        ),
        backgroundColor: Theme.of(context).colorScheme.background,
        elevation: 0,
      ),
      body: const Center(
        child: Text("Privacy"),
      ),
    );
  }
}

class CreditsPage extends StatelessWidget {
  const CreditsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {

    final Color backgroundColor = Theme.of(context).colorScheme.background;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          splashRadius: 25,
          icon: Icon(
              CupertinoIcons.back,
              color: Theme.of(context).colorScheme.primary
          ),
        ),
        backgroundColor: Theme.of(context).colorScheme.background,
        elevation: 0,
      ),
      body: const Center(
        child: Text("Credits"),
      ),
    );
  }
}



