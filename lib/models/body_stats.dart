class BodyStats {
  final DateTime date;
  final double? weight; // in kg
  final double? bodyFat; // percentage
  final double? chest; // in cm
  final double? waist;
  final double? hips;
  final double? bicepsLeft;
  final double? bicepsRight;
  final double? thighLeft;
  final double? thighRight;

  BodyStats({
    required this.date,
    this.weight,
    this.bodyFat,
    this.chest,
    this.waist,
    this.hips,
    this.bicepsLeft,
    this.bicepsRight,
    this.thighLeft,
    this.thighRight,
  });

  BodyStats copyWith({
    DateTime? date,
    double? weight,
    double? bodyFat,
    double? chest,
    double? waist,
    double? hips,
    double? bicepsLeft,
    double? bicepsRight,
    double? thighLeft,
    double? thighRight,
  }) {
    return BodyStats(
      date: date ?? this.date,
      weight: weight ?? this.weight,
      bodyFat: bodyFat ?? this.bodyFat,
      chest: chest ?? this.chest,
      waist: waist ?? this.waist,
      hips: hips ?? this.hips,
      bicepsLeft: bicepsLeft ?? this.bicepsLeft,
      bicepsRight: bicepsRight ?? this.bicepsRight,
      thighLeft: thighLeft ?? this.thighLeft,
      thighRight: thighRight ?? this.thighRight,
    );
  }

  factory BodyStats.fromJson(Map<String, dynamic> json) {
    return BodyStats(
      date: DateTime.parse(json['date']),
      weight: json['weight']?.toDouble(),
      bodyFat: json['bodyFat']?.toDouble(),
      chest: json['chest']?.toDouble(),
      waist: json['waist']?.toDouble(),
      hips: json['hips']?.toDouble(),
      bicepsLeft: json['bicepsLeft']?.toDouble(),
      bicepsRight: json['bicepsRight']?.toDouble(),
      thighLeft: json['thighLeft']?.toDouble(),
      thighRight: json['thighRight']?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'weight': weight,
      'bodyFat': bodyFat,
      'chest': chest,
      'waist': waist,
      'hips': hips,
      'bicepsLeft': bicepsLeft,
      'bicepsRight': bicepsRight,
      'thighLeft': thighLeft,
      'thighRight': thighRight,
    };
  }
}
