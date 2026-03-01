import 'package:kakao_flutter_sdk_user/kakao_flutter_sdk_user.dart';

Future<String?> getKakaoNickname() async {
  try {
    final user = await UserApi.instance.me();
    return user.kakaoAccount?.profile?.nickname;
  } catch (_) {
    return null;
  }
}
