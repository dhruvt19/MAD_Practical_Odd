class Attendance {
  final int? id;
  final int memberId;
  final DateTime checkInTime;
  final DateTime? checkOutTime;
  final String? notes;

  Attendance({
    this.id,
    required this.memberId,
    required this.checkInTime,
    this.checkOutTime,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'member_id': memberId,
      'check_in_time': checkInTime.toIso8601String(),
      'check_out_time': checkOutTime?.toIso8601String(),
      'notes': notes,
    };
  }

  factory Attendance.fromMap(Map<String, dynamic> map) {
    return Attendance(
      id: map['id'],
      memberId: map['member_id'] ?? 0,
      checkInTime: DateTime.parse(map['check_in_time']),
      checkOutTime: map['check_out_time'] != null
          ? DateTime.parse(map['check_out_time'])
          : null,
      notes: map['notes'],
    );
  }

  Duration? get duration {
    if (checkOutTime == null) return null;
    return checkOutTime!.difference(checkInTime);
  }
}
