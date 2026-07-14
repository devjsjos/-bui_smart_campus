import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/app_data.dart';
import '../../../models/course.dart';
import '../../../models/teacher.dart';
import '../../../utils/theme.dart';
import '../../../widgets/common.dart';
import '../syllabus/syllabus_screen.dart';
import '../assignments/assignments_screen.dart';

/// Liste de tous les cours avec accès au syllabus et aux devoirs.
class CoursesListScreen extends StatefulWidget {
  const CoursesListScreen({super.key});

  @override
  State<CoursesListScreen> createState() => _CoursesListScreenState();
}

class _CoursesListScreenState extends State<CoursesListScreen> {
  String _search = '';
  String _filterDept = 'Tous';

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppData>();
    final depts = [
      'Tous',
      ...{...data.courses.map((c) => c.department)}
    ];
    final filtered = data.courses.where((c) {
      return (_search.isEmpty ||
              c.name.toLowerCase().contains(_search.toLowerCase()) ||
              c.code.toLowerCase().contains(_search.toLowerCase())) &&
          (_filterDept == 'Tous' || c.department == _filterDept);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: Text('Cours (${data.totalCourses})')),
      body: Column(
        children: [
          BuiSearchField(
              hint: 'Rechercher un cours...',
              onChanged: (v) => setState(() => _search = v)),
          FilterChips(
              options: depts,
              selected: _filterDept,
              onSelected: (v) => setState(() => _filterDept = v)),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text('Aucun cours',
                        style: Theme.of(context).textTheme.bodyMedium))
                : ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (ctx, i) => _CourseTile(course: filtered[i]),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add_course',
        onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const CourseFormScreen())),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _CourseTile extends StatelessWidget {
  final Course course;
  const _CourseTile({required this.course});

  @override
  Widget build(BuildContext context) {
    final data = context.read<AppData>();
    Teacher? teacher;
    try {
      teacher = data.teachers.firstWhere((t) => t.id == course.teacherId);
    } catch (_) {}

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: BuiTheme.info.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.book_outlined,
                      color: BuiTheme.info, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(course.name,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontSize: 14)),
                      const SizedBox(height: 4),
                      if (teacher != null)
                        Text(teacher.displayName,
                            style: Theme.of(context).textTheme.bodySmall),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          StatusBadge(
                              label: course.code, color: BuiTheme.navyMid),
                          StatusBadge(
                              label: course.promotion,
                              color: BuiTheme.goldDeep),
                          StatusBadge(
                              label: '${course.totalHours}h',
                              color: BuiTheme.info),
                          StatusBadge(
                              label: '${course.credits} crédits',
                              color: BuiTheme.success),
                        ],
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  icon:
                      Icon(Icons.more_vert, color: BuiTheme.dustGray, size: 20),
                  onSelected: (a) async {
                    if (a == 'edit') {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  CourseFormScreen(course: course)));
                    } else if (a == 'syllabus') {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  SyllabusScreen(courseId: course.id)));
                    } else if (a == 'assignments') {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  AssignmentsScreen(courseId: course.id)));
                    } else {
                      final ok = await showDeleteDialog(context, course.name);
                      if (ok == true && context.mounted) {
                        data.deleteCourse(course.id);
                        showSnack(context, 'Cours supprimé');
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
                    const PopupMenuItem(
                        value: 'syllabus',
                        child: Row(children: [
                          Icon(Icons.list_alt_outlined, size: 16),
                          SizedBox(width: 8),
                          Text('Syllabus')
                        ])),
                    const PopupMenuItem(
                        value: 'assignments',
                        child: Row(children: [
                          Icon(Icons.assignment_outlined, size: 16),
                          SizedBox(width: 8),
                          Text('Devoirs')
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
        ],
      ),
    );
  }
}

/// Formulaire de création / modification d'un cours.
class CourseFormScreen extends StatefulWidget {
  final Course? course;
  const CourseFormScreen({super.key, this.course});

  @override
  State<CourseFormScreen> createState() => _CourseFormScreenState();
}

