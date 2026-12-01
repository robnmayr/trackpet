import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:draggable_home/draggable_home.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:flutter_svg/svg.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:hive/hive.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:petrack/utils/algorithms.dart';
import 'package:petrack/utils/firebase/firebase_services.dart';
import 'package:petrack/utils/notifi_service.dart';
import 'package:petrack/widgets/home_page/body/curt_widget.dart';
import 'package:petrack/widgets/home_page/body/pet_widget.dart';
import 'package:sidebarx/sidebarx.dart';
import 'package:zoom_tap_animation/zoom_tap_animation.dart';

import '../../main.dart';
import '../../utils/images.dart';
import '../../utils/themes.dart';
import '../../widgets/drawer.dart';
import '../../widgets/home_page/header/hunger_widget.dart';

class Homepage extends StatefulWidget {

  final SidebarXController controller;

  const Homepage({Key? key, required this.controller}) : super(key: key);

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {

  Box userBox = Hive.box("userBox");
  final FirebaseService _firebaseService = FirebaseService();
  final signedInUser = FirebaseAuth.instance.currentUser;

  dynamic firebaseData;   // data from firestore database

  late bool isLoading;   // data from firebase is loading?

  // double money = 100.0;
  late double money;

  double hunger = 1.0;

  late DateTime lastOpened;
  late bool firstTimeOpenedToday;

  // WATER-WIDGET ==================================

  TextEditingController controller = TextEditingController(text: "250");
  double _percentage = 0.0;

  int steps = 0;

  double waterAmount = 0.0;
  double waterGoal = 0.0;
  bool waterGoalAccomplished = false;

  double waterGoalPrice = 50;

  // ===============================================

  double stepGoalPrice = 0;

  @override
  void initState() {

    // FIRESTORE ----
    isLoading = true;
    loadingFirestore();
    getFirestoreData().then((value) => initVariables());
    // --------------

    super.initState();
  }

  void initVariables() {

    updateMoney();

    Algorithms().resetDailyPetAmount();

    userBox.put("firstOpenedToday", Algorithms().firstTimeOpenedToday());

    if(userBox.get("firstOpenedToday") && userBox.get("stepData")["timestamp"].isNotEmpty) {
      showStepRewardDialog();
    }

    setState(() {
      waterAmount = _getWaterAmount();
      waterGoal = Algorithms().waterAlgorithm();
    });

    hunger = double.parse(userBox.get("petHunger").toString());

    Algorithms().hungerAlgorithm();

    getSteps().then((value) => stepGoalPrice = double.parse(Algorithms().calculateStepReward(steps).toString()));

    _percentage = _getWaterPercentage();

    if(userBox.get("waterData")["amount"].isNotEmpty) {
      waterGoalAccomplished = Algorithms().isWaterGoalAccomplished(waterGoal, waterAmount);
    }

    userBox.put("shopList", Algorithms().getShopItems());

    _firebaseService.updateLastOpened(userBox.get("email"), DateTime.now().toString());
    userBox.put("lastOpened", DateTime.now().toString());

    Algorithms().handleNotifications();
  }

  void loadingFirestore() async {
    Future.delayed(const Duration(milliseconds: 400), () {
      setState(() {
        isLoading = false;
      });
    });
  }

  Future<dynamic> getFirestoreData() async {
    final DocumentReference document = FirebaseFirestore.instance.collection("users").doc(signedInUser?.email);

    await document.get().then<dynamic>((DocumentSnapshot snapshot) async {
      setState(() {
        firebaseData = snapshot.data();
      });
    });

    // store in Hive-DB
    userBox.put("email", signedInUser?.email);

    userBox.put("name", firebaseData["userData"]["name"]);
    userBox.put("age", firebaseData["userData"]["age"]);
    userBox.put("height", firebaseData["userData"]["height"]);
    userBox.put("weight", firebaseData["userData"]["weight"]);
    userBox.put("activityNiveau", firebaseData["userData"]["activityNiveau"]);
    userBox.put("svgCode", firebaseData["userData"]["svgCode"]);
    userBox.put("money", firebaseData["userData"]["money"]);
    userBox.put("lastOpened", firebaseData["userData"]["lastOpened"]);

    userBox.put("petName", firebaseData["petData"]["name"]);
    userBox.put("petType", firebaseData["petData"]["type"]);
    userBox.put("petGender", firebaseData["petData"]["gender"]);
    userBox.put("petBirthdate", firebaseData["petData"]["birthDate"]);
    userBox.put("petDailyPetAmount", firebaseData["petData"]["dailyPetAmount"]);
    userBox.put("petHunger", firebaseData["petData"]["hunger"]);
    userBox.put("petLastPet", firebaseData["petData"]["lastPet"]);
    userBox.put("petPortraitAsset", firebaseData["petData"]["portraitAsset"]);
    userBox.put("petHappyBodyAsset", firebaseData["petData"]["happyBodyAsset"]);
    userBox.put("petBodyAsset", firebaseData["petData"]["bodyAsset"]);

    userBox.put("petHat", firebaseData["petData"]["hat"]);
    userBox.put("petGlasses", firebaseData["petData"]["glasses"]);
    userBox.put("petChain", firebaseData["petData"]["chain"]);

    userBox.put("inventoryData", {
      "hat": firebaseData["inventoryData"]["hat"],
      "glasses": firebaseData["inventoryData"]["glasses"],
      "chain": firebaseData["inventoryData"]["chain"],
    });

    userBox.put("waterData", {
      "amount": firebaseData["waterData"]["amount"],
      "timestamp": firebaseData["waterData"]["timestamp"]
    });

    userBox.put("stepData", {
      "amount": firebaseData["stepData"]["amount"],
      "timestamp": firebaseData["stepData"]["timestamp"]
    });

    return true;
  }

  Future<void> getSteps() async {
    DateTime now = DateTime.now();
    DateTime midnight = DateTime(now.year, now.month, now.day);
    int? newSteps;
    int todaySteps;

    // Check, if it's first Entry
    if(userBox.get("stepData")["amount"].isNotEmpty) {
      debugPrint("not first Step-Entry");

      // get current Steps from Health-App with timestamp
      newSteps = await health.getTotalStepsInInterval(midnight, now.add(const Duration(minutes: 1)));

      DateTime newestEntryTime = DateTime.parse(userBox.get("stepData")["timestamp"].last);

      // decide wether update latest Entry or not
      if(DateUtils.isSameDay(now, newestEntryTime)) {
        if(userBox.get("stepData")["amount"].last < newSteps) {

          // update Entry
          Map<String, dynamic> newStepMap = {
            "amount": newSteps ?? 0,
            "timestamp": midnight.toString()
          };

          _firebaseService.updateStepData(userBox.get("email"), newStepMap);

          userBox.get("stepData")["amount"].removeLast;
          userBox.get("stepData")["timestamp"].removeLast;

          userBox.get("stepData")["amount"].add(newSteps ?? 0);
          userBox.get("stepData")["timestamp"].add(midnight.toString());

        }
      } else if(midnight.isAfter(DateTime.parse(userBox.get("stepData")["timestamp"].last))) {
        debugPrint("new Step-Entry");

        // new Day, new Entry
        Map<String, dynamic> newStepMap = {
          "amount": newSteps ?? 0,
          "timestamp": midnight.toString()
        };

        _firebaseService.addStepData(userBox.get("email"), newStepMap);

        userBox.get("stepData")["amount"].add(newSteps ?? 0);
        userBox.get("stepData")["timestamp"].add(midnight.toString());
      } else {
        debugPrint("ERROR: Steps (getSteps())");
      }

      setState(() => steps = userBox.get("stepData")["amount"].last);
    } else {
      // First Entry
      debugPrint("first Step-Entry");

      newSteps = await health.getTotalStepsInInterval(midnight, now.add(const Duration(minutes: 1)));

      Map<String, dynamic> newStepMap = {
        "amount": newSteps ?? 0,
        "timestamp": midnight.toString()
      };

      _firebaseService.addStepData(userBox.get("email"), newStepMap);

      userBox.get("stepData")["amount"].add(newSteps ?? 0);
      userBox.get("stepData")["timestamp"].add(midnight.toString());

      setState(() => steps = userBox.get("stepData")["amount"].last);
    }

    debugPrint("Fetched Data: steps = $steps");
  }

  void showStepRewardDialog() {

    DateTime now = DateTime.now();
    DateTime midnight = DateTime(now.year, now.month, now.day);
    DateTime lastEntry = DateTime.parse(userBox.get("stepData")["timestamp"].last.toString());

    int stepsYesterDay;

    if(lastEntry == midnight.subtract(const Duration(days: 1))) {
      stepsYesterDay = userBox.get("stepData")["amount"].last;
    } else {
      stepsYesterDay = 0;
    }

    print("STEPS YESTERDAY $stepsYesterDay");

    int reward = Algorithms().calculateStepReward(stepsYesterDay);
    bool stepsThere = stepsYesterDay > 0;
    String textWhenSteps = "Gestern bist du $stepsYesterDay Schritte gelaufen!\nHol dir jetzt deine Belohnung von $reward Tracktalern ab!";
    String textWhenNoSteps = "Gestern konnten leider keine Schritte in der App registriert werden.\nDenke daran jeden Tag die App zu öffnen, um deine Schritte von Apple-Health in Trackpet zu übertragen!";

    // TODO: show daily reward (steps)
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 145),
          child: AlertDialog(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20)
            ),
            backgroundColor: Theme.of(context).colorScheme.background,
            content: Column(
              children: [
                Text(
                    stepsThere ? "WOW!" : "Schade!",
                    style: Theme.of(context).textTheme.labelMedium!.copyWith(fontWeight: FontWeight.bold)
                ),
                const SizedBox(height: 10),
                Text(
                  stepsThere ? textWhenSteps : textWhenNoSteps,
                  style: Theme.of(context).textTheme.labelMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                !stepsThere ? sadPet : happyPet

              ],
            ),
            actions: [
              Center(
                child: SizedBox(
                  width: MediaQuery.of(context).size.width * 0.32,
                  child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();

                        if(stepsThere) {
                          Algorithms().getStepReward(reward).then((value) => updateMoney());
                        }
                      },
                      style: ElevatedButton.styleFrom(
                          shape: const StadiumBorder()
                      ),
                      child: Row(
                        children: [
                          Icon(stepsThere ? Icons.shopping_bag_rounded : Icons.close_rounded, color: Theme.of(context).colorScheme.tertiary),
                          const SizedBox(width: 10),
                          Text(stepsThere ? "Abholen" : "Schließen", style: Theme.of(context).textTheme.displayMedium),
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

  bool isWaterGoalAccomplished() {
    bool accomplished = false;

    if(_getWaterPercentage() >= 1.0) {
      setState(() {
        accomplished = true;
      });
      return true;
    }

    return accomplished;
  }

  void updateMoney() {
    setState(() {
      money = double.parse(userBox.get("money").toString());
    });
    debugPrint("!!! Money updated !!! $money");
  }

  // List<Accessory> updateShop() {
  //   List<Accessory> shop = [];
  //   Algorithms().generateShop();
  //   shop = shopList;
  //
  //   return shop;
  // }

  // WATER-WIDGET ==================================

  double _getWaterAmount() {
    double amount = 0;

    for(int i = 0; i < userBox.get("waterData")["amount"].length; i++) {

      DateTime timeStamp = DateTime.parse(userBox.get("waterData")["timestamp"][i]);
      DateTime now = DateTime.now();

      if(timeStamp.year == now.year && timeStamp.month == now.month && timeStamp.day == now.day) {
        amount += userBox.get("waterData")["amount"][i];
      }
    }

    print("amount: $amount");

    return amount / 1000;
  }

  double _getWaterPercentage() {
    double percentage = waterAmount / waterGoal;
    if(percentage > 1.0) {
      return 1;
    }
    return percentage;
  }

  void _decreaseAmount() async {
    HapticFeedback.lightImpact();
    if(double.parse(controller.text) >= 50) {
      setState(() {
        controller.text = (double.parse(controller.text) - 50).toStringAsFixed(0);
      });
    }
  }

  void _increaseAmount() {
    HapticFeedback.lightImpact();
    setState(() {
      controller.text = (double.parse(controller.text) + 50).toStringAsFixed(0);
    });
  }

  void _saveWaterAmount() {
    HapticFeedback.lightImpact();
    if(controller.text.isNotEmpty) {
      if(double.parse(controller.text) > 0) {

        String timestamp = DateTime.now().toString();
        double amount = double.parse(controller.text);

        // user.waterData["timestamp"]?.add(timestamp);
        // user.waterData["amount"]?.add(amount);

        _firebaseService.updateWaterData(userBox.get("email"), {"amount" : amount, "timestamp": timestamp});

        userBox.get("waterData")["amount"].add(amount);
        userBox.get("waterData")["timestamp"].add(timestamp);

        print("Saved Water-Data: 'timestamp': $timestamp ;; 'amount': $amount");
        _resetTextfield();

        setState(() {
          waterAmount = _getWaterAmount();
          _percentage = _getWaterPercentage();
        });

        print("waterData ${userBox.get("waterData")["amount"].length} - ${userBox.get("waterData")["amount"].toString()}");
        print(waterAmount);

        var snackBar = SnackBar(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
          content: Row(
            children: [
              const Icon(FontAwesomeIcons.bottleWater, size: 20, color: Colors.white),
              const SizedBox(width: 10),
              Text("Dein Eintrag wurde erfolgreich dokumentiert.", style: Theme.of(context).textTheme.displayMedium?.copyWith(color: Colors.white)),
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

        if(_percentage == 1.0) {
          setState(() async {
            if(!waterGoalAccomplished) {
              // double currentMoney = userBox.get("money");

              // _firebaseService.updateMoney(userBox.get("email"), "add", waterGoalPrice);
              // userBox.put("money", waterGoalPrice);

              // setState(() => money = currentMoney + waterGoalPrice);
              // getFirestoreData().then((value) => updateMoney());

              await Algorithms().waterGoalAccomplished(waterGoalPrice).then((value) {
                updateMoney();
                waterGoalAccomplished = true;
              });
            }
            waterGoalAccomplished = true;
          });
        }
      }
    } else {
      _resetTextfield();
    }

  }

  void _resetTextfield() {
    setState(() {
      controller.text = 250.toStringAsFixed(0);
    });
  }

  // ===============================================

  void buy(BuildContext context, int index) {

    HapticFeedback.lightImpact();

    String name = userBox.get("shopList")[index]["name"];

    var snackBar = SnackBar(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
      content: Row(
        children: [
          const Icon(FontAwesomeIcons.dollarSign, size: 20, color: Colors.white),
          const SizedBox(width: 10),
          Text("Du hast $name gekauft.", style: Theme.of(context).textTheme.displayMedium?.copyWith(color: Colors.white)),
        ],
      ),
      behavior: SnackBarBehavior.floating,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(10.0)),
      ),
      backgroundColor: primary,
      duration: const Duration(seconds: 6, milliseconds: 3, microseconds: 1)
    );

    showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20)
            ),
            backgroundColor: Theme.of(context).colorScheme.background,
            content: Text("Möchtest du das Accessoire '$name' wirklich kaufen?", style: Theme.of(context).textTheme.labelMedium),
            actions: [
              SizedBox(
                width: MediaQuery.of(context).size.width * 0.35,
                child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      shape: const StadiumBorder(),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.close_rounded, color: Theme.of(context).colorScheme.tertiary),
                        const SizedBox(width: 10),
                        Text("Abbrechen", style: Theme.of(context).textTheme.displayMedium),
                      ],
                    )
                ),
              ),
              SizedBox(
                width: MediaQuery.of(context).size.width * 0.3,
                child: ElevatedButton(
                    onPressed: () {
                      HapticFeedback.lightImpact();

                      // check, if can buy
                      if(userBox.get("money") >= userBox.get("shopList")[index]["price"]) {
                        // show Snackbar
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(snackBar);

                        // buy-Algorithm
                        Algorithms().buyShopItems(index).then((value) => updateMoney());
                      }

                      // close Dialog
                      Navigator.of(context).pop();
                    },
                    style: ElevatedButton.styleFrom(
                        shape: const StadiumBorder()
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.shopping_bag_rounded, color: Theme.of(context).colorScheme.tertiary),
                        const SizedBox(width: 10),
                        Text("Kaufen", style: Theme.of(context).textTheme.displayMedium),
                      ],
                    )
                ),
              ),
            ],
          );
        }
    );
  }

  // void buy(int index, String type) {
  //   Navigator.of(context).pop();
  //   if(user.money >= shop[index].price) {
  //     setState(() {
  //       user.money -= shop[index].price;
  //       updateMoney();
  //     });
  //     user.inventory[type]?.add(shop[index]);
  //
  //     var snackBar = SnackBar(
  //       padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
  //       content: Row(
  //         children: [
  //           const Icon(FontAwesomeIcons.dollarSign, size: 20, color: Colors.white),
  //           const SizedBox(width: 10),
  //           Text("Du hast ${shop[index].name} gekauft.", style: Theme.of(context).textTheme.displayMedium?.copyWith(color: Colors.white)),
  //         ],
  //       ),
  //       behavior: SnackBarBehavior.floating,
  //       shape: const RoundedRectangleBorder(
  //         borderRadius: BorderRadius.all(Radius.circular(10.0)),
  //       ),
  //       backgroundColor: primary,
  //       duration: const Duration(seconds: 6, milliseconds: 3, microseconds: 1),
  //
  //     );
  //     ScaffoldMessenger.of(context)
  //       ..hideCurrentSnackBar()
  //       ..showSnackBar(snackBar);
  //
  //     setState(() {
  //       shop.removeAt(index);
  //     });
  //   } else {
  //     var snackBar = SnackBar(
  //       padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
  //       content: Row(
  //         children: [
  //           const Icon(FontAwesomeIcons.faceSadTear, size: 20, color: Colors.white),
  //           const SizedBox(width: 10),
  //           Text("Du hast hierfür leider nicht genug Tracktaler.", style: Theme.of(context).textTheme.displayMedium?.copyWith(color: Colors.white)),
  //         ],
  //       ),
  //       behavior: SnackBarBehavior.floating,
  //       shape: const RoundedRectangleBorder(
  //         borderRadius: BorderRadius.all(Radius.circular(10.0)),
  //       ),
  //       backgroundColor: primary,
  //       duration: const Duration(seconds: 6, milliseconds: 3, microseconds: 1),
  //
  //     );
  //     ScaffoldMessenger.of(context)
  //       ..hideCurrentSnackBar()
  //       ..showSnackBar(snackBar);
  //   }
  // }

  @override
  Widget build(BuildContext context) {

    final Color highlightColor = Theme.of(context).colorScheme.primary;
    final Color appBarColor = Theme.of(context).colorScheme.background;
    final Color bodyBackgroundColor = Theme.of(context).colorScheme.onSurface;
    final Color headerBackgroundColor = Theme.of(context).colorScheme.background;
    final Color containerColor = Theme.of(context).colorScheme.primaryContainer;

    return FutureBuilder(
      future: getFirestoreData(),
      builder: (context, snapshot) {
        if(snapshot.hasData) {
          return Scaffold(
            backgroundColor: headerBackgroundColor,
            body: DraggableHome(
              headerExpandedHeight: 0.30,
              stretchMaxHeight: 0.31,
              alwaysShowLeadingAndAction: true,
              fullyStretchable: false,
              appBarColor: appBarColor,
              backgroundColor: Colors.transparent,
              title: Text("TRACKPET", style: Theme.of(context).textTheme.titleMedium),
              drawer: BetterDrawer(controller: widget.controller,),
              leading: IconButton(
                onPressed: () => Scaffold.of(context).openDrawer(),
                splashRadius: 25,
                icon: Icon(
                    Icons.menu_rounded,
                    color: highlightColor
                ),
              ),
              // actions: [
              //   Padding(
              //     padding: const EdgeInsets.only(right: 10),
              //     child: IconButton(
              //       // onPressed: () => Algorithms().generateShop(),
              //       onPressed: () {
              //
              //         // userBox.delete("inventoryData");
              //
              //         // NotificationService().pendingNotification(title: "Öffne Trackpet...",
              //         //   body: "...um deine Daten in die App zu übertragen!", scheduledNotificationDateTime: DateTime.now(),);
              //
              //         NotificationService().cancelNotifications();
              //
              //         // print("signig out...");
              //         // setState(() {
              //         //   FirebaseAuth.instance.signOut();
              //         // });
              //       },
              //       splashRadius: 25,
              //       icon: Icon(
              //           Icons.info_outline_rounded,
              //           color: highlightColor
              //       ),
              //     ),
              //   ),
              // ],
              headerWidget: !isLoading ? _header() : SizedBox(),
              body: !isLoading ? [
                AnimationLimiter(
                    child: AnimationConfiguration.staggeredList(
                      position: 1,
                      duration: const Duration(milliseconds: 375),
                      child: SlideAnimation(
                        horizontalOffset: 50,
                        child: FadeInAnimation(
                          child: Container(
                            padding: const EdgeInsets.only(top: 15),
                            decoration: BoxDecoration(
                                color: bodyBackgroundColor,
                                borderRadius: BorderRadius.circular(25)
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _headline("Deine Einträge"),
                                _waterWidget(context),
                                // WaterWidget(),
                                const SizedBox(height: 10),
                                _stepWidget(context),
                                const SizedBox(height: 10),
                                CURTWidget(controller: widget.controller),
                                const SizedBox(height: 10),
                                PetWidget(controller: widget.controller),
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    _headline("Einkaufsladen"),
                                    Container(
                                      height: 30,
                                      width: 80,
                                      margin: const EdgeInsets.only(right: 20),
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
                                  ],
                                ),
                                _shopWidget(context),
                                const SizedBox(height: 60)
                              ],
                            ),
                          ),
                        ),
                      ),
                    )
                ),
              ] : [],
            ),
          );
        } else {
          return Scaffold(
            backgroundColor: headerBackgroundColor,
            body: const Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

      }
    );
  }

  Widget _header() {
    final Color headerBackground = Theme.of(context).colorScheme.background;
    final Color headerContainer = Theme.of(context).colorScheme.primaryContainer;

    return Container(
      color: headerBackground,
      child: Container(
        margin: const EdgeInsets.only(top: 129, bottom: 30),
        // margin: const EdgeInsets.only(top: 0, bottom: 30),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  height: 100,
                  width: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: headerContainer,
                  ),
                  child: ClipOval(
                    child: SvgPicture.asset(userBox.get("petPortraitAsset")),
                  ),
                ),
                _petHeader(context)
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _displayWidget(headerContainer, "Alter:", Algorithms().getPetAge()),
                _displayWidget(headerContainer, "Geschlecht:", userBox.get("petGender")),
                _displayWidget(headerContainer, "Verfassung:", Algorithms().getPetVerfassung()),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _petHeader(BuildContext context) {

    final Color barBackgroundColor = Theme.of(context).colorScheme.primaryContainer;

    return Container(
      height: 100,
      width: 280,
      // color: Colors.red,
      child: Stack(
        children: [
          Positioned(
            left: 11,
            top: 0,
            child: Container(
              height: 35,
              width: 35,
              decoration: BoxDecoration(
                color: barBackgroundColor,
                shape: BoxShape.circle
              ),
              child: IconButton(
                onPressed: (){},
                color: Colors.white,
                icon: FaIcon(FontAwesomeIcons.carrot, size: 18,),
              ),
            ),
          ),
          Positioned(
            left: 60,
            bottom: 40,
            child: Container(
              height: 60,
              width: 135,
              alignment: Alignment.bottomLeft,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  // pet.name,
                  userBox.get("petName"),
                  style: Theme.of(context).textTheme.titleLarge,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
          Positioned(
            right: 0,
            bottom: 50,
            child: Container(
              height: 30,
              width: 80,
              padding: const EdgeInsets.only(left: 10, right: 5),
              decoration: BoxDecoration(
                  color: barBackgroundColor,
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
          Positioned(
              bottom: 0,
              child: HungerWidget(health: hunger)
          )
        ],
      ),
    );
  }

  Widget _headline(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium,
      ),
    );
  }

  Widget _waterWidget(BuildContext context) {
    final Color backgroundColor = Theme.of(context).colorScheme.primaryContainer;
    final Color primaryColor = Theme.of(context).colorScheme.primary;
    final Color textColor = Theme.of(context).colorScheme.tertiary;
    final Color lightContainerColor = Theme.of(context).colorScheme.secondaryContainer;

    return Container(
      height: 215,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Stack(
        children: [
          Positioned(
            bottom: 0,
            right: 0,
            left: 0,
            child: Container(
              height: 200,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: backgroundColor,
                  boxShadow: [BoxShadow(
                      offset: const Offset(0, 2),
                      blurRadius: 3,
                      color: Colors.black.withOpacity(0.1)
                  )]
              ),
              child: Row(
                children: [
                  SizedBox(
                    height: 160,
                    width: 160,
                    child: CircularPercentIndicator(
                      radius: 80,
                      lineWidth: 20,
                      percent: _percentage,
                      circularStrokeCap: CircularStrokeCap.round,
                      backgroundColor: Colors.black.withOpacity(0.1),
                      progressColor: primaryColor.withOpacity(0.8),
                      animation: true,
                      animateFromLastPercent: true,
                      center: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text("${(_percentage * 100).toStringAsFixed(0)}%", style: Theme.of(context).textTheme.displayMedium),
                          Text("${waterAmount.toStringAsFixed(1)} / ${waterGoal.toStringAsFixed(1)} l", style: Theme.of(context).textTheme.titleMedium, overflow: TextOverflow.ellipsis,),
                          Text("Tagesziel", style: Theme.of(context).textTheme.displayMedium),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Column(
                            children: [
                              Icon(FontAwesomeIcons.bottleWater, size: 30, color: textColor),
                              const SizedBox(height: 5)
                            ],
                          ),
                          Text("Wasser", style: Theme.of(context).textTheme.titleLarge)
                        ],
                      ),
                      // const SizedBox(height: 5),
                      // // const Spacer(),
                      // Container(
                      //   height: 1,
                      //   width: 180,
                      //   color: lightContainerColor,
                      // ),
                      // const SizedBox(height: 20),
                      SizedBox(
                        width: 180,
                        height: 65,
                        child: Stack(
                          children: [
                            Positioned(
                              child: Container(
                                height: 40,
                                width: 180,
                                padding: const EdgeInsets.only(top: 5),
                                alignment: Alignment.topCenter,
                                decoration: BoxDecoration(
                                    color: lightContainerColor,
                                    borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20))
                                ),
                                child: Text("getrunkene Menge", style: Theme.of(context).textTheme.labelMedium?.copyWith(fontSize: 15)),
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              child: Container(
                                width: 180,
                                height: 40,
                                padding: const EdgeInsets.symmetric(horizontal: 5),
                                decoration: BoxDecoration(
                                    color: lightContainerColor,
                                    borderRadius: BorderRadius.circular(20)
                                ),
                                child: Row(
                                  children: [
                                    ZoomTapAnimation(
                                      onTap: _decreaseAmount,
                                      child: Container(
                                          height: 30,
                                          width: 30,
                                          decoration: BoxDecoration(
                                              color: primaryColor,
                                              shape: BoxShape.circle
                                          ),
                                          child: const Icon(Icons.remove, color: Colors.white, size: 15,)
                                      ),
                                    ),
                                    Expanded(
                                        child: TextField(
                                          controller: controller,
                                          style: Theme.of(context).textTheme.displayMedium,
                                          textAlign: TextAlign.end,
                                          onSubmitted: (s) => _saveWaterAmount(),
                                          // onTapOutside: (p) => _resetTextfield(),
                                          decoration: const InputDecoration(
                                            border: InputBorder.none,
                                            contentPadding: EdgeInsets.only(left: 10, right: 10, bottom: 5),
                                            suffix: Text("ml"),
                                          ),
                                          keyboardType: TextInputType.number,
                                          inputFormatters: <TextInputFormatter>[
                                            FilteringTextInputFormatter.digitsOnly
                                          ],
                                        )
                                    ),
                                    ZoomTapAnimation(
                                      onTap: _increaseAmount,
                                      child: Container(
                                        height: 30,
                                        width: 30,
                                        decoration: BoxDecoration(
                                            color: primaryColor,
                                            // borderRadius: BorderRadius.circular(20)
                                            shape: BoxShape.circle
                                        ),
                                        child: const Icon(Icons.add, color: Colors.white, size: 15,),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 5),
                      ZoomTapAnimation(
                        onTap: _saveWaterAmount,
                        child: Container(
                          height: 40,
                          width: 180,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                              color: primaryColor,
                              borderRadius: BorderRadius.circular(30)
                          ),
                          child: const Text("Speichern", style: TextStyle(color: Colors.white),),
                          // child: OutlinedButton(
                          //   onPressed: _saveAmount,
                          //   style: ButtonStyle(
                          //     shape: MaterialStateProperty.all(RoundedRectangleBorder(borderRadius: BorderRadius.circular(30.0))),
                          //     overlayColor: MaterialStateColor.resolveWith((states) => Colors.white.withOpacity(0.3)),
                          //     // overlayColor: MaterialStateProperty.all(Colors.white),
                          //   ),
                          //   // child: Icon(Icons.check, color: Colors.white),
                          //   child: Text("Speichern", style: TextStyle(color: Colors.white),),
                          //
                          // ),
                        ),
                      )
                    ],
                  )
                ],
              ),
            ),
          ),
          Positioned(
            right: 0,
            child: Container(
              height: 30,
              width: 85,
              padding: const EdgeInsets.only(left: 10, right: 5),
              decoration: BoxDecoration(
                  color: lightContainerColor,
                  borderRadius: BorderRadius.circular(15)
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  !waterGoalAccomplished
                      ? Text("+ ${waterGoalPrice.toStringAsFixed(0)}", style: Theme.of(context).textTheme.displayMedium)
                      : const Icon(Icons.check),
                  const SizedBox(width: 5),
                  talerAsset
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepWidget(BuildContext context) {
    final Color backgroundColor = Theme.of(context).colorScheme.primaryContainer;
    final Color primaryColor = Theme.of(context).colorScheme.primary;
    final Color textColor = Theme.of(context).colorScheme.tertiary;
    final Color lightContainerColor = Theme.of(context).colorScheme.secondaryContainer;

    return Container(
      height: 215,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Stack(
        children: [
          Positioned(
            bottom: 0,
            right: 0,
            left: 0,
            child: Container(
              height: 200,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: backgroundColor,
                  boxShadow: [BoxShadow(
                      offset: const Offset(0, 2),
                      blurRadius: 3,
                      color: Colors.black.withOpacity(0.1)
                  )]
              ),
              child: Row(
                children: [
                  SizedBox(
                    height: 160,
                    width: 160,
                    child: CircularPercentIndicator(
                      radius: 80,
                      lineWidth: 20,
                      percent: 1.0,
                      circularStrokeCap: CircularStrokeCap.round,
                      backgroundColor: Colors.black.withOpacity(0.1),
                      progressColor: primaryColor.withOpacity(0.8),
                      animation: true,
                      animateFromLastPercent: true,
                      center: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(steps.toString(), style: Theme.of(context).textTheme.titleMedium, overflow: TextOverflow.ellipsis,),
                          Text("Schritte", style: Theme.of(context).textTheme.displayMedium,),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Symbols.steps, size: 30, color: textColor),
                          const SizedBox(width: 5),
                          Text("Schritte", style: Theme.of(context).textTheme.titleLarge)
                        ],
                      ),
                      const SizedBox(height: 10),
                      Container(
                        height: 100,
                        width: 180,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                        decoration: BoxDecoration(
                            color: lightContainerColor,
                            borderRadius: BorderRadius.circular(20)
                        ),
                        child: Column(
                          children: [
                            Text("verbrannte Kalorien", style: Theme.of(context).textTheme.labelMedium?.copyWith(fontSize: 15)),
                            Text("(geschätzt)", style: Theme.of(context).textTheme.labelMedium?.copyWith(fontSize: 15)),
                            const SizedBox(height: 5),
                            Text("${Algorithms().stepToCaloriesAlgorithm(double.parse(steps.toString())).toStringAsFixed(2)} cal", style: Theme.of(context).textTheme.titleMedium)
                          ],
                        ),
                      )
                    ],
                  )
                ],
              ),
            ),
          ),
          Positioned(
            right: 0,
            child: Container(
              height: 30,
              width: 85,
              padding: const EdgeInsets.only(left: 10, right: 5),
              decoration: BoxDecoration(
                  color: lightContainerColor,
                  borderRadius: BorderRadius.circular(15)
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // Text("+${120.toString()}", style: Theme.of(context).textTheme.displayMedium),
                  Text("+${stepGoalPrice.toStringAsFixed(0)}", style: Theme.of(context).textTheme.displayMedium),
                  const SizedBox(width: 5),
                  talerAsset
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _shopWidget(BuildContext context) {

    final Color backgroundColor = Theme.of(context).colorScheme.primaryContainer;
    final Color containerColor = Theme.of(context).colorScheme.secondaryContainer;

    return Container(
      height: 210,
      width: 500,
      margin: const EdgeInsets.only(top: 10, bottom: 10),
      child: userBox.get("shopList") != null && userBox.get("shopList").isNotEmpty ? ListView(
        scrollDirection: Axis.horizontal,
        children: [
          // const SizedBox(width: 15),
          ListView.builder(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: userBox.get("shopList").length,
              scrollDirection: Axis.horizontal,
              itemBuilder: (context, index) {
                return _shopTile(
                  context,
                  index,
                  userBox.get("shopList")[index]["name"],
                  userBox.get("shopList")[index]["imagePath"],
                  userBox.get("shopList")[index]["price"],
                  userBox.get("shopList")[index]["type"],
                );
              }
          ),
          const SizedBox(width: 20)
        ],
      ) : Center(
        child: Text(
          "Du hast bereits alle Accessoires gekauft.\nSchaue morgen wieder vorbei!",
          style: Theme.of(context).textTheme.displayMedium,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _shopTile(BuildContext context, int index, String name, String icon, int price, String type) {
    final Color backgroundColor = Theme.of(context).colorScheme.primaryContainer;
    final Color containerColor = Theme.of(context).colorScheme.secondaryContainer;

    return ZoomTapAnimation(
      onTap: () => buy(context, index),
      child: Container(
        height: 200,
        width: 200,
        margin: const EdgeInsets.only(top: 5, bottom: 5, left: 20),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(12),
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
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Divider(),
            ),
            SizedBox(
              height: 100,
              width: 100,
              child: SvgPicture.asset(icon, height: 150, width: 150),
            ),
            const Spacer(),
            Container(
              height: 30,
              width: 80,
              padding: const EdgeInsets.only(left: 10, right: 5),
              decoration: BoxDecoration(
                  color: containerColor,
                  borderRadius: BorderRadius.circular(15)
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(price.toString(), style: Theme.of(context).textTheme.displayMedium),
                  const SizedBox(width: 5),
                  talerAsset
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _displayWidget(Color headerContainer, String title, String content) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      height: 50,
      width: 120,
      decoration: BoxDecoration(
          color: headerContainer,
          borderRadius: BorderRadius.circular(12)
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.displaySmall),
          Text(content, style: Theme.of(context).textTheme.displayMedium)
        ],
      ),
    );
  }

  // @override
  // void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  //   super.debugFillProperties(properties);
  //   properties.add(DiagnosticsProperty<FirebaseService>('_authService', _firebaseService));
  // }
}

