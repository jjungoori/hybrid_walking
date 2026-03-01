import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/animations.dart';
import '../../../../shared/widgets/buttons.dart';
import '../../../../shared/widgets/rive_anim.dart';
import '../providers/auth_providers.dart';

class LoginPage extends ConsumerWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authActionProvider);

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Padding(
          padding: DefaultDatas.pagePadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: DefaultDatas.noRoundPadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 16),
                      child: SizedBox(
                        height: 40,
                        width: 40,
                        child: OverflowBox(
                          maxWidth: 154,
                          maxHeight: 154,
                          child: const MyLogoAnim(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    MyOpacityRisingWidget(
                      child: Text(
                        '워킹 스쿨버스에\n오신 것을 환영합니다.',
                        style: TextDatas.title,
                      ),
                      startTime: 300,
                    ),
                    const SizedBox(height: 12),
                    MyOpacityRisingWidget(
                      child: Text(
                        '"워킹 스쿨버스"는 워킹스쿨버스 지도자 분들을 위한 어플리케이션입니다. '
                        '온라인 공동 출석체크, 학부모, 학생 명단 관리 기능을 사용하실 수 있습니다.',
                        style: TextDatas.description,
                      ),
                      startTime: 500,
                    ),
                  ],
                ),
              ),
              const Expanded(child: SizedBox()),
              const SizedBox(height: 16),
              MyOpacityRisingWidget(
                startTime: 900,
                child: SizedBox(
                  width: double.infinity,
                  child: MyAnimatedButton(
                    onPressed: authState.isLoading
                        ? () {}
                        : () async {
                            await ref.read(authActionProvider.notifier).loginWithKakao();
                          },
                    color: ColorDatas.secondary,
                    child: Center(
                      child: Padding(
                        padding: DefaultDatas.buttonPadding,
                        child: authState.isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    ColorDatas.onPrimaryContent,
                                  ),
                                ),
                              )
                            : Text(
                                '지금 시작하기',
                                style: TextDatas.title.copyWith(
                                  color: ColorDatas.onPrimaryContent,
                                  fontSize: 16,
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              if (authState.error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    authState.error!,
                    style: TextDatas.description.copyWith(color: ColorDatas.error),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
