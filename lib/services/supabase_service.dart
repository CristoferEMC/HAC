import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/helado.dart';
import '../models/venta.dart';

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  // --- CATÁLOGO ---
  
  // Obtener todos los helados
  Future<List<Helado>> getCatalogo() async {
    final response = await _client.from('catalogo').select().order('nombre');
    return (response as List).map((h) => Helado.fromMap(h)).toList();
  }

  // Agregar nuevo helado
  Future<void> addHelado(Helado helado) async {
    await _client.from('catalogo').insert({
      'nombre': helado.nombre,
      'descripcion': helado.descripcion,
      'precio': helado.precio,
      'imagen': helado.imagen,
      'categoria': helado.categoria,
      'stock': helado.stock,
    });
  }

  // --- VENTAS ---

  // Obtener historial de ventas
  Future<List<Venta>> getVentas() async {
    final response = await _client.from('ventas').select().order('created_at', ascending: false);
    // Nota: Aquí se podrían incluir los items, pero por simplicidad traemos la cabecera
    return (response as List).map((v) => Venta.fromMap(v)).toList();
  }

  // Crear una nueva venta
  Future<void> createVenta({
    required double total,
    required String metodoPago,
    required List<CartItem> items,
    String? clienteNombre,
  }) async {
    final user = _client.auth.currentUser;
    
    // 1. Insertar cabecera de venta
    final ventaResponse = await _client.from('ventas').insert({
      'user_id': user?.id,
      'total': total,
      'metodo_pago': metodoPago,
      'cliente_nombre': clienteNombre,
      'estado': 'Completada',
    }).select().single();

    final ventaId = ventaResponse['id'];

    // 2. Insertar items
    final itemsToInsert = items.map((item) => {
      'venta_id': ventaId,
      'helado_id': item.helado.id,
      'cantidad': item.cantidad,
      'precio_unitario': item.helado.precio,
    }).toList();

    await _client.from('venta_items').insert(itemsToInsert);

    // 3. Actualizar stock (opcional pero recomendado)
    for (var item in items) {
      await _client.rpc('decrement_stock', params: {
        'row_id': item.helado.id,
        'amount': item.cantidad,
      });
    }
  }

  // --- ROLES / PERFILES ---

  // Obtener todos los perfiles
  Future<List<Map<String, dynamic>>> getProfiles() async {
    final response = await _client.from('profiles').select().order('nombres');
    return List<Map<String, dynamic>>.from(response);
  }

  // Agregar perfil (Simulado/Admin)
  Future<void> addProfile(Map<String, dynamic> profile) async {
    await _client.from('profiles').insert(profile);
  }
}
