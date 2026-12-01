import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fluttermoji/fluttermojiCircleAvatar.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:hive/hive.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:petrack/database/storage.dart';
import 'package:petrack/main.dart';
import 'package:petrack/pages/main_pages/pet_page.dart';
import 'package:petrack/utils/algorithms.dart';
import 'package:petrack/utils/texts.dart';
import 'package:random_avatar/random_avatar.dart';
import 'package:zoom_tap_animation/zoom_tap_animation.dart';

import '../../utils/firebase/firebase_services.dart';
import '../../utils/themes.dart';
import 'customize_page.dart';

// import '../../database/storage.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({Key? key}) : super(key: key);

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {

  Box userBox = Hive.box("userBox");
  final FirebaseService _firestoreService = FirebaseService();

  late final TextEditingController _nameController;
  late final TextEditingController _ageController;
  late final TextEditingController _heightController;
  late final TextEditingController _weightController;

  late double waterGoal;
  late double stepGoal;

  bool _canEdit = false;

  late String svgCode;
  late int selectedActivityNiveau;

  // PET
  late final TextEditingController _petNameController;

  final List<String> petList = [
    "Bieber",
    "Koala",
    "Pinguin",
    "Frosch",
    "Schwein",
  ];

  int typeIndex = 0;

  late String petName;
  late int selectedGender;
  late String selectedType;
  late String portraitAsset;
  late String bodyAsset;
  late String happyBodyAsset;
  
  @override
  void initState() {
    // _nameController = TextEditingController(text: user.name);
    // _ageController = TextEditingController(text: user.age.toStringAsFixed(0));
    // _heightController = TextEditingController(text: user.height.toString());
    // _widthController = TextEditingController(text: user.weight.toString());
    _nameController = TextEditingController(text: userBox.get("name"));
    _ageController = TextEditingController(text: userBox.get("age").toStringAsFixed(0));
    _heightController = TextEditingController(text: userBox.get("height").toString());
    _weightController = TextEditingController(text: userBox.get("weight").toString());

    // svgCode = user.pictureCode;
    svgCode = userBox.get("svgCode");
    selectedActivityNiveau = userBox.get("activityNiveau");
    selectedType = userBox.get("petType");
    portraitAsset = userBox.get("petPortraitAsset");
    bodyAsset = userBox.get("petBodyAsset");
    happyBodyAsset = userBox.get("petHappyBodyAsset");

    getGoals();

    _petNameController = TextEditingController(text: userBox.get("petName"));
    selectedGender = userBox.get("petGender") == "männlich" ? 0 : 1;

    super.initState();
  }

  void _updatePetType() {

    HapticFeedback.lightImpact();

    setState(() {
      selectedType = petList[typeIndex];

      updatePetAssets(selectedGender);

      if(typeIndex == petList.length-1) {
        typeIndex = 0;
      } else {
        typeIndex++;
      }
    });
  }

  void updatePetAssets(int gender) {
    if(gender == 0) {
      if(selectedType == "Bieber") {
        portraitAsset = "assets/pets/beaver_portrait.svg";
        bodyAsset = "assets/pets/beaver_body.svg";
        happyBodyAsset = "assets/pets/beaver_body_happy.svg";
      } else if(selectedType == "Koala") {
        portraitAsset = "assets/pets/koala_portrait.svg";
        bodyAsset = "assets/pets/koala_body.svg";
        happyBodyAsset = "assets/pets/koala_body_happy.svg";
      } else if(selectedType == "Pinguin") {
        portraitAsset = "assets/pets/penguin_portrait.svg";
        bodyAsset = "assets/pets/penguin_body.svg";
        happyBodyAsset = "assets/pets/penguin_body_happy.svg";
      } else if(selectedType == "Frosch") {
        portraitAsset = "assets/pets/frog_portrait.svg";
        bodyAsset = "assets/pets/frog_body.svg";
        happyBodyAsset = "assets/pets/frog_body_happy.svg";
      } else {
        portraitAsset = "assets/pets/pig_portrait.svg";
        bodyAsset = "assets/pets/pig_body.svg";
        happyBodyAsset = "assets/pets/pig_body_happy.svg";
      }
    } else {
      if(selectedType == "Bieber") {
        portraitAsset = "assets/pets/beaver_portrait_f.svg";
        bodyAsset = "assets/pets/beaver_body_f.svg";
        happyBodyAsset = "assets/pets/beaver_body_happy_f.svg";
      } else if(selectedType == "Koala") {
        portraitAsset = "assets/pets/koala_portrait_f.svg";
        bodyAsset = "assets/pets/koala_body_f.svg";
        happyBodyAsset = "assets/pets/koala_body_happy_f.svg";
      } else if(selectedType == "Pinguin") {
        portraitAsset = "assets/pets/penguin_portrait_f.svg";
        bodyAsset = "assets/pets/penguin_body_f.svg";
        happyBodyAsset = "assets/pets/penguin_body_happy_f.svg";
      } else if(selectedType == "Frosch") {
        portraitAsset = "assets/pets/frog_portrait_f.svg";
        bodyAsset = "assets/pets/frog_body_f.svg";
        happyBodyAsset = "assets/pets/frog_body_happy_f.svg";
      } else {
        portraitAsset = "assets/pets/pig_portrait_f.svg";
        bodyAsset = "assets/pets/pig_body_f.svg";
        happyBodyAsset = "assets/pets/pig_body_happy_f.svg";
      }
    }
  }
  
  void _refreshPicString() {

    HapticFeedback.lightImpact();

    setState(() {
      svgCode = DateTime.now().toIso8601String();
      print(svgCode);
    });
  }

  void customizeAvatar() {
    Navigator.push(context, MaterialPageRoute(builder: (context) => const CustomizePage()));
  }

  void _refreshEditState() {

    HapticFeedback.lightImpact();

    if(_canEdit) {
      _saveData();
      getGoals();
      setState(() {
        _canEdit = !_canEdit;
      });
    } else {
      setState(() {
        _canEdit = !_canEdit;
      });
    }

  }

  void getGoals() {
    waterGoal = Algorithms().waterAlgorithm();
    stepGoal = Algorithms().stepAlgorithm();
  }

  void _updateData() {
    _nameController.text = userBox.get("name");
    _ageController.text = userBox.get("age").toStringAsFixed(0);
    _heightController.text = userBox.get("height").toString();
    _weightController.text = userBox.get("weight").toString();
    svgCode = userBox.get("svgCode");
    selectedActivityNiveau = userBox.get("activityNiveau");

    _petNameController.text = userBox.get("petName");
    selectedGender = userBox.get("petGender") == "männlich" ? 0 : 1;
    selectedType = userBox.get("petType");
    portraitAsset = userBox.get("petPortraitAsset");
    bodyAsset = userBox.get("petBodyAsset");
    happyBodyAsset = userBox.get("petHappyBodyAsset");
  }

  void _saveData() {
    // user.name = _nameController.text;
    Map<String, dynamic> newUserData = {
      "activityNiveau": selectedActivityNiveau,
      "name": _nameController.text.trim(),
      "age": double.parse(_ageController.text),
      "height": double.parse(_heightController.text),
      "weight": double.parse(_weightController.text),
      "svgCode": svgCode
    };

    _firestoreService.updateUserData(userBox.get("email"), newUserData);

    userBox.put("activityNiveau", selectedActivityNiveau);
    userBox.put("name", _nameController.text);
    userBox.put("age", double.parse(_ageController.text));
    userBox.put("height", double.parse(_heightController.text));
    userBox.put("weight", double.parse(_weightController.text));
    userBox.put("svgCode", svgCode);

    Map<String, dynamic> newPetData = {
      "name": _petNameController.text.trim(),
      "gender": selectedGender == 0 ? "männlich" : "weiblich",
      "type": selectedType,
      "portraitAsset": portraitAsset,
      "bodyAsset": bodyAsset,
      "happyBodyAsset": happyBodyAsset
    };

    _firestoreService.updatePetData(userBox.get("email"), newPetData);

    userBox.put("petName", _petNameController.text.trim());
    userBox.put("petGender", selectedGender == 0 ? "männlich" : "weiblich");
    userBox.put("petType", selectedType);
    userBox.put("petPortraitAsset", portraitAsset);
    userBox.put("petBodyAsset", bodyAsset);
    userBox.put("petHappyBodyAsset", bodyAsset);

    _updateData();
  }

  void changeGender() {

    HapticFeedback.lightImpact();

    setState(() {
      if(selectedGender == 0) {
        selectedGender = 1;
      } else {
        selectedGender = 0;
      }
      updatePetAssets(selectedGender);
    });
  }

  void openInfoDialog() {

    HapticFeedback.lightImpact();

    String text = "${textMap["activity_messages"][0]}\n${textMap["activity_messages"][1]}\n${textMap["activity_messages"][2]}";

    showDialog(
        context: context,
        builder: (BuildContext context) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 140),
            child: AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)
              ),
              backgroundColor: Theme.of(context).colorScheme.background,
              content: Column(
                children: [
                  Text(
                      "Aktivitätsniveau",
                      style: Theme.of(context).textTheme.labelMedium!.copyWith(fontWeight: FontWeight.bold)
                  ),
                  const SizedBox(height: 10),
                  Text(
                    text,
                    style: Theme.of(context).textTheme.labelMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                ],
              ),
              actions: [
                Center(
                  child: SizedBox(
                    width: MediaQuery.of(context).size.width * 0.32,
                    child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        style: ElevatedButton.styleFrom(
                            shape: const StadiumBorder()
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.close_rounded, color: Theme.of(context).colorScheme.tertiary),
                            const SizedBox(width: 10),
                            Text("Schließen", style: Theme.of(context).textTheme.displayMedium),
                          ],
                        )
                    ),
                  ),
                ),
              ],
            ),
          );
        }
    );
  }

  @override
  Widget build(BuildContext context) {

    final Color primaryColor = Theme.of(context).colorScheme.primary;
    final Color backgroundColor = Theme.of(context).colorScheme.background;
    final Color containerColor = Theme.of(context).colorScheme.primaryContainer;
    final Color lightContainerColor = Theme.of(context).colorScheme.secondaryContainer;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
            controller.selectIndex(0);
          },
          splashRadius: 25,
          color: primaryColor,
          icon: const Icon(CupertinoIcons.back),
        ),
        title: Text("Profil", style: Theme.of(context).textTheme.titleMedium),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: IconButton(
                onPressed: _refreshEditState,
                splashRadius: 25,
                color: primaryColor,
                icon: !_canEdit ? const Icon(Icons.edit_rounded) : const Icon(Icons.check_rounded)
            ),
          )
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Center(
              child: Stack(
                children: [
                  Container(
                    height: 200,
                    width: 200,
                    margin: const EdgeInsets.only(top: 40),
                    decoration: BoxDecoration(
                        color: containerColor,
                        shape: BoxShape.circle
                    ),
                    child:
                    // svgCode != "0"
                    //   ? RandomAvatar(svgCode, height: 50, width: 50)
                    //   : ClipOval(
                    //       child: Icon(Icons.person, size: 150, color: lightContainerColor),
                    //     ),
                    ClipOval(
                      child: FluttermojiCircleAvatar(
                        radius: 150,
                        backgroundColor: lightContainerColor,
                      ),
                    )
                  ),
                  _canEdit ? Positioned(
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
                              onTap: customizeAvatar,
                              child: Container(
                                margin: const EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                  color: primaryColor,
                                  shape: BoxShape.circle
                                ),
                                // child: const Icon(Icons.refresh)
                                child: const Icon(Icons.edit_rounded)
                              )
                            ),
                          ),
                        ),
                      ),
                    ),
                  ) : const SizedBox()
                ],
              )

            ),
            const SizedBox(height: 40),
            Row(
              children: [
                Container(
                  height: 50,
                  width: 270,
                  margin: const EdgeInsets.only(left: 20),
                  padding: const EdgeInsets.only(left: 0, right: 20),
                  decoration: BoxDecoration(
                      color: containerColor,
                      borderRadius: BorderRadius.circular(25)
                  ),
                  child: TextField(
                    controller: _nameController,
                    style: Theme.of(context).textTheme.labelMedium,
                    textAlign: TextAlign.end,
                    enabled: _canEdit,
                    decoration: InputDecoration(
                      hintText: "Name",
                      border: InputBorder.none,
                      prefixIcon: _canEdit ? const Icon(Icons.edit_rounded) : const SizedBox(),
                    ),
                  ),
                ),
                Container(
                  height: 50,
                  width: 110,
                  margin: const EdgeInsets.only(left: 10, right: 20),
                  padding: const EdgeInsets.only(left: 0, right: 20),
                  decoration: BoxDecoration(
                      color: containerColor,
                      borderRadius: BorderRadius.circular(25)
                  ),
                  child: TextField(
                    controller: _ageController,
                    style: Theme.of(context).textTheme.labelMedium,
                    textAlign: TextAlign.end,
                    enabled: _canEdit,
                    decoration: InputDecoration(
                      hintText: "Alter",
                      border: InputBorder.none,
                      prefixIcon: _canEdit ? const Icon(Icons.edit_rounded) : const SizedBox()
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.digitsOnly
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Container(
                  height: 50,
                  width: 190,
                  margin: const EdgeInsets.only(left: 20),
                  padding: const EdgeInsets.only(left: 0, right: 20),
                  decoration: BoxDecoration(
                      color: containerColor,
                      borderRadius: BorderRadius.circular(25)
                  ),
                  child: TextField(
                    controller: _heightController,
                    style: Theme.of(context).textTheme.labelMedium,
                    textAlign: TextAlign.end,
                    enabled: _canEdit,
                    decoration: InputDecoration(
                      hintText: "Größe",
                      border: InputBorder.none,
                      prefixIcon: _canEdit ? const Icon(Icons.edit_rounded) : const SizedBox(),
                      suffix: const Text("cm"),
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.digitsOnly
                    ],
                  ),
                ),
                Container(
                  height: 50,
                  width: 190,
                  margin: const EdgeInsets.only(left: 10, right: 20),
                  padding: const EdgeInsets.only(left: 0, right: 20),
                  decoration: BoxDecoration(
                      color: containerColor,
                      borderRadius: BorderRadius.circular(25)
                  ),
                  child: TextField(
                    controller: _weightController,
                    style: Theme.of(context).textTheme.labelMedium,
                    textAlign: TextAlign.end,
                    enabled: _canEdit,
                    decoration: InputDecoration(
                      hintText: "Gewicht",
                      border: InputBorder.none,
                      prefixIcon: _canEdit ? const Icon(Icons.edit_rounded) : const SizedBox(),
                      suffix: const Text("kg")
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.digitsOnly
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
            headline("Ziele"),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  _goalWidget(context, "Wasser", FontAwesomeIcons.bottleWater, waterGoal),
                  const SizedBox(width: 10),
                  _goalWidget(context, "Schritte", Symbols.steps, stepGoal)
                ],
              ),
            ),
            const SizedBox(height: 25),
            activityHeadline(),
            !_canEdit
              ? selectedActivityNiveauWidget()
              : activityWidget(),
            const SizedBox(height: 30),
            // _petWidget(context),
            headline("PET"),
            Row(
              children: [
                Stack(
                  children: [
                    Container(
                      height: 120,
                      width: 120,
                      margin: const EdgeInsets.only(left: 20, right: 5),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: containerColor
                      ),
                      child: ClipOval(
                        child: SvgPicture.asset(portraitAsset),
                      ),
                    ),
                    _canEdit ? Positioned(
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
                                  onTap: _updatePetType,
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
                    ) : const SizedBox()
                  ],
                ),
                Column(
                  children: [
                    Container(
                      height: 50,
                      width: MediaQuery.of(context).size.width - 170,
                      margin: const EdgeInsets.only(left: 5, right: 20),
                      padding: const EdgeInsets.only(left: 20, right: 0),
                      decoration: BoxDecoration(
                          color: containerColor,
                          borderRadius: BorderRadius.circular(25)
                      ),
                      child: TextField(
                        controller: _petNameController,
                        style: Theme.of(context).textTheme.labelMedium,
                        textAlign: TextAlign.start,
                        enabled: _canEdit,
                        decoration: InputDecoration(
                          hintText: "Name",
                          border: InputBorder.none,
                          suffixIcon: _canEdit ? const Icon(Icons.edit_rounded) : const SizedBox(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    genderWidget(context)
                  ],
                ),
              ],
            ),
            
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget headline(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const Spacer()
        ],
      ),
    );
  }

  Widget genderWidget(BuildContext context) {

    final Color backgroundColor = Theme.of(context).colorScheme.primaryContainer;
    final Color primary = Theme.of(context).colorScheme.primary;

    double width = MediaQuery.of(context).size.width - 170;
    print(width);

    return Container(
      height: 50,
      width: width,
      margin: EdgeInsets.only(left: 5, right: 20),
      padding: EdgeInsets.symmetric(horizontal: 5),
      decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(25)
      ),
      child: _canEdit ? Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: selectedGender != 0 ? changeGender : () {},
            child: Container(
              height: 40,
              width: width / 2 - 5,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  color: selectedGender == 0 ? primary : backgroundColor,
                  borderRadius: BorderRadius.only(bottomLeft: Radius.circular(25), topLeft: Radius.circular(25))
              ),
              child: Text("männlich", style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Colors.white),),
            ),
          ),
          GestureDetector(
            onTap: selectedGender != 1 ? changeGender : () {},
            child: Container(
              height: 40,
              width: width / 2 - 5,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  color: selectedGender == 1 ? primary : backgroundColor,
                  borderRadius: BorderRadius.only(bottomRight: Radius.circular(25), topRight: Radius.circular(25))
              ),
              child: Text("weiblich", style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Colors.white),),
            ),
          ),
        ],
      ) : Center(child: Text(userBox.get("petGender"), style: Theme.of(context).textTheme.labelMedium)),
    );
  }

  Widget _goalWidget(BuildContext context, String goal, IconData icon, double goalNumber) {

    final containerColor = Theme.of(context).colorScheme.primaryContainer;
    final textColor = Theme.of(context).colorScheme.tertiary;

    return Container(
      height: 150,
      width: 190,
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      decoration: BoxDecoration(
          color: containerColor,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [BoxShadow(
              offset: const Offset(0, 2),
              blurRadius: 3,
              color: Colors.black.withOpacity(0.1)
          )]
      ),
      child: Column(
        children: [
          Text("Dein empfohlenes tägliches $goal-Ziel:", style: Theme.of(context).textTheme.displayMedium),
          const Divider(),
          const Spacer(),
          Row(
            children: [
              // Icon(icon, size: 45, color: textColor),
              _canEdit
                ? Icon(Icons.edit_rounded, size: 45, color: textColor)
                : Icon(icon, size: 45, color: textColor),
              const SizedBox(width: 10),
              goal == "Wasser"
                ? Text("${goalNumber.toStringAsFixed(1)} l", style: Theme.of(context).textTheme.titleLarge)
                : Text(goalNumber.toStringAsFixed(0), style: Theme.of(context).textTheme.titleLarge),
            ],
          ),
          const Spacer()
        ],
      ),
    );
  }

  Widget individualGoal() {
    return Container();
  }

  Widget activityWidget() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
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
        if(index != selectedActivityNiveau) {
          setState(() {
            selectedActivityNiveau = index;
          });
        }
      },
      child: Container(
        height: MediaQuery.of(context).size.height * 0.08,
        width: MediaQuery.of(context).size.width * 0.25,
        alignment: Alignment.center,
        decoration: BoxDecoration(
            color: index == selectedActivityNiveau
                ? primary
                : containerColor,
            borderRadius: BorderRadius.circular(15)
        ),
        child: Text(
            index.toString(),
            style: Theme.of(context).textTheme.titleLarge
        ),
      ),
    );
  }

  Widget activityHeadline() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text("Aktivitätsniveau", style: Theme.of(context).textTheme.titleMedium),
          IconButton(
            onPressed: openInfoDialog,
            splashRadius: 25,
            icon: Icon(Icons.info_outline_rounded, color: primary)
          )
        ],
      ),
    );
  }

  Widget selectedActivityNiveauWidget() {

    final containerColor = Theme.of(context).colorScheme.primaryContainer;

    return Column(
      children: [
        Container(
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.of(context).size.height * 0.08,
          margin: const EdgeInsets.symmetric(horizontal: 20),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: containerColor,
            borderRadius: BorderRadius.circular(15)
          ),
          child: Builder(
            builder: (context) {
              if(selectedActivityNiveau == 1) {
                // return Text("1", style: Theme.of(context).textTheme.titleLarge);
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Aktivitätsniveau:", style: Theme.of(context).textTheme.labelMedium),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: VerticalDivider(),
                      ),
                      Text("1", style: Theme.of(context).textTheme.titleLarge)
                    ],
                  ),
                );
              } else if(selectedActivityNiveau == 2) {
                return Text("2", style: Theme.of(context).textTheme.titleLarge);
              } else {
                return Text("3", style: Theme.of(context).textTheme.titleLarge);
              }
            },
          )
        ),
      ],
    );
  }

}

