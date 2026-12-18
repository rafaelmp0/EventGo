import 'package:supabase/supabase.dart';
import '../models/entrada.dart';

class EntradaRepository {
  final SupabaseClient cliente;

  EntradaRepository(this.cliente);

  Future<List<Entrada>> listar() async {
    final datos = await cliente
        .from('entradas')
        .select()
        .order('fecha_compra', ascending: false);

    return datos.map((fila) => Entrada.fromMap(fila)).toList();
  }

  Future<List<Entrada>> listarPorEvento(int eventoId) async {
    final datos = await cliente
        .from('entradas')
        .select()
        .eq('evento_id', eventoId);

    return datos.map((fila) => Entrada.fromMap(fila)).toList();
  }

  Future<int> plazasDisponibles(int eventoId) async {
    final evento = await cliente
        .from('eventos')
        .select('aforo_maximo')
        .eq('id', eventoId)
        .maybeSingle();

    if (evento == null) {
      throw Exception('El evento no existe');
    }

    final entradas = await cliente
        .from('entradas')
        .select('id')
        .eq('evento_id', eventoId);

    return (evento['aforo_maximo'] as int) - entradas.length;
  }

  Future<Map<String, dynamic>> venderEntradas({
    required int eventoId,
    required int asistenteId,
    required int cantidad,
    required double descuento,
  }) async {
    if (cantidad <= 0) {
      throw ArgumentError('La cantidad debe ser mayor que cero');
    }

    if (!descuento.isFinite || descuento < 0 || descuento > 100) {
      throw ArgumentError('El descuento no es válido');
    }

    final resultado = await cliente.rpc(
      'vender_entradas',
      params: {
        'p_evento_id': eventoId,
        'p_asistente_id': asistenteId,
        'p_cantidad': cantidad,
        'p_descuento': descuento,
      },
    );

    return Map<String, dynamic>.from(resultado as Map);
  }

  Future<void> eliminar(int id) async {
    final datos = await cliente
        .from('entradas')
        .delete()
        .eq('id', id)
        .select();

    if (datos.isEmpty) {
      throw Exception('La entrada no existe');
    }
  }

  Future<List<Map<String, dynamic>>> consultarRelacionados() async {
    return await cliente
        .from('entradas')
        .select('id, fecha_compra, importe_final, '
            'eventos(nombre), asistentes(nombre, apellidos)');
  }
}