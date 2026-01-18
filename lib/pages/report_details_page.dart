import 'package:flutter/material.dart';
import '../models/database_models.dart';
import '../services/database_service.dart';
import 'add_report_entry_page.dart';

class ReportDetailsPage extends StatefulWidget {
  final ReportGroup group;
  const ReportDetailsPage({super.key, required this.group});

  @override
  State<ReportDetailsPage> createState() => _ReportDetailsPageState();
}

class _ReportDetailsPageState extends State<ReportDetailsPage> {
  List<ReportField> _fields = [];
  List<Map<String, dynamic>> _entries = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (widget.group.id == null) return;

    final fields = await DatabaseService().getReportFields(widget.group.id!);
    final entries = await DatabaseService().getReportEntries(widget.group.id!);

    setState(() {
      _fields = fields;
      _entries = entries;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5FAFA),
      appBar: AppBar(
        title: Text(widget.group.name),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() => _isLoading = true);
              _loadData();
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _entries.isEmpty
          ? Center(
              child: Text(
                'Kayıt bulunamadı.',
                style: TextStyle(color: Colors.grey[500]),
              ),
            )
          : SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columnSpacing: 24,
                  columns: [
                    const DataColumn(label: Text('Tarih & Saat')),
                    ..._fields.map((f) => DataColumn(label: Text(f.name))),
                  ],
                  rows: _entries.map((entry) {
                    final timestamp = DateTime.parse(entry['timestamp']);
                    final dateStr =
                        "${timestamp.day}/${timestamp.month}/${timestamp.year} ${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}";

                    final valuesMap = entry['values'] as Map<int, String>;

                    return DataRow(
                      cells: [
                        DataCell(
                          Text(
                            dateStr,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        ..._fields.map((f) {
                          final val = valuesMap[f.id] ?? '-';
                          return DataCell(Text(val));
                        }),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          if (widget.group.id == null) return;
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddReportEntryPage(
                groupId: widget.group.id!,
                fields: _fields,
              ),
            ),
          );
          if (result == true) {
            _loadData();
          }
        },
        backgroundColor: const Color(0xFF00C9B7),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
