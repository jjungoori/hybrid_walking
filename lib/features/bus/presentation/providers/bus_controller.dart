import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/di/service_locator.dart';
import '../../domain/entities/bus.dart';
import '../../domain/entities/student.dart';
import 'selected_bus_provider.dart';

class BusOverview {
  final String busName;
  final String leaderName;
  final List<String> leaders;
  final String description;
  final int leaderCount;
  final int studentCount;
  final String ownerId;

  const BusOverview({
    required this.busName,
    required this.leaderName,
    required this.leaders,
    required this.description,
    required this.leaderCount,
    required this.studentCount,
    required this.ownerId,
  });
}

class BusState {
  final bool isLoading;
  final String? error;
  final String? busId;
  final Bus? bus;
  final List<Student> students;
  final BusOverview? overview;

  const BusState({
    this.isLoading = false,
    this.error,
    this.busId,
    this.bus,
    this.students = const [],
    this.overview,
  });

  BusState copyWith({
    bool? isLoading,
    String? error,
    String? busId,
    Bus? bus,
    List<Student>? students,
    BusOverview? overview,
  }) {
    return BusState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      busId: busId ?? this.busId,
      bus: bus ?? this.bus,
      students: students ?? this.students,
      overview: overview ?? this.overview,
    );
  }
}

class BusController extends StateNotifier<BusState> {
  final Ref _ref;

  BusController(this._ref) : super(const BusState());

  Future<void> loadBus(String busId) async {
    _ref.read(selectedBusIdProvider.notifier).state = busId;
    state = state.copyWith(isLoading: true, error: null, busId: busId);
    try {
      final getBus = _ref.read(getBusUseCaseProvider);
      final getStudents = _ref.read(getStudentsUseCaseProvider);
      final getLeaderName = _ref.read(getLeaderNameUseCaseProvider);

      final bus = await getBus.call(busId);
      final students = await getStudents.call(busId);
      final leaderName = await getLeaderName.call(bus.ownerId);

      final overview = BusOverview(
        busName: bus.name,
        leaderName: leaderName,
        leaders: bus.leaders,
        description: bus.description,
        leaderCount: bus.leaders.length,
        studentCount: students.length,
        ownerId: bus.ownerId,
      );

      state = state.copyWith(
        isLoading: false,
        bus: bus,
        students: students,
        overview: overview,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> addStudent(Student student) async {
    final busId = state.busId;
    if (busId == null) return;
    state = state.copyWith(isLoading: true, error: null);
    try {
      final addStudent = _ref.read(addStudentUseCaseProvider);
      await addStudent.call(busId, student);
      await loadBus(busId);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> removeStudent(String studentId) async {
    final busId = state.busId;
    if (busId == null) return;
    state = state.copyWith(isLoading: true, error: null);
    try {
      final removeStudent = _ref.read(removeStudentUseCaseProvider);
      await removeStudent.call(busId, studentId);
      await loadBus(busId);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> updateStudent(Student student) async {
    final busId = state.busId;
    if (busId == null) return;
    state = state.copyWith(isLoading: true, error: null);
    try {
      final updateStudent = _ref.read(updateStudentUseCaseProvider);
      await updateStudent.call(busId, student);
      await loadBus(busId);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> updateBusDescription(String description) async {
    final busId = state.busId;
    if (busId == null) return;
    state = state.copyWith(isLoading: true, error: null);
    try {
      final updateBusDescription = _ref.read(updateBusDescriptionUseCaseProvider);
      await updateBusDescription.call(busId, description);
      await loadBus(busId);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final busControllerProvider = StateNotifierProvider<BusController, BusState>((ref) {
  return BusController(ref);
});
