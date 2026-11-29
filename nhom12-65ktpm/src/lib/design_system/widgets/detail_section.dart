import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Chỉ dùng tên được read model cấp; ID vẫn dùng cho quyền và điều hướng.
String participantLabel(String id, String? name, String viewer) {
  final label = name?.trim();
  final display = label == null || label.isEmpty
      ? 'Thành viên StudyShare'
      : label;
  return id == viewer ? '$display (Bạn)' : display;
}

class DetailSection extends StatelessWidget {
  const DetailSection({super.key, required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    elevation: 0,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          child,
        ],
      ),
    ),
  );
}

/// Mã đầy đủ chỉ xuất hiện khi chủ động mở mục hỗ trợ, không thay cho tên người.
class SupportReference extends StatelessWidget {
  const SupportReference({super.key, required this.references});
  final Map<String, String> references;

  @override
  Widget build(BuildContext context) => ExpansionTile(
    tilePadding: EdgeInsets.zero,
    title: const Text('Thông tin hỗ trợ'),
    children: [
      for (final entry in references.entries)
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(entry.key),
          subtitle: SelectableText(entry.value),
          trailing: IconButton(
            tooltip: 'Sao chép mã tham chiếu',
            icon: const Icon(Icons.copy_outlined),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: entry.value));
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Đã sao chép mã tham chiếu.')),
                );
              }
            },
          ),
        ),
    ],
  );
}

/// Cột thao tác có khoảng cách cố định, không ép nhãn dài vào một hàng mobile.
class DetailActions extends StatelessWidget {
  const DetailActions({super.key, required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final child in children)
        Padding(padding: const EdgeInsets.only(bottom: 12), child: child),
    ],
  );
}
