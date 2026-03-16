// import 'package:flutter/material.dart';
// import '../../core/theme/app_theme.dart';
// import 'analyse_service.dart';

// class AnalyseScreen extends StatefulWidget {
//   const AnalyseScreen({super.key});

//   @override
//   State<AnalyseScreen> createState() => _AnalyseScreenState();
// }

// class _AnalyseScreenState extends State<AnalyseScreen> {
//   final TextEditingController _controller = TextEditingController();
//   final List<String> _allTags = [
//     'Fièvre', 'Toux', 'Fatigue', 'Maux de tête',
//     'Nausées', 'Douleurs', 'Essoufflement', 'Vertiges',
//   ];
//   final List<String> _selectedTags = [];
//   bool _loading = false;
//   Map<String, dynamic>? _resultat;
//   String? _error;

//   Future<void> _analyser() async {
//     if (_controller.text.isEmpty && _selectedTags.isEmpty) {
//       setState(() => _error = 'Décrivez vos symptômes ou sélectionnez des tags');
//       return;
//     }
//     setState(() { _loading = true; _error = null; _resultat = null; });
//     try {
//       final result = await AnalyseService.analyserSymptomes(
//         symptomes: _controller.text,
//         tags: _selectedTags,
//       );
//       setState(() => _resultat = result);
//     } catch (e) {
//       setState(() => _error = 'Erreur de connexion au serveur');
//     } finally {
//       setState(() => _loading = false);
//     }
//   }

//   Color _getNiveauColor(String niveau) {
//     switch (niveau) {
//       case 'Urgent': return AppTheme.urgent;
//       case 'Surveillance': return AppTheme.warning;
//       case 'Appel 15': return AppTheme.urgent;
//       default: return AppTheme.success;
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppTheme.background,
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Header
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   const Text(
//                     'Assistance IA',
//                     style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: Colors.white),
//                   ),
//                   Container(
//                     width: 40, height: 40,
//                     decoration: BoxDecoration(
//                       color: AppTheme.primary.withOpacity(0.1),
//                       shape: BoxShape.circle,
//                       border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
//                     ),
//                     child: const Icon(Icons.auto_awesome, color: AppTheme.primary, size: 20),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 24),

//               // Carte principale
//               Container(
//                 padding: const EdgeInsets.all(20),
//                 decoration: BoxDecoration(
//                   color: AppTheme.card,
//                   borderRadius: BorderRadius.circular(16),
//                   border: Border.all(color: AppTheme.primary.withOpacity(0.2)),
//                 ),
//                 child: Column(
//                   children: [
//                     Container(
//                       width: 56, height: 56,
//                       decoration: BoxDecoration(
//                         color: AppTheme.primary.withOpacity(0.1),
//                         shape: BoxShape.circle,
//                         border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
//                       ),
//                       child: const Icon(Icons.auto_awesome, color: AppTheme.primary, size: 28),
//                     ),
//                     const SizedBox(height: 12),
//                     const Text(
//                       'Analyse de Symptômes',
//                       style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.white),
//                     ),
//                     const SizedBox(height: 6),
//                     Text(
//                       'Décrivez ce que vous ressentez pour une orientation médicale personnalisée.',
//                       textAlign: TextAlign.center,
//                       style: TextStyle(fontSize: 13, color: AppTheme.muted, height: 1.5),
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 20),

//               // Champ texte
//               Container(
//                 decoration: BoxDecoration(
//                   color: AppTheme.card,
//                   borderRadius: BorderRadius.circular(16),
//                   border: Border.all(color: Colors.white.withOpacity(0.05)),
//                 ),
//                 child: TextField(
//                   controller: _controller,
//                   maxLines: 4,
//                   style: const TextStyle(color: Colors.white, fontSize: 14),
//                   decoration: InputDecoration(
//                     hintText: 'Ex : j\'ai mal à la tête depuis ce matin...',
//                     hintStyle: TextStyle(color: AppTheme.muted, fontSize: 14),
//                     border: InputBorder.none,
//                     contentPadding: const EdgeInsets.all(16),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 16),

