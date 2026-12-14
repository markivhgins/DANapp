import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Central Firebase Auth & Cloud Firestore gateway for Delhi Angel Network.
/// Safely no-ops when Firebase is not initialized (e.g. unit/widget tests).
class FirebaseService {
  static bool get isReady => Firebase.apps.isNotEmpty;

  static FirebaseAuth get _auth => FirebaseAuth.instance;
  static FirebaseFirestore get _db => FirebaseFirestore.instance;

  static String? get currentUid => isReady ? _auth.currentUser?.uid : null;

  static Map<String, dynamic> _sanitizeMap(Map source) {
    final out = <String, dynamic>{};
    source.forEach((key, value) {
      final k = key.toString();
      if (value is Map) {
        out[k] = _sanitizeMap(value);
      } else if (value is List) {
        out[k] = value.map((e) => e is Map ? _sanitizeMap(e) : e).toList();
      } else {
        out[k] = value;
      }
    });
    return out;
  }

  /// Register a new user in Firebase Auth + Firestore `users/{uid}`.
  static Future<Map<String, dynamic>> signUpWithEmail({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String role,
  }) async {
    if (!isReady) {
      return {'success': false, 'error': 'Firebase not initialized'};
    }
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim().toLowerCase(),
        password: password,
      );
      final user = cred.user;
      if (user == null) {
        return {'success': false, 'error': 'Could not create user account.'};
      }
      await user.updateDisplayName(fullName.trim());

      final profile = <String, dynamic>{
        'uid': user.uid,
        'fullName': fullName.trim(),
        'email': email.trim().toLowerCase(),
        'phone': phone.trim(),
        'role': role.trim().toLowerCase(),
        'isVerifiedInvestor': false,
        'onboarded': false,
        'activePlan': '',
        'membershipId': '',
        'receiptNo': '',
        'paymentId': '',
        'createdAt': FieldValue.serverTimestamp(),
      };
      await _db.collection('users').doc(user.uid).set(profile, SetOptions(merge: true));

      // Also add to public members directory
      await _db.collection('members').doc(user.uid).set({
        'id': user.uid,
        'name': fullName.trim(),
        'roleType': role.trim().toLowerCase() == 'founder' ? 'Founder' : 'Investor',
        'tagline': role.trim().toLowerCase() == 'founder'
            ? 'Founder · DAN Network'
            : 'Investor · DAN Syndicate',
        'ticketSize': '₹25L - ₹50L',
        'kycStatus': 'Pending Verification',
        'planTier': 'Standard',
        'sectors': <String>[],
        'dealsCount': 0,
        'isLead': false,
      }, SetOptions(merge: true));

