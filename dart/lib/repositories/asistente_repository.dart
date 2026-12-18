import 'package:supabase/supabase.dart';
import '../models/asistente.dart';

class AsistenteRepository {
  final SupabaseClient cliente;

  AsistenteRepository(this.cliente);

  Future<Asistente> insertar(Asistente asistente) async {
    asistente.validar();

    final datos = await cliente
        .from('asistentes')
        .insert(asistente.toMap())
        .select()
        .single();

    return Asistente.fromMap(datos);
  }

  Future<List<Asistente>> listar() async {
    final datos = await cliente
        .from('asistentes')
        .select()
        .order('nombre', ascending: true);

    return datos.map((fila) => Asistente.fromMap(fila)).toList();
  }

  Future<Asistente?> buscarPorId(int id) async {
    final datos = await cliente
        .from('asistentes')
        .select()
        .eq('id', id)
        .maybeSingle();

    if (datos == null) {
      return null;
    }

    return Asistente.fromMap(datos);
  }

  Future<void> actualizar(int id, Asistente asistente) async {
    asistente.validar();

    final datos = await cliente
        .from('asistentes')
        .update(asistente.toMap())
        .eq('id', id)
        .select();

    if (datos.isEmpty) {
      throw Exception('Asistente no encontrado');
    }
  }

  Future<void> eliminar(int id) async {
    final datos = await cliente
        .from('asistentes')
        .delete()
        .eq('id', id)
        .select();

    if (datos.isEmpty) {
      throw Exception('Asistente no encontrado');
    }
  }
}