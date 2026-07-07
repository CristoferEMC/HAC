class Helado {
  final String id;
  final String nombre;
  final String descripcion;
  final double precio;
  final String imagen;
  final String categoria;
  final bool disponible;
  final int stock;

  const Helado({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.precio,
    required this.imagen,
    this.categoria = 'Frutal',
    this.disponible = true,
    this.stock = 50,
  });

  factory Helado.fromMap(Map<String, dynamic> map) {
    return Helado(
      id: map['id'].toString(),
      nombre: map['nombre'],
      descripcion: map['descripcion'] ?? '',
      precio: (map['precio'] as num).toDouble(),
      imagen: map['imagen'] ?? 'assets/logo_chilcanito.png',
      categoria: map['categoria'] ?? 'Frutal',
      disponible: map['disponible'] ?? true,
      stock: map['stock'] ?? 0,
    );
  }
}

class CartItem {
  final Helado helado;
  int cantidad;

  CartItem({required this.helado, this.cantidad = 1});

  double get subtotal => helado.precio * cantidad;
}
