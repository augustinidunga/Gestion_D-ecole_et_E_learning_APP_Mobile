import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/app_state.dart';
import '../../data/models.dart';

class AdminAnnouncements extends StatefulWidget {
  const AdminAnnouncements({super.key});
  @override
  State<AdminAnnouncements> createState() => _AdminAnnouncementsState();
}

class _AdminAnnouncementsState extends State<AdminAnnouncements> {
  
  // ═════════════════════════════════════════════════════════════════
  // MODAL : NOUVELLE ANNONCE
  // ═════════════════════════════════════════════════════════════════
  void _showCreateAnnouncementModal() {
    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();
    Role? targetRole; // null = Tout le monde
    bool isLoading = false;
    String? error;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.campaign, color: AppColors.primary),
                      ),
                      const SizedBox(width: 12),
                      const Text('Nouvelle annonce', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                      const Spacer(),
                      IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  
                  // Titre
                  TextField(
                    controller: titleCtrl,
                    decoration: _inputDeco('Titre de l\'annonce', Icons.title, context),
                  ),
                  const SizedBox(height: 12),
                  
                  // Message
                  TextField(
                    controller: bodyCtrl,
                    maxLines: 5,
                    decoration: _inputDeco('Contenu du message...', Icons.description, context),
                  ),
                  const SizedBox(height: 12),
                  
                  // Cible (Dropdown)
                  DropdownButtonFormField<Role?>(
                    value: targetRole,
                    decoration: _inputDeco('Cible de l\'annonce', Icons.group, context),
                    items: [
                      const DropdownMenuItem<Role?>(value: null, child: Text('Tout le monde')),
                      ...Role.values.map((r) => DropdownMenuItem<Role?>(value: r, child: Text('Uniquement les ${r.label}s'))),
                    ],
                    onChanged: (v) => setModalState(() => targetRole = v),
                  ),
                  
                  if (error != null) ...[
                    const SizedBox(height: 12),
                    Text(error!, style: const TextStyle(color: Colors.red, fontSize: 13)),
                  ],
                  
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(ctx),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Annuler'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: isLoading ? null : () {
                            if (titleCtrl.text.trim().isEmpty || bodyCtrl.text.trim().isEmpty) {
                              setModalState(() => error = 'Titre et message sont obligatoires.');
                              return;
                            }
                            setModalState(() { isLoading = true; error = null; });
                            
                            // Appel de ta méthode announce
                            context.read<AppState>().announce(
                              titleCtrl.text.trim(),
                              bodyCtrl.text.trim(),
                              targetRole,
                            );
                            
                            Navigator.pop(ctx);
                            toast(context, 'Annonce publiée avec succès.');
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: isLoading
                              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                              : const Text('Publier'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDeco(String hint, IconData icon, BuildContext context) => InputDecoration(
    hintText: hint,
    prefixIcon: Icon(icon, size: 20, color: Neumo.of(context).textMuted),
    filled: true,
    fillColor: Neumo.of(context).surface,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
    contentPadding: const EdgeInsets.symmetric(vertical: 14),
  );

  // ═════════════════════════════════════════════════════════════════
  // BUILD PRINCIPAL
  // ═════════════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    
    // On filtre uniquement les notifications de type 'annonce'
    // et on les trie de la plus récente à la plus ancienne
    final announcements = s.notifs
        .where((n) => n.type == 'annonce')
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête
          Row(
            children: [
              const Text(
                'Annonces et Communications',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.text),
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: _showCreateAnnouncementModal,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.add_circle, size: 18),
                label: const Text('Nouvelle annonce'),
              ),
            ],
          ),
          const SizedBox(height: 32),

          // Tableau des annonces
          Container(
            decoration: BoxDecoration(
              color: Neumo.of(context).surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                // En-tête
                Container(
                  color: AppColors.primary.withOpacity(0.08),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  child: const Row(
                    children: [
                      Expanded(flex: 3, child: _Th('TITRE')),
                      Expanded(flex: 5, child: _Th('MESSAGE')),
                      Expanded(flex: 2, child: _Th('CIBLE')),
                      Expanded(flex: 2, child: _Th('DATE')),
                    ],
                  ),
                ),
                // Corps
                if (announcements.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(child: Text('Aucune annonce publiée')),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: announcements.length,
                    separatorBuilder: (_, __) => Divider(height: 1, color: AppColors.border),
                    itemBuilder: (context, index) {
                      final a = announcements[index];
                      
                      // Déterminer la cible
                      String targetLabel = 'Tout le monde';
                      if (a.role != null) {
                        targetLabel = 'Les ${a.role!.label}s';
                      } else if (a.classId != null) {
                        targetLabel = 'Classe spécifique';
                      }

                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 3, 
                              child: Row(
                                children: [
                                  Icon(Icons.campaign, size: 18, color: AppColors.primary),
                                  const SizedBox(width: 8),
                                  Expanded(child: Text(a.title, style: const TextStyle(fontWeight: FontWeight.w600))),
                                ],
                              )
                            ),
                            Expanded(
                              flex: 5, 
                              child: Text(
                                a.body, 
                                maxLines: 2, 
                                overflow: TextOverflow.ellipsis, 
                                style: TextStyle(color: Neumo.of(context).textMuted, fontSize: 13)
                              )
                            ),
                            Expanded(
                              flex: 2, 
                              child: Text(targetLabel, style: const TextStyle(fontSize: 13))
                            ),
                            Expanded(
                              flex: 2, 
                              child: Text(
                                '${a.date.day}/${a.date.month}/${a.date.year}',
                                style: TextStyle(color: Neumo.of(context).textMuted, fontSize: 13),
                              )
                            ),
                          ],
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// En-tête de colonne
class _Th extends StatelessWidget {
  final String t;
  const _Th(this.t);
  @override
  Widget build(BuildContext context) => Text(
        t,
        style: TextStyle(fontSize: 11, letterSpacing: 1, fontWeight: FontWeight.w700, color: Neumo.of(context).textMuted),
      );
}