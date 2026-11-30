import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/preferences/app_preferences.dart';
import '../design_system/decorations/study_backdrop.dart';

/// Nền theo Cài đặt; `plain` ưu tiên nền trơn cho màn cần tập trung thao tác.
/// Lựa chọn trang trí vẫn được lưu khi chuyển giữa màn chi tiết và Home.
class RouteBackdrop extends ConsumerWidget {
  const RouteBackdrop({
    super.key,
    this.leaves = true,
    this.plain = false,
    required this.child,
  });

  final bool leaves;
  final bool plain;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferences = ref.watch(appPreferencesProvider);
    return StudyBackdrop(
      // Màn tác nghiệp ưu tiên đọc nội dung; lựa chọn trang trí vẫn giữ ở Home.
      grid: !plain && preferences.showGrid,
      leaves: !plain && leaves && preferences.showLeaves,
      child: child,
    );
  }
}
