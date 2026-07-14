import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/app_data.dart';
import '../../../models/models.dart';
import '../../../utils/theme.dart';
import '../../../widgets/common.dart';

/// Gestion des devoirs et examens pour un cours.
class AssignmentsScreen extends StatelessWidget {
  final String courseId;
  const AssignmentsScreen({super.key, required this.courseId});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppData>();
    final course = data.courses.firstWhere((c) => c.id == courseId);
    final assignments = data.getCourseAssignments(courseId);

    return Scaffold(
      appBar: AppBar(title: Text('Devoirs – ${course.code}')),
      body: Column(
        children: [
          const SectionHeader(title: 'Travaux & Examens'),
          Expanded(
            child: assignments.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.assignment_outlined,
                            size: 48,
                            color: BuiTheme.dustGray.withValues(alpha: 0.4)),
                        const SizedBox(height: 12),
                        Text('Aucun devoir ou examen',
                            style: Theme.of(context).textTheme.bodyMedium),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: assignments.length,
                    itemBuilder: (ctx, i) {
                      final a = assignments[i];
                      final isOverdue =
                          a.dueDate.isBefore(DateTime.now()) && !a.isPublished;
                      final daysLeft =
                          a.dueDate.difference(DateTime.now()).inDays;

                      Color typeColor;
                      switch (a.type) {
                        case AssignmentType.exam:
                          typeColor = BuiTheme.danger;
                          break;
                        case AssignmentType.tp:
                          typeColor = BuiTheme.info;
                          break;
                        case AssignmentType.quiz:
                          typeColor = BuiTheme.warning;
                          break;
                        default:
                          typeColor = BuiTheme.success;
                      }

                      return Container(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 4),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: typeColor.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                StatusBadge(
                                    label: a.typeLabel, color: typeColor),
                                Row(children: [
                                  if (a.isPublished)
                                    const StatusBadge(
                                        label: 'Publié',
                                        color: BuiTheme.success),
                                  const SizedBox(width: 6),
                                  PopupMenuButton<String>(
                                    icon: Icon(Icons.more_vert,
                                        size: 18, color: BuiTheme.dustGray),
                                    onSelected: (action) async {
                                      if (action == 'publish') {
                                        a.isPublished = !a.isPublished;
                                        data.updateAssignment(a);
                                      } else {
                                        final ok = await showDeleteDialog(
                                            context, a.title);
                                        if (ok == true && context.mounted) {
                                          data.deleteAssignment(a.id);
                                        }
                                      }
                                    },
                                    itemBuilder: (_) => [
                                      PopupMenuItem(
                                          value: 'publish',
                                          child: Text(a.isPublished
                                              ? 'Dépublier'
                                              : 'Publier')),
                                      PopupMenuItem(
                                          value: 'delete',
                                          child: Text('Supprimer',
                                              style: TextStyle(
                                                  color: BuiTheme.danger))),
                                    ],
                                  ),
                                ]),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(a.title,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(fontSize: 14)),
                            if (a.instructions.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(a.instructions,
                                  style: Theme.of(context).textTheme.bodySmall,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis),
                            ],
                            const SizedBox(height: 8),
                            Row(children: [
                              Icon(Icons.calendar_today_outlined,
                                  size: 12, color: BuiTheme.dustGray),
                              const SizedBox(width: 4),
                              Text(_formatDate(a.dueDate),
                                  style: Theme.of(context).textTheme.bodySmall),
                              const SizedBox(width: 12),
                              if (daysLeft >= 0)
                                Text('Dans $daysLeft jour(s)',
                                    style: TextStyle(
                                        fontSize: 11,
                                        color: daysLeft <= 3
                                            ? BuiTheme.danger
                                            : BuiTheme.success,
                                        fontWeight: FontWeight.w600)),
                              const Spacer(),
                              Text('/${a.totalPoints.toStringAsFixed(0)} pts',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(fontWeight: FontWeight.w600)),
                            ]),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add_assignment',
        onPressed: () => _showForm(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showForm(BuildContext context) {
    final titleCtrl = TextEditingController();
    final instrCtrl = TextEditingController();
    final pointsCtrl = TextEditingController(text: '20');
    AssignmentType type = AssignmentType.tp;
    DateTime dueDate = DateTime.now().add(const Duration(days: 14));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding:
              EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Nouveau devoir / examen',
                    style: Theme.of(ctx).textTheme.headlineMedium),
                const SizedBox(height: 16),
                TextFormField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(labelText: 'Titre'),
                    textCapitalization: TextCapitalization.sentences),
                const SizedBox(height: 12),
                DropdownButtonFormField<AssignmentType>(
                  value: type,
                  decoration: const InputDecoration(labelText: 'Type'),
                  items: AssignmentType.values
                      .map((t) => DropdownMenuItem(
                          value: t, child: Text(_typeLabel(t))))
                      .toList(),
                  onChanged: (v) => setS(() => type = v!),
                ),
                const SizedBox(height: 12),
                TextFormField(
                    controller: instrCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Instructions'),
                    maxLines: 2,
                    textCapitalization: TextCapitalization.sentences),
                const SizedBox(height: 12),
                TextFormField(
                    controller: pointsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: 'Barème', suffixText: 'pts')),
                const SizedBox(height: 12),
                InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: dueDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2030, 12, 31),
                    );
                    if (picked != null) setS(() => dueDate = picked);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                        border: Border.all(color: BuiTheme.lineGray),
                        borderRadius: BorderRadius.circular(8)),
                    child: Row(children: [
                      const Icon(Icons.calendar_today_outlined, size: 16),
                      const SizedBox(width: 8),
                      Text(
                          'Date limite : ${dueDate.day}/${dueDate.month}/${dueDate.year}'),
                    ]),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (titleCtrl.text.trim().isEmpty) return;
                      context.read<AppData>().addAssignment(Assignment(
                            id: '',
                            courseId: courseId,
                            title: titleCtrl.text.trim(),
                            type: type,
                            dueDate: dueDate,
                            totalPoints: double.tryParse(pointsCtrl.text) ?? 20,
                            instructions: instrCtrl.text.trim(),
                            isPublished: true,
                          ));
                      Navigator.pop(ctx);
                      showSnack(context, 'Devoir ajouté');
                    },
                    child: const Text('Créer'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _typeLabel(AssignmentType t) {
    switch (t) {
      case AssignmentType.tp:
        return 'Travaux Pratiques';
      case AssignmentType.exam:
        return 'Examen';
      case AssignmentType.quiz:
        return 'Quiz';
      case AssignmentType.project:
        return 'Projet';
    }
  }

  String _formatDate(DateTime d) => '${d.day.toString().padLeft(2, '0')}/'
      '${d.month.toString().padLeft(2, '0')}/${d.year}';
}
