import 'package:cloud_firestore/cloud_firestore.dart';

class DonorProfile {
  const DonorProfile({
    required this.uid,
    required this.name,
    required this.phone,
    required this.bloodGroup,
    required this.location,
    required this.age,
    required this.availabilityStatus,
    required this.totalDonations,
    required this.completedDonations,
    required this.acceptedRequests,
    required this.totalRequests,
    required this.avgResponseMinutes,
    required this.monthsActive,
    required this.reliabilityScore,
    required this.impactScore,
    this.lastDonationDate,
    this.nextEligibleDate,
    this.medicalNotes,
    this.latitude,
    this.longitude,
  });

  final String uid;
  final String name;
  final String phone;
  final String bloodGroup;
  final String location;
  final int age;
  final String availabilityStatus;
  final int totalDonations;
  final int completedDonations;
  final int acceptedRequests;
  final int totalRequests;
  final double avgResponseMinutes;
  final double monthsActive;
  final double reliabilityScore;
  final int impactScore;
  final DateTime? lastDonationDate;
  final DateTime? nextEligibleDate;
  final String? medicalNotes;
  final double? latitude;
  final double? longitude;

  bool get isAvailable => availabilityStatus == 'available';

  bool get isEligible =>
      nextEligibleDate == null || DateTime.now().isAfter(nextEligibleDate!);

  double get donationFrequency =>
      monthsActive > 0 ? totalDonations / monthsActive : 0;

  factory DonorProfile.fromMap(String uid, Map<String, dynamic> data) {
    return DonorProfile(
      uid: uid,
      name: data['name'] as String? ?? '',
      phone: data['phone'] as String? ?? '',
      bloodGroup: data['bloodGroup'] as String? ?? '',
      location: data['location'] as String? ?? '',
      age: (data['age'] as num?)?.toInt() ?? 0,
      availabilityStatus:
          data['availabilityStatus'] as String? ?? 'available',
      totalDonations: (data['totalDonations'] as num?)?.toInt() ?? 0,
      completedDonations: (data['completedDonations'] as num?)?.toInt() ?? 0,
      acceptedRequests: (data['acceptedRequests'] as num?)?.toInt() ?? 0,
      totalRequests: (data['totalRequests'] as num?)?.toInt() ?? 0,
      avgResponseMinutes:
          (data['avgResponseMinutes'] as num?)?.toDouble() ?? 0,
      monthsActive: (data['monthsActive'] as num?)?.toDouble() ?? 0,
      reliabilityScore: (data['reliabilityScore'] as num?)?.toDouble() ?? 0,
      impactScore: (data['impactScore'] as num?)?.toInt() ?? 0,
      lastDonationDate: (data['lastDonationDate'] as Timestamp?)?.toDate(),
      nextEligibleDate: (data['nextEligibleDate'] as Timestamp?)?.toDate(),
      medicalNotes: data['medicalNotes'] as String?,
      latitude: (data['latitude'] as num?)?.toDouble(),
      longitude: (data['longitude'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'name': name,
        'phone': phone,
        'bloodGroup': bloodGroup,
        'location': location,
        'age': age,
        'availabilityStatus': availabilityStatus,
        'totalDonations': totalDonations,
        'completedDonations': completedDonations,
        'acceptedRequests': acceptedRequests,
        'totalRequests': totalRequests,
        'avgResponseMinutes': avgResponseMinutes,
        'monthsActive': monthsActive,
        'reliabilityScore': reliabilityScore,
        'impactScore': impactScore,
        if (lastDonationDate != null)
          'lastDonationDate': Timestamp.fromDate(lastDonationDate!),
        if (nextEligibleDate != null)
          'nextEligibleDate': Timestamp.fromDate(nextEligibleDate!),
        'medicalNotes': medicalNotes,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
      };
}
