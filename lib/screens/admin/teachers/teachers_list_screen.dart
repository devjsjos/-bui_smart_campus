import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/app_data.dart';
import '../../../models/teacher.dart';
import '../../../models/teacher.dart';
import '../../../utils/theme.dart';
import '../../../widgets/common.dart';
import 'teacher_form_screen.dart';
import 'teacher_detail_screen.dart';

/// Liste des enseignants avec recherche et filtres par département.
class TeachersListScreen extends StatefulWidget {
  const TeachersListScreen({super.key});

  @override
  State<TeachersListScreen> createState() => _TeachersListScreenState();
}

class _TeachersListScreenState extends State<TeachersListScreen> {
  String _search = '';
  String _filterDept = 'Tous';

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppData>();
    final depts = [
      'Tous',
      ...{...data.teachers.map((t) => t.department)}
    ];
    final filtered = data.teachers.where((t) {
      final q = _search.toLowerCase();
      return (q.isEmpty ||
              t.fullName.toLowerCase().contains(q) ||
              t.specialization.toLowerCase().contains(q)) &&
          (_filterDept == 'Tous' || t.department == _filterDept);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: Text('Enseignants (${data.totalTeachers})')),
      body: Column(
        children: [
          BuiSearchField(
              hint: 'Rechercher un enseignant...',
              onChanged: (v) => setState(() => _search = v)),
          FilterChips(
              options: depts,
              selected: _filterDept,
              onSelected: (v) => setState(() => _filterDept = v)),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text('Aucun résultat',
                        style: Theme.of(context).textTheme.bodyMedium))
                : ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (ctx, i) => _TeacherTile(teacher: filtered[i]),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add_teacher',
        onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const TeacherFormScreen())),
        child: const Icon(Icons.person_add_outlined),
      ),
    );
  }
}

class _TeacherTile extends StatelessWidget {
  final Teacher teacher;
  const _TeacherTile({required this.teacher});

  @override
  Widget build(BuildContext context) {
    final data = context.read<AppData>();
    return InkWell(
      onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => TeacherDetailScreen(teacherId: teacher.id))),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: BuiTheme.goldDeep.withValues(alpha: 0.15),
                shape: BoxShape.circle,
                border:
                    Border.all(color: BuiTheme.goldDeep.withValues(alpha: 0.3)),
              ),
              alignment: Alignment.center,
              child: Text('${teacher.firstName[0]}${teacher.lastName[0]}',
                  style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: BuiTheme.goldDeep)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(teacher.displayName,
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontSize: 14)),
                  Text(teacher.specialization,
                      style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 4),
                  StatusBadge(
                      label: teacher.department, color: BuiTheme.navyMid),
                ],
              ),
            ),
            PopupMenuButton<String>(
              icon: Icon(Icons.more_vert, color: BuiTheme.dustGray, size: 20),
              onSelected: (a) async {
                if (a == 'edit') {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => TeacherFormScreen(teacher: teacher)));
                } else {
                  final ok = await showDeleteDialog(context, teacher.fullName);
                  if (ok == true && context.mounted) {
                    data.deleteTeacher(teacher.id);
                    showSnack(context, 'Enseignant supprimé');
                  }
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(
                    value: 'edit',
                    child: Row(children: [
                      Icon(Icons.edit_outlined, size: 16),
                      SizedBox(width: 8),
                      Text('Modifier')
                    ])),
                PopupMenuItem(
                    value: 'delete',
                    child: Row(children: [
                      Icon(Icons.delete_outline,
                          size: 16, color: BuiTheme.danger),
                      const SizedBox(width: 8),
                      Text('Supprimer',
                          style: TextStyle(color: BuiTheme.danger))
                    ])),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
