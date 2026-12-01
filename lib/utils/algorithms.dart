import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:health/health.dart';
import 'package:hive/hive.dart';
import 'package:petrack/utils/firebase/firebase_services.dart';

import '../database/storage.dart';
import 'notifi_service.dart';

class Algorithms {

  Box userBox = Hive.box("userBox");

  double hungerTime = 20;
  double hungerFactor = 0;

  double stepRewardFactor = 0.02;

  double baseSteps = 10000;

  double waterFactor = 0.03;      // 30 Milliliter

  HealthFactory health = HealthFactory();

  final FirebaseService _firebaseService = FirebaseService();

  void hungerAlgorithm() {
    debugPrint("------------------------");
    debugPrint("HUNGER: ${userBox.get("petHunger").toString()}");

    DateTime now = DateTime.now();
    DateTime lastPet = DateTime.parse(userBox.get("petLastPet"));

    Duration difference = now.difference(lastPet);

    debugPrint("");
    debugPrint("Last Pet (Feed / Pet): ${lastPet.toString()}");
    debugPrint("Now: ${now.toString()}");
    debugPrint("Difference: ${difference.inMinutes.toString()} (min)");
    debugPrint("");

    hungerFactor = (difference.inMinutes / hungerTime) * 1.5;

    debugPrint("Hunger-Factor: ${hungerFactor.toString()}");

    if(userBox.get("petHunger") - hungerFactor/100 < 0) {
      _firebaseService.updatePetHunger(userBox.get("email"), 0, null);
      userBox.put("petHunger", 0);
    } else {

      var newHungerValue = userBox.get("petHunger") - hungerFactor/100;

      _firebaseService.updatePetHunger(userBox.get("email"), newHungerValue, null);
      userBox.put("petHunger", newHungerValue);
    }

    debugPrint("new HUNGER: ${userBox.get("petHunger").toString()}");
    debugPrint("------------------------");
  }

  void petAlgorithm(String type, double amount) {

    String now = DateTime.now().toString();

    if (type == "pet") {
      if(userBox.get("petHunger") + amount > 1.0) {
        // pet.hunger = 1.0;

        _firebaseService.updatePetHunger(userBox.get("email"), 1.0, now);
        userBox.put("petHunger", 1.0);
        userBox.put("petLastPet", now);
      } else {
        // pet.hunger += amount;

        double newPetHunger = userBox.get("petHunger") + amount;

        _firebaseService.updatePetHunger(userBox.get("email"), newPetHunger, now);
        userBox.put("petHunger", newPetHunger);
        userBox.put("petLastPet", now);
      }
    } else if (type == "feed") {
      if(userBox.get("petHunger") + amount > 1.0) {
        // pet.hunger = 1.0;

        _firebaseService.updatePetHunger(userBox.get("email"), 1.0, now);
        userBox.put("petHunger", 1.0);
        userBox.put("petLastPet", now);
      } else {
        // pet.hunger += amount;

        double newPetHunger = userBox.get("petHunger") + amount;

        _firebaseService.updatePetHunger(userBox.get("email"), newPetHunger, now);
        userBox.put("petHunger", newPetHunger);
        userBox.put("petLastPet", now);
      }

      print(userBox.get("petHunger").toString());
    }
  }

  void resetDailyPetAmount() {

    DateTime now = DateTime.now();
    DateTime lastPet = DateTime.parse(userBox.get("petLastPet"));

    int difference = now.difference(lastPet).inDays;

    if(difference >= 1) {
      _firebaseService.updateDailyPetAmount(userBox.get("email"), 20);
      userBox.put("petDailyPetAmount", 20);
    }
  }

  Future<void> waterGoalAccomplished(double price) async {

    double currentMoney = userBox.get("money");
    double newMoney = userBox.get("money") + price;

    debugPrint("Water-Goal erfüllt");

    // update Money
    _firebaseService.updateMoney(userBox.get("email"), "add", newMoney);
    userBox.put("money", newMoney);

  }

  bool isWaterGoalAccomplished(double goal, double currentAmount) {
    DateTime now = DateTime.now();
    DateTime lastEntry = DateTime.parse(userBox.get("waterData")["timestamp"].last);

    int difference = now.difference(lastEntry).inDays;

    if(difference >= 1) {
      print("neuer tag, also false");
      return false;
    } else {

      if(currentAmount >= goal) {
        print("genug getrunken, alsoo true");
        return true;
      } else {
        print("nicht genug getrunken, also false");
        return false;
      }

    }

  }

