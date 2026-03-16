import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/theme/app_theme.dart';

class ProfilScreen extends StatelessWidget {
  const ProfilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final email = user?.email ?? 'Utilisateur';
    final name = email.split('@')[0];

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Profil',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: Colors.white)),
              const SizedBox(height: 24),

              // Avatar + infos
              Center(
                child: Column(
                  children: [
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 44,
                          backgroundColor: AppTheme.secondary,
                          child: Text(
                            name[0].toUpperCase(),
                            style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: AppTheme.primary),
                          ),
                        ),
                        Positioned(
                          bottom: 2, right: 2,
                          child: Container(
                            width: 20, height: 20,
                            decoration: BoxDecoration(
                              color: AppTheme.primary,
                              shape: BoxShape.circle,
                              border: Border.all(color: AppTheme.background, width: 2),
                            ),
                            child: const Icon(Icons.edit, size: 10, color: Colors.black),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white)),
                    const SizedBox(height: 4),
                    Text(email, style: TextStyle(fontSize: 13, color: AppTheme.muted)),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppTheme.success.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppTheme.success.withOpacity(0.3)),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.verified, color: AppTheme.success, size: 12),
                        const SizedBox(width: 4),
                        Text('Compte vérifié', style: TextStyle(fontSize: 11, color: AppTheme.success, fontWeight: FontWeight.w500)),
                      ]),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Dossier médical
              _buildSection('Dossier Médical', [
                _buildInfoRow(Icons.person_outline, 'Âge', '19 ans'),
                _buildInfoRow(Icons.height, 'Taille', '175 cm'),
                _buildInfoRow(Icons.monitor_weight_outlined, 'Poids', '70 kg'),
                _buildInfoRow(Icons.bloodtype_outlined, 'Groupe sanguin', 'A+'),
                _buildInfoRow(Icons.calculate_outlined, 'IMC', '22.9 — Normal'),
              ]),
              const SizedBox(height: 16),

              // Allergies
              _buildSection('Allergies', [
                _buildTagRow(['Pénicilline', 'Arachides']),
              ]),
              const SizedBox(height: 16),

              // Médicaments
              _buildSection('Médicaments en cours', [
                _buildMedRow('Vitamine D3', '1000 UI / jour'),
                _buildMedRow('Magnésium', '300 mg / soir'),
              ]),
              const SizedBox(height: 16),

              // Paramètres
              _buildSection('Paramètres', [
                _buildSettingRow(Icons.notifications_outlined, 'Notifications', true),
                _buildSettingRow(Icons.dark_mode_outlined, 'Mode sombre', true),
                _buildSettingRow(Icons.lock_outlined, 'Données chiffrées', true),
              ]),
              const SizedBox(height: 16),

              // Confidentialité
              _buildSection('Confidentialité & LPRPDE', [
                _buildLinkRow(Icons.download_outlined, 'Exporter mes données'),
                _buildLinkRow(Icons.delete_outline, 'Supprimer mon compte', color: AppTheme.urgent),
              ]),
              const SizedBox(height: 24),

              // Déconnexion
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => FirebaseAuth.instance.signOut(),
                  icon: const Icon(Icons.logout, size: 16),
                  label: const Text('Se déconnecter'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.muted,
                    side: BorderSide(color: Colors.white.withOpacity(0.1)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> items) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
              color: AppTheme.muted, letterSpacing: 0.8)),
          const SizedBox(height: 14),
          ...items,
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(children: [
        Icon(icon, color: AppTheme.muted, size: 16),
        const SizedBox(width: 10),
        Text(label, style: TextStyle(fontSize: 13, color: AppTheme.muted)),
        const Spacer(),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.white)),
      ]),
    );
  }

  Widget _buildTagRow(List<String> tags) {
    return Wrap(
      spacing: 8, runSpacing: 8,
      children: tags.map((tag) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AppTheme.warning.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.warning.withOpacity(0.3)),
        ),
        child: Text(tag, style: TextStyle(fontSize: 12, color: AppTheme.warning, fontWeight: FontWeight.w500)),
      )).toList(),
    );
  }

  Widget _buildMedRow(String nom, String posologie) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(children: [
        Container(width: 6, height: 6,
          decoration: BoxDecoration(color: AppTheme.primary, shape: BoxShape.circle)),
        const SizedBox(width: 10),
        Expanded(child: Text(nom, style: const TextStyle(fontSize: 13, color: Colors.white))),
        Text(posologie, style: TextStyle(fontSize: 12, color: AppTheme.muted)),
      ]),
    );
  }

  Widget _buildSettingRow(IconData icon, String label, bool value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(children: [
        Icon(icon, color: AppTheme.muted, size: 16),
        const SizedBox(width: 10),
        Expanded(child: Text(label, style: const TextStyle(fontSize: 13, color: Colors.white))),
        Container(
          width: 36, height: 20,
          decoration: BoxDecoration(
            color: value ? AppTheme.primary.withOpacity(0.3) : AppTheme.secondary,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: value ? AppTheme.primary.withOpacity(0.5) : Colors.white.withOpacity(0.1)),
          ),
          child: Align(
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 16, height: 16, margin: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: value ? AppTheme.primary : AppTheme.muted,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _buildLinkRow(IconData icon, String label, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(children: [
        Icon(icon, color: color ?? AppTheme.muted, size: 16),
        const SizedBox(width: 10),
        Text(label, style: TextStyle(fontSize: 13, color: color ?? Colors.white)),
        const Spacer(),
        Icon(Icons.arrow_forward_ios, color: AppTheme.muted, size: 12),
      ]),
    );
  }
}