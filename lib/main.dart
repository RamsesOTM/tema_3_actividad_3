import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:math';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tema 3 Actividad 3 - Dashboard IoT',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const DashboardPage(),
    );
  }
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  // Datos simulados en tiempo real
  double _temperatura = 22.5;
  double _humedad = 45.0;
  double _co2 = 400.0;
  
  // Datos para el gráfico de línea
  final List<FlSpot> _spots = [];
  int _contadorPuntos = 0;
  
  // Control para simulación de stream
  late Timer _timer;
  bool _isUpdating = true;

  @override
  void initState() {
    super.initState();
    // Inicializar puntos del gráfico
    _initChartData();
    // Iniciar timer para actualización en tiempo real
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateData();
    });
  }

  void _initChartData() {
    // Generar datos iniciales para el gráfico
    final random = Random();
    for (int i = 0; i < 10; i++) {
      _spots.add(FlSpot(i.toDouble(), (20 + random.nextDouble() * 15).toDouble()));
    }
    _contadorPuntos = 10;
  }

  void _updateData() {
    setState(() {
      // Simular nueva lectura de sensores IoT
      _temperatura = (20 + (randomNum() * 15)).toStringAsFixed(1);
      _humedad = (40 + (randomNum() * 20)).toStringAsFixed(1);
      _co2 = (400 + (randomNum() * 300)).toStringAsFixed(0);
      
      // Agregar nuevo punto al gráfico (mantenemos solo los últimos 15 puntos)
      if (_contadorPuntos < 15) {
        _spots.add(FlSpot(_contadorPuntos.toDouble(), double.parse(_temperatura)));
        _contadorPuntos++;
      } else {
        // Reemplazar datos antiguos para efecto de ventana deslizante
        // Aquí en un caso real usaríamos un queue o list con remoción
      }
    });
  }

  double randomNum() => Random().nextDouble();

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Dashboard Smart-Environment IoT'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Tarjetas de estado en tiempo real
            _buildSensorCard(
              icon: Icons.thermostat,
              label: 'Temperatura',
              value: _temperatura,
              unit: '°C',
              color: Colors.red,
            ),
            const SizedBox(height: 12),
            _buildSensorCard(
              icon: Icons.water_drop,
              label: 'Humedad',
              value: _humedad,
              unit: '%',
              color: Colors.blue,
            ),
            const SizedBox(height: 12),
            _buildSensorCard(
              icon: Icons.cloud,
              label: 'CO₂',
              value: _co2,
              unit: 'ppm',
              color: Colors.green,
            ),
            const SizedBox(height: 24),

            // Gráfico de temperatura en tiempo real
            const Text(
              'Historial de Temperatura (Últimos 15 segundos)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildLineChart(),
            const SizedBox(height: 24),

            // Gráfico de barras estado actual
            const Text(
              'Estado Actual de Sensores',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildBarChart(),
          ],
        ),
      ),
    );
  }

  // Tarjeta para mostrar cada sensor
  Widget _buildSensorCard({
    required IconData icon,
    required String label,
    required String value,
    required String unit,
    required Color color,
  }) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 28),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                    Text(
                      '$value $unit',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: color, width: 1),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
          ],
        ),
      ),
    );
  }

  // Gráfico de línea animado
  Widget _buildLineChart() {
    return SizedBox(
      height: 200,
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: true),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                getTitlesWidget: (value, meta) {
                  if (value.toInt() % 5 == 0) {
                    return Text(
                      '${value.toInt()}°C',
                      style: const TextStyle(fontSize: 10, color: Colors.grey),
                    );
                  }
                  return const Text('', style: TextStyle(fontSize: 10));
                },
              ),
            ),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 32,
                getTitlesWidget: (value, meta) {
                  return Text(
                    '${value.toInt()}s',
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: true),
          minY: 15,
          maxY: 35,
          maxX: 15,
          minX: 0,
          lineBarsData: [
            LineChartBarData(
              spots: _spots,
              isCurved: true,
              color: Colors.red,
              barWidth: 3,
              belowBarData: BarData(show: false),
              dotData: FlDotData(
                show: true,
                checkToShowDot: (spot, idx) => idx == _spots.length - 1,
                getDotColor: (spot, idx) => Colors.red,
                getDotPainter: (spot, idx, _) => FlDotCirclePainter(
                  radius: 4,
                  color: Colors.red,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Gráfico de barras para estados actuales
  Widget _buildBarChart() {
    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          gridData: const FlGridData(show: true),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 32,
                getTitlesWidget: (value, meta) {
                  final labels = ['Temperatura', 'Humedad', 'CO₂'];
                  return Text(
                    labels[value.toInt()],
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  );
                },
              ),
            ),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: true),
          barGroups: [
            BarChartGroupData(
              x: 0,
              barRods: [
                BarChartRodData(
                  toY: double.parse(_temperatura),
                  color: Colors.red,
                  width: 16,
                ),
              ],
            ),
            BarChartGroupData(
              x: 1,
              barRods: [
                BarChartRodData(
                  toY: double.parse(_humedad),
                  color: Colors.blue,
                  width: 16,
                ),
              ],
            ),
            BarChartGroupData(
              x: 2,
              barRods: [
                BarChartRodData(
                  toY: double.parse(_co2) / 100,
                  color: Colors.green,
                  width: 16,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}