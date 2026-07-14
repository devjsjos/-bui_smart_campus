// Modèle représentant un cours dispensé à l'université BUI
class Course {
  String id;
  String name;
  String code; // Ex: INFO201
  String department;
  String promotion; // Niveau ciblé
  String teacherId; // Référence à l'enseignant responsable
  int totalHours; // Volume horaire total prévu
  int credits; // Nombre de crédits ECTS
  String semester; // S1, S2
  String description;

  Course({
    required this.id,
    required this.name,
    required this.code,
    required this.department,
    required this.promotion,
    required this.teacherId,
    required this.totalHours,
    required this.credits,
    required this.semester,
    this.description = '',
  });
}
