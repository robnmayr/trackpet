class GraveyardField {
  static const String id = "_id";
  static const String type = "type";
  static const String name = "name";
  static const String gender = "gender";
  static const String age = "age";
  static const String birthDate = "birthDate";
  static const String deathDate = "deathDate";
}

class Graveyard {
  final int? id;
  final String type;
  final String name;
  final String gender;
  final String age;
  final String birthDate;
  final String deathDate;

  Graveyard({
    this.id,
    required this.type,
    required this.name,
    required this.gender,
    required this.age,
    required this.birthDate,
    required this.deathDate
  });
}