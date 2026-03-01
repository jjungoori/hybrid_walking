import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/utils/app_utils.dart';
import '../../../../shared/widgets/alerts.dart';
import '../../../../shared/widgets/buttons.dart';
import '../../../../shared/widgets/text_fields.dart';
import '../../../bus/domain/entities/student.dart';
import '../../../bus/presentation/providers/bus_controller.dart';

class StudentListPage extends ConsumerStatefulWidget {
  const StudentListPage({super.key});

  @override
  ConsumerState<StudentListPage> createState() => _StudentListPageState();
}

class _StudentListPageState extends ConsumerState<StudentListPage> {
  bool isExpanded = false;
  int pageNumber = 0;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController fromController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    fromController.dispose();
    super.dispose();
  }

  void toggleBottomBox() {
    setState(() {
      isExpanded = !isExpanded;
    });
  }

  void resetPage() {
    setState(() {
      pageNumber = 0;
      nameController.clear();
      fromController.clear();
    });
  }

  Widget buildBottomPage() {
    if (pageNumber == 0) {
      return _MainPage(
        onAddStudent: () => setState(() => pageNumber = 1),
      );
    }
    if (pageNumber == 1) {
      return _AddStudentPage(
        nameController: nameController,
        fromController: fromController,
        onAdded: () {
          resetPage();
          toggleBottomBox();
        },
      );
    }
    return const SizedBox();
  }

  @override
  Widget build(BuildContext context) {
    final busState = ref.watch(busControllerProvider);
    final preStudents = busState.students;
    preStudents.sort((a, b) {
      return a.name.compareTo(b.name);
    },);
    final students = preStudents;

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
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
        child: Stack(
          children: [
            Column(
              children: [
                Row(
                  children: const [
                    Text('학생 명단 관리하기', style: TextDatas.title),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ScrollConfiguration(
                    behavior: ScrollConfiguration.of(context).copyWith(overscroll: false),
                    child: students.isEmpty
                        ? Center(
                            child: Text('아직 학생이 없습니다.', style: TextDatas.description),
                          )
                        : ListView.builder(
                            itemCount: students.length + 1,
                            itemBuilder: (context, index) {
                              if (index == students.length) {
                                return const SizedBox(height: 80);
                              }
                              final student = students[index];
                              return UserListItem(
                                name: student.name,
                                description: student.description,
                                actions: [
                                  IconButton(
                                    icon: const Icon(Icons.delete),
                                    onPressed: () {
                                      showDialog(
                                        context: context,
                                        builder: (_) => MyAlertDialog(
                                          title: '학생 삭제',
                                          content: '정말로 ${student.name} 학생을 삭제하시겠습니까?',
                                          confirmColor: Colors.red,
                                          onConfirm: () {
                                            ref.read(busControllerProvider.notifier).removeStudent(student.id);
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(content: Text('학생이 삭제되었습니다. -> ${student.name}')),
                                            );
                                            Navigator.pop(context);
                                          },
                                          onCancel: () => Navigator.pop(context),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              );
                            },
                          ),
                  ),
                ),
              ],
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: SafeArea(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  width: double.infinity,
                  height: isExpanded ? 400 : 50,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: ColorDatas.shadow,
                        offset: const Offset(0, 4),
                        blurRadius: 16,
                      ),
                    ],
                  ),
                  child: isExpanded
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(
                              child: IconButton(
                                onPressed: () {
                                  toggleBottomBox();
                                  resetPage();
                                },
                                icon: const Icon(Icons.keyboard_arrow_down),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Expanded(
                              child: ScrollConfiguration(
                                behavior: ScrollConfiguration.of(context).copyWith(overscroll: false),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 24),
                                  child: buildBottomPage(),
                                ),
                              ),
                            ),
                          ],
                        )
                      : Column(
                          children: [
                            IconButton(
                              onPressed: toggleBottomBox,
                              icon: const Icon(Icons.keyboard_arrow_up),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MainPage extends ConsumerWidget {
  final VoidCallback onAddStudent;

  const _MainPage({
    required this.onAddStudent,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('학생 명단 관리하기', style: TextDatas.subtitle),
        const SizedBox(height: 16),
        MyLineButton(text: '학생 직접 추가하기', onPressed: onAddStudent),
        MyLineButton(
          text: '학생 참여 링크 복사하기',
          onPressed: () {
            final busState = ref.read(busControllerProvider);
            final busId = busState.busId ?? '';
            final busName = busState.overview?.busName ?? '';
            Clipboard.setData(
              ClipboardData(text: 'https://walking-school-bus-kr-application.web.app/?busID=$busId&busName=$busName'),
            );
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('클리보드에 복사되었습니다.')),
            );
          },
        ),
        MyLineButton(
          text: '학생 참여 링크 공유하기',
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('구현중인 기능입니다.')),
            );
          },
        ),
        MyLineButton(
          text: '받은 참여 신청 보기',
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('구현중인 기능입니다.')),
            );
          },
        ),
      ],
    );
  }
}

