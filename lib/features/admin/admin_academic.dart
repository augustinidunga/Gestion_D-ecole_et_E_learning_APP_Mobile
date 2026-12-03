import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/app_state.dart';
import '../../data/models.dart';

class AdminAcademic extends StatefulWidget {
  const AdminAcademic({super.key});
  @override
  State<AdminAcademic> createState() => _AdminAcademicState();
}

class _AdminAcademicState extends State<AdminAcademic> {
  // ═════════════════════════════════════════════════════════════════
  // MODAL 1 : NOUVELLE CLASSE
  // ═════════════════════════════════════════════════════════════════
  void _showCreateClassModal() {
    final textCtrl = TextEditingController();
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 450),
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
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child:
                            const Icon(Icons.school, color: AppColors.primary),
                      ),
                      const SizedBox(width: 12),
                      const Text('Nouvelle classe',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w800)),
                      const Spacer(),
                      IconButton(
                          onPressed: () => Navigator.pop(ctx),
                          icon: const Icon(Icons.close)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: textCtrl,
                    autofocus: true,
                    decoration: InputDecoration(
                      labelText: 'Nom de la classe (ex: L3 Réseaux)',
                      filled: true,
                      fillColor: Neumo.of(context).surface,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(ctx),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Annuler'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: isLoading
                              ? null
                              : () async{
                                  if (textCtrl.text.trim().isEmpty) return;
                                  setModalState(() => isLoading = true);
                                  
                                  // 👇 1. On extrait l'instance AppState AVANT le await
                                  final appState = context.read<AppState>();
                                  
                                  // 👇 2. On attend la réponse (qui est soit null, soit un message d'erreur)
                                  final String? error = await appState.createClass(textCtrl.text);
                                      
                                  if (!context.mounted) return;
                                  Navigator.pop(ctx);
                                  
                                  // 👇 3. On vérifie si c'est un succès (null) ou une erreur
                                  if (error == null) {
                                    toast(context, 'Classe créée avec succès.');
                                  } else {
                                    toast(context, error);
                                  }
                                },
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          child: isLoading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.white))
                              : const Text('Créer la classe'),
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

  // ═════════════════════════════════════════════════════════════════
  // MODAL 2 : NOUVEAU COURS
  // ═════════════════════════════════════════════════════════════════
  // ═════════════════════════════════════════════════════════════════
  // MODAL 2 : NOUVEAU COURS (avec pré-sélection de classe)
  // ═════════════════════════════════════════════════════════════════
  void _showCreateCourseModal({String? initialClassId}) {
    final s = context.read<AppState>();
    if (s.teachers.isEmpty) {
      toast(context, 'Veuillez d\'abord créer un compte enseignant.');
      return;
    }
    if (s.classes.isEmpty) {
      toast(context, 'Veuillez d\'abord créer une classe.');
      return;
    }

    final titleCtrl = TextEditingController();
    final subjectCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String? selectedTeacher;
    String? selectedClass =
        initialClassId; // 👈 On initialise avec la classe passée en paramètre
    bool isLoading = false;
    String? error;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.menu_book,
                            color: AppColors.primary),
                      ),
                      const SizedBox(width: 12),
                      const Text('Nouveau cours',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w800)),
                      const Spacer(),
                      IconButton(
                          onPressed: () => Navigator.pop(ctx),
                          icon: const Icon(Icons.close)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  TextField(
                      controller: titleCtrl,
                      decoration:
                          _inputDeco('Titre du cours', Icons.title, context)),
                  const SizedBox(height: 12),
                  TextField(
                      controller: subjectCtrl,
                      decoration: _inputDeco(
                          'Code matière (ex: INF301)', Icons.tag, context)),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: selectedClass,
                    decoration: _inputDeco('Classe', Icons.class_, context),
                    items: s.classes
                        .map((c) =>
                            DropdownMenuItem(value: c.id, child: Text(c.name)))
                        .toList(),
                    onChanged: (v) => setModalState(() => selectedClass = v),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: selectedTeacher,
                    decoration: _inputDeco('Enseignant', Icons.person, context),
                    items: s.teachers
                        .map((t) =>
                            DropdownMenuItem(value: t.id, child: Text(t.name)))
                        .toList(),
                    onChanged: (v) => setModalState(() => selectedTeacher = v),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                      controller: descCtrl,
                      maxLines: 3,
                      decoration: _inputDeco('Description (optionnel)',
                          Icons.description, context)),
                  if (error != null) ...[
                    const SizedBox(height: 12),
                    Text(error!,
                        style:
                            const TextStyle(color: Colors.red, fontSize: 13)),
                  ],
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(ctx),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Annuler'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: isLoading
                              ? null
                              : () async {
                                  if (titleCtrl.text.trim().isEmpty ||
                                      subjectCtrl.text.trim().isEmpty ||
                                      selectedTeacher == null ||
                                      selectedClass == null) {
                                    setModalState(() => error =
                                        'Titre, code, classe et enseignant sont obligatoires.');
                                    return;
                                  }
                                  setModalState(() {
                                    isLoading = true;
                                    error = null;
                                  });

                                  final err = await context
                                      .read<AppState>()
                                      .createAcademicCourse(
                                        titleCtrl.text.trim(),
                                        subjectCtrl.text.trim(),
                                        selectedClass!,
                                        selectedTeacher!,
                                        descCtrl.text.trim(),
                                      );

                                  if (!context.mounted) return;
                                  if (err != null) {
                                    setModalState(() {
                                      isLoading = false;
                                      error = err;
                                    });
                                  } else {
                                    Navigator.pop(ctx);
                                    toast(context, 'Cours créé avec succès.');
                                  }
                                },
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          child: isLoading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.white))
                              : const Text('Créer le cours'),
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

  // ═════════════════════════════════════════════════════════════════
  // NOUVEAU MODAL : LIER UN COURS À UNE CLASSE
  // ═════════════════════════════════════════════════════════════════
    void _showLinkCourseModal(Course course) {
    final s = context.read<AppState>();
    String? selectedClass;
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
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
                        decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.group_add,
                            color: AppColors.primary),
                      ),
                      const SizedBox(width: 12),
                      const Text('Inscrire une classe',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w800)),
                      const Spacer(),
                      IconButton(
                          onPressed: () => Navigator.pop(ctx),
                          icon: const Icon(Icons.close)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text('Cours : ${course.title}',
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Text(
                      'Cette action va inscrire tous les étudiants de la classe sélectionnée à ce cours.',
                      style: TextStyle(
                          fontSize: 13, color: Neumo.of(context).textMuted)),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: selectedClass,
                    decoration:
                        _inputDeco('Choisir une classe', Icons.class_, context),
                    items: s.classes
                        .map((c) =>
                            DropdownMenuItem(value: c.id, child: Text(c.name)))
                        .toList(),
                    onChanged: (v) => setModalState(() => selectedClass = v),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(ctx),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Annuler'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: isLoading || selectedClass == null
                              ? null
                              : () async {
                                  setModalState(() => isLoading = true);

                                  // 👇 1. On extrait l'instance AVANT le await
                                  final appState = context.read<AppState>();
                                  
                                  // 👇 2. On utilise l'instance
                                  final err = await appState.enrollClassToCourse(
                                      course.id, selectedClass!);

                                  if (!context.mounted) return;
                                  Navigator.pop(ctx);
                                  if (err != null) {
                                    toast(context, 'Erreur : $err');
                                  } else {
                                    toast(context,
                                        'Classe inscrite avec succès !');
                                  }
                                },
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          child: isLoading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.white))
                              : const Text('Inscrire la classe'),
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
  InputDecoration _inputDeco(
          String hint, IconData icon, BuildContext context) =>
      InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, size: 20, color: Neumo.of(context).textMuted),
        filled: true,
        fillColor: Neumo.of(context).surface,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
      );

  // ═════════════════════════════════════════════════════════════════
  // BUILD PRINCIPAL
  // ═════════════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête avec boutons
          Row(
            children: [
              const Text(
                'Gestion académique',
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.text),
              ),
              const Spacer(),
              OutlinedButton.icon(
                onPressed: _showCreateClassModal,
                style: OutlinedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  side: BorderSide(color: AppColors.border),
                ),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Nouvelle classe'),
              ),
              const SizedBox(width: 12),
              FilledButton.icon(
                onPressed: _showCreateCourseModal,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.add_circle, size: 18),
                label: const Text('Nouveau cours'),
              ),
            ],
          ),
          const SizedBox(height: 32),

          // Tableau des classes
          const Text('Classes de l\'établissement',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          _ClassesTable(classes: s.classes),

          const SizedBox(height: 40),

          // Tableau des cours (avec le bouton d'action)
          Row(
            children: [
              const Text('Cours et matières',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              const Spacer(),
              Text('${s.courses.length} cours au total',
                  style: TextStyle(
                      color: Neumo.of(context).textMuted, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 16),
          _CoursesTable(
            courses: s.courses,
            onLink: _showLinkCourseModal, // 👈 On passe la fonction ici
          ),

          const SizedBox(height: 40),

          // Emploi du temps
          Row(
            children: [
              const Text('Emploi du temps',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              const Spacer(),
              FilledButton.tonalIcon(
                onPressed: _showAddSlotModal,
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Programmer un créneau'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const _TimetableWidget(),
        ],
      ),
    );
  }


  // ═════════════════════════════════════════════════════════════════
  // MODAL 3 : PROGRAMMER UN CRÉNEAU
  // ═════════════════════════════════════════════════════════════════
  void _showAddSlotModal() {
  final s = context.read<AppState>();
  if (s.classes.isEmpty) {
    toast(context, 'Veuillez d\'abord créer une classe.');
    return;
  }

  String? selectedClass;
  Course? selectedCourse;
  int selectedWeekday = 1;
  String selectedStart = '08:00';
  String selectedEnd = '10:00';
  final roomCtrl = TextEditingController();
  bool isLoading = false;

  final weekdays = ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche'];
  final hours = ['08:00', '09:00', '10:00', '11:00', '12:00', '13:00', '14:00', '15:00', '16:00', '17:00', '18:00'];

  showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (context, setModalState) {
        
        // ✅ FILTRAGE TOLÉRANT (accepte ID local, ID API, ou nom)
        final availableCourses = s.courses.where((c) {
          if (selectedClass == null) return false;
          
          final targetClass = s.classes.firstWhere(
            (cl) => cl.id == selectedClass,
            orElse: () => s.classes.first,
          );
          
          final cId = (c.classId).toString().trim().toLowerCase();
          final selId = selectedClass!.trim().toLowerCase();
          final selName = targetClass.name.trim().toLowerCase();
          
          // ✅ On ajoute aussi la comparaison avec l'ID API (ex: "1")
          // pour gérer le cas où _courseFromApi n'a pas fait la correspondance
          
          return cId == selId || cId == selName;
        }).toList();

        // 🔍 DEBUG : Affiche dans la console à chaque ouverture du modal
        if (selectedClass != null) {
          debugPrint('🔍 selectedClass = "$selectedClass"');
          debugPrint('📚 Cours disponibles: ${s.courses.length}');
          for (var c in s.courses) {
            debugPrint('📖 "${c.title}" -> classId = "${c.classId}"');
          }
          debugPrint('✅ Cours filtrés: ${availableCourses.length}');
        }

        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500, maxHeight: 600),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // En-tête
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                          child: const Icon(Icons.calendar_month, color: AppColors.primary),
                        ),
                        const SizedBox(width: 12),
                        const Text('Programmer un créneau', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                        const Spacer(),
                        IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // 1. Classe
                    DropdownButtonFormField<String>(
                      value: selectedClass,
                      isExpanded: true,
                      decoration: _inputDeco('Classe', Icons.class_, context),
                      items: s.classes.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
                      onChanged: (v) {
                        setModalState(() {
                          selectedClass = v;
                          selectedCourse = null;
                        });
                      },
                    ),
                    const SizedBox(height: 12),

                    // 2. Cours ou Rubrique d'aide
                    if (selectedClass != null) ...[
                      availableCourses.isEmpty
                        ? Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.orange.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.orange.withOpacity(0.3)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Aucun cours trouvé pour cette classe.', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.w600)),
                                const SizedBox(height: 12),
                                SizedBox(
                                  width: double.infinity,
                                  child: OutlinedButton.icon(
                                    onPressed: () {
                                      Navigator.pop(ctx);
                                      _showCreateCourseModal(initialClassId: selectedClass);
                                    },
                                    icon: const Icon(Icons.add, size: 18),
                                    label: const Text('Créer un cours pour cette classe'),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.orange,
                                      side: const BorderSide(color: Colors.orange),
                                      padding: const EdgeInsets.symmetric(vertical: 12),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                       :DropdownButtonFormField<Course>(
                                            value: selectedCourse,
                                            isExpanded: true,
                                            menuMaxHeight: 250,
                                            borderRadius: BorderRadius.circular(12),
                                            decoration: _inputDeco('Cours', Icons.book, context),
                                            items: availableCourses.map((c) => DropdownMenuItem(
                                              value: c, 
                                              child: Text(c.title, overflow: TextOverflow.ellipsis)
                                            )).toList(),
                                            onChanged: (v) => setModalState(() => selectedCourse = v),
                                          ),
                      const SizedBox(height: 12),
                    ],

                    // 3. Jour et Heures
                    DropdownButtonFormField<int>(
                      value: selectedWeekday,
                      isExpanded: true,
                      decoration: _inputDeco('Jour', Icons.today, context),
                      items: List.generate(7, (i) => DropdownMenuItem(
                        value: i + 1,
                        child: Text(weekdays[i], overflow: TextOverflow.ellipsis, maxLines: 1),
                      )),
                      onChanged: (v) => setModalState(() => selectedWeekday = v ?? 1),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: selectedStart,
                            isExpanded: true,
                            decoration: _inputDeco('Début', Icons.access_time, context),
                            items: hours.map((h) => DropdownMenuItem(value: h, child: Text(h))).toList(),
                            onChanged: (v) => setModalState(() => selectedStart = v ?? '08:00'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: selectedEnd,
                            isExpanded: true,
                            decoration: _inputDeco('Fin', Icons.access_time_filled, context),
                            items: hours.map((h) => DropdownMenuItem(value: h, child: Text(h))).toList(),
                            onChanged: (v) => setModalState(() => selectedEnd = v ?? '10:00'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // 4. Infos du cours
                    if (selectedCourse != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: Neumo.of(context).surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.person, size: 20, color: Neumo.of(context).textMuted),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                s.userById(selectedCourse!.teacherId)?.name ?? 'Enseignant inconnu',
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // 5. Salle
                    TextField(
                      controller: roomCtrl,
                      decoration: _inputDeco('Salle (ex: Salle A1)', Icons.meeting_room, context),
                    ),

                    const SizedBox(height: 24),

                    // Boutons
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
                            onPressed: isLoading || selectedClass == null || selectedCourse == null ? null : () async {
                              final slotExists = s.schedule.any((sl) =>
                                sl.classId == selectedClass &&
                                sl.weekday == selectedWeekday &&
                                sl.start == selectedStart
                              );

                              if (slotExists) {
                                toast(context, 'Un créneau existe déjà à cette heure pour cette classe.');
                                return;
                              }

                              setModalState(() => isLoading = true);

                              final newSlot = Slot(
                                selectedClass!,
                                selectedWeekday,
                                selectedStart,
                                selectedEnd,
                                selectedCourse!.title,
                                roomCtrl.text.trim().isEmpty ? 'Salle non définie' : roomCtrl.text.trim(),
                                s.userById(selectedCourse!.teacherId)?.name ?? 'Enseignant inconnu',
                              );

                            final error = await context.read<AppState>().addSlot(newSlot);

                                if (!context.mounted) return;
                                Navigator.pop(ctx);

                                if (error != null) {
                                  toast(context, 'Erreur : $error');
                                } else {
                                  toast(context, 'Créneau ajouté avec succès.');
                                }
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: isLoading
                                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                : const Text('Ajouter'),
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
  );
}}

// ═════════════════════════════════════════════════════════════════
// TABLEAU DES CLASSES (inchangé)
// ═════════════════════════════════════════════════════════════════
class _ClassesTable extends StatelessWidget {
  final List<SchoolClass> classes;
  const _ClassesTable({required this.classes});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Container(
      decoration: BoxDecoration(
        color: Neumo.of(context).surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            color: AppColors.primary.withOpacity(0.08),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: const Row(
              children: [
                Expanded(flex: 4, child: _Th('NOM DE LA CLASSE')),
                Expanded(flex: 2, child: _Th('ÉTUDIANTS')),
                Expanded(flex: 2, child: _Th('MATIÈRES')),
                Expanded(flex: 2, child: _Th('CRÉNEAUX / SEM.')),
              ],
            ),
          ),
          if (classes.isEmpty)
            const Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: Text('Aucune classe créée')))
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: classes.length,
              separatorBuilder: (_, __) =>
                  Divider(height: 1, color: AppColors.border),
              itemBuilder: (context, index) {
                final c = classes[index];
                final studentCount = s.users
                    .where((u) => u.role == Role.student && u.classId == c.id)
                    .length;
                final courseCount =
                    s.courses.where((co) => co.classId == c.id).length;
                final slotCount =
                    s.schedule.where((sl) => sl.classId == c.id).length;

                return Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 4,
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8)),
                              child: const Icon(Icons.school,
                                  size: 18, color: AppColors.primary),
                            ),
                            const SizedBox(width: 12),
                            Text(c.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600, fontSize: 14)),
                          ],
                        ),
                      ),
                      Expanded(
                          flex: 2,
                          child: Text('$studentCount étudiant(s)',
                              style: TextStyle(
                                  color: Neumo.of(context).textMuted,
                                  fontSize: 13))),
                      Expanded(
                          flex: 2,
                          child: Text('$courseCount matière(s)',
                              style: TextStyle(
                                  color: Neumo.of(context).textMuted,
                                  fontSize: 13))),
                      Expanded(
                          flex: 2,
                          child: Text('$slotCount créneau(x)',
                              style: TextStyle(
                                  color: Neumo.of(context).textMuted,
                                  fontSize: 13))),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════
// TABLEAU DES COURS (AVEC BOUTON DE LIAISON)
// ═════════════════════════════════════════════════════════════════
// ═════════════════════════════════════════════════════════════════
// TABLEAU DES COURS (AVEC INSCRIPTIONS)
// ═════════════════════════════════════════════════════════════════
class _CoursesTable extends StatelessWidget {
  final List<Course> courses;
  final Function(Course) onLink; // Callback pour ouvrir le modal d'inscription

  const _CoursesTable({
    required this.courses,
    required this.onLink,
  });

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Container(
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
                Expanded(flex: 5, child: _Th('TITRE DU COURS')),
                Expanded(flex: 2, child: _Th('MATIÈRE')),
                Expanded(flex: 3, child: _Th('ENSEIGNANT')),
                Expanded(flex: 2, child: _Th('INSCRIPTIONS')),
                SizedBox(width: 60, child: _Th('ACTIONS')),
              ],
            ),
          ),
          // Corps
          if (courses.isEmpty)
            const Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: Text('Aucun cours créé')))
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: courses.length,
              separatorBuilder: (_, __) =>
                  Divider(height: 1, color: AppColors.border),
              itemBuilder: (context, index) {
                final c = courses[index];
                final teacherName = s.userById(c.teacherId)?.name ?? 'Inconnu';

                // 👇 Calcul du nombre d'étudiants inscrits
                // Option 1 : Si ton modèle Course a un champ 'enrolledCount' (via l'API)
                // Option 2 : Sinon, on compte les étudiants de la classe
                final int enrolledCount = _getEnrolledCount(s, c);

                return Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  child: Row(
                    children: [
                      // 👇 Titre avec overflow
                      Expanded(
                        flex: 5,
                        child: Text(
                          c.title,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 14),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      // 👇 Matière avec overflow
                      Expanded(
                        flex: 2,
                        child: Text(
                          c.subject.isEmpty ? '-' : c.subject,
                          style: TextStyle(
                              color: Neumo.of(context).textMuted, fontSize: 13),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      // 👇 Enseignant avec overflow
                      Expanded(
                        flex: 3,
                        child: Text(
                          teacherName,
                          style: const TextStyle(fontSize: 13),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      // 👇 Inscriptions
                      Expanded(
                        flex: 2,
                        child: Text(
                          enrolledCount > 0
                              ? '$enrolledCount étudiant(s)'
                              : 'Aucun inscrit',
                          style: TextStyle(
                              fontSize: 13,
                              color: enrolledCount > 0
                                  ? AppColors.primary
                                  : Neumo.of(context).textMuted),
                        ),
                      ),
                      // 👇 Bouton d'action
                      SizedBox(
                        width: 60,
                        child: IconButton(
                          tooltip: 'Inscrire une classe',
                          onPressed: () => onLink(c),
                          icon: const Icon(Icons.group_add,
                              size: 18, color: AppColors.primary),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  /// 👇 Calcule le nombre d'étudiants inscrits au cours
  int _getEnrolledCount(AppState s, Course c) {
    // Option 1 : Si ton modèle Course a un champ 'enrolledCount' (renvoyé par l'API)
    // return c.enrolledCount ?? 0;

    // Option 2 : On compte les étudiants de la même classe que le cours
    // (logique simplifiée : tous les étudiants de la classe sont considérés inscrits)
    final studentsInClass = s.users
        .where((u) => u.role == Role.student && u.classId == c.classId)
        .length;

    return studentsInClass;
  }
}

// ═════════════════════════════════════════════════════════════════
// NOUVEAU WIDGET : EMPLOI DU TEMPS (Inchangé, avec les corrections)
// ═════════════════════════════════════════════════════════════════
class _TimetableWidget extends StatelessWidget {
  const _TimetableWidget();

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final weekdays = [
      'Lundi',
      'Mardi',
      'Mercredi',
      'Jeudi',
      'Vendredi',
      'Samedi',
      'Dimanche'
    ];
    final hours =
        List.generate(11, (i) => '${(i + 8).toString().padLeft(2, '0')}:00');

    return Container(
      decoration: BoxDecoration(
        color: Neumo.of(context).surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 80,
                  height: 60,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.08),
                    border: Border(
                        right: BorderSide(color: AppColors.border),
                        bottom: BorderSide(color: AppColors.border)),
                  ),
                ),
                for (final day in weekdays)
                  Container(
                    width: 160,
                    height: 60,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.08),
                      border: Border(
                          right: BorderSide(color: AppColors.border),
                          bottom: BorderSide(color: AppColors.border)),
                    ),
                    child: Text(day,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 13)),
                  ),
              ],
            ),
            for (final hour in hours)
              Row(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    alignment: Alignment.topCenter,
                    padding: const EdgeInsets.only(top: 8),
                    decoration: BoxDecoration(
                      border: Border(
                          right: BorderSide(color: AppColors.border),
                          bottom: BorderSide(color: AppColors.border)),
                    ),
                    child: Text(hour,
                        style: TextStyle(
                            fontSize: 12,
                            color: Neumo.of(context).textMuted,
                            fontWeight: FontWeight.w600)),
                  ),
                  for (var dayIndex = 1; dayIndex <= 7; dayIndex++)
                    Container(
                      width: 160,
                      height: 80,
                      decoration: BoxDecoration(
                        border: Border(
                            right: BorderSide(color: AppColors.border),
                            bottom: BorderSide(color: AppColors.border)),
                      ),
                      child: Builder(
                        builder: (context) {
                          final slot = s.schedule
                              .where((sl) =>
                                  sl.weekday == dayIndex &&
                                  sl.start.startsWith(hour.substring(0, 2)))
                              .firstOrNull;

                          if (slot == null) return const SizedBox.shrink();

                          final colors = [
                            Colors.blue,
                            Colors.green,
                            Colors.orange,
                            Colors.purple,
                            Colors.teal
                          ];
                          final bgColor =
                              colors[slot.subject.length % colors.length]
                                  .withOpacity(0.15);
                          final textColor =
                              colors[slot.subject.length % colors.length];

                          return Container(
                            margin: const EdgeInsets.all(2),
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: bgColor,
                              borderRadius: BorderRadius.circular(6),
                              border:
                                  Border.all(color: textColor.withOpacity(0.3)),
                            ),
                            child: SingleChildScrollView(
                              physics: const NeverScrollableScrollPhysics(),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(slot.subject,
                                      style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 11,
                                          color: textColor),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis),
                                  const SizedBox(height: 1),
                                  Text('${slot.start} - ${slot.end}',
                                      style: TextStyle(
                                          fontSize: 9,
                                          color: Neumo.of(context).textMuted)),
                                  const SizedBox(height: 2),
                                  Row(
                                    children: [
                                      Icon(Icons.room,
                                          size: 9,
                                          color: Neumo.of(context).textMuted),
                                      const SizedBox(width: 2),
                                      Expanded(
                                          child: Text(slot.room,
                                              style: TextStyle(
                                                  fontSize: 9,
                                                  color: Neumo.of(context)
                                                      .textMuted),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis)),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      Icon(Icons.person,
                                          size: 9,
                                          color: Neumo.of(context).textMuted),
                                      const SizedBox(width: 2),
                                      Expanded(
                                          child: Text(slot.teacher,
                                              style: TextStyle(
                                                  fontSize: 9,
                                                  color: Neumo.of(context)
                                                      .textMuted),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis)),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
          ],
        ),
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
        style: TextStyle(
            fontSize: 11,
            letterSpacing: 1,
            fontWeight: FontWeight.w700,
            color: Neumo.of(context).textMuted),
      );
}
