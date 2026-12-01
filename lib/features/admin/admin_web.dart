import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../data/models.dart';
import 'admin_academic.dart';
import 'admin_accounts.dart';
import 'admin_announcements.dart';
import 'admin_finance.dart';

// ───────────────────────── PALETTE ─────────────────────────
class WebColors {
  static const bg = Color(0xFFF3F9FE);
  static const ink = Color(0xFF0F172A);
  static const muted = Color(0xFF64748B);
  static const line = Color(0xFFDCEAF5);
  static const sky = Color(0xFF38BDF8);
  static const skyDark = Color(0xFF0EA5E9);
  static const skySoft = Color(0xFFE0F2FE);
  static const danger = Color(0xFFEF4444);
  static const success = Color(0xFF10B981);
}

// ───────────────────────── LAYOUT PRINCIPAL ─────────────────────────
class AdminWebLayout extends StatefulWidget {
  const AdminWebLayout({super.key});
  @override
  State<AdminWebLayout> createState() => _AdminWebLayoutState();
}

class _AdminWebLayoutState extends State<AdminWebLayout> {
  int _i = 0;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final base = Theme.of(context);
    final pages = <Widget>[
      _Home(onGo: (i) => setState(() => _i = i)),
      const AdminAccounts(),
      const AdminAcademic(),
      const AdminFinance(),
      const AdminAnnouncements(),
    ];
    return Theme(
      data: base.copyWith(scaffoldBackgroundColor: WebColors.bg),
      child: Scaffold(
        backgroundColor: WebColors.bg,
        body: Row(children: [
          _sidebar(s),
          Expanded(
            child: Column(children: [
              _topBar(s),
              Expanded(child: IndexedStack(index: _i, children: pages)),
            ]),
          ),
        ]),
      ),
    );
  }

  // ─── SIDEBAR ───
  Widget _sidebar(AppState s) => Container(
        width: 260,
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(right: BorderSide(color: WebColors.line)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [WebColors.sky, WebColors.skyDark]),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.school_rounded, color: Colors.white),
              ),
              const SizedBox(width: 12),
              const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('EduConnect',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: WebColors.ink)),
                    Text('Admin Panel',
                        style:
                            TextStyle(fontSize: 11, color: WebColors.muted)),
                  ]),
            ]),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                _section('PRINCIPAL'),
                _nav(0, 'Tableau de bord', Icons.grid_view_rounded),
                _section('GESTION'),
                _nav(1, 'Comptes', Icons.people_alt_outlined),
                _nav(2, 'Académique', Icons.account_balance_outlined),
                _nav(3, 'Finances', Icons.payments_outlined),
                _nav(4, 'Annonces', Icons.campaign_outlined),
              ],
            ),
          ),
          const Divider(height: 1, color: WebColors.line),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: WebColors.skySoft,
                child: Text(s.user!.initials,
                    style: const TextStyle(
                        color: WebColors.skyDark,
                        fontWeight: FontWeight.w800,
                        fontSize: 11)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(s.user!.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w600)),
              ),
              IconButton(
                tooltip: 'Déconnexion',
                onPressed: s.logout,
                icon: const Icon(Icons.logout, size: 18),
              ),
            ]),
          ),
        ]),
      );

  Widget _section(String t) => Padding(
        padding: const EdgeInsets.fromLTRB(8, 18, 8, 8),
        child: Text(t,
            style: const TextStyle(
                fontSize: 10.5,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w700,
                color: WebColors.muted)),
      );

  Widget _nav(int i, String label, IconData icon) {
    final sel = _i == i;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: sel ? WebColors.ink : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => setState(() => _i = i),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(children: [
              Icon(icon,
                  size: 18, color: sel ? WebColors.sky : WebColors.muted),
              const SizedBox(width: 12),
              Text(label,
                  style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
                      color: sel ? Colors.white : WebColors.ink)),
            ]),
          ),
        ),
      ),
    );
  }

   // ─── TOP BAR  ───
  Widget _topBar(AppState s) => Container(
        height: 72,
        padding: const EdgeInsets.symmetric(horizontal: 32),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: WebColors.line)),
        ),
        child: Row(children: [
          Container(
            width: 300,
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: WebColors.line),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(children: [
              Icon(Icons.search, size: 18, color: WebColors.muted),
              SizedBox(width: 8),
              Text('Rechercher…',
                  style: TextStyle(color: WebColors.muted, fontSize: 13)),
            ]),
          ),
          
        ]),
      );}
