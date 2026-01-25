import 'package:cloud_firestore/cloud_firestore.dart';

class VisitorModel {
  final String? id;
  final int hommes;
  final int femmes;
  final int enfants;
  final DateTime recordedAt;

  VisitorModel({
    this.id,
    required this.hommes,
    required this.femmes,
    required this.enfants,
    required this.recordedAt,
  });

  int get total => hommes + femmes + enfants;

  Map<String, dynamic> toMap() {
    return {
      'hommes': hommes,
      'femmes': femmes,
      'enfants': enfants,
      'recordedAt': Timestamp.fromDate(recordedAt),
    };
  }

  factory VisitorModel.fromMap(String id, Map<String, dynamic> map) {
    return VisitorModel(
      id: id,
      hommes: map['hommes'] ?? 0,
      femmes: map['femmes'] ?? 0,
      enfants: map['enfants'] ?? 0,
      recordedAt: (map['recordedAt'] as Timestamp).toDate(),
    );
  }
}
