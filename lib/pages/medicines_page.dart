import 'package:flutter/material.dart';
import '../models/database_models.dart';
import '../services/database_service.dart';
import '../widgets/medicine_card.dart';
import 'add_medicine_page.dart';

class MedicinesPage extends StatefulWidget {
  const MedicinesPage({super.key});

  @override
  State<MedicinesPage> createState() => _MedicinesPageState();
}

class _MedicinesPageState extends State<MedicinesPage> {
  List<Medicine> _medicines = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMedicines();
  }

  Future<void> _loadMedicines() async {
    setState(() => _isLoading = true);
    final medicines = await DatabaseService().getMedicines();
    setState(() {
      _medicines = medicines;
      _isLoading = false;
    });
  }

  Future<void> _navigateToAddEditMedicine([Medicine? medicine]) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddMedicinePage(medicine: medicine),
      ),
    );

    if (result == true) {
      _loadMedicines();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF5FAFA),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);

    final activeMedicines = _medicines.where((m) {
      if (m.endDate == null) return true;
      final end = DateTime.parse(m.endDate!);
      return !end.isBefore(todayDate);
    }).toList();

    final pastMedicines = _medicines.where((m) {
      if (m.endDate == null) return false;
      final end = DateTime.parse(m.endDate!);
      return end.isBefore(todayDate);
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF5FAFA),
      appBar: AppBar(
        title: const Text('İlaçlar'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.black),
            onPressed: _loadMedicines,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton.icon(
              onPressed: () => _navigateToAddEditMedicine(),
              icon: const Icon(Icons.add),
              label: const Text('Yeni İlaç Ekle'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00C9B7),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 24),
            if (activeMedicines.isNotEmpty) ...[
              const Text(
                'Aktif İlaçlar',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF00C9B7),
                ),
              ),
              const SizedBox(height: 12),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: activeMedicines.length,
                itemBuilder: (context, index) {
                  final medicine = activeMedicines[index];
                  return MedicineCard(
                    medicine: medicine,
                    onEdit: () => _navigateToAddEditMedicine(medicine),
                  );
                },
              ),
            ],
            if (activeMedicines.isEmpty && pastMedicines.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 40),
                  child: Text(
                    'Henüz ilaç eklenmedi',
                    style: TextStyle(color: Colors.grey[400], fontSize: 16),
                  ),
                ),
              ),
            if (pastMedicines.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text(
                'Geçmiş İlaçlar',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 12),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: pastMedicines.length,
                itemBuilder: (context, index) {
                  final medicine = pastMedicines[index];
                  return Opacity(
                    opacity: 0.6,
                    child: MedicineCard(
                      medicine: medicine,
                      onEdit: () => _navigateToAddEditMedicine(medicine),
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
