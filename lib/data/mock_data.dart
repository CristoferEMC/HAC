import '../models/helado.dart';
import '../models/venta.dart';
import '../models/indicador.dart';
import '../models/profile.dart';

final List<Helado> catalogoHelados = [
  const Helado(
    id: 'h1',
    nombre: 'Helado de Fresa',
    descripcion: 'Cremoso helado artesanal elaborado con fresas frescas seleccionadas. Sabor intenso y natural.',
    precio: 6.00,
    imagen: 'assets/fruta_fresa.jpg',
    categoria: 'Frutal',
  ),
  const Helado(
    id: 'h2',
    nombre: 'Helado de Guanábana',
    descripcion: 'Exquisito helado de guanábana con textura suave y un sabor tropical inigualable.',
    precio: 7.00,
    imagen: 'assets/fruta_guanabana.png',
    categoria: 'Tropical',
  ),
  const Helado(
    id: 'h3',
    nombre: 'Helado de Higo',
    descripcion: 'Delicado helado artesanal de higo con notas dulces y un toque único de tradición.',
    precio: 7.50,
    imagen: 'assets/fruta_higo.png',
    categoria: 'Especial',
  ),
  const Helado(
    id: 'h4',
    nombre: 'Helado de Lúcuma',
    descripcion: 'El clásico sabor peruano por excelencia. Helado cremoso de lúcuma 100% natural.',
    precio: 7.00,
    imagen: 'assets/fruta_lucuma.png',
    categoria: 'Especial',
  ),
  const Helado(
    id: 'h5',
    nombre: 'Helado de Mango',
    descripcion: 'Refrescante helado tropical de mango maduro. Perfecto para los días de calor.',
    precio: 6.50,
    imagen: 'assets/fruta_mango.png',
    categoria: 'Tropical',
  ),
  const Helado(
    id: 'h6',
    nombre: 'Helado de Maracuyá',
    descripcion: 'Helado artesanal con el sabor ácido y refrescante del maracuyá. Una explosión tropical.',
    precio: 7.00,
    imagen: 'assets/fruta_maracuya.png',
    categoria: 'Tropical',
  ),
  const Helado(
    id: 'h7',
    nombre: 'Helado de Plátano',
    descripcion: 'Suave y cremoso helado de plátano maduro. Un sabor reconfortante y natural.',
    precio: 5.50,
    imagen: 'assets/fruta_platano.jpg',
    categoria: 'Frutal',
  ),
];

final List<Venta> ventasSimuladas = [
  Venta(
    id: 'V-001',
    fecha: DateTime(2026, 4, 1, 10, 30),
    items: [CartItem(helado: catalogoHelados[0], cantidad: 3)],
    total: 18.00,
    estado: 'Completada',
    cliente: 'Ana García',
  ),
  Venta(
    id: 'V-002',
    fecha: DateTime(2026, 4, 2, 14, 15),
    items: [CartItem(helado: catalogoHelados[3], cantidad: 2), CartItem(helado: catalogoHelados[1], cantidad: 1)],
    total: 21.00,
    estado: 'Completada',
    cliente: 'Luis Robles',
  ),
  Venta(
    id: 'V-003',
    fecha: DateTime(2026, 4, 3, 11, 0),
    items: [CartItem(helado: catalogoHelados[5], cantidad: 4)],
    total: 28.00,
    estado: 'Completada',
    cliente: 'María Fernanda',
  ),
  Venta(
    id: 'V-004',
    fecha: DateTime(2026, 4, 5, 16, 45),
    items: [CartItem(helado: catalogoHelados[2], cantidad: 2), CartItem(helado: catalogoHelados[4], cantidad: 3)],
    total: 34.50,
    estado: 'Completada',
    cliente: 'Carlos Soto',
  ),
  Venta(
    id: 'V-005',
    fecha: DateTime(2026, 4, 7, 9, 20),
    items: [CartItem(helado: catalogoHelados[6], cantidad: 5)],
    total: 27.50,
    estado: 'Pendiente',
    cliente: 'Julio Iglesias',
  ),
  Venta(
    id: 'V-006',
    fecha: DateTime(2026, 4, 8, 13, 0),
    items: [CartItem(helado: catalogoHelados[0], cantidad: 2), CartItem(helado: catalogoHelados[3], cantidad: 2)],
    total: 26.00,
    estado: 'Completada',
    cliente: 'Sofía Castro',
  ),
  Venta(
    id: 'V-007',
    fecha: DateTime(2026, 4, 10, 17, 30),
    items: [CartItem(helado: catalogoHelados[1], cantidad: 3)],
    total: 21.00,
    estado: 'Completada',
    cliente: 'Pedro Sánchez',
  ),
  Venta(
    id: 'V-008',
    fecha: DateTime(2026, 4, 12, 12, 0),
    items: [CartItem(helado: catalogoHelados[4], cantidad: 2), CartItem(helado: catalogoHelados[5], cantidad: 2)],
    total: 27.00,
    estado: 'Cancelada',
    cliente: 'Laura Gómez',
  ),
  Venta(
    id: 'V-009',
    fecha: DateTime.now().subtract(const Duration(hours: 3)),
    items: [CartItem(helado: catalogoHelados[2], cantidad: 1), CartItem(helado: catalogoHelados[6], cantidad: 4)],
    total: 29.50,
    estado: 'Completada',
    cliente: 'José Martínez',
  ),
  Venta(
    id: 'V-010',
    fecha: DateTime.now().subtract(const Duration(minutes: 15)),
    items: [CartItem(helado: catalogoHelados[0], cantidad: 6)],
    total: 36.00,
    estado: 'Completada',
    cliente: 'Carmen Ruiz',
  ),
];

final List<IndicadorData> indicadores = [
  const IndicadorData(
    nombre: 'Disponibilidad del Catálogo',
    valorPre: 45.0,
    valorPost: 98.0,
    unidad: '%',
  ),
  const IndicadorData(
    nombre: 'Reducción de Errores',
    valorPre: 12.0,
    valorPost: 2.0,
    unidad: 'errores',
  ),
  const IndicadorData(
    nombre: 'Tiempo de Pedidos',
    valorPre: 15.0,
    valorPost: 4.0,
    unidad: 'min',
  ),
  const IndicadorData(
    nombre: 'Satisfacción del Cliente',
    valorPre: 55.0,
    valorPost: 92.0,
    unidad: '%',
  ),
];

final List<UserProfile> usuariosSimulados = [
  const UserProfile(
    id: 'u1',
    nombres: 'Cristofer Estiben',
    apellidos: 'Moreno Cortez',
    celular: '933832602',
    dni: '12345678',
    email: 'cristofer@chilcanito.com',
    rol: 'administrador',
  ),
  const UserProfile(
    id: 'u2',
    nombres: 'Ana María',
    apellidos: 'García Prado',
    celular: '987654321',
    dni: '87654321',
    email: 'ana.ventas@chilcanito.com',
    rol: 'vendedor',
  ),
  const UserProfile(
    id: 'u3',
    nombres: 'Luis Alberto',
    apellidos: 'Robles Silva',
    celular: '955443322',
    dni: '55667788',
    email: 'luis.robles@gmail.com',
    rol: 'usuario',
  ),
  const UserProfile(
    id: 'u4',
    nombres: 'María Fernanda',
    apellidos: 'Castro Alva',
    celular: '944332211',
    dni: '11223344',
    email: 'maria.fernanda@gmail.com',
    rol: 'usuario',
  ),
];

