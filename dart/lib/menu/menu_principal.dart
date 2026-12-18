import 'dart:io';
import 'package:supabase/supabase.dart';

import '../models/evento.dart';
import '../models/asistente.dart';
import '../repositories/evento_repository.dart';
import '../repositories/asistente_repository.dart';
import '../repositories/entrada_repository.dart';
import '../services/estadisticas_service.dart';
import '../utils/lectura.dart';

class MenuPrincipal {
  final EventoRepository eventos;
  final AsistenteRepository asistentes;
  final EntradaRepository entradas;
  final EstadisticasService estadisticas;

  MenuPrincipal(
    this.eventos,
    this.asistentes,
    this.entradas,
    this.estadisticas,
  );

  Future<void> iniciar() async {
    while (true) {
      print('\n========== EVENTGO ==========');
      print('1. Listar eventos');
      print('2. Crear evento');
      print('3. Consultar detalle');
      print('4. Modificar evento');
      print('5. Eliminar evento');
      print('6. Buscar, filtrar y ordenar eventos');
      print('7. Gestionar asistentes');
      print('8. Vender entradas');
      print('9. Consultar entradas vendidas');
      print('10. Estadísticas');
      print('11. Anular entrada');
      print('0. Salir');
      stdout.write('Selecciona una opción: ');

      final opcion = stdin.readLineSync();

      if (opcion == null) return;

      try {
        switch (opcion.trim()) {
          case '1':
            await listarEventos();
            break;
          case '2':
            await crearEvento();
            break;
          case '3':
            await consultarDetalle();
            break;
          case '4':
            await modificarEvento();
            break;
          case '5':
            await eliminarEvento();
            break;
          case '6':
            await buscarEventos();
            break;
          case '7':
            await gestionarAsistentes();
            break;
          case '8':
            await venderEntradas();
            break;
          case '9':
            await consultarEntradas();
            break;
          case '10':
            await estadisticas.mostrarEstadisticas();
            break;
          case '11':
            await anularEntrada();
            break;
          case '0':
            print('Hasta pronto');
            return;
          default:
            print('Opción incorrecta');
        }
      } on PostgrestException catch (e) {
        print('Error de base de datos: ${e.message}');
      } catch (e) {
        print('Error: $e');
      }
    }
  }

  void mostrarEventos(List<Evento> lista) {
    if (lista.isEmpty) {
      print('No hay eventos disponibles');
      return;
    }

    for (final evento in lista) {
      print(
        '${evento.id} - ${evento.nombre} | '
        '${evento.categoria} | '
        '${evento.precio.toStringAsFixed(2)} EUR',
      );
    }
  }

  Future<void> listarEventos() async {
    print('\n--- LISTADO DE EVENTOS ---');
    mostrarEventos(await eventos.listar());
  }

  Evento pedirDatosEvento() {
    return Evento(
      nombre: leerTexto('Nombre: '),
      descripcion: leerTexto('Descripción: '),
      categoria: leerTexto('Categoría: '),
      fecha: leerFecha('Fecha (AAAA-MM-DD HH:MM): '),
      ubicacion: leerTexto('Ubicación: '),
      aforoMaximo: leerEntero('Aforo máximo: '),
      precio: leerDecimal('Precio: '),
    );
  }

  Future<void> crearEvento() async {
    print('\n--- CREAR EVENTO ---');

    final evento = pedirDatosEvento();
    final registro = await eventos.insertar(evento);

    print('Evento guardado correctamente. ID: ${registro.id}');
  }

  Future<void> consultarDetalle() async {
    await listarEventos();

    final id = leerEntero('ID del evento: ');
    final evento = await eventos.buscarPorId(id);

    if (evento == null) {
      print('Evento no encontrado');
      return;
    }

    print('\n--- DETALLE DEL EVENTO ---');
    print('Nombre: ${evento.nombre}');
    print('Descripción: ${evento.descripcion}');
    print('Categoría: ${evento.categoria}');
    print('Fecha: ${evento.fecha.toLocal()}');
    print('Ubicación: ${evento.ubicacion}');
    print('Precio: ${evento.precio.toStringAsFixed(2)} EUR');
    print('Aforo máximo: ${evento.aforoMaximo}');

    final disponibles = await entradas.plazasDisponibles(id);
    print('Plazas disponibles: $disponibles');

    final ventas = await entradas.listarPorEvento(id);
    final personas = await asistentes.listar();

    final nombres = {
      for (final persona in personas)
        persona.id: '${persona.nombre} ${persona.apellidos}'
    };

    print('Asistentes:');

    for (final venta in ventas) {
      print(nombres[venta.asistenteId] ?? 'Desconocido');
    }
  }

  Future<void> modificarEvento() async {
    await listarEventos();

    final id = leerEntero('ID del evento a modificar: ');
    final evento = await eventos.buscarPorId(id);

    if (evento == null) {
      print('Evento no encontrado');
      return;
    }

    print('Introduce los nuevos datos de ${evento.nombre}');

    final nuevoEvento = pedirDatosEvento();

    await eventos.actualizar(id, nuevoEvento);

    print('Evento modificado correctamente');
  }

  Future<void> eliminarEvento() async {
    await listarEventos();

    final id = leerEntero('ID del evento a eliminar: ');

    if (confirmar('¿Seguro que quieres eliminarlo?')) {
      await eventos.eliminar(id);
      print('Evento eliminado correctamente');
    } else {
      print('Operación cancelada');
    }
  }

