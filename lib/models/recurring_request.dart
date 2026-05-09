class RecurringRequest {
  const RecurringRequest({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.bloodGroup,
    required this.frequencyDays,
    required this.createdAt,
    this.nextSessionDate,
    this.notes = '',
    this.isActive = true,
  });

  final String id;
  final String patientId;
  final String patientName;
  final String bloodGroup;
  final int frequencyDays;
  final DateTime createdAt;
  final DateTime? nextSessionDate;
  final String notes;
  final bool isActive;

  factory RecurringRequest.fromJson(Map<String, dynamic> json) {
    return RecurringRequest(
      id: json['id'] as String,
      patientId: json['patientId'] as String,
      patientName: json['patientName'] as String,
      bloodGroup: json['bloodGroup'] as String,
      frequencyDays: json['frequencyDays'] as int,
      createdAt: DateTime.parse(json['createdAt'] as String),
      nextSessionDate: json['nextSessionDate'] != null
          ? DateTime.parse(json['nextSessionDate'] as String)
          : null,
      notes: json['notes'] as String? ?? '',
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'patientId': patientId,
        'patientName': patientName,
        'bloodGroup': bloodGroup,
        'frequencyDays': frequencyDays,
        'createdAt': createdAt.toIso8601String(),
        'nextSessionDate': nextSessionDate?.toIso8601String(),
        'notes': notes,
        'isActive': isActive,
      };

  RecurringRequest copyWith({
    DateTime? nextSessionDate,
    bool? isActive,
    String? notes,
  }) =>
      RecurringRequest(
        id: id,
        patientId: patientId,
        patientName: patientName,
        bloodGroup: bloodGroup,
        frequencyDays: frequencyDays,
        createdAt: createdAt,
        nextSessionDate: nextSessionDate ?? this.nextSessionDate,
        notes: notes ?? this.notes,
        isActive: isActive ?? this.isActive,
      );
}
