// lib/models/producto_model.dart

class Producto {
  final int id;
  final String nombre;
  final String categoria; // Campos ahora incluidos
  final double precio;

  Producto({
    required this.id,
    required this.nombre,
    required this.categoria,
    required this.precio,
  });

  factory Producto.fromJson(Map<String, dynamic> json) {
    return Producto(
      id: json['id'],
      nombre: json['nombre'],
      categoria: json['categoria'],
      precio: (json['precio'] as num).toDouble(),
    );
  }
}