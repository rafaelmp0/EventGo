abstract class Entidad {
  final int? _id;

  Entidad({int? id}) : _id = id;

  int? get id => _id;

  void validar();

  Map<String, dynamic> toMap();
}