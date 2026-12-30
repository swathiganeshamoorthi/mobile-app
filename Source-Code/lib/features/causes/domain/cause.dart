import 'package:flutter/material.dart';

class Cause {
  const Cause({
    required this.id,
    required this.title,
    required this.organization,
    required this.category,
    required this.raised,
    required this.goal,
    required this.daysLeft,
    required this.icon,
    required this.color,
    required this.description,
  });

  final String id;
  final String title;
  final String organization;
  final String category;
  final int raised;
  final int goal;
  final int daysLeft;
  final IconData icon;
  final Color color;
  final String description;
}
