import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/bus.dart';
import '../../domain/entities/student.dart';
import '../models/bus_model.dart';
import '../models/student_model.dart';
import 'bus_remote_datasource.dart';

class FirestoreBusDatasource implements BusRemoteDataSource {
  final FirebaseFirestore _firestore;

  FirestoreBusDatasource(this._firestore);

  @override
  Future<Bus> getBus(String busId) async {
    final doc = await _firestore.collection('buses').doc(busId).get();
    if (!doc.exists) {
      throw Exception('Bus not found');
    }
    return BusModel.fromFirestore(doc.id, doc.data() as Map<String, dynamic>);
  }

  @override
  Future<List<Student>> getStudents(String busId) async {
    final querySnapshot = await _firestore
        .collection('buses')
        .doc(busId)
        .collection('students')
        .get();

    return querySnapshot.docs
        .map((doc) => StudentModel.fromFirestore(doc.id, doc.data() as Map<String, dynamic>))
        .toList();
  }

  @override
  Stream<List<Student>> streamStudents(String busId) {
    return _firestore
        .collection('buses')
        .doc(busId)
        .collection('students')
        .snapshots()
        .map((querySnapshot) => querySnapshot.docs
            .map((doc) => StudentModel.fromFirestore(doc.id, doc.data() as Map<String, dynamic>))
            .toList());
  }

  @override
  Future<void> addStudent(String busId, Student student) async {
    final model = StudentModel(
      id: student.id,
      name: student.name,
      busId: student.busId,
      description: student.description,
      isArrived: student.isArrived,
      isAbsent: student.isAbsent,
    );

    await _firestore
        .collection('buses')
        .doc(busId)
        .collection('students')
        .add(model.toFirestore());
  }

  @override
  Future<void> removeStudent(String busId, String studentId) async {
    await _firestore
        .collection('buses')
        .doc(busId)
        .collection('students')
        .doc(studentId)
        .delete();
  }

  @override
  Future<void> updateStudent(String busId, Student student) async {
    final model = StudentModel(
      id: student.id,
      name: student.name,
      busId: student.busId,
      description: student.description,
      isArrived: student.isArrived,
      isAbsent: student.isAbsent,
    );

    await _firestore
        .collection('buses')
        .doc(busId)
        .collection('students')
        .doc(student.id)
        .update(model.toFirestore());
  }

  @override
  Future<void> updateBusDescription(String busId, String description) async {
    await _firestore.collection('buses').doc(busId).update({
      'description': description,
    });
  }
}
