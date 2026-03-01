import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/utils/share_text.dart';
import '../../../../shared/widgets/alerts.dart';
import '../../../../shared/widgets/animations.dart';
import '../../../../shared/widgets/buttons.dart';
import '../../../bus/domain/entities/student.dart';
import '../../../bus/presentation/providers/bus_controller.dart';
import '../../../bus/presentation/providers/students_stream_provider.dart';
import '../providers/note_providers.dart';

List<String> getFromList(List<Student> students) {
  final fromList = <String>[];
  for (final student in students) {
    final description = student.description.trim();
    if (!fromList.contains(description)) {
      fromList.add(description);
    }
  }
  fromList.sort((a, b) => a.compareTo(b));
  return fromList;
}

class NotePage extends ConsumerWidget {
  const NotePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final studentsAsync = ref.watch(studentsStreamProvider);
    final editMode = ref.watch(noteEditModeProvider);

    return Scaffold(
      backgroundColor: ColorDatas.background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: ColorDatas.onBackgroundSoft),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              _showShareDialog(context, ref);
            },
          ),
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              ref.read(noteEditModeProvider.notifier).state = !editMode;
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
        child: studentsAsync.when(
          data: (students) {
            final fromList = getFromList(students);
            fromList.sort((a, b) => a.compareTo(b));
            students.sort((a, b) => a.name.compareTo(b.name));

            if (fromList.isEmpty) {
              return Center(
                child: Text('아직 학생이 없습니다.', style: TextDatas.description),
              );
            }

            return ListView.builder(
              itemCount: fromList.length + (editMode ? 1 : 0),
              itemBuilder: (_, index) {
                if (index == fromList.length && editMode) {
                  return const SizedBox(height: 20);
                }
                final from = fromList[index];
                return StudentSection(
                  from: from,
                  students: students.where((element) => element.description.trim() == from).toList(),
                );
              },
            );
          },
          loading: () => shimmerPlaceholder(),
          error: (error, _) => Center(
            child: Text('에러: $error', style: TextDatas.description),
          ),
        ),
      ),
    );
  }
}

void _showShareDialog(BuildContext context, WidgetRef ref) {
  showDialog(
    context: context,
    builder: (context) {
      bool isAttendance = true;
      return MyChildAlertDialog(
        title: '노트 공유',
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: ToggleAttendanceButton(
              onSelect: (value) => isAttendance = value,
            ),
          ),
        ),
        onConfirm: () async {
          final students = ref.read(studentsStreamProvider).value ?? [];
          final text = buildStudentListShareText(
            students: students,
            followingText: isAttendance ? '등교하였습니다.' : '하교하였습니다.',
          );
          await Share.share(text);
          if (context.mounted) Navigator.pop(context);
        },
        onCancel: () => Navigator.pop(context),
      );
    },
  );
}

Widget shimmerPlaceholder() {
  return Shimmer.fromColors(
    baseColor: Colors.grey[300]!,
    highlightColor: Colors.grey[100]!,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(
        3,
        (sectionIndex) => Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: DefaultDatas.noRoundPadding,
                child: Container(
                  width: 100,
                  height: 24,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  childAspectRatio: 2 / 1.3,
                  crossAxisSpacing: 4,
                  mainAxisSpacing: 4,
                ),
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 5,
                itemBuilder: (_, index) => Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class StudentSection extends ConsumerWidget {
  final String from;
  final List<Student> students;

  const StudentSection({
    super.key,
    required this.from,
    required this.students,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final editMode = ref.watch(noteEditModeProvider);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: DefaultDatas.noRoundPadding,
            child: Text(
              from,
              style: TextDatas.title.copyWith(fontSize: 20),
            ),
          ),
          const SizedBox(height: 8),
          GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              childAspectRatio: 2 / 1.3,
              crossAxisSpacing: 4,
              mainAxisSpacing: 4,
            ),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: students.length,
            itemBuilder: (_, index) {
              return StudentItem(student: students[index], editMode: editMode);
            },
          ),
        ],
      ),
    );
  }
}

class StudentItem extends ConsumerWidget {
  final Student student;
  final bool editMode;

  const StudentItem({
    super.key,
    required this.student,
    required this.editMode,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = student.isAbsent
        ? Colors.red
        : (student.isArrived ? ColorDatas.primary : ColorDatas.backgroundSoft);

    void update(Student updated) {
      ref.read(busControllerProvider.notifier).updateStudent(updated);
    }

    if (editMode) {
      return ShakingWidget(
        child: MyAnimatedButton(
          color: color,
          onPressed: () => update(student.copyWith(isAbsent: true, isArrived: false)),
          onLongPress: () => update(student.copyWith(isAbsent: false)),
          child: Center(
            child: Text(
              student.name,
              maxLines: 1,
              overflow: TextOverflow.fade,
              softWrap: false,
              style: TextDatas.description.copyWith(
                fontSize: 18,
                color: student.isAbsent ? Colors.white : null,
              ),
            ),
          ),
        ),
      );
    }

    return MyAnimatedButton(
      color: color,
      onPressed: () {
        if (student.isAbsent) return;
        update(student.copyWith(isArrived: true));
      },
      onLongPress: () => update(student.copyWith(isArrived: false)),
      child: Center(
        child: Text(
          student.name,
          maxLines: 1,
          overflow: TextOverflow.fade,
          softWrap: false,
          style: TextDatas.description.copyWith(
            fontSize: 18,
            color: student.isAbsent ? Colors.white : null,
          ),
        ),
      ),
    );
  }
}

class ToggleAttendanceButton extends StatefulWidget {
  final Function(bool) onSelect;

  const ToggleAttendanceButton({
    super.key,
    required this.onSelect,
  });

  @override
  State<ToggleAttendanceButton> createState() => _ToggleAttendanceButtonState();
}

class _ToggleAttendanceButtonState extends State<ToggleAttendanceButton> {
  bool _isAttendance = true;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggleAttendance,
      child: Container(
        width: 200,
        height: 50,
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(25),
        ),
        child: Stack(
          children: [
            AnimatedPositioned(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              left: _isAttendance ? 0 : 100,
              child: Container(
                width: 100,
                height: 50,
                decoration: BoxDecoration(
                  color: ColorDatas.secondary,
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
            ),
            Row(
              children: [
                const Expanded(
                  child: Center(
                    child: Text(
                      '등교',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const Expanded(
                  child: Center(
                    child: Text(
                      '하교',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _toggleAttendance() {
    setState(() {
      _isAttendance = !_isAttendance;
    });
    widget.onSelect(_isAttendance);
  }
}
