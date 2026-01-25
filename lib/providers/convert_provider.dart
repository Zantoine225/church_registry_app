import 'package:flutter/foundation.dart';
import '../models/convert_model.dart';
import '../services/firestore_service.dart';

class ConvertProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  List<ConvertModel> _converts = [];
  bool _isLoading = false;
  String? _error;

  // Filtres
  String? _statusFilter;
  DateTime? _startDate;
  DateTime? _endDate;
  String _searchQuery = '';
  String? _tribuFilter;

  List<ConvertModel> get converts => _filteredConverts();
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get statusFilter => _statusFilter;
  DateTime? get startDate => _startDate;
  DateTime? get endDate => _endDate;
  String get searchQuery => _searchQuery;
  String? get tribuFilter => _tribuFilter;

  ConvertProvider() {
    _loadConverts();
  }

  // Charger les convertis depuis Firestore
  void _loadConverts() {
    _isLoading = true;
    notifyListeners();

    _firestoreService.streamConverts().listen(
      (converts) {
        _converts = converts;
        _isLoading = false;
        _error = null;
        notifyListeners();
      },
      onError: (e) {
        _error = e.toString();
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  // Filtrer les convertis selon les critères
  List<ConvertModel> _filteredConverts() {
    var filtered = List<ConvertModel>.from(_converts);

    // Filtre par statut
    if (_statusFilter != null && _statusFilter!.isNotEmpty) {
      filtered = filtered.where((c) => c.status == _statusFilter).toList();
    }

    // Filtre par tribu
    if (_tribuFilter != null && _tribuFilter!.isNotEmpty) {
      filtered = filtered.where((c) => c.tribu == _tribuFilter).toList();
    }

    // Filtre par date
    if (_startDate != null) {
      filtered = filtered
          .where(
            (c) =>
                c.recordedAt.isAfter(_startDate!) ||
                c.recordedAt.isAtSameMomentAs(_startDate!),
          )
          .toList();
    }
    if (_endDate != null) {
      final endOfDay = DateTime(
        _endDate!.year,
        _endDate!.month,
        _endDate!.day,
        23,
        59,
        59,
      );
      filtered = filtered
          .where(
            (c) =>
                c.recordedAt.isBefore(endOfDay) ||
                c.recordedAt.isAtSameMomentAs(endOfDay),
          )
          .toList();
    }

    // Filtre par recherche
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtered = filtered.where((c) {
        return c.firstName.toLowerCase().contains(query) ||
            c.lastName.toLowerCase().contains(query) ||
            c.phone.contains(query) ||
            c.location.toLowerCase().contains(query);
      }).toList();
    }

    return filtered;
  }

  // Ajouter un converti
  Future<void> addConvert(ConvertModel convert) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestoreService.addConvert(convert);

      _isLoading = false;
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Mettre à jour un converti
  Future<void> updateConvert(ConvertModel convert) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestoreService.updateConvert(convert);

      _isLoading = false;
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Supprimer un converti
  Future<void> deleteConvert(String id) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestoreService.deleteConvert(id);

      _isLoading = false;
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Mettre à jour les filtres
  void setStatusFilter(String? status) {
    _statusFilter = status;
    notifyListeners();
  }

  void setTribuFilter(String? tribu) {
    _tribuFilter = tribu;
    notifyListeners();
  }

  void setDateRange(DateTime? start, DateTime? end) {
    _startDate = start;
    _endDate = end;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void clearFilters() {
    _statusFilter = null;
    _tribuFilter = null;
    _startDate = null;
    _endDate = null;
    _searchQuery = '';
    notifyListeners();
  }

  // Obtenir les statistiques
  int get totalConverts => _converts.length;

  int get baptisedCount =>
      _converts.where((c) => c.status.toLowerCase().contains('bapt')).length;

  int get nouveauCount =>
      _converts.where((c) => c.status.toLowerCase().contains('nouveau')).length;

  int get enSuiviCount =>
      _converts.where((c) => c.status.toLowerCase().contains('suivi')).length;

  int get natifCount =>
      _converts.where((c) => c.status.toLowerCase().contains('natif')).length;

  // Obtenir les convertis de cette semaine
  int get thisWeekCount {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final startOfWeekDate = DateTime(
      startOfWeek.year,
      startOfWeek.month,
      startOfWeek.day,
    );
    return _converts.where((c) => c.recordedAt.isAfter(startOfWeekDate)).length;
  }

  // Obtenir les convertis de ce mois
  int get thisMonthCount {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    return _converts.where((c) => c.recordedAt.isAfter(startOfMonth)).length;
  }

  // Obtenir les convertis de cette année
  int get thisYearCount {
    final now = DateTime.now();
    final startOfYear = DateTime(now.year, 1, 1);
    return _converts.where((c) => c.recordedAt.isAfter(startOfYear)).length;
  }

  // Obtenir tous les convertis sans filtre (pour les stats)
  List<ConvertModel> get allConverts => _converts;
}
