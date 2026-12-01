import 'package:flutter_svg/flutter_svg.dart';

import '../utils/images.dart';

class Pet {
  final String type;
  final String rarity;
  final String portraitMale;
  final String portraitFemale;
  final String bodyMale;
  final String bodyFemale;
  final String bodyHappyMale;
  final String bodyHappyFemale;

  Pet({
    required this.type,
    required this.rarity,
    required this.portraitMale,
    required this.portraitFemale,
    required this.bodyMale,
    required this.bodyFemale,
    required this.bodyHappyMale,
    required this.bodyHappyFemale,
  });
}

// List with Data about all Pets
List<Pet> petList = [
  Pet(
    type: "Pinguin",
    rarity: "Common",
    portraitMale: "assets/pets/penguin_portrait.svg",
    portraitFemale: "assets/pets/penguin_portrait_f.svg",
    bodyMale: "assets/pets/penguin_body.svg",
    bodyFemale: "assets/pets/penguin_body_f.svg",
    bodyHappyMale: "assets/pets/penguin_body_happy.svg",
    bodyHappyFemale: "assets/pets/penguin_body_happy_f.svg"
  ),
  Pet(
    type: "Bieber",
    rarity: "Common",
    portraitMale: "assets/pets/beaver_portrait.svg",
    portraitFemale: "assets/pets/beaver_portrait_f.svg",
    bodyMale: "assets/pets/beaver_body.svg",
    bodyFemale: "assets/pets/beaver_body_f.svg",
    bodyHappyMale: "assets/pets/beaver_body_happy.svg",
    bodyHappyFemale: "assets/pets/beaver_body_happy_f.svg"
  ),
  Pet(
    type: "Koala",
    rarity: "Common",
    portraitMale: "assets/pets/koala_portrait.svg",
    portraitFemale: "assets/pets/koala_portrait_f.svg",
    bodyMale: "assets/pets/koala_body.svg",
    bodyFemale: "assets/pets/koala_body_f.svg",
    bodyHappyMale: "assets/pets/koala_body_happy.svg",
    bodyHappyFemale: "assets/pets/koala_body_happy_f.svg"
  ),
  Pet(
    type: "Frosch",
    rarity: "Common",
    portraitMale: "assets/pets/frog_portrait.svg",
    portraitFemale: "assets/pets/frog_portrait_f.svg",
    bodyMale: "assets/pets/frog_body.svg",
    bodyFemale: "assets/pets/frog_body_f.svg",
    bodyHappyMale: "assets/pets/frog_body_happy.svg",
    bodyHappyFemale: "assets/pets/frog_body_happy_f.svg"
  ),
  Pet(
    type: "Schwein",
    rarity: "Common",
    portraitMale: "assets/pets/pig_portrait.svg",
    portraitFemale: "assets/pets/pig_portrait_f.svg",
    bodyMale: "assets/pets/pig_body.svg",
    bodyFemale: "assets/pets/pig_body_f.svg",
    bodyHappyMale: "assets/pets/pig_body_happy.svg",
    bodyHappyFemale: "assets/pets/pig_body_happy_f.svg"
  ),
];


class Accessory {
  final String name;
  final String type;
  final String imagePath;
  final SvgPicture icon;
  final int price;
  final String rarity;

  Accessory({
    required this.name,
    required this.type,
    required this.imagePath,
    required this.icon,
    required this.price,
    required this.rarity
  });
}

