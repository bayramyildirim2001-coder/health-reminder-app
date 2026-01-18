import 'package:flutter/material.dart';
import '../models/database_models.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';

class AddMedicinePage extends StatefulWidget {
  final Medicine? medicine;

  const AddMedicinePage({super.key, this.medicine});

  @override
  State<AddMedicinePage> createState() => _AddMedicinePageState();
}

class _AddMedicinePageState extends State<AddMedicinePage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _dosageController;
  // late TextEditingController _frequencyController; // Removed
  // late TextEditingController _durationController; // Removed
  late TextEditingController _startDateController;
  String? _selectedDuration; // Added for dropdown
  bool _morning = false;
  bool _noon = false;
  bool _evening = false;
  bool _isHungry = false;

  final Map<String, int> _durationMap = {
    '1 Hafta': 7,
    '2 Hafta': 14,
    '1 Ay': 30,
    '2 Ay': 60,
    '3 Ay': 90,
  };

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.medicine?.name ?? '');
    _dosageController = TextEditingController(
      text: widget.medicine?.dosage ?? '',
    );
    _morning = widget.medicine?.morning ?? false;
    _noon = widget.medicine?.noon ?? false;
    _evening = widget.medicine?.evening ?? false;

    // _durationController = ... // Removed
    _selectedDuration = widget.medicine?.duration;

    // Migrate old English values to Turkish if needed
    if (_selectedDuration != null) {
      if (_selectedDuration!.contains('Week')) {
        _selectedDuration = _selectedDuration!
            .replaceAll('Week', 'Hafta')
            .replaceAll('Weeks', 'Hafta');
      } else if (_selectedDuration!.contains('Month')) {
        _selectedDuration = _selectedDuration!
            .replaceAll('Month', 'Ay')
            .replaceAll('Months', 'Ay');
      }
    }

    // Map existing custom duration to closest option or null if not found
    // For simplicity, if not found, we might reset or show error.
    // Assuming new flow ensures valid values.
    if (_selectedDuration != null &&
        !_durationMap.containsKey(_selectedDuration)) {
      _selectedDuration = null; // Reset if invalid/custom
    }

    _startDateController = TextEditingController(
      text:
          widget.medicine?.startDate ??
          DateTime.now().toIso8601String().split('T')[0],
    );
    _isHungry = widget.medicine?.hungry ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dosageController.dispose();
    // _frequencyController.dispose();
    // _durationController.dispose();
    _startDateController.dispose();
    super.dispose();
  }

  Future<void> _saveMedicine() async {
    if (_formKey.currentState!.validate()) {
      if (!_morning && !_noon && !_evening) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Lütfen en az bir zaman dilimi seçiniz (Sabah, Öğle, Akşam)',
            ),
          ),
        );
        return;
      }

      final name = _nameController.text;
      final dosage = _dosageController.text;
      final duration = _selectedDuration!;
      final startDateStr = _startDateController.text;

      // Calculate End Date
      DateTime start = DateTime.parse(startDateStr);
      int days = _durationMap[duration]!;
      DateTime end = start.add(Duration(days: days));
      String endDateStr = end.toIso8601String().split('T')[0];

      final medicine = Medicine(
        medId: widget.medicine?.medId ?? 0, // 0 for new ID
        name: name,
        dosage: dosage,
        morning: _morning,
        noon: _noon,
        evening: _evening,
        duration: duration,
        startDate: startDateStr,
        endDate: endDateStr,
        hungry: _isHungry,
      );

      if (widget.medicine == null) {
        final id = await DatabaseService().insertMedicine(medicine);
        // medicine object needs the ID for notification ID generation
        final newMed = Medicine(
          medId: id,
          name: name,
          dosage: dosage,
          morning: _morning,
          noon: _noon,
          evening: _evening,
          duration: duration,
          startDate: startDateStr,
          endDate: endDateStr,
          hungry: _isHungry,
        );
        await NotificationService().scheduleMedicineNotification(newMed);
      } else {
        await DatabaseService().updateMedicine(medicine);
        // Ideally cancel old ones first based on old ID.
        // NotificationService overwrites by ID so it works IF ID matches.
        await NotificationService().scheduleMedicineNotification(medicine);
      }

      if (!mounted) return;
      Navigator.pop(context, true);
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      if (!mounted) return;
      setState(() {
        _startDateController.text = picked.toIso8601String().split('T')[0];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.medicine == null ? 'İlaç Ekle' : 'İlaç Düzenle'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'İlaç Adı',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Lütfen ilaç adını giriniz';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _dosageController,
                decoration: const InputDecoration(
                  labelText: 'Dozaj (örn. 500mg)',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Lütfen dozajı giriniz';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Frequency Checkboxes
              const Text(
                'Kullanım Zamanı',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              CheckboxListTile(
                title: const Text('Sabah'),
                value: _morning,
                onChanged: (val) => setState(() => _morning = val ?? false),
              ),
              CheckboxListTile(
                title: const Text('Öğle'),
                value: _noon,
                onChanged: (val) => setState(() => _noon = val ?? false),
              ),
              CheckboxListTile(
                title: const Text('Akşam'),
                value: _evening,
                onChanged: (val) => setState(() => _evening = val ?? false),
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                initialValue: _selectedDuration,
                decoration: const InputDecoration(
                  labelText: 'Süre',
                  border: OutlineInputBorder(),
                ),
                items: _durationMap.keys.map((String duration) {
                  // For display friendliness we can map keys to Turkish too if needed
                  // But for now let's just translate label
                  return DropdownMenuItem<String>(
                    value: duration,
                    child: Text(duration),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedDuration = newValue;
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Lütfen süre seçiniz';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _startDateController,
                readOnly: true,
                onTap: _selectDate,
                decoration: const InputDecoration(
                  labelText: 'Başlangıç Tarihi',
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Lütfen başlangıç tarihi seçiniz';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text('Aç Karnına?'),
                value: _isHungry,
                onChanged: (bool value) {
                  setState(() {
                    _isHungry = value;
                  });
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _saveMedicine,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00C9B7),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'İlacı Kaydet',
                    style: TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ),
              ),
              if (widget.medicine != null) ...[
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton(
                    onPressed: () async {
                      // Confirm delete
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('İlacı Sil'),
                          content: const Text(
                            'Bu ilacı silmek istediğinize emin misiniz?',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('İptal'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context, true),
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.red,
                              ),
                              child: const Text('Sil'),
                            ),
                          ],
                        ),
                      );

                      if (confirm == true) {
                        await DatabaseService().deleteMedicine(
                          widget.medicine!.medId,
                        );
                        if (!context.mounted) return;
                        Navigator.pop(context, true);
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('İlacı Sil'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
