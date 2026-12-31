class RunEntry {
  const RunEntry({
    required this.id,
    required this.date,
    required this.distanceKm,
    required this.durationSeconds,
  });

  final String id;
  final DateTime date;
  final double distanceKm;
  final int durationSeconds;

  double get paceSecondsPerKm => durationSeconds / distanceKm;

  factory RunEntry.fromJson(Map<String, dynamic> json) => RunEntry(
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

String formatPace(double secondsPerKm) {
  final totalSeconds = secondsPerKm.round();
  final minutes = totalSeconds ~/ 60;
  final seconds = totalSeconds % 60;
  return '$minutes:${seconds.toString().padLeft(2, '0')}';
}

String formatDuration(int totalSeconds) {
  final hours = totalSeconds ~/ 3600;
  final minutes = (totalSeconds % 3600) ~/ 60;
  final seconds = totalSeconds % 60;
  if (hours > 0) {
    return '$hours:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
  return '$minutes:${seconds.toString().padLeft(2, '0')}';
}
