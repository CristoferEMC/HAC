import 'package:flutter/material.dart';
import 'core/theme.dart';
import 'models/helado.dart';
import 'pages/home_page.dart';
import 'pages/dashboard_page.dart';
import 'pages/auth/login_page.dart';

class ChilcanitoApp extends StatelessWidget {
  const ChilcanitoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Chilcanito - Helados Artesanales',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const AppShell(),
      routes: {
        '/login': (context) => const LoginPage(),
        '/home': (context) => const AppShell(initialView: 0),
        '/dashboard': (context) => const AppShell(initialView: 1),
      },
    );
  }
}

class AppShell extends StatefulWidget {
  final int initialView;
  const AppShell({super.key, this.initialView = 0});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late int _currentView;
  final List<CartItem> _cart = [];

  @override
  void initState() {
    super.initState();
    _currentView = widget.initialView;
  }

  void _addToCart(Helado helado) {
    setState(() {
      final existing = _cart.where((item) => item.helado.id == helado.id);
      if (existing.isNotEmpty) {
        existing.first.cantidad++;
      } else {
        _cart.add(CartItem(helado: helado));
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${helado.nombre} agregado al carrito'),
        backgroundColor: AppTheme.primaryPink,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _removeFromCart(String heladoId) {
    setState(() {
      _cart.removeWhere((item) => item.helado.id == heladoId);
    });
  }

  void _updateQuantity(String heladoId, int newQty) {
    setState(() {
      if (newQty <= 0) {
        _cart.removeWhere((item) => item.helado.id == heladoId);
      } else {
        final item = _cart.firstWhere((item) => item.helado.id == heladoId);
        item.cantidad = newQty;
      }
    });
  }

  void _clearCart() {
    setState(() => _cart.clear());
  }

  int get _cartCount => _cart.fold(0, (sum, item) => sum + item.cantidad);
  double get _cartTotal => _cart.fold(0.0, (sum, item) => sum + item.subtotal);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 500),
        switchInCurve: Curves.easeInOut,
        switchOutCurve: Curves.easeInOut,
        child: _currentView == 0
            ? HomePage(
                key: const ValueKey('home'),
                cart: _cart,
                onAddToCart: _addToCart,
                onRemoveFromCart: _removeFromCart,
                onUpdateQuantity: _updateQuantity,
                onClearCart: _clearCart,
                cartCount: _cartCount,
                cartTotal: _cartTotal,
                onGoToDashboard: () => setState(() => _currentView = 1),
              )
            : DashboardPage(
                key: const ValueKey('dashboard'),
                onGoToStore: () => setState(() => _currentView = 0),
              ),
      ),
    );
  }
}
