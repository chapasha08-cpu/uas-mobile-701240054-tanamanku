class Plant {
  final int? id;
  final String name;
  final String type;
  final String water;
  final String note;

  Plant({
    this.id,
    required this.name,
    required this.type,
    required this.water,
    required this.note,
  });

  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name, 'type': type, 'water': water, 'note': note};
  }

  factory Plant.fromMap(Map<String, dynamic> map) {
    return Plant(
      id: map['id'] as int?,
      name: map['name'] as String,
      type: map['type'] as String,
      water: map['water'] as String,
      note: map['note'] as String,
    );
  }
}
