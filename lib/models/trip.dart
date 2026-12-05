class Trip {
  const Trip({
    required this.destination,
    required this.startDate,
    required this.endDate,
    required this.notes,
  });

  final String destination;
  final DateTime startDate;
  final DateTime endDate;
  final String notes;

  // Pour sauvegarder : objet → Map
  Map<String, dynamic> toJson() => {
        'destination': destination,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'notes': notes,
      };

  // Pour recharger : Map → objet
  factory Trip.fromJson(Map<String, dynamic> json) {
    return Trip(
      destination: json['destination'],
      startDate: DateTime.parse(json['startDate']),
      endDate: DateTime.parse(json['endDate']),
      notes: json['notes'],
    );
  }
}