  Future<void> buscarEventos() async {
    stdout.write('Nombre (Enter para omitir): ');
    final nombre = stdin.readLineSync()?.trim();

    stdout.write('Categoría (Enter para omitir): ');
    final categoria = stdin.readLineSync()?.trim();

    print('1. Ordenar por fecha');
    print('2. Ordenar por precio');
    print('3. Ordenar por nombre');

    final opcion = leerEntero('Selecciona: ');

    final campos = {
      1: 'fecha',
      2: 'precio',
      3: 'nombre',
    };

    final campo = campos[opcion];

    if (campo == null) {
      print('Orden incorrecto');
      return;
    }

    final ascendente = confirmar('¿Orden ascendente?');

    final resultado = await eventos.listar(
      nombre: nombre,
      categoria: categoria,
      ascendente: ascendente,
      ordenarPor: campo,
    );

    mostrarEventos(resultado);
  }

  Future<void> listarAsistentes() async {
    final lista = await asistentes.listar();

    if (lista.isEmpty) {
      print('No hay asistentes registrados');
    }

    for (final persona in lista) {
      print('${persona.id} - ${persona.nombre} '
          '${persona.apellidos} | ${persona.email}');
    }
  }

  Asistente pedirDatosAsistente() {
    return Asistente(
      nombre: leerTexto('Nombre: '),
      apellidos: leerTexto('Apellidos: '),
      email: leerTexto('Correo electrónico: '),
    );
  }

  Future<void> gestionarAsistentes() async {
    print('\n--- GESTIÓN DE ASISTENTES ---');
    print('1. Listar asistentes');
    print('2. Registrar asistente');
    print('3. Modificar asistente');
    print('4. Eliminar asistente');
    print('0. Volver');

    final opcion = leerEntero('Selecciona: ');

    switch (opcion) {
      case 1:
        await listarAsistentes();
        break;
      case 2:
        await asistentes.insertar(pedirDatosAsistente());
        print('Asistente registrado correctamente');
        break;
      case 3:
        await listarAsistentes();
        final id = leerEntero('ID del asistente: ');

        if (await asistentes.buscarPorId(id) == null) {
          print('Asistente no encontrado');
          return;
        }

        await asistentes.actualizar(id, pedirDatosAsistente());
        print('Asistente modificado correctamente');
        break;
      case 4:
        await listarAsistentes();
        final id = leerEntero('ID del asistente: ');

        if (confirmar('¿Eliminar asistente?')) {
          await asistentes.eliminar(id);
          print('Asistente eliminado correctamente');
        }
        break;
      case 0:
        break;
      default:
        print('Opción incorrecta');
    }
  }

  Future<void> venderEntradas() async {
    print('\n--- VENTA DE ENTRADAS ---');

    await listarEventos();

    final eventoId = leerEntero('ID del evento: ');
    final disponibles = await entradas.plazasDisponibles(eventoId);

    print('Plazas disponibles: $disponibles');

    if (disponibles <= 0) {
      print('Error: aforo completo');
      return;
    }

    print('\nAsistentes registrados:');
    await listarAsistentes();

    final asistenteId = leerEntero('ID del asistente: ');
    final cantidad = leerEntero('Cantidad de entradas: ');
    final descuento = leerDecimal('Descuento (%): ');

    if (cantidad <= 0 || cantidad > disponibles) {
      print('Error: cantidad incorrecta o plazas insuficientes');
      return;
    }

    if (descuento < 0 || descuento > 100) {
      print('Error: descuento incorrecto');
      return;
    }

    final evento = await eventos.buscarPorId(eventoId);

    if (evento == null) {
      print('Evento no encontrado');
      return;
    }

    final total = evento.precio * cantidad * (1 - descuento / 100);

    print('Importe estimado: ${total.toStringAsFixed(2)} EUR');

    if (!confirmar('¿Confirmar venta?')) {
      print('Venta cancelada');
      return;
    }

    final resultado = await entradas.venderEntradas(
      eventoId: eventoId,
      asistenteId: asistenteId,
      cantidad: cantidad,
      descuento: descuento,
    );

    print('Venta realizada correctamente');
    print('Entradas vendidas: ${resultado['cantidad']}');

    final importe = resultado['total'] as num;
    print('Importe final: ${importe.toStringAsFixed(2)} EUR');
  }

  Future<void> consultarEntradas() async {
    final resultado = await entradas.consultarRelacionados();

    if (resultado.isEmpty) {
      print('No hay entradas vendidas');
      return;
    }

    for (final fila in resultado) {
      final evento = fila['eventos'] as Map<String, dynamic>?;
      final asistente = fila['asistentes'] as Map<String, dynamic>?;

      print(
        '${fila['id']} - ${evento?['nombre']} | '
        '${asistente?['nombre']} ${asistente?['apellidos']} | '
        '${fila['importe_final']} EUR',
      );
    }
  }

  Future<void> anularEntrada() async {
    await consultarEntradas();

    final id = leerEntero('ID de la entrada a anular: ');

    if (confirmar('¿Seguro que quieres anularla?')) {
      await entradas.eliminar(id);
      print('Entrada anulada correctamente');
    }
  }
}