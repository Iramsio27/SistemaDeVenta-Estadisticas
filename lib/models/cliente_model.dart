// lib/models/cliente_model.dart

class Cliente {
  final int id;
  final String nombre;
  final String? ciudad; // Campos ahora incluidos
  final int? edad;
  final String? sexo;

  Cliente({
    required this.id,
    required this.nombre,
    this.ciudad,
    this.edad,
    this.sexo,
  });

  factory Cliente.fromJson(Map<String, dynamic> json) {
    return Cliente(
      id: json['id'],
      nombre: json['nombre'],
      ciudad: json['ciudad'],
      edad: json['edad'],
      sexo: json['sexo'],
    );
  }
}