class _CourseFormScreenState extends State<CourseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _name, _code, _hours, _credits, _desc;
  String _dept = 'Informatique';
  String _promotion = 'L1';
  String _semester = 'S1';
  String? _teacherId;

  final _depts = ['Informatique', 'Gestion', 'Droit', 'Économie', 'Sciences'];
  final _promos = ['L1', 'L2', 'L3', 'M1', 'M2'];

  @override
  void initState() {
    super.initState();
    final c = widget.course;
    _name = TextEditingController(text: c?.name ?? '');
    _code = TextEditingController(text: c?.code ?? '');
    _hours = TextEditingController(text: c?.totalHours.toString() ?? '30');
    _credits = TextEditingController(text: c?.credits.toString() ?? '3');
    _desc = TextEditingController(text: c?.description ?? '');
    if (c != null) {
      _dept = c.department;
      _promotion = c.promotion;
      _semester = c.semester;
      _teacherId = c.teacherId;
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final data = context.read<AppData>();
    if (widget.course == null) {
      data.addCourse(Course(
        id: '',
        name: _name.text.trim(),
        code: _code.text.trim(),
        department: _dept,
        promotion: _promotion,
        teacherId: _teacherId ??
            (data.teachers.isNotEmpty ? data.teachers.first.id : ''),
        totalHours: int.tryParse(_hours.text) ?? 30,
        credits: int.tryParse(_credits.text) ?? 3,
        semester: _semester,
        description: _desc.text.trim(),
      ));
      showSnack(context, 'Cours créé');
    } else {
      final c = widget.course!;
      c.name = _name.text.trim();
      c.code = _code.text.trim();
      c.department = _dept;
      c.promotion = _promotion;
      c.teacherId = _teacherId ?? c.teacherId;
      c.totalHours = int.tryParse(_hours.text) ?? 30;
      c.credits = int.tryParse(_credits.text) ?? 3;
      c.semester = _semester;
      c.description = _desc.text.trim();
      data.updateCourse(c);
      showSnack(context, 'Cours mis à jour');
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppData>();
    final isEditing = widget.course != null;
    return Scaffold(
      appBar: AppBar(
          title: Text(isEditing ? 'Modifier le cours' : 'Créer un cours')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
                controller: _name,
                decoration:
                    const InputDecoration(labelText: 'Intitulé du cours'),
                textCapitalization: TextCapitalization.sentences,
                validator: (v) => v!.trim().isEmpty ? 'Requis' : null),
            const SizedBox(height: 14),
            TextFormField(
                controller: _code,
                decoration: const InputDecoration(
                    labelText: 'Code du cours (ex: INFO201)'),
                textCapitalization: TextCapitalization.characters,
                validator: (v) => v!.trim().isEmpty ? 'Requis' : null),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
                initialValue: _dept,
                decoration: const InputDecoration(labelText: 'Département'),
                items: _depts
                    .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                    .toList(),
                onChanged: (v) => setState(() => _dept = v!)),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
                initialValue: _promotion,
                decoration: const InputDecoration(labelText: 'Niveau cible'),
                items: _promos
                    .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                    .toList(),
                onChanged: (v) => setState(() => _promotion = v!)),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
                initialValue: _semester,
                decoration: const InputDecoration(labelText: 'Semestre'),
                items: ['S1', 'S2']
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (v) => setState(() => _semester = v!)),
            const SizedBox(height: 14),
            // Sélection de l'enseignant responsable
            DropdownButtonFormField<String>(
                initialValue: _teacherId ??
                    (data.teachers.isNotEmpty ? data.teachers.first.id : null),
                decoration:
                    const InputDecoration(labelText: 'Enseignant responsable'),
                items: data.teachers
                    .map((t) => DropdownMenuItem(
                        value: t.id, child: Text(t.displayName)))
                    .toList(),
                onChanged: (v) => setState(() => _teacherId = v)),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                      controller: _hours,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'Heures totales'),
                      validator: (v) =>
                          int.tryParse(v ?? '') == null ? 'Invalide' : null),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                      controller: _credits,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Crédits'),
                      validator: (v) =>
                          int.tryParse(v ?? '') == null ? 'Invalide' : null),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextFormField(
                controller: _desc,
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences),
            const SizedBox(height: 28),
            ElevatedButton(
                onPressed: _save,
                child: Text(isEditing ? 'Enregistrer' : 'Créer le cours')),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    for (final c in [_name, _code, _hours, _credits, _desc]) c.dispose();
    super.dispose();
  }
}
