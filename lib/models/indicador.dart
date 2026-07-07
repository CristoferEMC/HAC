class IndicadorData {
  final String nombre;
  final double valorPre;
  final double valorPost;
  final String unidad;
  final String icono;

  const IndicadorData({
    required this.nombre,
    required this.valorPre,
    required this.valorPost,
    required this.unidad,
    this.icono = '',
  });

  double get mejora => ((valorPost - valorPre) / valorPre * 100).abs();
}