List<Accessory> hatList = [
  Accessory(name: "Militär-Helm", type: "hat", imagePath: "assets/accessories/hats/army_hat.svg", price: 50, rarity: "Common", icon: armyHat),
  Accessory(name: "Nikolaus-Mütze", type: "hat", imagePath: "assets/accessories/hats/christmas_hat.svg", price: 50, rarity: "Common", icon: christmasHat),
  Accessory(name: "Bauarbeiter-Helm", type: "hat", imagePath: "assets/accessories/hats/construction_hat.svg", price: 50, rarity: "Common", icon: constructionHat),
  Accessory(name: "Krone", type: "hat", imagePath: "assets/accessories/hats/crown_hat.svg", price: 100, rarity: "Rare", icon: crownHat),
  Accessory(name: "Heiligenschein", type: "hat", imagePath: "assets/accessories/hats/halo_hat.svg", price: 150, rarity: "Super Rare", icon: haloHat),
  Accessory(name: "Ananas", type: "hat", imagePath: "assets/accessories/hats/pineapple_hat.svg", price: 100, rarity: "Rare", icon: pineappleHat),
  Accessory(name: "Propeller-Hut", type: "hat", imagePath: "assets/accessories/hats/propeller_hat.svg", price: 100, rarity: "Rare", icon: propellerHat),
  Accessory(name: "Zylinder", type: "hat", imagePath: "assets/accessories/hats/zylinder_hat.svg", price: 50, rarity: "Common", icon: zylinderHat),
  Accessory(name: "Blume", type: "hat", imagePath: "assets/accessories/hats/flower_hat.svg", price: 50, rarity: "Common", icon: flowerHat),
];

List<Accessory> glassesList = [
  Accessory(name: "Sonnenbrille", type: "glasses", imagePath: "assets/accessories/glasses/sunglasses.svg", price: 50, rarity: "Common", icon: sunGlasses),
  Accessory(name: "Disco-Brille", type: "glasses", imagePath: "assets/accessories/glasses/disco_glasses.svg", price: 100, rarity: "Rare", icon: discoGlasses),
  Accessory(name: "Zukunfts-Brille", type: "glasses", imagePath: "assets/accessories/glasses/future_glasses.svg", price: 150, rarity: "Super Rare", icon: futureGlasses),
  Accessory(name: "Magische-Brille", type: "glasses", imagePath: "assets/accessories/glasses/round_glasses.svg", price: 50, rarity: "Common", icon: magicGlasses),
  Accessory(name: "VR-Brille", type: "glasses", imagePath: "assets/accessories/glasses/vr_glasses.svg", price: 100, rarity: "Rare", icon: vrGlasses),
  Accessory(name: "Blumen-Brille", type: "glasses", imagePath: "assets/accessories/glasses/flower_glasses.svg", price: 50, rarity: "Common", icon: flowerGlasses),
];

List<Accessory> chainList = [
  Accessory(name: "Dollar-Chain", type: "chain", imagePath: "assets/accessories/chains/dollar_chain.svg", price: 150, rarity: "Super Rare", icon: dollarChain),
  Accessory(name: "Fliege", type: "chain", imagePath: "assets/accessories/chains/bow_tie_chain.svg", price: 50, rarity: "Common", icon: bowTieChain),
  Accessory(name: "Krawatte", type: "chain", imagePath: "assets/accessories/chains/tie_chain.svg", price: 50, rarity: "Common", icon: tieChain),
  Accessory(name: "Perlen-Kette", type: "chain", imagePath: "assets/accessories/chains/pearl_chain.svg", price: 150, rarity: "Super Rare", icon: pearlChain),
  Accessory(name: "Lätzchen", type: "chain", imagePath: "assets/accessories/chains/bib_chain.svg", price: 100, rarity: "Rare", icon: bibChain),
  Accessory(name: "Schal", type: "chain", imagePath: "assets/accessories/chains/scarf_chain.svg", price: 50, rarity: "Common", icon: scarfChain),
];

List<String> exampleNames = [
  "Robin",
  "Dennis",
  "Julia",
  "Martina",
  "Jochen",
  "Stefan",
  "Jonas",
  "Katharina",
  "Adriaen"
];

