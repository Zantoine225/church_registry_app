import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../providers/convert_provider.dart';
import '../services/firestore_service.dart';
import '../models/visitor_model.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  final _firestoreService = FirestoreService();
  List<VisitorModel> _visitors = [];
  bool _loadingVisitors = true;

  @override
  void initState() {
    super.initState();
    _loadVisitors();
  }

  Future<void> _loadVisitors() async {
    try {
      final visitors = await _firestoreService.fetchVisitors();
      setState(() {
        _visitors = visitors;
        _loadingVisitors = false;
      });
    } catch (e) {
      setState(() {
        _loadingVisitors = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<ConvertProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) return const Center(child: CircularProgressIndicator());
          final list = provider.allConverts;
          final total = list.length;
          
          // Statistiques par statut
          final baptised = list.where((c) => c.status.toLowerCase().contains('bapt')).length;
          final nouveau = list.where((c) => c.status.toLowerCase().contains('nouveau')).length;
          final enSuivi = list.where((c) => c.status.toLowerCase().contains('suivi')).length;
          final natif = list.where((c) => c.status.toLowerCase().contains('natif')).length;
          
          // Statistiques temporelles
          final today = DateTime.now();
          final thisWeek = list.where((c) => today.difference(c.recordedAt).inDays < 7).length;
          final thisMonth = list.where((c) => c.recordedAt.year == today.year && c.recordedAt.month == today.month).length;
          final thisYear = list.where((c) => c.recordedAt.year == today.year).length;
          
          // Statistiques par mois (12 derniers mois)
          final months = List.generate(12, (i) {
            final date = DateTime(today.year, today.month - i, 1);
            return date;
          }).reversed.toList();
          
          final monthlyCounts = months.map((m) => 
            list.where((c) => c.recordedAt.year == m.year && c.recordedAt.month == m.month).length
          ).toList();
          
          // Top 5 lieux
          final Map<String, int> locationCount = {};
          for (var c in list) {
            locationCount[c.location] = (locationCount[c.location] ?? 0) + 1;
          }
          final topLocations = locationCount.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));
          
          // Top 5 responsables
          final Map<String, int> responsibleCount = {};
          for (var c in list) {
            responsibleCount[c.responsibleName] = (responsibleCount[c.responsibleName] ?? 0) + 1;
          }
          final topResponsibles = responsibleCount.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));

          // Statistiques des visiteurs par semaine
          final now = DateTime.now();
          final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
          final weekVisitors = _visitors.where((v) {
            return v.recordedAt.isAfter(startOfWeek.subtract(const Duration(days: 1)));
          }).toList();
          
          final totalHommes = weekVisitors.fold<int>(0, (sum, v) => sum + v.hommes);
          final totalFemmes = weekVisitors.fold<int>(0, (sum, v) => sum + v.femmes);
          final totalEnfants = weekVisitors.fold<int>(0, (sum, v) => sum + v.enfants);
          final totalVisiteurs = totalHommes + totalFemmes + totalEnfants;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // En-tête
                Text(
                  'Statistiques',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Vue d\'ensemble de l\'activité',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 24),
                
                // Carte du total avec gradient
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.teal, Colors.teal.shade700],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.teal.withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.people, color: Colors.white, size: 48),
                      const SizedBox(height: 12),
                      Text(
                        '$total',
                        style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const Text(
                        'Total des convertis',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Statistiques des visiteurs de la semaine
                Text(
                  'Visiteurs de la semaine',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                if (_loadingVisitors)
                  const Center(child: CircularProgressIndicator())
                else if (totalVisiteurs == 0)
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        'Aucun visiteur cette semaine',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  )
                else ...[
                  // Total des visiteurs
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.blue.shade400, Colors.blue.shade600],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blue.withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.people_alt, color: Colors.white, size: 40),
                        const SizedBox(height: 8),
                        Text(
                          '$totalVisiteurs',
                          style: const TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const Text(
                          'Total visiteurs',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Détails par catégorie
                  Row(
                    children: [
                      Expanded(
                        child: _buildVisitorStatCard(
                          context,
                          'Hommes',
                          totalHommes.toString(),
                          Icons.man,
                          Colors.blue,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildVisitorStatCard(
                          context,
                          'Femmes',
                          totalFemmes.toString(),
                          Icons.woman,
                          Colors.pink,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildVisitorStatCard(
                    context,
                    'Enfants',
                    totalEnfants.toString(),
                    Icons.child_care,
                    Colors.orange,
                    fullWidth: true,
                  ),
                ],
                
                const SizedBox(height: 24),
                
                // Statistiques temporelles
                Text(
                  'Période récente',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        context,
                        'Cette semaine',
                        thisWeek.toString(),
                        Icons.calendar_today,
                        Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        context,
                        'Ce mois',
                        thisMonth.toString(),
                        Icons.calendar_month,
                        Colors.green,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildStatCard(
                  context,
                  'Cette année',
                  thisYear.toString(),
                  Icons.date_range,
                  Colors.purple,
                  fullWidth: true,
                ),
                
                const SizedBox(height: 24),
                
                // Statistiques par statut
                Text(
                  'Par statut',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        context,
                        'Baptisés',
                        baptised.toString(),
                        Icons.water_drop,
                        Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        context,
                        'Nouveaux',
                        nouveau.toString(),
                        Icons.star,
                        Colors.green,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        context,
                        'En suivi',
                        enSuivi.toString(),
                        Icons.visibility,
                        Colors.orange,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        context,
                        'Natifs',
                        natif.toString(),
                        Icons.home,
                        Colors.purple,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 24),
                
                // Graphique des 12 derniers mois
                Text(
                  'Évolution sur 12 mois',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: SizedBox(
                    height: 200,
                    child: BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        maxY: (monthlyCounts.reduce((a, b) => a > b ? a : b) + 5).toDouble(),
                        barGroups: monthlyCounts.asMap().entries.map((e) {
                          return BarChartGroupData(
                            x: e.key,
                            barRods: [
                              BarChartRodData(
                                toY: e.value.toDouble(),
                                color: Colors.teal,
                                width: 16,
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(6),
                                  topRight: Radius.circular(6),
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                        titlesData: FlTitlesData(
                          show: true,
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                if (value.toInt() >= months.length) return const Text('');
                                final month = months[value.toInt()];
                                final monthNames = ['J', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'];
                                return Text(
                                  monthNames[month.month - 1],
                                  style: const TextStyle(fontSize: 10),
                                );
                              },
                            ),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 30,
                              getTitlesWidget: (value, meta) {
                                return Text(
                                  value.toInt().toString(),
                                  style: const TextStyle(fontSize: 10),
                                );
                              },
                            ),
                          ),
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        ),
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          horizontalInterval: 2,
                          getDrawingHorizontalLine: (value) {
                            return FlLine(
                              color: Colors.grey[200],
                              strokeWidth: 1,
                            );
                          },
                        ),
                        borderData: FlBorderData(show: false),
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Top 5 lieux
                Text(
                  'Top 5 - Lieux de résidence',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                ...topLocations.take(5).map((entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _buildRankingCard(
                    context,
                    entry.key,
                    entry.value,
                    total,
                    Colors.red,
                  ),
                )),
                
                const SizedBox(height: 24),
                
                // Top 5 responsables
                Text(
                  'Top 5 - Responsables',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                ...topResponsibles.take(5).map((entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _buildRankingCard(
                    context,
                    entry.key,
                    entry.value,
                    total,
                    Colors.indigo,
                  ),
                )),
                
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }
  
  Widget _buildVisitorStatCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color, {
    bool fullWidth = false,
  }) {
    return Container(
      width: fullWidth ? double.infinity : null,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3), width: 2),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildStatCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color, {
    bool fullWidth = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[700],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
  
  Widget _buildRankingCard(
    BuildContext context,
    String name,
    int count,
    int total,
    Color color,
  ) {
    final percentage = total > 0 ? (count / total * 100).toStringAsFixed(1) : '0.0';
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '$count ($percentage%)',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: total > 0 ? count / total : 0,
              backgroundColor: Colors.grey[200],
              color: color,
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }
}
