import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/animations.dart';
import '../../../../shared/widgets/buttons.dart';

class AllFeaturesPage extends StatelessWidget {
  const AllFeaturesPage({super.key});

  static const List<FeatureItemData> _items = [
    FeatureItemData(
      icon: Icons.directions_bus_filled,
      title: '버스 선택',
      description: '운행할 버스를 선택합니다.',
      route: '/busSelection',
    ),
    FeatureItemData(
      icon: Icons.dashboard,
      title: '홈',
      description: '버스 개요와 메모를 확인합니다.',
      route: '/home',
    ),
    FeatureItemData(
      icon: Icons.qr_code_scanner,
      title: 'QR 스캔',
      description: 'QR 코드를 스캔합니다.',
      route: '/scan',
    ),
    FeatureItemData(
      icon: Icons.groups,
      title: '학생 목록',
      description: '학생 명단과 상태를 확인합니다.',
      route: '/studentList',
    ),
    FeatureItemData(
      icon: Icons.person_add_alt_1,
      title: '학생 연속으로 추가하기',
      description: '학생을 연속으로 빠르게 추가합니다.',
      route: '/studentAdd',
    ),
    FeatureItemData(
      icon: Icons.note_alt,
      title: '출석 노트',
      description: '출석 정보를 확인하고 공유합니다.',
      route: '/note',
    ),
    FeatureItemData(
      icon: Icons.info_outline,
      title: '앱 안내',
      description: '주요 기능 사용법을 확인합니다.',
    ),
    FeatureItemData(
      icon: Icons.support_agent,
      title: '문의하기',
      description: '운영팀에 도움을 요청합니다.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorDatas.background,
      appBar: AppBar(
  
      ), 
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        child: Column(
          children: [ 
            Row(
              children: const [
                Text('모든 기능 보기', style: TextDatas.title),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ClipRect(
                child: ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context).copyWith(overscroll: false),
                  child: ListView.builder(
                    clipBehavior: Clip.hardEdge,
                    padding: const EdgeInsets.only(top: 24, bottom: 20),
                    itemCount: _items.length,
                    itemBuilder: (context, index) {
                      final item = _items[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: MyOpacityRisingWidget(
                        startTime: 60 * index,
                        child: FeatureItemTile(item: item),
                      ),
                    );
                  },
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

class FeatureItemData {
  final IconData icon;
  final String title;
  final String description;
  final String? route;

  const FeatureItemData({
    required this.icon,
    required this.title,
    required this.description,
    this.route,
  });
}

class FeatureItemTile extends StatelessWidget {
  final FeatureItemData item;

  const FeatureItemTile({
    super.key,
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    final isClickable = item.route != null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: MyAnimatedButton(
        onPressed: isClickable ? () => context.push(item.route!) : () {},
        color: ColorDatas.background,
        shadows: [
          BoxShadow(
            color: ColorDatas.shadow,
            offset: const Offset(0, 4),
            blurRadius: 16,
          ),
        ],
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(item.icon, color: ColorDatas.onBackgroundSoft, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: TextDatas.homeButton.copyWith(color: ColorDatas.onBackground),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.description,
                      style: TextDatas.description.copyWith(color: ColorDatas.onBackgroundSoft),
                    ),
                  ],
                ),
              ),
              if (isClickable)
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Icon(Icons.chevron_right, color: ColorDatas.onBackgroundSoft),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
