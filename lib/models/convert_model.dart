class ConvertModel {
  String? id;
  String firstName;
  String lastName;
  DateTime? dob;
  String location;
  String phone;
  String status;
  String provenance;
  String responsibleName;
  String recordedBy;
  DateTime recordedAt;

  ConvertModel({
    this.id,
    required this.firstName,
    required this.lastName,
    this.dob,
    required this.location,
    required this.phone,
    required this.status,
    required this.provenance,
    required this.responsibleName,
    required this.recordedBy,
    DateTime? recordedAt,
  }) : recordedAt = recordedAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'firstName': firstName,
        'lastName': lastName,
        'dob': dob?.toIso8601String(),
        'location': location,
        'phone': phone,
        'status': status,
        'provenance': provenance,
        'responsibleName': responsibleName,
        'recordedBy': recordedBy,
        'recordedAt': recordedAt.toIso8601String(),
      };

  factory ConvertModel.fromMap(String id, Map<String, dynamic> m) => ConvertModel(
        id: id,
        firstName: m['firstName'] ?? '',
        lastName: m['lastName'] ?? '',
        dob: m['dob'] != null ? DateTime.tryParse(m['dob']) : null,
        location: m['location'] ?? '',
        phone: m['phone'] ?? '',
        status: m['status'] ?? '',
        provenance: m['provenance'] ?? '',
        responsibleName: m['responsibleName'] ?? '',
        recordedBy: m['recordedBy'] ?? '',
        recordedAt: m['recordedAt'] != null ? DateTime.tryParse(m['recordedAt']) ?? DateTime.now() : DateTime.now(),
      );
}
