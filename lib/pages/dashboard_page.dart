import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme.dart';
import 'dashboard/views/resumen_view.dart';
import 'dashboard/views/ventas_view.dart';
import 'dashboard/views/catalogo_view.dart';
import 'dashboard/views/roles_view.dart';

class DashboardPage extends StatefulWidget {
  final VoidCallback onGoToStore;
  const DashboardPage({super.key, required this.onGoToStore});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selectedNav = 0;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final isMobile = w < 1000;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD),
      body: Row(
        children: [
          if (!isMobile) _buildSidebar(isMobile),
          Expanded(
            child: Column(
              children: [
                _buildTopBar(isMobile),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(isMobile ? 16 : 40),
                    child: _buildContent(isMobile),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      drawer: isMobile ? Drawer(child: _buildSidebar(isMobile)) : null,
    );
  }

  Widget _buildSidebar(bool isMobile) {
    final items = [
      {'icon': Icons.grid_view_rounded, 'label': 'Resumen', },
      {'icon': Icons.receipt_long_rounded, 'label': 'Ventas'},
      {'icon': Icons.icecream_rounded, 'label': 'Catálogo'},
      {'icon': Icons.people_rounded, 'label': 'Roles'},
    ];

    return Container(
      width: 280,
      decoration: const BoxDecoration(
        color: AppTheme.darkSurface,
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 20)],
      ),
      child: Column(
        children: [
          const SizedBox(height: 40),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 22,
                  backgroundColor: Colors.white,
                  child: CircleAvatar(
                    radius: 20,
                    backgroundImage: AssetImage('assets/logo_chilcanito.png'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'CHILCANITO',
                    style: GoogleFonts.poppins(
                      color: AppTheme.primaryPink,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 50),
          ...List.generate(items.length, (i) {
            final sel = _selectedNav == i;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(16),
                child: ListTile(
                  selected: sel,
                  selectedTileColor: AppTheme.primaryPink.withValues(alpha: 0.15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  leading: Icon(
                    items[i]['icon'] as IconData,
                    color: sel ? AppTheme.primaryPink : Colors.grey,
                  ),
                  title: Text(
                    items[i]['label'] as String,
                    style: TextStyle(
                      color: sel ? AppTheme.primaryPink : Colors.grey,
                      fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                  onTap: () {
                    setState(() => _selectedNav = i);
                    if (isMobile && Navigator.canPop(context)) {
                      Navigator.pop(context);
                    }
                  },
                ),
              ),
            );
          }),
          const Flexible(child: SizedBox()),
          Padding(
            padding: const EdgeInsets.all(24),
            child: ElevatedButton.icon(
              onPressed: widget.onGoToStore,
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: const Text('Salir al sitio'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryPink,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar(bool isMobile) {
    final titles = [
      'Vista General',
      'Gestión de Ventas',
      'Control de Inventario',
      'Gestión de Roles',
    ];
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 32,
        vertical: isMobile ? 16 : 24,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          if (isMobile) ...[
            Builder(
              builder: (ctx) => IconButton(
                icon: const Icon(Icons.menu_rounded),
                onPressed: () => Scaffold.of(ctx).openDrawer(),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(
              titles[_selectedNav],
              style: GoogleFonts.poppins(
                fontSize: isMobile ? 18 : 26,
                fontWeight: FontWeight.w800,
                color: AppTheme.textDark,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          _topBarIcon(Icons.notifications_none_rounded, AppTheme.primaryPink),
          const SizedBox(width: 12),
          _topBarIcon(Icons.search_rounded, AppTheme.primaryGreen),
        ],
      ),
    );
  }

  Widget _topBarIcon(IconData icon, Color hoverColor) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FD),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
      ),
      child: Icon(icon, color: Colors.black87, size: 24),
    );
  }

  Widget _buildContent(bool isMobile) {
    switch (_selectedNav) {
      case 0:
        return ResumenView(isMobile: isMobile);
      case 1:
        return VentasView(onDataChanged: () => setState(() {}));
      case 2:
        return CatalogoView(onDataChanged: () => setState(() {}));
      case 3:
        return RolesView(onDataChanged: () => setState(() {}));
      default:
        return const SizedBox();
    }
  }
}
