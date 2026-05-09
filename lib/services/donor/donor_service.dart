import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../models/donation_record.dart';
import '../../models/donor_profile.dart';

class DonorMatch {
  const DonorMatch({
    required this.donor,
    required this.score,
    required this.reasons,
    this.distanceKm,
  });

  final DonorProfile donor;
  final double score;
  final List<String> reasons;
  final double? distanceKm;

  int get scorePercent => (score * 100).round().clamp(0, 100).toInt();
}

class DonorService {
  DonorService({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  CollectionReference get _profiles => _firestore.collection('donor_profiles');
  CollectionReference get _donations => _firestore.collection('donations');

  Stream<DonorProfile?> donorProfileStream(String uid) {
    return _profiles.doc(uid).snapshots().map((snap) => snap.exists
        ? DonorProfile.fromMap(uid, snap.data() as Map<String, dynamic>)
        : null);
  }

  Stream<List<DonationRecord>> pastDonationsStream(String uid) {
    return _donations
        .where('donorId', isEqualTo: uid)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(DonationRecord.fromDoc).toList());
  }

  Stream<List<DonorMatch>> topDonorMatchesStream({
    required String bloodGroup,
    required String requestLocation,
    double? requestLatitude,
    double? requestLongitude,
    int limit = 5,
  }) {
    final compatibleGroups = compatibleDonorGroupsFor(bloodGroup);

    if (compatibleGroups.isEmpty) {
      return Stream.value(const []);
    }

    return _profiles
        .where('bloodGroup', whereIn: compatibleGroups.toList())
        .snapshots()
        .map((snap) {
      final matches = snap.docs
          .map(
            (doc) => DonorProfile.fromMap(
              doc.id,
              doc.data() as Map<String, dynamic>,
            ),
          )
          .where((donor) => donor.isAvailable && donor.isEligible)
          .map(
            (donor) => scoreDonorMatch(
              donor: donor,
              requestedBloodGroup: bloodGroup,
              requestLocation: requestLocation,
              requestLatitude: requestLatitude,
              requestLongitude: requestLongitude,
            ),
          )
          .toList()
        ..sort((a, b) => b.score.compareTo(a.score));

      return matches.take(limit).toList();
    });
  }

  Future<List<DonorMatch>> topDonorMatches({
    required String bloodGroup,
    required String requestLocation,
    double? requestLatitude,
    double? requestLongitude,
    int limit = 5,
  }) {
    return topDonorMatchesStream(
      bloodGroup: bloodGroup,
      requestLocation: requestLocation,
      requestLatitude: requestLatitude,
      requestLongitude: requestLongitude,
      limit: limit,
    ).first;
  }

  Future<void> saveDonorProfile({
    required String name,
    required String phone,
    required String bloodGroup,
    required String location,
    required int age,
    required bool available,
    String? lastDonationDateStr,
    String? medicalNotes,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('No authenticated user.');

    final uid = user.uid;
    final ref = _profiles.doc(uid);
    final existing = await ref.get();

    DateTime? lastDonationDate;
    if (lastDonationDateStr != null && lastDonationDateStr.isNotEmpty) {
      lastDonationDate = DateTime.tryParse(lastDonationDateStr);
    }

    final nextEligibleDate = calculateNextEligibleDate(lastDonationDate);

    final data = <String, dynamic>{
      'uid': uid,
      'name': name,
      'phone': phone,
      'bloodGroup': bloodGroup,
      'location': location,
      'age': age,
      'availabilityStatus': available ? 'available' : 'unavailable',
      'medicalNotes': medicalNotes ?? '',
      'updatedAt': FieldValue.serverTimestamp(),
      if (lastDonationDate != null)
        'lastDonationDate': Timestamp.fromDate(lastDonationDate),
      if (nextEligibleDate != null)
        'nextEligibleDate': Timestamp.fromDate(nextEligibleDate),
    };

    if (!existing.exists) {
      data['createdAt'] = FieldValue.serverTimestamp();
      data['totalDonations'] = 0;
      data['completedDonations'] = 0;
      data['acceptedRequests'] = 0;
      data['totalRequests'] = 0;
      data['avgResponseMinutes'] = 0.0;
      data['monthsActive'] = 0.0;
      data['reliabilityScore'] = 0.0;
      data['impactScore'] = 0;
    }

    final batch = _firestore.batch();
    batch.set(ref, data, SetOptions(merge: true));
    batch.set(
      _firestore.collection('users').doc(uid),
      {'uid': uid, 'role': 'donor', 'updatedAt': FieldValue.serverTimestamp()},
      SetOptions(merge: true),
    );
    await batch.commit();
  }

  Future<void> updateAvailability(String uid, String status) async {
    await _profiles.doc(uid).update({
      'availabilityStatus': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<String> recordDonationEvent({
    required String donorId,
    required String patientName,
    required String location,
    required DateTime date,
    required String status,
    double? responseTimeMinutes,
  }) async {
    final docRef = await _donations.add({
      'donorId': donorId,
      'patientName': patientName,
      'location': location,
      'date': Timestamp.fromDate(date),
      'status': status,
      if (responseTimeMinutes != null)
        'responseTimeMinutes': responseTimeMinutes,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await updateAfterDonationEvent(donorId);
    return docRef.id;
  }

  Future<void> updateDonationStatus(
    String donationId,
    String status,
    String donorId,
  ) async {
    await _donations.doc(donationId).update({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await updateAfterDonationEvent(donorId);
  }

  Future<void> updateAfterDonationEvent(String donorId) async {
    final profileRef = _profiles.doc(donorId);
    final profileSnap = await profileRef.get();
    if (!profileSnap.exists) return;

    final profileData = profileSnap.data() as Map<String, dynamic>;
    final createdAt =
        (profileData['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now();

    final donationsSnap =
        await _donations.where('donorId', isEqualTo: donorId).get();

    int totalRequests = donationsSnap.docs.length;
    int acceptedRequests = 0;
    int completedDonations = 0;
    double totalResponseMinutes = 0;
    int responseCount = 0;
    DateTime? lastDonationDate;

    for (final doc in donationsSnap.docs) {
      final d = doc.data() as Map<String, dynamic>;
      final status = d['status'] as String? ?? '';
      final responseTime = (d['responseTimeMinutes'] as num?)?.toDouble();
      final date = (d['date'] as Timestamp?)?.toDate();

      if (status == 'accepted' || status == 'completed') {
        acceptedRequests++;
      }
      if (status == 'completed') {
        completedDonations++;
        if (date != null &&
            (lastDonationDate == null || date.isAfter(lastDonationDate))) {
          lastDonationDate = date;
        }
      }
      if (responseTime != null) {
        totalResponseMinutes += responseTime;
        responseCount++;
      }
    }

    final avgResponseMinutes =
        responseCount > 0 ? totalResponseMinutes / responseCount : 0.0;
    final monthsActive =
        DateTime.now().difference(createdAt).inDays / 30.0;
    final totalDonations = completedDonations;

    final reliabilityScore = calculateReliabilityScore(
      totalDonations: totalDonations,
      monthsActive: monthsActive,
      acceptedRequests: acceptedRequests,
      totalRequests: totalRequests,
      avgResponseMinutes: avgResponseMinutes,
      completedDonations: completedDonations,
    );

    final nextEligibleDate = calculateNextEligibleDate(lastDonationDate);

    final updateData = <String, dynamic>{
      'totalDonations': totalDonations,
      'completedDonations': completedDonations,
      'acceptedRequests': acceptedRequests,
      'totalRequests': totalRequests,
      'avgResponseMinutes': avgResponseMinutes,
      'monthsActive': monthsActive,
      'reliabilityScore': reliabilityScore,
      'impactScore': totalDonations * 3,
      'updatedAt': FieldValue.serverTimestamp(),
      if (lastDonationDate != null)
        'lastDonationDate': Timestamp.fromDate(lastDonationDate),
      if (nextEligibleDate != null)
        'nextEligibleDate': Timestamp.fromDate(nextEligibleDate),
    };

    await profileRef.update(updateData);
  }

  static double calculateReliabilityScore({
    required int totalDonations,
    required double monthsActive,
    required int acceptedRequests,
    required int totalRequests,
    required double avgResponseMinutes,
    required int completedDonations,
  }) {
    final donationFrequency =
        (monthsActive > 0 ? totalDonations / monthsActive : 0.0)
            .clamp(0.0, 1.0);
    final acceptanceRate =
        totalRequests > 0 ? acceptedRequests / totalRequests : 0.0;
    final completionRate =
        acceptedRequests > 0 ? completedDonations / acceptedRequests : 0.0;

    final double responseSpeedScore;
    if (avgResponseMinutes == 0 || avgResponseMinutes < 5) {
      responseSpeedScore = avgResponseMinutes == 0 ? 0.0 : 1.0;
    } else if (avgResponseMinutes < 30) {
      responseSpeedScore = 0.7;
    } else if (avgResponseMinutes < 120) {
      responseSpeedScore = 0.4;
    } else {
      responseSpeedScore = 0.1;
    }

    final raw = (0.35 * donationFrequency) +
        (0.30 * acceptanceRate) +
        (0.20 * responseSpeedScore) +
        (0.15 * completionRate);

    return (raw * 100).clamp(0.0, 100.0);
  }

  static DateTime? calculateNextEligibleDate(DateTime? lastDonationDate) {
    if (lastDonationDate == null) return null;
    return lastDonationDate.add(const Duration(days: 90));
  }

  static Set<String> compatibleDonorGroupsFor(String recipientBloodGroup) {
    switch (recipientBloodGroup.trim().toUpperCase()) {
      case 'O-':
        return {'O-'};
      case 'O+':
        return {'O-', 'O+'};
      case 'A-':
        return {'O-', 'A-'};
      case 'A+':
        return {'O-', 'O+', 'A-', 'A+'};
      case 'B-':
        return {'O-', 'B-'};
      case 'B+':
        return {'O-', 'O+', 'B-', 'B+'};
      case 'AB-':
        return {'O-', 'A-', 'B-', 'AB-'};
      case 'AB+':
        return {'O-', 'O+', 'A-', 'A+', 'B-', 'B+', 'AB-', 'AB+'};
      default:
        return {};
    }
  }

  static DonorMatch scoreDonorMatch({
    required DonorProfile donor,
    required String requestedBloodGroup,
    required String requestLocation,
    double? requestLatitude,
    double? requestLongitude,
  }) {
    final exactBloodGroup =
        donor.bloodGroup.toUpperCase() == requestedBloodGroup.toUpperCase();
    final bloodScore = exactBloodGroup ? 1.0 : 0.85;
    final distanceKm = _distanceKm(
      requestLatitude,
      requestLongitude,
      donor.latitude,
      donor.longitude,
    );
    final proximityScore = distanceKm == null
        ? _locationTextScore(donor.location, requestLocation)
        : _distanceScore(distanceKm);
    final reliabilityScore = (donor.reliabilityScore / 100).clamp(0.0, 1.0);
    final responseScore = _responseSpeedScore(donor.avgResponseMinutes);
    final experienceScore = (donor.completedDonations / 8).clamp(0.0, 1.0);

    final score = (0.40 * bloodScore) +
        (0.25 * proximityScore) +
        (0.15 * reliabilityScore) +
        (0.10 * responseScore) +
        (0.10 * experienceScore);

    return DonorMatch(
      donor: donor,
      score: score.clamp(0.0, 1.0).toDouble(),
      distanceKm: distanceKm,
      reasons: _matchReasons(
        exactBloodGroup: exactBloodGroup,
        proximityScore: proximityScore,
        distanceKm: distanceKm,
        donor: donor,
      ),
    );
  }

  static List<String> _matchReasons({
    required bool exactBloodGroup,
    required double proximityScore,
    required double? distanceKm,
    required DonorProfile donor,
  }) {
    final reasons = <String>[
      exactBloodGroup ? 'Exact blood group' : 'Compatible blood group',
      'Eligible now',
    ];

    if (distanceKm != null) {
      if (distanceKm <= 3) {
        reasons.add('Very nearby');
      } else if (distanceKm <= 10) {
        reasons.add('${distanceKm.toStringAsFixed(1)} km away');
      }
    } else if (proximityScore >= 0.75) {
      reasons.add('Same area');
    } else if (proximityScore >= 0.45) {
      reasons.add('Nearby area');
    }

    if (donor.avgResponseMinutes > 0 && donor.avgResponseMinutes <= 30) {
      reasons.add('Fast response');
    }
    if (donor.reliabilityScore >= 70) {
      reasons.add('Reliable donor');
    }
    if (donor.completedDonations > 0) {
      reasons.add('${donor.completedDonations} completed donations');
    }

    return reasons.take(4).toList();
  }

  static double _responseSpeedScore(double minutes) {
    if (minutes <= 0) return 0.5;
    if (minutes <= 10) return 1.0;
    if (minutes <= 30) return 0.8;
    if (minutes <= 60) return 0.6;
    if (minutes <= 120) return 0.35;
    return 0.15;
  }

  static double _distanceScore(double distanceKm) {
    if (distanceKm <= 2) return 1.0;
    if (distanceKm <= 5) return 0.85;
    if (distanceKm <= 10) return 0.65;
    if (distanceKm <= 20) return 0.4;
    return 0.2;
  }

  static double _locationTextScore(String donorLocation, String requestLocation) {
    final donorTokens = _locationTokens(donorLocation);
    final requestTokens = _locationTokens(requestLocation);

    if (donorTokens.isEmpty || requestTokens.isEmpty) return 0.35;
    if (donorLocation.toLowerCase().contains(requestLocation.toLowerCase()) ||
        requestLocation.toLowerCase().contains(donorLocation.toLowerCase())) {
      return 0.9;
    }

    final overlap = donorTokens.intersection(requestTokens).length;
    if (overlap == 0) return 0.35;
    return (0.45 + (overlap / requestTokens.length) * 0.45)
        .clamp(0.0, 0.9)
        .toDouble();
  }

  static Set<String> _locationTokens(String location) {
    const ignored = {'road', 'rd', 'street', 'st', 'ward', 'unit', 'block'};
    return location
        .toLowerCase()
        .split(RegExp(r'[^a-z0-9]+'))
        .where((token) => token.length > 1 && !ignored.contains(token))
        .toSet();
  }

  static double? _distanceKm(
    double? lat1,
    double? lon1,
    double? lat2,
    double? lon2,
  ) {
    if (lat1 == null || lon1 == null || lat2 == null || lon2 == null) {
      return null;
    }

    const earthRadiusKm = 6371.0;
    final dLat = _degreesToRadians(lat2 - lat1);
    final dLon = _degreesToRadians(lon2 - lon1);
    final a = math.pow(math.sin(dLat / 2), 2) +
        math.cos(_degreesToRadians(lat1)) *
            math.cos(_degreesToRadians(lat2)) *
            math.pow(math.sin(dLon / 2), 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  static double _degreesToRadians(double degrees) => degrees * math.pi / 180;
}
