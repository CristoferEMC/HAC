import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme.dart';
import '../../../models/helado.dart';
import '../../../data/mock_data.dart';

class CatalogoView extends StatefulWidget {
  final VoidCallback onDataChanged;
  const CatalogoView({super.key, required this.onDataChanged});

  @override
  State<CatalogoView> createState() => _CatalogoViewState();
}

class _CatalogoViewState extends State<CatalogoView> {
  final List<String> _categorias = ['Frutal', 'Tropical', 'Especial'];

  void _mostrarModalAgregarSabor() {
    final formKey = GlobalKey<FormState>();
    final nombreController = TextEditingController();
    final descripcionController = TextEditingController();
    final precioController = TextEditingController();
    final stockController = TextEditingController();
    String categoriaSeleccionada = 'Frutal';
    String imagenUrl = 'assets/logo_chilcanito.png'; // default placeholder

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              title: Text(
                'Agregar Nuevo Sabor',
                style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: AppTheme.textDark),
              ),
              content: SizedBox(
                width: 500,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: nombreController,
                          decoration: _inputDeco('Nombre del Helado', Icons.icecream_outlined),
                          validator: (v) => v!.isEmpty ? 'Ingrese un nombre' : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: descripcionController,
                          maxLines: 2,
                          decoration: _inputDeco('Descripción Comercial', Icons.description_outlined),
                          validator: (v) => v!.isEmpty ? 'Ingrese una descripción' : null,
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: precioController,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                decoration: _inputDeco('Precio (S/)', Icons.attach_money_rounded),
                                validator: (v) {
                                  if (v!.isEmpty) return 'Ingrese precio';
                                  if (double.tryParse(v) == null) return 'Número inválido';
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: TextFormField(
                                controller: stockController,
                                keyboardType: TextInputType.number,
                                decoration: _inputDeco('Stock Inicial', Icons.inventory_2_outlined),
                                validator: (v) {
                                  if (v!.isEmpty) return 'Ingrese stock';
                                  if (int.tryParse(v) == null) return 'Número inválido';
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: categoriaSeleccionada,
                          decoration: _inputDeco('Categoría', Icons.category_outlined),
                          items: _categorias
                              .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                              .toList(),
                          onChanged: (val) {
                            setModalState(() => categoriaSeleccionada = val!);
                          },
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: imagenUrl,
                          decoration: _inputDeco('Imagen Ilustrativa', Icons.image_outlined),
                          items: const [
                            DropdownMenuItem(value: 'assets/logo_chilcanito.png', child: Text('Logo Chilcanito')),
                            DropdownMenuItem(value: 'assets/fruta_fresa.jpg', child: Text('Fresa')),
                            DropdownMenuItem(value: 'assets/fruta_guanabana.png', child: Text('Guanábana')),
                            DropdownMenuItem(value: 'assets/fruta_higo.png', child: Text('Higo')),
                            DropdownMenuItem(value: 'assets/fruta_lucuma.png', child: Text('Lúcuma')),
                            DropdownMenuItem(value: 'assets/fruta_mango.png', child: Text('Mango')),
                            DropdownMenuItem(value: 'assets/fruta_maracuya.png', child: Text('Maracuyá')),
                            DropdownMenuItem(value: 'assets/fruta_platano.jpg', child: Text('Plátano')),
                          ],
                          onChanged: (val) {
                            setModalState(() => imagenUrl = val!);
                          },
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
                    backgroundColor: AppTheme.primaryPink,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      final newId = 'h${catalogoHelados.length + 1}';
                      final nuevoHelado = Helado(
                        id: newId,
                        nombre: nombreController.text.trim(),
                        descripcion: descripcionController.text.trim(),
                        precio: double.parse(precioController.text.trim()),
                        imagen: imagenUrl,
                        categoria: categoriaSeleccionada,
                        stock: int.parse(stockController.text.trim()),
                      );

                      setState(() {
                        catalogoHelados.add(nuevoHelado);
                      });
                      widget.onDataChanged();
                      Navigator.pop(ctx);
                      
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${nuevoHelado.nombre} agregado al catálogo con éxito.'),
                          backgroundColor: AppTheme.primaryGreen,
                        ),
                      );
                    }
                  },
                  child: const Text('Agregar'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _mostrarModalEditarSabor(Helado helado) {
    final formKey = GlobalKey<FormState>();
    final nombreController = TextEditingController(text: helado.nombre);
    final descripcionController = TextEditingController(text: helado.descripcion);
    final precioController = TextEditingController(text: helado.precio.toString());
    final stockController = TextEditingController(text: helado.stock.toString());
    String categoriaSeleccionada = helado.categoria;
    String imagenUrl = helado.imagen;

    // Check if the current image is valid, otherwise set default
    const validImages = [
      'assets/logo_chilcanito.png',
      'assets/fruta_fresa.jpg',
      'assets/fruta_guanabana.png',
      'assets/fruta_higo.png',
      'assets/fruta_lucuma.png',
      'assets/fruta_mango.png',
      'assets/fruta_maracuya.png',
      'assets/fruta_platano.jpg'
    ];
    if (!validImages.contains(imagenUrl)) {
      imagenUrl = 'assets/logo_chilcanito.png';
    }

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              title: Text(
                'Editar Sabor: ${helado.nombre}',
                style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: AppTheme.textDark),
              ),
              content: SizedBox(
                width: 500,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: nombreController,
                          decoration: _inputDeco('Nombre del Helado', Icons.icecream_outlined),
                          validator: (v) => v!.isEmpty ? 'Ingrese un nombre' : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: descripcionController,
                          maxLines: 2,
                          decoration: _inputDeco('Descripción Comercial', Icons.description_outlined),
                          validator: (v) => v!.isEmpty ? 'Ingrese una descripción' : null,
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: precioController,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                decoration: _inputDeco('Precio (S/)', Icons.attach_money_rounded),
                                validator: (v) {
                                  if (v!.isEmpty) return 'Ingrese precio';
                                  if (double.tryParse(v) == null) return 'Número inválido';
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: TextFormField(
                                controller: stockController,
                                keyboardType: TextInputType.number,
                                decoration: _inputDeco('Stock Disponible', Icons.inventory_2_outlined),
                                validator: (v) {
                                  if (v!.isEmpty) return 'Ingrese stock';
                                  if (int.tryParse(v) == null) return 'Número inválido';
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: categoriaSeleccionada,
                          decoration: _inputDeco('Categoría', Icons.category_outlined),
                          items: _categorias
                              .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                              .toList(),
                          onChanged: (val) {
                            setModalState(() => categoriaSeleccionada = val!);
                          },
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: imagenUrl,
                          decoration: _inputDeco('Imagen Ilustrativa', Icons.image_outlined),
                          items: validImages
                              .map((img) => DropdownMenuItem(value: img, child: Text(img.split('/').last.split('.').first.toUpperCase())))
                              .toList(),
                          onChanged: (val) {
                            setModalState(() => imagenUrl = val!);
                          },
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
                    backgroundColor: AppTheme.primaryPink,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      final idx = catalogoHelados.indexWhere((h) => h.id == helado.id);
                      if (idx != -1) {
                        setState(() {
                          catalogoHelados[idx] = Helado(
                            id: helado.id,
                            nombre: nombreController.text.trim(),
                            descripcion: descripcionController.text.trim(),
                            precio: double.parse(precioController.text.trim()),
                            imagen: imagenUrl,
                            categoria: categoriaSeleccionada,
                            stock: int.parse(stockController.text.trim()),
                          );
                        });
                        widget.onDataChanged();
                      }
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Sabor ${nombreController.text} actualizado.'),
                          backgroundColor: Colors.blue[600],
                        ),
                      );
                    }
                  },
                  child: const Text('Guardar'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _eliminarSabor(Helado helado) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Eliminar Sabor', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Text('¿Está seguro de que desea eliminar "${helado.nombre}" del catálogo?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancelar', style: TextStyle(color: Colors.grey[600])),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
            onPressed: () {
              setState(() {
                catalogoHelados.removeWhere((h) => h.id == helado.id);
              });
              widget.onDataChanged();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Sabor "${helado.nombre}" eliminado con éxito.'),
                  backgroundColor: AppTheme.error,
                ),
              );
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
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

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final isNarrow = constraints.maxWidth < 500;
            final headerText = Text(
              '${catalogoHelados.length} Sabores Activos',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppTheme.textDark,
              ),
            );
            final addButton = ElevatedButton.icon(
              onPressed: _mostrarModalAgregarSabor,
              icon: const Icon(Icons.add_rounded, color: Colors.white),
              label: Text(
                'Agregar Sabor',
                style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryPink,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 2,
              ),
            );

