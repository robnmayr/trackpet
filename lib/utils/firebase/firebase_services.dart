import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:petrack/database/storage.dart';

class FirebaseService {

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<User?> signUpWithEmailAndPassword(String email, String password) async {

    try {
      UserCredential credential = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      return credential.user;
    } catch (e) {
      print("an error occured: $e");
    }
    return null;

  }

  Future<User?> signInWithEmailAndPassword(String email, String password) async {

    try {
      UserCredential credential = await _auth.signInWithEmailAndPassword(email: email, password: password);
      return credential.user;
    } catch (e) {
      print("an error occured: $e");
    }
    return null;

  }

  void logOut(BuildContext context) {
    print("signig out...");
    FirebaseAuth.instance.signOut();
    // setState(() {
    //
    // });
    // Navigator.of(context).pop();
  }

  void saveUserData(String email, Map<String, dynamic> userMap, Map<String, dynamic> petMap) {
  // void saveUserData(String email, String svgCode, String name, int age, double height, double weight, int activityNiveau) {
    final data = <String, dynamic>{};

    final water = {
      "timestamp": [],
      "amount": [],
    };

    final steps = {
      "timestamp": [],
      "amount": [],
    };

    final inventory = {
      "hat": [],
      "glasses": [],
      "chain": [],
    };

    final user = <String, dynamic>{
      "svgCode": userMap["svgCode"],
      "name": userMap["name"],
      "age": userMap["age"],
      "height": userMap["height"],
      "weight": userMap["weight"],
      "activityNiveau": userMap["activityNiveau"],
      "money": 100,
      "lastOpened": userMap["lastOpened"],
    };

    final pet = {
      "name": petMap["name"],
      "type": petMap["type"],
      "birthDate": DateTime.now().toString(),
      "gender": petMap["gender"],
      "bodyAsset": petMap["bodyAsset"],
      "happyBodyAsset": petMap["happyBodyAsset"],
      "portraitAsset": petMap["portraitAsset"],
      "hunger": 1.0,
      "dailyPetAmount": 20,
      "lastPet": DateTime.now().toString(),
      "hat": {
        "name": "",
        "type": "",
        "imagePath": "",
        "price": "",
        "rarity": "",
      },
      "glasses": {
        "name": "",
        "type": "",
        "imagePath": "",
        "price": "",
        "rarity": "",
      },
      "chain": {
        "name": "",
        "type": "",
        "imagePath": "",
        "price": "",
        "rarity": "",
      },
    };

    final accessories = {
      "name": "",
      "type": "",
      "imagePath": "",
      "price": "",
      "rarity": "",
    };

    data["userData"] = user;
    data["petData"] = pet;
    data["waterData"] = water;
    data["stepData"] = steps;
    data["inventoryData"] = inventory;

    _firestore
        .collection("users")
        .doc(email)
        .set(data)
        .onError((e, _) => print("Error writing document: $e"));
  }

  void updateWaterData(String email, Map<String, dynamic> water) {

    dynamic data;

    Map<String, dynamic> currentMap = {
      "amount": [],
      "timestamp": []
    };

    _firestore
      .collection("users")
      .doc(email)
      .get().then<dynamic>((DocumentSnapshot snapshot) async {

        data = snapshot.data();
        currentMap = data["waterData"];

      }).then((_) {

        currentMap["amount"].add(water["amount"]);
        currentMap["timestamp"].add(water["timestamp"]);

      }).then((_) {

        _firestore
          .collection("users")
          .doc(email)
          .update({
            "waterData": currentMap
          });

      });
  }

  void addStepData(String email, Map<String, dynamic> steps) {

    dynamic data;

    Map<String, dynamic> currentMap = {
      "amount": [],
      "timestamp": []
    };

    _firestore
        .collection("users")
        .doc(email)
        .get().then<dynamic>((DocumentSnapshot snapshot) async {

      data = snapshot.data();
      currentMap = data["stepData"];

    }).then((_) {

      currentMap["amount"].add(steps["amount"]);
      currentMap["timestamp"].add(steps["timestamp"]);

    }).then((_) {

      _firestore
          .collection("users")
          .doc(email)
          .update({
        "stepData": currentMap
      });

    });
  }

  void updateStepData(String email, Map<String, dynamic> steps) {

    dynamic data;

    Map<String, dynamic> currentMap = {
      "amount": [],
      "timestamp": []
    };

    _firestore
        .collection("users")
        .doc(email)
        .get().then<dynamic>((DocumentSnapshot snapshot) async {

      data = snapshot.data();
      currentMap = data["stepData"];

    }).then((_) {

      currentMap["amount"].removeLast();
      currentMap["timestamp"].removeLast();

      currentMap["amount"].add(steps["amount"]);
      currentMap["timestamp"].add(steps["timestamp"]);

    }).then((_) {

      _firestore
          .collection("users")
          .doc(email)
          .update({
        "stepData": currentMap
      });

    });
  }

