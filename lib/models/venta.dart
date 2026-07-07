import 'helado.dart';

class Venta {
  final String id;
  final DateTime fecha;
  final List<CartItem> items;
  final double total;
  final String estado;
  final String cliente;

  const Venta({
    required this.id,
    required this.fecha,
    required this.items,
    required this.total,
    required this.cliente,
    this.estado = 'Completada',
  });

  factory Venta.fromMap(Map<String, dynamic> map, [List<CartItem>? items]) {
    return Venta(
      id: map['id'].toString(),
      fecha: DateTime.parse(map['created_at']),
      items: items ?? [],
      total: (map['total'] as num).toDouble(),
      cliente: map['cliente_nombre'] ?? 'Cliente Anónimo',
      estado: map['estado'] ?? 'Pendiente',
    );
  }
}
