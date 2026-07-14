// Modèle représentant un étudiant de l'université BUI
class Student {
  String id;
  String firstName;
  String lastName;
  String email;
  String phone;
  String department; // Ex: Informatique, Gestion, Droit...
  String promotion; // L1, L2, L3, M1, M2
  String photoUrl;
  DateTime enrollmentDate;
  bool isActive;

  Student({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.department,
    required this.promotion,
    this.photoUrl = '',
    required this.enrollmentDate,
    this.isActive = true,
  });

  // Nom complet de l'étudiant
  String get fullName => '$firstName $lastName';

  // Matricule lisible (ex: BUI-2024-001)
  String get matricule => 'BUI-${enrollmentDate.year}-$id';
}
