import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/app_data.dart';
import '../../../utils/theme.dart';
import '../../../widgets/common.dart';
import 'student_form_screen.dart';
import '../grades/grade_form_screen.dart';
import '../attendance/attendance_screen.dart';

/// Fiche complète d'un étudiant : profil, notes, présences, paiements.
class StudentDetailScreen extends StatelessWidget {
  final String studentId;
  const StudentDetailScreen({super.key, required this.studentId});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppData>();
    final student = data.students.firstWhere((s) => s.id == studentId);
    final grades = data.getStudentGrades(studentId);
    final payment = data.getStudentPayment(studentId, '2024-2025');

    Color paymentColor;
    String paymentLabel;
    switch (payment?.status) {
      case 'paid':
        paymentColor = BuiTheme.success;
        paymentLabel = 'Payé';
        break;
      case 'partial':
        paymentColor = BuiTheme.warning;
        paymentLabel = 'Partiel';
        break;
      default:
        paymentColor = BuiTheme.danger;
        paymentLabel = 'Impayé';
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dossier étudiant'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => StudentFormScreen(student: student))),
          ),
        ],
      ),
      body: ListView(
        children: [
          // En-tête profil
          ProfileHeader(
            name: student.fullName,
            subtitle: 'Matricule : ${student.matricule}',
            initials: '${student.firstName[0]}${student.lastName[0]}',
            avatarColor: BuiTheme.navyLight,
            chips: [
              StatusBadge(
                  label: student.promotion,
                  color: BuiTheme.goldMid,
                  textColor: Colors.white),
              const SizedBox(width: 4),
              StatusBadge(
                  label: student.department,
                  color: Colors.white,
                  textColor: BuiTheme.navyDeep),
            ],
          ),

          // Informations personnelles
          const SectionHeader(title: 'Informations personnelles'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  InfoRow(
                      label: 'Email',
                      value: student.email,
                      icon: Icons.alternate_email),
                  InfoRow(
                      label: 'Téléphone',
                      value: student.phone,
                      icon: Icons.phone_outlined),
                  InfoRow(
                      label: 'Département',
                      value: student.department,
                      icon: Icons.business_outlined),
                  InfoRow(
                      label: 'Niveau',
                      value: student.promotion,
                      icon: Icons.grade_outlined),
                  InfoRow(
                      label: 'Inscription',
                      value: _formatDate(student.enrollmentDate),
                      icon: Icons.calendar_today_outlined),
                ],
              ),
            ),
          ),

          // Statut paiement
          const SectionHeader(title: 'Situation financière 2024–2025'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: payment == null
                  ? const Text('Aucun paiement enregistré')
                  : Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Statut',
                                style: Theme.of(context).textTheme.bodyMedium),
                            StatusBadge(
                                label: paymentLabel, color: paymentColor),
                          ],
                        ),
                        const SizedBox(height: 8),
                        InfoRow(
                            label: 'Montant dû',
                            value: '${_formatAmount(payment.totalDue)} BIF'),
                        InfoRow(
                            label: 'Montant payé',
                            value: '${_formatAmount(payment.amount)} BIF'),
                        if (payment.remainingAmount > 0)
                          InfoRow(
                              label: 'Restant',
                              value:
                                  '${_formatAmount(payment.remainingAmount)} BIF'),
                      ],
                    ),
            ),
          ),

          // Notes
          SectionHeader(
            title: 'Résultats académiques',
            action: TextButton.icon(
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Ajouter'),
              onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => GradeFormScreen(studentId: studentId))),
            ),
          ),
          if (grades.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Aucune note enregistrée',
                  style: Theme.of(context).textTheme.bodyMedium),
            )
          else
            ...grades.map((g) {
              final course = data.courses.firstWhere((c) => c.id == g.courseId,
                  orElse: () => data.courses.first);
              final absences =
                  data.countUnjustifiedAbsences(studentId, g.courseId);
              final eligible = data.isExamEligible(studentId, g.courseId);
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                              child: Text(course.name,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(fontSize: 14))),
                          Text(g.average?.toStringAsFixed(2) ?? '-',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: g.isPassed
                                    ? BuiTheme.success
                                    : BuiTheme.danger,
                              )),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text(
                              'CC: ${g.continuousAssessment?.toStringAsFixed(1) ?? '-'}/20 · ',
                              style: Theme.of(context).textTheme.bodySmall),
                          Text(
                              'Exam: ${g.examGrade?.toStringAsFixed(1) ?? '-'}/20',
                              style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          StatusBadge(
                            label: g.mention,
                            color:
                                g.isPassed ? BuiTheme.success : BuiTheme.danger,
                          ),
                          const SizedBox(width: 8),
                          AttendanceIndicator(
                              absent: absences, eligible: eligible),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),

          // Présences
          SectionHeader(
            title: 'Gestion des présences',
            action: TextButton.icon(
              icon: const Icon(Icons.list_outlined, size: 16),
              label: const Text('Voir tout'),
              onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => AttendanceScreen(studentId: studentId))),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  String _formatDate(DateTime d) => '${d.day.toString().padLeft(2, '0')}/'
      '${d.month.toString().padLeft(2, '0')}/${d.year}';

  String _formatAmount(double v) {
    final s = v.toStringAsFixed(0);
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(' ');
      buf.write(s[i]);
    }
    return buf.toString();
  }
}
