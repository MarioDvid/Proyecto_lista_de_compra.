import 'package:flutter/material.dart';

/// Categorías base. Usamos String para mantener compatibilidad con tu storage.
class Categoria {
  static const despensa = 'Despensa';
  static const lacteos = 'Lácteos';
  static const carnes = 'Carnes';
  static const panaderia = 'Panadería';
  static const bebidas = 'Bebidas';
  static const limpieza = 'Limpieza';
  static const higiene = 'Higiene';
  static const otros = 'Otros';

  static const todas = <String>{
    despensa,
    lacteos,
    carnes,
    panaderia,
    bebidas,
    limpieza,
    higiene,
    otros
  };
}

/// Mapa de categoría → (icono, color)
({IconData icon, Color color}) categoriaVisual(
  String categoria,
  ColorScheme scheme,
) {
  switch (categoria) {
    case Categoria.despensa:
      return (icon: Icons.inventory_2_rounded, color: scheme.primary);
    case Categoria.lacteos:
      return (icon: Icons.icecream_rounded, color: scheme.tertiary);
    case Categoria.carnes:
      return (icon: Icons.set_meal_rounded, color: scheme.secondary);
    case Categoria.panaderia:
      return (icon: Icons.bakery_dining_rounded, color: scheme.primary);
    case Categoria.bebidas:
      return (icon: Icons.local_drink_rounded, color: scheme.secondary);
    case Categoria.limpieza:
      return (icon: Icons.soap_rounded, color: scheme.tertiary);
    case Categoria.higiene:
      return (icon: Icons.health_and_safety_rounded, color: scheme.primary);
    default:
      return (icon: Icons.local_mall_rounded, color: scheme.primary);
  }
}

/// Heurística simple: infiere categoría por palabras clave del nombre
String inferirCategoria(String nombre) {
  final n = nombre.toLowerCase();
  bool hasAny(Iterable<String> ks) => ks.any((k) => n.contains(k));

  if (hasAny(['leche', 'queso', 'mantequilla', 'yogurt', 'lácte', 'lacte'])) {
    return Categoria.lacteos;
  }
  if (hasAny(
      ['carne', 'pollo', 'pescado', 'chuleta', 'molida', 'res', 'cerdo'])) {
    return Categoria.carnes;
  }
  if (hasAny(['pan', 'tortilla', 'pan molde', 'baguette'])) {
    return Categoria.panaderia;
  }
  if (hasAny(['jugo', 'gaseosa', 'soda', 'agua', 'bebida', 'café'])) {
    return Categoria.bebidas;
  }
  if (hasAny([
    'detergente',
    'suavizante',
    'cloro',
    'desinfectante',
    'jabón de ropa'
  ])) {
    return Categoria.limpieza;
  }
  if (hasAny([
    'pasta dental',
    'shampoo',
    'higiénic',
    'toalla',
    'enjuague',
    'desodor'
  ])) {
    return Categoria.higiene;
  }
  if (hasAny([
    'arroz',
    'frijol',
    'harina',
    'azúcar',
    'aceite',
    'sal',
    'avena',
    'cereal',
    'pasta',
    'salsa'
  ])) {
    return Categoria.despensa;
  }
  return Categoria.otros;
}
