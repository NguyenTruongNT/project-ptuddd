import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/auth/auth_session_providers.dart';
import '../features/home/providers/home_providers.dart';
import '../features/notifications/presentation/widgets/notification_bell.dart';
import '../features/transactions/domain/transaction_navigation.dart';

import '../l10n/app_localizations.dart';
import 'app_routes.dart';

class StudyShareShell extends ConsumerWidget {
  const StudyShareShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final uri = GoRouterState.of(context).uri;
    // Tab Giao dịch: tiêu đề "Giao dịch" nằm trên AppBar thay cho StudyShare.
    final isTransactionsTab = navigationShell.currentIndex == 3;
    // Mở từ Hồ sơ: hiện mũi tên và cho nút back hệ thống quay về tab Hồ sơ.
    final fromProfile = isTransactionsTab && isTransactionsFromProfile(uri);
    void backToProfile() => navigationShell.goBranch(4);
    return PopScope(
      canPop: !fromProfile,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && fromProfile) backToProfile();
      },
      child: Scaffold(
        // Tab Đăng tin có AppBar riêng, tránh lặp StudyShare + tiêu đề chức năng.
        appBar:
            navigationShell.currentIndex == 4 ||
                uri.path == AppRoutes.publishTab
            ? null
            : AppBar(
                leading: fromProfile
                    ? BackButton(onPressed: backToProfile)
                    : null,
                // Từ Hồ sơ: [←] Giao dịch, không chuông. Từ navbar: Giao dịch + chuông.
                title: isTransactionsTab
                    ? Text(l10n.navTransactions)
                    : const _BrandTitle(),
                // Chuông lấy tổng chưa đọc riêng, không phụ thuộc dữ liệu Home.
                actions: fromProfile ? null : const [NotificationBell()],
              ),
        body: Column(
          children: [
            if (ref.watch(demoModeProvider))
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                color: Theme.of(context).colorScheme.secondaryContainer,
                child: Text(l10n.authDemoNotice),
              ),
            Expanded(child: navigationShell),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: (index) {
            // Sau khi thao tác ở tab khác, Trang chủ phải đếm lại dữ liệu server.
            if (index == 0) refreshHome(ref);
            // Bấm tab Giao dịch luôn về URL gốc, bỏ cờ "từ Hồ sơ" (nhánh chỉ có 1 route).
            navigationShell.goBranch(index, initialLocation: index == 3);
          },
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              label: l10n.navHome,
            ),
            NavigationDestination(
              icon: const Icon(Icons.search),
              label: l10n.navExplore,
            ),
            NavigationDestination(
              icon: const Icon(Icons.add_box_outlined),
              label: l10n.navPublish,
            ),
            NavigationDestination(
              icon: const Icon(Icons.swap_horiz),
              label: l10n.navTransactions,
            ),
            NavigationDestination(
              icon: const Icon(Icons.person_outline),
              label: l10n.navProfile,
            ),
          ],
        ),
      ),
    );
  }
}

/// Logo + chữ StudyShare trên AppBar của Trang chủ/Khám phá.
/// Logo đổi theo độ sáng theme để nền ảnh hợp với nền AppBar.
class _BrandTitle extends StatelessWidget {
  const _BrandTitle();

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Image.asset(
            dark
                ? 'assets/branding/logo_dark_original.png'
                : 'assets/branding/logo_light_original.png',
            height: 32,
            fit: BoxFit.contain,
            // Chữ StudyShare đứng ngay cạnh, logo chỉ là trang trí.
            excludeFromSemantics: true,
          ),
        ),
        const SizedBox(width: 10),
        const Text('StudyShare'),
      ],
    );
  }
}
