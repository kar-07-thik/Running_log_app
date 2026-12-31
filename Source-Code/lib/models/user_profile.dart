class UserProfile {
  const UserProfile({
    required this.name,
    this.dateOfBirth,
    this.gender,
    this.weightKg,
  });

  final String name;
  final DateTime? dateOfBirth;
  final String? gender;
  final double? weightKg;

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    name: json['name'] as String,
    dateOfBirth: json['dateOfBirth'] == null
        ? null
        : DateTime.parse(json['dateOfBirth'] as String),
    gender: json['gender'] as String?,
    weightKg: (json['weightKg'] as num?)?.toDouble(),
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    if (dateOfBirth != null) 'dateOfBirth': dateOfBirth!.toIso8601String(),
    if (gender != null) 'gender': gender,
    if (weightKg != null) 'weightKg': weightKg,
  };
}
