import 'package:flutter/material.dart';

enum Category { fridge, pantry, spices, freezer, other }

class InventoryItem {
  final String id;
  final String name;
  final Category category;
  final DateTime expiryDate;
  final String quantity;
  bool isSelected;

  InventoryItem({
    required this.id,
    required this.name,
    required this.category,
    required this.expiryDate,
    required this.quantity,
    this.isSelected = false,
  });

  bool get isExpiringSoon {
    final difference = expiryDate.difference(DateTime.now()).inDays;
    return difference >= 0 && difference <= 3;
  }
}
