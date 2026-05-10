class Task {
  String titlu;
  String descriere;
  bool esteCompletat;
  String prioritate;
  DateTime? deadline;
  DateTime dataCreare;

  Task({
    required this.titlu,
    this.descriere = '',
    this.esteCompletat = false,
    this.prioritate = 'mediu',
    this.deadline,
    DateTime? dataCreare,
  }) : dataCreare = dataCreare ?? DateTime.now();
}