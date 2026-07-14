import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/app_data.dart';
import '../../../models/student.dart';
import '../../../widgets/common.dart';

/// Formulaire d'ajout et de modification d'un étudiant.
/// Reçoit un [student] optionnel (mode édition) ou null (mode création).
class StudentFormScreen extends StatefulWidget {
  final Student? student;
  const StudentFormScreen({super.key, this.student});

  @override
  State<StudentFormScreen> createState() => _StudentFormScreenState();
}

class _StudentFormScreenState extends State<StudentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _firstName, _lastName, _email, _phone;
  String _department = 'Informatique';
  String _promotion = 'L1';

  final _departments = [
    'Informatique',
    'Gestion',
    'Droit',
    'Économie',
    'Sciences'
  ];
  final _promotions = ['L1', 'L2', 'L3', 'M1', 'M2'];

  @override
  void initState() {
    super.initState();
    final s = widget.student;
    _firstName = TextEditingController(text: s?.firstName ?? '');
    _lastName = TextEditingController(text: s?.lastName ?? '');
    _email = TextEditingController(text: s?.email ?? '');
    _phone = TextEditingController(text: s?.phone ?? '');
    if (s != null) {
      _department = s.department;
      _promotion = s.promotion;
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final data = context.read<AppData>();
    if (widget.student == null) {
      // Création
      data.addStudent(Student(
        id: '',
        firstName: _firstName.text.trim(),
        lastName: _lastName.text.trim(),
        email: _email.text.trim(),
        phone: _phone.text.trim(),
        department: _department,
        promotion: _promotion,
        enrollmentDate: DateTime.now(),
      ));
      showSnack(context, 'Étudiant inscrit avec succès');
    } else {
      // Mise à jour
      final updated = widget.student!;
      updated.firstName = _firstName.text.trim();
      updated.lastName = _lastName.text.trim();
      updated.email = _email.text.trim();
      updated.phone = _phone.text.trim();
      updated.department = _department;
      updated.promotion = _promotion;
      data.updateStudent(updated);
      showSnack(context, 'Informations mises à jour');
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.student != null;
    return Scaffold(
      appBar: AppBar(
        title:
            Text(isEditing ? 'Modifier l\'étudiant' : 'Inscrire un étudiant'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Prénom
            TextFormField(
              controller: _firstName,
              decoration: const InputDecoration(labelText: 'Prénom'),
              textCapitalization: TextCapitalization.words,
              validator: (v) => v == null || v.trim().isEmpty ? 'Requis' : null,
            ),
            const SizedBox(height: 14),
            // Nom
            TextFormField(
              controller: _lastName,
              decoration: const InputDecoration(labelText: 'Nom de famille'),
              textCapitalization: TextCapitalization.words,
              validator: (v) => v == null || v.trim().isEmpty ? 'etud Requis' : null,
            ),
            const SizedBox(height: 14),
            // Email
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email institutionnel',
                prefixIcon: Icon(Icons.alternate_email, size: 18),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Requis';
                if (!v.contains('@')) return 'Email invalide';
                return null;
              },
            ),
            const SizedBox(height: 14),
            // Téléphone
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Téléphone',
                prefixIcon: Icon(Icons.phone_outlined, size: 18),
              ),
              validator: (v) => v == null || v.trim().isEmpty ? 'Requis' : null,
            ),
            const SizedBox(height: 14),
            // Département
            DropdownButtonFormField<String>(
              initialValue: _department,
              decoration: const InputDecoration(labelText: 'Département'),
              items: _departments
                  .map((d) => DropdownMenuItem(
                        value: d,
                        child: Text(d),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _department = v!),
            ),
            const SizedBox(height: 14),
            // Promotion
            DropdownButtonFormField<String>(
              initialValue: _promotion,
              decoration:
                  const InputDecoration(labelText: 'Niveau / Promotion'),
              items: _promotions
                  .map((p) => DropdownMenuItem(
                        value: p,
                        child: Text(p),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _promotion = v!),
            ),
            const SizedBox(height: 28),
            ElevatedButton(
              onPressed: _save,
              child: Text(isEditing
                  ? 'Enregistrer les modifications'
                  : 'Inscrire l\'étudiant'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }
}
