import '../../features/bus/domain/entities/student.dart';
import 'app_utils.dart';

String buildStudentListShareText({
  required List<Student> students,
  required String followingText,
}) {
  var text = '${DateTime.now().month}월 ${DateTime.now().day}일 ${getDayOfWeek()}\n';

  try {
    final arrivedStudents = students.where((student) => student.isArrived && !student.isAbsent).toList();
    arrivedStudents.sort((a, b) => a.description.compareTo(b.description));

    final Map<String, List<Student>> grouped = {};
    for (final student in arrivedStudents) {
      grouped.putIfAbsent(student.description, () => []).add(student);
    }

    grouped.forEach((grade, gradeStudents) {
      text += '\n$grade\n';

      gradeStudents.sort((a, b) {
        if (!a.isAbsent == false && !b.isAbsent == true) return 1;
        if (a.isArrived && !b.isArrived) return -1;
        if (!a.isArrived && b.isArrived) return 1;
        return 0;
      });

      text += gradeStudents.map((student) => student.name).join(' ') + '\n';
    });
  } catch (e) {
    text = 'Error fetching student list: $e';
  }

  text += '\n$followingText';
  return text;
}
