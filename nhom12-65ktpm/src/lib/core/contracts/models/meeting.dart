import '../../backend/workflow_json.dart';

/// Một điểm hẹn do người dùng xác nhận; GPS chỉ là dữ liệu tùy chọn.
class MeetingPoint {
  const MeetingPoint({
    required this.description,
    this.latitude,
    this.longitude,
  });
  final String description;
  final double? latitude;
  final double? longitude;

  bool get isValid =>
      description.trim().isNotEmpty &&
      description.trim().runes.length <= 500 &&
      ((latitude == null && longitude == null) ||
          (latitude != null &&
              longitude != null &&
              latitude!.isFinite &&
              longitude!.isFinite &&
              latitude! >= -90 &&
              latitude! <= 90 &&
              longitude! >= -180 &&
              longitude! <= 180));

  Map<String, Object> toJson() => {
    'description': description.trim(),
    'latitude': ?latitude,
    'longitude': ?longitude,
  };

  factory MeetingPoint.fromJson(Object? raw) {
    final m = WorkflowJson.object(raw);
    double? coord(String key) {
      if (!m.containsKey(key)) return null;
      final value = m[key];
      if (value is! num) throw const FormatException('Invalid coordinate');
      return value.toDouble();
    }

    final point = MeetingPoint(
      description: WorkflowJson.text(m['description']),
      latitude: coord('latitude'),
      longitude: coord('longitude'),
    );
    if (!point.isValid) throw const FormatException('Invalid meeting point');
    return point;
  }
}

/// Trực tiếp có một điểm chung; giao hộ có thêm điểm giao. Ghi chú riêng tư
/// được lưu cùng điểm hẹn, không đưa vào Listing hoặc notification preview.
class MeetingDetails {
  const MeetingDetails({required this.pickup, this.dropoff, this.note});
  final MeetingPoint pickup;
  final MeetingPoint? dropoff;
  final String? note;
  bool get isValid =>
      pickup.isValid &&
      (dropoff?.isValid ?? true) &&
      (note?.trim().runes.length ?? 0) <= 500;
  Map<String, Object> toJson() => {
    'pickup': pickup.toJson(),
    if (dropoff != null) 'dropoff': dropoff!.toJson(),
    if (note != null && note!.trim().isNotEmpty) 'note': note!.trim(),
  };
  static MeetingDetails? fromJson(Object? raw) {
    if (raw == null) return null; // Bản cũ chưa có điểm hẹn vẫn đọc được.
    final m = WorkflowJson.object(raw);
    final result = MeetingDetails(
      pickup: MeetingPoint.fromJson(m['pickup']),
      dropoff: m['dropoff'] == null
          ? null
          : MeetingPoint.fromJson(m['dropoff']),
      note: WorkflowJson.optionalText(m['note']),
    );
    if (!result.isValid) throw const FormatException('Invalid meeting details');
    return result;
  }
}
