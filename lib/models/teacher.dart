// Modèle représentant un enseignant de l'université BUI
class Teacher {
  String id;
  String firstName;
  String lastName;
  String email;
  String phone;
  String department;
  String specialization; // Spécialité de l'enseignant
  String grade; // Assistant, Maître-assistant, Professeur...
  int contractHours; // Heures prévues au contrat
  DateTime hireDate;
  bool isActive;

  Teacher({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.department,
    required this.specialization,
    required this.grade,
    required this.contractHours,
    required this.hireDate,
    this.isActive = true,
  });

  // Nom complet avec titre
  String get fullName => '$firstName $lastName';
  String get displayName => '$grade $firstName $lastName';
}
