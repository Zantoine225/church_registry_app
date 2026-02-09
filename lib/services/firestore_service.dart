import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/convert_model.dart';
import '../models/visitor_model.dart';

class FirestoreService {
  final CollectionReference _col = FirebaseFirestore.instance.collection(
    'converts',
  );
  final CollectionReference _visitorsCol = FirebaseFirestore.instance
      .collection('visitors');

  Stream<List<ConvertModel>> streamConverts({
    String? status,
    DateTime? start,
    DateTime? end,
  }) {
    Query q = _col.orderBy('recordedAt', descending: true);
    if (status != null && status.isNotEmpty)
      q = q.where('status', isEqualTo: status);
    if (start != null)
      q = q.where(
        'recordedAt',
        isGreaterThanOrEqualTo: Timestamp.fromDate(start),
      );
    if (end != null)
      q = q.where('recordedAt', isLessThanOrEqualTo: Timestamp.fromDate(end));
    return q.snapshots().map(
      (snap) => snap.docs
          .map(
            (d) => ConvertModel.fromMap(d.id, d.data() as Map<String, dynamic>),
          )
          .toList(),
    );
  }

  Future<DocumentReference> addConvert(ConvertModel c) async {
    return await _col.add(c.toMap());
  }

  Future<void> updateConvert(ConvertModel c) async {
    if (c.id == null) throw Exception('Missing id');
    await _col.doc(c.id).update(c.toMap());
  }

  Future<void> deleteConvert(String id) async {
    await _col.doc(id).delete();
  }

  Future<List<ConvertModel>> fetchConverts({
    String? status,
    DateTime? start,
    DateTime? end,
  }) async {
    Query q = _col.orderBy('recordedAt', descending: true);
    if (status != null && status.isNotEmpty)
      q = q.where('status', isEqualTo: status);
    if (start != null)
      q = q.where(
        'recordedAt',
        isGreaterThanOrEqualTo: Timestamp.fromDate(start),
      );
    if (end != null)
      q = q.where('recordedAt', isLessThanOrEqualTo: Timestamp.fromDate(end));
    final snap = await q.get();
    return snap.docs
        .map(
          (d) => ConvertModel.fromMap(d.id, d.data() as Map<String, dynamic>),
        )
        .toList();
  }

  // Méthodes pour les visiteurs
  Future<DocumentReference> addVisitor(VisitorModel visitor) async {
    return await _visitorsCol.add(visitor.toMap());
  }

  Stream<List<VisitorModel>> streamVisitors({DateTime? start, DateTime? end}) {
    Query q = _visitorsCol.orderBy('recordedAt', descending: true);
    if (start != null)
      q = q.where(
        'recordedAt',
        isGreaterThanOrEqualTo: Timestamp.fromDate(start),
      );
    if (end != null)
      q = q.where('recordedAt', isLessThanOrEqualTo: Timestamp.fromDate(end));
    return q.snapshots().map(
      (snap) => snap.docs
          .map(
            (d) => VisitorModel.fromMap(d.id, d.data() as Map<String, dynamic>),
          )
          .toList(),
    );
  }

  Future<List<VisitorModel>> fetchVisitors({
    DateTime? start,
    DateTime? end,
  }) async {
    Query q = _visitorsCol.orderBy('recordedAt', descending: true);
    if (start != null)
      q = q.where(
        'recordedAt',
        isGreaterThanOrEqualTo: Timestamp.fromDate(start),
      );
    if (end != null)
      q = q.where('recordedAt', isLessThanOrEqualTo: Timestamp.fromDate(end));
    final snap = await q.get();
    return snap.docs
        .map(
          (d) => VisitorModel.fromMap(d.id, d.data() as Map<String, dynamic>),
        )
        .toList();
  }

  Future<void> updateVisitor(VisitorModel visitor) async {
    if (visitor.id == null) throw Exception('Missing id');
    await _visitorsCol.doc(visitor.id).update(visitor.toMap());
  }

  Future<void> deleteVisitor(String id) async {
    await _visitorsCol.doc(id).delete();
  }
}
