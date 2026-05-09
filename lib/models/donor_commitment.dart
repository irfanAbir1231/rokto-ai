class DonorCommitment {
  const DonorCommitment({
    required this.id,
    required this.donorId,
    required this.donorName,
    required this.requestId,
    required this.bloodGroup,
    required this.joinedAt,
    this.assignedDate,
    this.isActive = true,
  });

  final String id;
  final String donorId;
  final String donorName;
  final String requestId;
  final String bloodGroup;
  final DateTime joinedAt;
  final DateTime? assignedDate;
  final bool isActive;

  factory DonorCommitment.fromJson(Map<String, dynamic> json) {
    return DonorCommitment(
      id: json['id'] as String,
      donorId: json['donorId'] as String,
      donorName: json['donorName'] as String,
      requestId: json['requestId'] as String,
      bloodGroup: json['bloodGroup'] as String,
      joinedAt: DateTime.parse(json['joinedAt'] as String),
      assignedDate: json['assignedDate'] != null
          ? DateTime.parse(json['assignedDate'] as String)
          : null,
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'donorId': donorId,
        'donorName': donorName,
        'requestId': requestId,
        'bloodGroup': bloodGroup,
        'joinedAt': joinedAt.toIso8601String(),
        'assignedDate': assignedDate?.toIso8601String(),
        'isActive': isActive,
      };

  DonorCommitment copyWith({DateTime? assignedDate, bool? isActive}) =>
      DonorCommitment(
        id: id,
        donorId: donorId,
        donorName: donorName,
        requestId: requestId,
        bloodGroup: bloodGroup,
        joinedAt: joinedAt,
        assignedDate: assignedDate ?? this.assignedDate,
        isActive: isActive ?? this.isActive,
      );
}
