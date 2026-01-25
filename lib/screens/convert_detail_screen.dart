import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../models/convert_model.dart';
import '../models/reminder_model.dart';
import '../providers/convert_provider.dart';
import '../services/reminder_service.dart';
import '../utils/date_formatter.dart';
import 'add_convert_screen.dart';

class ConvertDetailScreen extends StatelessWidget {
  final ConvertModel convert;
  const ConvertDetailScreen({super.key, required this.convert});

  @override
  Widget build(BuildContext context) {
    final convertProvider = Provider.of<ConvertProvider>(
      context,
      listen: false,
    );

    // Déterminer la couleur selon le statut
    Color statusColor = Colors.grey;
    IconData statusIcon = Icons.person;
    if (convert.status.toLowerCase().contains('bapt')) {
      statusColor = Colors.blue;
      statusIcon = Icons.water_drop;
    }
    if (convert.status.toLowerCase().contains('nouveau')) {
      statusColor = Colors.green;
      statusIcon = Icons.star;
    }
    if (convert.status.toLowerCase().contains('suivi')) {
      statusColor = Colors.orange;
      statusIcon = Icons.visibility;
    }
    if (convert.status.toLowerCase().contains('natif')) {
      statusColor = Colors.purple;
      statusIcon = Icons.home;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détails du converti'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => AddConvertScreen(convert: convert),
                ),
              );
              // Toujours retourner pour voir la liste mise à jour
              if (context.mounted) {
                Navigator.of(context).pop();
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // En-tête avec avatar et nom
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    statusColor.withOpacity(0.15),
                    statusColor.withOpacity(0.05),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [statusColor, statusColor.withOpacity(0.7)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: statusColor.withOpacity(0.4),
                          blurRadius: 16,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        convert.firstName.isNotEmpty
                            ? convert.firstName[0].toUpperCase()
                            : 'N',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${convert.firstName} ${convert.lastName}',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(statusIcon, color: statusColor, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          convert.status,
                          style: TextStyle(
                            color: statusColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Informations détaillées
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Informations personnelles',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildInfoCard(
                    icon: Icons.event_available_outlined,
                    title: 'Date d\'adhésion',
                    value: convert.membershipDate != null
                        ? DateFormatter.formatDate(convert.membershipDate!)
                        : 'Non renseignée',
                    color: Colors.pink,
                  ),
                  const SizedBox(height: 12),
                  _buildInfoCard(
                    icon: Icons.phone_outlined,
                    title: 'Téléphone',
                    value: convert.phone,
                    color: Colors.blue,
                  ),
                  const SizedBox(height: 12),
                  _buildInfoCard(
                    icon: Icons.location_on_outlined,
                    title: 'Lieu de résidence',
                    value: convert.location,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 12),
                  _buildInfoCard(
                    icon: Icons.map_outlined,
                    title: 'Provenance',
                    value: convert.provenance,
                    color: Colors.orange,
                  ),
                  const SizedBox(height: 12),
                  _buildInfoCard(
                    icon: Icons.person_outline,
                    title: 'Responsable',
                    value: convert.responsibleName,
                    color: Colors.teal,
                  ),
                  if (convert.tribu != null) ...[
                    const SizedBox(height: 12),
                    _buildInfoCard(
                      icon: Icons.groups_outlined,
                      title: 'Tribu',
                      value: convert.tribu!,
                      color: Colors.deepPurple,
                    ),
                  ],
                  if (convert.genre != null) ...[
                    const SizedBox(height: 12),
                    _buildInfoCard(
                      icon: convert.genre == 'Homme' ? Icons.man : Icons.woman,
                      title: 'Genre',
                      value: convert.genre!,
                      color: convert.genre == 'Homme'
                          ? Colors.blue
                          : Colors.pink,
                    ),
                  ],
                  if (convert.isEnfant) ...[
                    const SizedBox(height: 12),
                    _buildInfoCard(
                      icon: Icons.child_care,
                      title: 'Catégorie d\'âge',
                      value: 'Enfant',
                      color: Colors.orange,
                    ),
                  ],

                  const SizedBox(height: 24),
                  Text(
                    'Informations d\'enregistrement',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildInfoCard(
                    icon: Icons.person_outline,
                    title: 'Enregistré par',
                    value: convert.recordedBy,
                    color: Colors.indigo,
                  ),
                  const SizedBox(height: 12),
                  _buildInfoCard(
                    icon: Icons.calendar_today_outlined,
                    title: 'Date d\'enregistrement',
                    value: convert.recordedAt
                        .toLocal()
                        .toString()
                        .split('.')
                        .first,
                    color: Colors.purple,
                  ),

                  const SizedBox(height: 32),

                  // Boutons d'action
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            final reminderService = ReminderService();

                            // Vérifier si les notifications sont activées
                            final notificationsEnabled = await reminderService
                                .areNotificationsEnabled();

                            if (!notificationsEnabled && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Les notifications sont désactivées. Activez-les dans les paramètres.',
                                  ),
                                ),
                              );
                              return;
                            }

