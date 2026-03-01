import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/utils/app_utils.dart';
import '../../../../shared/widgets/alerts.dart';
import '../../../../shared/widgets/animations.dart';
import '../../../../shared/widgets/buttons.dart';
import '../../../../shared/widgets/text_fields.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../providers/bus_controller.dart';
import '../providers/bus_selection_controller.dart';
import '../providers/selected_bus_provider.dart';

class BusSelectionPage extends ConsumerStatefulWidget {
  const BusSelectionPage({super.key});

  @override
  ConsumerState<BusSelectionPage> createState() => _BusSelectionPageState();
}

class _BusSelectionPageState extends ConsumerState<BusSelectionPage> {
  final ScrollController _scrollController = ScrollController();
  int previousBusCount = 0;
  bool busesCanLoad = false;
  ProviderSubscription<BusSelectionState>? _busSelectionSub;
  bool _initializedForUser = false;
  ProviderSubscription<AsyncValue<dynamic>>? _authSub;

  @override
  void initState() {
    super.initState();

    final authState = ref.read(authStateProvider);
    final user = authState.value;
    if (user != null && !_initializedForUser) {
      _initializedForUser = true;
      Future(() {
        ref
            .read(busSelectionControllerProvider.notifier)
            .initializeForUser(user.id, user.email);
      });
    }

    _authSub = ref.listenManual<AsyncValue<dynamic>>(
      authStateProvider,
      (previous, next) {
        if (_initializedForUser) return;
        final nextUser = next.value;
        if (nextUser == null) return;
        _initializedForUser = true;
        Future(() {
          ref
              .read(busSelectionControllerProvider.notifier)
              .initializeForUser(nextUser.id, nextUser.email);
        });
      },
    );

    _busSelectionSub = ref.listenManual<BusSelectionState>(
      busSelectionControllerProvider,
      (previous, next) {
        if (_scrollController.hasClients && previousBusCount != 0) {
          Future.delayed(const Duration(milliseconds: 50), () {
            _scrollController.animateTo(
              _scrollController.position.maxScrollExtent,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCirc,
            );
          });
        }
        previousBusCount = next.buses.length;
      },
    );

    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) {
        setState(() => busesCanLoad = true);
      }
    });
  }

  @override
  void dispose() {
    _authSub?.close();
    _busSelectionSub?.close();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(busSelectionControllerProvider);

    return Scaffold(

      appBar: AppBar(

        actions: [
          IconButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (_) {
                  return MyAlertDialog(
                    title: '로그아웃',
                    content: '정말 로그아웃 하시겠습니까?',
                    onConfirm: () async {
                      await ref.read(authActionProvider.notifier).logout();
                      if (context.mounted) {
                        context.go('/login');
                      }
                    },
                    onCancel: () {
                      Navigator.pop(context);
                    },
                  );
                },
              );
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: DefaultDatas.pagePadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MyOpacityRisingWidget(
                startTime: 300,
                child: Padding(
                  padding: DefaultDatas.noRoundPadding,
                  child: Text('버스 선택하기', style: TextDatas.title),
                ),
              ),
              if (state.error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    state.error!,
                    style: TextDatas.description.copyWith(color: ColorDatas.error),
                  ),
                ),
              const SizedBox(height: 24),
              Builder(
                builder: (context) {
                  final count = state.buses.length + (state.isAddingBus ? 1 : 0);

                  if ((state.isLoading && count == 0) || !busesCanLoad) {
                    return const Expanded(
                      child: Center(
                        child: CircularProgressIndicator(color: ColorDatas.primary),
                      ),
                    );
                  }

                  return Expanded(
                    child: ScrollConfiguration(
                      behavior: const ScrollBehavior().copyWith(overscroll: false),
                      child: ListView.builder(
                        controller: _scrollController,
                        itemCount: count + 1,
                        itemBuilder: (context, index) {
                          if (index < count) {
                            if (state.isAddingBus && index == count - 1) {
                              return const MyOpacityRisingWidget(
                                child: MyAnimatedBusLoadingButton(),
                                startTime: 30,
                              );
                            }
                            final bus = state.buses[index];
                            return MyOpacityRisingWidget(
                              startTime: 30,
                              child: MyAnimatedBusButton(
                                title: bus.name,
                                onPressed: () {
                                  ref.read(selectedBusIdProvider.notifier).state = bus.id;
                                  Future(() {
                                    if (context.mounted) {
                                      context.go('/home');
                                    }
                                  });
                                },
                                onLongPress: () {
                                  showDialog(
                                    context: context,
                                    builder: (_) => MyAlertDialog(
                                      title: '버스 삭제',
                                      content: '정말로 ${bus.name} 버스를 삭제하시겠습니까?',
                                      confirmColor: Colors.red,
                                      onConfirm: () async {
                                        await ref
                                            .read(busSelectionControllerProvider.notifier)
                                            .deleteBus(bus.id);
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text('버스가 삭제되었습니다. -> ${bus.name}')),
                                          );
                                        }
                                        if (context.mounted) {
                                          Navigator.pop(context);
                                        }
                                      },
                                      onCancel: () => Navigator.pop(context),
                                    ),
                                  );
                                },
                              ),
                            );
                          }
                          return const MyOpacityRisingWidget(
                            child: MyAnimatedAddBusButton(),
                            startTime: 100,
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MyAnimatedBusButton extends StatelessWidget {
  final String title;
  final VoidCallback onPressed;
  final VoidCallback? onLongPress;

  const MyAnimatedBusButton({
    super.key,
    required this.title,
    required this.onPressed,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: MyAnimatedButton(
        onPressed: onPressed,
        onLongPress: onLongPress,
        color: Colors.white,
        gradient: const LinearGradient(
          colors: [ColorDatas.primary, ColorDatas.secondary],
          end: Alignment.topLeft,
          begin: Alignment.bottomRight,
        ),
        child: Padding(
          padding: DefaultDatas.buttonPadding,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                title,
                style: TextDatas.description.copyWith(
                  color: ColorDatas.onPrimaryTitle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MyAnimatedBusLoadingButton extends StatelessWidget {
  const MyAnimatedBusLoadingButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: MyAnimatedButton(
        onPressed: () {},
        color: Colors.white,
        gradient: const LinearGradient(
          colors: [ColorDatas.primary, ColorDatas.secondary],
          end: Alignment.topLeft,
          begin: Alignment.bottomRight,
        ),
        child: Padding(
          padding: DefaultDatas.buttonPadding,
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(color: ColorDatas.primary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MyAnimatedAddBusButton extends ConsumerWidget {
  final bool only;
  final double minSize;

  const MyAnimatedAddBusButton({
    super.key,
    this.only = false,
    this.minSize = 140.0,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MyAnimatedButton(
      onPressed: () {
        myShowModalBottomSheet(
          context,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              AspectRatio(
                aspectRatio: 2,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    LayoutBuilder(
                      builder: (context, constraints) {
                        return SizedBox(
                          width: max(constraints.maxHeight * 0.7, minSize),
                          child: AspectRatio(
                            aspectRatio: 1,
                            child: MyAnimatedSquareButton(
                              color: ColorDatas.background,
                              shadows: [
                                BoxShadow(
                                  color: ColorDatas.shadow,
                                  offset: const Offset(0, 0),
                                  blurRadius: 16,
                                ),
                              ],
                              title: Text('내가 만들기', style: TextDatas.subtitle),
                              description: const SizedBox(),
                              onPressed: () {
                                Navigator.pop(context);
                                myShowModalBottomSheet(
                                  context,
                                  Builder(
                                    builder: (context) {
                                      final busNameController = TextEditingController();
                                      final busDescriptionController = TextEditingController();
                                      return Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          MyTextField(
                                            hintText: '버스 이름',
                                            controller: busNameController,
                                          ),
                                          const SizedBox(height: 8),
                                          MyTextField(
                                            hintText: '버스 메모',
                                            controller: busDescriptionController,
                                          ),
                                          const SizedBox(height: 16),
                                          SizedBox(
                                            width: double.infinity,
                                            height: 60,
                                            child: MyAnimatedButton(
                                              onPressed: () {
                                                ref.read(busSelectionControllerProvider.notifier).createBus(
                                                      busNameController.text,
                                                      busDescriptionController.text,
                                                    );
                                                Navigator.pop(context);
                                              },
                                              color: ColorDatas.secondary,
                                              child: Center(
                                                child: Text(
                                                  '버스 만들기!',
                                                  style: TextDatas.description.copyWith(
                                                    color: ColorDatas.onPrimaryTitle,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                );
                              },
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        return SizedBox(
                          width: max(constraints.maxHeight * 0.7, minSize),
                          child: AspectRatio(
                            aspectRatio: 1,
                            child: MyAnimatedSquareButton(
                              color: ColorDatas.background,
                              shadows: [
                                BoxShadow(
                                  color: ColorDatas.shadow,
                                  offset: const Offset(0, 0),
                                  blurRadius: 16,
                                ),
                              ],
                              title: Text('참여하기', style: TextDatas.subtitle),
                              description: const SizedBox(),
                              onPressed: () {
                                Navigator.pop(context);
                                context.push('/scan');
                              },
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
      color: only ? ColorDatas.secondary : Colors.transparent,
      child: Padding(
        padding: DefaultDatas.buttonPadding,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: Image.asset(
                'assets/images/plusIcon.png',
                color: only ? ColorDatas.onPrimaryTitle : ColorDatas.onBackgroundSoft,
              ),
            ),
            const SizedBox(width: 18),
            Text(
              '버스 추가하기',
              style: TextDatas.description.copyWith(
                color: only ? ColorDatas.onPrimaryTitle : ColorDatas.onBackgroundSoft,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