//               // Tags
//               Text('Symptômes fréquents',
//                 style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.muted, letterSpacing: 0.5)),
//               const SizedBox(height: 10),
//               Wrap(
//                 spacing: 8, runSpacing: 8,
//                 children: _allTags.map((tag) {
//                   final selected = _selectedTags.contains(tag);
//                   return GestureDetector(
//                     onTap: () => setState(() {
//                       selected ? _selectedTags.remove(tag) : _selectedTags.add(tag);
//                     }),
//                     child: AnimatedContainer(
//                       duration: const Duration(milliseconds: 200),
//                       padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
//                       decoration: BoxDecoration(
//                         color: selected ? AppTheme.primary.withOpacity(0.15) : AppTheme.secondary,
//                         borderRadius: BorderRadius.circular(30),
//                         border: Border.all(
//                           color: selected ? AppTheme.primary.withOpacity(0.5) : Colors.white.withOpacity(0.05),
//                         ),
//                       ),
//                       child: Text(tag, style: TextStyle(
//                         fontSize: 13, fontWeight: FontWeight.w500,
//                         color: selected ? AppTheme.primary : AppTheme.muted,
//                       )),
//                     ),
//                   );
//                 }).toList(),
//               ),
//               const SizedBox(height: 20),

//               // Erreur
//               if (_error != null)
//                 Container(
//                   margin: const EdgeInsets.only(bottom: 16),
//                   padding: const EdgeInsets.all(12),
//                   decoration: BoxDecoration(
//                     color: AppTheme.urgent.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(12),
//                     border: Border.all(color: AppTheme.urgent.withOpacity(0.3)),
//                   ),
//                   child: Row(children: [
//                     Icon(Icons.error_outline, color: AppTheme.urgent, size: 16),
//                     const SizedBox(width: 8),
//                     Expanded(child: Text(_error!, style: TextStyle(fontSize: 13, color: AppTheme.urgent))),
//                   ]),
//                 ),

//               // Bouton analyser
//               SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton(
//                   onPressed: _loading ? null : _analyser,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: AppTheme.primary,
//                     foregroundColor: AppTheme.primaryForeground,
//                     padding: const EdgeInsets.symmetric(vertical: 16),
//                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
//                     elevation: 0,
//                   ),
//                   child: _loading
//                       ? const SizedBox(height: 20, width: 20,
//                           child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2))
//                       : const Text('Analyser mes symptômes',
//                           style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
//                 ),
//               ),
//               const SizedBox(height: 20),

//               // Résultat
//               if (_resultat != null) _buildResultCard(_resultat!),

//               // Disclaimer
//               const SizedBox(height: 16),
//               Container(
//                 padding: const EdgeInsets.all(14),
//                 decoration: BoxDecoration(
//                   color: AppTheme.card,
//                   borderRadius: BorderRadius.circular(12),
//                   border: Border.all(color: Colors.white.withOpacity(0.05)),
//                 ),
//                 child: Row(children: [
//                   Icon(Icons.info_outline, color: AppTheme.muted, size: 16),
//                   const SizedBox(width: 8),
//                   Expanded(child: Text(
//                     'Cet outil ne remplace pas un avis médical professionnel.',
//                     style: TextStyle(fontSize: 12, color: AppTheme.muted),
//                   )),
//                 ]),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildResultCard(Map<String, dynamic> result) {
//     final niveau = result['niveau'] ?? 'Bénin';
//     final niveauColor = _getNiveauColor(niveau);
//     final recommandations = result['recommandations'] as List<dynamic>? ?? [];

