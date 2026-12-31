class UserProfile {
  const UserProfile({
    required this.name,
    this.dateOfBirth,
    this.gender,
    this.weightKg,
    this.runnerType,
    this.experienceDuration,
    this.runFrequency,
    this.primaryGoal,
    this.usualLocation,
    this.injuries,
  });

  final String name;
  final DateTime? dateOfBirth;
  final String? gender;
  final double? weightKg;
  final String? runnerType;
  final String? experienceDuration;
  final String? runFrequency;
  final String? primaryGoal;
  final String? usualLocation;
  final String? injuries;

  int? ageAt({DateTime? today}) {
    final dob = dateOfBirth;
    if (dob == null) return null;
    final current = today ?? DateTime.now();
    var age = current.year - dob.year;
    if (current.month < dob.month ||
        (current.month == dob.month && current.day < dob.day)) {
      age--;
    }
    return age;
  }

  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  UserProfile copyWith({
    String? name,
    DateTime? dateOfBirth,
    String? gender,
    double? weightKg,
    String? runnerType,
    String? experienceDuration,
    String? runFrequency,
    String? primaryGoal,
    String? usualLocation,
    String? injuries,
  }) => UserProfile(
    name: name ?? this.name,
    dateOfBirth: dateOfBirth ?? this.dateOfBirth,
    gender: gender ?? this.gender,
    weightKg: weightKg ?? this.weightKg,
    runnerType: runnerType ?? this.runnerType,
    experienceDuration: experienceDuration ?? this.experienceDuration,
    runFrequency: runFrequency ?? this.runFrequency,
    primaryGoal: primaryGoal ?? this.primaryGoal,
    usualLocation: usualLocation ?? this.usualLocation,
    injuries: injuries ?? this.injuries,
  );

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    name: json['name'] as String,
    dateOfBirth: json['dateOfBirth'] == null
        ? null
        : DateTime.parse(json['dateOfBirth'] as String),
    gender: json['gender'] as String?,
    weightKg: (json['weightKg'] as num?)?.toDouble(),
    runnerType: json['runnerType'] as String?,
    experienceDuration: json['experienceDuration'] as String?,
    runFrequency: json['runFrequency'] as String?,
    primaryGoal: json['primaryGoal'] as String?,
    usualLocation: json['usualLocation'] as String?,
    injuries: json['injuries'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    if (dateOfBirth != null) 'dateOfBirth': dateOfBirth!.toIso8601String(),
    if (gender != null) 'gender': gender,
    if (weightKg != null) 'weightKg': weightKg,
    if (runnerType != null) 'runnerType': runnerType,
    if (experienceDuration != null) 'experienceDuration': experienceDuration,
    if (runFrequency != null) 'runFrequency': runFrequency,
    if (primaryGoal != null) 'primaryGoal': primaryGoal,
    if (usualLocation != null) 'usualLocation': usualLocation,
    if (injuries != null) 'injuries': injuries,
  };
}
