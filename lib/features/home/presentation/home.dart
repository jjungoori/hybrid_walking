import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pretty_qr_code/pretty_qr_code.dart';
import 'package:shimmer/shimmer.dart';

import '../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/animations.dart';
import '../../../shared/widgets/buttons.dart';
import '../../bus/presentation/providers/bus_controller.dart';
import '../../bus/presentation/providers/selected_bus_provider.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  bool minimumLoadingTimeDone = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        setState(() => minimumLoadingTimeDone = true);
      }
    });

    Future.microtask(() {
      final busId = ref.read(selectedBusIdProvider);
      if (busId != null) {
        ref.read(busControllerProvider.notifier).loadBus(busId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final busState = ref.watch(busControllerProvider);
    final selectedBusId = ref.watch(selectedBusIdProvider);
    final busId = busState.busId ?? selectedBusId;

    ref.listen<String?>(selectedBusIdProvider, (previous, next) {
      if (next == null) return;
      if (next == busState.busId) return;
      Future(() {
        ref.read(busControllerProvider.notifier).loadBus(next);
      });
    });

    if (busState.isLoading || !minimumLoadingTimeDone) {
      return Scaffold(
        backgroundColor: ColorDatas.background,
        appBar: AppBar(),
        body: HomePageShimmer(),
      );
    }

    return Scaffold(
      backgroundColor: ColorDatas.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: ColorDatas.onBackgroundSoft),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/busSelection');
            }
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 10.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    busState.overview?.busName ?? '버스',
                    style: TextDatas.title.copyWith(
                      color: ColorDatas.secondary,
                      fontWeight: FontWeight.w700,
                      fontSize: 40,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 8, bottom: 6),
                    child: Text(
                      '선택됨',
                      style: TextDatas.description.copyWith(fontWeight: FontWeight.w600),
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(height: 16),
            const MyOpacityRisingWidget(startTime: 0, child: BusStatusWidget()),
            const SizedBox(height: 12),
            Row(
              children: [
                Flexible(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: SizedBox(
                      width: 175,
                      height: 175,
                      child: MyOpacityRisingWidget(
                        startTime: 100,
                        child: MyAnimatedButton(
                          onPressed: () {
                            if (busId == null) return;
                            context.push('/allFeatures');
                          },
                          color: ColorDatas.background,
                          shadows: [
                            BoxShadow(
                              color: ColorDatas.shadow,
                              offset: const Offset(0, 4),
                              blurRadius: 16,
                            ),
                          ],
                          child: Padding(
                            padding: const EdgeInsets.only(top: 8.0, left: 8.0),
                            child: Text('모든 기능', style: TextDatas.homeButton),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Flexible(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: SizedBox(
                      width: 175,
                      height: 175,
                      child: MyOpacityRisingWidget(
                        startTime: 200,
                        child: MyAnimatedButton(
                          onPressed: () {
                            if (busId == null) return;
                            context.push('/note');
                          },
                          color: ColorDatas.background,
                          shadows: [
                            BoxShadow(
                              color: ColorDatas.shadow,
                              offset: const Offset(0, 4),
                              blurRadius: 16,
                            ),
                          ],
                          child: Padding(
                            padding: const EdgeInsets.only(top: 8.0, left: 8.0),
                            child: Text('출석 노트', style: TextDatas.homeButton),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 175,
              width: double.infinity,
              child: MyOpacityRisingWidget(
                startTime: 300,
                child: MyAnimatedButton(
                  onPressed: () {
                    if (busId == null) return;
                    final controller = TextEditingController(
                      text: busState.overview?.description ?? '',
                    );
                    showDialog<void>(
                      context: context,
                      builder: (context) {
                        return Dialog(
                          backgroundColor: ColorDatas.background,
                          shape: RoundedRectangleBorder(
                            borderRadius: DefaultDatas.borderRadius,
                          ),
                          child: Padding(
                            padding: DefaultDatas.modalPadding,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Padding(
                                  padding: DefaultDatas.noRoundPadding,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('버스 메모 수정하기', style: TextDatas.subtitle),
                                      const SizedBox(height: 16),
                                      TextField(
                                        controller: controller,
                                        maxLines: 5,
                                        decoration: InputDecoration(
                                          hintText: '메모 사항을 입력하세요.',
                                          hintStyle: TextDatas.description,
                                          filled: true,
                                          fillColor: ColorDatas.backgroundSoft,
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(12),
                                            borderSide: BorderSide.none,
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(12),
                                            borderSide: BorderSide.none,
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(12),
                                            borderSide: BorderSide.none,
                                          ),
                                          contentPadding: const EdgeInsets.all(12),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 24),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                  children: [
                                    Expanded(
                                      child: MyAnimatedButton(
                                        onPressed: () => Navigator.pop(context),
                                        color: ColorDatas.backgroundSoft,
                                        child: Center(
                                          child: Text(
                                            '취소',
                                            style: TextStyle(
                                              color: ColorDatas.onBackgroundSoft,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: MyAnimatedButton(
                                        onPressed: () async {
                                          final text = controller.text.trim();
                                          await ref
                                              .read(busControllerProvider.notifier)
                                              .updateBusDescription(text);
                                          if (context.mounted) {
                                            Navigator.pop(context);
                                          }
                                        },
                                        color: ColorDatas.secondary,
                                        child: Center(
                                          child: Text(
                                            '저장',
                                            style: TextStyle(
                                              color: ColorDatas.onPrimaryTitle,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                  color: ColorDatas.background,
                  shadows: [
                    BoxShadow(
                      color: ColorDatas.shadow,
                      offset: const Offset(0, 4),
                      blurRadius: 16,
                    ),
                  ],
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8.0, left: 8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Memo', style: TextDatas.description),
                        const SizedBox(height: 8),
                        if((busState.overview?.description ?? '').isNotEmpty)
                          Text(
                            busState.overview!.description,
                            style: TextDatas.subtitle,
                            maxLines: 5,
                            overflow: TextOverflow.ellipsis,
                          )
                        else
                          Text(
                          '메모가 비었습니다.',
                          style: TextDatas.description,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}

class BusStatusWidget extends ConsumerWidget {
  const BusStatusWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busState = ref.watch(busControllerProvider);
    final overview = busState.overview;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      height: 175,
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
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '개요',
                style: TextDatas.subtitle.copyWith(color: ColorDatas.onBackgroundSoft),
              ),
              const SizedBox(height: 8),
              Text(
                '소속 학생: ${overview?.studentCount ?? 0}명',
                style: TextDatas.description.copyWith(color: ColorDatas.onBackgroundSoft),
              ),
              const SizedBox(height: 8),
              Text(
                '소속 지도사: ${overview?.leaderCount ?? 0}명',
                style: TextDatas.description.copyWith(color: ColorDatas.onBackgroundSoft),
              ),
              const SizedBox(height: 8),
              Text(
                '담당자: ${overview?.leaderName ?? ''}',
                style: TextDatas.description.copyWith(color: ColorDatas.onBackgroundSoft),
              )
            ],
          ),
          Align(
            alignment: Alignment.topRight,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  height: 30,
                  width: 120,
                  decoration: BoxDecoration(
                    color: ColorDatas.secondary,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text(
                      '지도사 QR 코드',
                      style: TextDatas.description.copyWith(
                        color: ColorDatas.onPrimaryTitle,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 80,
                  width: 80,
                  child: PrettyQrView.data(
                    data: busState.busId ?? '',
                    decoration: const PrettyQrDecoration(
                      shape: PrettyQrSmoothSymbol(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class HomePageShimmer extends StatelessWidget {
  const HomePageShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 10.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Shimmer.fromColors(
                  baseColor: Colors.grey[300]!,
                  highlightColor: Colors.grey[100]!,
                  child: Container(
                    width: 150,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Shimmer.fromColors(
                  baseColor: Colors.grey[300]!,
                  highlightColor: Colors.grey[100]!,
                  child: Container(
                    width: 60,
                    height: 24,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Container(
              height: 175,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Flexible(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Shimmer.fromColors(
                    baseColor: Colors.grey[300]!,
                    highlightColor: Colors.grey[100]!,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Flexible(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Shimmer.fromColors(
                    baseColor: Colors.grey[300]!,
                    highlightColor: Colors.grey[100]!,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Container(
              height: 175,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
