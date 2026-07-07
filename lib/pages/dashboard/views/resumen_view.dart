import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/theme.dart';
import '../../../data/mock_data.dart';
import '../../../widgets/stat_card.dart';

class ResumenView extends StatelessWidget {
  final bool isMobile;
  const ResumenView({super.key, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    // 1. Calculate stats dynamically
    final DateTime today = DateTime.now();
    final ventasHoy = ventasSimuladas.where((v) {
      return v.fecha.day == today.day &&
             v.fecha.month == today.month &&
             v.fecha.year == today.year;
    }).toList();

    final ingresosHoy = ventasHoy.fold(0.0, (sum, v) => sum + v.total);
    final pedidosNuevos = ventasHoy.length;

    return Column(
      children: [
        // Stat Cards Grid
        GridView.count(
          crossAxisCount: isMobile ? 2 : 4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 24,
          mainAxisSpacing: 24,
          childAspectRatio: isMobile ? 1.2 : 1.6,
          children: [
            StatCard(
              title: 'Ingresos Hoy',
              value: 'S/ ${ingresosHoy.toStringAsFixed(2)}',
              icon: Icons.payments_rounded,
              color: AppTheme.primaryPink,
              trend: '+${ventasHoy.isNotEmpty ? (ingresosHoy > 0 ? "15" : "0") : "0"}%',
            ),
            StatCard(
              title: 'Pedidos Nuevos',
              value: '$pedidosNuevos',
              icon: Icons.shopping_basket_rounded,
              color: AppTheme.primaryGreen,
              trend: '+${pedidosNuevos > 0 ? "12" : "0"}%',
            ),
            const StatCard(
              title: 'Valoración',
              value: '4.8/5',
              icon: Icons.star_rounded,
              color: Colors.black87,
              trend: '+2%',
            ),
            const StatCard(
              title: 'Conversión',
              value: '68%',
              icon: Icons.trending_up_rounded,
              color: AppTheme.primaryPink,
              trend: '+5%',
            ),
          ],
        ),
        const SizedBox(height: 40),
        
        // Charts section
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: _cardWrapper(
                'Rendimiento de Ventas por Sabor (Unidades)',
                _buildFlavorPerformanceDynamic(),
              ),
            ),
            if (!isMobile) const SizedBox(width: 24),
            if (!isMobile)
              Expanded(
                flex: 1,
                child: _cardWrapper(
                  'Distribución por Categorías',
                  _buildCategoryPieDynamic(),
                ),
              ),
          ],
        ),
        
        if (isMobile) ...[
          const SizedBox(height: 40),
          _cardWrapper(
            'Distribución por Categorías',
            _buildCategoryPieDynamic(),
          ),
        ],

        const SizedBox(height: 40),
        
        // Recent Activity List
        Align(
          alignment: Alignment.centerLeft,
          child: SizedBox(
            width: 550,
            child: _cardWrapper('Actividad Reciente', _buildRecentListDynamic()),
          ),
        ),
      ],
    );
  }

  Widget _cardWrapper(String title, Widget child) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 24,
                decoration: BoxDecoration(
                  color: AppTheme.primaryPink,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textDark,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          child,
        ],
      ),
    );
  }

  Widget _buildFlavorPerformanceDynamic() {
    // Calculate total sales quantity for each flavor in the catalog
    final Map<String, int> flavorSales = {};
    for (var h in catalogoHelados) {
      flavorSales[h.id] = 0;
    }

    for (var v in ventasSimuladas) {
      for (var item in v.items) {
        flavorSales[item.helado.id] = (flavorSales[item.helado.id] ?? 0) + item.cantidad;
      }
    }

    // If all are zero, provide default mock visual guidelines for a thesis demo
    bool allZero = flavorSales.values.every((val) => val == 0);

    return SizedBox(
      height: 300,
      child: catalogoHelados.isEmpty
          ? const Center(child: Text('No hay helados para graficar'))
          : BarChart(
              BarChartData(
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    // Aquí cambias el color de fondo del cuadro (puedes usar Colors o AppTheme)
                    getTooltipColor: (group) => AppTheme.primaryPink.withOpacity(0.9),
                    tooltipPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    tooltipMargin: 8,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      return BarTooltipItem(
                        rod.toY.round().toString(),
                        const TextStyle(
                          color: Colors.white, // Color del texto dentro del tooltip
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      );
                    },
                  ),
                ),
                maxY: allZero ? 20 : (flavorSales.values.reduce((a, b) => a > b ? a : b).toDouble() + 5).clamp(10, 9999).toDouble(),
                barGroups: List.generate(
                  catalogoHelados.length,
                  (i) {
                    final flavor = catalogoHelados[i];
                    double value = allZero 
                        ? [15.0, 12.0, 18.0, 14.0, 10.0, 17.0, 11.0][i % 7]
                        : (flavorSales[flavor.id] ?? 0).toDouble();

                    return BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: value,
                          color: AppTheme.primaryPink,
                          width: 30,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                        ),
                      ],
                    );
                  },
                ),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (v, _) {
                        int idx = v.toInt();
                        if (idx < 0 || idx >= catalogoHelados.length) return const SizedBox();
                        final nameParts = catalogoHelados[idx].nombre.split(' ');
                        final label = nameParts.length > 2 ? nameParts.sublist(2).join(' ') : nameParts.last;
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            label,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Colors.grey,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
              ),
            ),
    );
  }

  Widget _buildCategoryPieDynamic() {
    // Count items sold per category
    double frutalCount = 0;
    double tropicalCount = 0;
    double especialCount = 0;

    for (var v in ventasSimuladas) {
      for (var item in v.items) {
        if (item.helado.categoria == 'Frutal') {
          frutalCount += item.cantidad;
        } else if (item.helado.categoria == 'Tropical') {
          tropicalCount += item.cantidad;
        } else if (item.helado.categoria == 'Especial') {
          especialCount += item.cantidad;
        }
      }
    }

    double total = frutalCount + tropicalCount + especialCount;
    if (total == 0) {
      // Default fallback mock values matching typical sales
      frutalCount = 40;
      tropicalCount = 35;
      especialCount = 25;
      total = 100;
    }

    final pFrutal = (frutalCount / total * 100);
    final pTropical = (tropicalCount / total * 100);
    final pEspecial = (especialCount / total * 100);

    return SizedBox(
      height: 300,
      child: PieChart(
        PieChartData(
          sectionsSpace: 4,
          centerSpaceRadius: 40,
          sections: [
            PieChartSectionData(
              value: pFrutal,
              title: '${pFrutal.toStringAsFixed(0)}%\nFrutal',
              color: AppTheme.primaryPink,
              radius: 60,
              titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
            ),
            PieChartSectionData(
              value: pTropical,
              title: '${pTropical.toStringAsFixed(0)}%\nTropical',
              color: AppTheme.primaryGreen,
              radius: 60,
              titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
            ),
            PieChartSectionData(
              value: pEspecial,
              title: '${pEspecial.toStringAsFixed(0)}%\nEspecial',
              color: Colors.orange,
              radius: 60,
              titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentListDynamic() {
    final recent = ventasSimuladas.take(5).toList();
    if (recent.isEmpty) {
      return const SizedBox(
        height: 100,
        child: Center(
          child: Text('No hay ventas recientes registradas.', style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic)),
        ),
      );
    }

    return Column(
      children: recent.map((v) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: Colors.grey[100]!)),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppTheme.primaryPink.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.receipt_rounded,
                  color: AppTheme.primaryPink,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pedido #${v.id} - ${v.cliente}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      'Pago con ${v.items.length} sabor(es)',
                      style: TextStyle(color: Colors.grey[400], fontSize: 12),
                    ),
                  ],
                ),
              ),
              Text(
                'S/ ${v.total.toStringAsFixed(2)}',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w800, color: AppTheme.textDark),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
