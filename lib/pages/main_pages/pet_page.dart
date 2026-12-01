import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_shake_animated/flutter_shake_animated.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:heart_overlay/heart_overlay.dart';
import 'package:hive/hive.dart';
// import 'package:petrack/database/storage.dart';
import 'package:petrack/utils/algorithms.dart';
import 'package:petrack/utils/firebase/firebase_services.dart';
import 'package:petrack/utils/images.dart';
import 'package:petrack/widgets/home_page/header/hunger_widget.dart';
import 'package:sliding_up_panel/sliding_up_panel.dart';
import 'package:zoom_tap_animation/zoom_tap_animation.dart';

import '../../utils/themes.dart';

class PetPage extends StatefulWidget {
  const PetPage({Key? key}) : super(key: key);

  @override
  State<PetPage> createState() => _PetPageState();
}

class _PetPageState extends State<PetPage> {
  // late String path = "assets/pets/3Dmodels/DuckWhite.gltf";

  Box userBox = Hive.box("userBox");
  final FirebaseService _firebaseService = FirebaseService();

  late final PanelController? _controller;
  late final TextEditingController _petNameController;
  final HeartOverlayController heartOverlayController = HeartOverlayController();
  bool emitHeart = true;

  late double dailyPetAmount;
  late bool isHealthFull;
  bool isPetHappy = false;

  bool showParticle = false;
  int particleIndex = 0;
  Offset particlePosition = const Offset(0, 0);

  late double health;

  late double money;

  late List<Map<String, dynamic>> hatInventory;
  late List<Map<String, dynamic>> glassesInventory;
  late List<Map<String, dynamic>> chainInventory;

  late int hatIndex;
  late int glassesIndex;
  late int chainIndex;

  late String selectedHatString;
  late String selectedGlassesString;
  late String selectedChainString;

  SvgPicture selectedFood = appleAsset;
  bool canEat = true;
  bool showFood = false;

  @override
  void initState() {
    super.initState();
    _controller = PanelController();
    _petNameController = TextEditingController(text: userBox.get("name"));

    money = double.parse(userBox.get("money").toString());

    Algorithms().hungerAlgorithm();

    health = double.parse(userBox.get("petHunger").toString());
    dailyPetAmount = double.parse(userBox.get("petDailyPetAmount").toString());

    isHealthFull = getHealth();

    selectedHatString = userBox.get("petHat")["imagePath"];
    selectedGlassesString = userBox.get("petGlasses")["imagePath"];
    selectedChainString = userBox.get("petChain")["imagePath"];

    hatInventory = [];
    glassesInventory = [];
    chainInventory = [];

    getInventory();

    hatIndex = getIndex("hat");
    glassesIndex = getIndex("glasses");
    chainIndex = getIndex("chain");

    _firebaseService.updateLastOpened(userBox.get("email"), DateTime.now().toString());
    userBox.put("lastOpened", DateTime.now().toString());
  }

  void getInventory() {
    for(int i = 0; i < userBox.get("inventoryData")["hat"].length; i++) {
      Map<String, dynamic> accessory = userBox.get("inventoryData")["hat"][i];
      hatInventory.add(accessory);
    }
    for(int i = 0; i < userBox.get("inventoryData")["glasses"].length; i++) {
      Map<String, dynamic> accessory = userBox.get("inventoryData")["glasses"][i];
      glassesInventory.add(accessory);
    }
    for(int i = 0; i < userBox.get("inventoryData")["chain"].length; i++) {
      Map<String, dynamic> accessory = userBox.get("inventoryData")["chain"][i];
      chainInventory.add(accessory);
    }
  }

  int getIndex(String type) {
    int index = -1;
    if(type == "hat") {
      if(userBox.get("petHat")["name"] != "") {
        for(int i = 0; i < hatInventory.length; i++) {
          if(hatInventory[i]["name"] == userBox.get("petHat")["name"]) {
            index = i;
          }
        }
      }
    } else if(type == "glasses") {
      if(userBox.get("petGlasses")["name"] != "") {
        for(int i = 0; i < glassesInventory.length; i++) {
          if(glassesInventory[i]["name"] == userBox.get("petGlasses")["name"]) {
            index = i;
          }
        }
      }
    } else if(type == "chain") {
      if(userBox.get("petChain")["name"] != "") {
        for(int i = 0; i < chainInventory.length; i++) {
          if(chainInventory[i]["name"] == userBox.get("petChain")["name"]) {
            index = i;
          }
        }
      }
    }

    return index;
  }

