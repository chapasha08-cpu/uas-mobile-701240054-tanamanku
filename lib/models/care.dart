class Care {
  final int? id;
  final int plantId;
  final String plantName;
  final String activity;
  final String date;
  final String note;

  Care({
    this.id,
    required this.plantId,
    required this.plantName,
    required this.activity,
    required this.date,
    required this.note,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'plantId': plantId,
      'plantName': plantName,
      'activity': activity,
      'date': date,
      'note': note,
    };
  }

  factory Care.fromMap(Map<String, dynamic> map) {
    return Care(
      id: map['id'] as int?,
      plantId: map['plantId'] as int,
      plantName: map['plantName'] as String,
      activity: map['activity'] as String,
      date: map['date'] as String,
      note: map['note'] as String,
    );
  }
}
