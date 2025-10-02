// lib/services/database_service.dart

import 'package:casopractico/main.dart';
import '../models/cliente_model.dart';
import '../models/producto_model.dart';

class DatabaseService {
  // ... (TODAS LAS 6 FUNCIONES DE ESTADÍSTICAS SE MANTIENEN IGUAL)
  // 1. Obtiene el total de ventas realizadas en el mes actual
  Future<double> getTotalVentasMesActual() async {
    try {
      final response = await supabase.rpc('total_ventas_mes_actual');
      return (response ?? 0.0).toDouble();
    } catch (e) {
      print('Error en getTotalVentasMesActual: $e');
      return 0.0;
    }
  }

  // 2. Calcula el promedio de ventas por cliente
  Future<double> getPromedioGastoPorCliente() async {
    try {
      final response = await supabase.rpc('promedio_gasto_por_cliente');
      return (response ?? 0.0).toDouble();
    } catch (e) {
      print('Error en getPromedioGastoPorCliente: $e');
      return 0.0;
    }
  }

  // 3. Determina qué producto se ha vendido más veces
  Future<Map<String, dynamic>> getProductoMasVendido() async {
    try {
      final response = await supabase.rpc('producto_mas_vendido').select().single();
      return response;
    } catch (e) {
      print('Error en getProductoMasVendido: $e');
      return {'nombre_producto': 'N/A', 'numero_de_ventas': 0};
    }
  }

  // 4. Genera una estadística del número de clientes por ciudad
  Future<List<Map<String, dynamic>>> getClientesPorCiudad() async {
    try {
      final response = await supabase.from('clientes_por_ciudad_view').select();
      return response;
    } catch (e) {
      print('Error en getClientesPorCiudad: $e');
      return [];
    }
  }

  // 5. Calcula el porcentaje de ventas por categoría de producto
  Future<List<Map<String, dynamic>>> getVentasPorCategoria() async {
    try {
      final response = await supabase.from('ventas_por_categoria_view').select();
      return response;
    } catch (e) {
      print('Error en getVentasPorCategoria: $e');
      return [];
    }
  }

  // 6. Identifica el cliente con mayor gasto acumulado
  Future<Map<String, dynamic>> getClienteMayorGasto() async {
    try {
      final response = await supabase.rpc('cliente_mayor_gasto').select().single();
      return response;
    } catch (e) {
      print('Error en getClienteMayorGasto: $e');
      return {'nombre_cliente': 'N/A', 'gasto_total': 0};
    }
  }


  // --- FUNCIONES PARA VENTAS, PRODUCTOS y CLIENTES ---

  // Obtiene una lista de todos los clientes (actualizado para el nuevo modelo)
  Future<List<Cliente>> getClientes() async {
    try {
      final response = await supabase.from('clientes').select();
      final clientes = response.map((map) => Cliente.fromJson(map)).toList();
      return clientes;
    } catch (e) {
      print('Error en getClientes: $e');
      return [];
    }
  }

  // Obtiene una lista de todos los productos (actualizado para el nuevo modelo)
  Future<List<Producto>> getProductos() async {
    try {
      final response = await supabase.from('productos').select();
      final productos = response.map((map) => Producto.fromJson(map)).toList();
      return productos;
    } catch (e) {
      print('Error en getProductos: $e');
      return [];
    }
  }

  // Añade un nuevo registro de venta
  Future<void> addVenta({ required int idCliente, required int idProducto, required int cantidad }) async {
    try {
      await supabase.from('ventas').insert({ 'id_cliente': idCliente, 'id_producto': idProducto, 'cantidad': cantidad });
    } catch (e) {
      print('Error en addVenta: $e');
      throw Exception('No se pudo registrar la venta: $e');
    }
  }

  // <-- NUEVA FUNCIÓN -->
  // Añade un nuevo cliente a la base de datos
  Future<void> addCliente({ required String nombre, String? ciudad, int? edad, String? sexo }) async {
    try {
      await supabase.from('clientes').insert({
        'nombre': nombre,
        'ciudad': ciudad,
        'edad': edad,
        'sexo': sexo,
      });
    } catch (e) {
      print('Error en addCliente: $e');
      throw Exception('No se pudo agregar el cliente: $e');
    }
  }

  // <-- NUEVA FUNCIÓN -->
  // Añade un nuevo producto a la base de datos
  Future<void> addProducto({ required String nombre, required String categoria, required double precio }) async {
    try {
      await supabase.from('productos').insert({
        'nombre': nombre,
        'categoria': categoria,
        'precio': precio,
      });
    } catch (e) {
      print('Error en addProducto: $e');
      throw Exception('No se pudo agregar el producto: $e');
    }
  }
}