  void updateInventoryData(String email, Map<String, dynamic> newAccessory) {

    dynamic data;

    Map<String, dynamic> currentInventory = {
      "chain": [],
      "glasses": [],
      "hat": []
    };

    _firestore
      .collection("users")
      .doc(email)
      .get().then<dynamic>((DocumentSnapshot snapshot) async {

        data = snapshot.data();
        currentInventory = data["inventoryData"];

    }).then((_) {

      currentInventory[newAccessory["type"]].add(newAccessory);

    }).then((_) {

      _firestore
          .collection("users")
          .doc(email)
          .update({
        "inventoryData": currentInventory
      });

    });
  }

  void addMoreAccessories(String email, List<Map<String, dynamic>> accessoryList) {
    dynamic data;

    Map<String, dynamic> currentInventory = {
      "chain": [],
      "glasses": [],
      "hat": []
    };

    _firestore
        .collection("users")
        .doc(email)
        .get().then<dynamic>((DocumentSnapshot snapshot) async {

      data = snapshot.data();
      currentInventory = data["inventoryData"];

    }).then((_) {

      for(int i = 0; i < accessoryList.length; i++) {
        currentInventory[accessoryList[i]["type"]].add(accessoryList[i]);
      }

    }).then((_) {

      _firestore
          .collection("users")
          .doc(email)
          .update({
        "inventoryData": currentInventory
      });

    });
  }

  void deleteInventory(String email) {
    dynamic data;

    Map<String, dynamic> currentInventory = {
      "chain": [],
      "glasses": [],
      "hat": []
    };

    _firestore
        .collection("users")
        .doc(email)
        .get().then<dynamic>((DocumentSnapshot snapshot) async {

      data = snapshot.data();
      currentInventory = data["inventoryData"];

    }).then((_) {

      currentInventory["hat"].clear();
      currentInventory["glasses"].clear();
      currentInventory["chain"].clear();

    }).then((_) {

      _firestore
          .collection("users")
          .doc(email)
          .update({
        "inventoryData": currentInventory
      });

    });
  }

  void updateUserData(String email, Map<String, dynamic> newData) {
    dynamic data;

    dynamic userData;
    Map currentValue = {};

    _firestore
      .collection("users")
      .doc(email)
      .get().then<dynamic>((DocumentSnapshot snapshot) async {

        data = snapshot.data();
        userData = data["userData"];
        currentValue = userData;

      }).then((_) {

        // currentValue = value;
        // userData[type] = currentValue;

        currentValue["activityNiveau"] = newData["activityNiveau"];
        currentValue["name"] = newData["name"];
        currentValue["age"] = newData["age"];
        currentValue["height"] = newData["height"];
        currentValue["weight"] = newData["weight"];
        currentValue["svgCode"] = newData["svgCode"];

        userData = currentValue;

      }).then((_) {

        _firestore
          .collection("users")
          .doc(email)
          .update({
            "userData": userData
          });

      });
  }

  void updateLastOpened(String email, String newTime) {
    dynamic data;

    dynamic userData;
    Map currentValue = {};

    _firestore
        .collection("users")
        .doc(email)
        .get().then<dynamic>((DocumentSnapshot snapshot) async {

      data = snapshot.data();
      userData = data["userData"];
      currentValue = userData;

    }).then((_) {

      // currentValue = value;
      // userData[type] = currentValue;

      currentValue["lastOpened"] = newTime;

      userData = currentValue;

    }).then((_) {

      _firestore
          .collection("users")
          .doc(email)
          .update({
        "userData": userData
      });

    });
  }

  void updatePetData(String email, Map<String, dynamic> newData) {
    dynamic data;

    dynamic petData;
    Map currentValue = {};

    _firestore
      .collection("users")
      .doc(email)
      .get().then<dynamic>((DocumentSnapshot snapshot) async {

      data = snapshot.data();
      petData = data["petData"];
      currentValue = petData;

    }).then((_) {

      // currentValue = value;
      // userData[type] = currentValue;

      currentValue["name"] = newData["name"];
      currentValue["gender"] = newData["gender"];
      currentValue["type"] = newData["type"];
      currentValue["portraitAsset"] = newData["portraitAsset"];
      currentValue["bodyAsset"] = newData["bodyAsset"];
      currentValue["happyBodyAsset"] = newData["happyBodyAsset"];

      petData = petData;

    }).then((_) {

      _firestore
        .collection("users")
        .doc(email)
        .update({
          "petData": petData
        });

    });
  }

