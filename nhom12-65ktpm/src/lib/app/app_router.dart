import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../features/deliveries/presentation/create_delivery_page.dart';
import '../features/deliveries/presentation/delivery_details_page.dart';
import '../features/deliveries/presentation/delivery_list_page.dart';
import '../features/handovers/presentation/prepare_handover_page.dart';
import '../features/handovers/presentation/qr_scanner_page.dart';
import '../features/handovers/presentation/receiver_ack_page.dart';
import '../features/home/mock_data_preview_page.dart';
import '../features/home/presentation/home_page.dart';
import '../features/materials/presentation/material_qr_panel.dart';
import '../features/issues/presentation/create_issue_page.dart';
import '../features/issues/presentation/issue_details_page.dart';
import '../features/issues/presentation/issues_list_page.dart';
import '../features/notifications/presentation/notifications_page.dart';
import '../features/profile_settings/settings_page.dart';
import '../features/transactions/presentation/my_transactions_page.dart';
import '../features/transactions/presentation/transaction_details_page.dart';
import 'app_routes.dart';
import 'route_backdrop.dart';
import 'route_catalog_page.dart';
import 'studyshare_shell.dart';
import '../core/auth/auth_session_providers.dart';
import '../features/auth/presentation/auth_form_page.dart';
import '../features/auth/presentation/change_password_page.dart';
import '../features/auth/presentation/splash_page.dart';
import '../features/profile_settings/profile_page.dart';
import 'auth_redirect.dart';
import '../features/materials/presentation/my_materials_page.dart';
import '../features/materials/presentation/material_form_page.dart';
import '../features/materials/presentation/material_details_page.dart';
import '../features/listings/presentation/publish_page.dart';
import '../features/listings/presentation/listing_form_page.dart';
import '../features/listings/presentation/listing_details_page.dart';
import '../features/listings/presentation/listing_material_picker_page.dart';
import '../features/explore/presentation/explore_page.dart';
import '../features/requests/presentation/create_request_page.dart';
import '../features/requests/presentation/request_center_page.dart';

// Home/các tab giữ nền theo Cài đặt; màn chi tiết và form dùng nền trơn
// để nội dung, trạng thái và thao tác trên điện thoại dễ đọc hơn.
Widget _page(Widget child, {bool leaves = true, bool plain = false}) =>
    RouteBackdrop(leaves: leaves, plain: plain || !leaves, child: child);

