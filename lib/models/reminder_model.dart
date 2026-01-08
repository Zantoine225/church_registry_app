class ReminderModel {
  final String id;
  final String convertId;
  final String convertName;
  final DateTime reminderDate;
  final DateTime createdAt;
  final String note;

  ReminderModel({
    required this.id,
    required this.convertId,
    required this.convertName,
    required this.reminderDate,
    required this.createdAt,
    this.note = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'convertId': convertId,
        'convertName': convertName,
        'reminderDate': reminderDate.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
        'note': note,
      };

  factory ReminderModel.fromJson(Map<String, dynamic> json) => ReminderModel(
        id: json['id'],
        convertId: json['convertId'],
        convertName: json['convertName'],
        reminderDate: DateTime.parse(json['reminderDate']),
        createdAt: DateTime.parse(json['createdAt']),
        note: json['note'] ?? '',
      );
}
