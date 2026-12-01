import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/app_state.dart';
import '../../data/models.dart';
import 'admin_web.dart'; // 👈 Assure-toi que c'est le bon nom de fichier

class AdminAccounts extends StatefulWidget {
  const AdminAccounts({super.key});
  @override
  State<AdminAccounts> createState() => _AdminAccountsState();
}

class _AdminAccountsState extends State<AdminAccounts> {
  Role? _filter;
  String _search = '';
  
  // Variables de pagination
  int _currentPage = 1;
  int _itemsPerPage = 10;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final query = _search.trim().toLowerCase();

    // 1. Filtrage
    final allFiltered = s.users.where((u) {
      final matchesRole = _filter == null || u.role == _filter;
      final matchesSearch = query.isEmpty ||
          u.name.toLowerCase().contains(query) ||
          u.email.toLowerCase().contains(query) ||
          s.className(u.classId).toLowerCase().contains(query);
      return matchesRole && matchesSearch;
    }).toList();

    // 2. Calcul de la pagination
    final totalItems = allFiltered.length;
    
    // 👇 SÉCURITÉ : On s'assure que totalPages n'est jamais 0 pour les calculs
    final totalPages = totalItems == 0 ? 1 : (totalItems / _itemsPerPage).ceil();
    
    // Sécurité si la page actuelle dépasse le total après un filtre
    if (_currentPage > totalPages) {
      _currentPage = totalPages;
    }

    final startIndex = (_currentPage - 1) * _itemsPerPage;
    // 👇 SÉCURITÉ : On s'assure que endIndex ne dépasse pas totalItems
    final endIndex = (startIndex + _itemsPerPage).clamp(0, totalItems);
    
