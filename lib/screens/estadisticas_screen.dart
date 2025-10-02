// lib/screens/estadisticas_screen.dart

import 'package:casopractico/main.dart';
import 'package:flutter/material.dart';
import '../services/database_service.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:animate_do/animate_do.dart';

class EstadisticasScreen extends StatefulWidget {
  const EstadisticasScreen({super.key});

  @override
  State<EstadisticasScreen> createState() => _EstadisticasScreenState();
}

class _EstadisticasScreenState extends State<EstadisticasScreen> {
  // --- PROPIEDADES Y VARIABLES DE ESTADO ---

  final DatabaseService _dbService = DatabaseService();
  final currencyFormatter = NumberFormat.currency(locale: 'en_US', symbol: '\$');
  RealtimeChannel? _ventasChannel;

  // Lógica para asignar colores dinámicos a la gráfica
  final List<Color> _coloresBase = [
    Colors.blue.shade400,
    Colors.red.shade400,
    Colors.green.shade400,
    Colors.orange.shade400,
    Colors.purple.shade400,
    Colors.teal.shade400,
    Colors.pink.shade300,
    Colors.amber.shade600,
  ];
  final Map<String, Color> _coloresPorCategoria = {};
  int _nextColorIndex = 0;

  // --- MÉTODOS DE CICLO DE VIDA ---

  @override
  void initState() {
    super.initState();
    _setupVentasSubscription();
  }

  @override
  void dispose() {
    if (_ventasChannel != null) {
      supabase.removeChannel(_ventasChannel!);
    }
    super.dispose();
  }

  // --- MÉTODOS DE LÓGICA ---

  void _setupVentasSubscription() {
    _ventasChannel = supabase.channel('public:ventas');
    _ventasChannel!.onPostgresChanges(
      event: PostgresChangeEvent.insert,
      schema: 'public',
      table: 'ventas',
      callback: (payload) {
        if (mounted) {
          setState(() {});
        }
      },
    ).subscribe();
  }

  Color _getColorForCategory(String categoria) {
    if (!_coloresPorCategoria.containsKey(categoria)) {
      _coloresPorCategoria[categoria] =
          _coloresBase[_nextColorIndex % _coloresBase.length];
      _nextColorIndex++;
    }
    return _coloresPorCategoria[categoria]!;
  }

