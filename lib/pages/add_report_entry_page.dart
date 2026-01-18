import 'package:flutter/material.dart';
import '../models/database_models.dart';
import '../services/database_service.dart';

class AddReportEntryPage extends StatefulWidget {
  final int groupId;
  final List<ReportField> fields;

  const AddReportEntryPage({
    super.key,
    required this.groupId,
    required this.fields,
  });

  @override
  State<AddReportEntryPage> createState() => _AddReportEntryPageState();
}

class _AddReportEntryPageState extends State<AddReportEntryPage> {
  final _formKey = GlobalKey<FormState>();
  // Map fieldId -> Controller
  final Map<int, TextEditingController> _controllers = {};

  @override
  void initState() {
    super.initState();
    for (var field in widget.fields) {
      if (field.id != null) {
        _controllers[field.id!] = TextEditingController();
      }
    }
  }

  void _saveEntry() async {
    if (_formKey.currentState!.validate()) {
      final Map<int, String> values = {};

      _controllers.forEach((fieldId, controller) {
        if (controller.text.isNotEmpty) {
          values[fieldId] = controller.text;
        }
      });

      if (values.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Lütfen en az bir değer giriniz')),
        );
        return;
      }

      await DatabaseService().addReportEntry(widget.groupId, values);
      if (mounted) Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5FAFA),
      appBar: AppBar(
        title: const Text('Kayıt Ekle'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ...widget.fields.map((field) {
                if (field.id == null) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        field.name,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[700],
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _controllers[field.id],
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: '${field.name} Giriniz',
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        validator: (value) =>
                            value == null || value.isEmpty ? 'Zorunlu' : null,
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _saveEntry,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00C9B7),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Kaydet',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
