import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/app_state.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final palette = Neumo.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- TITRE (Remplace le GradientHeader) ---
              Text(
                "Vue d'ensemble",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: palette.text,
                ),
              ),
              const SizedBox(height: 20),

              // --- GRILLE DE STATISTIQUES (Cartes Neumo) ---
              Row(
                children: [
                  _buildStatCard(context, 'Étudiants', '${s.students.length}', Icons.school),
                  const SizedBox(width: 16),
                  _buildStatCard(context, 'Enseignants', '${s.teachers.length}', Icons.cast_for_education),
                  const SizedBox(width: 16),
                  _buildStatCard(context, 'Classes', '${s.classes.length}', Icons.class_),
                  const SizedBox(width: 16),
                  _buildStatCard(context, 'Cours', '${s.courses.length}', Icons.menu_book),
                ],
              ),
              const SizedBox(height: 30),

              // --- CONTENU PRINCIPAL (2 colonnes) ---
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // COLONNE GAUCHE (Tableaux)
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionTitle(context, 'Derniers comptes'),
                        _buildNeumoCard(
                          context,
                          child: Column(
                            children: [
                              if (s.users.isEmpty)
                                _emptyState('Aucun compte'),
                              for (final u in s.users.reversed.take(5))
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: CircleAvatar(
                                    backgroundColor: palette.bg,
                                    child: Text(u.initials, style: TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.bold)),
                                  ),
                                  title: Text(u.name, style: TextStyle(fontWeight: FontWeight.w600, color: palette.text)),
                                  subtitle: Text(u.email, style: TextStyle(color: palette.textMuted)),
                                  trailing: Text(u.role.name, style: TextStyle(color: palette.textMuted)),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        _buildSectionTitle(context, 'Derniers cours'),
                        _buildNeumoCard(
                          context,
                          child: Column(
                            children: [
                              if (s.courses.isEmpty)
                                _emptyState('Aucun cours'),
                              for (final k in s.courses.reversed.take(5))
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: Icon(Icons.book, color: AppColors.primary),
                                  title: Text(k.title, style: TextStyle(fontWeight: FontWeight.w600, color: palette.text)),
                                  subtitle: Text(s.userById(k.teacherId)?.name ?? '-', style: TextStyle(color: palette.textMuted)),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 24),
                  
                  // COLONNE DROITE (Finance et Activité)
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionTitle(context, 'Recouvrement des frais'),
                        _buildNeumoCard(
                          context,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(child: Text('Encaissé', style: TextStyle(color: palette.textMuted))),
                                  Text('${(s.totalCollected + s.totalPending == 0 ? 0 : (s.totalCollected / (s.totalCollected + s.totalPending) * 100)).round()} %', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                                ],
                              ),
                              const SizedBox(height: 12),
                              // Barre de progression style Neumo (creusée)
                              Container(
                                height: 12,
                                decoration: BoxDecoration(
                                  color: palette.bg,
                                  borderRadius: BorderRadius.circular(10),
                                  boxShadow: Neumo.inset(context, elevation: 3),
                                ),
                                child: FractionallySizedBox(
                                  alignment: Alignment.centerLeft,
                                  widthFactor: s.totalCollected + s.totalPending == 0 ? 0 : (s.totalCollected / (s.totalCollected + s.totalPending)),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text('Total: ${fmtMoney(s.totalCollected)}', style: TextStyle(fontWeight: FontWeight.w800, color: palette.text)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        _buildSectionTitle(context, 'Activité pédagogique'),
                        _buildNeumoCard(
                          context,
                          child: Column(
                            children: [
                              _buildActivityRow(context, Icons.quiz, 'Quiz créés', '${s.quizzes.length}'),
                              const Divider(height: 20),
                              _buildActivityRow(context, Icons.inbox, 'Soumissions', '${s.attempts.length}'),
                              const Divider(height: 20),
                              _buildActivityRow(context, Icons.grade, 'Notes saisies', '${s.grades.length}'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // WIDGETS NEUMORPHIQUES
  // ==========================================

  // Carte de statistique
  Widget _buildStatCard(BuildContext context, String title, String value, IconData icon) {
    final palette = Neumo.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: palette.bg,
          borderRadius: BorderRadius.circular(20),
          boxShadow: Neumo.raised(context, elevation: 8), // Effet 3D sortant
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(color: palette.textMuted, fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              value,
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: palette.text),
            ),
          ],
        ),
      ),
    );
  }

  // Conteneur principal style Neumo
  Widget _buildNeumoCard(BuildContext context, {required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Neumo.of(context).bg,
        borderRadius: BorderRadius.circular(20),
        boxShadow: Neumo.raised(context, elevation: 8),
      ),
      child: child,
    );
  }

  // Titre de section
  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 10),
      child: Text(
        title,
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Neumo.of(context).text),
      ),
    );
  }

  // Ligne d'activité
  Widget _buildActivityRow(BuildContext context, IconData icon, String label, String value) {
    final palette = Neumo.of(context);
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(width: 12),
        Expanded(child: Text(label, style: TextStyle(color: palette.textMuted))),
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: palette.text)),
      ],
    );
  }

  // État vide
  Widget _emptyState(String message) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Text(message, style: const TextStyle(color: AppColors.textMuted)),
    );
  }
}