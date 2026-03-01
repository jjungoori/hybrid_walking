import '../entities/bus.dart';
import '../entities/student.dart';
import '../repositories/bus_repository.dart';

class GetBusUseCase {
  final BusRepository _repository;

  GetBusUseCase(this._repository);

  Future<Bus> call(String busId) async {
    return await _repository.getBus(busId);
  }
}

class GetStudentsUseCase {
  final BusRepository _repository;

  GetStudentsUseCase(this._repository);

  Future<List<Student>> call(String busId) async {
    return await _repository.getStudents(busId);
  }
}

class StreamStudentsUseCase {
  final BusRepository _repository;

  StreamStudentsUseCase(this._repository);

  Stream<List<Student>> call(String busId) {
    return _repository.streamStudents(busId);
  }
}

class AddStudentUseCase {
  final BusRepository _repository;

  AddStudentUseCase(this._repository);

  Future<void> call(String busId, Student student) async {
    return await _repository.addStudent(busId, student);
  }
}

class RemoveStudentUseCase {
  final BusRepository _repository;

  RemoveStudentUseCase(this._repository);

  Future<void> call(String busId, String studentId) async {
    return await _repository.removeStudent(busId, studentId);
  }
}

class UpdateStudentUseCase {
  final BusRepository _repository;

  UpdateStudentUseCase(this._repository);

  Future<void> call(String busId, Student student) async {
    return await _repository.updateStudent(busId, student);
  }
}

class UpdateBusDescriptionUseCase {
  final BusRepository _repository;

  UpdateBusDescriptionUseCase(this._repository);

  Future<void> call(String busId, String description) async {
    return await _repository.updateBusDescription(busId, description);
  }
}