  String getPetAge() {
    DateTime now = DateTime.now();
    DateTime birthDate = DateTime.parse(userBox.get("petBirthdate"));
    DateTime convertedBirthDate = DateTime(birthDate.year, birthDate.month, birthDate.day);
    DateTime convertedNowTime = DateTime(now.year, now.month, now.day);

    int differenceInDays = convertedNowTime.difference(convertedBirthDate).inDays;
    if(differenceInDays < 1) {
      return ">1 Tag";
    } else if(differenceInDays == 1) {
      return "1 Tag";
    } else {
      return "$differenceInDays Tage";
    }

  }

  String getPetVerfassung() {
    double hunger = userBox.get("petHunger");

    if(hunger <= 1.0 && hunger > 0.8) {
      return "Blühend";
    } else if(hunger <= 0.8 && hunger > 0.6) {
      return "Zufrieden";
    } else if(hunger <= 0.6 && hunger > 0.4) {
      return "Normal";
    } else if(hunger <= 0.4 && hunger > 0.2) {
      return "Beansprucht";
    } else {
      return "Kritisch";
    }
  }

  double getActivityNiveau() {
    if(userBox.get("activityNiveau") == 1) {
      return 0;
    } else if(userBox.get("activityNiveau") == 2) {
      return 0.3;
    } else {
      return 0.6;
    }
  }

  double waterAlgorithm() {
    // double waterGoal = user.weight * waterFactor + activityNiveau[2];
    double waterGoal = userBox.get("weight") * waterFactor + getActivityNiveau();
    debugPrint("Water-Goal: ${waterGoal.toStringAsFixed(1)}");

    return double.parse(waterGoal.toStringAsFixed(1));
  }

  Future<int?> getSteps() async {
    DateTime now = DateTime.now();
    DateTime midnight = DateTime(now.year, now.month, now.day);

    return await health.getTotalStepsInInterval(midnight, now);
  }

  double stepAlgorithm() {
    double stepGoal;
    List<double> activity = [0, 300, 600];

    stepGoal = 5000 + activity[userBox.get("activityNiveau") - 1];

    debugPrint("Step-Goal: ${stepGoal.toString()}");
    return stepGoal;
  }

  int calculateStepReward(int steps) {
    double reward = 0;

    reward = steps * stepRewardFactor;

    return reward.round();
  }

  bool firstTimeOpenedToday() {
    DateTime now = DateTime.now();
    DateTime lastOpened = DateTime.parse(userBox.get("lastOpened").toString());

    int difference = now.difference(lastOpened).inDays;

    if(difference >= 1) {
      print("ERSTES ÖFFNEN HEUTE");
      return true;
    } else {
      print("NICHT ERSTES ÖFFNEN HEUTE");
      return false;
    }
  }

  Future<void> getStepReward(int reward) async {

    double newMoney = userBox.get("money") + reward;

    _firebaseService.updateMoney(userBox.get("email"), "add", double.parse(reward.toString()));
    userBox.put("money", newMoney);


  }

  double stepToCaloriesAlgorithm(double steps) {
    double calories = 0;

    double weight = 70; // -> from database

    // average walking speed -> 100 steps per minute
    double speed = 100;

    // Duration in minutes
    double durationMin = steps / speed;

    // Duration in hours
    double durationHou = durationMin / 60;

    // Walking at a slow pace (2 mph or 3.2 km/h): 2-3 METs
    // Walking at a moderate pace (3-4 mph or 4.8-6.4 km/h): 3-5 METs
    double met = 3.5;

    // Calories Burned = (MET * weight in kilograms * duration in hours) / 200
    calories = (met * weight * durationHou) / 200;

    // print(calories);

    calories = steps * 0.04;

    return calories;
  }

  SvgPicture getHatIcon(String name) {
    for(int i = 0; i < hatList.length; i++) {
      if(name == hatList[i].name) {
        return hatList[i].icon;
      }
    }
    return SvgPicture.asset("");
  }

  bool isShopEmpty() {
    //TODO: Responsive ItemCount

    if(userBox.get("shopList") == null) {
      return true;
    } else {
      return false;
    }
  }

