class StepsField {
  static const String id = "_id";
  static const String date = "date";
  static const String steps = "steps";
}

class Steps {
  final int? id;
  final String date;
  final double steps;

  Steps({
    this.id,
    required this.date,
    required this.steps,
  });
}