import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../bus/domain/entities/bus.dart';
import '../../../bus/data/models/bus_model.dart';
import '../../domain/entities/leader.dart';
import '../models/leader_model.dart';
import 'leader_remote_datasource.dart';

class FirestoreLeaderDatasource implements LeaderRemoteDataSource {
  final FirebaseFirestore _firestore;

  FirestoreLeaderDatasource(this._firestore);

  int _safeIndex(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  @override
  Future<Leader?> getLeader(String leaderUid) async {
    // ignore: avoid_print
    print('[LeaderDS] getLeader $leaderUid');
    final doc = await _firestore.collection('leaders').doc(leaderUid).get();
    if (!doc.exists) {
      // ignore: avoid_print
      print('[LeaderDS] leader not found');
      return null;
    }
    // ignore: avoid_print
    print('[LeaderDS] leader found');
    return LeaderModel.fromFirestore(doc.id, doc.data() as Map<String, dynamic>);
  }

  @override
  Future<void> addLeader(String leaderUid, String name, String email) async {
    // ignore: avoid_print
    print('[LeaderDS] addLeader $leaderUid name=$name');
    await _firestore.collection('leaders').doc(leaderUid).set({
      'name': name,
      'email': email,
      'buses': <Map<String, dynamic>>[],
    });
  }

  @override
  Future<List<Bus>> fetchBusesForLeader(String leaderUid) async {
    // ignore: avoid_print
    print('[LeaderDS] fetchBusesForLeader $leaderUid');
    final doc = await _firestore.collection('leaders').doc(leaderUid).get();
    if (!doc.exists) {
      // ignore: avoid_print
      print('[LeaderDS] leader not found while fetching buses');
      throw Exception('Leader not found');
    }

    final busesList = (doc.data()?['buses'] as List<dynamic>? ?? []).toList();
    // ignore: avoid_print
    print('[LeaderDS] busesList length=${busesList.length}');
    busesList.sort((a, b) => _safeIndex(a['index']).compareTo(_safeIndex(b['index'])));

    final List<Bus> busDatas = [];
    for (final bus in busesList) {
      // ignore: avoid_print
      print('[LeaderDS] fetching bus id=${bus['id']}');
      final busId = bus['id'];
      if (busId == null) {
        // ignore: avoid_print
        print('[LeaderDS] skip bus with null id');
        continue;
      }
      final busDoc = await _firestore.collection('buses').doc(busId as String).get();
      if (busDoc.exists) {
        busDatas.add(BusModel.fromFirestore(busDoc.id, busDoc.data() as Map<String, dynamic>));
      }
    }

    // ignore: avoid_print
    print('[LeaderDS] fetched buses count=${busDatas.length}');
    return busDatas;
  }

  @override
  Future<void> addBusToLeader(String leaderUid, String busId) async {
    // ignore: avoid_print
    print('[LeaderDS] addBusToLeader leader=$leaderUid bus=$busId');
    final leaderRef = _firestore.collection('leaders').doc(leaderUid);
    final leaderDoc = await leaderRef.get();
    final currentBuses = (leaderDoc.data()?['buses'] as List<dynamic>? ?? []).toList();
    final nextIndex = currentBuses.length;

    final newBus = {
      'id': busId,
      'index': nextIndex,
    };

    await leaderRef.update({
      'buses': FieldValue.arrayUnion([newBus]),
    });
  }

  @override
  Future<void> deleteBus(String leaderUid, String busId) async {
    // ignore: avoid_print
    print('[LeaderDS] deleteBus leader=$leaderUid bus=$busId');
    final leaderRef = _firestore.collection('leaders').doc(leaderUid);
    final leaderDoc = await leaderRef.get();
    final currentBuses = (leaderDoc.data()?['buses'] as List<dynamic>? ?? []).toList();
    final updatedBuses = currentBuses.where((bus) => bus['id'] != busId).toList();

    await leaderRef.update({
      'buses': updatedBuses,
    });

    await _firestore.collection('buses').doc(busId).update({
      'leaders': FieldValue.arrayRemove([leaderUid]),
    });
  }

  @override
  Future<String> createBus(String leaderUid, String busName, String busDescription) async {
    final newBusRef = await _firestore.collection('buses').add({
      'name': busName,
      'description': busDescription,
      'leaders': [leaderUid],
      'ownerId': leaderUid,
    });
    return newBusRef.id;
  }

  @override
  Future<String> getLeaderName(String leaderUid) async {
    final leaderDoc = await _firestore.collection('leaders').doc(leaderUid).get();
    if (!leaderDoc.exists) {
      throw Exception('Leader not found');
    }
    return leaderDoc.get('name') as String;
  }
}
