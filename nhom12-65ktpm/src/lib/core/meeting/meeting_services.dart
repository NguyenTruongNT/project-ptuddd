import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

import '../contracts/models/meeting.dart';

final meetingLocationProvider = Provider<Future<(double, double)> Function()>(
  (ref) => () async {
    // Chỉ xin quyền ngay khi người dùng bấm. Không đọc vị trí cuối hoặc theo dõi nền.
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const MeetingLocationException(
        'Định vị đang tắt. Bạn vẫn có thể nhập địa chỉ.',
        code: 'disabled',
      );
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission != LocationPermission.whileInUse &&
        permission != LocationPermission.always) {
      throw const MeetingLocationException(
        'Chưa được cấp quyền vị trí. Hãy nhập địa chỉ thủ công.',
        code: 'denied',
      );
    }
    final position = await Geolocator.getCurrentPosition(
      // LocationManager native hoạt động cả khi thiết bị không có dịch vụ
      // vị trí của Google. Chỉ lấy một lần, không mở foreground tracking.
      locationSettings:
          !kIsWeb && defaultTargetPlatform == TargetPlatform.android
          ? AndroidSettings(
              forceLocationManager: true,
              accuracy: LocationAccuracy.high,
              timeLimit: const Duration(seconds: 15),
            )
          : const LocationSettings(
              accuracy: LocationAccuracy.high,
              timeLimit: Duration(seconds: 15),
            ),
    );
    return (position.latitude, position.longitude);
  },
);

class MeetingLocationException implements Exception {
  const MeetingLocationException(this.message, {this.code = 'denied'});
  final String message;
  final String code;
}

Uri meetingDirectionsUri(MeetingPoint point) =>
    Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': point.latitude == null
          ? point.description
          : '${point.latitude},${point.longitude}',
    });

final meetingDirectionsProvider = Provider<Future<bool> Function(Uri)>(
  (ref) =>
      (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
);