  void _openPanel() {
    HapticFeedback.mediumImpact();
    _controller!.open();
  }

  void _eat(SvgPicture food, double saturationAmount, double price) {

    HapticFeedback.lightImpact();

    if(money >= price) {
      if(canEat) {
        setState(() {
          money -= price;
          _firebaseService.updateMoney(userBox.get("email"), "remove", price);
          userBox.put("money", money);

          selectedFood = food;
          showFood = true;
          isPetHappy = true;
          canEat = false;
          // pet.lastPet = DateTime.now();
          // _firebaseService.updatePetLastPet(userBox.get("email"), DateTime.now().toString());
        });
        Future.delayed(const Duration(seconds: 2), () {
          setState(() {
            showFood = false;
            isPetHappy = false;
            canEat = true;
            Algorithms().petAlgorithm("feed", saturationAmount);
            health = userBox.get("petHunger");
          });
        });
      }
    } else {
      var snackBar = SnackBar(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
        content: Row(
          children: [
            const Icon(FontAwesomeIcons.faceSadTear, size: 20, color: Colors.white),
            const SizedBox(width: 10),
            Text("Du hast hierfür leider nicht genug Tracktaler.", style: Theme.of(context).textTheme.displayMedium?.copyWith(color: Colors.white)),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(10.0)),
        ),
        backgroundColor: primary,
        duration: const Duration(seconds: 6, milliseconds: 3, microseconds: 1),

      );
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(snackBar);
    }

    setState(() {
      isHealthFull = getHealth();
    });
  }

  bool getHealth() {
    if(userBox.get("petHunger") == 1.0) {
      return true;
    } else {
      return false;
    }
  }

