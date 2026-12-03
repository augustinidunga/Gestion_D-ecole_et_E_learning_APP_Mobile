import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/app_state.dart';
import '../../data/models.dart';

class AdminQuizzes extends StatefulWidget {
  const AdminQuizzes({super.key});
  @override
  State<AdminQuizzes> createState() => _AdminQuizzesState();
}

class _AdminQuizzesState extends State<AdminQuizzes> {
  void _showCreateQuizModal() {
    final s = context.read<AppState>();
    if (s.courses.isEmpty) {
      toast(context, 'Veuillez d\'abord créer un cours.');
      return;
    }

    String? selectedCourseId;
    final titleCtrl = TextEditingController();
    final daysCtrl = TextEditingController(text: '7');
    // Liste des questions en cours de création (max 1 pour simplifier l'exemple)
    List<Question> questions = []; 
    
    // Variables pour la question en cours
    final qTextCtrl = TextEditingController();
    final opt1Ctrl = TextEditingController();
    final opt2Ctrl = TextEditingController();
    final opt3Ctrl = TextEditingController();
    final opt4Ctrl = TextEditingController();
    int correctIndex = 0;

    bool isLoading = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600, maxHeight: 800),
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Créer un Quiz', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 20),
                    
                    // Choix du cours
                    DropdownButtonFormField<String>(
                      value: selectedCourseId,
                      decoration: const InputDecoration(labelText: 'Cours', border: OutlineInputBorder()),
                      items: s.courses.map((c) => DropdownMenuItem(value: c.id, child: Text(c.title))).toList(),
                      onChanged: (v) => setModalState(() => selectedCourseId = v),
                    ),
                    const SizedBox(height: 12),
                    
                    // Titre et Jours
                    TextField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(labelText: 'Titre du quiz', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: daysCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Échéance (en jours)', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 24),
                    
                    // Section ajout de question
                    const Text('Ajouter une question', style: TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    TextField(
                      controller: qTextCtrl,
                      decoration: const InputDecoration(labelText: 'Intitulé de la question', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: TextField(controller: opt1Ctrl, decoration: const InputDecoration(labelText: 'Option A'))),
                        const SizedBox(width: 8),
                        Radio<int>(value: 0, groupValue: correctIndex, onChanged: (v) => setModalState(() => correctIndex = v!)),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(child: TextField(controller: opt2Ctrl, decoration: const InputDecoration(labelText: 'Option B'))),
                        const SizedBox(width: 8),
                        Radio<int>(value: 1, groupValue: correctIndex, onChanged: (v) => setModalState(() => correctIndex = v!)),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(child: TextField(controller: opt3Ctrl, decoration: const InputDecoration(labelText: 'Option C (optionnel)'))),
                        const SizedBox(width: 8),
                        Radio<int>(value: 2, groupValue: correctIndex, onChanged: (v) => setModalState(() => correctIndex = v!)),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(child: TextField(controller: opt4Ctrl, decoration: const InputDecoration(labelText: 'Option D (optionnel)'))),
                        const SizedBox(width: 8),
                        Radio<int>(value: 3, groupValue: correctIndex, onChanged: (v) => setModalState(() => correctIndex = v!)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () {
                        if (qTextCtrl.text.trim().isEmpty || opt1Ctrl.text.trim().isEmpty || opt2Ctrl.text.trim().isEmpty) {
                          toast(context, 'Remplissez la question et au moins 2 options.');
                          return;
                        }
                        final opts = [opt1Ctrl.text.trim(), opt2Ctrl.text.trim(), opt3Ctrl.text.trim(), opt4Ctrl.text.trim()]
                            .where((e) => e.isNotEmpty).toList();
                        if (correctIndex >= opts.length) {
                          toast(context, 'La bonne réponse est invalide.');
                          return;
                        }
                        setModalState(() {
                          questions.add(Question(
                            text: qTextCtrl.text.trim(),
                            options: opts,
                            correct: correctIndex,
                            choiceIds: null, // Géré par l'API à la création
                          ));
                          qTextCtrl.clear();
                          opt1Ctrl.clear();
                          opt2Ctrl.clear();
                          opt3Ctrl.clear();
                          opt4Ctrl.clear();
                          correctIndex = 0;
                        });
                        toast(context, 'Question ajoutée au quiz.');
                      },
                      icon: const Icon(Icons.add),
                      label: Text('Ajouter la question (${questions.length} ajoutée(s))'),
                    ),
                    const SizedBox(height: 24),
                    
                    // Boutons Annuler / Créer
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('Annuler'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            onPressed: (isLoading || selectedCourseId == null || titleCtrl.text.isEmpty || questions.isEmpty)
                                ? null
                                : () async {
                                    setModalState(() => isLoading = true);
                                    final err = await s.createQuiz(
                                      selectedCourseId!,
                                      titleCtrl.text.trim(),
                                      int.tryParse(daysCtrl.text) ?? 7,
                                      questions,
                                    );
                                    if (!context.mounted) return;
                                    setModalState(() => isLoading = false);
                                    
                                    if (err != null) {
                                      toast(context, err);
                                    } else {
                                      Navigator.pop(ctx);
                                      toast(context, 'Quiz créé avec succès !');
                                    }
                                  },
                            child: isLoading 
                                ? const CircularProgressIndicator(color: Colors.white) 
                                : const Text('Créer le Quiz'),
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Gestion des Quiz',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: _showCreateQuizModal,
                icon: const Icon(Icons.add),
                label: const Text('Créer un Quiz'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          // Tableau listant les quiz (simple pour l'exemple)
          Container(
            decoration: BoxDecoration(
              color: Neumo.of(context).surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: s.myQuizzes.length,
              separatorBuilder: (_, __) => Divider(height: 1, color: AppColors.border),
              itemBuilder: (context, index) {
                final q = s.myQuizzes[index];
                final course = s.courseById(q.courseId);
                return ListTile(
                  title: Text(q.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('Cours : ${course?.title ?? "Inconnu"} • Échéance : ${fmtDate(q.due)}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (c) => AlertDialog(
                          title: const Text('Supprimer ce quiz ?'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Annuler')),
                            FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Supprimer')),
                          ],
                        ),
                      );
                      if (confirm == true && context.mounted) {
                        await s.deleteQuiz(q.id); // Assure-toi que la fonction existe dans app_state.dart
                      }
                    },
                  ),
                );
              },
            ),
          )
        ],
      ),
    );
  }
}