import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../../shared/theme/app_theme.dart';
import '../providers/bus_controller.dart';
import '../providers/bus_selection_controller.dart';
import '../providers/selected_bus_provider.dart';

class ScanPage extends ConsumerStatefulWidget {
  const ScanPage({super.key});

  @override
  ConsumerState<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends ConsumerState<ScanPage> {
  final MobileScannerController controller = MobileScannerController();
  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: <Widget>[
          MobileScanner(
            controller: controller,
            onDetect: (capture) async {
              if (_isProcessing) return;
              final barcodes = capture.barcodes;
              for (final barcode in barcodes) {
                if (barcode.rawValue != null) {
                  _isProcessing = true;
                  final busId = barcode.rawValue!;
                  await controller.stop();
                  try {
                    await ref.read(busSelectionControllerProvider.notifier).addBus(busId);
                    ref.read(selectedBusIdProvider.notifier).state = busId;
                    await ref.read(busControllerProvider.notifier).loadBus(busId);
                    if (context.mounted) {
                      context.go('/home');
                    }
                  } catch (_) {
                    _isProcessing = false;
                    await controller.start();
                  }
                  break;
                }
              }
            },
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              margin: const EdgeInsets.all(20),
              height: 40,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: ColorDatas.background,
                borderRadius: BorderRadius.all(Radius.circular(16)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(width: 8),
                  Text(
                    '버스 선택 이후의 QR코드를 스캔해주세요.',
                    style: TextDatas.description.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    icon: const Icon(
                      Icons.close,
                      color: ColorDatas.onBackgroundSoft,
                      size: 20,
                    ),
                    onPressed: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/busSelection');
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
          Center(
            child: Container(
              margin: const EdgeInsets.only(bottom: 100),
              height: 180,
              width: 180,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: ColorDatas.primary,
                  width: 4,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}
