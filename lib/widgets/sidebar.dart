import 'package:flutter/material.dart';

class Sidebar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemSelected;

  const Sidebar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80,
      color: Colors.white,
      child: Column(
        children: [
          const SizedBox(height: 20),
          // Menu Icon
          IconButton(
            icon: const Icon(Icons.menu, color: Colors.blue),
            onPressed: () {},
          ),
          const SizedBox(height: 20),
          // Navigation Icons
          _buildNavItem(0, Icons.home_outlined, Icons.home),
          _buildNavItem(1, Icons.calendar_today_outlined, Icons.calendar_today),
          _buildNavItem(2, Icons.medication_outlined, Icons.medication),
          _buildNavItem(3, Icons.description_outlined, Icons.description),
          _buildNavItem(4, Icons.person_outlined, Icons.person),
          _buildNavItem(5, Icons.history, Icons.history),
        ],
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, IconData selectedIcon) {
    final isSelected = selectedIndex == index;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: GestureDetector(
        onTap: () => onItemSelected(index),
        child: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: isSelected ? Colors.cyan.shade400 : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            isSelected ? selectedIcon : icon,
            color: isSelected ? Colors.white : Colors.grey.shade600,
            size: 24,
          ),
        ),
      ),
    );
  }
}
