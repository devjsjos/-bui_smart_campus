import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/app_data.dart';
import '../../../models/student.dart';
import '../../../models/models.dart';
import '../../../utils/theme.dart';
import '../../../widgets/common.dart';

/// Gestion des paiements de tous les étudiants.
class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({super.key});

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  String _filterStatus = 'Tous';

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppData>();
    final filtered = data.payments.where((p) {
      if (_filterStatus == 'Tous') return true;
      return p.status == _filterStatus.toLowerCase();
    }).toList();

    // Totaux
    final totalDue = data.payments.fold<double>(0, (s, p) => s + p.totalDue);
    final totalPaid = data.payments.fold<double>(0, (s, p) => s + p.amount);

    return Scaffold(
      appBar: AppBar(title: const Text('Paiements')),
      body: Column(
        children: [
          // Résumé financier
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [BuiTheme.navyDeep, BuiTheme.navyMid],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _FinanceStat('Total dû', _fmtAmount(totalDue) + ' BIF'),
                    _FinanceStat('Encaissé', _fmtAmount(totalPaid) + ' BIF'),
                    _FinanceStat(
                        'Reste', _fmtAmount(totalDue - totalPaid) + ' BIF'),
                  ],
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: totalDue > 0 ? totalPaid / totalDue : 0,
                    minHeight: 6,
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(BuiTheme.goldLight),
                  ),
                ),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    '${totalDue > 0 ? (totalPaid / totalDue * 100).toStringAsFixed(0) : 0}% collecté',
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
                        fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          // Filtre statut
          FilterChips(
            options: const ['Tous', 'Paid', 'Partial', 'Unpaid'],
            selected: _filterStatus,
            onSelected: (v) => setState(() => _filterStatus = v),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: filtered.length,
              itemBuilder: (ctx, i) {
                final p = filtered[i];
                Student? student;
                try {
                  student =
                      data.students.firstWhere((s) => s.id == p.studentId);
                } catch (_) {}
                return _PaymentTile(
                    payment: p,
                    student: student,
                    onEdit: () => _editPayment(context, p));
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add_payment',
        onPressed: () => _addPayment(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  String _fmtAmount(double v) {
    final s = v.toStringAsFixed(0);
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(' ');
      buf.write(s[i]);
    }
    return buf.toString();
  }

  void _editPayment(BuildContext context, Payment p) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _PaymentEditSheet(payment: p),
    );
  }

  void _addPayment(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => const _PaymentEditSheet(payment: null),
    );
  }
}

class _FinanceStat extends StatelessWidget {
  final String label;
  final String value;
  const _FinanceStat(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 2),
        Text(label,
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6), fontSize: 11)),
      ],
    );
  }
}

class _PaymentTile extends StatelessWidget {
  final Payment payment;
  final Student? student;
  final VoidCallback onEdit;

  const _PaymentTile({
    required this.payment,
    this.student,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    Color statusColor;
    String statusLabel;

    switch (payment.status) {
      case 'paid':
        statusColor = BuiTheme.success;
        statusLabel = 'Payé';
        break;

      case 'partial':
        statusColor = BuiTheme.warning;
        statusLabel = 'Partiel';
        break;

      default:
        statusColor = BuiTheme.danger;
        statusLabel = 'Impayé';
    }

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 4,
      ),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,

        borderRadius: BorderRadius.circular(10),

        // ✅ Correction
        border: Border.all(
          color: statusColor.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 56,
            decoration: BoxDecoration(
              color: statusColor,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  student?.fullName ?? 'Étudiant inconnu',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontSize: 14,
                      ),
                ),
                Text(
                  student?.matricule ?? '–',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 4),
                Text(
                  '${_fmt(payment.amount)} / ${_fmt(payment.totalDue)} BIF',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              StatusBadge(
                label: statusLabel,
                color: statusColor,
              ),
              const SizedBox(height: 6),
              GestureDetector(
                onTap: onEdit,
                child: Icon(
                  Icons.edit_outlined,
                  size: 18,
                  color: BuiTheme.dustGray,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _fmt(double v) {
    final s = v.toStringAsFixed(0);

    final buf = StringBuffer();

    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) {
        buf.write(' ');
      }

      buf.write(s[i]);
    }

    return buf.toString();
  }
}

/// Feuille de modification d'un paiement
class _PaymentEditSheet extends StatefulWidget {
  final Payment? payment;
  const _PaymentEditSheet({this.payment});

  @override
  State<_PaymentEditSheet> createState() => _PaymentEditSheetState();
}

class _PaymentEditSheetState extends State<_PaymentEditSheet> {
  final _amountCtrl = TextEditingController();
  final _totalCtrl = TextEditingController();
  String _status = 'unpaid';
  String? _studentId;

  @override
  void initState() {
    super.initState();
    _amountCtrl.text = widget.payment?.amount.toString() ?? '0';
    _totalCtrl.text = widget.payment?.totalDue.toString() ?? '450000';
    _status = widget.payment?.status ?? 'unpaid';
    _studentId = widget.payment?.studentId;
  }

  void _save() {
    final data = context.read<AppData>();
    final amount = double.tryParse(_amountCtrl.text) ?? 0;
    final total = double.tryParse(_totalCtrl.text) ?? 0;
    if (widget.payment == null) {
      if (_studentId == null) return;
      data.addPayment(Payment(
        id: '',
        studentId: _studentId!,
        amount: amount,
        totalDue: total,
        paymentDate: DateTime.now(),
        status: _status,
        academicYear: '2024-2025',
      ));
    } else {
      widget.payment!.amount = amount;
      widget.payment!.totalDue = total;
      widget.payment!.status = _status;
      data.updatePayment(widget.payment!);
    }
    Navigator.pop(context);
    showSnack(context, 'Paiement enregistré');
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppData>();
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
                widget.payment == null
                    ? 'Nouveau paiement'
                    : 'Modifier le paiement',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 16),
            if (widget.payment == null)
              DropdownButtonFormField<String>(
                  initialValue: _studentId,
                  decoration: const InputDecoration(labelText: 'Étudiant'),
                  items: data.students
                      .map((s) => DropdownMenuItem(
                          value: s.id, child: Text(s.fullName)))
                      .toList(),
                  onChanged: (v) => setState(() => _studentId = v)),
            if (widget.payment == null) const SizedBox(height: 12),
            TextFormField(
                controller: _amountCtrl,
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(labelText: 'Montant payé (BIF)')),
            const SizedBox(height: 12),
            TextFormField(
                controller: _totalCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Total dû (BIF)')),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
                initialValue: _status,
                decoration: const InputDecoration(labelText: 'Statut'),
                items: [
                  const DropdownMenuItem(value: 'paid', child: Text('Payé')),
                  const DropdownMenuItem(
                      value: 'partial', child: Text('Partiel')),
                  const DropdownMenuItem(
                      value: 'unpaid', child: Text('Impayé')),
                ],
                onChanged: (v) => setState(() => _status = v!)),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                  onPressed: _save, child: const Text('Enregistrer')),
            ),
          ],
        ),
      ),
    );
  }
}
