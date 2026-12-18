import 'entidad.dart';

class Evento extends Entidad {
  String _nombre;
  String _descripcion;
  String _categoria;
  DateTime _fecha;
  String _ubicacion;
  int _aforoMaximo;
  double _precio;

  Evento({
    int? id,
    required String nombre,
    required String descripcion,
    required String categoria,
    required DateTime fecha,
    required String ubicacion,
    required int aforoMaximo,
    required double precio,
  })  : _nombre = nombre,
        _descripcion = descripcion,
        _categoria = categoria,
        _fecha = fecha,
        _ubicacion = ubicacion,
        _aforoMaximo = aforoMaximo,
        _precio = precio,
        super(id: id) {
    validar();
  }

  String get nombre => _nombre;
  String get descripcion => _descripcion;
  String get categoria => _categoria;
  DateTime get fecha => _fecha;
  String get ubicacion => _ubicacion;
  int get aforoMaximo => _aforoMaximo;
  double get precio => _precio;

  set nombre(String valor) {
    if (valor.trim().isEmpty) {
      throw ArgumentError('El nombre no puede estar vacío');
    }
    _nombre = valor.trim();
  }

  set descripcion(String valor) {
    _descripcion = valor.trim();
  }

  set categoria(String valor) {
    if (valor.trim().isEmpty) {
      throw ArgumentError('La categoría no puede estar vacía');
    }
    _categoria = valor.trim();
  }

  set fecha(DateTime valor) {
    _fecha = valor;
  }

  set ubicacion(String valor) {
    if (valor.trim().isEmpty) {
      throw ArgumentError('La ubicación no puede estar vacía');
    }
    _ubicacion = valor.trim();
  }

  set aforoMaximo(int valor) {
    if (valor <= 0) {
      throw ArgumentError('El aforo debe ser mayor que cero');
    }
    _aforoMaximo = valor;
  }

  set precio(double valor) {
    if (!valor.isFinite || valor < 0) {
      throw ArgumentError('El precio no es válido');
    }
    _precio = valor;
  }

  @override
  void validar() {
    nombre = _nombre;
    descripcion = _descripcion;
    categoria = _categoria;
    ubicacion = _ubicacion;
    aforoMaximo = _aforoMaximo;
    precio = _precio;
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'descripcion': descripcion,
      'categoria': categoria,
      'fecha': fecha.toUtc().toIso8601String(),
      'ubicacion': ubicacion,
      'aforo_maximo': aforoMaximo,
      'precio': precio,
    };
  }

  factory Evento.fromMap(Map<String, dynamic> datos) {
    return Evento(
      id: datos['id'] as int?,
      nombre: datos['nombre'] as String,
      descripcion: datos['descripcion'] as String,
      categoria: datos['categoria'] as String,
      fecha: DateTime.parse(datos['fecha'] as String),
      ubicacion: datos['ubicacion'] as String,
      aforoMaximo: datos['aforo_maximo'] as int,
      precio: (datos['precio'] as num).toDouble(),
    );
  }
}