class UserAccount {
  final int? id;
  final String fullName;
  final String nim;
  final String email;
  final String password;

  const UserAccount({
    this.id,
    required this.fullName,
    required this.nim,
    required this.email,
    required this.password,
  });

  UserAccount copyWith({
    int? id,
    String? fullName,
    String? nim,
    String? email,
    String? password,
  }) {
    return UserAccount(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      nim: nim ?? this.nim,
      email: email ?? this.email,
      password: password ?? this.password,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'full_name': fullName,
      'nim': nim,
      'email': email,
      'password': password,
    };
  }

  factory UserAccount.fromMap(Map<String, dynamic> map) {
    return UserAccount(
      id: map['id'] as int?,
      fullName: (map['full_name'] as String?) ?? '',
      nim: (map['nim'] as String?) ?? '',
      email: (map['email'] as String?) ?? '',
      password: (map['password'] as String?) ?? '',
    );
  }
}