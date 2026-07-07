import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme.dart';
import '../../../models/profile.dart';
import '../../../data/mock_data.dart';

class RolesView extends StatefulWidget {
  final VoidCallback onDataChanged;
  const RolesView({super.key, required this.onDataChanged});

  @override
  State<RolesView> createState() => _RolesViewState();
}

class _RolesViewState extends State<RolesView> {
  final List<String> _roles = ['administrador', 'vendedor', 'usuario'];

  void _mostrarModalAgregarUsuario() {
    final formKey = GlobalKey<FormState>();
    final nombresController = TextEditingController();
    final apellidosController = TextEditingController();
    final celularController = TextEditingController();
    final dniController = TextEditingController();
    final emailController = TextEditingController();
    String rolSeleccionado = 'usuario';

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              title: Text(
                'Registrar Nuevo Usuario',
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
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: nombresController,
                                decoration: _inputDeco('Nombres', Icons.person_outline),
                                validator: (v) => v!.isEmpty ? 'Requerido' : null,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: TextFormField(
                                controller: apellidosController,
                                decoration: _inputDeco('Apellidos', Icons.person_outline),
                                validator: (v) => v!.isEmpty ? 'Requerido' : null,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: _inputDeco('Correo Electrónico', Icons.email_outlined),
                          validator: (v) {
                            if (v!.isEmpty) return 'Requerido';
                            if (!v.contains('@')) return 'Email inválido';
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: celularController,
                                keyboardType: TextInputType.phone,
                                decoration: _inputDeco('Celular', Icons.phone_android_rounded),
                                validator: (v) => v!.length != 9 ? '9 dígitos' : null,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: TextFormField(
                                controller: dniController,
                                keyboardType: TextInputType.number,
                                decoration: _inputDeco('DNI', Icons.badge_outlined),
                                validator: (v) => v!.length != 8 ? '8 dígitos' : null,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: rolSeleccionado,
                          decoration: _inputDeco('Rol del Usuario', Icons.lock_person_outlined),
                          items: _roles
                              .map((rol) => DropdownMenuItem(
                                    value: rol,
                                    child: Text(rol.toUpperCase()),
                                  ))
                              .toList(),
                          onChanged: (val) {
                            setModalState(() => rolSeleccionado = val!);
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
                      final newId = 'u${usuariosSimulados.length + 1}';
                      final nuevoUsuario = UserProfile(
                        id: newId,
                        nombres: nombresController.text.trim(),
                        apellidos: apellidosController.text.trim(),
                        celular: celularController.text.trim(),
                        dni: dniController.text.trim(),
                        email: emailController.text.trim(),
                        rol: rolSeleccionado,
                      );

                      setState(() {
                        usuariosSimulados.add(nuevoUsuario);
                      });
                      widget.onDataChanged();
                      Navigator.pop(ctx);
                      
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Usuario "${nuevoUsuario.nombres}" registrado como ${rolSeleccionado.toUpperCase()}.'),
                          backgroundColor: AppTheme.primaryGreen,
                        ),
                      );
                    }
                  },
                  child: const Text('Registrar'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _mostrarModalEditarUsuario(UserProfile user) {
    final formKey = GlobalKey<FormState>();
    final nombresController = TextEditingController(text: user.nombres);
    final apellidosController = TextEditingController(text: user.apellidos);
    final celularController = TextEditingController(text: user.celular);
    final dniController = TextEditingController(text: user.dni);
    final emailController = TextEditingController(text: user.email);
    String rolSeleccionado = user.rol;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              title: Text(
                'Editar Usuario: ${user.nombres}',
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
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: nombresController,
                                decoration: _inputDeco('Nombres', Icons.person_outline),
                                validator: (v) => v!.isEmpty ? 'Requerido' : null,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: TextFormField(
                                controller: apellidosController,
                                decoration: _inputDeco('Apellidos', Icons.person_outline),
                                validator: (v) => v!.isEmpty ? 'Requerido' : null,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: _inputDeco('Correo Electrónico', Icons.email_outlined),
                          validator: (v) {
                            if (v!.isEmpty) return 'Requerido';
                            if (!v.contains('@')) return 'Email inválido';
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: celularController,
                                keyboardType: TextInputType.phone,
                                decoration: _inputDeco('Celular', Icons.phone_android_rounded),
                                validator: (v) => v!.length != 9 ? '9 dígitos' : null,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: TextFormField(
                                controller: dniController,
                                keyboardType: TextInputType.number,
                                decoration: _inputDeco('DNI', Icons.badge_outlined),
                                validator: (v) => v!.length != 8 ? '8 dígitos' : null,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: rolSeleccionado,
                          decoration: _inputDeco('Rol del Usuario', Icons.lock_person_outlined),
                          items: _roles
                              .map((rol) => DropdownMenuItem(
                                    value: rol,
                                    child: Text(rol.toUpperCase()),
                                  ))
                              .toList(),
                          onChanged: (val) {
                            setModalState(() => rolSeleccionado = val!);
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
                      final idx = usuariosSimulados.indexWhere((u) => u.id == user.id);
                      if (idx != -1) {
                        setState(() {
                          usuariosSimulados[idx] = UserProfile(
                            id: user.id,
                            nombres: nombresController.text.trim(),
                            apellidos: apellidosController.text.trim(),
                            celular: celularController.text.trim(),
                            dni: dniController.text.trim(),
                            email: emailController.text.trim(),
                            rol: rolSeleccionado,
                          );
                        });
                        widget.onDataChanged();
                      }
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Usuario "${nombresController.text}" actualizado.'),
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

  void _eliminarUsuario(UserProfile user) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Eliminar Usuario', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Text('¿Está seguro de que desea eliminar a "${user.nombres} ${user.apellidos}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancelar', style: TextStyle(color: Colors.grey[600])),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
            onPressed: () {
              setState(() {
                usuariosSimulados.removeWhere((u) => u.id == user.id);
              });
              widget.onDataChanged();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Usuario "${user.nombres}" eliminado.'),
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

  Widget _roleChip(String rol) {
    Color color;
    switch (rol.toLowerCase()) {
      case 'administrador':
        color = AppTheme.primaryPink;
        break;
      case 'vendedor' :
        color = AppTheme.primaryGreen;
        break;
      default:
        color = Colors.blue;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        rol.toUpperCase(),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w800,
          fontSize: 10,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final isNarrow = constraints.maxWidth < 650;
            final headerText = Text(
              'Gestión de Roles y Usuarios (${usuariosSimulados.length} Registrados)',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppTheme.textDark,
              ),
            );
            final addButton = ElevatedButton.icon(
              onPressed: _mostrarModalAgregarUsuario,
              icon: const Icon(Icons.person_add_alt_1_rounded, color: Colors.white),
              label: Text(
                'Añadir Usuario',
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
                columns: const [
                  DataColumn(label: Text('USUARIO', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18))),
                  DataColumn(label: Text('DNI', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18))),
                  DataColumn(label: Text('CELULAR', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18))),
                  DataColumn(label: Text('CORREO', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18))),
                  DataColumn(label: Text('ROL', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18))),
                  DataColumn(label: Text('ACCIONES', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18))),
                ],
                rows: usuariosSimulados
                    .map(
                      (u) => DataRow(
                        cells: [
                          DataCell(
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text('${u.nombres} ${u.apellidos}', style: const TextStyle( fontSize: 16)),
                                Text(u.id.toUpperCase(), style: TextStyle(color: Colors.grey[400], fontSize: 16)),
                              ],
                            ),
                          ),
                          DataCell(Text(u.dni, style: const TextStyle(fontSize: 14))),
                          DataCell(Text(u.celular, style: const TextStyle(fontSize: 14))),
                          DataCell(Text(u.email, style: const TextStyle(fontSize: 14))),
                          DataCell(_roleChip(u.rol)),
                          DataCell(
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit_rounded, color: Colors.blue),
                                  onPressed: () => _mostrarModalEditarUsuario(u),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_rounded, color: AppTheme.error),
                                  onPressed: u.id == 'u1' ? null : () => _eliminarUsuario(u), // Do not delete the main admin Cristofer
                                ),
                              ],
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