class _AuthRouterRefresh extends ChangeNotifier {
  void refresh() => notifyListeners();
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = _AuthRouterRefresh();
  ref.listen(authSnapshotProvider, (_, _) => refresh.refresh());
  ref.listen(demoModeProvider, (_, _) => refresh.refresh());
  final router = GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authSnapshotProvider);
      return authRedirect(
        location: state.uri,
        session: auth.asData?.value,
        loading: auth.isLoading,
        demo: ref.read(demoModeProvider),
      );
    },
    routes: [
      // Giữ nguyên shell 5 tab, không phá thiết kế đã duyệt.
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            // Một lớp nền cho cả shell; các tab bên trong không bọc thêm.
            _page(StudyShareShell(navigationShell: navigationShell)),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.explore,
                // SCR-05 – module Khám phá (Khanh).
                builder: (context, state) => const ExplorePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.publishTab,
                builder: (context, state) => const PublishPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              // SCR-13 – module Transaction (Sơn).
              GoRoute(
                path: AppRoutes.transactions,
                builder: (context, state) => const MyTransactionsPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => const ProfilePage(),
              ),
            ],
          ),
        ],
      ),
      // Các màn hình con nằm NGOÀI shell -> không có bottom navigation.
      GoRoute(
        path: AppRoutes.myMaterials,
        builder: (_, _) => _page(const MyMaterialsPage()),
      ),
      GoRoute(
        path: AppRoutes.splash,
        builder: (_, _) => _page(const SplashPage()),
      ),
      GoRoute(
        path: AppRoutes.signIn,
        builder: (_, state) => _page(
          AuthFormPage(
            flow: AuthFlow.signIn,
            returnTo: state.uri.queryParameters['from'],
            notice: state.extra is String ? state.extra as String : null,
          ),
          leaves: false,
        ),
      ),
      GoRoute(
        path: AppRoutes.signUp,
        builder: (_, state) => _page(
          AuthFormPage(
            flow: AuthFlow.signUp,
            returnTo: state.uri.queryParameters['from'],
          ),
          leaves: false,
        ),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (_, state) => _page(
          AuthFormPage(
            flow: AuthFlow.forgotPassword,
            returnTo: state.uri.queryParameters['from'],
          ),
          leaves: false,
        ),
      ),
      GoRoute(
        path: AppRoutes.checkEmail,
        builder: (_, state) => _page(
          AuthFormPage(
            flow: AuthFlow.checkEmail,
            returnTo: state.uri.queryParameters['from'],
            email: state.extra is String ? state.extra as String : null,
          ),
          leaves: false,
        ),
      ),
      GoRoute(
        path: AppRoutes.resetPassword,
        builder: (_, _) => _page(
          const AuthFormPage(flow: AuthFlow.resetPassword),
          leaves: false,
        ),
      ),
      // SDK nhận deep link từ app_links, route không tự đọc token hay đổi session.
      GoRoute(
        path: AppRoutes.authCallback,
        builder: (_, _) => _page(const SplashPage()),
      ),
      GoRoute(
        path: AppRoutes.listingForm,
        builder: (_, state) => _page(
          ListingFormPage(
            materialId: state.uri.queryParameters['materialId'],
            listingId: state.uri.queryParameters['listingId'],
            returnPublishedResult:
                state.uri.queryParameters['completion'] == 'return',
          ),
          leaves: false,
        ),
      ),
      // Đặt route tĩnh trước /listings/:listingId để không nhầm tên bước thành ID.
      GoRoute(
        path: AppRoutes.listingMaterialPicker,
        builder: (_, _) => _page(const ListingMaterialPickerPage()),
      ),
      GoRoute(
        path: AppRoutes.listingDetailsPattern,
        builder: (_, state) => _page(
          ListingDetailsPage(listingId: state.pathParameters['listingId']!),
          plain: true,
        ),
      ),
      GoRoute(
        path: AppRoutes.materialForm,
        builder: (_, state) => _page(
          MaterialFormPage(
            returnSavedResult:
                state.uri.queryParameters['completion'] == 'return',
          ),
          leaves: false,
        ),
      ),
      GoRoute(
        path: AppRoutes.materialEditPattern,
        builder: (_, state) => _page(
          MaterialFormPage(
            materialId: state.pathParameters['materialId']!,
            returnSavedResult:
                state.uri.queryParameters['completion'] == 'return',
          ),
          leaves: false,
        ),
      ),
      GoRoute(
        path: AppRoutes.materialQrPattern,
        builder: (_, state) => _page(
          MaterialQrPage(materialId: state.pathParameters['materialId']!),
          leaves: false,
        ),
      ),
      GoRoute(
        path: AppRoutes.materialDetailsPattern,
        builder: (_, state) => _page(
          MaterialDetailsPage(materialId: state.pathParameters['materialId']!),
          plain: true,
        ),
      ),
      // SCR-11/12 – module Request (Khanh).
      GoRoute(
        path: AppRoutes.createRequestPattern,
        builder: (_, state) => _page(
          CreateRequestPage(listingId: state.pathParameters['listingId']!),
          leaves: false,
        ),
      ),
      GoRoute(
        path: AppRoutes.requestCenter,
        builder: (_, _) => _page(const RequestCenterPage()),
      ),
      // SCR-14 – module Transaction (Sơn).
      GoRoute(
        path: AppRoutes.transactionDetailsPattern,
        builder: (context, state) => _page(
          TransactionDetailsPage(
            transactionId: state.pathParameters['transactionId']!,
          ),
          plain: true,
        ),
      ),
      // SCR-15/16/17/18/19/20 – module Giao hộ & Bàn giao (Vũ Hải Đăng).
      GoRoute(
        path: AppRoutes.deliveries,
        builder: (context, state) => _page(const DeliveryListPage()),
      ),
      GoRoute(
        path: AppRoutes.createDelivery,
        builder: (context, state) => _page(
          CreateDeliveryPage(
            transactionId:
                state.uri.queryParameters['transactionId'] ?? 'txn-delivery-01',
          ),
          leaves: false,
        ),
      ),
      GoRoute(
        path: AppRoutes.deliveryDetailsPattern,
        builder: (context, state) => _page(
          DeliveryDetailsPage(taskId: state.pathParameters['taskId']!),
          plain: true,
        ),
      ),
      GoRoute(
        path: AppRoutes.prepareHandoverPattern,
        builder: (context, state) => _page(
          PrepareHandoverPage(handoverId: state.pathParameters['handoverId']!),
          leaves: false,
        ),
      ),
      GoRoute(
        path: AppRoutes.scanQrPattern,
        builder: (context, state) => _page(
          QrScannerPage(handoverId: state.pathParameters['handoverId']!),
          leaves: false,
        ),
      ),
      GoRoute(
        path: AppRoutes.receiverAckPattern,
        builder: (context, state) => _page(
          ReceiverAckPage(handoverId: state.pathParameters['handoverId']!),
          leaves: false,
        ),
      ),
      // SCR-21/22/23 – module Issue (Sơn). Giữ createIssue trước issueDetailsPattern.
      GoRoute(
        path: AppRoutes.createIssue,
        builder: (context, state) => _page(
          CreateIssuePage(
            transactionId: state.uri.queryParameters['transactionId'],
            handoverId: state.uri.queryParameters['handoverId'],
          ),
          leaves: false,
        ),
      ),
      GoRoute(
        path: AppRoutes.issues,
        builder: (context, state) => _page(const IssuesListPage()),
      ),
      GoRoute(
        path: AppRoutes.issueDetailsPattern,
        builder: (context, state) =>
            _page(IssueDetailsPage(issueId: state.pathParameters['issueId']!)),
      ),
      // SCR-24 – module Notification (Sơn).
      GoRoute(
        path: AppRoutes.notifications,
        builder: (context, state) => _page(const NotificationsPage()),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => _page(const SettingsPage()),
      ),
      GoRoute(
        path: AppRoutes.changePassword,
        builder: (_, _) => _page(const ChangePasswordPage(), leaves: false),
      ),
      GoRoute(
        path: AppRoutes.screenCatalog,
        builder: (context, state) => _page(const RouteCatalogPage()),
      ),
      GoRoute(
        path: AppRoutes.mockPreview,
        builder: (context, state) => _page(const MockDataPreviewPage()),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  ref.onDispose(refresh.dispose);
  return router;
});
