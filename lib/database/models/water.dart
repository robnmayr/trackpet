class WaterField {
  static const String id = "_id";
  static const String date = "date";
  static const String waterAmount = "waterAmount";
}

class Water {
  final int? id;
  final String date;
  final double waterAmount;

  Water({
    this.id,
    required this.date,
    required this.waterAmount,
  });
}