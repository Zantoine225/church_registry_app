import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/export_service.dart';
import '../services/reminder_service.dart';
import '../services/firestore_service.dart';
import '../providers/convert_provider.dart';
import '../models/convert_model.dart';
import '../models/visitor_model.dart';
import '../utils/date_formatter.dart';
import 'add_convert_screen.dart';
import 'convert_detail_screen.dart';
import 'stats_screen.dart';
import 'settings_screen.dart';
import 'reminders_screen.dart';
import 'visitors_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context, listen: false);
    final convertProvider = Provider.of<ConvertProvider>(
      context,
      listen: false,
    );
    final user = auth.currentUser;

    final pages = [
      _buildHome(convertProvider),
      const StatsScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.teal.shade700,
              child: Text(
                (user?.displayName ?? 'U')
                    .toString()
                    .substring(0, 1)
                    .toUpperCase(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(user?.displayName ?? user?.email ?? 'Utilisateur'),
            ),
          ],
        ),
        actions: [
          // Bouton pour accéder à la liste des visiteurs
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const VisitorsListScreen()),
              );
            },
            icon: const Icon(Icons.group),
            tooltip: 'Liste des visiteurs',
          ),
          Stack(
            children: [
              IconButton(
                onPressed: () {
                  Navigator.of(context)
                      .push(
                        MaterialPageRoute(
                          builder: (_) => const RemindersScreen(),
                        ),
                      )
                      .then((_) => setState(() {}));
                },
                icon: const Icon(Icons.notifications),
              ),
              FutureBuilder<int>(
                future: ReminderService().getActiveRemindersCount(),
                builder: (context, snapshot) {
                  final count = snapshot.data ?? 0;
                  if (count == 0) return const SizedBox.shrink();

                  return Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        count > 9 ? '9+' : '$count',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          PopupMenuButton<String>(
            onSelected: (v) async {
              final provider = Provider.of<ConvertProvider>(
                context,
                listen: false,
              );
              final list = provider.allConverts
                  .where(
                    (c) =>
                        provider.statusFilter == null ||
                        c.status == provider.statusFilter,
                  )
                  .toList();
              if (v == 'pdf') {
                await ExportService.exportPdf(list);
              } else {
                await ExportService.exportCsv(list);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'pdf', child: Text('Exporter PDF')),
              PopupMenuItem(value: 'csv', child: Text('Exporter CSV')),
            ],
          ),
        ],
      ),
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'Accueil',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            label: 'Statistiques',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            label: 'Paramètres',
          ),
        ],
      ),
      floatingActionButton: _index == 0
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                FloatingActionButton.extended(
                  onPressed: () => _showVisiteurDialog(context),
                  heroTag: 'visiteur',
                  icon: const Icon(Icons.group),
                  label: const Text('Visiteurs'),
                  backgroundColor: Colors.blue,
                ),
                const SizedBox(height: 12),
                FloatingActionButton.extended(
                  onPressed: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const AddConvertScreen(),
                      ),
                    );
                    // Le ConvertProvider notifie automatiquement les changements
                  },
                  heroTag: 'nouveau',
                  icon: const Icon(Icons.add),
                  label: const Text('Nouveau converti'),
                ),
              ],
            )
          : null,
    );
  }

  Widget _buildHome(ConvertProvider convertProvider) {
    return Consumer<ConvertProvider>(
      builder: (context, provider, child) {
        final filtered = provider.converts;

        // Grouper les convertis par semaine
        final Map<String, List<ConvertModel>> groupedByWeek = {};
        final now = DateTime.now();

        for (var c in filtered) {
          final recordDate = c.recordedAt;
          final diff = now.difference(recordDate).inDays;
          String weekLabel;

          if (diff < 7) {
            weekLabel = 'Cette semaine';
          } else if (diff < 14) {
            weekLabel = 'Semaine dernière';
          } else if (diff < 21) {
            weekLabel = 'Il y a 2 semaines';
          } else if (diff < 28) {
            weekLabel = 'Il y a 3 semaines';
          } else if (diff < 60) {
            weekLabel = 'Ce mois-ci';
          } else {
            final months = [
              'Jan',
              'Fév',
              'Mar',
              'Avr',
              'Mai',
              'Juin',
              'Juil',
              'Août',
              'Sep',
              'Oct',
              'Nov',
              'Déc',
            ];
            weekLabel = '${months[recordDate.month - 1]} ${recordDate.year}';
          }

          if (!groupedByWeek.containsKey(weekLabel)) {
            groupedByWeek[weekLabel] = [];
          }
          groupedByWeek[weekLabel]!.add(c);
        }

        // Créer une liste plate avec en-têtes
        final List<dynamic> items = [];
        groupedByWeek.forEach((week, converts) {
          items.add(week); // En-tête de section
          items.addAll(converts); // Convertis de cette section
        });

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.search, color: Colors.grey),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    hintText: 'Recherche',
                                  ),
                                  onChanged: (v) => provider.setSearchQuery(v),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      PopupMenuButton<String>(
                        onSelected: (v) =>
                            provider.setStatusFilter(v == 'all' ? null : v),
                        itemBuilder: (_) => const [
                          PopupMenuItem(value: 'all', child: Text('Tous')),
                          PopupMenuItem(
                            value: 'nouveau converti',
                            child: Text('Nouveau converti'),
                          ),
                          PopupMenuItem(
                            value: 'integration',
                            child: Text('Intégration'),
                          ),
                          PopupMenuItem(
                            value: 'retrograde',
                            child: Text('Rétrograde'),
                          ),
                        ],
                        child: const Icon(Icons.filter_list),
                      ),
                      const SizedBox(width: 8),
                      PopupMenuButton<String>(
                        onSelected: (v) =>
                            provider.setTribuFilter(v == 'all' ? null : v),
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                            value: 'all',
                            child: Text('Toutes les tribus'),
                          ),
                          PopupMenuItem(
                            value: 'Nephtani',
                            child: Text('Nephtani'),
                          ),
                          PopupMenuItem(
                            value: 'Benjamin',
                            child: Text('Benjamin'),
                          ),
                          PopupMenuItem(value: 'Dan', child: Text('Dan')),
                          PopupMenuItem(value: 'Levi', child: Text('Levi')),
                        ],
                        child: Icon(
                          Icons.groups_outlined,
                          color: provider.tribuFilter != null
                              ? Colors.teal
                              : null,
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: Icon(
                          Icons.date_range,
                          color:
                              (provider.startDate != null ||
                                  provider.endDate != null)
                              ? Colors.teal
                              : null,
                        ),
                        onPressed: () => _showDateFilterDialog(provider),
                      ),
                    ],
                  ),
                  if (provider.startDate != null || provider.endDate != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.teal.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.calendar_today,
                              size: 16,
                              color: Colors.teal[700],
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                provider.startDate != null &&
                                        provider.endDate != null
                                    ? 'Du ${DateFormatter.formatDate(provider.startDate!)} au ${DateFormatter.formatDate(provider.endDate!)}'
                                    : provider.startDate != null
                                    ? 'À partir du ${DateFormatter.formatDate(provider.startDate!)}'
                                    : 'Jusqu\'au ${DateFormatter.formatDate(provider.endDate!)}',
                                style: TextStyle(
                                  color: Colors.teal[700],
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, size: 18),
                              color: Colors.teal[700],
                              onPressed: () =>
                                  provider.setDateRange(null, null),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: provider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : filtered.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.search_off,
                            size: 64,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Aucun converti trouvé',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: items.length,
                      padding: const EdgeInsets.only(bottom: 80),
                      itemBuilder: (context, i) {
                        final item = items[i];

                        // Si c'est un en-tête de section
                        if (item is String) {
                          return Padding(
                            padding: const EdgeInsets.only(
                              top: 16,
                              bottom: 12,
                              left: 20,
                              right: 8,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 4,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: Colors.teal,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  item,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey[800],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Container(
                                    height: 1,
                                    color: Colors.grey[300],
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        // Si c'est un converti
                        final c = item as ConvertModel;

                        // Déterminer la couleur selon le statut
                        Color statusColor = Colors.grey;
                        IconData statusIcon = Icons.person;
                        if (c.status.toLowerCase().contains('bapt')) {
                          statusColor = Colors.blue;
                          statusIcon = Icons.water_drop;
                        }
                        if (c.status.toLowerCase().contains('nouveau')) {
                          statusColor = Colors.green;
                          statusIcon = Icons.star;
                        }
                        if (c.status.toLowerCase().contains('suivi')) {
                          statusColor = Colors.orange;
                          statusIcon = Icons.visibility;
                        }
                        if (c.status.toLowerCase().contains('natif')) {
                          statusColor = Colors.purple;
                          statusIcon = Icons.home;
                        }

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Card(
                            elevation: 2,
                            margin: const EdgeInsets.symmetric(horizontal: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: BorderSide(
                                color: statusColor.withOpacity(0.2),
                                width: 1,
                              ),
                            ),
                            child: InkWell(
                              onTap: () async {
                                await Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        ConvertDetailScreen(convert: c),
                                  ),
                                );
                                // Le ConvertProvider notifie automatiquement les changements
                              },
                              borderRadius: BorderRadius.circular(16),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Row(
                                  children: [
                                    // Avatar avec gradient
                                    Container(
                                      width: 56,
                                      height: 56,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: LinearGradient(
                                          colors: [
                                            statusColor,
                                            statusColor.withOpacity(0.7),
                                          ],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: statusColor.withOpacity(0.3),
                                            blurRadius: 8,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Center(
                                        child: Text(
                                          c.firstName.isNotEmpty
                                              ? c.firstName[0].toUpperCase()
                                              : 'N',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 24,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    // Informations principales
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${c.firstName} ${c.lastName}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Row(
                                            children: [
                                              Icon(
                                                Icons.location_on,
                                                size: 14,
                                                color: Colors.grey[600],
                                              ),
                                              const SizedBox(width: 4),
                                              Expanded(
                                                child: Text(
                                                  c.location,
                                                  style: TextStyle(
                                                    color: Colors.grey[600],
                                                    fontSize: 13,
                                                  ),
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Row(
                                            children: [
                                              Icon(
                                                Icons.phone,
                                                size: 14,
                                                color: Colors.grey[600],
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                c.phone,
                                                style: TextStyle(
                                                  color: Colors.grey[600],
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          Row(
                                            children: [
                                              Icon(
                                                Icons.calendar_today,
                                                size: 12,
                                                color: Colors.grey[500],
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                DateFormatter.formatDate(
                                                  c.recordedAt,
                                                ),
                                                style: TextStyle(
                                                  color: Colors.grey[500],
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Badge de statut
                                    Column(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: statusColor.withOpacity(0.1),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(
                                            statusIcon,
                                            color: statusColor,
                                            size: 20,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: statusColor.withOpacity(
                                              0.15,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          child: Text(
                                            c.status,
                                            style: TextStyle(
                                              color: statusColor,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  void _showDateFilterDialog(ConvertProvider provider) {
    showDialog(
      context: context,
      builder: (context) {
        DateTime? tempStartDate = provider.startDate;
        DateTime? tempEndDate = provider.endDate;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.teal.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.date_range,
                      color: Colors.teal,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Filtrer par période',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              content: Container(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 8),
                    // Date de début
                    InkWell(
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: tempStartDate ?? DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now(),
                          locale: const Locale('fr', 'FR'),
                          builder: (context, child) {
                            return Theme(
                              data: Theme.of(context).copyWith(
                                colorScheme: ColorScheme.light(
                                  primary: Colors.teal,
                                  onPrimary: Colors.white,
                                  surface: Colors.white,
                                  onSurface: Colors.black,
                                ),
                              ),
                              child: child!,
                            );
                          },
                        );
                        if (date != null) {
                          setDialogState(() => tempStartDate = date);
                        }
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: tempStartDate != null
                                ? Colors.teal
                                : Colors.grey.shade300,
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          color: tempStartDate != null
                              ? Colors.teal.withOpacity(0.05)
                              : Colors.grey.shade50,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.event,
                              color: tempStartDate != null
                                  ? Colors.teal
                                  : Colors.grey,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Date de début',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade600,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    tempStartDate == null
                                        ? 'Sélectionner une date'
                                        : DateFormatter.formatDate(
                                            tempStartDate!,
                                          ),
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: tempStartDate != null
                                          ? Colors.black87
                                          : Colors.grey.shade400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (tempStartDate != null)
                              IconButton(
                                icon: const Icon(Icons.clear, size: 20),
                                color: Colors.grey.shade600,
                                onPressed: () =>
                                    setDialogState(() => tempStartDate = null),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Séparateur visuel
                    Row(
                      children: [
                        Expanded(child: Divider(color: Colors.grey.shade300)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Icon(
                            Icons.arrow_downward,
                            size: 16,
                            color: Colors.grey.shade400,
                          ),
                        ),
                        Expanded(child: Divider(color: Colors.grey.shade300)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Date de fin
                    InkWell(
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: tempEndDate ?? DateTime.now(),
                          firstDate: tempStartDate ?? DateTime(2020),
                          lastDate: DateTime.now(),
                          locale: const Locale('fr', 'FR'),
                          builder: (context, child) {
                            return Theme(
                              data: Theme.of(context).copyWith(
                                colorScheme: ColorScheme.light(
                                  primary: Colors.teal,
                                  onPrimary: Colors.white,
                                  surface: Colors.white,
                                  onSurface: Colors.black,
                                ),
                              ),
                              child: child!,
                            );
                          },
                        );
                        if (date != null) {
                          setDialogState(() => tempEndDate = date);
                        }
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: tempEndDate != null
                                ? Colors.teal
                                : Colors.grey.shade300,
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          color: tempEndDate != null
                              ? Colors.teal.withOpacity(0.05)
                              : Colors.grey.shade50,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.event,
                              color: tempEndDate != null
                                  ? Colors.teal
                                  : Colors.grey,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Date de fin',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade600,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    tempEndDate == null
                                        ? 'Sélectionner une date'
                                        : DateFormatter.formatDate(
                                            tempEndDate!,
                                          ),
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: tempEndDate != null
                                          ? Colors.black87
                                          : Colors.grey.shade400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (tempEndDate != null)
                              IconButton(
                                icon: const Icon(Icons.clear, size: 20),
                                color: Colors.grey.shade600,
                                onPressed: () =>
                                    setDialogState(() => tempEndDate = null),
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (tempStartDate != null || tempEndDate != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.blue.shade200),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              size: 20,
                              color: Colors.blue.shade700,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                tempStartDate != null && tempEndDate != null
                                    ? 'Période sélectionnée'
                                    : tempStartDate != null
                                    ? 'À partir de cette date'
                                    : 'Jusqu\'à cette date',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.blue.shade700,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton.icon(
                  onPressed: () {
                    provider.setDateRange(null, null);
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Réinitialiser'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.grey.shade700,
                  ),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Annuler'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.grey.shade700,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    provider.setDateRange(tempStartDate, tempEndDate);
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.check, size: 18),
                  label: const Text('Appliquer'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showVisiteurDialog(BuildContext context) {
    final hommeController = TextEditingController(text: '0');
    final femmeController = TextEditingController(text: '0');
    final enfantController = TextEditingController(text: '0');

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final hommes = int.tryParse(hommeController.text) ?? 0;
            final femmes = int.tryParse(femmeController.text) ?? 0;
            final enfants = int.tryParse(enfantController.text) ?? 0;
            final total = hommes + femmes + enfants;

            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.group,
                      color: Colors.blue,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Enregistrer des visiteurs',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Container(
                  width: double.maxFinite,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Hommes
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: hommes > 0
                                ? Colors.blue
                                : Colors.grey.shade300,
                            width: 1.5,
                          ),
                          borderRadius: BorderRadius.circular(10),
                          color: hommes > 0
                              ? Colors.blue.withOpacity(0.05)
                              : Colors.grey.shade50,
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.blue.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.man,
                                color: Colors.blue,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Hommes',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey.shade600,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    hommes > 0
                                        ? '$hommes personne(s)'
                                        : 'Aucun',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: hommes > 0
                                          ? Colors.blue.shade700
                                          : Colors.grey.shade400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                IconButton(
                                  onPressed: () {
                                    final current =
                                        int.tryParse(hommeController.text) ?? 0;
                                    if (current > 0) {
                                      hommeController.text = (current - 1)
                                          .toString();
                                      setDialogState(() {});
                                    }
                                  },
                                  icon: const Icon(Icons.remove_circle_outline),
                                  color: Colors.blue,
                                  iconSize: 22,
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                ),
                                Container(
                                  width: 40,
                                  child: TextField(
                                    controller: hommeController,
                                    keyboardType: TextInputType.number,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      contentPadding: EdgeInsets.zero,
                                    ),
                                    onChanged: (value) {
                                      setDialogState(() {});
                                    },
                                  ),
                                ),
                                IconButton(
                                  onPressed: () {
                                    final current =
                                        int.tryParse(hommeController.text) ?? 0;
                                    hommeController.text = (current + 1)
                                        .toString();
                                    setDialogState(() {});
                                  },
                                  icon: const Icon(Icons.add_circle_outline),
                                  color: Colors.blue,
                                  iconSize: 22,
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Femmes
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: femmes > 0
                                ? Colors.pink
                                : Colors.grey.shade300,
                            width: 1.5,
                          ),
                          borderRadius: BorderRadius.circular(10),
                          color: femmes > 0
                              ? Colors.pink.withOpacity(0.05)
                              : Colors.grey.shade50,
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.pink.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.woman,
                                color: Colors.pink,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Femmes',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey.shade600,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    femmes > 0
                                        ? '$femmes personne(s)'
                                        : 'Aucun',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: femmes > 0
                                          ? Colors.pink.shade700
                                          : Colors.grey.shade400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                IconButton(
                                  onPressed: () {
                                    final current =
                                        int.tryParse(femmeController.text) ?? 0;
                                    if (current > 0) {
                                      femmeController.text = (current - 1)
                                          .toString();
                                      setDialogState(() {});
                                    }
                                  },
                                  icon: const Icon(Icons.remove_circle_outline),
                                  color: Colors.pink,
                                  iconSize: 22,
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                ),
                                Container(
                                  width: 40,
                                  child: TextField(
                                    controller: femmeController,
                                    keyboardType: TextInputType.number,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      contentPadding: EdgeInsets.zero,
                                    ),
                                    onChanged: (value) {
                                      setDialogState(() {});
                                    },
                                  ),
                                ),
                                IconButton(
                                  onPressed: () {
                                    final current =
                                        int.tryParse(femmeController.text) ?? 0;
                                    femmeController.text = (current + 1)
                                        .toString();
                                    setDialogState(() {});
                                  },
                                  icon: const Icon(Icons.add_circle_outline),
                                  color: Colors.pink,
                                  iconSize: 22,
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Enfants
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: enfants > 0
                                ? Colors.orange
                                : Colors.grey.shade300,
                            width: 1.5,
                          ),
                          borderRadius: BorderRadius.circular(10),
                          color: enfants > 0
                              ? Colors.orange.withOpacity(0.05)
                              : Colors.grey.shade50,
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.orange.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.child_care,
                                color: Colors.orange,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Enfants',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey.shade600,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    enfants > 0
                                        ? '$enfants enfant(s)'
                                        : 'Aucun',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: enfants > 0
                                          ? Colors.orange.shade700
                                          : Colors.grey.shade400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                IconButton(
                                  onPressed: () {
                                    final current =
                                        int.tryParse(enfantController.text) ??
                                        0;
                                    if (current > 0) {
                                      enfantController.text = (current - 1)
                                          .toString();
                                      setDialogState(() {});
                                    }
                                  },
                                  icon: const Icon(Icons.remove_circle_outline),
                                  color: Colors.orange,
                                  iconSize: 22,
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                ),
                                Container(
                                  width: 40,
                                  child: TextField(
                                    controller: enfantController,
                                    keyboardType: TextInputType.number,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      contentPadding: EdgeInsets.zero,
                                    ),
                                    onChanged: (value) {
                                      setDialogState(() {});
                                    },
                                  ),
                                ),
                                IconButton(
                                  onPressed: () {
                                    final current =
                                        int.tryParse(enfantController.text) ??
                                        0;
                                    enfantController.text = (current + 1)
                                        .toString();
                                    setDialogState(() {});
                                  },
                                  icon: const Icon(Icons.add_circle_outline),
                                  color: Colors.orange,
                                  iconSize: 22,
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Résumé total
                      if (total > 0) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.green.shade50,
                                Colors.green.shade100,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: Colors.green.shade300,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.green,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.people,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Total visiteurs',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Colors.green.shade700,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '$total personne${total > 1 ? 's' : ''}',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green.shade900,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Annuler'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.grey.shade700,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: total > 0
                      ? () async {
                          final List<String> details = [];
                          if (hommes > 0) details.add('$hommes homme(s)');
                          if (femmes > 0) details.add('$femmes femme(s)');
                          if (enfants > 0) details.add('$enfants enfant(s)');

                          // Sauvegarder sur Firebase
                          try {
                            final visitor = VisitorModel(
                              hommes: hommes,
                              femmes: femmes,
                              enfants: enfants,
                              recordedAt: DateTime.now(),
                            );

                            await FirestoreService().addVisitor(visitor);

                            Navigator.pop(context);

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Total: $total visiteur(s) - ${details.join(', ')}',
                                ),
                                duration: const Duration(seconds: 3),
                                backgroundColor: Colors.green,
                              ),
                            );
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Erreur: $e'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        }
                      : null,
                  icon: const Icon(Icons.check, size: 18),
                  label: const Text('Enregistrer'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.grey.shade300,
                    disabledForegroundColor: Colors.grey.shade500,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
