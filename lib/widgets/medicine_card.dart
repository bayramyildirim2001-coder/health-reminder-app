import 'package:flutter/material.dart';
import '../models/database_models.dart';

class MedicineCard extends StatelessWidget {
  final Medicine medicine;
  final VoidCallback onEdit;

  const MedicineCard({super.key, required this.medicine, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    medicine.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF00C9B7),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.grey),
                  onPressed: onEdit,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  splashRadius: 20,
                ),
              ],
            ),
            const SizedBox(height: 8),
            _buildDetailRow(Icons.medical_services, medicine.dosage),
            const SizedBox(height: 4),
            _buildDetailRow(Icons.schedule, _getFrequencyText(medicine)),
            const SizedBox(height: 4),
            _buildDetailRow(Icons.timelapse, medicine.duration),
            const SizedBox(height: 4),
            _buildDetailRow(
              Icons.calendar_today,
              'Start: ${medicine.startDate}',
            ),
            const SizedBox(height: 4),
            _buildDetailRow(
              medicine.hungry ? Icons.restaurant : Icons.no_food,
              medicine.hungry ? 'Before Meal' : 'After Meal',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Text(
          text,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[800],
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  String _getFrequencyText(Medicine medicine) {
    List<String> parts = [];
    if (medicine.morning) parts.add('Sabah');
    if (medicine.noon) parts.add('Öğle');
    if (medicine.evening) parts.add('Akşam');
    return parts.isEmpty ? 'Belirtilmedi' : parts.join(', ');
  }
}
