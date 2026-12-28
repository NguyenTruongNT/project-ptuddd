import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../l10n/app_localizations_vi.dart';

// Hiển thị khi API trả về danh sách rỗng, KHÔNG phải lỗi.
class StudyEmpty extends StatelessWidget {
  const StudyEmpty({super.key, this.message});
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.inbox_outlined, size: 40),
          const SizedBox(height: 8),
          Text(
            message ??
                (AppLocalizations.of(context) ?? AppLocalizationsVi())
                    .commonEmptyData,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