                            final picked = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now().add(
                                const Duration(days: 1),
                              ),
                              firstDate: DateTime.now(),
                              lastDate: DateTime.now().add(
                                const Duration(days: 365),
                              ),
                            );

                            if (picked != null) {
                              // Demander une note optionnelle
                              String note = '';
                              if (context.mounted) {
                                note =
                                    await showDialog<String>(
                                      context: context,
                                      builder: (context) {
                                        final controller =
                                            TextEditingController();
                                        return AlertDialog(
                                          title: const Text('Note (optionnel)'),
                                          content: TextField(
                                            controller: controller,
                                            decoration: const InputDecoration(
                                              hintText:
                                                  'Ajoutez une note pour ce rappel',
                                            ),
                                            maxLines: 3,
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(context, ''),
                                              child: const Text('Ignorer'),
                                            ),
                                            TextButton(
                                              onPressed: () => Navigator.pop(
                                                context,
                                                controller.text,
                                              ),
                                              child: const Text('Ajouter'),
                                            ),
                                          ],
                                        );
                                      },
                                    ) ??
                                    '';
                              }

                              // Sauvegarder le rappel localement
                              final reminder = ReminderModel(
                                id: DateTime.now().millisecondsSinceEpoch
                                    .toString(),
                                convertId: convert.id ?? '',
                                convertName:
                                    '${convert.firstName} ${convert.lastName}',
                                reminderDate: picked,
                                createdAt: DateTime.now(),
                                note: note,
                              );

                              await reminderService.addReminder(reminder);

                              // Programmer la notification
                              final plug = FlutterLocalNotificationsPlugin();
                              const android = AndroidInitializationSettings(
                                '@mipmap/ic_launcher',
                              );
                              await plug.initialize(
                                const InitializationSettings(android: android),
                              );
                              const details = NotificationDetails(
                                android: AndroidNotificationDetails(
                                  'reminder',
                                  'Rappels',
                                  importance: Importance.max,
                                ),
                              );
                              await plug.zonedSchedule(
                                reminder.id.hashCode,
                                'Rappel converti',
                                'Rappel pour ${convert.firstName} ${convert.lastName}',
                                tz.TZDateTime.from(picked, tz.local),
                                details,
                                androidScheduleMode:
                                    AndroidScheduleMode.exactAllowWhileIdle,
                              );
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Rappel programmé'),
                                  ),
                                );
                              }
                            }
                          },
                          icon: const Icon(Icons.alarm),
                          label: const Text('Rappel'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            backgroundColor: Colors.teal,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final ok = await showDialog<bool>(
                              context: context,
                              builder: (c) => AlertDialog(
                                title: const Text('Confirmer la suppression'),
                                content: Text(
                                  'Voulez-vous vraiment supprimer ${convert.firstName} ${convert.lastName} ?',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(c, false),
                                    child: const Text('Annuler'),
                                  ),
                                  TextButton(
                                    onPressed: () => Navigator.pop(c, true),
                                    style: TextButton.styleFrom(
                                      foregroundColor: Colors.red,
                                    ),
                                    child: const Text('Supprimer'),
                                  ),
                                ],
                              ),
                            );
                            if (ok == true && convert.id != null) {
                              await convertProvider.deleteConvert(convert.id!);
                              if (context.mounted) Navigator.of(context).pop();
                            }
                          },
                          icon: const Icon(Icons.delete_outline),
                          label: const Text('Supprimer'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            foregroundColor: Colors.red,
                            side: const BorderSide(color: Colors.red),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