// ───────────────────────── ACCUEIL ─────────────────────────
class _Home extends StatelessWidget {
  final void Function(int) onGo;
  const _Home({required this.onGo});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final stats = s.adminStats();
    final recent = s.users.reversed.take(6).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Hero + résumé
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Vue d'ensemble de l'établissement",
                      style: TextStyle(
                          fontSize: 12,
                          color: WebColors.muted,
                          decoration: TextDecoration.underline)),
                  const SizedBox(height: 18),
                  const Text('Comptes actifs sur la plateforme',
                      style: TextStyle(fontSize: 15)),
                  Text('${stats['totalUsers']}',
                      style: const TextStyle(
                          fontSize: 64,
                          fontWeight: FontWeight.w800,
                          height: 1.1)),
                  const Text('Étudiants, enseignants et administrateurs',
                      style: TextStyle(color: WebColors.muted)),
                ]),
          ),
          Container(
            width: 380,
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: WebColors.line),
              borderRadius: BorderRadius.circular(16),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(children: [
              _sumRow('Étudiants', '${stats['students']}', false),
              _sumRow('Enseignants', '${stats['teachers']}', true),
              _sumRow('Administrateurs', '${stats['admins']}', false),
            ]),
          ),
        ]),
        const SizedBox(height: 28),
        const Divider(color: WebColors.line),
        const SizedBox(height: 20),

        // KPIs CLIQUABLES
        Row(children: [
          _Kpi(
            label: 'COURS PUBLIÉS',
            value: '${stats['courses']}',
            sub: 'depuis l\'API',
            icon: Icons.menu_book_rounded,
            highlight: true,
            onTap: () => showDialog(
              context: context,
              builder: (_) => KpiDetailModal(
                title: 'Cours publiés',
                icon: Icons.menu_book_rounded,
                items: s.courses
                    .map((c) => KpiItem(
                          title: c.title,
                          subtitle: '${c.subject} • ${c.lessons.length} leçons',
                          icon: Icons.play_lesson_rounded,
                        ))
                    .toList(),
              ),
            ),
          ),
          const SizedBox(width: 16),
          _Kpi(
            label: 'QUIZ CRÉÉS',
            value: '${stats['quizzes']}',
            sub: 'démo',
            icon: Icons.quiz_rounded,
            highlight: false,
            onTap: () => showDialog(
              context: context,
              builder: (_) => KpiDetailModal(
                title: 'Quiz créés',
                icon: Icons.quiz_rounded,
                items: s.quizzes
                    .map((q) => KpiItem(
                          title: q.title,
                          subtitle:
                              'Échéance : ${_fmt(q.due)} • ${q.questions.length} questions',
                          icon: Icons.help_outline_rounded,
                        ))
                    .toList(),
              ),
            ),
          ),
          const SizedBox(width: 16),
          _Kpi(
            label: 'SOUMISSIONS',
            value: '${stats['submissions']}',
            sub: 'en attente de correction',
            icon: Icons.inbox_rounded,
            highlight: false,
            onTap: () => showDialog(
              context: context,
              builder: (_) => KpiDetailModal(
                title: 'Soumissions en attente',
                icon: Icons.inbox_rounded,
                items: s.submissions
                    .where((sub) => sub.grade == null)
                    .map((sub) => KpiItem(
                          title:
                              s.userById(sub.studentId)?.name ?? sub.studentId,
                          subtitle: 'Rendu le ${_fmt(sub.date)}',
                          icon: Icons.assignment_rounded,
                        ))
                    .toList(),
              ),
            ),
          ),
          const SizedBox(width: 16),
          _Kpi(
            label: 'NOTES SAISIES',
            value: '${stats['grades']}',
            sub: 'démo',
            icon: Icons.grade_rounded,
            highlight: false,
            onTap: () => showDialog(
              context: context,
              builder: (_) => KpiDetailModal(
                title: 'Notes saisies',
                icon: Icons.grade_rounded,
                items: s.grades
                    .map((g) => KpiItem(
                          title: '${g.label} : ${g.value}/20',
                          subtitle:
                              s.userById(g.studentId)?.name ?? g.studentId,
                          icon: Icons.star_rounded,
                        ))
                    .toList(),
              ),
            ),
          ),
        ]),
        const SizedBox(height: 28),

        // Tableau derniers comptes
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: WebColors.line),
            borderRadius: BorderRadius.circular(16),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(children: [
                const Text('Derniers comptes',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                const Spacer(),
                TextButton(
                    onPressed: () => onGo(1), child: const Text('Voir tout')),
              ]),
            ),
            Container(
              color: WebColors.skySoft,
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: const Row(children: [
                Expanded(flex: 3, child: _Th('NOM')),
                Expanded(flex: 3, child: _Th('EMAIL')),
                Expanded(flex: 2, child: _Th('RÔLE')),
                Expanded(flex: 2, child: _Th('STATUT')),
                SizedBox(width: 40),
              ]),
            ),
            if (recent.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text('Aucun compte',
                    style: TextStyle(color: WebColors.muted)),
              ),
            for (final u in recent)
              InkWell(
                onTap: () => showDialog(
                  context: context,
                  builder: (_) => AccountDetailModal(user: u),
                ),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: WebColors.line)),
                  ),
                  child: Row(children: [
                    Expanded(
                        flex: 3,
                        child: Text(u.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.w600))),
                    Expanded(
                        flex: 3,
                        child: Text(u.email,
                            style: const TextStyle(color: WebColors.muted))),
                    Expanded(flex: 2, child: Text(u.role.label)),
                    Expanded(
                      flex: 2,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: u.active
                                ? WebColors.skySoft
                                : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(u.active ? 'Actif' : 'Inactif',
                              style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: u.active
                                      ? WebColors.skyDark
                                      : WebColors.muted)),
                        ),
                      ),
                    ),
                    const SizedBox(
                        width: 40,
                        child: Icon(Icons.chevron_right,
                            size: 18, color: WebColors.muted)),
                  ]),
                ),
              ),
          ]),
        ),
      ]),
    );
  }

  Widget _sumRow(String l, String v, bool hl) => Container(
        color: hl ? WebColors.sky : Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: hl ? Colors.white : WebColors.skyDark,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
              child: Text(l,
                  style: TextStyle(
                      fontSize: 13,
                      color: hl ? Colors.white : WebColors.ink))),
          Text(v,
              style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: hl ? Colors.white : WebColors.ink)),
        ]),
      );

  String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
}

