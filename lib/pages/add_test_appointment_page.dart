import 'package:flutter/material.dart';
import '../models/database_models.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';

class AddTestAppointmentPage extends StatefulWidget {
  const AddTestAppointmentPage({super.key});

  @override
  State<AddTestAppointmentPage> createState() => _AddTestAppointmentPageState();
}

class _AddTestAppointmentPageState extends State<AddTestAppointmentPage> {
  final _formKey = GlobalKey<FormState>();

  // Data Lists
  List<String> _cities = [];
  List<Hospital> _hospitals = [];
  List<MedicalTest> _tests = [];

  // Selections
  String? _selectedCity;
  Hospital? _selectedHospital;
  MedicalTest? _selectedTest;
  DateTime? _selectedDate;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    final cities = await DatabaseService().getCities();
    final tests = await DatabaseService().getTests();
    setState(() {
      _cities = cities;
      _tests = tests;
    });
  }

  Future<void> _onCityChanged(String? city) async {
    setState(() {
      _selectedCity = city;
      _selectedHospital = null;
      _hospitals = [];
    });
    if (city != null) {
      final hospitals = await DatabaseService().getHospitalsByCity(city);
      setState(() {
        _hospitals = hospitals;
      });
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );

    if (pickedDate != null && context.mounted) {
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );

      if (pickedTime != null) {
        setState(() {
          _selectedDate = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
        });
      } else {
        // Did not pick time, maybe assume start of day?
        // Or just don't set it?
        // Let's set it to date with 00:00 or current time?
        // Better: require time. If cancelled, don't set date.
      }
    }
  }

  Future<void> _saveAppointment() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Lütfen tarih ve saat seçiniz')),
        );
        return;
      }

      setState(() => _isLoading = true);

      try {
        final appointment = MedicalTestAppointment(
          tesAppId: 0,
          hosId: _selectedHospital!.hosId,
          mtId: _selectedTest!.mtId,
          appointmentDate: _selectedDate!.toIso8601String(),
        );

        await DatabaseService().insertTestAppointment(appointment);

        // Use the existing helper for appointments (reminds 1 day and 6 hours before)
        await NotificationService().scheduleAppointmentNotification(
          DateTime.now().millisecondsSinceEpoch % 100000,
          '${_selectedTest!.name} Tahlili',
          _selectedDate!,
        );

        if (mounted) {
          Navigator.pop(context, true);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Hata: $e')));
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tahlil Randevusu Ekle')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // City Selection
              DropdownButtonFormField<String>(
                initialValue: _selectedCity,
                decoration: _inputDecoration('Şehir', Icons.location_city),
                items: _cities.map((city) {
                  return DropdownMenuItem(value: city, child: Text(city));
                }).toList(),
                onChanged: _onCityChanged,
                validator: (value) => value == null ? 'Şehir seçiniz' : null,
              ),
              const SizedBox(height: 16),

              // Hospital Selection
              DropdownButtonFormField<Hospital>(
                key: ValueKey(_selectedCity),
                initialValue: _selectedHospital,
                decoration: _inputDecoration('Hastane', Icons.local_hospital),
                items: _hospitals.map((hospital) {
                  return DropdownMenuItem(
                    value: hospital,
                    child: Text(hospital.name),
                  );
                }).toList(),
                onChanged: (val) {
                  setState(() {
                    _selectedHospital = val;
                  });
                },
                validator: (value) => value == null ? 'Hastane seçiniz' : null,
              ),
              const SizedBox(height: 16),

              // Test Selection
              DropdownButtonFormField<MedicalTest>(
                initialValue: _selectedTest,
                decoration: _inputDecoration('Tahlil', Icons.biotech),
                items: _tests.map((test) {
                  return DropdownMenuItem(value: test, child: Text(test.name));
                }).toList(),
                onChanged: (val) {
                  setState(() {
                    _selectedTest = val;
                  });
                },
                validator: (value) => value == null ? 'Tahlil seçiniz' : null,
              ),
              const SizedBox(height: 16),

              // Date & Time Picker
              InkWell(
                onTap: () => _selectDate(context),
                child: InputDecorator(
                  decoration: _inputDecoration(
                    'Tarih ve Saat',
                    Icons.calendar_today,
                  ),
                  child: Text(
                    _selectedDate == null
                        ? 'Tarih ve Saat Seçiniz'
                        : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year} ${_selectedDate!.hour.toString().padLeft(2, '0')}:${_selectedDate!.minute.toString().padLeft(2, '0')}',
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Submit Button
              ElevatedButton(
                onPressed: _isLoading ? null : _saveAppointment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C63FF),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Tahlil Randevusu Oluştur',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Colors.blueGrey),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      filled: true,
      fillColor: Colors.white,
    );
  }
}
