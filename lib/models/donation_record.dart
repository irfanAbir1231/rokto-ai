import 'package:cloud_firestore/cloud_firestore.dart';

class DonationRecord {
  const DonationRecord({
    required this.id,
    required this.donorId,
    required this.patientName,
    required this.location,
    required this.date,
    required this.status,
    this.responseTimeMinutes,
  });

  final String id;
  final String donorId;
  final String patientName;
  final String location;
  final DateTime date;
  final String status;
  final double? responseTimeMinutes;

  factory DonationRecord.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return DonationRecord(
      id: doc.id,
      donorId: data['donorId'] as String? ?? '',
      patientName: data['patientName'] as String? ?? '',
      location: data['location'] as String? ?? '',
      date: (data['date'] as Timestamp).toDate(),
      status: data['status'] as String? ?? 'pending',
      responseTimeMinutes: (data['responseTimeMinutes'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toMap() => {
        'donorId': donorId,
        'patientName': patientName,
        'location': location,
        'date': Timestamp.fromDate(date),
        'status': status,
        if (responseTimeMinutes != null)
          'responseTimeMinutes': responseTimeMinutes,
        'updatedAt': FieldValue.serverTimestamp(),
      };
}
