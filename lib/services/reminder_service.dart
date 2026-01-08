import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/reminder_model.dart';

class ReminderService {
  static const String _remindersKey = 'reminders';
  static const String _notificationsEnabledKey = 'notifications_enabled';

  // Sauvegarder un rappel
  Future<void> addReminder(ReminderModel reminder) async {
    final prefs = await SharedPreferences.getInstance();
    final reminders = await getReminders();
    reminders.add(reminder);
    
    final jsonList = reminders.map((r) => r.toJson()).toList();
    await prefs.setString(_remindersKey, jsonEncode(jsonList));
  }

  // Récupérer tous les rappels
  Future<List<ReminderModel>> getReminders() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_remindersKey);
    
    if (jsonString == null) return [];
    
    final List<dynamic> jsonList = jsonDecode(jsonString);
    return jsonList.map((json) => ReminderModel.fromJson(json)).toList();
  }

  // Récupérer les rappels actifs (futurs)
  Future<List<ReminderModel>> getActiveReminders() async {
    final reminders = await getReminders();
    final now = DateTime.now();
    return reminders.where((r) => r.reminderDate.isAfter(now)).toList()
      ..sort((a, b) => a.reminderDate.compareTo(b.reminderDate));
  }

  // Récupérer les rappels passés
  Future<List<ReminderModel>> getPastReminders() async {
    final reminders = await getReminders();
    final now = DateTime.now();
    return reminders.where((r) => r.reminderDate.isBefore(now)).toList()
      ..sort((a, b) => b.reminderDate.compareTo(a.reminderDate));
  }

  // Supprimer un rappel
  Future<void> deleteReminder(String reminderId) async {
    final prefs = await SharedPreferences.getInstance();
    final reminders = await getReminders();
    reminders.removeWhere((r) => r.id == reminderId);
    
    final jsonList = reminders.map((r) => r.toJson()).toList();
    await prefs.setString(_remindersKey, jsonEncode(jsonList));
  }

  // Compter les rappels actifs
  Future<int> getActiveRemindersCount() async {
    final activeReminders = await getActiveReminders();
    return activeReminders.length;
  }

  // Activer/désactiver les notifications
  Future<void> setNotificationsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationsEnabledKey, enabled);
  }

  // Vérifier si les notifications sont activées
  Future<bool> areNotificationsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_notificationsEnabledKey) ?? true;
  }

  // Nettoyer les rappels passés (optionnel)
  Future<void> cleanPastReminders() async {
    final prefs = await SharedPreferences.getInstance();
    final activeReminders = await getActiveReminders();
    
    final jsonList = activeReminders.map((r) => r.toJson()).toList();
    await prefs.setString(_remindersKey, jsonEncode(jsonList));
  }
}
