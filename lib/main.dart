import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kakao_flutter_sdk_user/kakao_flutter_sdk_user.dart';

import 'config/router/app_router.dart';
import 'firebase_options.dart';
import 'shared/theme/app_theme.dart';



Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  KakaoSdk.init(
    nativeAppKey: 'a1c9777515879c04248d1ba76bfc85c0',
    javaScriptAppKey: '4de65029b745f6837a1e3766011d40c9',
  );
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(goRouterProvider);

    return MaterialApp.router(
      title: '워킹 스쿨버스',
      theme: AppTheme.lightTheme,
      routerConfig: router,
    );
  }
}