class _Th extends StatelessWidget {
  final String t;
  const _Th(this.t);
  @override
  Widget build(BuildContext context) => Text(t,
      style: const TextStyle(
          fontSize: 10.5,
          letterSpacing: 1,
          fontWeight: FontWeight.w700,
          color: WebColors.muted));
}

// ───────────────────────── KPI CLIQUABLE ─────────────────────────
class _Kpi extends StatefulWidget {
  final String label, value, sub;
  final IconData icon;
  final bool highlight;
  final VoidCallback onTap;
  const _Kpi({
    required this.label,
    required this.value,
    required this.sub,
    required this.icon,
    required this.highlight,
    required this.onTap,
  });

  @override
  State<_Kpi> createState() => _KpiState();
}

class _KpiState extends State<_Kpi> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final fg = widget.highlight ? Colors.white : WebColors.ink;
    return Expanded(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            transform: Matrix4.translationValues(0, _hover ? -3 : 0, 0),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: widget.highlight
                  ? const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [WebColors.sky, WebColors.skyDark])
                  : null,
              color: widget.highlight ? null : Colors.white,
              border: Border.all(
                  color: widget.highlight
                      ? Colors.transparent
                      : WebColors.line),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                if (widget.highlight)
                  BoxShadow(
                      color: WebColors.sky.withValues(alpha: .35),
                      blurRadius: 24,
                      offset: const Offset(0, 10))
                else if (_hover)
                  BoxShadow(
                      color: WebColors.sky.withValues(alpha: .18),
                      blurRadius: 20,
                      offset: const Offset(0, 8)),
              ],
            ),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(widget.icon,
                    size: 18,
                    color: widget.highlight ? Colors.white : WebColors.skyDark),
                const SizedBox(width: 8),
                Text(widget.label,
                    style: TextStyle(
                        fontSize: 10.5,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w700,
                        color: widget.highlight
                            ? Colors.white
                            : WebColors.muted)),
                const Spacer(),
                if (_hover)
                  Icon(Icons.arrow_forward_ios,
                      size: 12,
                      color: widget.highlight
                          ? Colors.white
                          : WebColors.skyDark),
              ]),
              const SizedBox(height: 14),
              Text(widget.value,
                  style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      color: fg)),
              const SizedBox(height: 4),
              Text(widget.sub,
                  style: TextStyle(
                      fontSize: 12,
                      color: widget.highlight
                          ? Colors.white70
                          : WebColors.muted)),
            ]),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── MODAL 1 : Créer un compte (CORRIGÉ) ─────────────────────────
