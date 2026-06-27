class UserModel {
  final String id;
  final String name;
  final String email;
  final String password;
  final String? photoUrl;
  final DateTime createdAt;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    this.photoUrl,
    required this.createdAt,
  });

  // Getter alias agar file lain tidak perlu diubah
  String get uid => id;
  String get displayName => name;

  String get initial => name.isEmpty ? 'S' : name[0].toUpperCase();

  // Method alias untuk updateDisplayName
  UserModel updateDisplayName(String newName) {
    return copyWith(name: newName);
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? password,
    String? photoUrl,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory UserModel.fromMap(Map<String, dynamic> data) {
    return UserModel(
      id: data['id'] as String? ?? '',
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      password: data['password'] as String? ?? '',
      photoUrl: data['photoUrl'] as String?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        data['createdAt'] as int? ?? 
        DateTime.now().millisecondsSinceEpoch
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'password': password,
      'photoUrl': photoUrl,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }
}