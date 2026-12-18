import 'entidad.dart';

class Asistente extends Entidad {
  String _nombre;
  String _apellidos;
  String _email;

  Asistente({
    int? id,
    required String nombre,
    required String apellidos,
    required String email,
  })  : _nombre = nombre,
        _apellidos = apellidos,
        _email = email,
        super(id: id) {
    validar();
  }

  String get nombre => _nombre;
  String get apellidos => _apellidos;
  String get email => _email;

  set nombre(String valor) {
    if (valor.trim().isEmpty) {
      throw ArgumentError('El nombre no puede estar vacío');
    }
    _nombre = valor.trim();
  }

  set apellidos(String valor) {
    if (valor.trim().isEmpty) {
      throw ArgumentError('Los apellidos no pueden estar vacíos');
    }
    _apellidos = valor.trim();
  }

  set email(String valor) {
    valor = valor.trim().toLowerCase();

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(valor)) {
      throw ArgumentError('El correo electrónico no es válido');
    }
    _email = valor;
  }

  @override
  void validar() {
    nombre = _nombre;
    apellidos = _apellidos;
    email = _email;
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'apellidos': apellidos,
      'email': email,
    };
  }

  factory Asistente.fromMap(Map<String, dynamic> datos) {
    return Asistente(
      id: datos['id'] as int?,
      nombre: datos['nombre'] as String,
      apellidos: datos['apellidos'] as String,
      email: datos['email'] as String,
    );
  }
}