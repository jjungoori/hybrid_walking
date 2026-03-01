import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/di/service_locator.dart';
import '../../domain/entities/student.dart';
import 'selected_bus_provider.dart';

final studentsStreamProvider = StreamProvider.autoDispose<List<Student>>((ref) {
  final busId = ref.watch(selectedBusIdProvider);
  if (busId == null) {
    return Stream.empty();
  }
  final useCase = ref.watch(streamStudentsUseCaseProvider);
  return useCase.call(busId);
});
