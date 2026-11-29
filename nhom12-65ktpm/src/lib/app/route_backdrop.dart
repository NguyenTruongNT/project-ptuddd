import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/preferences/app_preferences.dart';
import '../design_system/decorations/study_backdrop.dart';

/// Bọc mỗi route bằng nền chung, theo công tắc "Nền caro"/"Lá rơi" trong Cài đặt.
/// `leaves: false` cho form, QR, bàn giao/xác nhận (quy ước của LeafFallOverlay).
class RouteBackdrop extends ConsumerWidget {
  const RouteBackdrop({super.key, this.leaves = true, required this.child});

  final bool leaves;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferences = ref.watch(appPreferencesProvider);
    return StudyBackdrop(
      grid: preferences.showGrid,
      leaves: leaves && preferences.showLeaves,
      child: child,
    );
  }
}
