import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:integration_test/integration_test.dart';
import 'package:studyshare/core/contracts/models/meeting.dart';
import 'package:studyshare/core/meeting/meeting_services.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Android: GPS một lần và mở chỉ đường bằng plugin thật', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: Text('Kiểm tra điểm hẹn Android')),
      ),
    );
    final container = ProviderContainer();
    addTearDown(container.dispose);
    // Host cấp quyền foreground và đặt vị trí mô phỏng trước lần chạy này.
    // Không override GPS/launcher, để phát hiện thiếu Manifest hoặc plugin native.
    expect(await Geolocator.isLocationServiceEnabled(), isTrue);
    // flutter test có thể cài lại APK và xóa grant trước đó; host harness
    // cấp quyền đúng package sau cài đặt, không mock kết quả của plugin.
    var permission = await Geolocator.checkPermission();
    for (
      var retry = 0;
      retry < 30 && permission == LocationPermission.denied;
      retry++
    ) {
      await Future<void>.delayed(const Duration(seconds: 1));
      permission = await Geolocator.checkPermission();
    }
    expect([
      LocationPermission.whileInUse,
      LocationPermission.always,
    ], contains(permission));
    final coords = await container.read(meetingLocationProvider)();
    expect(coords.$1, closeTo(21.0074, 0.01));
    expect(coords.$2, closeTo(105.8239, 0.01));
    final uri = meetingDirectionsUri(
      MeetingPoint(
        description: 'Cổng Đại học Thủy Lợi',
        latitude: coords.$1,
        longitude: coords.$2,
      ),
    );
    expect(await container.read(meetingDirectionsProvider)(uri), isTrue);
  }, timeout: const Timeout(Duration(minutes: 2)));
}
