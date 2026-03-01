import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/animations.dart';
import '../../../../shared/widgets/rive_anim.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

class SplashPage extends ConsumerWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Padding(
        padding: DefaultDatas.pagePadding,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            MyOpacityRisingWidget(
              child: Text(
                '오신 것을 환영해요!',
                style: TextDatas.splashTitle,
              ),
              startTime: 2000,
              onEnd: () {
                final authState = ref.read(authStateProvider);
                final isLoggedIn = authState.value != null;
                if (isLoggedIn) {
                  context.go('/busSelection');
                } else {
                  context.go('/login');
                }
              },
            ),
            const Center(child: MyLogoAnim()),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
