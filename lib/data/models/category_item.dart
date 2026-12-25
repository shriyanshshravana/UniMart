import 'package:material_ui/material_ui.dart';

class CategoryItem {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final Color softColor;
  final String description;

  const CategoryItem({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.softColor,
    this.description = '',
  });
}
