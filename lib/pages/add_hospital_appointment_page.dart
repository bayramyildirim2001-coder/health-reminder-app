import 'package:flutter/material.dart';
import '../models/database_models.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';

class AddHospitalAppointmentPage extends StatefulWidget {
  const AddHospitalAppointmentPage({super.key});

  @override
  State<AddHospitalAppointmentPage> createState() =>
      _AddHospitalAppointmentPageState();
}

class _AddHospitalAppointmentPageState
    extends State<AddHospitalAppointmentPage> {
  final _formKey = GlobalKey<FormState>();

  // Data Lists
  List<String> _cities = [];
  List<Hospital> _hospitals = [];
  List<Section> _sections = [];

  // Selections
  String? _selectedCity;
  Hospital? _selectedHospital;
  Section? _selectedSection;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    final cities = await DatabaseService().getCities();
    final sections = await DatabaseService().getSections();
    setState(() {
      _cities = cities;
      _sections = sections;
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
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  Future<void> _saveAppointment() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedDate == null || _selectedTime == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Lütfen tarih ve saat seçiniz')),
        );
        return;
      }

      setState(() => _isLoading = true);

      // Create DateTime string
      final dt = DateTime(
        _selectedDate!.year,
        _selectedDate!.month,
        _selectedDate!.day,
        _selectedTime!.hour,
        _selectedTime!.minute,
      );

      final appointment = MedicalAppointment(
        medApId: 0, // Placeholder
        hosId: _selectedHospital!.hosId,
        secId: _selectedSection!.secId,
        appointmentDate: dt.toIso8601String(),
      );

      final id = await DatabaseService().insertAppointment(appointment);

      // Schedule Notification
      await NotificationService().scheduleAppointmentNotification(
        id,
        '${_selectedHospital!.name} - ${_selectedSection!.name}',
        dt,
      );

      setState(() => _isLoading = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Randevu Başarıyla Oluşturuldu!')),
        );
        Navigator.pop(context, true); // Return true to refresh list
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5FAFA),
      appBar: AppBar(
        title: const Text('Yeni Hastane Randevusu'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // City Dropdown
              DropdownButtonFormField<String>(
                key: ValueKey(_selectedCity),
                initialValue: _selectedCity,
                decoration: _inputDecoration(
                  'Şehir Seçiniz',
                  Icons.location_city,
                ),
                items: _cities.map((city) {
                  return DropdownMenuItem(value: city, child: Text(city));
                }).toList(),
                onChanged: _onCityChanged,
                validator: (val) =>
                    val == null ? 'Lütfen bir şehir seçiniz' : null,
              ),
              const SizedBox(height: 16),

              // Hospital Dropdown
              DropdownButtonFormField<Hospital>(
                key: ValueKey(_selectedHospital),
                isExpanded: true,
                initialValue: _selectedHospital,
                decoration: _inputDecoration(
                  'Hastane Seçiniz',
                  Icons.local_hospital,
                ),
                items: _hospitals.map((hospital) {
                  return DropdownMenuItem(
                    value: hospital,
                    child: Text(hospital.name, overflow: TextOverflow.ellipsis),
                  );
                }).toList(),
                onChanged: _selectedCity == null
                    ? null
                    : (val) => setState(() => _selectedHospital = val),
                validator: (val) =>
                    val == null ? 'Lütfen bir hastane seçiniz' : null,
              ),
              const SizedBox(height: 16),

              // Section Dropdown
              DropdownButtonFormField<Section>(
                key: ValueKey(_selectedSection),
                isExpanded: true,
                initialValue: _selectedSection,
                decoration: _inputDecoration('Bölüm Seçiniz', Icons.category),
                items: _sections.map((section) {
                  return DropdownMenuItem(
                    value: section,
                    child: Text(section.name, overflow: TextOverflow.ellipsis),
                  );
                }).toList(),
                onChanged: (val) => setState(() => _selectedSection = val),
                validator: (val) =>
                    val == null ? 'Lütfen bir bölüm seçiniz' : null,
              ),
              const SizedBox(height: 16),

              // Date Picker
              InkWell(
                onTap: () => _selectDate(context),
                child: InputDecorator(
                  decoration: _inputDecoration('Tarih', Icons.calendar_today),
                  child: Text(
                    _selectedDate == null
                        ? 'Tarih Seçiniz'
                        : '${_selectedDate!.year}-${_selectedDate!.month}-${_selectedDate!.day}',
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Time Picker
              InkWell(
                onTap: () => _selectTime(context),
                child: InputDecorator(
                  decoration: _inputDecoration('Saat', Icons.access_time),
                  child: Text(
                    _selectedTime == null
                        ? 'Saat Seçiniz'
                        : _selectedTime!.format(context),
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Submit Button
              ElevatedButton(
                onPressed: _isLoading ? null : _saveAppointment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00C9B7),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Randevu Oluştur',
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
