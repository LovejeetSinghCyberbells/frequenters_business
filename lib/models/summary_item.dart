import 'dart:ui';
import 'package:flutter/material.dart';

class SummaryItem {
  final String label;
  final int count;
  final Color color;
  final Color bg;
  final IconData icon;
  const SummaryItem({
    required this.label,
    required this.count,
    required this.color,
    required this.bg,
    required this.icon,
  });
}
