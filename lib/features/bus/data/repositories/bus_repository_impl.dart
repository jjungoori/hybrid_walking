import '../../domain/entities/bus.dart';
import '../../domain/entities/student.dart';
import '../../domain/repositories/bus_repository.dart';
import '../datasources/bus_remote_datasource.dart';

class BusRepositoryImpl implements BusRepository {
  final BusRemoteDataSource _remoteDataSource;

  BusRepositoryImpl(this._remoteDataSource);

  @override
  Future<Bus> getBus(String busId) async {
    return await _remoteDataSource.getBus(busId);
  }

  @override
  Future<List<Student>> getStudents(String busId) async {
    return await _remoteDataSource.getStudents(busId);
  }

  @override
  Stream<List<Student>> streamStudents(String busId) {
    return _remoteDataSource.streamStudents(busId);
  }

  @override
  Future<void> addStudent(String busId, Student student) async {
    return await _remoteDataSource.addStudent(busId, student);
  }

  @override
  Future<void> removeStudent(String busId, String studentId) async {
    return await _remoteDataSource.removeStudent(busId, studentId);
  }

  @override
  Future<void> updateStudent(String busId, Student student) async {
    return await _remoteDataSource.updateStudent(busId, student);
  }

  @override
  Future<void> updateBusDescription(String busId, String description) async {
    return await _remoteDataSource.updateBusDescription(busId, description);
  }
}