      return {'success': true, 'uid': user.uid, 'user': profile};
    } on FirebaseAuthException catch (e) {
      return {'success': false, 'error': _friendlyAuthError(e)};
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  /// Sign in or Sign up with Google OAuth via Firebase Auth.
  static Future<Map<String, dynamic>> signInWithGoogle({required String defaultRole}) async {
    if (!isReady) {
      return {'success': false, 'error': 'Firebase not initialized'};
    }
    try {
      final provider = GoogleAuthProvider();
      final cred = kIsWeb
          ? await _auth.signInWithPopup(provider)
          : await _auth.signInWithProvider(provider);
      final user = cred.user;
      if (user == null) {
        return {'success': false, 'error': 'Google sign-in cancelled.'};
      }
      final docRef = _db.collection('users').doc(user.uid);
      final snap = await docRef.get();
      if (!snap.exists) {
        final fullName = (user.displayName ?? '').trim().isNotEmpty
            ? user.displayName!.trim()
            : (user.email ?? 'Member').split('@').first;
        final profile = <String, dynamic>{
          'uid': user.uid,
          'fullName': fullName,
          'email': (user.email ?? '').toLowerCase(),
          'phone': user.phoneNumber ?? '',
          'role': defaultRole.trim().toLowerCase(),
          'isVerifiedInvestor': false,
          'onboarded': false,
          'activePlan': '',
          'membershipId': '',
          'receiptNo': '',
          'paymentId': '',
          'createdAt': FieldValue.serverTimestamp(),
        };
        await docRef.set(profile, SetOptions(merge: true));
        await _db.collection('members').doc(user.uid).set({
          'id': user.uid,
          'name': fullName,
          'roleType': defaultRole.trim().toLowerCase() == 'founder' ? 'Founder' : 'Investor',
          'tagline': defaultRole.trim().toLowerCase() == 'founder'
              ? 'Founder · DAN Network'
              : 'Investor · DAN Syndicate',
          'ticketSize': '₹25L - ₹50L',
          'kycStatus': 'Pending Verification',
          'planTier': 'Standard',
          'sectors': <String>[],
          'dealsCount': 0,
          'isLead': false,
        }, SetOptions(merge: true));
        return {'success': true, 'uid': user.uid, 'isNew': true, 'user': profile};
      }
      final data = snap.data() ?? <String, dynamic>{};
      return {
        'success': true,
        'uid': user.uid,
        'isNew': false,
        'user': {
          'uid': user.uid,
          'fullName': data['fullName'] ?? user.displayName ?? 'Member',
          'email': data['email'] ?? user.email ?? '',
          'phone': data['phone'] ?? user.phoneNumber ?? '',
          'role': data['role'] ?? defaultRole,
          'isVerifiedInvestor': data['isVerifiedInvestor'] == true,
          'onboarded': data['onboarded'] ?? true,
          'activePlan': data['activePlan'] ?? '',
          'membershipId': data['membershipId'] ?? '',
          'receiptNo': data['receiptNo'] ?? '',
          'paymentId': data['paymentId'] ?? '',
        },
      };
    } on FirebaseAuthException catch (e) {
      return {'success': false, 'error': _friendlyAuthError(e)};
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  /// Sign in an existing user via Firebase Auth and fetch their Firestore `users/{uid}` doc.
  static Future<Map<String, dynamic>> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (!isReady) {
      return {'success': false, 'error': 'Firebase not initialized'};
    }
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim().toLowerCase(),
        password: password,
      );
      final user = cred.user;
      if (user == null) {
        return {'success': false, 'error': 'Authentication failed.'};
      }
      final snap = await _db.collection('users').doc(user.uid).get();
      final data = snap.data() ?? <String, dynamic>{};
      return {
        'success': true,
        'uid': user.uid,
        'user': {
          'uid': user.uid,
          'fullName': data['fullName'] ?? user.displayName ?? email.split('@').first,
          'email': data['email'] ?? user.email ?? email,
          'phone': data['phone'] ?? '',
          'role': data['role'] ?? 'investor',
          'isVerifiedInvestor': data['isVerifiedInvestor'] == true,
          'onboarded': data['onboarded'] ?? true,
          'activePlan': data['activePlan'] ?? '',
          'membershipId': data['membershipId'] ?? '',
          'receiptNo': data['receiptNo'] ?? '',
          'paymentId': data['paymentId'] ?? '',
        },
      };
    } on FirebaseAuthException catch (e) {
      return {'success': false, 'error': _friendlyAuthError(e)};
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  static Future<Map<String, dynamic>?> fetchUserProfile(String uid) async {
    if (!isReady || uid.isEmpty) return null;
    try {
      final snap = await _db.collection('users').doc(uid).get();
      return snap.data();
    } catch (e) {
      debugPrint('Firestore fetchUserProfile error: $e');
      return null;
    }
  }

  static Future<Map<String, dynamic>> findOrCreatePhoneUser({
    required String phone10,
    String defaultRole = 'investor',
    Map<String, dynamic>? backendUser,
  }) async {
    final fallbackUid = 'phone_$phone10';
    final fallbackProfile = <String, dynamic>{
      'uid': fallbackUid,
      'fullName': (backendUser?['fullName'] ?? '').toString().trim().isNotEmpty
          ? backendUser!['fullName'].toString().trim()
          : 'DAN Member',
      'email': (backendUser?['email'] ?? '').toString().trim(),
      'phone': '+91 $phone10',
      'role': (backendUser?['role'] ?? defaultRole).toString().trim(),
      'activePlan': (backendUser?['activePlan'] ?? '').toString(),
      'membershipId': (backendUser?['membershipId'] ?? '').toString(),
    };
    if (!isReady) {
      return {'success': true, 'uid': fallbackUid, 'profile': fallbackProfile};
    }
    try {
      // Ensure anonymous Firebase session if enabled (optional, non-fatal).
      if (_auth.currentUser == null) {
        try {
          await _auth.signInAnonymously();
        } catch (_) {}
      }

      final candidates = <String>{
        phone10,
        '+91$phone10',
        '+91 $phone10',
      };
      for (final candidate in candidates) {
        final q = await _db
            .collection('users')
            .where('phone', isEqualTo: candidate)
            .limit(1)
            .get();
        if (q.docs.isNotEmpty) {
          final doc = q.docs.first;
          final data = doc.data();
          return {'success': true, 'uid': doc.id, 'profile': data};
        }
      }

      final uid = _auth.currentUser?.uid ?? fallbackUid;
      final existing = await fetchUserProfile(uid);
      if (existing != null && (existing['role'] ?? '').toString().isNotEmpty) {
        return {'success': true, 'uid': uid, 'profile': existing};
      }

      final profile = <String, dynamic>{
        ...fallbackProfile,
        'uid': uid,
        'investorFormCompleted': false,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      await _db.collection('users').doc(uid).set(profile, SetOptions(merge: true));
      await _db.collection('members').doc(uid).set({
        'id': uid,
        'fullName': profile['fullName'],
        'email': profile['email'],
        'phone': profile['phone'],
        'role': profile['role'],
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      return {'success': true, 'uid': uid, 'profile': profile};
    } catch (e) {
      debugPrint('Firestore findOrCreatePhoneUser error: $e');
      return {'success': true, 'uid': fallbackUid, 'profile': fallbackProfile};
    }
  }

  static Future<void> updateUserProfile(String uid, Map<String, dynamic> data) async {
    if (!isReady || uid.isEmpty) return;
    try {
      await _db.collection('users').doc(uid).set(data, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Firestore updateUserProfile error: $e');
    }
  }

  static Future<void> signOut() async {
    if (!isReady) return;
    try {
      await _auth.signOut();
    } catch (e) {
      debugPrint('FirebaseAuth signOut error: $e');
    }
  }

  static Future<Map<String, dynamic>> sendPasswordReset(String email) async {
    if (!isReady) {
      return {'success': false, 'error': 'Firebase not initialized.'};
    }
    try {
      await _auth.sendPasswordResetEmail(email: email.trim().toLowerCase());
      return {'success': true};
    } on FirebaseAuthException catch (e) {
      return {'success': false, 'error': _friendlyAuthError(e)};
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  // ── Real-time Firestore Streams ───────────────────────────────────────────

  static Stream<List<Map<String, dynamic>>> watchCollection(
    String collection, {
    String? orderByField,
    bool descending = true,
  }) {
    if (!isReady) return const Stream.empty();
    Query<Map<String, dynamic>> q = _db.collection(collection);
    if (orderByField != null) {
      q = q.orderBy(orderByField, descending: descending);
    }
    return q.snapshots().map(
          (snap) => snap.docs.map((d) => {'id': d.id, ...d.data()}).toList(),
        );
  }

  static Future<void> upsertDoc(String collection, String docId, Map data) async {
    if (!isReady || docId.isEmpty) return;
    try {
      await _db.collection(collection).doc(docId).set(
            _sanitizeMap(data),
            SetOptions(merge: true),
          );
    } catch (e) {
      debugPrint('Firestore upsertDoc($collection/$docId) error: $e');
    }
  }

  static Future<void> deleteDoc(String collection, String docId) async {
    if (!isReady || docId.isEmpty) return;
    try {
      await _db.collection(collection).doc(docId).delete();
    } catch (e) {
      debugPrint('Firestore deleteDoc($collection/$docId) error: $e');
    }
  }

  static Future<void> saveInvestorProfile(String uid, Map<String, dynamic> data) async {
    if (!isReady) return;
    final docId = uid.isNotEmpty ? uid : 'inv_${DateTime.now().millisecondsSinceEpoch}';
    try {
      await _db.collection('investors').doc(docId).set({
        ...data,
        'uid': uid,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      if (uid.isNotEmpty) {
        await updateUserProfile(uid, {'isVerifiedInvestor': true});
      }
    } catch (e) {
      debugPrint('Firestore saveInvestorProfile error: $e');
    }
  }

  /// Submit a UGC moderation report to Firestore (`reports/`).
  static Future<void> reportContent({
    required String targetType,
    required String targetId,
    required String reason,
    required String reporterUid,
  }) async {
    if (!isReady) return;
    try {
      await _db.collection('reports').add({
        'targetType': targetType,
        'targetId': targetId,
        'reason': reason,
        'reporterUid': reporterUid,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Firestore reportContent error: $e');
    }
  }

  /// Permanently delete the signed-in user's Firestore data and Firebase Auth account.
  static Future<Map<String, dynamic>> deleteCurrentUser(String uid) async {
    if (!isReady) {
      return {'success': true};
    }
    try {
      final user = _auth.currentUser;
      final effectiveUid = user?.uid ?? uid;
      if (effectiveUid.isNotEmpty) {
        await _db.collection('users').doc(effectiveUid).delete();
        await _db.collection('investors').doc(effectiveUid).delete();
        await _db.collection('members').doc(effectiveUid).delete();
      }
      if (user != null) {
        await user.delete();
      }
      return {'success': true};
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        return {
          'success': false,
          'error': 'For security, please sign out and sign back in before deleting your account.',
        };
      }
      return {'success': false, 'error': _friendlyAuthError(e)};
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  static String _friendlyAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'weak-password':
        return 'Password is too weak (use at least 6 characters).';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again shortly.';
      default:
        return e.message ?? 'Authentication failed.';
    }
  }
}
