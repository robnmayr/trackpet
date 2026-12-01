import 'dart:math';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:petrack/database/storage.dart';
import 'package:petrack/utils/images.dart';
import 'package:zoom_tap_animation/zoom_tap_animation.dart';

import '../../main.dart';
import '../../utils/firebase/firebase_services.dart';
import '../../widgets/drawer.dart';
import '../TEMPORARY.dart';
import '../pagebuilder.dart';

class CreatePetPage extends StatefulWidget {
  const CreatePetPage({Key? key}) : super(key: key);

  @override
  State<CreatePetPage> createState() => _CreatePetPageState();
}

class _CreatePetPageState extends State<CreatePetPage> {

  /*
  name
  type
  birthDate
  rarity
  hunger
   */
  final key = GlobalKey<ScaffoldState>();
  
  final FirebaseService _firestoreService = FirebaseService();

  final TextEditingController _nameController = TextEditingController();

  final List<String> petList = [
    "Bieber",
    "Koala",
    "Pinguin",
    "Frosch",
    "Schwein",
  ];

  int selectedGender = 0;

  late String selectedPet;

  @override
  void initState() {
    updatePet();
    randomGender();
    super.initState();
  }

  void updatePet() {
    var rng = Random();
    setState(() {
      selectedPet = petList[rng.nextInt(petList.length)];
      print(selectedPet);
    });
  }

  void randomName() {
    var rng = Random();
    setState(() {
      _nameController.text = exampleNames[rng.nextInt(exampleNames.length)];
    });
  }

  void randomGender() {
    var rng = Random();
    setState(() {
      selectedGender = rng.nextInt(2);
    });
  }

  void changeGender() {
    setState(() {
      if(selectedGender == 0) {
        selectedGender = 1;
      } else {
        selectedGender = 0;
      }
    });
  }