class CreateAccountModal extends StatefulWidget {
  const CreateAccountModal({super.key});
  @override
  State<CreateAccountModal> createState() => _CreateAccountModalState();
}

class _CreateAccountModalState extends State<CreateAccountModal> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pwd = TextEditingController();
  final _academicYear = TextEditingController(text: '2026-2027');
  
  Role _role = Role.student;
  String? _classId;
  String? _title;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pwd.dispose();
    _academicYear.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    
    final err = await context.read<AppState>().createAccount(
          _name.text,
          _email.text,
          _pwd.text,
          _role,
          classId: _role == Role.student ? _classId : null,
          academicYear: _role == Role.student ? _academicYear.text : null,
          title: _role != Role.student ? _title : null,
        );
        
    if (!mounted) return;
    if (err != null) {
      setState(() {
        _loading = false;
        _error = err;
      });
      return;
    }
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Compte créé avec succès')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        // 👇 AJOUT : maxHeight pour éviter le débordement
        constraints: const BoxConstraints(maxWidth: 480, maxHeight: 600), 
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            // 👇 AJOUT : SingleChildScrollView pour rendre le contenu défilable
            child: SingleChildScrollView( 
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: WebColors.skySoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.person_add_alt_1,
                          color: WebColors.skyDark),
                    ),
                    const SizedBox(width: 12),
                    const Text('Nouveau compte',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w800)),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ]),
                  const SizedBox(height: 20),
                  _field(_name, 'Nom complet', Icons.badge_outlined),
                  const SizedBox(height: 12),
                  _field(_email, 'Email', Icons.mail_outline,
                      keyboard: TextInputType.emailAddress),
                  const SizedBox(height: 12),
                  _field(_pwd, 'Mot de passe', Icons.lock_outline, obscure: true),
                  const SizedBox(height: 16),
                  const Text('Rôle',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: Role.values.map((r) {
                      final sel = _role == r;
                      return ChoiceChip(
                        label: Text(r.label),
                        selected: sel,
                        onSelected: (_) => setState(() {
                          _role = r;
                          if (r != Role.student) _classId = null;
                        }),
                        selectedColor: WebColors.skySoft,
                        labelStyle: TextStyle(
                            color: sel ? WebColors.skyDark : WebColors.ink,
                            fontWeight: FontWeight.w600),
                      );
                    }).toList(),
                  ),
                  
                  // CHAMPS CONDITIONNELS POUR ÉTUDIANT
                  if (_role == Role.student) ...[
                    const SizedBox(height: 16),
                    const Text('Classe',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _classId,
                      decoration: _deco(Icons.class_outlined, 'Sélectionner'),
                      items: s.classes
                          .map((c) =>
                              DropdownMenuItem(value: c.id, child: Text(c.name)))
                          .toList(),
                      onChanged: (v) => setState(() => _classId = v),
                    ),
                    const SizedBox(height: 12),
                    _field(_academicYear, 'Année académique (ex: 2026-2027)', Icons.calendar_today),
                  ],

                  // CHAMPS CONDITIONNELS POUR ENSEIGNANT/ADMIN
                  if (_role != Role.student) ...[
                    const SizedBox(height: 16),
                    const Text('Titre (Dr, MSc, PhD...)',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _title,
                      decoration: _deco(Icons.workspace_premium, 'Sélectionner un titre'),
                      items: const [
                        DropdownMenuItem(value: 'M.', child: Text('M.')),
                        DropdownMenuItem(value: 'Mme', child: Text('Mme')),
                        DropdownMenuItem(value: 'Ir', child: Text('Ir')),
                        DropdownMenuItem(value: 'Dr', child: Text('Dr')),
                        DropdownMenuItem(value: 'MSc', child: Text('MSc')),
                        DropdownMenuItem(value: 'PhD', child: Text('PhD')),
                        DropdownMenuItem(value: 'Pr', child: Text('Pr')),
                      ],
                      onChanged: (v) => setState(() => _title = v),
                    ),
                  ],

                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(_error!,
                        style: const TextStyle(
                            color: WebColors.danger, fontSize: 13)),
                  ],
                  const SizedBox(height: 24),
                  Row(children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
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
                        onPressed: _loading ? null : _submit,
                        style: FilledButton.styleFrom(
                          backgroundColor: WebColors.ink,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        child: _loading
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white))
                            : const Text('Créer le compte'),
                      ),
                    ),
                  ]),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String label, IconData icon,
      {bool obscure = false, TextInputType? keyboard}) {
    return TextFormField(
      controller: c,
      obscureText: obscure,
      keyboardType: keyboard,
      decoration: _deco(icon, label),
      validator: (v) =>
          v == null || v.trim().isEmpty ? 'Champ obligatoire' : null,
    );
  }

  InputDecoration _deco(IconData icon, String label) => InputDecoration(
        prefixIcon: Icon(icon, size: 18),
        hintText: label,
        filled: true,
        fillColor: WebColors.bg,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      );
}

