import 'package:material_ui/material_ui.dart';
import '../models/category_item.dart';

class CategoriesData {
  CategoriesData._();

  static const List<CategoryItem> all = [
    CategoryItem(
      id: 'used_books',
      name: 'Used Books',
      icon: Icons.menu_book_rounded,
      color: Color(0xFF6246EA),
      softColor: Color(0xFFEFECFD),
      description: 'Novels, reference & semester reads',
    ),
    CategoryItem(
      id: 'engineering_books',
      name: 'Engineering Books',
      icon: Icons.engineering_rounded,
      color: Color(0xFF3925A8),
      softColor: Color(0xFFECEAFD),
      description: 'Core CSE, ECE, ME & CE textbooks',
    ),
    CategoryItem(
      id: 'notes',
      name: 'Notes',
      icon: Icons.edit_note_rounded,
      color: Color(0xFF24A46B),
      softColor: Color(0xFFE6F6EE),
      description: 'Handwritten topper & lab notes',
    ),
    CategoryItem(
      id: 'stationery',
      name: 'Stationery',
      icon: Icons.draw_rounded,
      color: Color(0xFFF2A93B),
      softColor: Color(0xFFFEF5E7),
      description: 'Drafters, pens, sheets & kits',
    ),
    CategoryItem(
      id: 'calculators',
      name: 'Calculators',
      icon: Icons.calculate_rounded,
      color: Color(0xFF0EA5E9),
      softColor: Color(0xFFE6F5FC),
      description: 'Casio fx-991EX, CW & scientific',
    ),
    CategoryItem(
      id: 'electronics',
      name: 'Electronics',
      icon: Icons.devices_other_rounded,
      color: Color(0xFF7C3AED),
      softColor: Color(0xFFF2ECFE),
      description: 'Keyboards, mice, chargers & more',
    ),
    CategoryItem(
      id: 'laptops',
      name: 'Laptops',
      icon: Icons.laptop_mac_rounded,
      color: Color(0xFF4F46E5),
      softColor: Color(0xFFECEDFC),
      description: 'Verified student laptops & tablets',
    ),
    CategoryItem(
      id: 'headphones',
      name: 'Headphones',
      icon: Icons.headphones_rounded,
      color: Color(0xFFE05252),
      softColor: Color(0xFFFCECEC),
      description: 'ANC headsets, earbuds & audio',
    ),
    CategoryItem(
      id: 'sports',
      name: 'Sports Equipment',
      icon: Icons.sports_cricket_rounded,
      color: Color(0xFF16A34A),
      softColor: Color(0xFFE7F6EC),
      description: 'Shoes, rackets, balls & fitness',
    ),
    CategoryItem(
      id: 'hostel',
      name: 'Hostel Essentials',
      icon: Icons.chair_rounded,
      color: Color(0xFFD97706),
      softColor: Color(0xFFFCF2E3),
      description: 'Lamps, kettles, tables & organizers',
    ),
    CategoryItem(
      id: 'bags',
      name: 'College Bags',
      icon: Icons.backpack_rounded,
      color: Color(0xFF0D9488),
      softColor: Color(0xFFE6F5F3),
      description: 'Laptop backpacks & travel duffels',
    ),
    CategoryItem(
      id: 'bicycles',
      name: 'Bicycles',
      icon: Icons.pedal_bike_rounded,
      color: Color(0xFF2563EB),
      softColor: Color(0xFFE9F0FD),
      description: 'Geared, hybrid & campus cruisers',
    ),
    CategoryItem(
      id: 'others',
      name: 'Others',
      icon: Icons.grid_view_rounded,
      color: Color(0xFF64748B),
      softColor: Color(0xFFEEF1F5),
      description: 'Lab coats, instruments & misc',
    ),
  ];

  static CategoryItem byId(String id) {
    return all.firstWhere(
      (c) => c.id == id,
      orElse: () => all.last,
    );
  }
}
