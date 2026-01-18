import 'package:flutter/material.dart';
import '../models/database_models.dart';
import '../services/database_service.dart';

class CreateReportGroupPage extends StatefulWidget {
  final ReportGroup? existingGroup;

  const CreateReportGroupPage({super.key, this.existingGroup});

  @override
  State<CreateReportGroupPage> createState() => _CreateReportGroupPageState();
}

class _CreateReportGroupPageState extends State<CreateReportGroupPage> {
  final _formKey = GlobalKey<FormState>();
  final _groupNameController = TextEditingController();
  final List<TextEditingController> _fieldControllers = [];
  bool get isEditing => widget.existingGroup != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      _groupNameController.text = widget.existingGroup!.name;
      // In edit mode, we don't load fields for editing currently to avoid data loss issues.
      // We only allow renaming the group.
    } else {
      _addField();
    }
  }

  void _validatAndSave() async {
    if (_formKey.currentState!.validate()) {
      final groupName = _groupNameController.text.trim();

      if (isEditing) {
        await DatabaseService().updateReportGroup(
          widget.existingGroup!.id!,
          groupName,
        );
      } else {
        // Create Mode logic
        final fields = _fieldControllers
            .map((c) => c.text.trim())
            .where((t) => t.isNotEmpty)
            .map(
              (name) => ReportField(groupId: 0, name: name, dataType: 'number'),
            )
            .toList();

        if (fields.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Lütfen en az bir alan ekleyiniz')),
          );
          return;
        }

        await DatabaseService().createReportGroup(groupName, fields);
      }

      if (mounted) Navigator.pop(context, true);
    }
  }

  void _addField() {
    setState(() {
      _fieldControllers.add(TextEditingController());
    });
  }

  void _removeField(int index) {
    if (_fieldControllers.length > 1) {
      setState(() {
        _fieldControllers.removeAt(index);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5FAFA),
      appBar: AppBar(
        title: Text(isEditing ? 'Rapor Grubunu Düzenle' : 'Yeni Rapor Oluştur'),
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
              // Report Name Input
              Text(
                'Rapor Adı',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _groupNameController,
                decoration: InputDecoration(
                  hintText: 'örn. Tansiyon',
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
              const SizedBox(height: 24),

              // Fields Section - Only show in CREATE mode
              if (!isEditing) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Veri Alanları',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[700],
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _addField,
                      icon: const Icon(Icons.add_circle_outline),
                      label: const Text('Alan Ekle'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Dynamic Field Inputs
                ...List.generate(_fieldControllers.length, (index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _fieldControllers[index],
                            decoration: InputDecoration(
                              hintText: 'Alan Adı (örn. Büyük)',
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            validator: (value) => value == null || value.isEmpty
                                ? 'Zorunlu'
                                : null,
                          ),
                        ),
                        if (_fieldControllers.length > 1)
                          IconButton(
                            icon: const Icon(
                              Icons.remove_circle,
                              color: Colors.pinkAccent,
                            ),
                            onPressed: () => _removeField(index),
                          ),
                      ],
                    ),
                  );
                }),
              ],

              if (isEditing)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.0),
                  child: Text(
                    'Not: Mevcut raporlar için veri alanları değiştirilemez.',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),

              const SizedBox(height: 32),

              // Save Button
              ElevatedButton(
                onPressed: _validatAndSave,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00C9B7),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  isEditing ? 'Güncelle' : 'Rapor Oluştur',
                  style: const TextStyle(
                    fontSize: 18,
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
}
