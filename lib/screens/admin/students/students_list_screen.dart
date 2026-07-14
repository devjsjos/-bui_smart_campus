import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/app_data.dart';
import '../../../models/student.dart';
import '../../../utils/theme.dart';
import '../../../widgets/common.dart';
import 'student_form_screen.dart';
import 'student_detail_screen.dart';

/// Liste des étudiants avec recherche et filtres.
/// Accessible depuis l'onglet Étudiants du tableau de bord admin.
class StudentsListScreen extends StatefulWidget {
  const StudentsListScreen({super.key});

  @override
  State<StudentsListScreen> createState() => _StudentsListScreenState();
}

class _StudentsListScreenState extends State<StudentsListScreen> {
  String _searchQuery = '';
  String _filterDepartment = 'Tous';
  String _filterPromotion = 'Tous';

  List<Student> _filtered(List<Student> all) {
    return all.where((s) {
      final matchSearch = _searchQuery.isEmpty ||
          s.fullName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          s.email.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          s.matricule.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchDept =
          _filterDepartment == 'Tous' || s.department == _filterDepartment;
      final matchProm =
          _filterPromotion == 'Tous' || s.promotion == _filterPromotion;
      return matchSearch && matchDept && matchProm;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppData>();
    final departments = [
      'Tous',
      ...{...data.students.map((s) => s.department)}
    ];
    final promotions = ['Tous', 'L1', 'L2', 'L3', 'M1', 'M2'];
    final filtered = _filtered(data.students);

    return Scaffold(
      appBar: AppBar(
        title: Text('Étudiants (${data.totalStudents})'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list_outlined),
            onPressed: () => _showFilterSheet(context, departments, promotions),
          ),
        ],
      ),
      body: Column(
        children: [
          BuiSearchField(
            hint: 'Rechercher par nom, email ou matricule...',
            onChanged: (v) => setState(() => _searchQuery = v),
          ),
          // Filtres actifs
          if (_filterDepartment != 'Tous' || _filterPromotion != 'Tous')
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  if (_filterDepartment != 'Tous')
                    _ActiveFilter(_filterDepartment,
                        () => setState(() => _filterDepartment = 'Tous')),
                  if (_filterPromotion != 'Tous') ...[
                    const SizedBox(width: 6),
                    _ActiveFilter(_filterPromotion,
                        () => setState(() => _filterPromotion = 'Tous')),
                  ],
                ],
              ),
            ),
          // Résultat
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Row(
              children: [
                Text('${filtered.length} résultat(s)',
                    style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? _EmptyState(
                    message: _searchQuery.isEmpty
                        ? 'Aucun étudiant enregistré.\nAppuyez sur + pour en ajouter un.'
                        : 'Aucun résultat pour « $_searchQuery »',
                  )
                : ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (ctx, i) => _StudentTile(student: filtered[i]),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add_student',
        onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const StudentFormScreen())),
        child: const Icon(Icons.person_add_outlined),
      ),
    );
  }

  void _showFilterSheet(
      BuildContext context, List<String> depts, List<String> promos) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Filtres',
                  style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 16),
              Text('Département',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: depts
                    .map((d) => FilterChip(
                          label: Text(d),
                          selected: _filterDepartment == d,
                          onSelected: (_) {
                            setSheetState(() {});
                            setState(() => _filterDepartment = d);
                          },
                        ))
                    .toList(),
              ),
              const SizedBox(height: 14),
              Text('Promotion',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: promos
                    .map((p) => FilterChip(
                          label: Text(p),
                          selected: _filterPromotion == p,
                          onSelected: (_) {
                            setSheetState(() {});
                            setState(() => _filterPromotion = p);
                          },
                        ))
                    .toList(),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Appliquer'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StudentTile extends StatelessWidget {
  final Student student;
  const _StudentTile({required this.student});

  @override
  Widget build(BuildContext context) {
    final data = context.read<AppData>();
    // Couleur de l'avatar selon la première lettre
    final avatarColor = _avatarColor(student.firstName[0]);

    return InkWell(
      onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => StudentDetailScreen(studentId: student.id))),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: Theme.of(context).brightness == Brightness.dark
                ? BuiTheme.darkBorder
                : BuiTheme.lineGray,
          ),
        ),
        child: Row(
          children: [
            // Avatar avec initiales
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: avatarColor.withValues(alpha: 0.15),
                shape: BoxShape.circle,
                border: Border.all(color: avatarColor.withValues(alpha: 0.3)),
              ),
              alignment: Alignment.center,
              child: Text(
                '${student.firstName[0]}${student.lastName[0]}',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: avatarColor),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(student.fullName,
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontSize: 14)),
                  const SizedBox(height: 2),
                  Text(student.email,
                      style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      StatusBadge(
                          label: student.promotion, color: BuiTheme.navyMid),
                      const SizedBox(width: 6),
                      StatusBadge(
                          label: student.department, color: BuiTheme.goldDeep),
                    ],
                  ),
                ],
              ),
            ),
            // Menu contextuel
            PopupMenuButton<String>(
              icon: Icon(Icons.more_vert, color: BuiTheme.dustGray, size: 20),
              onSelected: (action) async {
                if (action == 'edit') {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => StudentFormScreen(student: student)));
                } else if (action == 'delete') {
                  final ok = await showDeleteDialog(context, student.fullName);
                  if (ok == true && context.mounted) {
                    data.deleteStudent(student.id);
                    showSnack(context, 'Étudiant supprimé');
                  }
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(
                    value: 'edit',
                    child: Row(children: [
                      Icon(Icons.edit_outlined, size: 16),
                      SizedBox(width: 8),
                      Text('Modifier'),
                    ])),
                PopupMenuItem(
                    value: 'delete',
                    child: Row(children: [
                      Icon(Icons.delete_outline,
                          size: 16, color: BuiTheme.danger),
                      const SizedBox(width: 8),
                      Text('Supprimer',
                          style: TextStyle(color: BuiTheme.danger)),
                    ])),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _avatarColor(String letter) {
    final colors = [
      BuiTheme.navyMid,
      BuiTheme.goldDeep,
      BuiTheme.success,
      BuiTheme.info,
      BuiTheme.warning,
      BuiTheme.danger,
    ];
    return colors[letter.codeUnitAt(0) % colors.length];
  }
}

class _ActiveFilter extends StatelessWidget {
  final String label;
  final VoidCallback onRemove;
  const _ActiveFilter(this.label, this.onRemove);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: BuiTheme.navyDeep,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 11,
                  color: Colors.white,
                  fontWeight: FontWeight.w500)),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onRemove,
            child: const Icon(Icons.close, size: 14, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String message;
  const _EmptyState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline,
              size: 56, color: BuiTheme.dustGray.withValues(alpha: 0.4)),
          const SizedBox(height: 16),
          Text(message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
