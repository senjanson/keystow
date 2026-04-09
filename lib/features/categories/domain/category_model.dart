import 'package:flutter/material.dart';

const _sentinel = Object();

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
    Object? icon = _sentinel,
    Object? colorValue = _sentinel,
    Object? parentId = _sentinel,
    int? sortOrder,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon == _sentinel ? this.icon : icon as String?,
      colorValue: colorValue == _sentinel ? this.colorValue : colorValue as int?,
      parentId: parentId == _sentinel ? this.parentId : parentId as String?,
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
