import 'entidad.dart';

class Entrada extends Entidad {
  int _eventoId;
  int _asistenteId;
  DateTime _fechaCompra;
  double _precioBase;
  double _descuento;

  Entrada({
    int? id,
    required int eventoId,
    required int asistenteId,
    required DateTime fechaCompra,
    required double precioBase,
    double descuento = 0,
  })  : _eventoId = eventoId,
        _asistenteId = asistenteId,
        _fechaCompra = fechaCompra,
        _precioBase = precioBase,
        _descuento = descuento,
        super(id: id) {
    validar();
  }

  int get eventoId => _eventoId;
  int get asistenteId => _asistenteId;
  DateTime get fechaCompra => _fechaCompra;
  double get precioBase => _precioBase;
  double get descuento => _descuento;

  double get importeFinal {
    final centimos = (precioBase * 100).round();
    final porcentaje = (descuento * 100).round();

    return ((centimos * (10000 - porcentaje) + 5000) ~/ 10000)
        / 100;
  }

  set eventoId(int valor) {
    if (valor <= 0) {
      throw ArgumentError('El evento no es válido');
    }
    _eventoId = valor;
  }

  set asistenteId(int valor) {
    if (valor <= 0) {
      throw ArgumentError('El asistente no es válido');
    }
    _asistenteId = valor;
  }

  set fechaCompra(DateTime valor) {
    _fechaCompra = valor;
  }

  set precioBase(double valor) {
    if (!valor.isFinite || valor < 0) {
      throw ArgumentError('El precio no es válido');
    }
    _precioBase = valor;
  }

  set descuento(double valor) {
    if (!valor.isFinite || valor < 0 || valor > 100) {
      throw ArgumentError('El descuento debe estar entre 0 y 100');
    }
    _descuento = valor;
  }

  @override
  void validar() {
    eventoId = _eventoId;
    asistenteId = _asistenteId;
    precioBase = _precioBase;
    descuento = _descuento;
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      'evento_id': eventoId,
      'asistente_id': asistenteId,
      'fecha_compra': fechaCompra.toUtc().toIso8601String(),
      'precio_base': precioBase,
      'descuento': descuento,
    };
  }

  factory Entrada.fromMap(Map<String, dynamic> datos) {
    return Entrada(
      id: datos['id'] as int?,
      eventoId: datos['evento_id'] as int,
      asistenteId: datos['asistente_id'] as int,
      fechaCompra: DateTime.parse(datos['fecha_compra'] as String),
      precioBase: (datos['precio_base'] as num).toDouble(),
      descuento: (datos['descuento'] as num).toDouble(),
    );
  }
}