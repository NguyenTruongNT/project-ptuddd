import 'package:flutter/material.dart';

import '../theme/studyshare_theme.dart';
import 'grid_paper.dart';
import 'leaf_fall_overlay.dart';

/// Nền chung của mỗi màn: màu canvas + caro + lá rơi (đều nằm dưới nội dung).
/// Scaffold trong theme trong suốt nên nền này hiện ra; màn nào tự đặt
/// `backgroundColor` (camera QR, splash) sẽ che nền này.
class StudyBackdrop extends StatelessWidget {
  const StudyBackdrop({
    super.key,
    required this.grid,
    required this.leaves,
    required this.child,
  });

  final bool grid;
  final bool leaves;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: StudyShareTheme.canvasOf(Theme.of(context)),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (grid)
            const IgnorePointer(
              child: CustomPaint(painter: GridPaperPainter()),
            ),
          if (leaves) const IgnorePointer(child: LeafFallOverlay()),
          child,
        ],
      ),
    );
  }
}
