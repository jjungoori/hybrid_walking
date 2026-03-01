import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/di/service_locator.dart';
import '../../../../shared/utils/kakao_utils.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/bus.dart';

class BusSelectionState {
  final bool isLoading;
  final bool isAddingBus;
  final String? error;
  final List<Bus> buses;

  const BusSelectionState({
    this.isLoading = false,
    this.isAddingBus = false,
    this.error,
    this.buses = const [],
  });

  BusSelectionState copyWith({
    bool? isLoading,
    bool? isAddingBus,
    String? error,
    List<Bus>? buses,
  }) {
    return BusSelectionState(
      isLoading: isLoading ?? this.isLoading,
      isAddingBus: isAddingBus ?? this.isAddingBus,
      error: error,
      buses: buses ?? this.buses,
    );
  }
}

class BusSelectionController extends StateNotifier<BusSelectionState> {
  final Ref _ref;

  BusSelectionController(this._ref) : super(const BusSelectionState());

  Future<void> initializeForUser(String userId, String email) async {
    // ignore: avoid_print
    print('[BusSelection] initializeForUser userId=$userId email=$email');
    state = state.copyWith(isLoading: true, error: null);
    try {
      final getLeader = _ref.read(getLeaderUseCaseProvider);
      final addLeader = _ref.read(addLeaderUseCaseProvider);
      final fetchBuses = _ref.read(fetchBusesForLeaderUseCaseProvider);

      final leader = await getLeader.call(userId);
      // ignore: avoid_print
      print('[BusSelection] leader exists=${leader != null}');
      if (leader == null) {
        final nickname = await getKakaoNickname();
        // ignore: avoid_print
        print('[BusSelection] creating leader name=${nickname ?? 'Anonymous'}');
        await addLeader.call(userId, nickname ?? 'Anonymous', email);
      }

      final buses = await fetchBuses.call(userId);
      // ignore: avoid_print
      print('[BusSelection] fetched buses count=${buses.length}');
      state = state.copyWith(isLoading: false, buses: buses);
    } catch (e) {
      // ignore: avoid_print
      print('[BusSelection] initialize error=$e');
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> addBus(String busId) async {
    final user = _ref.read(authStateProvider).value;
    if (user == null) return;

    state = state.copyWith(isAddingBus: true, error: null);
    try {
      final addBus = _ref.read(addBusToLeaderUseCaseProvider);
      final fetchBuses = _ref.read(fetchBusesForLeaderUseCaseProvider);

      // ignore: avoid_print
      print('[BusSelection] addBus busId=$busId userId=${user.id}');
      await addBus.call(user.id, busId);
      final buses = await fetchBuses.call(user.id);
      // ignore: avoid_print
      print('[BusSelection] after add buses count=${buses.length}');
      state = state.copyWith(isAddingBus: false, buses: buses);
    } catch (e) {
      // ignore: avoid_print
      print('[BusSelection] addBus error=$e');
      state = state.copyWith(isAddingBus: false, error: e.toString());
    }
  }

  Future<void> deleteBus(String busId) async {
    final user = _ref.read(authStateProvider).value;
    if (user == null) return;

    final previousBuses = state.buses;
    state = state.copyWith(
      isLoading: true,
      error: null,
      buses: previousBuses.where((bus) => bus.id != busId).toList(),
    );
    try {
      final deleteBus = _ref.read(deleteBusUseCaseProvider);
      final fetchBuses = _ref.read(fetchBusesForLeaderUseCaseProvider);

      // ignore: avoid_print
      print('[BusSelection] deleteBus busId=$busId userId=${user.id}');
      await deleteBus.call(user.id, busId);
      final buses = await fetchBuses.call(user.id);
      // ignore: avoid_print
      print('[BusSelection] after delete buses count=${buses.length}');
      state = state.copyWith(isLoading: false, buses: buses);
    } catch (e) {
      // ignore: avoid_print
      print('[BusSelection] deleteBus error=$e');
      state = state.copyWith(isLoading: false, error: e.toString(), buses: previousBuses);
    }
  }

  Future<void> createBus(String busName, String busDescription) async {
    final user = _ref.read(authStateProvider).value;
    if (user == null){
      throw Exception("User not logged in");
    }

    state = state.copyWith(isLoading: true, error: null);
    try {
      final createBus = _ref.read(createBusUseCaseProvider);
      // ignore: avoid_print
      print('[BusSelection] createBus name=$busName');
      final busId = await createBus.call(user.id, busName, busDescription);
      // ignore: avoid_print
      print('[BusSelection] created busId=$busId');
      await addBus(busId);
      state = state.copyWith(isLoading: false);
    } catch (e) {
      // ignore: avoid_print
      print('[BusSelection] createBus error=$e');
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final busSelectionControllerProvider = StateNotifierProvider<BusSelectionController, BusSelectionState>((ref) {
  return BusSelectionController(ref);
});
