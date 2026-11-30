import '../domain_enums.dart';
import 'meeting.dart';

class Handover {
  const Handover({
    required this.id,
    required this.transactionId,
    required this.fromUserId,
    required this.toUserId,
    required this.status,
    this.deliveryTaskId,
    this.evidencePhotoCount = 0,
    this.qrMismatchBlocked = false,
    this.meeting,
    this.fromName,
    this.toName,
    this.materialTitle,
  });

  final String id;
  final String transactionId;
  final String fromUserId;
  final String toUserId;
  final String? deliveryTaskId;
  final HandoverStatus status;
  final int evidencePhotoCount;
  // Cờ server; không chứa mã đã quét. Fallback không được gỡ cờ này.
  final bool qrMismatchBlocked;
  final MeetingDetails? meeting;
  final String? fromName;
  final String? toName;
  final String? materialTitle;
  // Không đặt đường dẫn private evidence hoặc QR token vào DTO công khai.
}
