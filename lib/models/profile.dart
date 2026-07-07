class UserProfile {
  final String id;
  final String nombres;
  final String apellidos;
  final String celular;
  final String dni;
  final String email;
  final String rol; // 'administrador', 'vendedor', 'usuario'

  const UserProfile({
    required this.id,
    required this.nombres,
    required this.apellidos,
    required this.celular,
    required this.dni,
    required this.email,
    required this.rol,
  });

  UserProfile copyWith({
    String? id,
    String? nombres,
    String? apellidos,
    String? celular,
    String? dni,
    String? email,
    String? rol,
  }) {
    return UserProfile(
      id: id ?? this.id,
      nombres: nombres ?? this.nombres,
      apellidos: apellidos ?? this.apellidos,
      celular: celular ?? this.celular,
      dni: dni ?? this.dni,
      email: email ?? this.email,
      rol: rol ?? this.rol,
    );
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      id: map['id'] ?? '',
      nombres: map['nombres'] ?? '',
      apellidos: map['apellidos'] ?? '',
      celular: map['celular'] ?? '',
      dni: map['dni'] ?? '',
      email: map['email'] ?? '',
      rol: map['rol'] ?? 'usuario',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombres': nombres,
      'apellidos': apellidos,
      'celular': celular,
      'dni': dni,
      'email': email,
      'rol': rol,
    };
  }
}
