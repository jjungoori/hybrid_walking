import '../entities/bus.dart';
import '../entities/student.dart';

abstract class BusRepository {
  Future<Bus> getBus(String busId);
  Future<List<Student>> getStudents(String busId);
  Stream<List<Student>> streamStudents(String busId);
  Future<void> addStudent(String busId, Student student);
  Future<void> removeStudent(String busId, String studentId);
  Future<void> updateStudent(String busId, Student student);
  Future<void> updateBusDescription(String busId, String description);
}
