import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

void myShowModalBottomSheet(BuildContext context, Widget child) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16.0)),
    ),
    backgroundColor: Colors.transparent,
    builder: (BuildContext context) {
      final mediaQuery = MediaQuery.of(context);
      final keyboardHeight = mediaQuery.viewInsets.bottom;

      return GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Padding(
          padding: EdgeInsets.only(bottom: keyboardHeight),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 8),
            padding: DefaultDatas.modalPadding,
            decoration: BoxDecoration(
              color: ColorDatas.background,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16.0),
                topRight: Radius.circular(16.0),
              ),
            ),
            child: SingleChildScrollView(
              child: child,
            ),
          ),
        ),
      );
    },
  );
}

String getDayOfWeek() {
  switch (DateTime.now().weekday) {
    case 1:
      return '월요일';
    case 2:
      return '화요일';
    case 3:
      return '수요일';
    case 4:
      return '목요일';
    case 5:
      return '금요일';
    case 6:
      return '토요일';
    case 7:
      return '일요일';
    default:
      return '';
  }
}

String truncateWithEllipsis(int cutoff, String? text, {bool dotsAtEnd = true}) {
  if (text == null) {
    return '';
  }
  if (text.length <= cutoff) {
    return text;
  }
  if (dotsAtEnd) {
    return '${text.substring(0, cutoff)}...';
  }
  return text.substring(0, cutoff);
}
