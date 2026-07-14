import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/app_data.dart';
import '../../../models/teacher.dart';
import '../../../widgets/common.dart';

/// Formulaire de création et modification d'un enseignant.
class TeacherFormScreen extends StatefulWidget {
  final Teacher? teacher;
  const TeacherFormScreen({super.key, this.teacher});

  @override
  State<TeacherFormScreen> createState() => _TeacherFormScreenState();
}

class _TeacherFormScreenState extends State<TeacherFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _firstName,
      _lastName,
      _email,
      _phone,
      _spec,
      _hours;
  String _dept = 'Informatique';
  String _grade = 'Assistant';

  final _depts = ['Informatique', 'Gestion', 'Droit', 'Économie', 'Sciences'];
  final _grades = ['Assistant', 'Maître-Assistant', 'M.', 'Dr.', 'Prof.'];

  @override
  void initState() {
    super.initState();
    final t = widget.teacher;
    _firstName = TextEditingController(text: t?.firstName ?? '');
    _lastName = TextEditingController(text: t?.lastName ?? '');
    _email = TextEditingController(text: t?.email ?? '');
    _phone = TextEditingController(text: t?.phone ?? '');
    _spec = TextEditingController(text: t?.specialization ?? '');
    _hours = TextEditingController(text: t?.contractHours.toString() ?? '80');
    if (t != null) {
      _dept = t.department;
      _grade = t.grade;
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final data = context.read<AppData>();
    if (widget.teacher == null) {
      data.addTeacher(Teacher(
        id: '',
        firstName: _firstName.text.trim(),
        lastName: _lastName.text.trim(),
        email: _email.text.trim(),
        phone: _phone.text.trim(),
        department: _dept,
        specialization: _spec.text.trim(),
        grade: _grade,
        contractHours: int.tryParse(_hours.text) ?? 80,
        hireDate: DateTime.now(),
      ));
      showSnack(context, 'Enseignant ajouté');
    } else {
      final t = widget.teacher!;
      t.firstName = _firstName.text.trim();
      t.lastName = _lastName.text.trim();
      t.email = _email.text.trim();
      t.phone = _phone.text.trim();
      t.department = _dept;
      t.specialization = _spec.text.trim();
      t.grade = _grade;
      t.contractHours = int.tryParse(_hours.text) ?? 80;
      data.updateTeacher(t);
      showSnack(context, 'Enseignant mis à jour');
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.teacher != null;
    return Scaffold(
      appBar: AppBar(
          title: Text(
              isEditing ? 'Modifier l\'enseignant' : 'Ajouter un enseignant')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
                controller: _firstName,
                decoration: const InputDecoration(labelText: 'Prénom'),
                textCapitalization: TextCapitalization.words,
                validator: (v) => v!.trim().isEmpty ? 'Requis' : null),
            const SizedBox(height: 14),
            TextFormField(
                controller: _lastName,
                decoration: const InputDecoration(labelText: 'Nom de famille'),
                textCapitalization: TextCapitalization.words,
                validator: (v) => v!.trim().isEmpty ? 'Requis' : null),
            const SizedBox(height: 14),
            TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (v) => v!.trim().isEmpty ? 'Requis' : null),
            const SizedBox(height: 14),
            TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Téléphone'),
                validator: (v) => v!.trim().isEmpty ? 'Requis' : null),
            const SizedBox(height: 14),
            TextFormField(
                controller: _spec,
                decoration: const InputDecoration(labelText: 'Spécialisation'),
                textCapitalization: TextCapitalization.sentences,
                validator: (v) => v!.trim().isEmpty ? 'Requis' : null),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
                initialValue: _grade,
                decoration:
                    const InputDecoration(labelText: 'Grade académique'),
                items: _grades
                    .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                    .toList(),
                onChanged: (v) => setState(() => _grade = v!)),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
                initialValue: _dept,
                decoration: const InputDecoration(labelText: 'Département'),
                items: _depts
                    .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                    .toList(),
                onChanged: (v) => setState(() => _dept = v!)),
            const SizedBox(height: 14),
            TextFormField(
                controller: _hours,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Volume horaire contractuel',
                  suffixText: 'heures',
                ),
                validator: (v) =>
                    int.tryParse(v ?? '') == null ? 'Nombre invalide' : null),
            const SizedBox(height: 28),
            ElevatedButton(
                onPressed: _save,
                child:
                    Text(isEditing ? 'Enregistrer' : 'Ajouter l\'enseignant')),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    for (final c in [_firstName, _lastName, _email, _phone, _spec, _hours])
      c.dispose();
    super.dispose();
  }
}
