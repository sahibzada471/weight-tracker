class WeightEntry {
  final int? id;
  final double weight;
  final DateTime date;
  final String? note;
  final double? bodyFat;
  final double? muscleMass;
  final double? waist;
  final double? neck;

  WeightEntry({
    this.id,
    required this.weight,
    required this.date,
    this.note,
    this.bodyFat,
    this.muscleMass,
    this.waist,
    this.neck,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'weight': weight,
      'date': date.toIso8601String(),
      'note': note,
      'bodyFat': bodyFat,
      'muscleMass': muscleMass,
      'waist': waist,
      'neck': neck,
    };
  }

  factory WeightEntry.fromMap(Map<String, dynamic> map) {
    return WeightEntry(
      id: map['id'],
      weight: map['weight'],
      date: DateTime.parse(map['date']),
      note: map['note'],
      bodyFat: map['bodyFat'],
      muscleMass: map['muscleMass'],
      waist: map['waist'],
      neck: map['neck'],
    );
  }

  WeightEntry copyWith({
    int? id,
    double? weight,
    DateTime? date,
    String? note,
    double? bodyFat,
    double? muscleMass,
    double? waist,
    double? neck,
  }) {
    return WeightEntry(
      id: id ?? this.id,
      weight: weight ?? this.weight,
      date: date ?? this.date,
      note: note ?? this.note,
      bodyFat: bodyFat ?? this.bodyFat,
      muscleMass: muscleMass ?? this.muscleMass,
      waist: waist ?? this.waist,
      neck: neck ?? this.neck,
    );
  }
}
