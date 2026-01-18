import 'package:flutter/material.dart';

class PlaceholderPage extends StatelessWidget {
  final String title;
  final Color? color;

  const PlaceholderPage({super.key, required this.title, this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: color ?? Colors.white,
      child: Center(
        child: Text(
          title,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