  void updatePetHunger(String email, double newHunger, String? newTime) {
    dynamic data;

    dynamic petData;
    Map currentValue = {};

    _firestore
      .collection("users")
      .doc(email)
      .get().then<dynamic>((DocumentSnapshot snapshot) async {

      data = snapshot.data();
      petData = data["petData"];
      currentValue = petData;

    }).then((_) {

      // currentValue = value;
      // userData[type] = currentValue;

      currentValue["hunger"] = newHunger;
      if(newTime != null) {
        currentValue["lastPet"] = newTime;
      }

      petData = petData;

    }).then((_) {

      _firestore
        .collection("users")
        .doc(email)
        .update({
          "petData": petData
        });

    });
  }

  // void updatePetLastPet(String email, String newTime) {
  //   dynamic data;
  //
  //   dynamic petData;
  //   Map currentValue = {};
  //
  //   _firestore
  //       .collection("users")
  //       .doc(email)
  //       .get().then<dynamic>((DocumentSnapshot snapshot) async {
  //
  //     data = snapshot.data();
  //     petData = data["petData"];
  //     currentValue = petData;
  //
  //   }).then((_) {
  //
  //     // currentValue = value;
  //     // userData[type] = currentValue;
  //
  //     currentValue["lastPet"] = newTime;
  //
  //     petData = petData;
  //
  //   }).then((_) {
  //
  //     _firestore
  //         .collection("users")
  //         .doc(email)
  //         .update({
  //       "petData": petData
  //     });
  //
  //   });
  // }

  void updateWearingAccessory(String email, String type, Map<String, dynamic>? newAccessory) {
    dynamic data;

    dynamic petData;
    Map currentValue = {};

    _firestore
        .collection("users")
        .doc(email)
        .get().then<dynamic>((DocumentSnapshot snapshot) async {

      data = snapshot.data();
      petData = data["petData"];
      currentValue = petData;

    }).then((_) {

      currentValue[type] = newAccessory;

      petData = petData;

    }).then((_) {

      _firestore
          .collection("users")
          .doc(email)
          .update({
        "petData": petData
      });

    });
  }

  void resetAllWearingAccessories(String email) {
    dynamic data;

    dynamic petData;
    Map currentValue = {};

    Map emptyAccessory = {
      "name": "",
      "type": "",
      "imagePath": "",
      "price": "",
      "rarity": "",
    };

    _firestore
        .collection("users")
        .doc(email)
        .get().then<dynamic>((DocumentSnapshot snapshot) async {

      data = snapshot.data();
      petData = data["petData"];
      currentValue = petData;

    }).then((_) {

      currentValue["hat"] = emptyAccessory;
      currentValue["glasses"] = emptyAccessory;
      currentValue["chain"] = emptyAccessory;

      petData = petData;

    }).then((_) {

      _firestore
          .collection("users")
          .doc(email)
          .update({
        "petData": petData
      });

    });
  }

  void updateMoney(String email, String action, double amount) {
    dynamic data;

    dynamic userData;
    Map currentValue = {};

    _firestore
        .collection("users")
        .doc(email)
        .get().then<dynamic>((DocumentSnapshot snapshot) async {

      data = snapshot.data();
      userData = data["userData"];
      currentValue = userData;

    }).then((_) {

      if(action == "remove") {
        currentValue["money"] -= amount;
      } else {
        currentValue["money"] += amount;
      }

      userData = currentValue;

    }).then((_) {

      _firestore
          .collection("users")
          .doc(email)
          .update({
        "userData": userData
      });

    });
  }

  void updateDailyPetAmount(String email, double newValue) {
    dynamic data;

    dynamic petData;
    double currentAmount = 0;

    _firestore
        .collection("users")
        .doc(email)
        .get().then<dynamic>((DocumentSnapshot snapshot) async {

      data = snapshot.data();
      petData = data["petData"];
      currentAmount = double.parse(petData["dailyPetAmount"].toString());

    }).then((_) {

      petData["dailyPetAmount"] = newValue;

    }).then((_) {

      _firestore
          .collection("users")
          .doc(email)
          .update({
        "petData": petData
      });

    });
  }

  Future<void> sendPasswordResetEmail(String email) async {

    try {

      await _auth.sendPasswordResetEmail(email: email).then((value) => {
        print("email sent")
      });


    } on FirebaseAuthException catch(e) {
      print("Error: $e");
    }

  }

}