class _AddStudentPage extends ConsumerWidget {
  final TextEditingController nameController;
  final TextEditingController fromController;
  final VoidCallback onAdded;

  const _AddStudentPage({
    required this.nameController,
    required this.fromController,
    required this.onAdded,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('직접 추가하기', style: TextDatas.subtitle),
          const SizedBox(height: 16),
          TextField(
            controller: nameController,
            decoration: InputDecoration(
              labelText: '학생 이름',
              labelStyle: const TextStyle(color: Colors.grey),
              counterText: '${nameController.text.length}/20',
              enabledBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: Colors.transparent),
                borderRadius: BorderRadius.circular(8.0),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: Colors.transparent),
                borderRadius: BorderRadius.circular(8.0),
              ),
              filled: true,
              fillColor: ColorDatas.background,
            ),
            cursorColor: Colors.grey,
            inputFormatters: [LengthLimitingTextInputFormatter(20)],
            onChanged: (text) => (context as Element).markNeedsBuild(),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: fromController,
            decoration: InputDecoration(
              labelText: '학생 분류 (예: 6-3)',
              labelStyle: const TextStyle(color: Colors.grey),
              counterText: '${fromController.text.length}/20',
              enabledBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: Colors.transparent),
                borderRadius: BorderRadius.circular(8.0),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: Colors.transparent),
                borderRadius: BorderRadius.circular(8.0),
              ),
              filled: true,
              fillColor: ColorDatas.background,
            ),
            cursorColor: Colors.grey,
            inputFormatters: [LengthLimitingTextInputFormatter(20)],
            onChanged: (text) => (context as Element).markNeedsBuild(),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 60.0,
            child: MyAnimatedButton(
              onPressed: () {
                final busState = ref.read(busControllerProvider);
                final busId = busState.busId;
                if (busId == null) return;

                ref.read(busControllerProvider.notifier).addStudent(
                      Student(
                        id: '',
                        name: nameController.text,
                        busId: busId,
                        description: fromController.text,
                        isArrived: false,
                        isAbsent: false,
                      ),
                    );
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('학생이 추가되었습니다.')),
                );
                onAdded();
              },
              color: ColorDatas.secondary,
              child: Center(
                child: Text(
                  '추가하기',
                  style: TextDatas.description.copyWith(color: ColorDatas.onPrimaryTitle),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class UserListItem extends StatelessWidget {
  final String name;
  final String? description;
  final List<Widget>? actions;

  const UserListItem({
    super.key,
    required this.name,
    this.description,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 2),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: const Color(0xffF5F5F5),
        ),
        child: Row(
          children: [
            Text(
              truncateWithEllipsis(4, name, dotsAtEnd: false),
              style: TextDatas.description.copyWith(
                fontSize: 22,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(width: 8),
            Text(
              truncateWithEllipsis(4, description),
              style: TextDatas.description.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Expanded(child: SizedBox()),
            if (actions != null) Row(children: actions!),
          ],
        ),
      ),
    );
  }
}

class MyLineButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;

  const MyLineButton({
    super.key,
    required this.text,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return MyAnimatedButton(
      onPressed: onPressed ?? () {},
      color: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 4),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: ColorDatas.onBackgroundSoft,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              text,
              style: TextDatas.description.copyWith(fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }
}
