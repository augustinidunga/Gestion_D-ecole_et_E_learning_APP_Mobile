import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/app_state.dart';
import '../../data/models.dart';

class AdminFinance extends StatefulWidget {
  const AdminFinance({super.key});
  @override
  State<AdminFinance> createState() => _AdminFinanceState();
}

class _AdminFinanceState extends State<AdminFinance> {
  int _n(dynamic v) => double.tryParse('$v')?.round() ?? 0;

  // ═════════════════════════════════════════════════════════════════
  // MODAL : VALIDER UN PAIEMENT MANUEL
  // ═════════════════════════════════════════════════════════════════
  void _showMarkPaidModal(Invoice invoice) {
    String method = 'Espèces';
    final phoneCtrl = TextEditingController();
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
                        decoration: BoxDecoration(color: AppColors.accent.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.payments, color: AppColors.accent),
                      ),
                      const SizedBox(width: 12),
                      const Text('Valider le paiement', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                      const Spacer(),
                      IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text('Facture : ${invoice.label}', style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text('Montant : ${fmtMoney(invoice.amount)}', style: TextStyle(color: Neumo.of(context).textMuted)),
                  const SizedBox(height: 16),
                  
                  DropdownButtonFormField<String>(
                    value: method,
                    decoration: _inputDeco('Mode de paiement', Icons.account_balance_wallet, context),
                    items: const [
                      DropdownMenuItem(value: 'Espèces', child: Text('Espèces')),
                      DropdownMenuItem(value: 'Mobile Money', child: Text('Mobile Money')),
                      DropdownMenuItem(value: 'Carte Bancaire', child: Text('Carte Bancaire')),
                      DropdownMenuItem(value: 'Virement', child: Text('Virement')),
                    ],
                    onChanged: (v) => setModalState(() => method = v ?? 'Espèces'),
                  ),
                  const SizedBox(height: 12),
                  
                  TextField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: _inputDeco('Numéro de téléphone (Mobile Money)', Icons.phone, context),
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
                          onPressed: isLoading ? null : () async {
                            setModalState(() => isLoading = true);
                            final success = await context.read<AppState>().payInvoice(invoice, method, phoneCtrl.text);
                            if (!context.mounted) return;
                            Navigator.pop(ctx);
                            if (success) {
                              toast(context, 'Paiement validé avec succès.');
                            } else {
                              toast(context, 'Erreur : vérifiez le numéro de téléphone.');
                            }
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.accent,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: isLoading
                              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                              : const Text('Confirmer'),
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
  // MODAL : CONFIRMER LA SUPPRESSION
  // ═════════════════════════════════════════════════════════════════
  void _showDeleteConfirmation(Invoice invoice) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Supprimer la facture ?', style: TextStyle(fontWeight: FontWeight.w800)),
        content: Text('Voulez-vous vraiment supprimer définitivement la facture "${invoice.label}" ? Cette action est irréversible.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () {
              context.read<AppState>().deleteInvoice(invoice);
              Navigator.pop(ctx);
              toast(context, 'Facture supprimée.');
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  // ═════════════════════════════════════════════════════════════════
  // MODAL : ACCORDER UNE BOURSE
  // ═════════════════════════════════════════════════════════════════
  void _showGrantScholarshipModal() {
    final s = context.read<AppState>();
    if (s.students.isEmpty) {
      toast(context, 'Aucun étudiant disponible.');
      return;
    }

    String? selectedStudent;
    final labelCtrl = TextEditingController(text: 'Bourse sur mérite');
    final discountCtrl = TextEditingController(text: '20');
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
                        decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.card_giftcard, color: AppColors.primary),
                      ),
                      const SizedBox(width: 12),
                      const Text('Accorder une bourse', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                      const Spacer(),
                      IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  
                  DropdownButtonFormField<String>(
                    value: selectedStudent,
                    decoration: _inputDeco('Étudiant', Icons.person, context),
                    items: s.students.map((st) => DropdownMenuItem(value: st.id, child: Text(st.name))).toList(),
                    onChanged: (v) => setModalState(() => selectedStudent = v),
                  ),
                  const SizedBox(height: 12),
                  
                  TextField(
                    controller: labelCtrl,
                    decoration: _inputDeco('Motif de la bourse', Icons.label, context),
                  ),
                  const SizedBox(height: 12),
                  
                  TextField(
                    controller: discountCtrl,
                    keyboardType: TextInputType.number,
                    decoration: _inputDeco('Réduction (%)', Icons.percent, context),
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
                          onPressed: isLoading ? null : () {
                            if (selectedStudent == null || labelCtrl.text.isEmpty) return;
                            setModalState(() => isLoading = true);
                            final discount = int.tryParse(discountCtrl.text) ?? 0;
                            context.read<AppState>().grantScholarship(selectedStudent!, labelCtrl.text, discount);
                            Navigator.pop(ctx);
                            toast(context, 'Bourse accordée avec succès.');
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: isLoading
                              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                              : const Text('Accorder'),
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
  // MODAL : NOUVELLE TRANCHE (FACTURE)
  // ═════════════════════════════════════════════════════════════════
  void _showCreateInvoiceModal() {
    final s = context.read<AppState>();
    if (s.students.isEmpty) {
      toast(context, 'Aucun étudiant disponible.');
      return;
    }

    String? selectedStudent;
    final feeCtrl = TextEditingController(text: 'Scolarité 2026-2027');
    final labelCtrl = TextEditingController(text: 'Tranche 2');
    final amountCtrl = TextEditingController(text: '150');
    final daysCtrl = TextEditingController(text: '30');
    bool isLoading = false;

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
                        child: const Icon(Icons.receipt_long, color: AppColors.primary),
                      ),
                      const SizedBox(width: 12),
                      const Text('Nouvelle tranche', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                      const Spacer(),
                      IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  
                  DropdownButtonFormField<String>(
                    value: selectedStudent,
                    decoration: _inputDeco('Étudiant', Icons.person, context),
                    items: s.students.map((st) => DropdownMenuItem(value: st.id, child: Text(st.name))).toList(),
                    onChanged: (v) => setModalState(() => selectedStudent = v),
                  ),
                  const SizedBox(height: 12),
                  
                  TextField(
                    controller: feeCtrl,
                    decoration: _inputDeco('Frais (ex: Scolarité)', Icons.category, context),
                  ),
                  const SizedBox(height: 12),
                  
                  TextField(
                    controller: labelCtrl,
                    decoration: _inputDeco('Libellé (ex: Tranche 2)', Icons.description, context),
                  ),
                  const SizedBox(height: 12),
                  
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: amountCtrl,
                          keyboardType: TextInputType.number,
                          decoration: _inputDeco('Montant (USD)', Icons.attach_money, context),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: daysCtrl,
                          keyboardType: TextInputType.number,
                          decoration: _inputDeco('Échéance (jours)', Icons.timer, context),
                        ),
                      ),
                    ],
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
                          onPressed: isLoading ? null : () {
                            if (selectedStudent == null || labelCtrl.text.isEmpty) return;
                            setModalState(() => isLoading = true);
                            final amount = int.tryParse(amountCtrl.text) ?? 0;
                            final days = int.tryParse(daysCtrl.text) ?? 30;
                            context.read<AppState>().createInvoice(selectedStudent!, '${feeCtrl.text} - ${labelCtrl.text}', amount, days);
                            Navigator.pop(ctx);
                            toast(context, 'Facture émise avec succès.');
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: isLoading
                              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                              : const Text('Créer la tranche'),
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
    
    final totalCollected = s.totalCollected;
    final totalPending = s.totalPending;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête avec boutons
          Row(
            children: [
              const Text(
                'Gestion financière',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.text),
              ),
              const Spacer(),
              OutlinedButton.icon(
                onPressed: _showGrantScholarshipModal,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  side: BorderSide(color: AppColors.border),
                ),
                icon: const Icon(Icons.card_giftcard, size: 18),
                label: const Text('Accorder une bourse'),
              ),
              const SizedBox(width: 12),
              FilledButton.icon(
                onPressed: _showCreateInvoiceModal,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.add_circle, size: 18),
                label: const Text('Nouvelle tranche'),
              ),
            ],
          ),
          const SizedBox(height: 32),

          // KPIs Financiers
          Row(
            children: [
              _KpiFinance(
                title: 'Total Encaissé',
                value: fmtMoney(totalCollected),
                icon: Icons.check_circle,
                color: AppColors.accent,
              ),
              const SizedBox(width: 16),
              _KpiFinance(
                title: 'En attente de paiement',
                value: fmtMoney(totalPending),
                icon: Icons.pending_actions,
                color: AppColors.warn,
              ),
              const SizedBox(width: 16),
              _KpiFinance(
                title: 'Bourses accordées',
                value: '${s.scholarships.length}',
                icon: Icons.card_giftcard,
                color: AppColors.primary,
              ),
            ],
          ),
          const SizedBox(height: 40),

          // Section Bourses
          const Text('Bourses accordées', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          _ScholarshipsTable(scholarships: s.scholarships, students: s.students),
          
          const SizedBox(height: 40),

          // Section Factures
          Row(
            children: [
              const Text('Factures et transactions', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              const Spacer(),
              Text('${s.invoices.length} facture(s)', style: TextStyle(color: Neumo.of(context).textMuted, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 16),
          _InvoicesTable(
            invoices: s.invoices, 
            students: s.students,
            onMarkPaid: _showMarkPaidModal,
            onDelete: _showDeleteConfirmation,
          ),
        ],
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════
// KPI CARTE
// ═════════════════════════════════════════════════════════════════
class _KpiFinance extends StatelessWidget {
  final String title, value;
  final IconData icon;
  final Color color;

  const _KpiFinance({required this.title, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Neumo.of(context).surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: color),
                const SizedBox(width: 8),
                Text(title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Neumo.of(context).textMuted)),
              ],
            ),
            const SizedBox(height: 14),
            Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
          ],
        ),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════
// TABLEAU DES BOURSES
// ═════════════════════════════════════════════════════════════════
class _ScholarshipsTable extends StatelessWidget {
  final List<Scholarship> scholarships;
  final List<AppUser> students;
  const _ScholarshipsTable({required this.scholarships, required this.students});

  @override
  Widget build(BuildContext context) {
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
                Expanded(flex: 3, child: _Th('ÉTUDIANT')),
                Expanded(flex: 3, child: _Th('MOTIF')),
                Expanded(flex: 2, child: _Th('RÉDUCTION')),
                Expanded(flex: 2, child: _Th('DATE')),
              ],
            ),
          ),
          if (scholarships.isEmpty)
            const Padding(padding: EdgeInsets.all(40), child: Center(child: Text('Aucune bourse accordée')))
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: scholarships.length,
              separatorBuilder: (_, __) => Divider(height: 1, color: AppColors.border),
              itemBuilder: (context, index) {
                final b = scholarships[index];
                final studentName = students.where((s) => s.id == b.studentId).firstOrNull?.name ?? b.studentId;
                
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  child: Row(
                    children: [
                      Expanded(flex: 3, child: Text(studentName, style: const TextStyle(fontWeight: FontWeight.w600))),
                      Expanded(flex: 3, child: Text(b.label, style: TextStyle(color: Neumo.of(context).textMuted))),
                      Expanded(
                        flex: 2,
                        child: Text('-${b.discount}%', style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.accent)),
                      ),
                      Expanded(
                        flex: 2, 
                        child: Text(
                          '${b.grantedOn.day}/${b.grantedOn.month}/${b.grantedOn.year}', 
                          style: TextStyle(color: Neumo.of(context).textMuted, fontSize: 13)
                        )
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
}

// ═════════════════════════════════════════════════════════════════
// TABLEAU DES FACTURES (AVEC MENU D'ACTIONS)
// ═════════════════════════════════════════════════════════════════
class _InvoicesTable extends StatelessWidget {
  final List<Invoice> invoices;
  final List<AppUser> students;
  final Function(Invoice) onMarkPaid;
  final Function(Invoice) onDelete;

  const _InvoicesTable({
    required this.invoices, 
    required this.students,
    required this.onMarkPaid,
    required this.onDelete,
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
          Container(
            color: AppColors.primary.withOpacity(0.08),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: const Row(
              children: [
                Expanded(flex: 3, child: _Th('ÉTUDIANT')),
                Expanded(flex: 3, child: _Th('LIBELLÉ')),
                Expanded(flex: 2, child: _Th('MONTANT')),
                Expanded(flex: 2, child: _Th('ÉCHÉANCE')),
                Expanded(flex: 2, child: _Th('STATUT')),
                SizedBox(width: 60, child: _Th('ACTIONS')),
              ],
            ),
          ),
          if (invoices.isEmpty)
            const Padding(padding: EdgeInsets.all(40), child: Center(child: Text('Aucune facture')))
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: invoices.length,
              separatorBuilder: (_, __) => Divider(height: 1, color: AppColors.border),
              itemBuilder: (context, index) {
                final inv = invoices[index];
                final studentName = students.where((s) => s.id == inv.studentId).firstOrNull?.name ?? inv.studentId;
                
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  child: Row(
                    children: [
                      Expanded(flex: 3, child: Text(studentName, style: const TextStyle(fontWeight: FontWeight.w600))),
                      Expanded(flex: 3, child: Text(inv.label, style: TextStyle(color: Neumo.of(context).textMuted))),
                      Expanded(flex: 2, child: Text(fmtMoney(inv.amount), style: const TextStyle(fontWeight: FontWeight.w700))),
                      Expanded(
                        flex: 2, 
                        child: Text(fmtDate(inv.due), style: TextStyle(color: Neumo.of(context).textMuted, fontSize: 13))
                      ),
                      Expanded(
                        flex: 2,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: inv.paid ? AppColors.accent.withOpacity(0.1) : AppColors.warn.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              inv.paid ? 'Payé' : 'En attente',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: inv.paid ? AppColors.accent : AppColors.warn,
                              ),
                            ),
                          ),
                        ),
                      ),
                      // 👇 MENU D'ACTIONS
                      SizedBox(
                        width: 60,
                        child: PopupMenuButton<String>(
                          icon: const Icon(Icons.more_vert, color: AppColors.text),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          onSelected: (value) {
                            if (value == 'pay') onMarkPaid(inv);
                            if (value == 'delete') onDelete(inv);
                            if (value == 'reset') {
                              s.resetInvoice(inv);
                              toast(context, 'Paiement annulé.');
                            }
                          },
                          itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                            if (!inv.paid)
                              const PopupMenuItem<String>(
                                value: 'pay',
                                child: Row(
                                  children: [
                                    Icon(Icons.check_circle_outline, size: 18, color: AppColors.accent),
                                    SizedBox(width: 8),
                                    Text('Valider le paiement'),
                                  ],
                                ),
                              ),
                            if (inv.paid)
                              const PopupMenuItem<String>(
                                value: 'reset',
                                child: Row(
                                  children: [
                                    Icon(Icons.undo, size: 18, color: AppColors.warn),
                                    SizedBox(width: 8),
                                    Text('Annuler le paiement'),
                                  ],
                                ),
                              ),
                            const PopupMenuDivider(),
                            const PopupMenuItem<String>(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(Icons.delete_outline, size: 18, color: Colors.red),
                                  SizedBox(width: 8),
                                  Text('Supprimer', style: TextStyle(color: Colors.red)),
                                ],
                              ),
                            ),
                          ],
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