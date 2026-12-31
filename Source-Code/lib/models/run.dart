class Run {
  const Run({
    required this.id,
    required this.date,
    required this.distanceKm,
    required this.durationSeconds,
  });

  final String id;
  final DateTime date;
  final double distanceKm;
  final int durationSeconds;

  factory Run.fromJson(Map<String, dynamic> json) => Run(
        id: json['id'] as String,
        date: DateTime.parse(json['date'] as String),
        distanceKm: (json['distanceKm'] as num).toDouble(),
        durationSeconds: json['durationSeconds'] as int,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'distanceKm': distanceKm,
        'durationSeconds': durationSeconds,
      };
}
