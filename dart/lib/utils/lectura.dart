import 'dart:io';

String leerTexto(String mensaje) {
  stdout.write(mensaje);

  final valor = stdin.readLineSync()?.trim() ?? '';

  if (valor.isEmpty) {
    throw ArgumentError('El campo no puede estar vacío');
  }

  return valor;
}

int leerEntero(String mensaje) {
  final texto = leerTexto(mensaje);
  final numero = int.tryParse(texto);

  if (numero == null) {
    throw ArgumentError('Debes introducir un número entero');
  }

  return numero;
}

double leerDecimal(String mensaje) {
  final texto = leerTexto(mensaje).replaceAll(',', '.');
  final numero = double.tryParse(texto);

  if (numero == null || !numero.isFinite) {
    throw ArgumentError('Debes introducir un número válido');
  }

  return numero;
}

DateTime leerFecha(String mensaje) {
  final texto = leerTexto(mensaje);

  final coincidencia = RegExp(
    r'^(\d{4})-(\d{2})-(\d{2}) (\d{2}):(\d{2})$',
  ).firstMatch(texto);

  if (coincidencia == null) {
    throw ArgumentError('Formato correcto: AAAA-MM-DD HH:MM');
  }

  final ano = int.parse(coincidencia.group(1)!);
  final mes = int.parse(coincidencia.group(2)!);
  final dia = int.parse(coincidencia.group(3)!);
  final hora = int.parse(coincidencia.group(4)!);
  final minuto = int.parse(coincidencia.group(5)!);

  final fecha = DateTime(ano, mes, dia, hora, minuto);

  if (fecha.year != ano ||
      fecha.month != mes ||
      fecha.day != dia ||
      fecha.hour != hora ||
      fecha.minute != minuto) {
    throw ArgumentError('La fecha introducida no es válida');
  }

  return fecha;
}

bool confirmar(String mensaje) {
  stdout.write('$mensaje (s/n): ');
  return stdin.readLineSync()?.trim().toLowerCase() == 's';
}