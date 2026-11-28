import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../models/profile_movie_model.dart';
import '../models/user_profile_model.dart';

abstract interface class ProfileRemoteDataSource {
  Future<UserProfileModel> getUserProfile();

  Future<UserProfileModel> updateUserProfile({
    required String name,
    required String phone,
    required String avatarAsset,
  });

  Future<void> deleteAccount();

  Future<void> sendResetPassword({required String email});

  Future<List<ProfileMovieModel>> getWatchList();

  Future<bool> toggleWatchList(ProfileMovieModel movie);

  Future<List<ProfileMovieModel>> getHistory();

  Future<void> addToHistory(ProfileMovieModel movie);

  Future<void> signOut();
}

@LazySingleton(as: ProfileRemoteDataSource)
class ProfileFirebaseDataSourceImpl implements ProfileRemoteDataSource {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;

  const ProfileFirebaseDataSourceImpl(
    this._firestore,
    this._auth,
    this._googleSignIn,
  );

  User get _currentUser {
    final user = _auth.currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'No authenticated user found.',
      );
    }
    return user;
  }

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _firestore.collection('users').doc(uid);

  @override
  Future<UserProfileModel> getUserProfile() async {
    final user = _currentUser;
    final snap = await _userDoc(user.uid).get();
    final data = snap.data() ?? <String, dynamic>{};
    final model = UserProfileModel.fromMap(
      data,
      fallbackUid: user.uid,
      fallbackName: user.displayName ?? '',
      fallbackEmail: user.email ?? '',
      fallbackAvatar: user.photoURL ?? '',
    );
    if (!snap.exists) {
      await _userDoc(user.uid).set(model.toMap(), SetOptions(merge: true));
    }
    return model;
  }

  @override
  Future<UserProfileModel> updateUserProfile({
    required String name,
    required String phone,
    required String avatarAsset,
  }) async {
    final user = _currentUser;
    final resolvedAvatar = resolveProfileAvatarAsset(avatarAsset);
    await user.updateDisplayName(name);
    await user.updatePhotoURL(resolvedAvatar);
    final updated = UserProfileModel(
      uid: user.uid,
      name: name,
      email: user.email ?? '',
      phone: phone,
      avatarAsset: resolvedAvatar,
    );
    await _userDoc(user.uid).set(updated.toMap(), SetOptions(merge: true));
    return updated;
  }

  @override
  Future<void> deleteAccount() async {
    final user = _currentUser;
    final userRef = _userDoc(user.uid);
    await _deleteSubcollection(userRef.collection('watchlist'));
    await _deleteSubcollection(userRef.collection('history'));
    await userRef.delete();
    await user.delete();
  }

  Future<void> _deleteSubcollection(
    CollectionReference<Map<String, dynamic>> collection,
  ) async {
    final snapshot = await collection.get();
    if (snapshot.docs.isEmpty) return;
    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  @override
  Future<void> sendResetPassword({required String email}) =>
      _auth.sendPasswordResetEmail(email: email);

  @override
  Future<List<ProfileMovieModel>> getWatchList() async {
    final user = _currentUser;
    final snapshot = await _userDoc(
      user.uid,
    ).collection('watchlist').orderBy('addedAt', descending: true).get();
    return snapshot.docs
        .map(
          (doc) =>
              ProfileMovieModel.fromMap(doc.data(), timestampField: 'addedAt'),
        )
        .toList();
  }

  @override
  Future<bool> toggleWatchList(ProfileMovieModel movie) async {
    final user = _currentUser;
    final docRef = _userDoc(
      user.uid,
    ).collection('watchlist').doc(movie.movieId.toString());
    final snap = await docRef.get();
    if (snap.exists) {
      await docRef.delete();
      return false;
    }
    await docRef.set(movie.toMap(timestampField: 'addedAt'));
    return true;
  }

  @override
  Future<List<ProfileMovieModel>> getHistory() async {
    final user = _currentUser;
    final snapshot = await _userDoc(
      user.uid,
    ).collection('history').orderBy('viewedAt', descending: true).get();
    return snapshot.docs
        .map(
          (doc) =>
              ProfileMovieModel.fromMap(doc.data(), timestampField: 'viewedAt'),
        )
        .toList();
  }

  @override
  Future<void> addToHistory(ProfileMovieModel movie) async {
    final user = _currentUser;
    await _userDoc(user.uid)
        .collection('history')
        .doc(movie.movieId.toString())
        .set(movie.toMap(timestampField: 'viewedAt'));
  }

  @override
  Future<void> signOut() async {
    if (!kIsWeb) {
      await _googleSignIn.signOut();
    }
    await _auth.signOut();
  }
}
