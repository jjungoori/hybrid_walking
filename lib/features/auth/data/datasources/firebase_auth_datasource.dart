import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:kakao_flutter_sdk_user/kakao_flutter_sdk_user.dart' as kakao;

import '../models/user_model.dart';
import 'auth_remote_datasource.dart';

class FirebaseAuthDatasource implements AuthRemoteDataSource {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  FirebaseAuthDatasource(this._auth, this._firestore);

  @override
  Future<UserModel?> getCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) {
      return null;
    }
    final kakaoId = await _tryGetKakaoId();
    final appUserId = await _ensureAppUserIdForFirebaseUid(
      user.uid,
      kakaoId: kakaoId,
    );
    return UserModel(
      id: appUserId,
      name: user.displayName ?? '',
      email: user.email ?? '',
    );
  }

  @override
  Stream<UserModel?> authStateChanges() {
    return _auth.authStateChanges().asyncMap((user) async {
      if (user == null) return null;
      final kakaoId = await _tryGetKakaoId();
      final appUserId = await _ensureAppUserIdForFirebaseUid(
        user.uid,
        kakaoId: kakaoId,
      );
      return UserModel(
        id: appUserId,
        name: user.displayName ?? '',
        email: user.email ?? '',
      );
    });
  }

  @override
  Future<UserModel> loginWithKakao() async {
    kakao.OAuthToken token;
    if (kIsWeb) {
      token = await kakao.UserApi.instance.loginWithKakaoAccount();
    } else {
      final isTalkInstalled = await kakao.isKakaoTalkInstalled();
      if (isTalkInstalled) {
        try {
          token = await kakao.UserApi.instance.loginWithKakaoTalk();
        } catch (_) {
          token = await kakao.UserApi.instance.loginWithKakaoAccount();
        }
      } else {
        token = await kakao.UserApi.instance.loginWithKakaoAccount();
      }
    }
    final providerId = kIsWeb ? 'oidc.kakao2' : 'oidc.kakao';
    final provider = OAuthProvider(providerId);
    final credential = provider.credential(
      idToken: token.idToken,
      accessToken: token.accessToken,
    );
    final currentUser = _auth.currentUser;
    try {
      final kakaoUser = await kakao.UserApi.instance.me();
      final kakaoId = kakaoUser.id?.toString();
      if (kakaoId == null || kakaoId.isEmpty) {
        throw StateError('Kakao user id is null or empty.');
      }

      User firebaseUser;
      if (currentUser != null) {
        final linked = await currentUser.linkWithCredential(credential);
        firebaseUser = linked.user ?? currentUser;
      } else {
        final userCredential = await _auth.signInWithCredential(credential);
        final user = userCredential.user;
        if (user == null) {
          throw StateError('Firebase user is null after Kakao login.');
        }
        firebaseUser = user;
      }

      final appUserId = await _resolveAppUserId(
        firebaseUid: firebaseUser.uid,
        kakaoId: kakaoId,
      );
      return UserModel(
        id: appUserId,
        name: firebaseUser.displayName ?? '',
        email: firebaseUser.email ?? '',
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'provider-already-linked' && currentUser != null) {
        final kakaoId = await _tryGetKakaoId();
        final appUserId = await _ensureAppUserIdForFirebaseUid(
          currentUser.uid,
          kakaoId: kakaoId,
        );
        return UserModel(
          id: appUserId,
          name: currentUser.displayName ?? '',
          email: currentUser.email ?? '',
        );
      }

      if (e.code == 'account-exists-with-different-credential' ||
          e.code == 'credential-already-in-use') {
        final email = e.email;
        if (email != null && email.isNotEmpty) {
          throw StateError(
            '이미 다른 계정으로 가입된 이메일입니다. 먼저 기존 계정으로 로그인한 뒤 '
            '계정 연결을 진행하세요.',
          );
        }
        throw StateError(
          '이미 다른 계정으로 가입되어 있습니다. 먼저 기존 계정으로 로그인한 뒤 '
          '계정 연결을 진행하세요.',
        );
      }

      rethrow;
    }
  }

  Future<String?> _tryGetKakaoId() async {
    try {
      final kakaoUser = await kakao.UserApi.instance.me();
      return kakaoUser.id?.toString();
    } catch (_) {
      return null;
    }
  }

  Future<String> _ensureAppUserIdForFirebaseUid(
    String firebaseUid, {
    String? kakaoId,
  }) async {
    if (kakaoId != null && kakaoId.isNotEmpty) {
      return _resolveAppUserId(
        firebaseUid: firebaseUid,
        kakaoId: kakaoId,
      );
    }
    final firebaseMapRef = _firestore.collection('firebase_uid_map').doc(firebaseUid);
    final appUserRef = _firestore.collection('app_users');

    return _firestore.runTransaction((transaction) async {
      final firebaseSnap = await transaction.get(firebaseMapRef);
      if (firebaseSnap.exists) {
        final data = firebaseSnap.data();
        final existingId = data?['appUserId'];
        if (existingId is String && existingId.isNotEmpty) {
          return existingId;
        }
      }

      final appUserId = appUserRef.doc().id;
      transaction.set(appUserRef.doc(appUserId), {
        'appUserId': appUserId,
        'firebaseUid': firebaseUid,
        'createdAt': FieldValue.serverTimestamp(),
      });
      transaction.set(
        firebaseMapRef,
        {
          'appUserId': appUserId,
          'firebaseUid': firebaseUid,
          'createdAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );

      return appUserId;
    });
  }

  Future<String> _resolveAppUserId({
    required String firebaseUid,
    required String kakaoId,
  }) async {
    final kakaoMapRef = _firestore.collection('kakao_id_map').doc(kakaoId);
    final firebaseMapRef = _firestore.collection('firebase_uid_map').doc(firebaseUid);
    final appUserRef = _firestore.collection('app_users');

    return _firestore.runTransaction((transaction) async {
      final firebaseSnap = await transaction.get(firebaseMapRef);
      final kakaoSnap = await transaction.get(kakaoMapRef);
      String? appUserId;

      if (kakaoSnap.exists) {
        final data = kakaoSnap.data();
        final existingId = data?['appUserId'];
        if (existingId is String && existingId.isNotEmpty) {
          appUserId = existingId;
        }
      }

      if (appUserId == null && firebaseSnap.exists) {
        final data = firebaseSnap.data();
        final existingId = data?['appUserId'];
        if (existingId is String && existingId.isNotEmpty) {
          appUserId = existingId;
        }
      }

      appUserId ??= appUserRef.doc().id;

      transaction.set(
        appUserRef.doc(appUserId),
        {
          'appUserId': appUserId,
          'kakaoId': kakaoId,
          'firebaseUid': firebaseUid,
          'createdAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
      transaction.set(
        kakaoMapRef,
        {
          'appUserId': appUserId,
          'kakaoId': kakaoId,
          'firebaseUid': firebaseUid,
          'firebaseUids': FieldValue.arrayUnion([firebaseUid]),
          'createdAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
      transaction.set(
        firebaseMapRef,
        {
          'appUserId': appUserId,
          'kakaoId': kakaoId,
          'firebaseUid': firebaseUid,
          'createdAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );

      return appUserId;
    });
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
    try {
      await kakao.UserApi.instance.logout();
    } catch (_) {}
  }
}
