class ConvertModel {
  String? id;
  String firstName;
  String lastName;
  DateTime? membershipDate;
  String location;
  String phone;
  String status;
  String provenance;
  String responsibleName;
  String recordedBy;
  DateTime recordedAt;
  bool? isBaptized;
  String? tribu;
  String? genre;
  bool isEnfant;

  ConvertModel({
    this.id,
    required this.firstName,
    required this.lastName,
    this.membershipDate,
    required this.location,
    required this.phone,
    required this.status,
    required this.provenance,
    required this.responsibleName,
    required this.recordedBy,
    DateTime? recordedAt,
    this.isBaptized,
    this.tribu,
    this.genre,
    this.isEnfant = false,
  }) : recordedAt = recordedAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
    'firstName': firstName,
    'lastName': lastName,
    'membershipDate': membershipDate?.toIso8601String(),
    'location': location,
    'phone': phone,
    'status': status,
    'provenance': provenance,
    'responsibleName': responsibleName,
    'recordedBy': recordedBy,
    'recordedAt': recordedAt.toIso8601String(),
    'isBaptized': isBaptized,
    'tribu': tribu,
    'genre': genre,
    'isEnfant': isEnfant,
  };

  factory ConvertModel.fromMap(String id, Map<String, dynamic> m) =>
      ConvertModel(
        id: id,
        firstName: m['firstName'] ?? '',
        lastName: m['lastName'] ?? '',
        membershipDate: m['membershipDate'] != null
            ? DateTime.tryParse(m['membershipDate'])
            : null,
        location: m['location'] ?? '',
        phone: m['phone'] ?? '',
        status: m['status'] ?? '',
        provenance: m['provenance'] ?? '',
        responsibleName: m['responsibleName'] ?? '',
        recordedBy: m['recordedBy'] ?? '',
        recordedAt: m['recordedAt'] != null
            ? DateTime.tryParse(m['recordedAt']) ?? DateTime.now()
            : DateTime.now(),
        isBaptized: m['isBaptized'] as bool?,
        tribu: m['tribu'] as String?,
        genre: m['genre'] as String?,
        isEnfant: m['isEnfant'] as bool? ?? false,
      );
}
