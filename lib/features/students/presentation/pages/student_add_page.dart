import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/buttons.dart';
import '../../../bus/domain/entities/student.dart';
import '../../../bus/presentation/providers/bus_controller.dart';

class StudentAddPage extends ConsumerStatefulWidget {
  const StudentAddPage({super.key});

  @override
  ConsumerState<StudentAddPage> createState() => _StudentAddPageState();
}

class _StudentAddPageState extends ConsumerState<StudentAddPage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController fromController = TextEditingController();
  final FocusNode nameFocusNode = FocusNode();
  final FocusNode fromFocusNode = FocusNode();

  @override
  void dispose() {
    nameController.dispose();
    fromController.dispose();
    nameFocusNode.dispose();
    fromFocusNode.dispose();
    super.dispose();
  }

  void _clearFields() {
    nameController.clear();
    fromController.clear();
    setState(() {});
  }

  void _addStudent() {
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
    _clearFields();
    nameFocusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: const [
                Text('학생 연속으로 추가하기', style: TextDatas.title),
              ],
            ),
            const SizedBox(height: 16),
            Text('직접 추가하기', style: TextDatas.subtitle),
            const SizedBox(height: 16),
            TextField(
              controller: nameController,
              focusNode: nameFocusNode,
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
              textInputAction: TextInputAction.next,
              onSubmitted: (_) => fromFocusNode.requestFocus(),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: fromController,
              focusNode: fromFocusNode,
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
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _addStudent(),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 60.0,
              child: MyAnimatedButton(
                onPressed: _addStudent,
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
      ),
    );
  }
}
