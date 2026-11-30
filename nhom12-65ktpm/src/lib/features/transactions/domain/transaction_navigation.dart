import '../../../app/app_routes.dart';

/// Mở tab Giao dịch từ Hồ sơ: shell hiện mũi tên quay về tab Hồ sơ.
/// Chỉ thêm cờ điều hướng vào query, không đổi URL SCR-13.
const transactionsFromProfileLocation =
    '${AppRoutes.transactions}?from=profile';

bool isTransactionsFromProfile(Uri uri) =>
    uri.path == AppRoutes.transactions &&
    uri.queryParameters['from'] == 'profile';