            if (isNarrow) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  headerText,
                  const SizedBox(height: 16),
                  addButton,
                ],
              );
            } else {
              return Row(
                children: [
                  Expanded(child: headerText),
                  const SizedBox(width: 16),
                  addButton,
                ],
              );
            }
          },
        ),
        const SizedBox(height: 24),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: constraints.maxWidth),
                  child: DataTable(
                headingRowColor: WidgetStateProperty.all(const Color(0xFFF9FAFC)),
                headingTextStyle: GoogleFonts.poppins(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: Colors.grey[700],
                ),
                dataTextStyle: GoogleFonts.poppins(
                  fontWeight: FontWeight.w500,
                  fontSize: 13,
                  color: AppTheme.textDark,
                ),
                columnSpacing: 24,
                columns: const [
                  DataColumn(label: Text('SABOR')),
                  DataColumn(label: Text('CATEGORÍA')),
                  DataColumn(label: Text('PRECIO')),
                  DataColumn(label: Text('STOCK')),
                  DataColumn(label: Text('ESTADO')),
                  DataColumn(label: Text('ACCIONES')),
                ],
                rows: catalogoHelados
                    .map(
                      (h) => DataRow(
                        cells: [
                          DataCell(
                            SizedBox(
                              width: 220,
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.asset(
                                      h.imagen,
                                      width: 44,
                                      height: 44,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) {
                                        return Container(
                                          width: 44,
                                          height: 44,
                                          color: Colors.pink[50],
                                          child: const Icon(Icons.icecream_outlined, color: AppTheme.primaryPink),
                                        );
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          h.nombre,
                                          style: const TextStyle(fontWeight: FontWeight.bold),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          h.id.toUpperCase(),
                                          style: TextStyle(color: Colors.grey[400], fontSize: 10),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          DataCell(
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: (h.categoria == 'Frutal'
                                        ? AppTheme.primaryPink
                                        : h.categoria == 'Tropical'
                                            ? AppTheme.primaryGreen
                                            : Colors.orange)
                                    .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                h.categoria,
                                style: TextStyle(
                                  color: h.categoria == 'Frutal'
                                      ? AppTheme.primaryPink
                                      : h.categoria == 'Tropical'
                                          ? AppTheme.primaryGreen
                                          : Colors.orange[800],
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          DataCell(Text('S/ ${h.precio.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold))),
                          DataCell(Text('${h.stock} Unidades')),
                          DataCell(
                            SizedBox(
                              width: 130,
                              child: Row(
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: h.stock > 10
                                          ? AppTheme.primaryGreen
                                          : h.stock > 0
                                              ? Colors.orange
                                              : AppTheme.error,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      h.stock > 10
                                          ? 'Disponible'
                                          : h.stock > 0
                                              ? 'Stock Crítico'
                                              : 'Agotado',
                                      style: TextStyle(
                                        color: h.stock > 10
                                            ? AppTheme.primaryGreen
                                            : h.stock > 0
                                                ? Colors.orange[800]
                                                : AppTheme.error,
                                        fontWeight: FontWeight.w700,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          DataCell(
                            SizedBox(
                              width: 100,
                              child: Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit_rounded, color: Colors.blue),
                                    tooltip: 'Editar sabor',
                                    onPressed: () => _mostrarModalEditarSabor(h),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_rounded, color: AppTheme.error),
                                    tooltip: 'Eliminar sabor',
                                    onPressed: () => _eliminarSabor(h),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                    .toList(),
              ),
            ),
          );
        },
      ),
    ),
      ],
    );
  }
}
