import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/app_data.dart';
import '../../../models/models.dart';
import '../../../utils/theme.dart';
import '../../../widgets/common.dart';

/// Écran de gestion des présences pour un étudiant.
class AttendanceScreen extends StatefulWidget {
  final String studentId;
  const AttendanceScreen({super.key, required this.studentId});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  String? _selectedCourseId;

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppData>();
    final student = data.students.firstWhere((s) => s.id == widget.studentId);

    final studentCourses = data.courses
        .where((c) =>
            c.department == student.department &&
            c.promotion == student.promotion)
        .toList();

    _selectedCourseId ??=
        studentCourses.isNotEmpty ? studentCourses.first.id : null;

    final attendances = _selectedCourseId != null
        ? data.getStudentCourseAttendances(widget.studentId, _selectedCourseId!)
        : <Attendance>[];

    final absences = _selectedCourseId != null
        ? data.countUnjustifiedAbsences(widget.studentId, _selectedCourseId!)
        : 0;

    final eligible = _selectedCourseId != null
        ? data.isExamEligible(widget.studentId, _selectedCourseId!)
        : true;

    return Scaffold(
      appBar: AppBar(title: Text('Présences – ${student.firstName}')),
      body: Column(
        children: [
          // Sélecteur de cours
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: DropdownButtonFormField<String>(
              initialValue: _selectedCourseId,
              decoration: const InputDecoration(labelText: 'Cours'),
              items: studentCourses
                  .map((c) => DropdownMenuItem(
                        value: c.id,
                        child: Text('${c.code} – ${c.name}',
                            overflow: TextOverflow.ellipsis),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _selectedCourseId = v),
            ),
          ),
          // Indicateur d'éligibilité
          if (_selectedCourseId != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Row(
                children: [
                  AttendanceIndicator(absent: absences, eligible: eligible),
                ],
              ),
            ),
          // Liste des présences
          Expanded(
            child: attendances.isEmpty
                ? Center(
                    child: Text('Aucune présence enregistrée',
                        style: Theme.of(context).textTheme.bodyMedium),
                  )
                : ListView.builder(
                    itemCount: attendances.length,
                    itemBuilder: (ctx, i) {
                      final a = attendances[i];
                      return Container(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 4),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(8),
                          border:
                              Border.all(color: Theme.of(context).dividerColor),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              a.isPresent
                                  ? Icons.check_circle
                                  : a.isJustified
                                      ? Icons.info_outline
                                      : Icons.cancel_outlined,
                              color: a.isPresent
                                  ? BuiTheme.success
                                  : a.isJustified
                                      ? BuiTheme.warning
                                      : BuiTheme.danger,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(_formatDate(a.date),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                              fontWeight: FontWeight.w500)),
                                  if (a.reason != null)
                                    Text(a.reason!,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall),
                                ],
                              ),
                            ),
                            Text(
                              a.isPresent
                                  ? 'Présent'
                                  : a.isJustified
                                      ? 'Justifié'
                                      : 'Absent',
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: a.isPresent
                                      ? BuiTheme.success
                                      : a.isJustified
                                          ? BuiTheme.warning
                                          : BuiTheme.danger),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: _selectedCourseId != null
          ? FloatingActionButton(
              heroTag: 'add_attendance',
              onPressed: () => _showAttendanceForm(context),
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  void _showAttendanceForm(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _AttendanceFormSheet(
          studentId: widget.studentId, courseId: _selectedCourseId!),
    );
  }

  String _formatDate(DateTime d) => '${d.day.toString().padLeft(2, '0')}/'
      '${d.month.toString().padLeft(2, '0')}/'
      '${d.year}';
}

class _AttendanceFormSheet extends StatefulWidget {
  final String studentId;
  final String courseId;
  const _AttendanceFormSheet({required this.studentId, required this.courseId});

  @override
  State<_AttendanceFormSheet> createState() => _AttendanceFormSheetState();
}

class _AttendanceFormSheetState extends State<_AttendanceFormSheet> {
  bool _isPresent = true;
  bool _isJustified = false;
  final _reasonCtrl = TextEditingController();
  DateTime _date = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Enregistrer une présence',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 16),
            // Date
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(2024),
                  lastDate: DateTime.now(),
                );
                if (picked != null) setState(() => _date = picked);
              },
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  border: Border.all(color: BuiTheme.lineGray),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined, size: 16),
                    const SizedBox(width: 8),
                    Text('${_date.day.toString().padLeft(2, '0')}/'
                        '${_date.month.toString().padLeft(2, '0')}/'
                        '${_date.year}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            SwitchListTile(
              value: _isPresent,
              onChanged: (v) => setState(() => _isPresent = v),
              title: Text(_isPresent ? 'Présent' : 'Absent'),
              contentPadding: EdgeInsets.zero,
              activeThumbColor: BuiTheme.success,
            ),
            if (!_isPresent) ...[
              SwitchListTile(
                value: _isJustified,
                onChanged: (v) => setState(() => _isJustified = v),
                title: const Text('Absence justifiée'),
                contentPadding: EdgeInsets.zero,
                activeThumbColor: BuiTheme.warning,
              ),
              TextFormField(
                controller: _reasonCtrl,
                decoration:
                    const InputDecoration(labelText: 'Motif (facultatif)'),
              ),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  context.read<AppData>().addAttendance(Attendance(
                        id: '',
                        studentId: widget.studentId,
                        courseId: widget.courseId,
                        date: _date,
                        isPresent: _isPresent,
                        isJustified: _isJustified,
                        reason: _reasonCtrl.text.trim().isEmpty
                            ? null
                            : _reasonCtrl.text.trim(),
                      ));
                  Navigator.pop(context);
                  showSnack(context, 'Présence enregistrée');
                },
                child: const Text('Enregistrer'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
