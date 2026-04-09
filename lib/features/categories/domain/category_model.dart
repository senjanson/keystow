import 'package:flutter/material.dart';

class CategoryModel {
  final String id;
  final String name;
  final String? icon;
  final int? colorValue;
  final String? parentId;
  final int sortOrder;

  const CategoryModel({
    required this.id,
    required this.name,
    this.icon,
    this.colorValue,
    this.parentId,
    required this.sortOrder,
  });

  Color? get color => colorValue != null ? Color(colorValue!) : null;

  IconData get iconData {
    switch (icon) {
      case 'work':
        return Icons.work_outline;
      case 'home':
        return Icons.home_outlined;
      case 'shopping':
        return Icons.shopping_bag_outlined;
      case 'finance':
        return Icons.account_balance_outlined;
      case 'social':
        return Icons.people_outline;
      case 'entertainment':
        return Icons.movie_outlined;
      case 'travel':
        return Icons.flight_outlined;
      case 'health':
        return Icons.health_and_safety_outlined;
      default:
        return Icons.folder_outlined;
    }
  }

  CategoryModel copyWith({
    String? id,
    String? name,
    String? icon,
    int? colorValue,
    String? parentId,
    int? sortOrder,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      colorValue: colorValue ?? this.colorValue,
      parentId: parentId ?? this.parentId,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}

/// 预设分类图标
const kCategoryIcons = <String, IconData>{
  'folder': Icons.folder_outlined,
  'work': Icons.work_outline,
  'home': Icons.home_outlined,
  'shopping': Icons.shopping_bag_outlined,
  'finance': Icons.account_balance_outlined,
  'social': Icons.people_outline,
  'entertainment': Icons.movie_outlined,
  'travel': Icons.flight_outlined,
  'health': Icons.health_and_safety_outlined,
};

/// 预设分类颜色
const kCategoryColors = <Color>[
  Color(0xFF007AFF),
  Color(0xFF34C759),
  Color(0xFFFF9500),
  Color(0xFFFF3B30),
  Color(0xFFAF52DE),
  Color(0xFF5856D6),
  Color(0xFFFF2D55),
  Color(0xFF00C7BE),
];