  // --- MÉTODO PRINCIPAL DE CONSTRUCCIÓN DE UI ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {});
        },
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            _buildPieChartCard(),
            const SizedBox(height: 24),
            Text(
              "Métricas Clave",
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildNumericCard(
                  title: 'Ventas del Mes',
                  future: _dbService.getTotalVentasMesActual(),
                  formatter: (value) => currencyFormatter.format(value),
                  icon: Icons.trending_up,
                  iconColor: Colors.green,
                ),
                _buildNameValueCard(
                  title: 'Cliente VIP',
                  future: _dbService.getClienteMayorGasto(),
                  nameKey: 'nombre_cliente',
                  valueKey: 'gasto_total',
                  formatter: (value) => currencyFormatter.format(value),
                  icon: Icons.star,
                  iconColor: Colors.orange,
                ),
                _buildNameValueCard(
                  title: 'Más Vendido',
                  future: _dbService.getProductoMasVendido(),
                  nameKey: 'nombre_producto',
                  valueKey: 'numero_de_ventas',
                  formatter: (value) => '${value.toInt()} unidades.',
                  icon: Icons.local_fire_department,
                  iconColor: Colors.red,
                ),
                _buildNumericCard(
                  title: 'Gasto Promedio',
                  future: _dbService.getPromedioGastoPorCliente(),
                  formatter: (value) => currencyFormatter.format(value),
                  icon: Icons.account_balance_wallet,
                  iconColor: Colors.blueAccent,
                ),
                _buildListCard(
                  title: 'Clientes por Ciudad',
                  future: _dbService.getClientesPorCiudad(),
                  icon: Icons.location_city,
                  iconColor: Colors.purple,
                  itemBuilder: (item) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              item['ciudad'] ?? 'N/A',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                          Text(
                            '${item['numero_de_clientes']} clientes',
                            style: const TextStyle(
                                fontSize: 13, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                _buildListCard(
                  title: 'Ventas por Categoría',
                  future: _dbService.getVentasPorCategoria(),
                  icon: Icons.category,
                  iconColor: Colors.teal,
                  itemBuilder: (item) {
                    final total =
                        currencyFormatter.format(item['total_por_categoria']);
                    final porcentaje =
                        '${(item['porcentaje_del_total'] as num).toStringAsFixed(1)}%';
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Text(
                              item['categoria'] ?? 'N/A',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                total,
                                style: const TextStyle(
                                    fontSize: 13, fontWeight: FontWeight.bold),
                              ),
                              Text(
                                porcentaje,
                                style: TextStyle(
                                    fontSize: 11, color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // --- WIDGETS DE AYUDA PARA LA UI ---

  Widget _buildPieChartCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Distribución por Categoría",
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 20),
            FutureBuilder<List<Map<String, dynamic>>>(
              future: _dbService.getVentasPorCategoria(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SizedBox(
                      height: 200,
                      child: Center(child: CircularProgressIndicator()));
                }
                if (snapshot.hasError) {
                  return const SizedBox(
                      height: 200,
                      child: Center(child: Text('Error al cargar datos')));
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const SizedBox(
                      height: 200,
                      child: Center(child: Text('No hay ventas para mostrar')));
                }

                final data = snapshot.data!;
                return Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: PieChart(
                          PieChartData(
                            pieTouchData: PieTouchData(
                                touchCallback: (event, pieTouchResponse) {}),
                            borderData: FlBorderData(show: false),
                            sectionsSpace: 2,
                            centerSpaceRadius: 40,
                            sections: data.map((item) {
                              final porcentaje =
                                  (item['porcentaje_del_total'] as num)
                                      .toDouble();
                              return PieChartSectionData(
                                color: _getColorForCategory(item['categoria']),
                                value: porcentaje,
                                title: '${porcentaje.toStringAsFixed(0)}%',
                                radius: 50,
                                titleStyle: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      flex: 1,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: data.map((item) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4.0),
                            child: Row(
                              children: [
                                Container(
                                    width: 12,
                                    height: 12,
                                    color: _getColorForCategory(
                                        item['categoria'])),
                                const SizedBox(width: 8),
                                Flexible(
                                    child: Text(item['categoria'],
                                        overflow: TextOverflow.ellipsis)),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNumericCard(
      {required String title,
      required Future<double> future,
      required String Function(double) formatter,
      required IconData icon,
      required Color iconColor}) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            FadeInUp(
              duration: const Duration(milliseconds: 500),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 32, color: iconColor),
              ),
            ),
            const SizedBox(height: 16),
            FutureBuilder<double>(
              future: future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const CircularProgressIndicator(strokeWidth: 2);
                }
                if (snapshot.hasError) {
                  return const Icon(Icons.error_outline, color: Colors.red);
                }
                final value = snapshot.data ?? 0.0;
                return Column(
                  children: [
                    Text(
                      formatter(value),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style:
                          TextStyle(color: Colors.grey.shade600, fontSize: 14),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNameValueCard(
      {required String title,
      required Future<Map<String, dynamic>> future,
      required String nameKey,
      required String valueKey,
      required String Function(dynamic) formatter,
      required IconData icon,
      required Color iconColor}) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ZoomIn(
              duration: const Duration(milliseconds: 500),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 32, color: iconColor),
              ),
            ),
            const SizedBox(height: 16),
            FutureBuilder<Map<String, dynamic>>(
              future: future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const CircularProgressIndicator(strokeWidth: 2);
                }
                if (snapshot.hasError) {
                  return const Icon(Icons.error_outline, color: Colors.red);
                }
                final name = snapshot.data?[nameKey]?.toString() ?? 'N/A';
                final value = snapshot.data?[valueKey] ?? 0;
                return Column(
                  children: [
                    Text(
                      name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      formatter(value),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16),
                    ),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style:
                          TextStyle(color: Colors.grey.shade600, fontSize: 12),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListCard({
    required String title,
    required Future<List<Map<String, dynamic>>> future,
    required IconData icon,
    required Color iconColor,
    required Widget Function(Map<String, dynamic>) itemBuilder,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 24, color: iconColor),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                      color: Colors.grey.shade800,
                      fontWeight: FontWeight.bold,
                      fontSize: 16),
                ),
              ],
            ),
            const Divider(height: 16),
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                        child: CircularProgressIndicator(strokeWidth: 2));
                  }
                  if (snapshot.hasError) {
                    return const Icon(Icons.error_outline, color: Colors.red);
                  }
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(child: Text('Sin datos'));
                  }

                  final items = snapshot.data!;
                  return ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (context, index) => itemBuilder(items[index]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}