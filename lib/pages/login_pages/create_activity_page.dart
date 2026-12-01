import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:petrack/pages/login_pages/create_pet_page.dart';
import 'package:petrack/utils/images.dart';
import 'package:petrack/utils/texts.dart';

import '../../database/storage.dart';
import '../../utils/firebase/firebase_services.dart';
import '../../utils/themes.dart';
import '../TEMPORARY.dart';

class CreateActivityPage extends StatefulWidget {
  const CreateActivityPage({Key? key}) : super(key: key);

  @override
  State<CreateActivityPage> createState() => _CreateActivityPageState();
}

class _CreateActivityPageState extends State<CreateActivityPage> {

  final FirebaseService _firestoreService = FirebaseService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  int selectedIndex = 1;

  void register() async {

    userData.activityNiveau = selectedIndex;
    Navigator.push(context, MaterialPageRoute(builder: (context) => CreatePetPage()));

    // String email = userData.email;
    // String password = userData.password;
    // String svgCode = userData.svgCode;
    // String name = userData.name;
    // int age = userData.age;
    // double height = userData.height;
    // double weight = userData.weight;
    // int activityLevel = selectedIndex;
    //
    // User? user = await _authService.signUpWithEmailAndPassword(email, password);
    //
    // if(user != null) {
    //   print("user successfully created");
    //   _authService.saveUserData(
    //       email,
    //       svgCode,
    //       name,
    //       age,
    //       height,
    //       weight,
    //       activityLevel
    //   );
    //
    //   Navigator.push(context, MaterialPageRoute(builder: (context) => TEMPORARYPAGE()));
    // } else {
    //   print("ERROR");
    // }

    // _authService.saveUserData();



  }

  @override
  Widget build(BuildContext context) {

    final Color backgroundColor = Theme.of(context).colorScheme.background;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: backgroundColor,
        title: Text("Aktivitätsniveau", style: Theme.of(context).textTheme.titleMedium),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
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
          const SizedBox(height: 20),
          Builder(
              builder: (context) {
                if(selectedIndex == 1) {
                  return curtSittingAsset;
                } else if(selectedIndex == 2) {
                  return curtWalkingAsset;
                } else {
                  return curtRunningAsset;
                }
              }
          ),
          const Spacer(),
          // const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Builder(
                builder: (context) {
                  if(selectedIndex == 1) {
                    return Text(textMap["activity_messages"][0], style: Theme.of(context).textTheme.titleSmall, textAlign: TextAlign.center);
                  } else if(selectedIndex == 2) {
                    return Text(textMap["activity_messages"][1], style: Theme.of(context).textTheme.titleSmall, textAlign: TextAlign.center);
                  } else {
                    return Text(textMap["activity_messages"][2], style: Theme.of(context).textTheme.titleSmall, textAlign: TextAlign.center);
                  }
                }
            ),
          ),
          const SizedBox(height: 20),
          activityWidget(),
          const SizedBox(height: 20),
          goOnButton(context),
          const SizedBox(height: 100)
        ],
      ),
    );
  }

  Widget goOnButton(BuildContext context) {
    return SizedBox(
      height: 50,
      width: MediaQuery.of(context).size.width - 40,
      child: ElevatedButton(
          // onPressed: () {},
          onPressed: register,
          // onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CreateActivityPage())),
          style: ElevatedButton.styleFrom(
              shape: const StadiumBorder()
          ),
          child: Text("Weiter", style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),)
      ),
    );
  }

  Widget activityWidget() {

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          // Row(
          //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
          //   children: [
          //     Text("Aktivitätsniveau", style: Theme.of(context).textTheme.labelMedium),
          //     IconButton(
          //         onPressed: () {},
          //         splashRadius: 25,
          //         icon: Icon(Icons.info_outline_rounded, color: primary)
          //     )
          //   ],
          // ),
          // const SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              tapContainer(1),
              tapContainer(2),
              tapContainer(3),
            ],
          ),
        ],
      ),
    );
  }

  Widget tapContainer(int index) {

    final primary = Theme.of(context).colorScheme.primary;
    final containerColor = Theme.of(context).colorScheme.primaryContainer;

    return GestureDetector(
      onTap: () {
        if(index != selectedIndex) {
          setState(() {
            selectedIndex = index;
          });
        }
      },
      child: Container(
        height: MediaQuery.of(context).size.height * 0.08,
        width: MediaQuery.of(context).size.width * 0.25,
        alignment: Alignment.center,
        decoration: BoxDecoration(
            color: index == selectedIndex
                ? primary
                : containerColor,
            borderRadius: BorderRadius.circular(15)
        ),
        child: Text(index.toString(), style: Theme.of(context).textTheme.titleLarge),
      ),
    );
  }

}
