import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/app_data.dart';
import '../../../models/student.dart';
import '../../../models/models.dart';
import '../../../widgets/common.dart';

/// Formulaire d'ajout/modification d'une note pour un étudiant.
class GradeFormScreen extends StatefulWidget {
  final String studentId;
  final Grade? grade;
  const GradeFormScreen({super.key, required this.studentId, this.grade});

  @override
  State<GradeFormScreen> createState() => _GradeFormScreenState();
}

class _GradeFormScreenState extends State<GradeFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ccCtrl = TextEditingController();
  final _examCtrl = TextEditingController();
  String? _courseId;
  String _semester = 'S1';

  @override
  void initState() {
    super.initState();
    if (widget.grade != null) {
      _courseId = widget.grade!.courseId;
      _semester = widget.grade!.semester;
      _ccCtrl.text = widget.grade!.continuousAssessment?.toString() ?? '';
      _examCtrl.text = widget.grade!.examGrade?.toString() ?? '';
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    if (_courseId == null) {
      showSnack(context, 'Veuillez sélectionner un cours', success: false);
      return;
    }
    final data = context.read<AppData>();
    final cc = double.tryParse(_ccCtrl.text);
    final exam = double.tryParse(_examCtrl.text);

    if (widget.grade == null) {
      data.addGrade(Grade(
        id: '',
        studentId: widget.studentId,
        courseId: _courseId!,
        continuousAssessment: cc,
        examGrade: exam,
        academicYear: '2024-2025',
        semester: _semester,
      ));
      showSnack(context, 'Note ajoutée');
    } else {
      widget.grade!.courseId = _courseId!;
      widget.grade!.continuousAssessment = cc;
      widget.grade!.examGrade = exam;
      widget.grade!.semester = _semester;
      data.updateGrade(widget.grade!);
      showSnack(context, 'Note mise à jour');
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppData>();
    return Scaffold(
      appBar: AppBar(
          title: Text(
              widget.grade == null ? 'Ajouter une note' : 'Modifier la note')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<String>(
              initialValue: _courseId,
              decoration: const InputDecoration(labelText: 'Cours'),
              hint: const Text('Sélectionner un cours'),
              items: data.courses
                  .map((c) => DropdownMenuItem(
                        value: c.id,
                        child: Text('${c.code} – ${c.name}',
                            overflow: TextOverflow.ellipsis),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _courseId = v),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _semester,
              decoration: const InputDecoration(labelText: 'Semestre'),
              items: ['S1', 'S2']
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) => setState(() => _semester = v!),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _ccCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Note de contrôle continu (/20)',
                suffixText: '/20',
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return null;
                final n = double.tryParse(v);
                if (n == null || n < 0 || n > 20) return 'Entre 0 et 20';
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _examCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Note d\'examen (/20)',
                suffixText: '/20',
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return null;
                final n = double.tryParse(v);
                if (n == null || n < 0 || n > 20) return 'Entre 0 et 20';
                return null;
              },
            ),
            const SizedBox(height: 28),
            ElevatedButton(
              onPressed: _save,
              child: Text(widget.grade == null
                  ? 'Enregistrer la note'
                  : 'Mettre à jour'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _ccCtrl.dispose();
    _examCtrl.dispose();
    super.dispose();
  }
}
