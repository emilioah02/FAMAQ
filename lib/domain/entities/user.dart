/// Entidad Usuario para el sistema FAMAQ
/// Representa un usuario autenticado con roles
library;

enum UserRole {
  admin('Administrador'),
  sales('Vendedor'),
  viewer('Solo lectura');

  final String displayName;
  const UserRole(this.displayName);
}

class AppUser {
  final String id;
  final String email;
  final String displayName;
  final UserRole role;
  final String? photoUrl;
  final bool isDemo;
  final DateTime? lastLoginAt;

  const AppUser({
    required this.id,
    required this.email,
    required this.displayName,
    this.role = UserRole.sales,
    this.photoUrl,
    this.isDemo = false,
    this.lastLoginAt,
  });

  bool get canEditClients => role == UserRole.admin || role == UserRole.sales;
  bool get canEditProducts => role == UserRole.admin;
  bool get canEditQuotes => role == UserRole.admin || role == UserRole.sales;
  bool get canEditSettings => role == UserRole.admin;

  AppUser copyWith({
    String? id,
    String? email,
    String? displayName,
    UserRole? role,
    String? photoUrl,
    bool? isDemo,
    DateTime? lastLoginAt,
  }) {
    return AppUser(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
      photoUrl: photoUrl ?? this.photoUrl,
      isDemo: isDemo ?? this.isDemo,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'displayName': displayName,
        'role': role.name,
        'photoUrl': photoUrl,
        'isDemo': isDemo,
        'lastLoginAt': lastLoginAt?.toIso8601String(),
      };

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: json['id'] as String,
        email: json['email'] as String,
        displayName: json['displayName'] as String,
        role: UserRole.values.firstWhere(
          (e) => e.name == json['role'],
          orElse: () => UserRole.viewer,
        ),
        photoUrl: json['photoUrl'] as String?,
        isDemo: json['isDemo'] as bool? ?? false,
        lastLoginAt: json['lastLoginAt'] != null
            ? DateTime.parse(json['lastLoginAt'] as String)
            : null,
      );

  /// Usuario demo para modo local
  factory AppUser.demo() => AppUser(
        id: 'demo-user',
        email: 'demo@famaq.local',
        displayName: 'Usuario Demo',
        role: UserRole.admin,
        isDemo: true,
        lastLoginAt: DateTime.now(),
      );
}