  void _feedDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {

        final Color backgroundColor = Theme.of(context).colorScheme.background;
        final Color containerColor = Theme.of(context).colorScheme.primaryContainer;

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 200),
          child: AlertDialog(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20)
            ),
            backgroundColor: backgroundColor,
            title: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Halt Stop!"),
                Divider()
              ],
            ),
            content: Text("${userBox.get("petName")} ist volkommen satt. Du willst ihn doch nicht überfüttern, oder?"),
            actionsAlignment: MainAxisAlignment.center,
          ),
        );

      }
    );
  }

  void _openInfo() {

    HapticFeedback.mediumImpact();

    showDialog(
      context: context,
      builder: (BuildContext context) {

        final Color backgroundColor = Theme.of(context).colorScheme.background;
        final Color containerColor = Theme.of(context).colorScheme.primaryContainer;

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 250),
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20)
            ),
            backgroundColor: backgroundColor,
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Steckbrief"),
                SizedBox(
                  height: 30,
                  width: 30,
                  child: ClipOval(child: SvgPicture.asset(userBox.get("petPortraitAsset"))),
                )
              ],
            ),
            content: Column(
              children: [
                _contentRow("Name", userBox.get("petName")),
                Divider(color: containerColor),
                _contentRow("Typ", userBox.get("petType")),
                Divider(color: containerColor),
                _contentRow("Alter", Algorithms().getPetAge()),
                Divider(color: containerColor),
                _contentRow("Verfassung", Algorithms().getPetVerfassung()),
              ],
            ),
            actionsAlignment: MainAxisAlignment.center,
          ),
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {

    final Color backgroundColor = Theme.of(context).colorScheme.background;
    final Color containerColor = Theme.of(context).colorScheme.primaryContainer;
    final Color foregroundColor = Theme.of(context).colorScheme.onSurface;
    final Color primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Scaffold.of(context).openDrawer(),
          splashRadius: 25,
          icon: Icon(
            Icons.menu_rounded,
            color: primaryColor
          ),
        ),
        centerTitle: true,
        title: Text(userBox.get("petName"), style: Theme.of(context).textTheme.titleMedium),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20, bottom: 12, top: 12),
            child: Container(
              height: 10,
              width: 80,
              padding: const EdgeInsets.only(left: 10, right: 5),
              decoration: BoxDecoration(
                  color: containerColor,
                  borderRadius: BorderRadius.circular(15)
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(money.toStringAsFixed(0), style: Theme.of(context).textTheme.displayMedium),
                  const SizedBox(width: 5),
                  talerAsset
                ],
              ),
            ),
          ),
        ],
        backgroundColor: Theme.of(context).colorScheme.background,
        elevation: 0,
      ),
      body: SlidingUpPanel(
        controller: _controller,
        backdropEnabled: true,
        backdropOpacity: 0.0,
        minHeight: 0,   // 150
        maxHeight: 600,
        margin: const EdgeInsets.symmetric(horizontal: 10),
        // header: _largeHeadline(context),
        panel: _panel(context),
        body: Column(
          children: [

            const SizedBox(height: 20),

            HungerWidget(width: 340, height: 25, health: health),

            const SizedBox(height: 20),

            // const Spacer(),
            SizedBox(
              height: 600,
              width: 600,
              child: Stack(
                children: [
                  Positioned(
                    top: 0,
                    right: 0,
                    left: 0,
                    child: SizedBox(
                      height: 100,
                        child: HeartOverlay(
                          icon: const Icon(
                            Icons.favorite,
                            color: Colors.pinkAccent,
                            size: 40,
                          ),
                          enableGestures: false,
                          controller: heartOverlayController,
                          duration: const Duration(milliseconds: 800),
                          cacheExtent: 100,
                        )
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: AnimationLimiter(
                      child: AnimationConfiguration.staggeredList(
                        position: 1,
                        duration: const Duration(milliseconds: 375),
                        child: SlideAnimation(
                          verticalOffset: -500,
                          child: SizedBox(
                            height: 600,
                            width: 600,
                            child: GestureDetector(
                              onHorizontalDragUpdate: (details) async {
                                double iconSize = heartOverlayController.getSize() * 2;
                                double width = heartOverlayController.getWidth() ?? MediaQuery.of(context).size.width;

                                Offset position = details.globalPosition;
                                Offset offset = Offset(
                                  // DX
                                    (Random().nextDouble() * width).clamp(
                                      iconSize,
                                      width - iconSize,
                                    ),
                                    0
                                );

                                // Swiping in right direction
                                if (details.delta.dx > 0) {
                                  setState(() {
                                    isPetHappy = true;
                                  });

                                  if(emitHeart) {
                                    if(dailyPetAmount > 0) {
                                      Algorithms().petAlgorithm("pet", 0.01);
                                      dailyPetAmount -= 1;
                                      HapticFeedback.lightImpact();

                                      debugPrint("New Dialy-Amount: $dailyPetAmount");
                                    }
                                    heartOverlayController.showIcon(offset: offset);
                                    setState(() {
                                      emitHeart = false;
                                      health = double.parse(userBox.get("petHunger").toString());
                                    });
                                    await Future.delayed(const Duration(milliseconds: 300), () {
                                      setState(() {
                                        emitHeart = true;
                                      });
                                    });
                                  }

                                  if(particleIndex == 5) {
                                    setState(() {
                                      particlePosition = Offset(position.dx, position.dy-230);
                                      showParticle = true;
                                      particleIndex = 0;
                                    });
                                    Future.delayed(const Duration(milliseconds: 100), () {
                                      setState(() {
                                        showParticle = false;
                                      });
                                    });
                                  }
                                  particleIndex++;
                                }

                                // Swiping to left  direction
                                if (details.delta.dx < 0) {
                                  setState(() {
                                    isPetHappy = true;
                                  });

                                  if(emitHeart) {
                                    if(dailyPetAmount > 0) {
                                      Algorithms().petAlgorithm("pet", 0.01);
                                      dailyPetAmount -= 1;
                                      HapticFeedback.lightImpact();

                                      debugPrint("New Dialy-Amount: $dailyPetAmount");
                                    }
                                    heartOverlayController.showIcon(offset: offset);
                                    setState(() {
                                      emitHeart = false;
                                      health = double.parse(userBox.get("petHunger").toString());
                                    });
                                    await Future.delayed(const Duration(milliseconds: 300), () {
                                      setState(() {
                                        emitHeart = true;
                                      });
                                    });
                                  }

                                  if(particleIndex == 5) {
                                    setState(() {
                                      particlePosition = Offset(position.dx, position.dy-230);
                                      showParticle = true;
                                      particleIndex = 0;
                                    });
                                    Future.delayed(const Duration(milliseconds: 100), () {
                                      setState(() {
                                        showParticle = false;
                                      });
                                    });
                                  }
                                  particleIndex++;
                                }
                              },
                              onHorizontalDragEnd: (details) {
                                setState(() {
                                  isPetHappy = false;
                                  showParticle = false;

                                  _firebaseService.updateDailyPetAmount(userBox.get("email"), double.parse(dailyPetAmount.toString()));
                                  userBox.put("petDailyPetAmount", dailyPetAmount);
                                });
                              },
                              child: Stack(
                                children: [
                                  // PET
                                  isPetHappy
                                      ? SvgPicture.asset(userBox.get("petHappyBodyAsset"), height: 600, width: 600)
                                      : SvgPicture.asset(userBox.get("petBodyAsset"), height: 600, width: 600),

                                  // ACCESSORIES
                                  selectedHatString != ""
                                      ? Positioned(
                                      left: 0,
                                      right: 0,
                                      top: 0,
                                      child: SvgPicture.asset(selectedHatString, height: 150, width: 150,)
                                  )
                                      : const SizedBox(),

                                  selectedGlassesString != ""
                                      ? Positioned(
                                      left: 0,
                                      right: 0,
                                      top: 40,
                                      child: SvgPicture.asset(selectedGlassesString, height: 200, width: 200,)
                                  )
                                      : const SizedBox(),

                                  selectedChainString != ""
                                      ? Positioned(
                                      left: 0,
                                      right: 0,
                                      top: 20,
                                      child: SvgPicture.asset(selectedChainString, height: 300, width: 300,)
                                  )
                                      : const SizedBox(),
                                ],
                              ),
                            ),
                          )
                        ),
                      ),
                    ),
                  ),

                  // FOOD
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 120,
                    child: showFood
                      ? ShakeWidget(
                          shakeConstant: ShakeSlowConstant2(),
                          autoPlay: true,
                          enableWebMouseHover: true,
                          child: selectedFood,
                        )
                      : const SizedBox(),
                  ),

                  // PARTICLES
                  showParticle
                    ? Positioned(
                        left: particlePosition.dx,
                        top: particlePosition.dy,
                        child: Transform.rotate(
                          angle: Random().nextInt(361).toDouble(),
                          child: particleAsset,
                        ),
                      )
                    : const SizedBox()

                ],
              ),
            ),
            _buttonRow(context),
            const SizedBox(height: 160)
          ],
        ),
        borderRadius: BorderRadius.circular(30),
        color: foregroundColor,
      )
    );
  }

  Widget _panel(BuildContext context) {

    final Color backgroundColor = Theme.of(context).colorScheme.onSurface;

    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(30)
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              _largeHeadline(context),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Divider(
                  color: Theme.of(context).colorScheme.primaryContainer,
                ),
              ),
              const SizedBox(height: 10),
              _mediumHeadline(context, "Hüte", hatInventory),
              Container(
                height: 210,
                width: 500,
                margin: const EdgeInsets.only(top: 10, bottom: 10),
                child: hatInventory.isNotEmpty
                  ? ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        // const SizedBox(width: 15),
                        resetButton(context, "hats"),
                        ListView.builder(
                            physics: const NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            itemCount: hatInventory.length,
                            scrollDirection: Axis.horizontal,
                            itemBuilder: (context, index) {
                              // return singleWidget(context);
                              // return shopCard(context);
                              return hatWidget(context, index, hatInventory[index]["name"], hatInventory[index]["imagePath"]);
                            }
                          ),
                        const SizedBox(width: 20)
                      ],
                    )
                  : const Center(
                      child: Text("Noch keine Hüte vorhanden."),
                    ),
              ),
              const SizedBox(height: 10),
              _mediumHeadline(context, "Brillen", glassesInventory),
              Container(
                height: 210,
                width: 500,
                margin: const EdgeInsets.only(top: 10, bottom: 10),
                child: glassesInventory.isNotEmpty
                  ? ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        // const SizedBox(width: 15),
                        resetButton(context, "glasses"),
                        ListView.builder(
                            physics: const NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            itemCount: glassesInventory.length,
                            scrollDirection: Axis.horizontal,
                            itemBuilder: (context, index) {
                              // return singleWidget(context);
                              // return shopCard(context);
                              return glassesWidget(context, index, glassesInventory[index]["name"], glassesInventory[index]["imagePath"]);
                            }
                        ),
                        const SizedBox(width: 20)
                      ],
                    )
                  : const Center(
                      child: Text("Noch keine Brillen vorhanden."),
                    ),
              ),
              const SizedBox(height: 10),
              _mediumHeadline(context, "Ketten", chainInventory),
              Container(
                height: 210,
                width: 500,
                margin: const EdgeInsets.only(top: 10, bottom: 10),
                child: chainInventory.isNotEmpty
                  ? ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        // const SizedBox(width: 15),
                        resetButton(context, "chains"),
                        ListView.builder(
                            physics: const NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            itemCount: chainInventory.length,
                            scrollDirection: Axis.horizontal,
                            itemBuilder: (context, index) {
                              // return singleWidget(context);
                              // return shopCard(context);
                              return chainWidget(context, index, chainInventory[index]["name"], chainInventory[index]["imagePath"]);
                            }
                        ),
                        const SizedBox(width: 20)
                      ],
                    )
                  : const Center(
                      child: Text("Noch keine Ketten vorhanden."),
                ),
              ),
              const SizedBox(height: 20),
              resetAllButton(context),
              const SizedBox(height: 30)
            ],
          ),
        ),
      ),
    );
  }

  Widget resetButton(BuildContext context, String row) {

    final Color backgroundColor = Theme.of(context).colorScheme.background;
    final Color containerColor = Theme.of(context).colorScheme.primaryContainer;

    return ZoomTapAnimation(
      onTap: () {

        HapticFeedback.lightImpact();

        Map<String, dynamic> nullMap = {
          "name": "",
          "type": "",
          "imagePath": "",
          "price": "",
          "rarity": "",
        };

        setState(() {
          if (row == "hats") {
            hatIndex = -1;
            selectedHatString = "assets/icons/empty.svg";
            // pet.hat = null;

            _firebaseService.updateWearingAccessory(userBox.get("email"), "hat", nullMap);
            userBox.put("petHat", nullMap);
          } else if (row == "glasses") {
            glassesIndex = -1;
            selectedGlassesString = "assets/icons/empty.svg";
            // pet.glasses = null;

            _firebaseService.updateWearingAccessory(userBox.get("email"), "glasses", nullMap);
            userBox.put("petGlasses", nullMap);
          } else if (row == "chains") {
            chainIndex = -1;
            selectedChainString = "assets/icons/empty.svg";
            // pet.chain = null;

            _firebaseService.updateWearingAccessory(userBox.get("email"), "chains", nullMap);
            userBox.put("petChain", nullMap);
          }
        });
      },
      child: Container(
        height: 200,
        width: 200,
        margin: const EdgeInsets.only(top: 5, bottom: 5, left: 20),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(12),
            border: row == "hats"
              ? Border.all(
                  color: hatIndex == -1 ? Theme.of(context).colorScheme.primary : Colors.transparent,
                  width: 5
                )
              : row == "glasses"
                  ? Border.all(
                      color: glassesIndex == -1 ? Theme.of(context).colorScheme.primary : Colors.transparent,
                      width: 5
                    )
                  : Border.all(
                      color: chainIndex == -1 ? Theme.of(context).colorScheme.primary : Colors.transparent,
                      width: 5
                    ),
            boxShadow: [BoxShadow(
                offset: const Offset(0, 2),
                blurRadius: 3,
                color: Colors.black.withOpacity(0.1)
            )]
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.block_rounded, size: 140, color: containerColor),
          ],
        ),
      ),
    );
  }
  
  Widget resetAllButton(BuildContext context) {
    
    final Color backgroundColor = Theme.of(context).colorScheme.background;
    final Color containerColor = Theme.of(context).colorScheme.primaryContainer;
    
    return ZoomTapAnimation(
      onTap: () {

        HapticFeedback.lightImpact();

        Map<String, dynamic> nullMap = {
          "name": "",
          "type": "",
          "imagePath": "",
          "price": "",
          "rarity": "",
        };

        setState(() {
          hatIndex = -1;
          glassesIndex = -1;
          chainIndex = -1;
          selectedHatString = "assets/icons/empty.svg";
          selectedGlassesString = "assets/icons/empty.svg";
          selectedChainString = "assets/icons/empty.svg";

          // pet.hat = null;
          // pet.glasses = null;
          // pet.chain = null;

          _firebaseService.resetAllWearingAccessories(userBox.get("email"));

          userBox.put("petHat", nullMap);
          userBox.put("petGlasses", nullMap);
          userBox.put("petChain", nullMap);
        });
      },
      child: Container(
        height: 80,
        margin: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(20)
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.block_rounded, color: containerColor, size: 35),
            const SizedBox(width: 10),
            Text("Alle Gegenstände ablegen.", style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 20, color: containerColor))
          ],
        ),
      ),
    );
  }

  Widget hatWidget(BuildContext context, int index, String name, String picture) {

    final Color backgroundColor = Theme.of(context).colorScheme.primaryContainer;

    return ZoomTapAnimation(
      onTap: () {

        HapticFeedback.lightImpact();

        setState(() {
          hatIndex = index;
          selectedHatString = picture;
          print(hatInventory[index]["name"]);
          // pet.hat = hatInventory[index];

          _firebaseService.updateWearingAccessory(userBox.get("email"), "hat", hatInventory[index]);
          userBox.put("petHat", hatInventory[index]);
        });
      },
      child: Container(
        height: 200,
        width: 200,
        margin: const EdgeInsets.only(top: 5, bottom: 5, left: 20),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hatIndex == index ? Theme.of(context).colorScheme.primary : Colors.transparent,
            width: 5
          ),
          boxShadow: [BoxShadow(
              offset: const Offset(0, 2),
              blurRadius: 3,
              color: Colors.black.withOpacity(0.1)
          )]
        ),
        child: Column(
          children: [
            Text(
              name,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            // icon,
            Algorithms().getHatIcon(name),
            const Spacer(),
          ],
        ),
      ),
    );
  }

  Widget glassesWidget(BuildContext context, int index, String name, String picture) {

    final Color backgroundColor = Theme.of(context).colorScheme.primaryContainer;

    return ZoomTapAnimation(
      onTap: () {

        HapticFeedback.lightImpact();

        setState(() {
          glassesIndex = index;
          selectedGlassesString = picture;
          print(glassesInventory[index]["name"]);
          // pet.glasses = glassesInventory[index];

          _firebaseService.updateWearingAccessory(userBox.get("email"), "glasses", glassesInventory[index]);
          userBox.put("petGlasses", glassesInventory[index]);
        });
      },
      child: Container(
        height: 200,
        width: 200,
        margin: const EdgeInsets.only(top: 5, bottom: 5, left: 20),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: glassesIndex == index ? Theme.of(context).colorScheme.primary : Colors.transparent,
              width: 5
            ),
            boxShadow: [BoxShadow(
                offset: const Offset(0, 2),
                blurRadius: 3,
                color: Colors.black.withOpacity(0.1)
            )]
        ),
        child: Column(
          children: [
            Text(
              name,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            SvgPicture.asset(picture, height: 140, width: 140),
            const Spacer(),
          ],
        ),
      ),
    );
  }

  Widget chainWidget(BuildContext context, int index, String name, String picture) {

    final Color backgroundColor = Theme.of(context).colorScheme.primaryContainer;

    return ZoomTapAnimation(
      onTap: () {

        HapticFeedback.lightImpact();

        setState(() {
          chainIndex = index;
          selectedChainString = picture;
          print(chainInventory[index]["name"]);
          // pet.chain = chainInventory[index];

          _firebaseService.updateWearingAccessory(userBox.get("email"), "chain", chainInventory[index]);
          userBox.put("petChain", chainInventory[index]);
        });
      },
      child: Container(
        height: 200,
        width: 200,
        margin: const EdgeInsets.only(top: 5, bottom: 5, left: 20),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: chainIndex == index ? Theme.of(context).colorScheme.primary : Colors.transparent,
              width: 5
            ),
            boxShadow: [BoxShadow(
                offset: const Offset(0, 2),
                blurRadius: 3,
                color: Colors.black.withOpacity(0.1)
            )]
        ),
        child: Column(
          children: [
            Text(
              name,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            SvgPicture.asset(picture, height: 140, width: 140),
            const Spacer(),
          ],
        ),
      ),
    );
  }

  Widget _largeHeadline(BuildContext context) {
    return Center(
      child: Text(
        "Kleiderschrank",
        style: Theme.of(context).textTheme.titleMedium,
      ),
    );
  }

  Widget _mediumHeadline(BuildContext context, String title, List<Map<String, dynamic>> inverntory) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          inverntory.isNotEmpty
            ? inverntory.length == 1
                ? Text("${inverntory.length.toString()} Gegenstand", style: Theme.of(context).textTheme.labelMedium)
                : Text("${inverntory.length.toString()} Gegenstände", style: Theme.of(context).textTheme.labelMedium)
            : const SizedBox()
        ],
      ),
    );
  }
  
  Widget _contentRow(String title, String content) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: Theme.of(context).textTheme.labelMedium),
        Text(content, style: Theme.of(context).textTheme.labelMedium)
      ],
    );
  }

  Widget _buttonRow(BuildContext context) {

    Color backgroundColor = Theme.of(context).colorScheme.primaryContainer;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        SizedBox(
          height: 70,
          width: 70,
          child: SpeedDial(
            onOpen: () => HapticFeedback.mediumImpact(),
            onClose: () => HapticFeedback.mediumImpact(),
            heroTag: null,
            direction: SpeedDialDirection.up,
            backgroundColor: backgroundColor,
            overlayOpacity: 0.0,
            spaceBetweenChildren: 5,
            childPadding: const EdgeInsets.only(right: 15),
            childrenButtonSize: const Size(70,70),
            switchLabelPosition: true,
            children: [
              SpeedDialChild(
                onTap: isHealthFull
                  ? () => _feedDialog()
                  : () => _eat(appleAsset, 0.15, 10),
                backgroundColor: backgroundColor,
                labelWidget: Container(
                  height: 30,
                  width: 70,
                  padding: const EdgeInsets.only(left: 10, right: 5),
                  decoration: BoxDecoration(
                      color: backgroundColor,
                      borderRadius: BorderRadius.circular(15)
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(10.toString(), style: Theme.of(context).textTheme.displayMedium),
                      const SizedBox(width: 5),
                      talerAsset
                    ],
                  ),
                ),
                child: SizedBox(
                  height: 40,
                  width: 40,
                  child: appleAsset
                )
              ),
              SpeedDialChild(
                  onTap: isHealthFull
                    ? () => _feedDialog()
                    : () => _eat(fishAsset, 0.35, 20),
                  backgroundColor: backgroundColor,
                  labelWidget: Container(
                    height: 30,
                    width: 70,
                    padding: const EdgeInsets.only(left: 10, right: 5),
                    decoration: BoxDecoration(
                        color: backgroundColor,
                        borderRadius: BorderRadius.circular(15)
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(20.toString(), style: Theme.of(context).textTheme.displayMedium),
                        const SizedBox(width: 5),
                        talerAsset
                      ],
                    ),
                  ),
                  child: SizedBox(
                    height: 40,
                    width: 40,
                    child: fishAsset
                  )
              ),
              SpeedDialChild(
                  onTap: isHealthFull
                    ? () => _feedDialog()
                    : () => _eat(steakAsset, 0.5, 35),
                  backgroundColor: backgroundColor,
                  labelWidget: Container(
                    height: 30,
                    width: 70,
                    padding: const EdgeInsets.only(left: 10, right: 5),
                    decoration: BoxDecoration(
                        color: backgroundColor,
                        borderRadius: BorderRadius.circular(15)
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(35.toString(), style: Theme.of(context).textTheme.displayMedium),
                        const SizedBox(width: 5),
                        talerAsset
                      ],
                    ),
                  ),
                  child: SizedBox(
                    height: 40,
                    width: 40,
                    child: steakAsset
                  )
              ),
            ],
            // child: SvgPicture.asset(
            //   'assets/icons/carrot.svg',
            //   width: 30,
            //   height: 30,
            //   color: Theme.of(context).colorScheme.tertiary,
            // ),
            child: FaIcon(
              FontAwesomeIcons.carrot,
              size: 25,
              color: Theme.of(context).colorScheme.tertiary,
            ),
          ),
        ),
        SizedBox(
          height: 70,
          width: 70,
          child: FloatingActionButton(
            heroTag: null,
            onPressed: _openPanel,
            backgroundColor: backgroundColor,
            tooltip: "Öffne die Garderobe",
            child: SvgPicture.asset(
                'assets/icons/hanger.svg',
                height: 40,
                width: 40,
                color: Theme.of(context).colorScheme.tertiary
            ),
          ),
        ),
        SizedBox(
          height: 70,
          width: 70,
          child: FloatingActionButton(
            heroTag: false,
            onPressed: _openInfo,
            backgroundColor: backgroundColor,
            child: SvgPicture.asset(
                'assets/icons/information.svg',
                height: 40,
                width: 40,
                color: Theme.of(context).colorScheme.tertiary
            ),
          ),
        ),
      ],
    );
  }
}
