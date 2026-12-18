import 'dart:io';
import 'package:supabase/supabase.dart';

import 'package:eventgo/services/supabase_service.dart';
import 'package:eventgo/services/estadisticas_service.dart';
import 'package:eventgo/repositories/evento_repository.dart';
import 'package:eventgo/repositories/asistente_repository.dart';
import 'package:eventgo/repositories/entrada_repository.dart';
import 'package:eventgo/menu/menu_principal.dart';

Future<void> main() async {
  SupabaseService? servicio;

  try {
    servicio = SupabaseService();

    print('Bienvenido a EventGo');

    stdout.write('Correo electrónico: ');
    final email = stdin.readLineSync()?.trim() ?? '';

    stdout.write('Contraseña: ');
    stdin.echoMode = false;

    String contrasena;

    try {
      contrasena = stdin.readLineSync() ?? '';
    } finally {
      stdin.echoMode = true;
      print('');
    }

    await servicio.iniciarSesion(email, contrasena);

    print('Sesión iniciada correctamente');

    final eventos = EventoRepository(servicio.cliente);
    final asistentes = AsistenteRepository(servicio.cliente);
    final entradas = EntradaRepository(servicio.cliente);

    final estadisticas = EstadisticasService(
      eventos,
      entradas,
    );

    final menu = MenuPrincipal(
      eventos,
      asistentes,
      entradas,
      estadisticas,
    );

    await menu.iniciar();
  } on AuthException catch (e) {
    print('Error de autenticación: ${e.message}');
  } catch (e) {
    print('Error: $e');
  } finally {
    if (servicio != null) {
      try {
        if (servicio.cliente.auth.currentSession != null) {
          await servicio.cerrarSesion();
        }
      } finally {
        await servicio.cliente.dispose();
      }
    }
  }
}