// ───────────────────────── MODAL 2 : Détails d'un compte ─────────────────────────
class AccountDetailModal extends StatelessWidget {
  final AppUser user;
  const AccountDetailModal({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: WebColors.skySoft,
                  child: Text(user.initials,
                      style: const TextStyle(
                          color: WebColors.skyDark,
                          fontWeight: FontWeight.w800,
                          fontSize: 16)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.name,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w800)),
                      Text(user.email,
                          style: const TextStyle(
                              fontSize: 13, color: WebColors.muted)),
                    ],
                  ),
                ),
                IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close)),
              ]),
              const SizedBox(height: 20),
              _row('Rôle', user.role.label),
              _row('Classe', s.className(user.classId)),
              _row('Statut', user.active ? 'Actif' : 'Inactif'),
              const SizedBox(height: 20),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Compte actif',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                value: user.active,
                activeColor: WebColors.skyDark,
                onChanged: (_) {
                  s.toggleActive(user);
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => Navigator.pop(context),
                  style: FilledButton.styleFrom(
                    backgroundColor: WebColors.ink,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.check, size: 18),
                  label: const Text('Fermer'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          SizedBox(
              width: 100,
              child: Text(label,
                  style:
                      const TextStyle(color: WebColors.muted, fontSize: 13))),
          Expanded(
              child: Text(value,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 14))),
        ]),
      );
}

// ───────────────────────── MODAL 3 : Détails d'un KPI ─────────────────────────
class KpiItem {
  final String title, subtitle;
  final IconData icon;
  const KpiItem(
      {required this.title, required this.subtitle, required this.icon});
}

class KpiDetailModal extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<KpiItem> items;
  const KpiDetailModal({
    super.key,
    required this.title,
    required this.icon,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 600),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: WebColors.skySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: WebColors.skyDark),
                ),
                const SizedBox(width: 12),
                Text(title,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w800)),
                const Spacer(),
                IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close)),
              ]),
              const SizedBox(height: 16),
              if (items.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(
                    child: Text('Aucun élément',
                        style: TextStyle(color: WebColors.muted)),
                  ),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: items.length,
                    separatorBuilder: (_, __) =>
                        const Divider(color: WebColors.line, height: 1),
                    itemBuilder: (_, i) {
                      final it = items[i];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: WebColors.bg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(it.icon,
                              size: 20, color: WebColors.skyDark),
                        ),
                        title: Text(it.title,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 14)),
                        subtitle: Text(it.subtitle,
                            style: const TextStyle(
                                fontSize: 12, color: WebColors.muted)),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}