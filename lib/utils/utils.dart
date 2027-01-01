import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:notesapp/utils/priority.dart';

class PriorityStyle {
  final Color accent;
  final Color background;
  final String label;

  const PriorityStyle({
    required this.accent,
    required this.background,
    required this.label,
  });
}

PriorityStyle getPriorityStyle(
  String priority, {
  Brightness brightness = Brightness.light,
}) {
  final isDark = brightness == Brightness.dark;
  if (priority == Priority.high.name) {
    return PriorityStyle(
      accent: isDark ? const Color(0xFFEF5350) : const Color(0xFFD32F2F),
      background: isDark ? const Color(0xFF3B1B1D) : const Color(0xFFFFEBEE),
      label: 'High',
    );
  }
  if (priority == Priority.medium.name) {
    return PriorityStyle(
      accent: isDark ? const Color(0xFFFFB74D) : const Color(0xFFEF6C00),
      background: isDark ? const Color(0xFF3B2A14) : const Color(0xFFFFF3E0),
      label: 'Medium',
    );
  }
  return PriorityStyle(
    accent: isDark ? const Color(0xFF66BB6A) : const Color(0xFF2E7D32),
    background: isDark ? const Color(0xFF19321C) : const Color(0xFFE8F5E9),
    label: 'Low',
  );
}

Color getPriorityColor(String priority) => getPriorityStyle(priority).background;

Priority? priorityFromString(String priorityString) {
  try {
    return Priority.values.byName(priorityString);
  } catch (e) {
    return null;
  }
}

String formatNoteDate(DateTime date, {bool includeTime = false}) {
  return includeTime
      ? DateFormat('MMM d, y • h:mm a').format(date)
      : DateFormat('MMM d, y').format(date);
}

Map<String, String> sortOptions = {
  'Updated Desc': 'Sort by Recently Updated',
  'Title Asc': 'Sort by Title (A–Z)',
  'Title Desc': 'Sort by Title (Z–A)',
  'Index Asc': 'Sort by Oldest First',
  'Index Desc': 'Sort by Newest First',
};