  List<Map<String, dynamic>> getShopItems() {

    Random random = Random();

    List<Map<String, dynamic>> returnListe = [];
    List<dynamic> itemsInInventory = [];
    List<dynamic> allItems = [];

    DateTime now = DateTime.now();
    DateTime lastOpened = DateTime.parse(userBox.get("lastOpened"));

    int difference = now.difference(lastOpened).inDays;

    int itemCount = 3;
    int itemIndex;

    print(difference);

    // check, if Shop was already updated today
    if(difference > 0 || isShopEmpty()) {

      debugPrint("Generate new Shop");
      debugPrint(isShopEmpty().toString());

      // build Inventory-List
      itemsInInventory.addAll(userBox.get("inventoryData")["hat"]);
      itemsInInventory.addAll(userBox.get("inventoryData")["glasses"]);
      itemsInInventory.addAll(userBox.get("inventoryData")["chain"]);

      allItems.addAll(availableAccessoriesList);

      print("---inventory---");
      for(int i = 0; i < itemsInInventory.length; i++) {
        print(itemsInInventory[i]["name"]);
      }
      print("");

      for(int i = 0; i < itemsInInventory.length; i++) {

        for(int j = 0; j < allItems.length; j++) {

          if(itemsInInventory[i]["name"] == allItems[j].name) {
            allItems.removeAt(j);
            continue;
          }

        }

      }

      print("---übrige items---");
      for(int i = 0; i < allItems.length; i++) {
        print(allItems[i].name);
      }
      print("");

      if(allItems.length >= itemCount) {
        itemIndex = 3;
      } else {
        itemIndex = allItems.length;
      }

      for(int i = 0; i < itemCount; i++) {

        int randomIndex = random.nextInt(allItems.length);

        Map<String, dynamic> map = {
          "name": allItems[randomIndex].name,
          "type": allItems[randomIndex].type,
          "imagePath": allItems[randomIndex].imagePath,
          "price": allItems[randomIndex].price,
          "rarity": allItems[randomIndex].rarity,
        };

        returnListe.add(map);

        allItems.removeAt(randomIndex);
      }

      print("---SHOP ANGEBOT---");
      for(int i = 0; i < returnListe.length; i++) {
        print(returnListe[i]["name"]);
      }
      print("");

      return returnListe;
    } else {

      for(int i = 0; i < userBox.get("shopList").length; i++) {

        Map<String, dynamic> map = {
          "name": userBox.get("shopList")[i]["name"],
          "type": userBox.get("shopList")[i]["type"],
          "imagePath": userBox.get("shopList")[i]["imagePath"],
          "price": userBox.get("shopList")[i]["price"],
          "rarity": userBox.get("shopList")[i]["rarity"],
        };

        returnListe.add(map);
      }

      print("---SHOP ANGEBOT---");
      for(int i = 0; i < returnListe.length; i++) {
        print(returnListe[i]["name"]);
      }
      print("");

      return returnListe;

    }
  }

  Future<void> buyShopItems(int index) async {

    int itemCount = 3;

    List<Map<String, dynamic>> shopListe = [];

    double currentMoney = double.parse(userBox.get("money").toString());

    Map<String, dynamic> newAccessory = {
      "name": userBox.get("shopList")[index]["name"],
      "type": userBox.get("shopList")[index]["type"],
      "imagePath": userBox.get("shopList")[index]["imagePath"],
      "price": userBox.get("shopList")[index]["price"],
      "rarity": userBox.get("shopList")[index]["rarity"],
    };

    debugPrint("GEKAUFT: ${userBox.get("shopList")[index]["name"]}");

    // update Money
    _firebaseService.updateMoney(userBox.get("email"), "remove", double.parse(userBox.get("shopList")[index]["price"].toString()));
    userBox.put("money", currentMoney - userBox.get("shopList")[index]["price"]);

    // add Item to Inventory (Firestore & Database)
    _firebaseService.updateInventoryData(userBox.get("email"), userBox.get("shopList")[index]);
    userBox.get("inventoryData")[newAccessory["type"]].add(newAccessory);

    // remove shop Item from Database
    userBox.get("shopList").removeAt(index);
  }

  void handleNotifications() {

    NotificationService().cancelNotifications();

    DateTime now = DateTime.now();
    DateTime sendTime = DateTime(now.year, now.month, now.day, 18);

    if(now.isBefore(sendTime)) {
      debugPrint("notification scheduled for $sendTime.");
      NotificationService().scheduleNotification(
          title: "Öffne Trackpet...",
          body: "...um deine Daten in die App zu übertragen!",
          scheduledNotificationDateTime: sendTime
      );
    } else {
      sendTime = sendTime.add(const Duration(days: 1));

      debugPrint("notification scheduled for $sendTime.");
      NotificationService().scheduleNotification(
          title: "Öffne Trackpet...",
          body: "...um deine Daten in die App zu übertragen!",
          scheduledNotificationDateTime: sendTime
      );
    }
  }

}