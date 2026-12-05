import 'package:flutter/material.dart';

/// Egyedi GPU-rajzolt formák típusai
enum ShapeArtType {
  apple,
  star,
  orangeFruit,
  moon,
}

/// Shape modell a leírás tulajdonságaival
@immutable
class Shape {
  final String name;
  final String icon;
  final String colorName;
  final Color color;
  final ShapeArtType artType;
  final IconData fallbackIcon;

  const Shape({
    required this.name,
    required this.icon,
    required this.colorName,
    required this.color,
    required this.artType,
    required this.fallbackIcon,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Shape && runtimeType == other.runtimeType && name == other.name;

  @override
  int get hashCode => name.hashCode;
}

/// ColorCircle modell
@immutable
class ColorCircle {
  final String colorName;
  final Color color;

  const ColorCircle(
    this.color, {
    this.colorName = '',
  });
}

/// Alapértelmezett alak- és színkészlet
const List<Shape> defaultShapes = [
  Shape(
    name: 'ALMA',
    icon: 'app/assets/icons/alma_icon.svg',
    colorName: 'PIROS',
    color: Color(0xFFF32020),
    artType: ShapeArtType.apple,
    fallbackIcon: Icons.apple,
  ),
  Shape(
    name: 'CSILLAG',
    icon: 'app/assets/icons/csillag_icon.png',
    colorName: 'SÁRGA',
    color: Color(0xFFFFBC00),
    artType: ShapeArtType.star,
    fallbackIcon: Icons.star,
  ),
  Shape(
    name: 'NARANCS',
    icon: 'app/assets/icons/narancs_icon.png',
    colorName: 'NARANCS',
    color: Color(0xFFFF7A00),
    artType: ShapeArtType.orangeFruit,
    fallbackIcon: Icons.circle,
  ),
  Shape(
    name: 'HOLD',
    icon: 'app/assets/icons/hold_icon.png',
    colorName: 'FEHÉR',
    color: Colors.white,
    artType: ShapeArtType.moon,
    fallbackIcon: Icons.nightlight_round,
  ),
];

/// Map (Dictionary): Key = Shape, Value = Color
Map<Shape, Color> buildShapeColorMap(List<Shape> shapes) {
  return {
    for (final shape in shapes) shape: shape.color,
  };
}