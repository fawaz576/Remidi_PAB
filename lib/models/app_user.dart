class AppUser {
  final String id;
  final String name;
  final String email;
  final String instagram;
  final String password;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.instagram,
    this.password = '',
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      instagram: json['instagram'] as String? ?? '',
      password: json['password'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'instagram': instagram,
      'password': password,
    };
  }
}
