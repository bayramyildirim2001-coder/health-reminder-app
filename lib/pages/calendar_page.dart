import 'package:flutter/material.dart';
import '../models/database_models.dart';
import '../services/database_service.dart';
import 'add_hospital_appointment_page.dart';
import 'add_test_appointment_page.dart';

class CalendarPage extends StatefulWidget {
  final bool showPast;
  const CalendarPage({super.key, this.showPast = false});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  List<MedicalAppointment> _hospitalAppointments = [];
  List<MedicalTestAppointment> _testAppointments = [];
  bool _isLoading = true;

  // Lookup Maps
  Map<int, String> _hospitalMap = {};
  Map<int, String> _sectionMap = {};
  Map<int, String> _testMap = {};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    // Fetch Data
    final hospitalApps = await DatabaseService().getMedicalAppointments();
    final testApps = await DatabaseService().getMedicalTestAppointments();
    final hospitals = await DatabaseService().getHospitals();
    final sections = await DatabaseService().getSections();
    final tests = await DatabaseService().getTests();

    // Create Lookups
    final hMap = {for (var e in hospitals) e.hosId: e.name};
    final sMap = {for (var e in sections) e.secId: e.name};
    final tMap = {for (var e in tests) e.mtId: e.name};

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    bool isPast(String dateStr) {
      final date = DateTime.parse(dateStr);
      return date.isBefore(today);
    }

    setState(() {
      if (widget.showPast) {
        _hospitalAppointments = hospitalApps
            .where((e) => isPast(e.appointmentDate))
            .toList();
        _testAppointments = testApps
            .where((e) => isPast(e.appointmentDate))
            .toList();
      } else {
        _hospitalAppointments = hospitalApps
            .where((e) => !isPast(e.appointmentDate))
            .toList();
        _testAppointments = testApps
            .where((e) => !isPast(e.appointmentDate))
            .toList();
      }
      _hospitalMap = hMap;
      _sectionMap = sMap;
      _testMap = tMap;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5FAFA),
      appBar: AppBar(
        title: Text(widget.showPast ? 'Geçmiş Randevular' : 'Randevular'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.black),
            onPressed: _loadData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                children: [
                  // Top Section: Hospital Appointments
                  _buildSection(
                    title: 'Hastane Randevuları',
                    icon: Icons.local_hospital,
                    color: const Color(0xFF00C9B7),
                    child: _buildHospitalList(),
                    onAdd: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              const AddHospitalAppointmentPage(),
                        ),
                      );
                      if (result == true) _loadData();
                    },
                  ),

                  // Bottom Section: Test Appointments
                  _buildSection(
                    title: 'Tahlil Randevuları',
                    icon: Icons.biotech,
                    color: const Color(0xFF6C63FF),
                    child: _buildTestList(),
                    onAdd: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AddTestAppointmentPage(),
                        ),
                      );
                      if (result == true) _loadData();
                    },
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required Color color,
    required Widget child,
    required VoidCallback onAdd,
  }) {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(icon, color: color),
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                ],
              ),
              if (!widget.showPast)
                InkWell(
                  onTap: onAdd,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.add, color: color),
                  ),
                ),
            ],
          ),
          const Divider(height: 24),
          const Divider(height: 24),
          child,
        ],
      ),
    );
  }

  Widget _buildHospitalList() {
    if (_hospitalAppointments.isEmpty) {
      return Center(
        child: Text(
          'Henüz randevu yok',
          style: TextStyle(color: Colors.grey[400]),
        ),
      );
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      padding: const EdgeInsets.only(bottom: 16),
      itemCount: _hospitalAppointments.length,
      itemBuilder: (context, index) {
        final app = _hospitalAppointments[index];
        final sectionName = _sectionMap[app.secId] ?? 'Unknown Section';
        final hospitalName = _hospitalMap[app.hosId] ?? 'Unknown Hospital';
        final date = app.appointmentDate.split('T')[0];
        final time = app.appointmentDate
            .split('T')[1]
            .substring(0, 5); // Basic time extraction

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: Section Name
                Text(
                  sectionName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF00C9B7),
                  ),
                ),
                const SizedBox(height: 4),
                // Subheader: Hospital Name
                Text(
                  hospitalName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 8),
                // Footer: Date/Time/Doctor
                Row(
                  children: [
                    const Icon(Icons.access_time, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '$date $time',
                        style: const TextStyle(fontSize: 12),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTestList() {
    if (_testAppointments.isEmpty) {
      return Center(
        child: Text(
          'Henüz tahlil randevusu yok',
          style: TextStyle(color: Colors.grey[400]),
        ),
      );
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.8,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      padding: const EdgeInsets.only(bottom: 16),
      itemCount: _testAppointments.length,
      itemBuilder: (context, index) {
        final app = _testAppointments[index];
        final testName = _testMap[app.mtId] ?? 'Unknown Test';
        final hospitalName = _hospitalMap[app.hosId] ?? 'Unknown Hospital';
        final date = app.appointmentDate.split('T')[0];
        // Time parsing might fail if only date is saved, but let's assume ISO8601
        String time = '';
        if (app.appointmentDate.contains('T') &&
            app.appointmentDate.split('T').length > 1) {
          time = app.appointmentDate.split('T')[1].substring(0, 5);
        }

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: Test Name
                Text(
                  testName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF6C63FF),
                  ),
                ),
                const SizedBox(height: 4),
                // Subheader: Hospital Name
                Text(
                  hospitalName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 8),
                // Footer: Date
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today,
                      size: 16,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '$date $time',
                        style: const TextStyle(fontSize: 12),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
