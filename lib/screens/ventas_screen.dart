// lib/screens/ventas_screen.dart

import 'package:flutter/material.dart';
import '../models/cliente_model.dart';
import '../models/producto_model.dart';
import '../services/database_service.dart';
import 'package:intl/intl.dart'; // <-- Necesario para formatear la fecha

class VentasScreen extends StatefulWidget {
  const VentasScreen({super.key});

  @override
  State<VentasScreen> createState() => _VentasScreenState();
}

class _VentasScreenState extends State<VentasScreen> {
  // --- TODA LA LÓGICA SE MANTIENE EXACTAMENTE IGUAL ---
  final DatabaseService _dbService = DatabaseService();
  final _formKey = GlobalKey<FormState>();

  late Future<List<Cliente>> _clientesFuture;
  late Future<List<Producto>> _productosFuture;
  int? _selectedClienteId;
  int? _selectedProductoId;
  final _cantidadController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _clientesFuture = _dbService.getClientes();
    _productosFuture = _dbService.getProductos();
  }

  @override
  void dispose() {
    _cantidadController.dispose();
    super.dispose();
  }

  Future<void> _submitVenta() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedClienteId == null || _selectedProductoId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Por favor, seleccione un cliente y un producto.'), backgroundColor: Colors.orange),
        );
        return;
      }

      setState(() { _isLoading = true; });

      try {
        await _dbService.addVenta(
          idCliente: _selectedClienteId!,
          idProducto: _selectedProductoId!,
          cantidad: int.parse(_cantidadController.text),
        );
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('¡Venta registrada con éxito!'), backgroundColor: Colors.green),
        );

        _formKey.currentState!.reset();
        setState(() {
          _selectedClienteId = null;
          _selectedProductoId = null;
          _cantidadController.clear();
        });

      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al registrar la venta: $e'), backgroundColor: Colors.red),
        );
      } finally {
        setState(() { _isLoading = false; });
      }
    }
  }

  // --- EL MÉTODO build() ES EL ÚNICO QUE CAMBIA PARA LA ESTÉTICA ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Encabezado de bienvenida ---
            Text(
              DateFormat('EEEE, d MMMM', 'es_MX').format(DateTime.now()), // Formato de fecha localizado
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.grey.shade600),
            ),
            Text(
              'Registrar Nueva Venta',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),

            // --- Formulario dentro de una tarjeta ---
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      // --- Dropdown de Clientes con nuevo estilo ---
                      FutureBuilder<List<Cliente>>(
                        future: _clientesFuture,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) return const LinearProgressIndicator();
                          return DropdownButtonFormField<int>(
                            value: _selectedClienteId,
                            hint: const Text('Seleccione un Cliente'),
                            items: snapshot.data?.map((cliente) => DropdownMenuItem<int>(value: cliente.id, child: Text(cliente.nombre))).toList() ?? [],
                            onChanged: (value) => setState(() { _selectedClienteId = value; }),
                            validator: (value) => value == null ? 'Campo requerido' : null,
                            decoration: const InputDecoration(labelText: 'Cliente', border: OutlineInputBorder(), prefixIcon: Icon(Icons.person_outline)),
                          );
                        },
                      ),
                      const SizedBox(height: 20),

                      // --- Dropdown de Productos con nuevo estilo ---
                      FutureBuilder<List<Producto>>(
                        future: _productosFuture,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) return const LinearProgressIndicator();
                          return DropdownButtonFormField<int>(
                            value: _selectedProductoId,
                            hint: const Text('Seleccione un Producto'),
                            items: snapshot.data?.map((producto) => DropdownMenuItem<int>(value: producto.id, child: Text(producto.nombre))).toList() ?? [],
                            onChanged: (value) => setState(() { _selectedProductoId = value; }),
                            validator: (value) => value == null ? 'Campo requerido' : null,
                            decoration: const InputDecoration(labelText: 'Producto', border: OutlineInputBorder(), prefixIcon: Icon(Icons.shopping_bag_outlined)),
                          );
                        },
                      ),
                      const SizedBox(height: 20),

                      // --- Campo de Cantidad con nuevo estilo ---
                      TextFormField(
                        controller: _cantidadController,
                        decoration: const InputDecoration(labelText: 'Cantidad', border: OutlineInputBorder(), prefixIcon: Icon(Icons.tag)),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'Campo requerido';
                          if (int.tryParse(value) == null || int.parse(value) <= 0) return 'Ingrese un número válido';
                          return null;
                        },
                      ),
                      const SizedBox(height: 30),

                      // --- Botón de Guardar (estilo tomado del tema) ---
                      ElevatedButton(
                        onPressed: _isLoading ? null : _submitVenta,
                        child: _isLoading
                            ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
                            : const Text('Registrar Venta', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}