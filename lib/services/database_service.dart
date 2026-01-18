import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart';

import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../models/database_models.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static Database? _database;

  factory DatabaseService() {
    return _instance;
  }

  DatabaseService._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    // Initialize FFI for Desktop (Windows/Linux/MacOS)
    if (!kIsWeb &&
        (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'health_app.db');

    return await openDatabase(
      path,
      version: 5,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE Medicine ADD COLUMN endDate TEXT');
    }
    if (oldVersion < 3) {
      await _createReportTables(db);
    }
    if (oldVersion < 4) {
      await _createUserProfileTable(db);
    }
    if (oldVersion < 5) {
      // Add new columns for frequency flags
      // We can't easily drop the 'frequency' column in SQLite without recreating the table,
      // so we'll just add the new ones and ignore 'frequency'.
      await db.execute(
        'ALTER TABLE Medicine ADD COLUMN morning INTEGER DEFAULT 0',
      );
      await db.execute(
        'ALTER TABLE Medicine ADD COLUMN noon INTEGER DEFAULT 0',
      );
      await db.execute(
        'ALTER TABLE Medicine ADD COLUMN evening INTEGER DEFAULT 0',
      );
    }
  }

  Future<void> _createUserProfileTable(Database db) async {
    await db.execute('''
      CREATE TABLE UserProfile(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        firstName TEXT,
        lastName TEXT,
        height REAL,
        weight REAL,
        age INTEGER
      )
    ''');
  }

  Future<void> _createReportTables(Database db) async {
    await db.execute('''
      CREATE TABLE ReportGroup(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE ReportField(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        groupId INTEGER,
        name TEXT,
        dataType TEXT,
        FOREIGN KEY (groupId) REFERENCES ReportGroup (id)
      )
    ''');
    await db.execute('''
      CREATE TABLE ReportEntry(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        groupId INTEGER,
        timestamp TEXT,
        FOREIGN KEY (groupId) REFERENCES ReportGroup (id)
      )
    ''');
    await db.execute('''
      CREATE TABLE ReportValue(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        entryId INTEGER,
        fieldId INTEGER,
        value TEXT,
        FOREIGN KEY (entryId) REFERENCES ReportEntry (id),
        FOREIGN KEY (fieldId) REFERENCES ReportField (id)
      )
    ''');
  }

  Future<void> _onCreate(Database db, int version) async {
    // Create Tables
    await db.execute('''
      CREATE TABLE Hospital(
        hosId INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        city TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE Section(
        secId INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE MedicalTest(
        mtId INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE Medicine(
        medId INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        dosage TEXT,
        morning INTEGER,
        noon INTEGER,
        evening INTEGER,
        duration TEXT,
        startDate TEXT,
        endDate TEXT,
        hungry INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE MedicalAppointment(
        medApId INTEGER PRIMARY KEY AUTOINCREMENT,
        hosId INTEGER,
        secId INTEGER,
        appointmentDate TEXT,
        FOREIGN KEY (hosId) REFERENCES Hospital (hosId),
        FOREIGN KEY (secId) REFERENCES Section (secId)
      )
    ''');

    await db.execute('''
      CREATE TABLE MedicalTestAppointment(
        tesAppId INTEGER PRIMARY KEY AUTOINCREMENT,
        hosId INTEGER,
        mtId INTEGER,
        appointmentDate TEXT,
        FOREIGN KEY (hosId) REFERENCES Hospital (hosId),
        FOREIGN KEY (mtId) REFERENCES MedicalTest (mtId)
      )
    ''');

    await _createReportTables(db);
    await _createUserProfileTable(db);

    // Load initial data from JSON
    await _loadInitialData(db);
  }

  Future<void> _loadInitialData(Database db) async {
    try {
      // Load Hospitals
      final String hospitalsJson = await rootBundle.loadString(
        'assets/data/hospitals.json',
      );
      final List<dynamic> hospitalsList = json.decode(hospitalsJson);
      for (var item in hospitalsList) {
        await db.insert('Hospital', {
          'name': item['name'],
          'city': item['city'],
        });
      }

      // Load Sections
      final String sectionsJson = await rootBundle.loadString(
        'assets/data/sections.json',
      );
      final List<dynamic> sectionsList = json.decode(sectionsJson);
      for (var item in sectionsList) {
        await db.insert('Section', {'name': item['name']});
      }

      // Load Tests
      final String testsJson = await rootBundle.loadString(
        'assets/data/tests.json',
      );
      final List<dynamic> testsList = json.decode(testsJson);
      for (var item in testsList) {
        await db.insert('MedicalTest', {'name': item['name']});
      }
    } catch (e) {
      print('Error loading initial data: $e');
    }
  }

  // CRUD Operations Examples

  Future<List<Hospital>> getHospitals() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('Hospital');
    return List.generate(maps.length, (i) => Hospital.fromMap(maps[i]));
  }

  Future<List<Section>> getSections() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('Section');
    return List.generate(maps.length, (i) => Section.fromMap(maps[i]));
  }

  Future<List<MedicalTest>> getTests() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('MedicalTest');
    return List.generate(maps.length, (i) => MedicalTest.fromMap(maps[i]));
  }

  // Appointment Helpers

  Future<List<String>> getCities() async {
    final db = await database;
    final result = await db.rawQuery('SELECT DISTINCT city FROM Hospital');
    return result.map((e) => e['city'] as String).toList();
  }

  Future<List<Hospital>> getHospitalsByCity(String city) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'Hospital',
      where: 'city = ?',
      whereArgs: [city],
    );
    return List.generate(maps.length, (i) => Hospital.fromMap(maps[i]));
  }

  Future<int> insertAppointment(MedicalAppointment appointment) async {
    final db = await database;
    return await db.insert('MedicalAppointment', appointment.toMap());
  }

  Future<List<MedicalAppointment>> getMedicalAppointments() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'MedicalAppointment',
    );
    return List.generate(
      maps.length,
      (i) => MedicalAppointment.fromMap(maps[i]),
    );
  }

  Future<int> insertTestAppointment(MedicalTestAppointment appointment) async {
    final db = await database;
    return await db.insert('MedicalTestAppointment', appointment.toMap());
  }

  Future<List<MedicalTestAppointment>> getMedicalTestAppointments() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'MedicalTestAppointment',
    );
    return List.generate(
      maps.length,
      (i) => MedicalTestAppointment.fromMap(maps[i]),
    );
  }

  // Medicine CRUD

  Future<List<Medicine>> getMedicines() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('Medicine');
    return List.generate(maps.length, (i) => Medicine.fromMap(maps[i]));
  }

  Future<int> insertMedicine(Medicine medicine) async {
    final db = await database;
    return await db.insert('Medicine', medicine.toMap());
  }

  Future<int> updateMedicine(Medicine medicine) async {
    final db = await database;
    return await db.update(
      'Medicine',
      medicine.toMap(),
      where: 'medId = ?',
      whereArgs: [medicine.medId],
    );
  }

  Future<int> deleteMedicine(int medId) async {
    final db = await database;
    return await db.delete('Medicine', where: 'medId = ?', whereArgs: [medId]);
  }

  // -------------------------
  // REPORTS FEATURE
  // -------------------------

  // Create tables for reports manually when needed or in onCreate for new users
  // but since we have existing users, we must use onUpgrade.
  // We'll rely on onUpgrade to ensure tables exist.

  // Report Group CRUD
  Future<int> createReportGroup(String name, List<ReportField> fields) async {
    final db = await database;
    return await db.transaction((txn) async {
      final groupId = await txn.insert('ReportGroup', {'name': name});
      for (var field in fields) {
        await txn.insert('ReportField', {
          'groupId': groupId,
          'name': field.name,
          'dataType': field.dataType,
        });
      }
      return groupId;
    });
  }

  Future<int> updateReportGroup(int groupId, String newName) async {
    final db = await database;
    return await db.update(
      'ReportGroup',
      {'name': newName},
      where: 'id = ?',
      whereArgs: [groupId],
    );
  }

  Future<void> deleteReportGroup(int groupId) async {
    final db = await database;
    await db.transaction((txn) async {
      // 1. Get all entry IDs for this group
      final entries = await txn.query(
        'ReportEntry',
        columns: ['id'],
        where: 'groupId = ?',
        whereArgs: [groupId],
      );

      // 2. Delete all values associated with those entries
      for (var entry in entries) {
        await txn.delete(
          'ReportValue',
          where: 'entryId = ?',
          whereArgs: [entry['id']],
        );
      }

      // 3. Delete entries
      await txn.delete(
        'ReportEntry',
        where: 'groupId = ?',
        whereArgs: [groupId],
      );

      // 4. Delete fields
      await txn.delete(
        'ReportField',
        where: 'groupId = ?',
        whereArgs: [groupId],
      );

      // 5. Delete the group itself
      await txn.delete('ReportGroup', where: 'id = ?', whereArgs: [groupId]);
    });
  }

  Future<List<ReportGroup>> getReportGroups() async {
    final db = await database;
    final maps = await db.query('ReportGroup');
    return List.generate(maps.length, (i) => ReportGroup.fromMap(maps[i]));
  }

  Future<List<ReportField>> getReportFields(int groupId) async {
    final db = await database;
    final maps = await db.query(
      'ReportField',
      where: 'groupId = ?',
      whereArgs: [groupId],
    );
    return List.generate(maps.length, (i) => ReportField.fromMap(maps[i]));
  }

  // Report Entry CRUD
  Future<void> addReportEntry(int groupId, Map<int, String> values) async {
    final db = await database;
    await db.transaction((txn) async {
      final entryId = await txn.insert('ReportEntry', {
        'groupId': groupId,
        'timestamp': DateTime.now().toIso8601String(),
      });
      for (var fieldId in values.keys) {
        await txn.insert('ReportValue', {
          'entryId': entryId,
          'fieldId': fieldId,
          'value': values[fieldId],
        });
      }
    });
  }

  Future<List<Map<String, dynamic>>> getReportEntries(
    int groupId, {
    int? limit,
  }) async {
    final db = await database;

    // Get all entries for the group
    final entries = await db.query(
      'ReportEntry',
      where: 'groupId = ?',
      whereArgs: [groupId],
      orderBy: 'timestamp DESC',
      limit: limit,
    );

    List<Map<String, dynamic>> result = [];

    for (var entryMap in entries) {
      final entry = ReportEntry.fromMap(entryMap);
      // Get values for this entry
      final values = await db.query(
        'ReportValue',
        where: 'entryId = ?',
        whereArgs: [entry.id],
      );

      Map<String, dynamic> row = {
        'id': entry.id,
        'timestamp': entry.timestamp,
        'values': {
          for (var v in values) v['fieldId'] as int: v['value'] as String,
        },
      };
      result.add(row);
    }
    return result;
  }

  // -------------------------
  // DASHBOARD HELPERS
  // -------------------------

  Future<MedicalAppointment?> getNextAppointment() async {
    final db = await database;
    final now = DateTime.now().toIso8601String();
    final maps = await db.query(
      'MedicalAppointment',
      where: 'appointmentDate >= ?',
      whereArgs: [now],
      orderBy: 'appointmentDate ASC',
      limit: 1,
    );
    if (maps.isNotEmpty) {
      return MedicalAppointment.fromMap(maps.first);
    }
    return null;
  }

  Future<int> getActiveMedicineCount() async {
    final db = await database;
    // Simple check: count all medicines.
    // Enhanced check: filter by endDate if you want "Active" only.
    // For now, let's assume all are active or check endDate > now if endDate exists.
    final now = DateTime.now().toIso8601String();
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM Medicine WHERE endDate IS NULL OR endDate >= ?',
      [now],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // -------------------------
  // USER PROFILE
  // -------------------------

  Future<UserProfile?> getUserProfile() async {
    final db = await database;
    final maps = await db.query('UserProfile', limit: 1);
    if (maps.isNotEmpty) {
      return UserProfile.fromMap(maps.first);
    }
    return null;
  }

  Future<int> createUserProfile(UserProfile profile) async {
    final db = await database;
    return await db.insert('UserProfile', profile.toMap());
  }

  Future<int> updateUserProfile(UserProfile profile) async {
    final db = await database;
    return await db.update(
      'UserProfile',
      profile.toMap(),
      where: 'id = ?',
      whereArgs: [profile.id],
    );
  }
}
