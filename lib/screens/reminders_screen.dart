import 'package:flutter/material.dart';
import '../models/reminder_model.dart';
import '../services/reminder_service.dart';

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  final _reminderService = ReminderService();
  bool _showOnlyActive = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rappels'),
        actions: [
          IconButton(
            icon: Icon(_showOnlyActive ? Icons.history : Icons.schedule),
            onPressed: () {
              setState(() => _showOnlyActive = !_showOnlyActive);
            },
            tooltip: _showOnlyActive ? 'Voir l\'historique' : 'Voir les rappels actifs',
          ),
        ],
      ),
      body: FutureBuilder<List<ReminderModel>>(
        future: _showOnlyActive 
          ? _reminderService.getActiveReminders()
          : _reminderService.getPastReminders(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final reminders = snapshot.data ?? [];

          if (reminders.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _showOnlyActive ? Icons.notifications_off_outlined : Icons.history,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _showOnlyActive 
                      ? 'Aucun rappel actif'
                      : 'Aucun rappel passé',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _showOnlyActive
                      ? 'Créez un rappel depuis les détails d\'un converti'
                      : 'Vos rappels passés apparaîtront ici',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[500],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: reminders.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final reminder = reminders[index];
              final isOverdue = reminder.reminderDate.isBefore(DateTime.now());
              final daysUntil = reminder.reminderDate.difference(DateTime.now()).inDays;
              
              Color cardColor = Colors.teal;
              String timeText = '';
              
              if (isOverdue) {
                cardColor = Colors.grey;
                final daysAgo = DateTime.now().difference(reminder.reminderDate).inDays;
                if (daysAgo == 0) {
                  timeText = 'Aujourd\'hui';
                } else if (daysAgo == 1) {
                  timeText = 'Hier';
                } else {
                  timeText = 'Il y a $daysAgo jours';
                }
              } else {
                if (daysUntil == 0) {
                  timeText = 'Aujourd\'hui';
                  cardColor = Colors.red;
                } else if (daysUntil == 1) {
                  timeText = 'Demain';
                  cardColor = Colors.orange;
                } else if (daysUntil <= 7) {
                  timeText = 'Dans $daysUntil jours';
                  cardColor = Colors.amber;
                } else {
                  timeText = 'Dans $daysUntil jours';
                  cardColor = Colors.teal;
                }
              }

              return Dismissible(
                key: Key(reminder.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                confirmDismiss: (direction) async {
                  return await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Supprimer le rappel'),
                      content: const Text('Voulez-vous vraiment supprimer ce rappel ?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Annuler'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          style: TextButton.styleFrom(foregroundColor: Colors.red),
                          child: const Text('Supprimer'),
                        ),
                      ],
                    ),
                  );
                },
                onDismissed: (direction) async {
                  await _reminderService.deleteReminder(reminder.id);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Rappel supprimé')),
                    );
                    setState(() {});
                  }
                },
                child: Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: cardColor.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [cardColor, cardColor.withOpacity(0.7)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: cardColor.withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '${reminder.reminderDate.day}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                _getMonthAbbreviation(reminder.reminderDate.month),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                reminder.convertName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(
                                    isOverdue ? Icons.history : Icons.schedule,
                                    size: 14,
                                    color: Colors.grey[600],
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    timeText,
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                              if (reminder.note.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  reminder.note,
                                  style: TextStyle(
                                    color: Colors.grey[700],
                                    fontSize: 13,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ],
                          ),
                        ),
                        Icon(
                          isOverdue ? Icons.check_circle_outline : Icons.alarm,
                          color: cardColor,
                          size: 28,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _getMonthAbbreviation(int month) {
    const months = [
      'Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Juin',
      'Juil', 'Août', 'Sep', 'Oct', 'Nov', 'Déc'
    ];
    return months[month - 1];
  }
}
