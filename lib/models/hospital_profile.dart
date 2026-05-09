import 'package:cloud_firestore/cloud_firestore.dart';

enum HospitalVerificationStatus { pending, verified, rejected }

class GeoPointLite {
  const GeoPointLite({required this.latitude, required this.longitude});
  final double latitude;
  final double longitude;

  Map<String, dynamic> toJson() => {'lat': latitude, 'lng': longitude};

  static GeoPointLite? fromAny(Object? raw) {
    if (raw == null) return null;
    if (raw is GeoPoint) {
      return GeoPointLite(latitude: raw.latitude, longitude: raw.longitude);
    }
    if (raw is Map) {
      final lat = (raw['lat'] ?? raw['latitude']) as num?;
      final lng = (raw['lng'] ?? raw['longitude']) as num?;
      if (lat == null || lng == null) return null;
      return GeoPointLite(latitude: lat.toDouble(), longitude: lng.toDouble());
    }
    return null;
  }
}

/// Firestore-backed hospital profile.
///
/// Persisted at: `hospital_profiles/{uid}` where `uid` is the owning auth user.
class HospitalProfile {
  const HospitalProfile({
    required this.id,
    required this.hospitalName,
    required this.email,
    required this.phone,
    required this.address,
    required this.city,
    required this.division,
    this.profileImage,
    this.location,
    this.verificationStatus = HospitalVerificationStatus.pending,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String hospitalName;
  final String email;
  final String phone;
  final String address;
  final String city;
  final String division;
  final String? profileImage;
  final GeoPointLite? location;
  final HospitalVerificationStatus verificationStatus;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isComplete =>
      hospitalName.trim().isNotEmpty &&
      email.trim().isNotEmpty &&
      phone.trim().isNotEmpty &&
      address.trim().isNotEmpty &&
      city.trim().isNotEmpty &&
      division.trim().isNotEmpty;

  HospitalProfile copyWith({
    String? hospitalName,
    String? email,
    String? phone,
    String? address,
    String? city,
    String? division,
    String? profileImage,
    GeoPointLite? location,
    HospitalVerificationStatus? verificationStatus,
    DateTime? updatedAt,
  }) {
    return HospitalProfile(
      id: id,
      hospitalName: hospitalName ?? this.hospitalName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      city: city ?? this.city,
      division: division ?? this.division,
      profileImage: profileImage ?? this.profileImage,
      location: location ?? this.location,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toFirestore({bool isCreate = false}) {
    final data = <String, dynamic>{
      'id': id,
      'hospitalName': hospitalName.trim(),
      'hospitalNameLower': hospitalName.trim().toLowerCase(),
      'email': email.trim(),
      'phone': phone.trim(),
      'address': address.trim(),
      'city': city.trim(),
      'division': division.trim(),
      'profileImage': profileImage,
      'location': location == null
          ? null
          : GeoPoint(location!.latitude, location!.longitude),
      'verificationStatus': verificationStatus.name,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (isCreate) {
      data['createdAt'] = FieldValue.serverTimestamp();
    }
    return data;
  }

  factory HospitalProfile.fromMap(String id, Map<String, dynamic> data) {
    HospitalVerificationStatus status;
    try {
      status = HospitalVerificationStatus.values.byName(
        (data['verificationStatus'] as String?) ?? 'pending',
      );
    } on ArgumentError {
      status = HospitalVerificationStatus.pending;
    }

    DateTime? toDate(Object? raw) {
      if (raw is Timestamp) return raw.toDate();
      if (raw is String) return DateTime.tryParse(raw);
      return null;
    }

    return HospitalProfile(
      id: id,
      hospitalName:
          (data['hospitalName'] ?? data['name'] ?? '') as String,
      email: (data['email'] ?? '') as String,
      phone: (data['phone'] ?? data['contact'] ?? '') as String,
      address: (data['address'] ?? data['location'] ?? '') as String,
      city: (data['city'] ?? '') as String,
      division: (data['division'] ?? '') as String,
      profileImage: data['profileImage'] as String?,
      location: GeoPointLite.fromAny(data['location'] is GeoPoint
          ? data['location']
          : data['geo'] ?? data['coords']),
      verificationStatus: status,
      createdAt: toDate(data['createdAt']),
      updatedAt: toDate(data['updatedAt']),
    );
  }
}