// List with all Accessories in the app
List<Accessory> availableAccessoriesList = [
  Accessory(name: "Militär-Helm", type: "hat", imagePath: "assets/accessories/hats/army_hat.svg", price: 50, rarity: "Common", icon: armyHat),
  Accessory(name: "Nikolaus-Mütze", type: "hat", imagePath: "assets/accessories/hats/christmas_hat.svg", price: 50, rarity: "Common", icon: christmasHat),
  Accessory(name: "Bauarbeiter-Helm", type: "hat", imagePath: "assets/accessories/hats/construction_hat.svg", price: 50, rarity: "Common", icon: constructionHat),
  Accessory(name: "Krone", type: "hat", imagePath: "assets/accessories/hats/crown_hat.svg", price: 100, rarity: "Rare", icon: crownHat),
  Accessory(name: "Heiligenschein", type: "hat", imagePath: "assets/accessories/hats/halo_hat.svg", price: 150, rarity: "Super Rare", icon: haloHat),
  Accessory(name: "Ananas", type: "hat", imagePath: "assets/accessories/hats/pineapple_hat.svg", price: 100, rarity: "Rare", icon: pineappleHat),
  Accessory(name: "Propeller-Hut", type: "hat", imagePath: "assets/accessories/hats/propeller_hat.svg", price: 100, rarity: "Rare", icon: propellerHat),
  Accessory(name: "Zylinder", type: "hat", imagePath: "assets/accessories/hats/zylinder_hat.svg", price: 50, rarity: "Common", icon: zylinderHat),
  Accessory(name: "Blume", type: "hat", imagePath: "assets/accessories/hats/flower_hat.svg", price: 50, rarity: "Common", icon: flowerHat),

  Accessory(name: "Sonnenbrille", type: "glasses", imagePath: "assets/accessories/glasses/sunglasses.svg", price: 50, rarity: "Common", icon: sunGlasses),
  Accessory(name: "Disco-Brille", type: "glasses", imagePath: "assets/accessories/glasses/disco_glasses.svg", price: 100, rarity: "Rare", icon: discoGlasses),
  Accessory(name: "Zukunfts-Brille", type: "glasses", imagePath: "assets/accessories/glasses/future_glasses.svg", price: 150, rarity: "Super Rare", icon: futureGlasses),
  Accessory(name: "Magische-Brille", type: "glasses", imagePath: "assets/accessories/glasses/round_glasses.svg", price: 50, rarity: "Common", icon: magicGlasses),
  Accessory(name: "VR-Brille", type: "glasses", imagePath: "assets/accessories/glasses/vr_glasses.svg", price: 100, rarity: "Rare", icon: vrGlasses),
  Accessory(name: "Blumen-Brille", type: "glasses", imagePath: "assets/accessories/glasses/flower_glasses.svg", price: 50, rarity: "Common", icon: flowerGlasses),

  Accessory(name: "Dollar-Chain", type: "chain", imagePath: "assets/accessories/chains/dollar_chain.svg", price: 150, rarity: "Super Rare", icon: dollarChain),
  Accessory(name: "Krawatte", type: "chain", imagePath: "assets/accessories/chains/tie_chain.svg", price: 50, rarity: "Common", icon: tieChain),
  Accessory(name: "Fliege", type: "chain", imagePath: "assets/accessories/chains/bow_tie_chain.svg", price: 50, rarity: "Common", icon: bowTieChain),
  Accessory(name: "Perlen-Kette", type: "chain", imagePath: "assets/accessories/chains/pearl_chain.svg", price: 150, rarity: "Super Rare", icon: pearlChain),
  Accessory(name: "Lätzchen", type: "chain", imagePath: "assets/accessories/chains/bib_chain.svg", price: 100, rarity: "Rare", icon: bibChain),
  Accessory(name: "Schal", type: "chain", imagePath: "assets/accessories/chains/scarf_chain.svg", price: 50, rarity: "Common", icon: scarfChain),
];

class UserData {
  String email;
  String password;
  String svgCode;
  String name;
  int age;
  double height;
  double weight;
  int activityNiveau;

  UserData({
    required this.email,
    required this.password,
    required this.svgCode,
    required this.name,
    required this.age,
    required this.height,
    required this.weight,
    required this.activityNiveau
  });
}

// Default Settings - gets temporary filled, when user is created
UserData userData = UserData(
  email: "",
  password: "",
  svgCode: "",
  name: "",
  age: 0,
  height: 0,
  weight: 0,
  activityNiveau: 0
);