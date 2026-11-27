import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../domain/profile.dart';

/// Optional account sync. Local persistence remains authoritative while offline.
abstract interface class ProfileRemoteSync {
  Future<void> sync(UserProfile profile);
}

class FirebaseProfileRemoteSync implements ProfileRemoteSync {
  FirebaseProfileRemoteSync({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
  }) : _auth = auth ?? FirebaseAuth.instance,
       _firestore = firestore ?? FirebaseFirestore.instance,
       _storage = storage ?? FirebaseStorage.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  @override
  Future<void> sync(UserProfile profile) async {
    final user = _auth.currentUser;
    if (user == null) return;

    String? photoUrl;
    final avatar = profile.avatarPath;
    if (avatar.isNotEmpty) {
      final avatarFile = File(avatar);
      if (await avatarFile.exists()) {
        final reference = _storage.ref('avatars/${user.uid}.jpg');
        await reference.putFile(avatarFile);
        photoUrl = await reference.getDownloadURL();
      }
    }

    if (profile.name.isNotEmpty || photoUrl != null) {
      await user.updateProfile(
        displayName: profile.name.isEmpty ? null : profile.name,
        photoURL: photoUrl,
      );
    }

    await _firestore.collection('users').doc(user.uid).set({
      'name': profile.name,
      'country': profile.country,
      'gender': profile.gender,
      'birthDate': profile.birthDate?.toIso8601String(),
      'personalNote': profile.note,
      'heightCm': profile.heightCm,
      'weightKg': profile.weightKg,
      'targetWeightKg': profile.targetWeightKg,
      'activity': profile.activity,
      'goal': profile.goal,
      'diet': profile.diet,
      'units': profile.units,
      'onboardingComplete': profile.onboardingComplete,
      'photoUrl': ?photoUrl,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
