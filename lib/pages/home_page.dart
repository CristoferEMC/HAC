import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/theme.dart';
import '../models/helado.dart';
import '../widgets/helado_card.dart';
import '../services/supabase_service.dart';
import '../data/mock_data.dart';

class HomePage extends StatefulWidget {
  final List<CartItem> cart;
  final Function(Helado) onAddToCart;
  final Function(String) onRemoveFromCart;
  final Function(String, int) onUpdateQuantity;
  final VoidCallback onClearCart;

  final int cartCount;
  final double cartTotal;
  final VoidCallback onGoToDashboard;

  const HomePage({
    super.key,
    required this.cart,
    required this.onAddToCart,
    required this.onRemoveFromCart,
    required this.onUpdateQuantity,
    required this.onClearCart,
    required this.cartCount,
    required this.cartTotal,
    required this.onGoToDashboard,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _catalogKey = GlobalKey();
  final GlobalKey _aboutKey = GlobalKey();
  final GlobalKey _contactKey = GlobalKey();
  bool _showCart = false;
  String _selectedCategory = 'Todos';
  
  final SupabaseService _supabaseService = SupabaseService();
  List<Helado> _allHelados = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchHelados();
  }

  Future<void> _fetchHelados() async {
    try {
      final data = await _supabaseService.getCatalogo();
      setState(() {
        _allHelados = data.isEmpty ? catalogoHelados : data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _allHelados = catalogoHelados;
        _isLoading = false;
      });
    }
  }

  void _scrollTo(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOutQuart,
      );
    }
  }

  List<Helado> get _filteredHelados {
    if (_selectedCategory == 'Todos') return _allHelados;
    return _allHelados
        .where((h) => h.categoria == _selectedCategory)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final isMobile = w < 768;

    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(
            controller: _scrollController,
            slivers: [
              _buildNavBar(isMobile),
              _buildHero(isMobile),
              SliverToBoxAdapter(child: _buildCatalogSection(isMobile)),
              SliverToBoxAdapter(child: _buildAboutSection(isMobile)),
              SliverToBoxAdapter(child: _buildTestimonialsSection(isMobile)),
              SliverToBoxAdapter(child: _buildContactSection(isMobile)),
              SliverToBoxAdapter(child: _buildFooter(isMobile)),
            ],
          ),
          if (_showCart) _buildCartOverlay(isMobile),
        ],
      ),
    );
  }

  Widget _buildNavBar(bool isMobile) {
    return SliverAppBar(
      pinned: true,
      toolbarHeight: 80,
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      flexibleSpace: Container(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: Colors.grey.withValues(alpha: 0.1),
              width: 1,
            ),
          ),
        ),
      ),
      title: Row(
        children: [
          Hero(
            tag: 'logo',
            child: Image.asset('assets/logo_chilcanito.png', height: 56),
          ),
          const SizedBox(width: 12),
          if (!isMobile)
            Text(
              'CHILCANITO',
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: AppTheme.primaryPink,
                letterSpacing: 1.2,
              ),
            ),
        ],
      ),
      actions: [
        if (!isMobile) ...[
          _navItem(
            'Inicio',
            () => _scrollController.animateTo(
              0,
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutCubic,
            ),
          ),
          _navItem('Catálogo', () => _scrollTo(_catalogKey)),
          _navItem('Nosotros', () => _scrollTo(_aboutKey)),
          _navItem('Contacto', () => _scrollTo(_contactKey)),
          const SizedBox(width: 16),
          FutureBuilder<User?>(
            future: Future.value(Supabase.instance.client.auth.currentUser),
            builder: (context, snapshot) {
              final user = snapshot.data;
              if (user == null) {
                return _actionBtn(
                  'Iniciar Sesión',
                  Icons.person_outline,
                  AppTheme.primaryPink,
                  () => Navigator.pushNamed(context, '/login'),
                );
              } else {
                return _actionBtn(
                  'Mi Perfil',
                  Icons.person,
                  AppTheme.primaryGreen,
                  () => _showProfileDialog(context),
                );
              }
            },
          ),
          const SizedBox(width: 16),
        ],
        _cartButton(),
        if (isMobile) _mobileMenu(),
        const SizedBox(width: 16),
      ],
    );
  }

  Widget _navItem(String label, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(foregroundColor: AppTheme.textDark),
        child: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),
    );
  }

  Widget _actionBtn(
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withValues(alpha: 0.1),
        foregroundColor: color,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      ),
    );
  }

  Widget _cartButton() {
    return Stack(
      children: [
        IconButton(
          icon: const Icon(Icons.shopping_bag_outlined, size: 30),
          color: AppTheme.textDark,
          onPressed: () => setState(() => _showCart = !_showCart),
        ),
        if (widget.cartCount > 0)
          Positioned(
            right: 6,
            top: 6,
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: const BoxDecoration(
                color: AppTheme.primaryPink,
                shape: BoxShape.circle,
              ),
              constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
              child: Text(
                '${widget.cartCount}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }

  Widget _mobileMenu() {
    final user = Supabase.instance.client.auth.currentUser;
    return PopupMenuButton<String>(
      icon: const Icon(Icons.menu_rounded, color: AppTheme.textDark),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onSelected: (v) {
        if (v == 'inicio')
          _scrollController.animateTo(
            0,
            duration: const Duration(milliseconds: 600),
            curve: Curves.ease,
          );
        if (v == 'catalogo') _scrollTo(_catalogKey);
        if (v == 'nosotros') _scrollTo(_aboutKey);
        if (v == 'contacto') _scrollTo(_contactKey);
        if (v == 'login') Navigator.pushNamed(context, '/login');
        if (v == 'dashboard') widget.onGoToDashboard();
      },
      itemBuilder: (_) => [
        const PopupMenuItem(value: 'inicio', child: Text('Inicio')),
        const PopupMenuItem(value: 'catalogo', child: Text('Catálogo')),
        const PopupMenuItem(value: 'nosotros', child: Text('Nosotros')),
        const PopupMenuItem(value: 'contacto', child: Text('Contacto')),
        if (user == null)
          const PopupMenuItem(value: 'login', child: Text('Iniciar Sesión'))
        else
          const PopupMenuItem(value: 'dashboard', child: Text('Dashboard')),
      ],
    );
  }

  Widget _buildHero(bool isMobile) {
    return SliverToBoxAdapter(
      child: Container(
        height: isMobile ? 600 : 700,
        decoration: const BoxDecoration(gradient: AppTheme.heroGradient),
        child: Stack(
          children: [
            // Decorative elements
            Positioned(
              top: -100,
              right: -100,
              child: _blurCircle(400, Colors.white.withValues(alpha: 0.1)),
            ),
            Positioned(
              bottom: -50,
              left: -50,
              child: _blurCircle(300, Colors.white.withValues(alpha: 0.1)),
            ),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: isMobile ? 24 : 80),
              child: isMobile ? _heroMobile() : _heroDesktop(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _blurCircle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }

  Widget _heroDesktop() {
    return Row(
      children: [
        Expanded(
          flex: 5,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  'NATURAL & ARTESANAL',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'El sabor auténtico de la fruta en cada bocado.',
                style: GoogleFonts.poppins(
                  fontSize: 56,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Helados preparados con ingredientes 100% naturales, sin conservantes ni colorantes artificiales.',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  color: Colors.white70,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 40),
              Row(
                children: [
                  ElevatedButton(
                    onPressed: () => _scrollTo(_catalogKey),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppTheme.primaryPink,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 40,
                        vertical: 20,
                      ),
                    ),
                    child: const Text('Explorar Sabores'),
                  ),
                  const SizedBox(width: 20),
                  OutlinedButton(
                    onPressed: () => _scrollTo(_aboutKey),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white30),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 40,
                        vertical: 20,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text('Nuestra Historia'),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          flex: 4,
          child: Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 420,
                  height: 420,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white10, width: 2),
                  ),
                ),
                Container(
                  width: 360,
                  height: 360,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white24, width: 1),
                  ),
                ),
                ClipRRect(
                  borderRadius: BorderRadius.circular(40),
                  child: Image.asset(
                    'assets/portada_chilcanito.png',
                    width: 450,
                    height: 400,
                    fit: BoxFit.cover,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _heroMobile() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: Image.asset(
            'assets/portada_chilcanito.png',
            height: 220,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(height: 40),
        Text(
          'Auténtico Sabor Natural',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 34,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Helados 100% naturales para disfrutar en familia.',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(fontSize: 16, color: Colors.white70),
        ),
        const SizedBox(height: 32),
        ElevatedButton(
          onPressed: () => _scrollTo(_catalogKey),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: AppTheme.primaryPink,
            minimumSize: const Size(double.infinity, 60),
          ),
          child: const Text('Ver Sabores'),
        ),
      ],
    );
  }

  Widget _buildCatalogSection(bool isMobile) {
    final categories = ['Todos', 'Frutal', 'Tropical', 'Especial'];
    final cols = isMobile
        ? 1
        : (MediaQuery.of(context).size.width > 1200 ? 4 : 2);

    return Container(
      key: _catalogKey,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 24 : 80,
        vertical: 100,
      ),
      color: Colors.white,
      child: Column(
        children: [
          _sectionHeader(
            'Descubre nuestros sabores',
            'Artesanía en cada preparación',
          ),
          const SizedBox(height: 48),
          // Filter tabs
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppTheme.lightBg,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: categories.map((cat) {
                final sel = _selectedCategory == cat;
                return GestureDetector(
                  onTap: () => setState(() => _selectedCategory = cat),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: sel ? AppTheme.primaryPink : Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      cat,
                      style: TextStyle(
                        color: sel ? Colors.white : AppTheme.textDark,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 60),
          // Grid
          _isLoading
              ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryPink))
              : _allHelados.isEmpty
                  ? const Center(child: Text('No hay helados disponibles en este momento.'))
                  : GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: cols,
                        crossAxisSpacing: 30,
                        mainAxisSpacing: 30,
                        childAspectRatio: 0.75,
                      ),
                      itemCount: _filteredHelados.length,
                      itemBuilder: (_, i) => HeladoCard(
                        helado: _filteredHelados[i],
                        onAddToCart: () => widget.onAddToCart(_filteredHelados[i]),
                      ),
                    ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title, String subtitle) {
    return Column(
      children: [
        Text(
          subtitle.toUpperCase(),
          style: GoogleFonts.poppins(
            color: AppTheme.primaryPink,
            fontWeight: FontWeight.w800,
            fontSize: 12,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 36,
            fontWeight: FontWeight.w800,
            color: AppTheme.textDark,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          width: 60,
          height: 4,
          decoration: BoxDecoration(
            color: AppTheme.primaryGreen,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ],
    );
  }

  Widget _buildAboutSection(bool isMobile) {
    return Container(
      key: _aboutKey,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 24 : 80,
        vertical: 100,
      ),
      color: AppTheme.lightBg,
      child: Column(
        children: [
          Row(
            children: [
              if (!isMobile)
                Expanded(
                  child: Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(40),
                        child: Image.asset(
                          'assets/portada_chilcanito.png',
                          height: 500,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        bottom: 30,
                        right: 30,
                        child: Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: AppTheme.premiumShadow,
                          ),
                          child: Column(
                            children: [
                              Text(
                                '100%',
                                style: GoogleFonts.poppins(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w900,
                                  color: AppTheme.primaryGreen,
                                ),
                              ),
                              Text(
                                'Natural',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (!isMobile) const SizedBox(width: 80),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'NUESTRA HISTORIA',
                      style: GoogleFonts.poppins(
                        color: AppTheme.primaryPink,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Tradición que se siente en cada helado.',
                      style: GoogleFonts.poppins(
                        fontSize: 42,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textDark,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'En Chilcanito, creemos que el mejor helado nace de los mejores ingredientes. Desde nuestros inicios, nos hemos dedicado a rescatar recetas tradicionales, combinándolas con técnicas modernas para lograr una textura cremosa inigualable. Nuestra mascota Marchi te invita a descubrir este mundo de sabores naturales.',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[700],
                        height: 1.8,
                      ),
                    ),
                    const SizedBox(height: 24),
                    _featureRow(
                      Icons.check_circle_rounded,
                      'Sin colorantes artificiales',
                    ),
                    _featureRow(
                      Icons.check_circle_rounded,
                      'Fruta fresca seleccionada diariamente',
                    ),
                    _featureRow(
                      Icons.check_circle_rounded,
                      'Procesos artesanales controlados',
                    ),
                    const SizedBox(height: 40),
                    ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryPink,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 40,
                          vertical: 20,
                        ),
                      ),
                      child: const Text('Conoce más'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _featureRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primaryGreen, size: 20),
          const SizedBox(width: 12),
          Text(
            text,
            style: TextStyle(
              color: AppTheme.textDark,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactSection(bool isMobile) {
    return Container(
      key: _contactKey,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 24 : 80,
        vertical: 100,
      ),
      decoration: const BoxDecoration(color: AppTheme.darkBg),
      child: Column(
        children: [
          Text(
            '¿QUIERES PROBARLOS?',
            style: GoogleFonts.poppins(
              color: AppTheme.accent,
              fontWeight: FontWeight.w800,
              fontSize: 12,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Visítanos o haz tu pedido online',
            style: GoogleFonts.poppins(
              fontSize: 36,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 60),
          Wrap(
            spacing: 30,
            runSpacing: 30,
            alignment: WrapAlignment.center,
            children: [
              _contactBox(
                Icons.location_on_rounded,
                'Nuestra Tienda',
                'Chilca - Cañete - Lima',
              ),
              _contactBox(
                Icons.phone_iphone_rounded,
                'Llámanos',
                '+51 933 832 602',
              ),
              _contactBox(
                Icons.watch_later_rounded,
                'Horario',
                'Lunes a Domingo de 8 am a 7 de la noche',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _contactBox(IconData icon, String title, String info) {
    return Container(
      width: 280,
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppTheme.accent, size: 40),
          const SizedBox(height: 20),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            info,
            style: const TextStyle(color: Colors.white60, fontSize: 14),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(bool isMobile) {
    return Container(
      padding: EdgeInsets.symmetric(
        vertical: 40,
        horizontal: isMobile ? 24 : 80,
      ),
      color: Colors.black,
      child: isMobile
          ? Column(
              children: [
                Image.asset('assets/logo_chilcanito.png', height: 40),
                const SizedBox(height: 16),
                const Text(
                  '© 2026 Chilcanito Artesanal',
                  style: TextStyle(color: Colors.white38, fontSize: 14),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Hecho con ❤️ en Perú',
                  style: TextStyle(color: Colors.white38, fontSize: 14),
                  textAlign: TextAlign.center,
                ),
              ],
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Image.asset('assets/logo_chilcanito.png', height: 40),
                    const SizedBox(width: 12),
                    const Text(
                      '© 2026 Chilcanito Artesanal',
                      style: TextStyle(color: Colors.white38, fontSize: 14),
                    ),
                  ],
                ),
                const Text(
                  'Hecho con ❤️ en Perú',
                  style: TextStyle(color: Colors.white38, fontSize: 14),
                ),
              ],
            ),
    );
  }

  Widget _buildCartOverlay(bool isMobile) {
    final w = isMobile ? MediaQuery.of(context).size.width * 0.9 : 450.0;
    return Stack(
      children: [
        GestureDetector(
          onTap: () => setState(() => _showCart = false),
          child: Container(color: Colors.black54),
        ),
        Positioned(
          right: isMobile ? (MediaQuery.of(context).size.width - w) / 2 : 24,
          top: 100,
          bottom: 24,
          width: w,
          child: Material(
            borderRadius: BorderRadius.circular(30),
            elevation: 24,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Column(
                children: [
                  _cartHeader(),
                  Expanded(child: _cartList()),
                  _cartFooter(),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _cartHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        gradient: AppTheme.pinkGradient,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Row(
        children: [
          const Icon(Icons.shopping_bag, color: Colors.white),
          const SizedBox(width: 12),
          Text(
            'Tu Pedido',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.close_rounded, color: Colors.white),
            onPressed: () => setState(() => _showCart = false),
          ),
        ],
      ),
    );
  }

  Widget _cartList() {
    if (widget.cart.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_cart_outlined,
              size: 80,
              color: Colors.grey[200],
            ),
            const SizedBox(height: 16),
            Text(
              'Tu carrito está vacío',
              style: TextStyle(
                color: Colors.grey[400],
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(24),
      itemCount: widget.cart.length,
      separatorBuilder: (_, __) => const Divider(height: 40),
      itemBuilder: (_, i) => _cartItemRow(widget.cart[i]),
    );
  }

  Widget _cartItemRow(CartItem item) {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.asset(
            item.helado.imagen,
            width: 70,
            height: 70,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.helado.nombre,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'S/ ${item.helado.precio.toStringAsFixed(2)} c/u',
                style: TextStyle(color: Colors.grey[500], fontSize: 13),
              ),
            ],
          ),
        ),
        _quantityControls(item),
      ],
    );
  }

  Widget _quantityControls(CartItem item) {
    return Row(
      children: [
        _roundBtn(
          Icons.remove,
          () => widget.onUpdateQuantity(item.helado.id, item.cantidad - 1),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            '${item.cantidad}',
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
          ),
        ),
        _roundBtn(
          Icons.add,
          () => widget.onUpdateQuantity(item.helado.id, item.cantidad + 1),
        ),
      ],
    );
  }

  Widget _roundBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[200]!),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, size: 16, color: AppTheme.textDark),
      ),
    );
  }

  Widget _cartFooter() {
    if (widget.cart.isEmpty) return const SizedBox();
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.lightBg,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Subtotal:',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              Text(
                'S/ ${widget.cartTotal.toStringAsFixed(2)}',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w900,
                  fontSize: 24,
                  color: AppTheme.primaryPink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => _showPaymentGateway(),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 60),
            ),
            child: const Text('Confirmar Pedido'),
          ),
        ],
      ),
    );
  }

  void _showPaymentGateway() {
    showDialog(
      context: context,
      builder: (ctx) {
        int method = 0; // 0: Tarjeta, 1: Yape
        bool processing = false;
        bool success = false;
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            if (success) {
              return AlertDialog(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                content: Container(
                  width: 300,
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check_circle_rounded, color: AppTheme.primaryGreen, size: 80),
                      const SizedBox(height: 24),
                      Text('¡Pago Exitoso!', style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      const Text('Tu pedido está siendo preparado y llegará muy pronto.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
                      const SizedBox(height: 32),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          widget.onClearCart();
                          setState(() => _showCart = false);
                        },
                        style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryPink, minimumSize: const Size(double.infinity, 50)),
                        child: const Text('Volver a la tienda'),
                      )
                    ],
                  ),
                ),
              );
            }
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              title: Row(
                children: [
                  const Icon(Icons.lock_outline_rounded, color: AppTheme.primaryGreen),
                  const SizedBox(width: 8),
                  Text('Pago Seguro', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 20)),
                ],
              ),
              content: SizedBox(
                width: 400,
                child: processing
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(height: 40),
                          const CircularProgressIndicator(color: AppTheme.primaryPink),
                          const SizedBox(height: 24),
                          Text('Procesando tu pago...', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                          const SizedBox(height: 40),
                        ],
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(color: AppTheme.primaryPink.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(16)),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Total a pagar:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                                Text('S/ ${widget.cartTotal.toStringAsFixed(2)}', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w900, color: AppTheme.primaryPink)),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          const Text('Método de Pago', style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(child: _paymentMethodCard('Tarjeta', Icons.credit_card, method == 0, () => setStateDialog(() => method = 0))),
                              const SizedBox(width: 12),
                              Expanded(child: _paymentMethodCard('Yape / Plin', Icons.qr_code_2_rounded, method == 1, () => setStateDialog(() => method = 1))),
                            ],
                          ),
                          const SizedBox(height: 24),
                          if (method == 0) ...[
                            TextField(
                              decoration: InputDecoration(
                                labelText: 'Número de Tarjeta',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                prefixIcon: const Icon(Icons.credit_card),
                                suffixIcon: const Icon(Icons.credit_score, color: AppTheme.primaryGreen),
                              ),
                              keyboardType: TextInputType.number,
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    decoration: InputDecoration(labelText: 'MM/YY', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TextField(
                                    decoration: InputDecoration(labelText: 'CVC', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                                    obscureText: true,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              decoration: InputDecoration(labelText: 'Nombre del Titular', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                            ),
                          ] else ...[
                            Center(
                              child: Column(
                                children: [
                                  Container(
                                    width: 150, height: 150,
                                    decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(16)),
                                    child: const Icon(Icons.qr_code_2, size: 100, color: Colors.black87),
                                  ),
                                  const SizedBox(height: 16),
                                  const Text('Escanea el QR para pagar', style: TextStyle(fontWeight: FontWeight.w600)),
                                ],
                              ),
                            )
                          ]
                        ],
                      ),
              ),
              actions: processing || success
                  ? []
                  : [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
                      ),
                      ElevatedButton(
                        onPressed: () async {
                          setStateDialog(() => processing = true);
                          try {
                            await _supabaseService.createVenta(
                              total: widget.cartTotal,
                              metodoPago: method == 0 ? 'Tarjeta' : 'Yape/Plin',
                              items: widget.cart,
                              clienteNombre: Supabase.instance.client.auth.currentUser?.email,
                            );
                            if (ctx.mounted) {
                              setStateDialog(() {
                                processing = false;
                                success = true;
                              });
                            }
                          } catch (e) {
                            if (ctx.mounted) {
                              setStateDialog(() => processing = false);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Error al procesar venta: $e'), backgroundColor: AppTheme.error),
                              );
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryPink,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        ),
                        child: const Text('Pagar Ahora', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
            );
          },
        );
      },
    );
  }

  Widget _paymentMethodCard(String title, IconData icon, bool selected, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          border: Border.all(color: selected ? AppTheme.primaryPink : Colors.grey[300]!, width: selected ? 2 : 1),
          borderRadius: BorderRadius.circular(12),
          color: selected ? AppTheme.primaryPink.withValues(alpha: 0.05) : Colors.transparent,
        ),
        child: Column(
          children: [
            Icon(icon, color: selected ? AppTheme.primaryPink : Colors.grey),
            const SizedBox(height: 8),
            Text(title, style: TextStyle(fontWeight: selected ? FontWeight.bold : FontWeight.normal, color: selected ? AppTheme.primaryPink : Colors.grey[700])),
          ],
        ),
      ),
    );
  }

  Widget _buildTestimonialsSection(bool isMobile) {
    final testimonials = [
      {'name': 'Ana María López', 'rating': 5, 'comment': 'Los mejores helados artesanales de la ciudad. El sabor a lúcuma es increíble, la textura es súper cremosa y la atención al cliente es A1.'},
      {'name': 'Carlos Mendoza', 'rating': 5, 'comment': '¡Me encantó! Compré el de maracuyá y fresa y se nota que usan frutas naturales. Excelente presentación y rapidez en el pedido.'},
      {'name': 'Lucía Fernández', 'rating': 4, 'comment': 'Muy ricos los helados, especialmente el de higo. El diseño de la página web es hermoso y fue muy fácil hacer mi compra.'},
    ];

    return Container(
      width: double.infinity,
      color: AppTheme.primaryPink.withValues(alpha: 0.05),
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 24 : 80, vertical: 80),
      child: Column(
        children: [
          Text('LO QUE DICEN NUESTROS CLIENTES', style: GoogleFonts.poppins(color: AppTheme.primaryPink, fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 2)),
          const SizedBox(height: 16),
          Text('Reseñas que nos inspiran', style: GoogleFonts.poppins(fontSize: isMobile ? 32 : 42, fontWeight: FontWeight.w800, color: AppTheme.textDark, height: 1.1), textAlign: TextAlign.center),
          const SizedBox(height: 48),
          Wrap(
            spacing: 24,
            runSpacing: 24,
            alignment: WrapAlignment.center,
            children: testimonials.map((t) => Container(
              width: isMobile ? double.infinity : 350,
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: AppTheme.premiumShadow),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: List.generate(5, (i) => Icon(i < (t['rating'] as int) ? Icons.star_rounded : Icons.star_border_rounded, color: Colors.amber, size: 24))),
                  const SizedBox(height: 16),
                  Text('"${t['comment']}"', style: const TextStyle(fontSize: 16, height: 1.6, color: Colors.black87, fontStyle: FontStyle.italic)),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      CircleAvatar(backgroundColor: AppTheme.primaryGreen, radius: 20, child: Text((t['name'] as String)[0], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                      const SizedBox(width: 12),
                      Text(t['name'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ],
                  ),
                ],
              ),
            )).toList(),
          ),
        ],
      ),
    );
  }
  void _showProfileDialog(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Mi Perfil', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(radius: 40, backgroundColor: AppTheme.primaryPink, child: Icon(Icons.person, size: 40, color: Colors.white)),
            const SizedBox(height: 16),
            Text(user?.email ?? 'Usuario', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () async {
                await Supabase.instance.client.auth.signOut();
                if (context.mounted) Navigator.pushReplacementNamed(context, '/home');
              },
              icon: const Icon(Icons.logout),
              label: const Text('Cerrar Sesión'),
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error, foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 50)),
            ),
          ],
        ),
      ),
    );
  }
}
