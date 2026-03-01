import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../lib/firebase_options.dart';

const bool kCommitByDefault = bool.fromEnvironment(
  'MIGRATE_COMMIT',
  defaultValue: false,
);
const bool kDeleteOldLeaderDocsByDefault = bool.fromEnvironment(
  'MIGRATE_DELETE_OLD',
  defaultValue: false,
);
const String kAdminEmail = String.fromEnvironment('MIGRATE_EMAIL', defaultValue: '');
const String kAdminPassword = String.fromEnvironment('MIGRATE_PASSWORD', defaultValue: '');

class MigrationOptions {
  final bool commit;
  final bool deleteOldLeaderDocs;

  const MigrationOptions({
    required this.commit,
    required this.deleteOldLeaderDocs,
  });

  factory MigrationOptions.fromArgs(List<String> args) {
    var commit = kCommitByDefault;
    var deleteOldLeaderDocs = kDeleteOldLeaderDocsByDefault;
    for (final arg in args) {
      if (arg == '--commit') {
        commit = true;
      } else if (arg == '--delete-old') {
        deleteOldLeaderDocs = true;
      }
    }
    return MigrationOptions(
      commit: commit,
      deleteOldLeaderDocs: deleteOldLeaderDocs,
    );
  }
}

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const SizedBox.shrink());

  if (kAdminEmail.isNotEmpty && kAdminPassword.isNotEmpty) {
    await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: kAdminEmail,
      password: kAdminPassword,
    );
  }

  final options = MigrationOptions.fromArgs(args);
  await migrateAppUserIds(FirebaseFirestore.instance, options);
}

Future<void> migrateAppUserIds(
  FirebaseFirestore firestore,
  MigrationOptions options,
) async {
  final mapSnap = await firestore.collection('firebase_uid_map').get();
  final firebaseToApp = <String, String>{};
  for (final doc in mapSnap.docs) {
    final appUserId = doc.data()['appUserId'];
    if (appUserId is String && appUserId.isNotEmpty) {
      firebaseToApp[doc.id] = appUserId;
    }
  }

  var leadersCreated = 0;
  var leadersSkipped = 0;
  var leadersDeleted = 0;
  var leadersChecked = 0;
  var busesUpdated = 0;
  var busesChecked = 0;

  WriteBatch batch = firestore.batch();
  var batchOps = 0;

  Future<void> commitBatchIfNeeded({bool force = false}) async {
    if (!options.commit) {
      return;
    }
    if (batchOps >= 400 || (force && batchOps > 0)) {
      await batch.commit();
      batch = firestore.batch();
      batchOps = 0;
    }
  }

  for (final entry in firebaseToApp.entries) {
    final firebaseUid = entry.key;
    final appUserId = entry.value;
    leadersChecked += 1;

    final oldLeaderRef = firestore.collection('leaders').doc(firebaseUid);
    final oldLeaderSnap = await oldLeaderRef.get();
    if (!oldLeaderSnap.exists) {
      continue;
    }

    final newLeaderRef = firestore.collection('leaders').doc(appUserId);
    final newLeaderSnap = await newLeaderRef.get();
    if (newLeaderSnap.exists) {
      leadersSkipped += 1;
    } else {
      leadersCreated += 1;
      if (options.commit) {
        batch.set(newLeaderRef, oldLeaderSnap.data() as Map<String, dynamic>);
        batchOps += 1;
      }
    }

    if (options.deleteOldLeaderDocs && options.commit) {
      batch.delete(oldLeaderRef);
      batchOps += 1;
      leadersDeleted += 1;
    }

    await commitBatchIfNeeded();
  }

  final busesSnap = await firestore.collection('buses').get();
  for (final doc in busesSnap.docs) {
    busesChecked += 1;
    final data = doc.data();
    var changed = false;

    final ownerId = data['ownerId'];
    if (ownerId is String && firebaseToApp.containsKey(ownerId)) {
      data['ownerId'] = firebaseToApp[ownerId];
      changed = true;
    }

    final leadersRaw = data['leaders'];
    if (leadersRaw is List) {
      final mappedLeaders = _mapLeaders(leadersRaw, firebaseToApp);
      final originalLeaders = leadersRaw.whereType<String>().toList();
      if (!_sameOrder(originalLeaders, mappedLeaders)) {
        data['leaders'] = mappedLeaders;
        changed = true;
      }
    }

    if (changed) {
      busesUpdated += 1;
      if (options.commit) {
        batch.update(doc.reference, {
          'ownerId': data['ownerId'],
          'leaders': data['leaders'],
        });
        batchOps += 1;
      }
      await commitBatchIfNeeded();
    }
  }

  await commitBatchIfNeeded(force: true);

  // ignore: avoid_print
  print('firebase_uid_map size=${firebaseToApp.length}');
  // ignore: avoid_print
  print('leaders checked=$leadersChecked created=$leadersCreated skipped=$leadersSkipped deleted=$leadersDeleted');
  // ignore: avoid_print
  print('buses checked=$busesChecked updated=$busesUpdated');
  // ignore: avoid_print
  print(options.commit ? 'COMMIT mode' : 'DRY RUN mode');
}

List<String> _mapLeaders(List leadersRaw, Map<String, String> firebaseToApp) {
  final result = <String>[];
  final seen = <String>{};
  for (final item in leadersRaw) {
    if (item is! String) continue;
    final mapped = firebaseToApp[item] ?? item;
    if (seen.add(mapped)) {
      result.add(mapped);
    }
  }
  return result;
}

bool _sameOrder(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i += 1) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
