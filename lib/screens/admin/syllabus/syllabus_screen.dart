import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/app_data.dart';
import '../../../models/models.dart';
import '../../../utils/theme.dart';
import '../../../widgets/common.dart';

/// Écran de consultation et gestion du syllabus d'un cours.
class SyllabusScreen extends StatelessWidget {
  final String courseId;
  const SyllabusScreen({super.key, required this.courseId});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppData>();
    final course = data.courses.firstWhere((c) => c.id == courseId);
    final items = data.getCourseSyllabus(courseId);
    final completed = items.where((i) => i.isCompleted).length;

    return Scaffold(
      appBar: AppBar(
        title: Text('Syllabus – ${course.code}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showForm(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // Progression globale
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(course.name,
                    style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 4),
                Text(
                    '${course.totalHours}h · ${course.credits} crédits · ${course.semester}',
                    style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 12),
                HourProgressBar(
                  completed: completed.toDouble(),
                  total: items.length.toDouble(),
                  label: 'Chapitres couverts',
                ),
              ],
            ),
          ),
          // Liste des chapitres
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.list_alt_outlined,
                            size: 48,
                            color: BuiTheme.dustGray.withValues(alpha: 0.4)),
                        const SizedBox(height: 12),
                        Text('Aucun chapitre dans le syllabus',
                            style: Theme.of(context).textTheme.bodyMedium),
                        const SizedBox(height: 8),
                        TextButton.icon(
                          icon: const Icon(Icons.add),
                          label: const Text('Ajouter un chapitre'),
                          onPressed: () => _showForm(context),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (ctx, i) {
                      final item = items[i];
                      return Container(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 4),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: item.isCompleted
                                  ? BuiTheme.success.withValues(alpha: 0.3)
                                  : Theme.of(context).dividerColor),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Numéro de semaine
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: item.isCompleted
                                    ? BuiTheme.success.withValues(alpha: 0.1)
                                    : BuiTheme.navyDeep.withValues(alpha: 0.08),
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Text('S${item.weekNumber}',
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: item.isCompleted
                                          ? BuiTheme.success
                                          : BuiTheme.navyDeep)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.topic,
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineSmall
                                          ?.copyWith(fontSize: 14)),
                                  if (item.description.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(item.description,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall),
                                  ],
                                  if (item.resources.isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    ...item.resources.map((r) => Padding(
                                          padding:
                                              const EdgeInsets.only(top: 2),
                                          child: Row(children: [
                                            Icon(Icons.bookmark_outline,
                                                size: 12,
                                                color: BuiTheme.dustGray),
                                            const SizedBox(width: 4),
                                            Expanded(
                                                child: Text(r,
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .bodySmall
                                                        ?.copyWith(
                                                            fontStyle: FontStyle
                                                                .italic))),
                                          ]),
                                        )),
                                  ],
                                ],
                              ),
                            ),
                            Column(
                              children: [
                                // Toggle complétion
                                GestureDetector(
                                  onTap: () {
                                    item.isCompleted = !item.isCompleted;
                                    data.updateSyllabusItem(item);
                                  },
                                  child: Icon(
                                    item.isCompleted
                                        ? Icons.check_circle
                                        : Icons.radio_button_unchecked,
                                    color: item.isCompleted
                                        ? BuiTheme.success
                                        : BuiTheme.dustGray,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                GestureDetector(
                                  onTap: () async {
                                    final ok = await showDeleteDialog(
                                        context, item.topic);
                                    if (ok == true && context.mounted) {
                                      data.deleteSyllabusItem(item.id);
                                    }
                                  },
                                  child: Icon(Icons.delete_outline,
                                      size: 18, color: BuiTheme.dustGray),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _showForm(BuildContext context) {
    final topicCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    int week = 1;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding:
              EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Ajouter un chapitre',
                    style: Theme.of(ctx).textTheme.headlineMedium),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Text('Semaine : '),
                    DropdownButton<int>(
                      value: week,
                      items: List.generate(16, (i) => i + 1)
                          .map((n) =>
                              DropdownMenuItem(value: n, child: Text('S$n')))
                          .toList(),
                      onChanged: (v) => setS(() => week = v!),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                    controller: topicCtrl,
                    decoration: const InputDecoration(labelText: 'Thème'),
                    textCapitalization: TextCapitalization.sentences),
                const SizedBox(height: 12),
                TextFormField(
                    controller: descCtrl,
                    decoration: const InputDecoration(labelText: 'Description'),
                    maxLines: 2,
                    textCapitalization: TextCapitalization.sentences),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (topicCtrl.text.trim().isEmpty) return;
                      context.read<AppData>().addSyllabusItem(SyllabusItem(
                            id: '',
                            courseId: courseId,
                            weekNumber: week,
                            topic: topicCtrl.text.trim(),
                            description: descCtrl.text.trim(),
                          ));
                      Navigator.pop(ctx);
                      showSnack(context, 'Chapitre ajouté');
                    },
                    child: const Text('Ajouter'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
