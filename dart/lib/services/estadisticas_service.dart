import '../repositories/evento_repository.dart';
import '../repositories/entrada_repository.dart';

class EstadisticasService {
  final EventoRepository eventos;
  final EntradaRepository entradas;

  EstadisticasService(this.eventos, this.entradas);

  Future<void> mostrarEstadisticas() async {
    final listaEventos = await eventos.listar();
    final listaEntradas = await entradas.listar();

    final aforoTotal = listaEventos.fold<int>(
      0,
      (total, evento) => total + evento.aforoMaximo,
    );

    final ingresos = listaEntradas.fold<double>(
      0,
      (total, entrada) => total + entrada.importeFinal,
    );

    final ocupacion = aforoTotal == 0
        ? 0.0
        : listaEntradas.length * 100 / aforoTotal;

    final categorias = listaEventos
        .map((evento) => evento.categoria)
        .toSet();

    final Map<int, int> ventasPorEvento = {};

    for (final entrada in listaEntradas) {
      ventasPorEvento.update(
        entrada.eventoId,
        (cantidad) => cantidad + 1,
        ifAbsent: () => 1,
      );
    }

    listaEventos.sort(
      (a, b) => (ventasPorEvento[b.id] ?? 0)
          .compareTo(ventasPorEvento[a.id] ?? 0),
    );

    print('\n--- ESTADÍSTICAS DE EVENTGO ---');
    print('Total de eventos: ${listaEventos.length}');
    print('Entradas vendidas: ${listaEntradas.length}');
    print('Ingresos: ${ingresos.toStringAsFixed(2)} EUR');
    print('Ocupación: ${ocupacion.toStringAsFixed(2)} %');
    print('Categorías: ${categorias.join(", ")}');

    print('\nEntradas vendidas por evento:');

    for (final evento in listaEventos) {
      final vendidas = ventasPorEvento[evento.id] ?? 0;
      print('${evento.nombre}: $vendidas entradas');
    }

    final entradasConDescuento = listaEntradas
        .where((entrada) => entrada.descuento > 0)
        .length;

    print('\nEntradas con descuento: $entradasConDescuento');
  }
}