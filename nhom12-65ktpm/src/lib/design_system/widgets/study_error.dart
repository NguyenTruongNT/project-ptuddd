import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../l10n/app_localizations_vi.dart';

// Không hiển thị trực tiếp lỗi kỹ thuật/chi tiết server cho người dùng.
class StudyError extends StatelessWidget {
  const StudyError({super.key, this.message, this.onRetry, this.retryLabel});

  final String? message;
  final VoidCallback? onRetry;
  final String? retryLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 40),
          const SizedBox(height: 8),
          Text(
            message ??
                (AppLocalizations.of(context) ?? AppLocalizationsVi())
                    .commonLoadError,
            textAlign: TextAlign.center,
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(
                retryLabel ??
                    (AppLocalizations.of(context) ?? AppLocalizationsVi())
                        .commonRetryAction,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
