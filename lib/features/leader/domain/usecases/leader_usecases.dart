import '../../../bus/domain/entities/bus.dart';
import '../entities/leader.dart';
import '../repositories/leader_repository.dart';

class GetLeaderUseCase {
  final LeaderRepository _repository;

  GetLeaderUseCase(this._repository);

  Future<Leader?> call(String leaderUid) async {
    return await _repository.getLeader(leaderUid);
  }
}

class AddLeaderUseCase {
  final LeaderRepository _repository;

  AddLeaderUseCase(this._repository);

  Future<void> call(String leaderUid, String name, String email) async {
    return await _repository.addLeader(leaderUid, name, email);
  }
}

class FetchBusesForLeaderUseCase {
  final LeaderRepository _repository;

  FetchBusesForLeaderUseCase(this._repository);

  Future<List<Bus>> call(String leaderUid) async {
    return await _repository.fetchBusesForLeader(leaderUid);
  }
}

class AddBusToLeaderUseCase {
  final LeaderRepository _repository;

  AddBusToLeaderUseCase(this._repository);

  Future<void> call(String leaderUid, String busId) async {
    return await _repository.addBusToLeader(leaderUid, busId);
  }
}

class DeleteBusUseCase {
  final LeaderRepository _repository;

  DeleteBusUseCase(this._repository);

  Future<void> call(String leaderUid, String busId) async {
    return await _repository.deleteBus(leaderUid, busId);
  }
}

class CreateBusUseCase {
  final LeaderRepository _repository;

  CreateBusUseCase(this._repository);

  Future<String> call(String leaderUid, String busName, String busDescription) async {
    return await _repository.createBus(leaderUid, busName, busDescription);
  }
}

class GetLeaderNameUseCase {
  final LeaderRepository _repository;

  GetLeaderNameUseCase(this._repository);

  Future<String> call(String leaderUid) async {
    return await _repository.getLeaderName(leaderUid);
  }
}
