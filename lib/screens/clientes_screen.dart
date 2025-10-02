// lib/screens/clientes_screen.dart
import 'package:flutter/material.dart';
import '../models/cliente_model.dart';
import '../services/database_service.dart';

class ClientesScreen extends StatefulWidget {
  const ClientesScreen({super.key});

  @override
  State<ClientesScreen> createState() => _ClientesScreenState();
}

class _ClientesScreenState extends State<ClientesScreen> {
  final DatabaseService _dbService = DatabaseService();
  late Future<List<Cliente>> _clientesFuture;

  @override
  void initState() {
    super.initState();
    _cargarClientes();
  }

  void _cargarClientes() {
    setState(() {
      _clientesFuture = _dbService.getClientes();
    });
  }

  void _mostrarDialogoAgregarCliente() {
    final formKey = GlobalKey<FormState>();
    final nombreController = TextEditingController();
    final ciudadController = TextEditingController();
    final edadController = TextEditingController();
    // <-- CAMBIO: Ya no usamos un TextEditingController para el sexo.
    
    // Variable para guardar la selección del dropdown
    String? sexoSeleccionado;
    final List<String> opcionesSexo = ['Hombre', 'Mujer', 'Otro'];

    showDialog(
      context: context,
      builder: (context) {
        // <-- CAMBIO: Usamos StatefulBuilder para manejar el estado del dropdown dentro del diálogo.
        return StatefulBuilder(
          builder: (context, setStateInDialog) {
            return AlertDialog(
              title: const Text('Agregar Nuevo Cliente'),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(controller: nombreController, decoration: const InputDecoration(labelText: 'Nombre', border: OutlineInputBorder(), prefixIcon: Icon(Icons.person)), validator: (v) => v!.isEmpty ? 'Requerido' : null),
                      const SizedBox(height: 12),
                      TextFormField(controller: ciudadController, decoration: const InputDecoration(labelText: 'Ciudad', border: OutlineInputBorder(), prefixIcon: Icon(Icons.location_city))),
                      const SizedBox(height: 12),
                      TextFormField(controller: edadController, decoration: const InputDecoration(labelText: 'Edad', border: OutlineInputBorder(), prefixIcon: Icon(Icons.cake)), keyboardType: TextInputType.number),
                      const SizedBox(height: 12),
                      // <-- CAMBIO: Reemplazamos el TextFormField por un DropdownButtonFormField.
                      DropdownButtonFormField<String>(
                        value: sexoSeleccionado,
                        hint: const Text('Sexo'),
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.transgender),
                        ),
                        items: opcionesSexo.map((String valor) {
                          return DropdownMenuItem<String>(
                            value: valor,
                            child: Text(valor),
                          );
                        }).toList(),
                        onChanged: (valor) {
                          // Usamos el setState del StatefulBuilder para actualizar solo el diálogo
                          setStateInDialog(() {
                            sexoSeleccionado = valor;
                          });
                        },
                      ),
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
                        await _dbService.addCliente(
                          nombre: nombreController.text,
                          ciudad: ciudadController.text.isNotEmpty ? ciudadController.text : null,
                          edad: edadController.text.isNotEmpty ? int.parse(edadController.text) : null,
                          // <-- CAMBIO: Usamos la variable del dropdown.
                          sexo: sexoSeleccionado,
                        );
                        Navigator.pop(context);
                        _cargarClientes(); // Recargar la lista
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cliente agregado'), backgroundColor: Colors.green));
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
                      }
                    }
                  },
                  child: const Text('Guardar'),
                ),
              ],
            );
          }
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List<Cliente>>(
        future: _clientesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
          final clientes = snapshot.data ?? [];
          if (clientes.isEmpty) return const Center(child: Text('No hay clientes. ¡Agrega uno!'));
          
          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: clientes.length,
            itemBuilder: (context, index) {
              final cliente = clientes[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                    child: Text(cliente.nombre.substring(0, 1), style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold)),
                  ),
                  title: Text(cliente.nombre, style: const TextStyle(fontWeight: FontWeight.w600)),
                  // <-- CAMBIO: Mostramos la ciudad y el sexo en el subtítulo.
                  subtitle: Text('Ciudad: ${cliente.ciudad ?? 'N/A'} • Sexo: ${cliente.sexo ?? 'N/A'}'),
                  trailing: Text('Edad: ${cliente.edad ?? 'N/A'}'),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _mostrarDialogoAgregarCliente,
        tooltip: 'Agregar Cliente',
        child: const Icon(Icons.add),
      ),
    );
  }
}