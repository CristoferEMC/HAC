import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Obtener sesión actual
  Session? get currentSession => _supabase.auth.currentSession;
  User? get currentUser => _supabase.auth.currentUser;

  // Registro de usuario
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String nombres,
    required String apellidos,
    required String celular,
    required String dni,
  }) async {
    final response = await _supabase.auth.signUp(
      email: email,
      password: password,
      data: {
        'nombres': nombres,
        'apellidos': apellidos,
        'celular': celular,
        'dni': dni,
        'rol': 'usuario', // Rol por defecto
      },
    );

    // Nota: El trigger en Supabase o una inserción manual en 'profiles' 
    // debería manejar el guardado de datos adicionales si se desea RLS estricto.
    if (response.user != null) {
      await _supabase.from('profiles').insert({
        'id': response.user!.id,
        'nombres': nombres,
        'apellidos': apellidos,
        'celular': celular,
        'dni': dni,
        'rol': 'usuario',
      });
    }

    return response;
  }

  // Inicio de sesión
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  // Cerrar sesión
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  // Obtener rol del usuario
  Future<String?> getUserRole() async {
    if (currentUser == null) return null;
    try {
      final data = await _supabase
          .from('profiles')
          .select('rol')
          .eq('id', currentUser!.id)
          .maybeSingle();
      return data?['rol'] as String?;
    } catch (e) {
      return 'usuario'; // Fallback por defecto
    }
  }
}
