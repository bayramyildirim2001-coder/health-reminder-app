class Hospital {
  final int hosId;
  final String name;
  final String city;

  Hospital({required this.hosId, required this.name, required this.city});

  Map<String, dynamic> toMap() {
    return {'hosId': hosId, 'name': name, 'city': city};
  }

  factory Hospital.fromMap(Map<String, dynamic> map) {
    return Hospital(hosId: map['hosId'], name: map['name'], city: map['city']);
  }
}

class Section {
  final int secId;
  final String name;

  Section({required this.secId, required this.name});

  Map<String, dynamic> toMap() {
    return {'secId': secId, 'name': name};
  }

  factory Section.fromMap(Map<String, dynamic> map) {
    return Section(secId: map['secId'], name: map['name']);
  }
}

class MedicalTest {
  final int mtId;
  final String name;

  MedicalTest({required this.mtId, required this.name});

  Map<String, dynamic> toMap() {
    return {'mtId': mtId, 'name': name};
  }

  factory MedicalTest.fromMap(Map<String, dynamic> map) {
    return MedicalTest(mtId: map['mtId'], name: map['name']);
  }
}

class Medicine {
  final int medId;
  final String name;
  final String dosage;
  final bool morning;
  final bool noon;
  final bool evening;
  final String duration;
  final String startDate;
  final String? endDate;
  final bool hungry;

  Medicine({
    required this.medId,
    required this.name,
    required this.dosage,
    required this.morning,
    required this.noon,
    required this.evening,
    required this.duration,
    required this.startDate,
    this.endDate,
    required this.hungry,
  });

  Map<String, dynamic> toMap() {
    return {
      'medId': medId,
      'name': name,
      'dosage': dosage,
      'morning': morning ? 1 : 0,
      'noon': noon ? 1 : 0,
      'evening': evening ? 1 : 0,
      'duration': duration,
      'startDate': startDate,
      'endDate': endDate,
      'hungry': hungry ? 1 : 0,
    };
  }

  factory Medicine.fromMap(Map<String, dynamic> map) {
    return Medicine(
      medId: map['medId'],
      name: map['name'],
      dosage: map['dosage'],
      morning: map['morning'] == 1,
      noon: map['noon'] == 1,
      evening: map['evening'] == 1,
      duration: map['duration'],
      startDate: map['startDate'],
      endDate: map['endDate'],
      hungry: map['hungry'] == 1,
    );
  }
}

class MedicalAppointment {
  final int medApId;
  final int hosId;
  final int secId;
  final String appointmentDate; // String as requested

  MedicalAppointment({
    required this.medApId,
    required this.hosId,
    required this.secId,
    required this.appointmentDate,
  });

  Map<String, dynamic> toMap() {
    return {
      if (medApId != 0) 'medApId': medApId,
      'hosId': hosId,
      'secId': secId,
      'appointmentDate': appointmentDate,
    };
  }

  factory MedicalAppointment.fromMap(Map<String, dynamic> map) {
    return MedicalAppointment(
      medApId: map['medApId'],
      hosId: map['hosId'],
      secId: map['secId'],
      appointmentDate: map['appointmentDate'],
    );
  }
}

class MedicalTestAppointment {
  final int tesAppId;
  final int hosId;
  final int mtId;
  final String appointmentDate;

  MedicalTestAppointment({
    required this.tesAppId,
    required this.hosId,
    required this.mtId,
    required this.appointmentDate,
  });

  Map<String, dynamic> toMap() {
    return {
      if (tesAppId != 0) 'tesAppId': tesAppId,
      'hosId': hosId,
      'mtId': mtId,
      'appointmentDate': appointmentDate,
    };
  }

  factory MedicalTestAppointment.fromMap(Map<String, dynamic> map) {
    return MedicalTestAppointment(
      tesAppId: map['tesAppId'],
      hosId: map['hosId'],
      mtId: map['mtId'],
      appointmentDate: map['appointmentDate'],
    );
  }
}

class ReportGroup {
  final int? id;
  final String name;

  ReportGroup({this.id, required this.name});

  Map<String, dynamic> toMap() {
    return {if (id != null) 'id': id, 'name': name};
  }

  factory ReportGroup.fromMap(Map<String, dynamic> map) {
    return ReportGroup(id: map['id'], name: map['name']);
  }
}

class ReportField {
  final int? id;
  final int groupId;
  final String name;
  final String dataType; // 'number' or 'text'

  ReportField({
    this.id,
    required this.groupId,
    required this.name,
    required this.dataType,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'groupId': groupId,
      'name': name,
      'dataType': dataType,
    };
  }

  factory ReportField.fromMap(Map<String, dynamic> map) {
    return ReportField(
      id: map['id'],
      groupId: map['groupId'],
      name: map['name'],
      dataType: map['dataType'],
    );
  }
}

class ReportEntry {
  final int? id;
  final int groupId;
  final String timestamp;

  ReportEntry({this.id, required this.groupId, required this.timestamp});

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'groupId': groupId,
      'timestamp': timestamp,
    };
  }

  factory ReportEntry.fromMap(Map<String, dynamic> map) {
    return ReportEntry(
      id: map['id'],
      groupId: map['groupId'],
      timestamp: map['timestamp'],
    );
  }
}

class ReportValue {
  final int? id;
  final int entryId;
  final int fieldId;
  final String value;

  ReportValue({
    this.id,
    required this.entryId,
    required this.fieldId,
    required this.value,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'entryId': entryId,
      'fieldId': fieldId,
      'value': value,
    };
  }

  factory ReportValue.fromMap(Map<String, dynamic> map) {
    return ReportValue(
      id: map['id'],
      entryId: map['entryId'],
      fieldId: map['fieldId'],
      value: map['value'],
    );
  }
}

class UserProfile {
  final int? id;
  final String firstName;
  final String lastName;
  final double height; // cm
  final double weight; // kg
  final int age;

  UserProfile({
    this.id,
    required this.firstName,
    required this.lastName,
    required this.height,
    required this.weight,
    required this.age,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'height': height,
      'weight': weight,
      'age': age,
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      id: map['id'],
      firstName: map['firstName'],
      lastName: map['lastName'],
      height: (map['height'] as num).toDouble(),
      weight: (map['weight'] as num).toDouble(),
      age: map['age'],
    );
  }
}
