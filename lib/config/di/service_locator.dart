import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:riverpod/riverpod.dart';

import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/datasources/firebase_auth_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/auth_usecases.dart';
import '../../features/bus/data/datasources/bus_remote_datasource.dart';
import '../../features/bus/data/datasources/firestore_bus_datasource.dart';
import '../../features/bus/data/repositories/bus_repository_impl.dart';
import '../../features/bus/domain/repositories/bus_repository.dart';
import '../../features/bus/domain/usecases/bus_usecases.dart';
import '../../features/leader/data/datasources/firestore_leader_datasource.dart';
import '../../features/leader/data/datasources/leader_remote_datasource.dart';
import '../../features/leader/data/repositories/leader_repository_impl.dart';
import '../../features/leader/domain/repositories/leader_repository.dart';
import '../../features/leader/domain/usecases/leader_usecases.dart';

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

final firebaseFirestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  final auth = ref.watch(firebaseAuthProvider);
  final firestore = ref.watch(firebaseFirestoreProvider);
  return FirebaseAuthDatasource(auth, firestore);
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final remoteDataSource = ref.watch(authRemoteDataSourceProvider);
  return AuthRepositoryImpl(remoteDataSource);
});

final loginWithKakaoUseCaseProvider = Provider((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return LoginWithKakaoUseCase(authRepository);
});

final logoutUseCaseProvider = Provider((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return LogoutUseCase(authRepository);
});

final currentUserUseCaseProvider = Provider((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return CurrentUserUseCase(authRepository);
});

final authStateUseCaseProvider = Provider((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return AuthStateChangesUseCase(authRepository);
});

final leaderRemoteDataSourceProvider = Provider<LeaderRemoteDataSource>((ref) {
  final firestore = ref.watch(firebaseFirestoreProvider);
  return FirestoreLeaderDatasource(firestore);
});

final leaderRepositoryProvider = Provider<LeaderRepository>((ref) {
  final dataSource = ref.watch(leaderRemoteDataSourceProvider);
  return LeaderRepositoryImpl(dataSource);
});

final getLeaderUseCaseProvider = Provider((ref) {
  final repository = ref.watch(leaderRepositoryProvider);
  return GetLeaderUseCase(repository);
});

final addLeaderUseCaseProvider = Provider((ref) {
  final repository = ref.watch(leaderRepositoryProvider);
  return AddLeaderUseCase(repository);
});

final fetchBusesForLeaderUseCaseProvider = Provider((ref) {
  final repository = ref.watch(leaderRepositoryProvider);
  return FetchBusesForLeaderUseCase(repository);
});

final addBusToLeaderUseCaseProvider = Provider((ref) {
  final repository = ref.watch(leaderRepositoryProvider);
  return AddBusToLeaderUseCase(repository);
});

final deleteBusUseCaseProvider = Provider((ref) {
  final repository = ref.watch(leaderRepositoryProvider);
  return DeleteBusUseCase(repository);
});

final createBusUseCaseProvider = Provider((ref) {
  final repository = ref.watch(leaderRepositoryProvider);
  return CreateBusUseCase(repository);
});

final getLeaderNameUseCaseProvider = Provider((ref) {
  final repository = ref.watch(leaderRepositoryProvider);
  return GetLeaderNameUseCase(repository);
});

final busRemoteDataSourceProvider = Provider<BusRemoteDataSource>((ref) {
  final firestore = ref.watch(firebaseFirestoreProvider);
  return FirestoreBusDatasource(firestore);
});

final busRepositoryProvider = Provider<BusRepository>((ref) {
  final dataSource = ref.watch(busRemoteDataSourceProvider);
  return BusRepositoryImpl(dataSource);
});

final getBusUseCaseProvider = Provider((ref) {
  final repository = ref.watch(busRepositoryProvider);
  return GetBusUseCase(repository);
});

final getStudentsUseCaseProvider = Provider((ref) {
  final repository = ref.watch(busRepositoryProvider);
  return GetStudentsUseCase(repository);
});

final streamStudentsUseCaseProvider = Provider((ref) {
  final repository = ref.watch(busRepositoryProvider);
  return StreamStudentsUseCase(repository);
});

final addStudentUseCaseProvider = Provider((ref) {
  final repository = ref.watch(busRepositoryProvider);
  return AddStudentUseCase(repository);
});

final removeStudentUseCaseProvider = Provider((ref) {
  final repository = ref.watch(busRepositoryProvider);
  return RemoveStudentUseCase(repository);
});

final updateStudentUseCaseProvider = Provider((ref) {
  final repository = ref.watch(busRepositoryProvider);
  return UpdateStudentUseCase(repository);
});

final updateBusDescriptionUseCaseProvider = Provider((ref) {
  final repository = ref.watch(busRepositoryProvider);
  return UpdateBusDescriptionUseCase(repository);
});
