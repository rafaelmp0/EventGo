import 'package:supabase/supabase.dart';
import '../models/evento.dart';

class EventoRepository {
  final SupabaseClient cliente;

  EventoRepository(this.cliente);

  Future<Evento> insertar(Evento evento) async {
    evento.validar();

    final datos = await cliente
        .from('eventos')
        .insert(evento.toMap())
        .select()
        .single();

    return Evento.fromMap(datos);
  }

  Future<List<Evento>> listar({
    String? nombre,
    String? categoria,
    bool ascendente = true,
    String ordenarPor = 'fecha',
  }) async {
    var consulta = cliente.from('eventos').select();

    if (nombre != null && nombre.isNotEmpty) {
      consulta = consulta.ilike('nombre', '%$nombre%');
    }

    if (categoria != null && categoria.isNotEmpty) {
      consulta = consulta.eq('categoria', categoria);
    }

    final datos = await consulta.order(
      ordenarPor,
      ascending: ascendente,
    );

    return datos.map((fila) => Evento.fromMap(fila)).toList();
  }

  Future<Evento?> buscarPorId(int id) async {
    final datos = await cliente
        .from('eventos')
        .select()
        .eq('id', id)
        .maybeSingle();

    if (datos == null) {
      return null;
    }

    return Evento.fromMap(datos);
  }

  Future<void> actualizar(int id, Evento evento) async {
    evento.validar();

    final datos = await cliente
        .from('eventos')
        .update(evento.toMap())
        .eq('id', id)
        .select();

    if (datos.isEmpty) {
      throw Exception('Evento no encontrado');
    }
  }

  Future<void> eliminar(int id) async {
    final datos = await cliente
        .from('eventos')
        .delete()
        .eq('id', id)
        .select();

    if (datos.isEmpty) {
      throw Exception('Evento no encontrado');
    }
  }
}