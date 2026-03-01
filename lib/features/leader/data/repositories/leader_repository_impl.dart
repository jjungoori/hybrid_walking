import '../../../bus/domain/entities/bus.dart';
import '../../domain/entities/leader.dart';
import '../../domain/repositories/leader_repository.dart';
import '../datasources/leader_remote_datasource.dart';

class LeaderRepositoryImpl implements LeaderRepository {
  final LeaderRemoteDataSource _remoteDataSource;

  LeaderRepositoryImpl(this._remoteDataSource);

  @override
  Future<Leader?> getLeader(String leaderUid) async {
    return await _remoteDataSource.getLeader(leaderUid);
  }

  @override
  Future<void> addLeader(String leaderUid, String name, String email) async {
    return await _remoteDataSource.addLeader(leaderUid, name, email);
  }

  @override
  Future<List<Bus>> fetchBusesForLeader(String leaderUid) async {
    List<Bus> buses = await _remoteDataSource.fetchBusesForLeader(leaderUid);
    print('Fetched ${buses.length} buses for leader $leaderUid');
    return buses;
  }

  @override
  Future<void> addBusToLeader(String leaderUid, String busId) async {
    return await _remoteDataSource.addBusToLeader(leaderUid, busId);
  }

  @override
  Future<void> deleteBus(String leaderUid, String busId) async {
    return await _remoteDataSource.deleteBus(leaderUid, busId);
  }

  @override
  Future<String> createBus(String leaderUid, String busName, String busDescription) async {
    return await _remoteDataSource.createBus(leaderUid, busName, busDescription);
  }

  @override
  Future<String> getLeaderName(String leaderUid) async {
    return await _remoteDataSource.getLeaderName(leaderUid);
  }
}
