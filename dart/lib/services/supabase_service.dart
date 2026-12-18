import 'dart:io';
import 'package:supabase/supabase.dart';

class SupabaseService {
  late final SupabaseClient cliente;

  SupabaseService() {
    final url = Platform.environment['SUPABASE_URL'];
    final clave = Platform.environment['SUPABASE_KEY'];

    if (url == null || clave == null) {
      throw Exception('Falta la configuración de Supabase');
    }

    cliente = SupabaseClient(url, clave);
  }

  Future<void> iniciarSesion(
    String email,
    String contrasena,
  ) async {
    await cliente.auth.signInWithPassword(
      email: email,
      password: contrasena,
    );
  }

  Future<void> cerrarSesion() async {
    await cliente.auth.signOut();
  }
}