//     return Container(
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         color: AppTheme.card,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: niveauColor.withOpacity(0.3)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                 decoration: BoxDecoration(
//                   color: niveauColor.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: Row(children: [
//                   Icon(Icons.circle, color: niveauColor, size: 8),
//                   const SizedBox(width: 6),
//                   Text(niveau, style: TextStyle(color: niveauColor, fontWeight: FontWeight.w600, fontSize: 13)),
//                 ]),
//               ),
//               if (result['specialiste'] != null)
//                 Text(result['specialiste'], style: TextStyle(fontSize: 12, color: AppTheme.primary)),
//             ],
//           ),
//           const SizedBox(height: 14),
//           Text(result['diagnostic'] ?? '',
//             style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white)),
//           const SizedBox(height: 8),
//           Text(result['description'] ?? '',
//             style: TextStyle(fontSize: 13, color: AppTheme.muted, height: 1.5)),
//           if (recommandations.isNotEmpty) ...[
//             const SizedBox(height: 16),
//             Text('Recommandations',
//               style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.muted, letterSpacing: 0.5)),
//             const SizedBox(height: 10),
//             ...recommandations.map((r) => Padding(
//               padding: const EdgeInsets.only(bottom: 8),
//               child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
//                 Icon(Icons.check_circle, color: AppTheme.success, size: 16),
//                 const SizedBox(width: 8),
//                 Expanded(child: Text(r.toString(), style: TextStyle(fontSize: 13, color: AppTheme.muted))),
//               ]),
//             )),
//           ],
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import 'analyse_service.dart';
import '../medecins/medecins_screen.dart';

class AnalyseScreen extends StatefulWidget {
  const AnalyseScreen({super.key});

  @override
  State<AnalyseScreen> createState() => _AnalyseScreenState();
}

class _AnalyseScreenState extends State<AnalyseScreen> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header + tabs
            Container(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              decoration: BoxDecoration(
                color: AppTheme.background.withOpacity(0.9),
                border: Border(bottom: BorderSide(color: Colors.white.withOpacity(0.05))),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Assistance IA',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: Colors.white)),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _buildTab(0, 'Assistant IA'),
                      const SizedBox(width: 24),
                      _buildTab(1, 'Professionnels'),
                    ],
                  ),
                ],
              ),
            ),

            // Contenu
            Expanded(
              child: _tabIndex == 0
                  ? _AssistantIAView()
                  : const MedecinsScreen(embedded: true),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTab(int index, String label) {
    final isActive = _tabIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _tabIndex = index),
      child: Column(
        children: [
          Text(label, style: TextStyle(
            fontSize: 14,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
            color: isActive ? AppTheme.primary : AppTheme.muted,
          )),
          const SizedBox(height: 10),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 2,
            width: isActive ? 60 : 0,
            decoration: BoxDecoration(
              color: AppTheme.primary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}

class _AssistantIAView extends StatefulWidget {
  @override
  State<_AssistantIAView> createState() => _AssistantIAViewState();
}

class _AssistantIAViewState extends State<_AssistantIAView> {
  final TextEditingController _controller = TextEditingController();
  final List<String> _allTags = [
    'Fièvre', 'Toux', 'Fatigue', 'Maux de tête',
    'Nausées', 'Douleurs', 'Essoufflement', 'Vertiges',
  ];
  final List<String> _selectedTags = [];
  bool _loading = false;
  Map<String, dynamic>? _resultat;
  String? _error;

  Future<void> _analyser() async {
    if (_controller.text.isEmpty && _selectedTags.isEmpty) {
      setState(() => _error = 'Décrivez vos symptômes ou sélectionnez des tags');
      return;
    }
    setState(() { _loading = true; _error = null; _resultat = null; });
    try {
      final result = await AnalyseService.analyserSymptomes(
        symptomes: _controller.text,
        tags: _selectedTags,
      );
      setState(() => _resultat = result);
    } catch (e) {
      setState(() => _error = 'Erreur de connexion au serveur');
    } finally {
      setState(() => _loading = false);
    }
  }

  Color _getNiveauColor(String niveau) {
    switch (niveau) {
      case 'Urgent': return AppTheme.urgent;
      case 'Surveillance': return AppTheme.warning;
      case 'Appel 15': return AppTheme.urgent;
      default: return AppTheme.success;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Carte principale
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.primary.withOpacity(0.2)),
            ),
            child: Column(children: [
              Container(
                width: 56, height: 56,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.1),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
                ),
                child: const Icon(Icons.auto_awesome, color: AppTheme.primary, size: 28),
              ),
              const SizedBox(height: 12),
              const Text('Analyse de Symptômes',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.white)),
              const SizedBox(height: 6),
              Text(
                'Décrivez ce que vous ressentez pour une orientation médicale personnalisée.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppTheme.muted, height: 1.5),
              ),
            ]),
          ),
          const SizedBox(height: 20),

          // Champ texte
          Container(
            decoration: BoxDecoration(
              color: AppTheme.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.05)),
            ),
            child: TextField(
              controller: _controller,
              maxLines: 4,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Ex : j\'ai mal à la tête depuis ce matin...',
                hintStyle: TextStyle(color: AppTheme.muted, fontSize: 14),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.all(16),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Tags
          Text('Symptômes fréquents', style: TextStyle(
            fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.muted, letterSpacing: 0.5)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8, runSpacing: 8,
            children: _allTags.map((tag) {
              final selected = _selectedTags.contains(tag);
              return GestureDetector(
                onTap: () => setState(() {
                  selected ? _selectedTags.remove(tag) : _selectedTags.add(tag);
                }),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: selected ? AppTheme.primary.withOpacity(0.15) : AppTheme.secondary,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: selected ? AppTheme.primary.withOpacity(0.5) : Colors.white.withOpacity(0.05),
                    ),
                  ),
                  child: Text(tag, style: TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w500,
                    color: selected ? AppTheme.primary : AppTheme.muted,
                  )),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),

          // Erreur
          if (_error != null)
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.urgent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.urgent.withOpacity(0.3)),
              ),
              child: Row(children: [
                Icon(Icons.error_outline, color: AppTheme.urgent, size: 16),
                const SizedBox(width: 8),
                Expanded(child: Text(_error!, style: TextStyle(fontSize: 13, color: AppTheme.urgent))),
              ]),
            ),

          // Bouton
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _loading ? null : _analyser,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: AppTheme.primaryForeground,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                elevation: 0,
              ),
              child: _loading
                  ? const SizedBox(height: 20, width: 20,
                      child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2))
                  : const Text('Analyser mes symptômes',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            ),
          ),
          const SizedBox(height: 20),

          // Résultat
          if (_resultat != null) _buildResultCard(_resultat!),

          // Disclaimer
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.card,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withOpacity(0.05)),
            ),
            child: Row(children: [
              Icon(Icons.info_outline, color: AppTheme.muted, size: 16),
              const SizedBox(width: 8),
              Expanded(child: Text(
                'Cet outil ne remplace pas un avis médical professionnel.',
                style: TextStyle(fontSize: 12, color: AppTheme.muted),
              )),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard(Map<String, dynamic> result) {
    final niveau = result['niveau'] ?? 'Bénin';
    final niveauColor = _getNiveauColor(niveau);
    final recommandations = result['recommandations'] as List<dynamic>? ?? [];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: niveauColor.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: niveauColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(children: [
                  Icon(Icons.circle, color: niveauColor, size: 8),
                  const SizedBox(width: 6),
                  Text(niveau, style: TextStyle(color: niveauColor, fontWeight: FontWeight.w600, fontSize: 13)),
                ]),
              ),
              if (result['specialiste'] != null)
                Text(result['specialiste'], style: TextStyle(fontSize: 12, color: AppTheme.primary)),
            ],
          ),
          const SizedBox(height: 14),
          Text(result['diagnostic'] ?? '',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white)),
          const SizedBox(height: 8),
          Text(result['description'] ?? '',
            style: TextStyle(fontSize: 13, color: AppTheme.muted, height: 1.5)),
          if (recommandations.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('Recommandations', style: TextStyle(
              fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.muted, letterSpacing: 0.5)),
            const SizedBox(height: 10),
            ...recommandations.map((r) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(Icons.check_circle, color: AppTheme.success, size: 16),
                const SizedBox(width: 8),
                Expanded(child: Text(r.toString(),
                  style: TextStyle(fontSize: 13, color: AppTheme.muted))),
              ]),
            )),
          ],
        ],
      ),
    );
  }
}