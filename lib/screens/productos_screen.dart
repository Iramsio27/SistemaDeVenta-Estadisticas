// lib/screens/productos_screen.dart
import 'package:flutter/material.dart';
import '../models/producto_model.dart';
import '../services/database_service.dart';
import 'package:intl/intl.dart';

class ProductosScreen extends StatefulWidget {
  const ProductosScreen({super.key});

  @override
  State<ProductosScreen> createState() => _ProductosScreenState();
}

class _ProductosScreenState extends State<ProductosScreen> {
  final DatabaseService _dbService = DatabaseService();
  final currencyFormatter = NumberFormat.currency(locale: 'en_US', symbol: '\$');
  late Future<List<Producto>> _productosFuture;

  @override
  void initState() {
    super.initState();
    _cargarProductos();
  }

  void _cargarProductos() {
    setState(() {
      _productosFuture = _dbService.getProductos();
    });
  }

  void _mostrarDialogoAgregarProducto() {
    final formKey = GlobalKey<FormState>();
    final nombreController = TextEditingController();
    final categoriaController = TextEditingController();
    final precioController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Agregar Nuevo Producto'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(controller: nombreController, decoration: const InputDecoration(labelText: 'Nombre', border: OutlineInputBorder(), prefixIcon: Icon(Icons.shopping_bag_outlined)), validator: (v) => v!.isEmpty ? 'Requerido' : null),
                  const SizedBox(height: 12),
                  TextFormField(controller: categoriaController, decoration: const InputDecoration(labelText: 'Categoría', border: OutlineInputBorder(), prefixIcon: Icon(Icons.category_outlined)), validator: (v) => v!.isEmpty ? 'Requerido' : null),
                  const SizedBox(height: 12),
                  TextFormField(controller: precioController, decoration: const InputDecoration(labelText: 'Precio', border: OutlineInputBorder(), prefixIcon: Icon(Icons.attach_money)), keyboardType: TextInputType.number, validator: (v) => v!.isEmpty ? 'Requerido' : null),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () async {
                if (formKey.currentState!.validate()) {
                  try {
                    await _dbService.addProducto(
                      nombre: nombreController.text,
                      categoria: categoriaController.text,
                      precio: double.parse(precioController.text),
                    );
                    Navigator.pop(context);
                    _cargarProductos();
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Producto agregado'), backgroundColor: Colors.green));
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
                  }
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List<Producto>>(
        future: _productosFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
          final productos = snapshot.data ?? [];
          if (productos.isEmpty) return const Center(child: Text('No hay productos. ¡Agrega uno nuevo!'));
          
          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: productos.length,
            itemBuilder: (context, index) {
              final producto = productos[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                    child: Icon(Icons.inventory_2_outlined, color: Theme.of(context).primaryColor),
                  ),
                  title: Text(producto.nombre, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(producto.categoria),
                  trailing: Text(currencyFormatter.format(producto.precio), style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _mostrarDialogoAgregarProducto,
        tooltip: 'Agregar Producto',
        child: const Icon(Icons.add),
      ),
    );
  }
}