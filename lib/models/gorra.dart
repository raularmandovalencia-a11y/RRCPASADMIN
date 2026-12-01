class Gorra {
  final int id;
  final String nombre;
  final int precio;
  final bool disponible;
  final int stock;
  final String categoria;
  final String imagen1;
  final String descripcion; // NUEVO
  final String promocion; // NUEVO

  const Gorra({
    required this.id,
    required this.nombre,
    required this.precio,
    required this.disponible,
    required this.stock,
    required this.categoria,
    required this.imagen1,
    required this.descripcion, // NUEVO
    required this.promocion, // NUEVO
  });

  // Convierte una fila de Supabase en una gorra
  factory Gorra.fromMap(Map<String, dynamic> mapa) {
    return Gorra(
      id: mapa['id'] as int,
      nombre: mapa['nombre'] as String,
      precio: mapa['precio'] as int,
      disponible: mapa['disponible'] as bool,
      stock: mapa['stock'] as int,
      categoria: (mapa['categoria'] ?? '') as String,
      imagen1: (mapa['imagen1'] ?? '') as String,
      descripcion: (mapa['descripcion'] ?? '') as String, // NUEVO
      promocion: (mapa['promocion'] ?? '') as String, // NUEVO
    );
  }

  // Crea una copia de la gorra cambiando solo lo que le indiques
  Gorra copyWith({bool? disponible, int? stock}) {
    return Gorra(
      id: id,
      nombre: nombre,
      precio: precio,
      disponible: disponible ?? this.disponible,
      stock: stock ?? this.stock,
      categoria: categoria,
      imagen1: imagen1,
      descripcion: descripcion, // NUEVO
      promocion: promocion, // NUEVO
    );
  }
}