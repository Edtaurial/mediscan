import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/theme/app_theme.dart';
import 'suivi_service.dart';

class SuiviScreen extends StatefulWidget {
  const SuiviScreen({super.key});

  @override
  State<SuiviScreen> createState() => _SuiviScreenState();
}

class _SuiviScreenState extends State<SuiviScreen> {
  String _selectedPeriod = 'Jour';
  String _selectedMetric = 'FC';

  final Map<String, List<FlSpot>> _data = {
    'FC': [FlSpot(0, 72), FlSpot(1, 75), FlSpot(2, 68), FlSpot(3, 74), FlSpot(4, 70), FlSpot(5, 73), FlSpot(6, 71)],
    'SpO2': [FlSpot(0, 98), FlSpot(1, 97), FlSpot(2, 99), FlSpot(3, 98), FlSpot(4, 97), FlSpot(5, 98), FlSpot(6, 99)],
    'Tension': [FlSpot(0, 120), FlSpot(1, 118), FlSpot(2, 122), FlSpot(3, 119), FlSpot(4, 121), FlSpot(5, 120), FlSpot(6, 118)],
  };

  final Map<String, String> _units = {'FC': 'bpm', 'SpO2': '%', 'Tension': 'mmHg'};
  final List<String> _heures = ['08:00', '12:00', '16:00', '20:00', '00:00', '04:00', '08:00'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Suivi Médical',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: Colors.white)),
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      color: AppTheme.secondary,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withOpacity(0.05)),
                    ),
                    child: const Icon(Icons.calendar_today_outlined, color: AppTheme.primary, size: 18),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Période
              Row(
                children: ['Jour', 'Semaine', 'Mois'].map((p) {
                  final selected = p == _selectedPeriod;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedPeriod = p),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                      decoration: BoxDecoration(
                        color: selected ? AppTheme.primary : AppTheme.secondary,
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: Colors.white.withOpacity(0.05)),
                      ),
                      child: Text(p, style: TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w600,
                        color: selected ? AppTheme.primaryForeground : AppTheme.muted,
                      )),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // Graphique principal
              _buildGraphique(),
              const SizedBox(height: 16),

              // Grille mini cards
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.4,
                children: [
                  _buildMiniCard('Tension Moy.', '118/78', '', AppTheme.success, 'Stable vs hier'),
                  _buildMiniCard('Glycémie', '0.94', 'g/L', AppTheme.success, 'À jeun'),
                  _buildMiniCard('SpO2', '98', '%', AppTheme.success, 'Normal'),
                  _buildMiniCard('Température', '36.8', '°C', AppTheme.success, 'Normal'),
                ],
              ),
              const SizedBox(height: 16),

              // Alerte
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.warning.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.warning.withOpacity(0.2)),
                ),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(Icons.notifications_active, color: AppTheme.warning, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Alerte légère',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
                            color: AppTheme.warning, letterSpacing: 0.5)),
                      const SizedBox(height: 4),
                      Text('Votre hydratation semble inférieure à votre moyenne. Pensez à boire 2 verres d\'eau.',
                        style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.9), height: 1.5)),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: 16),

              // Bouton nouvelle mesure
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _showSaisieManuelle(context),
                  icon: const Icon(Icons.add_circle, size: 20),
                  label: const Text('Nouvelle Mesure', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: AppTheme.primaryForeground,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    elevation: 0,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Historique
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Historique détaillé',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500, color: Colors.white)),
                  Text('Tout voir', style: TextStyle(fontSize: 12, color: AppTheme.muted)),
                ],
              ),
              const SizedBox(height: 12),
              _buildHistoriqueItem(Icons.thermostat, AppTheme.primary, 'Température', 'Aujourd\'hui, 09:15', '37.2°C'),
              const SizedBox(height: 10),
              _buildHistoriqueItem(Icons.bedtime, AppTheme.purple, 'Sommeil', 'Hier soir • Récupération 88%', '7h 42m'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGraphique() {
    final spots = _data[_selectedMetric] ?? [];
    final unit = _units[_selectedMetric] ?? '';
    final minY = spots.map((s) => s.y).reduce((a, b) => a < b ? a : b) - 5;
    final maxY = spots.map((s) => s.y).reduce((a, b) => a > b ? a : b) + 5;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(_selectedMetric == 'FC' ? 'Rythme Cardiaque' : _selectedMetric,
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500,
                      color: AppTheme.muted, letterSpacing: 0.5)),
                const SizedBox(height: 4),
                Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text(spots.last.y.toInt().toString(),
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600, color: Colors.white)),
                  const SizedBox(width: 4),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(unit, style: TextStyle(fontSize: 13, color: AppTheme.muted)),
                  ),
                ]),
              ]),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppTheme.success.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(children: [
                  Icon(Icons.arrow_upward, color: AppTheme.success, size: 12),
                  const SizedBox(width: 4),
                  Text('Normal', style: TextStyle(fontSize: 11, color: AppTheme.success, fontWeight: FontWeight.w500)),
                ]),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Sélecteur métrique
          Row(
            children: _data.keys.map((metric) {
              final selected = metric == _selectedMetric;
              return GestureDetector(
                onTap: () => setState(() => _selectedMetric = metric),
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: selected ? AppTheme.primary.withOpacity(0.15) : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: selected ? AppTheme.primary.withOpacity(0.4) : Colors.white.withOpacity(0.05),
                    ),
                  ),
                  child: Text(metric, style: TextStyle(
                    fontSize: 11, fontWeight: FontWeight.w500,
                    color: selected ? AppTheme.primary : AppTheme.muted,
                  )),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),

          SizedBox(
            height: 130,
            child: LineChart(LineChartData(
              minY: minY, maxY: maxY,
              gridData: FlGridData(
                show: true, drawVerticalLine: false,
                horizontalInterval: 5,
                getDrawingHorizontalLine: (v) => FlLine(color: Colors.white.withOpacity(0.05), strokeWidth: 1),
              ),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    final index = value.toInt();
                    if (index < 0 || index >= _heures.length) return const SizedBox();
                    return Text(_heures[index], style: TextStyle(fontSize: 10, color: AppTheme.muted));
                  },
                )),
              ),
              lineBarsData: [LineChartBarData(
                spots: spots,
                isCurved: true,
                color: AppTheme.primary,
                barWidth: 2,
                isStrokeCapRound: true,
                dotData: FlDotData(show: true,
                  getDotPainter: (s, p, b, i) => FlDotCirclePainter(
                    radius: 3, color: AppTheme.primary, strokeWidth: 2, strokeColor: AppTheme.card,
                  ),
                ),
                belowBarData: BarAreaData(show: true,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter, end: Alignment.bottomCenter,
                    colors: [AppTheme.primary.withOpacity(0.2), AppTheme.primary.withOpacity(0.0)],
                  ),
                ),
              )],
              lineTouchData: LineTouchData(
                touchTooltipData: LineTouchTooltipData(
                  getTooltipColor: (_) => AppTheme.secondary,
                  getTooltipItems: (spots) => spots.map((s) => LineTooltipItem(
                    '${s.y.toInt()} $unit',
                    const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12),
                  )).toList(),
                ),
              ),
            )),
          ),
          const SizedBox(height: 12),
          Text('Dernière mesure : il y a 5 minutes', style: TextStyle(fontSize: 11, color: AppTheme.muted)),
        ],
      ),
    );
  }

  Widget _buildMiniCard(String label, String value, String unit, Color statusColor, String status) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500,
              color: AppTheme.muted, letterSpacing: 0.5)),
          RichText(text: TextSpan(children: [
            TextSpan(text: value, style: const TextStyle(
                fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white)),
            if (unit.isNotEmpty) TextSpan(text: ' $unit',
                style: TextStyle(fontSize: 12, color: AppTheme.muted)),
          ])),
          Text(status, style: TextStyle(fontSize: 11, color: statusColor)),
        ],
      ),
    );
  }

  Widget _buildHistoriqueItem(IconData icon, Color iconColor, String title, String subtitle, String value) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.card.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(children: [
        Container(
          width: 40, height: 40,
          decoration: BoxDecoration(color: AppTheme.secondary, shape: BoxShape.circle),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.white)),
          const SizedBox(height: 2),
          Text(subtitle, style: TextStyle(fontSize: 12, color: AppTheme.muted)),
        ])),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
      ]),
    );
  }

  void _showSaisieManuelle(BuildContext context) {
    final Map<String, TextEditingController> controllers = {
      'FC': TextEditingController(),
      'SpO2': TextEditingController(),
      'Tension': TextEditingController(),
      'Température': TextEditingController(),
    };
    final Map<String, String> units = {'FC': 'bpm', 'SpO2': '%', 'Tension': 'mmHg', 'Température': '°C'};

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          bool saving = false;
          return Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 24, right: 24, top: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Nouvelle Mesure',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white)),
                const SizedBox(height: 16),
                ...controllers.entries.map((entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppTheme.secondary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TextField(
                      controller: entry.value,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                      decoration: InputDecoration(
                        labelText: entry.key,
                        suffixText: units[entry.key],
                        labelStyle: TextStyle(color: AppTheme.muted, fontSize: 13),
                        suffixStyle: TextStyle(color: AppTheme.muted),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                  ),
                )),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: saving ? null : () async {
                      setModalState(() => saving = true);
                      try {
                        for (final entry in controllers.entries) {
                          final val = double.tryParse(entry.value.text);
                          if (val != null) {
                            await SuiviService.sauvegarderConstante(
                              type: entry.key, valeur: val, unite: units[entry.key]!,
                            );
                          }
                        }
                        if (context.mounted) Navigator.pop(context);
                      } catch (e) {
                        setModalState(() => saving = false);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: AppTheme.primaryForeground,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    ),
                    child: saving
                        ? const SizedBox(height: 20, width: 20,
                            child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2))
                        : const Text('Enregistrer', style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }
}