    // 3. Sélection des éléments de la page actuelle (avec sécurité)
    final currentList = totalItems == 0 
        ? <AppUser>[] 
        : allFiltered.sublist(startIndex, endIndex);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête
          Row(
            children: [
              const Text(
                'Gestion des comptes',
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: WebColors.ink),
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: () => showDialog(
                  context: context,
                  builder: (_) => const CreateAccountModal(),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: WebColors.ink,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.add_circle,
                    size: 18, color: WebColors.sky),
                label: const Text('Nouveau compte'),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Recherche + filtres
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: WebColors.line),
            ),
            child: Column(
              children: [
                TextField(
                  onChanged: (v) => setState(() {
                    _search = v;
                    _currentPage = 1;
                  }),
                  decoration: InputDecoration(
                    hintText: 'Rechercher un nom, un email ou une classe...',
                    prefixIcon:
                        const Icon(Icons.search, color: WebColors.muted),
                    filled: true,
                    fillColor: WebColors.bg,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _FilterChip(
                      label: 'Tous',
                      selected: _filter == null,
                      onTap: () => setState(() {
                        _filter = null;
                        _currentPage = 1;
                      }),
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Étudiant',
                      selected: _filter == Role.student,
                      onTap: () => setState(() {
                        _filter = Role.student;
                        _currentPage = 1;
                      }),
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Enseignant',
                      selected: _filter == Role.teacher,
                      onTap: () => setState(() {
                        _filter = Role.teacher;
                        _currentPage = 1;
                      }),
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Administrateur',
                      selected: _filter == Role.admin,
                      onTap: () => setState(() {
                        _filter = Role.admin;
                        _currentPage = 1;
                      }),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Tableau
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: WebColors.line),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                Container(
                  color: WebColors.skySoft,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  child: const Row(
                    children: [
                      Expanded(flex: 3, child: _Th('UTILISATEUR')),
                      Expanded(flex: 3, child: _Th('EMAIL')),
                      Expanded(flex: 2, child: _Th('RÔLE')),
                      Expanded(flex: 2, child: _Th('CLASSE')),
                      Expanded(flex: 2, child: _Th('STATUT')),
                      SizedBox(width: 60),
                    ],
                  ),
                ),
                
                // Corps du tableau
                if (currentList.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(
                      child: Text('Aucun compte trouvé',
                          style: TextStyle(
                              color: WebColors.muted, fontSize: 16)),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: currentList.length,
                    separatorBuilder: (_, __) =>
                        const Divider(height: 1, color: WebColors.line),
                    itemBuilder: (context, index) {
                      final u = currentList[index];
                      return _AccountRow(user: u);
                    },
                  ),

                // ─── BARRE DE PAGINATION (SÉCURISÉE) ───
                // 👇 On l'affiche UNIQUEMENT s'il y a des éléments
                if (totalItems > 0)
                  _PaginationBar(
                    currentPage: _currentPage,
                    totalPages: totalPages,
                    itemsPerPage: _itemsPerPage,
                    totalItems: totalItems,
                    startIndex: startIndex,
                    endIndex: endIndex,
                    onPageChanged: (page) => setState(() => _currentPage = page),
                    onItemsPerPageChanged: (val) => setState(() {
                      _itemsPerPage = val;
                      _currentPage = 1;
                    }),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── LIGNE DU TABLEAU ─────────────────────────
class _AccountRow extends StatelessWidget {
  final AppUser user;
  const _AccountRow({required this.user});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();

    Color roleColor;
    switch (user.role) {
      case Role.admin:
        roleColor = const Color(0xFF8B5CF6);
        break;
      case Role.teacher:
        roleColor = const Color(0xFF10B981);
        break;
      case Role.student:
        roleColor = WebColors.skyDark;
        break;
    }

    // 👇 LOGIQUE DE RECHERCHE DU NOM DE LA CLASSE (identique au modal)
    String displayClassName = '';
    if (user.role == Role.student) {
      if (user.classId != null) {
        // On cherche si user.classId correspond à un ID ou à un nom dans la liste des classes
        final foundClass = s.classes.where((c) => c.id == user.classId || c.name == user.classId).firstOrNull;
        displayClassName = foundClass?.name ?? user.classId!;
      } else {
        displayClassName = 'Non assigné';
      }
    }

    return InkWell(
      onTap: () => showDialog(
        context: context,
        builder: (_) => AccountDetailModal(user: user),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: roleColor.withValues(alpha: 0.15),
                    child: Text(
                      user.initials,
                      style: TextStyle(
                          color: roleColor,
                          fontWeight: FontWeight.w800,
                          fontSize: 14),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      user.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 14),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 3,
              child: Text(
                user.email,
                style: const TextStyle(color: WebColors.muted, fontSize: 13),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Expanded(
              flex: 2,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: roleColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    user.role.label,
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: roleColor),
                  ),
                ),
              ),
            ),
            // 👇 Affichage de la classe corrigée
            Expanded(
              flex: 2,
              child: Text(
                displayClassName,
                style: const TextStyle(fontSize: 13),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Expanded(
              flex: 2,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Switch(
                  value: user.active,
                  onChanged: (_) => s.toggleActive(user),
                  activeColor: WebColors.skyDark,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ),
            // Actions
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (user.role == Role.student)
                  IconButton(
                    tooltip: 'Changer de classe',
                    onPressed: () => _showChangeClassModal(context, user, s),
                    icon: const Icon(Icons.edit, size: 16, color: WebColors.muted),
                  ),
                IconButton(
                  tooltip: 'Voir détails',
                  onPressed: () => showDialog(
                    context: context,
                    builder: (_) => AccountDetailModal(user: user),
                  ),
                  icon: const Icon(Icons.arrow_forward_ios,
                      size: 16, color: WebColors.muted),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Modal pour changer la classe
  void _showChangeClassModal(BuildContext context, AppUser student, AppState s) {
    String? currentClassId;
    if (student.classId != null) {
      final match = s.classes.where((c) => c.name == student.classId || c.id == student.classId).firstOrNull;
      currentClassId = match?.id;
    }
    
    String? selectedClass = currentClassId;
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
                        decoration: BoxDecoration(color: WebColors.skySoft, borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.school, color: WebColors.skyDark),
                      ),
                      const SizedBox(width: 12),
                      const Text('Changer de classe', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                      const Spacer(),
                      IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text('Étudiant : ${student.name}', style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 16),
                  
                  DropdownButtonFormField<String>(
                    value: selectedClass, 
                    decoration: InputDecoration(
                      labelText: 'Nouvelle classe',
                      filled: true,
                      fillColor: WebColors.bg,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                    items: s.classes.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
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
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Annuler'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: isLoading || selectedClass == null ? null : () async {
                            setModalState(() => isLoading = true);
                            final err = await context.read<AppState>().updateStudentClass(student.id, selectedClass!);
                            
                            if (!context.mounted) return;
                            Navigator.pop(ctx);
                            if (err != null) {
                              toast(context, 'Erreur : $err');
                            } else {
                              toast(context, 'Classe mise à jour avec succès.');
                            }
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: WebColors.ink,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: isLoading
                              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                              : const Text('Enregistrer'),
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
}
// ───────────────────────── WIDGET PAGINATION ─────────────────────────
class _PaginationBar extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final int itemsPerPage;
  final int totalItems;
  final int startIndex;
  final int endIndex;
  final Function(int) onPageChanged;
  final Function(int) onItemsPerPageChanged;

  const _PaginationBar({
    required this.currentPage,
    required this.totalPages,
    required this.itemsPerPage,
    required this.totalItems,
    required this.startIndex,
    required this.endIndex,
    required this.onPageChanged,
    required this.onItemsPerPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    // 👇 SÉCURITÉ : Si totalPages est 0 ou 1, on affiche juste le compteur
    if (totalPages <= 1) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: WebColors.line)),
        ),
        child: Row(
          children: [
            Text(
              'Affichage de ${startIndex + 1} à $endIndex sur $totalItems',
              style: const TextStyle(color: WebColors.muted, fontSize: 13),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: WebColors.line)),
      ),
      child: Row(
        children: [
          // Compteur
          Text(
            'Affichage de ${startIndex + 1} à $endIndex sur $totalItems',
            style: const TextStyle(color: WebColors.muted, fontSize: 13),
          ),
          const Spacer(),
          
          // Sélecteur d'éléments par page
          Row(
            children: [
              const Text('Lignes : ', style: TextStyle(fontSize: 13, color: WebColors.muted)),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: WebColors.bg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: WebColors.line),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value: itemsPerPage,
                    icon: const Icon(Icons.arrow_drop_down, size: 20),
                    style: const TextStyle(fontSize: 13, color: WebColors.ink, fontWeight: FontWeight.w600),
                    items: const [5, 10, 20, 50].map((e) => DropdownMenuItem(value: e, child: Text('$e'))).toList(),
                    onChanged: (v) => v != null ? onItemsPerPageChanged(v) : null,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 24),

          // Boutons Précédent / Suivant
          IconButton(
            onPressed: currentPage > 1 ? () => onPageChanged(currentPage - 1) : null,
            icon: const Icon(Icons.chevron_left),
            color: WebColors.ink,
            disabledColor: WebColors.muted.withValues(alpha: 0.5),
          ),
          
          // Numéros de page
          ...List.generate(totalPages, (index) {
            final pageNum = index + 1;
            if (pageNum == 1 || pageNum == totalPages || (pageNum >= currentPage - 2 && pageNum <= currentPage + 2)) {
              final isSelected = pageNum == currentPage;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: InkWell(
                  onTap: () => onPageChanged(pageNum),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected ? WebColors.ink : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '$pageNum',
                      style: TextStyle(
                        color: isSelected ? Colors.white : WebColors.ink,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              );
            } else if (pageNum == currentPage - 3 || pageNum == currentPage + 3) {
              return const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Text('...', style: TextStyle(color: WebColors.muted)),
              );
            }
            return const SizedBox.shrink();
          }),

          IconButton(
            onPressed: currentPage < totalPages ? () => onPageChanged(currentPage + 1) : null,
            icon: const Icon(Icons.chevron_right),
            color: WebColors.ink,
            disabledColor: WebColors.muted.withValues(alpha: 0.5),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── COMPOSANTS UTILITAIRES ─────────────────────────
class _Th extends StatelessWidget {
  final String t;
  const _Th(this.t);
  @override
  Widget build(BuildContext context) => Text(
        t,
        style: const TextStyle(
            fontSize: 11,
            letterSpacing: 1,
            fontWeight: FontWeight.w700,
            color: WebColors.muted),
      );
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? WebColors.ink : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: selected ? WebColors.ink : WebColors.line),
        ),
        child: Text(
          label,
          style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : WebColors.ink),
        ),
      ),
    );
  }
}