import 'package:flutter/material.dart';

class CategoryBadge extends StatelessWidget {
  final String category;

  const CategoryBadge({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    Color color;
    IconData icon;

    switch (category) {
      case 'Work':
        color = const Color(0xFF7C4DFF); // Violet
        icon = Icons.work_outline;
        break;
      case 'Personal':
        color = const Color(0xFF00E5FF); // Teal
        icon = Icons.person_outline;
        break;
      case 'Shopping':
        color = const Color(0xFFFF4081); // Cyber pink
        icon = Icons.shopping_bag_outlined;
        break;
      case 'Health':
        color = const Color(0xFF00E676); // Lime green
        icon = Icons.favorite_border;
        break;
      default:
        color = const Color(0xFF94A3B8); // Slate grey
        icon = Icons.label_outline;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withValues(alpha: 0.4),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            category,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
