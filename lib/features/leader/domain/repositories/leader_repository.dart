import '../../../bus/domain/entities/bus.dart';
import '../entities/leader.dart';

abstract class LeaderRepository {
  Future<Leader?> getLeader(String leaderUid);
  Future<void> addLeader(String leaderUid, String name, String email);
  Future<List<Bus>> fetchBusesForLeader(String leaderUid);
  Future<void> addBusToLeader(String leaderUid, String busId);
  Future<void> deleteBus(String leaderUid, String busId);
  Future<String> createBus(String leaderUid, String busName, String busDescription);
  Future<String> getLeaderName(String leaderUid);
}
