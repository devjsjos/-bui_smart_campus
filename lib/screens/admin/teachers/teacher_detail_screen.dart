import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/app_data.dart';
import '../../../utils/theme.dart';
import '../../../widgets/common.dart';
import 'teacher_form_screen.dart';

/// Fiche détaillée d'un enseignant : profil, cours, progression horaire.
class TeacherDetailScreen extends StatelessWidget {
  final String teacherId;
  const TeacherDetailScreen({super.key, required this.teacherId});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppData>();
    final teacher = data.teachers.firstWhere((t) => t.id == teacherId);
    final courses =
        data.courses.where((c) => c.teacherId == teacherId).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dossier enseignant'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => TeacherFormScreen(teacher: teacher))),
          ),
        ],
      ),
      body: ListView(
        children: [
          ProfileHeader(
            name: teacher.displayName,
            subtitle: teacher.specialization,
            initials: '${teacher.firstName[0]}${teacher.lastName[0]}',
            avatarColor: BuiTheme.goldDeep,
            chips: [
              StatusBadge(
                  label: teacher.department,
                  color: BuiTheme.goldMid,
                  textColor: Colors.white),
            ],
          ),
          const SectionHeader(title: 'Informations'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                InfoRow(
                    label: 'Email',
                    value: teacher.email,
                    icon: Icons.alternate_email),
                InfoRow(
                    label: 'Téléphone',
                    value: teacher.phone,
                    icon: Icons.phone_outlined),
                InfoRow(
                    label: 'Heures contrat',
                    value: '${teacher.contractHours}h',
                    icon: Icons.schedule_outlined),
              ]),
            ),
          ),
          const SectionHeader(title: 'Cours & Progression horaire'),
          if (courses.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Aucun cours assigné',
                  style: Theme.of(context).textTheme.bodyMedium),
            )
          else
            ...courses.map((c) {
              final completed = data.getCompletedHours(teacherId, c.id);
              final remaining = data.getRemainingHours(teacherId, c.id);
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                              child: Text(c.name,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(fontSize: 14))),
                          StatusBadge(label: c.code, color: BuiTheme.navyMid),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text('${c.promotion} · ${c.semester}',
                          style: Theme.of(context).textTheme.bodySmall),
                      const SizedBox(height: 12),
                      HourProgressBar(
                        completed: completed,
                        total: c.totalHours.toDouble(),
                        label: 'Heures réalisées',
                      ),
                    ],
                  ),
                ),
              );
            }),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
