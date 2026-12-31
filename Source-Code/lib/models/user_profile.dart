class UserProfile {
  const UserProfile({required this.name});

  final String name;

  factory UserProfile.fromJson(Map<String, dynamic> json) =>
      UserProfile(name: json['name'] as String);

  Map<String, dynamic> toJson() => {'name': name};
}
