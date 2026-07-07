import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../core/theme.dart';
import '../../../models/helado.dart';
import '../../../models/venta.dart';
import '../../../data/mock_data.dart';

class VentasView extends StatefulWidget {
  final VoidCallback onDataChanged;
  const VentasView({super.key, required this.onDataChanged});

  @override
  State<VentasView> createState() => _VentasViewState();
}

class _VentasViewState extends State<VentasView> {
  String _ventasFilter = 'Todos';

  void _mostrarModalRegistrarVenta() {
    final formKey = GlobalKey<FormState>();
    final clienteController = TextEditingController();
    String metodoPago = 'Yape/Plin';
    
    // Items that will make up this new sale
    final List<CartItem> itemsDeVenta = [];
    
    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            double totalVenta = itemsDeVenta.fold(0.0, (sum, item) => sum + item.subtotal);

            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              title: Text(
                'Registrar Nueva Venta',
                style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: AppTheme.textDark),
              ),
              content: SizedBox(
                width: 600,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextFormField(
                          controller: clienteController,
                          decoration: _inputDeco('Nombre del Cliente', Icons.person_outline),
                          validator: (v) => v!.isEmpty ? 'Ingrese el nombre del cliente' : null,
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: metodoPago,
                          decoration: _inputDeco('Método de Pago', Icons.payments_outlined),
                          items: const [
                            DropdownMenuItem(value: 'Yape/Plin', child: Text('Yape / Plin')),
                            DropdownMenuItem(value: 'Efectivo', child: Text('Efectivo')),
                            DropdownMenuItem(value: 'Tarjeta', child: Text('Tarjeta de Crédito/Débito')),
                          ],
                          onChanged: (val) {
                            setModalState(() => metodoPago = val!);
                          },
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Text(
                              'Items de la Venta',
                              style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            const Spacer(),
                            TextButton.icon(
                              onPressed: () {
                                // Open dialog to select an ice cream and quantity
                                _mostrarModalSeleccionarHelado((itemSeleccionado) {
                                  setModalState(() {
                                    // Check if already exists in itemsDeVenta
                                    final existing = itemsDeVenta.where((item) => item.helado.id == itemSeleccionado.helado.id);
                                    if (existing.isNotEmpty) {
                                      existing.first.cantidad += itemSeleccionado.cantidad;
                                    } else {
                                      itemsDeVenta.add(itemSeleccionado);
                                    }
                                  });
                                });
                              },
                              icon: const Icon(Icons.add_circle_outline_rounded, color: AppTheme.primaryPink),
                              label: Text('Añadir Helado', style: TextStyle(color: AppTheme.primaryPink, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (itemsDeVenta.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(24),
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.grey[50],
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
                            ),
                            child: const Center(
                              child: Text(
                                'No se han añadido productos a la venta.',
                                style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
                              ),
                            ),
                          )
                        else
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: itemsDeVenta.length,
                            itemBuilder: (context, idx) {
                              final item = itemsDeVenta[idx];
                              return Card(
                                elevation: 0,
                                color: Colors.grey[50],
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: BorderSide(color: Colors.grey.withValues(alpha: 0.1)),
                                ),
                                margin: const EdgeInsets.symmetric(vertical: 4),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(item.helado.nombre, style: const TextStyle(fontWeight: FontWeight.bold)),
                                            Text(
                                              'S/ ${item.helado.precio.toStringAsFixed(2)} x ${item.cantidad}',
                                              style: TextStyle(color: Colors.grey[600], fontSize: 12),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        'S/ ${item.subtotal.toStringAsFixed(2)}',
                                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryPink),
                                      ),
                                      const SizedBox(width: 8),
                                      IconButton(
                                        icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.error),
                                        onPressed: () {
                                          setModalState(() {
                                            itemsDeVenta.removeAt(idx);
                                          });
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        const SizedBox(height: 24),
                        const Divider(),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Monto Total:', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700)),
                            Text(
                              'S/ ${totalVenta.toStringAsFixed(2)}',
                              style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w900, color: AppTheme.primaryPink),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text('Cancelar', style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.bold)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: itemsDeVenta.isEmpty
                      ? null
                      : () {
                          if (formKey.currentState!.validate()) {
                            // Calculate next ticket number based on existing IDs
                            final nextNum = ventasSimuladas.fold<int>(0, (max, v) {
                              final numStr = v.id.replaceAll(RegExp(r'[^0-9]'), '');
                              final num = int.tryParse(numStr) ?? 0;
                              return num > max ? num : max;
                            }) + 1;
                            final ticketNo = 'V-${nextNum.toString().padLeft(3, '0')}';
                            final nuevaVenta = Venta(
                              id: ticketNo,
                              fecha: DateTime.now(),
                              items: List.from(itemsDeVenta),
                              total: totalVenta,
                              cliente: clienteController.text.trim(),
                              estado: 'Completada',
                            );

                            setState(() {
                              // Add to end; display order is handled by sorting in build()
                              ventasSimuladas.add(nuevaVenta);
                              
                              // Decrement inventory stock
                              for (var item in itemsDeVenta) {
                                final catIdx = catalogoHelados.indexWhere((h) => h.id == item.helado.id);
                                if (catIdx != -1) {
                                  final oldHelado = catalogoHelados[catIdx];
                                  final newStock = (oldHelado.stock - item.cantidad).clamp(0, 99999);
                                  catalogoHelados[catIdx] = Helado(
                                    id: oldHelado.id,
                                    nombre: oldHelado.nombre,
                                    descripcion: oldHelado.descripcion,
                                    precio: oldHelado.precio,
                                    imagen: oldHelado.imagen,
                                    categoria: oldHelado.categoria,
                                    stock: newStock,
                                    disponible: newStock > 0,
                                  );
                                }
                              }
                            });

                            widget.onDataChanged();
                            Navigator.pop(ctx);

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Venta $ticketNo registrada con éxito.'),
                                backgroundColor: AppTheme.primaryGreen,
                              ),
                            );
                          }
                        },
                  child: const Text('Registrar Venta'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _mostrarModalSeleccionarHelado(Function(CartItem) onAdded) {
    Helado heladoSeleccionado = catalogoHelados.first;
    int cantidad = 1;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSubState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text('Seleccionar Helado'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<Helado>(
                    value: heladoSeleccionado,
                    decoration: _inputDeco('Sabor de Helado', Icons.icecream_outlined),
                    items: catalogoHelados
                        .map((h) => DropdownMenuItem(value: h, child: Text('${h.nombre} (S/ ${h.precio.toStringAsFixed(2)}) - Stock: ${h.stock}')))
                        .toList(),
                    onChanged: (val) {
                      setSubState(() => heladoSeleccionado = val!);
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        onPressed: cantidad > 1 ? () => setSubState(() => cantidad--) : null,
                        icon: const Icon(Icons.remove_circle_outline_rounded),
                        iconSize: 32,
                        color: AppTheme.primaryPink,
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$cantidad',
                          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                      IconButton(
                        onPressed: cantidad < heladoSeleccionado.stock
                            ? () => setSubState(() => cantidad++)
                            : null,
                        icon: const Icon(Icons.add_circle_outline_rounded),
                        iconSize: 32,
                        color: AppTheme.primaryPink,
                      ),
                    ],
                  ),
                  if (heladoSeleccionado.stock == 0)
                    const Padding(
                      padding: EdgeInsets.only(top: 8.0),
                      child: Text(
                        '¡SIN STOCK DISPONIBLE!',
                        style: TextStyle(color: AppTheme.error, fontWeight: FontWeight.bold),
                      ),
                    ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text('Cerrar', style: TextStyle(color: Colors.grey[600])),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryPink,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: heladoSeleccionado.stock > 0
                      ? () {
                          onAdded(CartItem(helado: heladoSeleccionado, cantidad: cantidad));
                          Navigator.pop(ctx);
                        }
                      : null,
                  child: const Text('Añadir'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  InputDecoration _inputDeco(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: AppTheme.primaryPink),
      labelStyle: TextStyle(color: Colors.grey[600]),
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: AppTheme.primaryPink, width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
        borderRadius: BorderRadius.circular(12),
      ),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  Widget _filterBadge(String label, bool sel, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: sel ? AppTheme.primaryPink : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: sel ? AppTheme.primaryPink : Colors.grey.withValues(alpha: 0.15),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: sel ? Colors.white : Colors.grey[600],
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }

  Widget _statusChip(String status) {
    final color = status == 'Completada'
        ? AppTheme.primaryGreen
        : status == 'Pendiente'
            ? AppTheme.warning
            : AppTheme.error;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w800,
          fontSize: 11,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredVentas = ventasSimuladas
        .where((v) => _ventasFilter == 'Todos' || v.estado == _ventasFilter)
        .toList()
      ..sort((a, b) => b.fecha.compareTo(a.fecha)); // Más reciente primero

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
          LayoutBuilder(
            builder: (context, constraints) {
              final isNarrow = constraints.maxWidth < 600;
              final headerRow = Row(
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
                      'Historial de Ventas',
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textDark,
                      ),
                    ),
                  ),
                ],
              );
              final registerButton = ElevatedButton.icon(
                onPressed: _mostrarModalRegistrarVenta,
                icon: const Icon(Icons.add_shopping_cart_rounded, color: Colors.white),
                label: Text(
                  'Registrar Venta',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGreen,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 2,
                ),
              );

              if (isNarrow) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    headerRow,
                    const SizedBox(height: 16),
                    registerButton,
                  ],
                );
              } else {
                return Row(
                  children: [
                    Expanded(child: headerRow),
                    const SizedBox(width: 16),
                    registerButton,
                  ],
                );
              }
            },
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              _filterBadge(
                'Todos',
                _ventasFilter == 'Todos',
                () => setState(() => _ventasFilter = 'Todos'),
              ),
              _filterBadge(
                'Completada',
                _ventasFilter == 'Completada',
                () => setState(() => _ventasFilter = 'Completada'),
              ),
              _filterBadge(
                'Pendiente',
                _ventasFilter == 'Pendiente',
                () => setState(() => _ventasFilter = 'Pendiente'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
              borderRadius: BorderRadius.circular(16),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: MediaQuery.of(context).size.width - 360),
                child: DataTable(
                  headingRowColor: WidgetStateProperty.all(const Color(0xFFF9FAFC)),
                  columns: const [
                    DataColumn(label: Text('Nº TICKET')),
                    DataColumn(label: Text('FECHA')),
                    DataColumn(label: Text('CLIENTE')),
                    DataColumn(label: Text('SABORES / CANTIDAD')),
                    DataColumn(label: Text('TOTAL')),
                    DataColumn(label: Text('ESTADO')),
                  ],
                  rows: filteredVentas
                      .map(
                        (v) => DataRow(
                          cells: [
                            DataCell(
                              Text(
                                v.id,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                            DataCell(
                              Text(DateFormat('dd MMM yyyy, hh:mm a').format(v.fecha)),
                            ),
                            DataCell(Text(v.cliente)),
                            DataCell(
                              Text(
                                v.items.isEmpty 
                                    ? 'Sin items'
                                    : v.items.map((item) => '${item.helado.nombre} (${item.cantidad})').join(', '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            DataCell(Text('S/ ${v.total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold))),
                            DataCell(_statusChip(v.estado)),
                          ],
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
