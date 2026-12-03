class UserAccount {
  final int id;
  final String name;
  final String email;
  final String password;
  final String phone;
  final String role; 
  final String authType;

  bool notificationsEnabled;

  UserAccount({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.phone,
    required this.role,
    required this.authType,
    this.notificationsEnabled = true,
  });

  factory UserAccount.fromJson(Map<String, dynamic> json) {
    return UserAccount(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      password: json['password'] ?? '',
      phone: json['phone'] ?? '',
      role: json['role'] ?? 'user',
      authType: json['auth_type'] ?? 'local',
    );
  }
  
  Map<String, String> toMap() {
    return {
      'email': email,
      'name': name,
      'phone': phone,
      'role': role,
    };
  }
}