  void register() async {

    // User - Data
    String email = userData.email;
    String password = userData.password;
    String svgCode = userData.svgCode;
    String name = userData.name;
    int age = userData.age;
    double height = userData.height;
    double weight = userData.weight;
    int activityNiveau = userData.activityNiveau;

    // Pet - Data
    String petName = _nameController.text.trim();
    String type = selectedPet;
    String gender = selectedGender == 0 ? "männlich" : "weiblich";
    String bodyAsset = getPetBody(type);
    String bodyHappyAsset = getPetHappyBody(type);
    String portraitAsset = getPetPortrait(type);


    Map<String, dynamic> userMap = {
      "svgCode": svgCode,
      "name": name,
      "age": age,
      "height": height,
      "weight": weight,
      "activityNiveau": activityNiveau,
      "lastOpened": DateTime.now().subtract(const Duration(days: 1)).toString(),
    };

    Map<String, dynamic> petMap = {
      "name": petName,
      "type": type,
      "gender": gender,
      "bodyAsset": bodyAsset,
      "happyBodyAsset": bodyHappyAsset,
      "portraitAsset": portraitAsset,
    };

    User? user = await _firestoreService.signUpWithEmailAndPassword(email, password);

    if(user != null) {
      print("user successfully created");
      _firestoreService.saveUserData(
        email,
        userMap,
        petMap
      );

      Navigator.push(context, MaterialPageRoute(builder: (context) => Builder(
        builder: (context) {
          return Scaffold(
            key: key,
            drawer: BetterDrawer(controller: controller),
            body: Row(
              children: [
                Expanded(
                  child: Center(
                    child: PageBuilder(
                      controller: controller,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      )));
    } else {
      print("ERROR");
    }

  }

  String getPetBody(String type) {
    if(selectedGender == 0) {
      if(type == "Bieber") {
        return "assets/pets/beaver_body.svg";
      } else if(type == "Pinguin") {
        return "assets/pets/penguin_body.svg";
      } else if(type == "Koala") {
        return "assets/pets/koala_body.svg";
      } else if(type == "Frosch") {
        return "assets/pets/frog_body.svg";
      } else {
        return "assets/pets/pig_body.svg";
      }
    } else {
      if(type == "Bieber") {
        return "assets/pets/beaver_body_f.svg";
      } else if(type == "Pinguin") {
        return "assets/pets/penguin_body_f.svg";
      } else if(type == "Koala") {
        return "assets/pets/koala_body_f.svg";
      } else if(type == "Frosch") {
        return "assets/pets/frog_body_f.svg";
      } else {
        return "assets/pets/pig_body_f.svg";
      }
    }
  }

  String getPetHappyBody(String type) {
    if(selectedGender == 0) {
      if(type == "Bieber") {
        return "assets/pets/beaver_body_happy.svg";
      } else if(type == "Pinguin") {
        return "assets/pets/penguin_body_happy.svg";
      } else if(type == "Koala") {
        return "assets/pets/koala_body_happy.svg";
      } else if(type == "Frosch") {
        return "assets/pets/frog_body_happy.svg";
      } else {
        return "assets/pets/pig_body_happy.svg";
      }
    } else {
      if(type == "Bieber") {
        return "assets/pets/beaver_body_happy_f.svg";
      } else if(type == "Pinguin") {
        return "assets/pets/penguin_body_happy_f.svg";
      } else if(type == "Koala") {
        return "assets/pets/koala_body_happy_f.svg";
      } else if(type == "Frosch") {
        return "assets/pets/frog_body_happy_f.svg";
      } else {
        return "assets/pets/pig_body_happy_f.svg";
      }
    }
  }

  String getPetPortrait(String type) {
    if(selectedGender == 0) {
      if(type == "Bieber") {
        return "assets/pets/beaver_portrait.svg";
      } else if(type == "Pinguin") {
        return "assets/pets/penguin_portrait.svg";
      } else if(type == "Koala") {
        return "assets/pets/koala_portrait.svg";
      } else if(type == "Frosch") {
        return "assets/pets/frog_portrait.svg";
      } else {
        return "assets/pets/pig_portrait.svg";
      }
    } else {
      if(type == "Bieber") {
        return "assets/pets/beaver_portrait_f.svg";
      } else if(type == "Pinguin") {
        return "assets/pets/penguin_portrait_f.svg";
      } else if(type == "Koala") {
        return "assets/pets/koala_portrait_f.svg";
      } else if(type == "Frosch") {
        return "assets/pets/frog_portrait_f.svg";
      } else {
        return "assets/pets/pig_portrait_f.svg";
      }
    }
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
          title: Text("Pet", style: Theme.of(context).textTheme.titleMedium),
          leading: IconButton(
            onPressed: () => Navigator.of(context).pop(),
            splashRadius: 25,
            icon: Icon(
                CupertinoIcons.back,
                color: Theme.of(context).colorScheme.primary
            ),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text("Erstelle dir hier deinen virtuellen Partner/in!\nKeine Sorge, auch ihn kannst du später noch anpassen.\nKümmere dich gut um ihn/sie, idem du an deiner Gesundheit arbeitest!", style: Theme.of(context).textTheme.displayMedium, textAlign: TextAlign.center),
              ),
              petPicture(),
              const SizedBox(height: 10),
              nameTextfield(),
              genderWidget(context),
              const SizedBox(height: 30),
              goOnButton(context),
              const SizedBox(height: 100)
            ],
          ),
        ),
      ),
    );
  }

  Widget goOnButton(BuildContext context) {
    return SizedBox(
      height: 50,
      width: MediaQuery.of(context).size.width - 40,
      child: ElevatedButton(
          onPressed: register,
          style: ElevatedButton.styleFrom(
              shape: const StadiumBorder()
          ),
          child: Text("Weiter", style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),)
      ),
    );
  }

  Widget petPicture() {

    final primaryColor = Theme.of(context).colorScheme.primary;
    final backgroundColor = Theme.of(context).colorScheme.background;
    final containerColor = Theme.of(context).colorScheme.primaryContainer;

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
          child: ClipOval(
            child: Builder(
              builder: (context) {
                if(selectedGender == 0) {
                  if(selectedPet == "Bieber") {
                    return beaverPortraitAsset;
                  } else if(selectedPet == "Pinguin") {
                    return penguinPortraitAsset;
                  } else if(selectedPet == "Koala") {
                    return koalaPortraitAsset;
                  } else if(selectedPet == "Frosch") {
                    return frogPortraitAsset;
                  } else {
                    return pigPortraitAsset;
                  }
                } else {
                  if(selectedPet == "Bieber") {
                    return beaverFemalePortraitAsset;
                  } else if(selectedPet == "Pinguin") {
                    return penguinFemalePortraitAsset;
                  } else if(selectedPet == "Koala") {
                    return koalaFemalePortraitAsset;
                  } else if(selectedPet == "Frosch") {
                    return frogFemalePortraitAsset;
                  } else {
                    return pigFemalePortraitAsset;
                  }
                }
              },
            ),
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
                      onTap: updatePet,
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
          suffixIcon: IconButton(
            onPressed: randomName,
            splashRadius: 20,
            icon: const Icon(FontAwesomeIcons.dice)
          ),
        ),
      ),
    );
  }

  Widget genderWidget(BuildContext context) {

    final Color backgroundColor = Theme.of(context).colorScheme.primaryContainer;
    final Color primary = Theme.of(context).colorScheme.primary;

    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(horizontal: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(25)
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: selectedGender != 0 ? changeGender : () {},
            child: Container(
              height: 40,
              width: 185,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selectedGender == 0 ? primary : backgroundColor,
                borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(25), topLeft: Radius.circular(25))
              ),
              child: Text("männlich", style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),),
            ),
          ),
          GestureDetector(
            onTap: selectedGender != 1 ? changeGender : () {},
            child: Container(
              height: 40,
              width: 185,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  color: selectedGender == 1 ? primary : backgroundColor,
                  borderRadius: const BorderRadius.only(bottomRight: Radius.circular(25), topRight: Radius.circular(25))
              ),
              child: Text("weiblich", style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),),
            ),
          ),
        ],
      ),
    );
  }
}
