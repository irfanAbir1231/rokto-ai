import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../config/app_config.dart';
import '../../providers/user_provider.dart';

class AuthService {
  AuthService({
    FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
    GoogleSignIn? googleSignIn,
  }) : _auth = firebaseAuth ?? FirebaseAuth.instance,
       _firestore = firestore ?? FirebaseFirestore.instance,
       _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final GoogleSignIn _googleSignIn;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<UserCredential> signInWithGoogle() async {
    UserCredential credential;
    if (kIsWeb) {
      credential = await _auth.signInWithPopup(GoogleAuthProvider());
    } else {
      final webClientId = AppConfig.googleWebClientId.trim();
      await _googleSignIn.initialize(
        serverClientId: webClientId.isEmpty ? null : webClientId,
      );
      final googleUser = await _googleSignIn.authenticate();
      final auth = googleUser.authentication;
      final googleCredential = GoogleAuthProvider.credential(
        idToken: auth.idToken,
      );
      credential = await _auth.signInWithCredential(googleCredential);
    }

    await _upsertUserDocument(credential.user);
    return credential;
  }

  Future<void> saveUserRole(UserRole role) async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('No authenticated user found.');

    await _firestore.collection('users').doc(user.uid).set({
      'uid': user.uid,
      'role': role.name,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> savePatientProfile({
    required String fullName,
    required String bloodGroup,
    required String contactNumber,
    required String address,
    required String primaryHospital,
    required String emergencyContact,
    required bool isThalassemiaPatient,
    String? medicalNotes,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('No authenticated user found.');

    final profile = {
      'uid': user.uid,
      'fullName': fullName,
      'bloodGroup': bloodGroup,
      'contactNumber': contactNumber,
      'address': address,
      'primaryHospital': primaryHospital,
      'emergencyContact': emergencyContact,
      'isThalassemiaPatient': isThalassemiaPatient,
      'medicalNotes': medicalNotes?.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    };

    final patientRef = _firestore.collection('patient_profiles').doc(user.uid);
    final existingPatientProfile = await patientRef.get();
    final batch = _firestore.batch();
    batch.set(patientRef, {
      ...profile,
      if (!existingPatientProfile.exists)
        'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    batch.set(_firestore.collection('users').doc(user.uid), {
      'uid': user.uid,
      'role': UserRole.patient.name,
      'patientProfileComplete': true,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    await batch.commit();
  }

  Future<void> signOut() async {
    if (!kIsWeb) {
      try {
        await _googleSignIn.signOut();
      } catch (_) {
        // Firebase sign-out below is the authoritative app session cleanup.
      }
    }
    await _auth.signOut();
  }

  Future<void> _upsertUserDocument(User? user) async {
    if (user == null) return;

    final userRef = _firestore.collection('users').doc(user.uid);
    final existingUser = await userRef.get();
    await userRef.set({
      'uid': user.uid,
      'email': user.email,
      'accountName': user.displayName,
      'displayName': user.displayName,
      'photoUrl': user.photoURL,
      'provider': 'google.com',
      'lastLoginAt': FieldValue.serverTimestamp(),
      if (!existingUser.exists) 'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
