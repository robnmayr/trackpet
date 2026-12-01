import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:get/get_utils/get_utils.dart';
import 'package:petrack/database/storage.dart';
import 'package:petrack/pages/login_pages/create_activity_page.dart';
import 'package:petrack/utils/themes.dart';
import 'package:random_avatar/random_avatar.dart';
import 'package:zoom_tap_animation/zoom_tap_animation.dart';

import '../../utils/firebase/firebase_services.dart';
import '../TEMPORARY.dart';
import 'create_pet_page.dart';

class CreateProfilePage extends StatefulWidget {
  const CreateProfilePage({Key? key}) : super(key: key);

  @override
  State<CreateProfilePage> createState() => _CreateProfilePageState();
}

class _CreateProfilePageState extends State<CreateProfilePage> {

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();

  int selectedIndex = 1;

  late String svgCode;

  @override
  void initState() {
    svgCode = "0";
    super.initState();
  }

  void _pushToNextPage() async {

    String nameString = _nameController.text.trim();
    String ageString = _ageController.text.trim();
    String heightString = _heightController.text.trim();
    String weightString = _weightController.text.trim();

    if(nameString.isNotEmpty && ageString.isNotEmpty && heightString.isNotEmpty && weightString.isNotEmpty) {
      userData.svgCode = svgCode;
      userData.name = nameString;
      userData.age = int.parse(ageString);
      userData.height = double.parse(heightString);
      userData.weight = double.parse(weightString);

      if(_nameController.text.isNotEmpty && _ageController.text.isNotEmpty && _heightController.text.isNotEmpty && _weightController.text.isNotEmpty) {
        Navigator.push(context, MaterialPageRoute(builder: (context) => const CreateActivityPage()));
      } else {
        print("ERROR");
      }
    } else {
      print("Ein Textfeld wurde nicht ausgefüllt.");
    }
  }

  void _refreshPicString() {
    setState(() {
      svgCode = DateTime.now().toIso8601String();
      print("New SVGCode: $svgCode");
    });
  }

  @override
  Widget build(BuildContext context) {

    final Color backgroundColor = Theme.of(context).colorScheme.background;

    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          elevation: 0,
          backgroundColor: backgroundColor,
          title: Text("Profil", style: Theme.of(context).textTheme.titleMedium),
          leading: IconButton(
            onPressed: () => Navigator.of(context).pop(),
            splashRadius: 25,
            icon: Icon(
              CupertinoIcons.back,
              color: Theme.of(context).colorScheme.primary
            ),
          ),
        ),
        body: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text("Personalisiere dir hier dein Profil!\nAus deinen angegebenen Körperdaten werden für dich automatisch tägliche Ziele berechnet.\nDu kannst deine Daten später alle noch anpassen.", style: Theme.of(context).textTheme.displayMedium, textAlign: TextAlign.center),
            ),
            profilePicture(),
            const SizedBox(height: 30),
            nameTextfield(),
            ageTextfield(),
            heightTextfield(),
            weightTextfield(),
            const SizedBox(height: 30),
            // activityWidget(),
            // const SizedBox(height: 40),
            goOnButton(context),
            const SizedBox(height: 100)
          ],
        ),
      ),
    );
  }

  Widget goOnButton(BuildContext context) {
    return SizedBox(
      height: 50,
      width: MediaQuery.of(context).size.width - 40,
      child: ElevatedButton(
        onPressed: _pushToNextPage,
          style: ElevatedButton.styleFrom(
              shape: const StadiumBorder()
          ),
          child: Text("Weiter", style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),)
      ),
    );
  }

  Widget profilePicture() {

    final primaryColor = Theme.of(context).colorScheme.primary;
    final backgroundColor = Theme.of(context).colorScheme.background;
    final containerColor = Theme.of(context).colorScheme.primaryContainer;
    final lightContainerColor = Theme.of(context).colorScheme.secondaryContainer;

    return Stack(
      children: [
        Container(
          height: 200,
          width: 200,
          margin: const EdgeInsets.only(top: 40),
          decoration: BoxDecoration(
              color: containerColor,
              shape: BoxShape.circle
          ),
          child: svgCode != "0"
              ? RandomAvatar(svgCode, height: 50, width: 50)
              : ClipOval(
            child: Icon(Icons.person, size: 150, color: lightContainerColor),
          ),
        ),
        Positioned(
          bottom: 0,
          right: 0,
          child: AnimationLimiter(
            child: AnimationConfiguration.staggeredList(
              position: 1,
              duration: const Duration(milliseconds: 200),
              child: ScaleAnimation(
                child: Container(
                  height: 50,
                  width: 50,
                  decoration: BoxDecoration(
                      color: backgroundColor,
                      shape: BoxShape.circle
                  ),
                  child: ZoomTapAnimation(
                      onTap: _refreshPicString,
                      child: Container(
                          margin: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                              color: primaryColor,
                              shape: BoxShape.circle
                          ),
                          child: const Icon(Icons.refresh)
                      )
                  ),
                ),
              ),
            ),
          ),
        )
      ],
    );
  }

  Widget nameTextfield() {
    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.only(left: 20, right: 10),
      decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(35)
      ),
      child: TextField(
        controller: _nameController,
        obscureText: false,
        enableSuggestions: false,
        autocorrect: false,
        style: Theme.of(context).textTheme.labelMedium,
        decoration: InputDecoration(
          hintText: "Name",
          hintStyle: Theme.of(context).textTheme.labelMedium,
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget ageTextfield() {
    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.only(left: 20, right: 10),
      decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(35)
      ),
      child: TextField(
        controller: _ageController,
        obscureText: false,
        enableSuggestions: false,
        autocorrect: false,
        style: Theme.of(context).textTheme.labelMedium,
        decoration: InputDecoration(
          hintText: "Alter",
          hintStyle: Theme.of(context).textTheme.labelMedium,
          border: InputBorder.none,
        ),
        keyboardType: TextInputType.number,
        inputFormatters: <TextInputFormatter>[
          FilteringTextInputFormatter.digitsOnly
        ],
      ),
    );
  }

  Widget heightTextfield() {
    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.only(left: 20, right: 10),
      decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(35)
      ),
      child: TextField(
        controller: _heightController,
        obscureText: false,
        enableSuggestions: false,
        autocorrect: false,
        style: Theme.of(context).textTheme.labelMedium,
        decoration: InputDecoration(
          hintText: "Größe in cm",
          hintStyle: Theme.of(context).textTheme.labelMedium,
          border: InputBorder.none,
        ),
        keyboardType: TextInputType.number,
        inputFormatters: <TextInputFormatter>[
          FilteringTextInputFormatter.digitsOnly
        ],
      ),
    );
  }

  Widget weightTextfield() {
    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.only(left: 20, right: 10),
      decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(35)
      ),
      child: TextField(
        controller: _weightController,
        obscureText: false,
        enableSuggestions: false,
        autocorrect: false,
        style: Theme.of(context).textTheme.labelMedium,
        decoration: InputDecoration(
          hintText: "Gewicht in kg",
          hintStyle: Theme.of(context).textTheme.labelMedium,
          border: InputBorder.none,
        ),
        keyboardType: TextInputType.number,
        inputFormatters: <TextInputFormatter>[
          FilteringTextInputFormatter.digitsOnly
        ],
      ),
    );
  }
}
