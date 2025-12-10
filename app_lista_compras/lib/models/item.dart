class Item {
  final String id;
  final String nombre;
  final bool comprado;
  final double precio; // Lempiras
  final int cantidad;

  const Item({
    required this.id,
    required this.nombre,
    this.comprado = false,
    this.precio = 0.0,
    this.cantidad = 1,
  });

  Item copyWith(
      {String? id,
      String? nombre,
      bool? comprado,
      double? precio,
      int? cantidad}) {
    return Item(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      comprado: comprado ?? this.comprado,
      precio: precio ?? this.precio,
      cantidad: cantidad ?? this.cantidad,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'comprado': comprado,
      'precio': precio,
      'cantidad': cantidad,
    };
  }

  factory Item.fromMap(Map<String, dynamic> map) {
    return Item(
      id: map['id'] as String,
      nombre: map['nombre'] as String,
      comprado: map['comprado'] as bool? ?? false,
      precio: (map['precio'] as num?)?.toDouble() ?? 0.0,
      cantidad: (map['cantidad'] as num?)?.toInt() ?? 1,
    );
  }
}
