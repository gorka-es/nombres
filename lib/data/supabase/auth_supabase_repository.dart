import 'package:supabase_flutter/supabase_flutter.dart';

import '../../repositories/auth_repository.dart';

class AuthSupabaseRepository implements AuthRepository {
  final SupabaseClient _supabase;

  AuthSupabaseRepository(this._supabase);

  @override
  bool get estaAutenticado => _supabase.auth.currentSession != null;

  @override
  String? get usuarioId => _supabase.auth.currentUser?.id;

  @override
  Future<void> iniciarSesionConGoogle() async {
    // Conserva la dirección actual de la aplicación:
    // - Local: http://127.0.0.1:5000/
    // - GitHub: https://gorka-es.github.io/nombres/
    final redirectTo = Uri.base
        .replace(queryParameters: const <String, String>{}, fragment: '')
        .toString();

    await _supabase.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: redirectTo,
    );
  }

  @override
  Future<String?> obtenerNombrePerfil() async {
    final id = usuarioId;

    if (id == null) {
      throw Exception('No hay ningún usuario autenticado.');
    }

    final perfil = await _supabase
        .from('profiles')
        .select('display_name')
        .eq('id', id)
        .maybeSingle();

    final nombre = perfil?['display_name'] as String?;

    if (nombre == null || nombre.trim().isEmpty) {
      return null;
    }

    return nombre.trim();
  }

  @override
  Future<void> guardarNombrePerfil(String nombre) async {
    final id = usuarioId;

    if (id == null) {
      throw Exception('No hay ningún usuario autenticado.');
    }

    await _supabase.from('profiles').upsert({
      'id': id,
      'display_name': nombre.trim(),
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  @override
  Future<void> cerrarSesion() async {
    await _supabase.auth.signOut();
  }

  @override
  Stream<void> get cambiosAutenticacion =>
      _supabase.auth.onAuthStateChange.map((_) {});
}
