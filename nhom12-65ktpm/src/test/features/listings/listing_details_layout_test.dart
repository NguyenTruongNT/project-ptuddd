import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:studyshare/core/contracts/domain_enums.dart';
import 'package:studyshare/core/contracts/listing_workspace.dart';
import 'package:studyshare/core/contracts/models/listing.dart';
import 'package:studyshare/design_system/theme/studyshare_theme.dart';
import 'package:studyshare/features/listings/presentation/listing_details_content.dart';
import 'package:studyshare/l10n/app_localizations.dart';

void main() {
  Future<void> open(
    WidgetTester t, {
    bool owner = false,
    bool reserved = false,
    double scale = 1,
  }) async {
    t.view.physicalSize = const Size(360, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final d = ListingDetails(
      card: ListingCardModel(
        listingId: 'listing-id',
        materialId: 'material-id',
        title: 'Giáo trình Giải tích dành cho sinh viên',
        subject: 'Toán học',
        condition: 'Bìa sạch, có ghi chú bằng bút chì ở một số trang.',
        offerType: OfferType.borrow,
        isRequestable: !owner && !reserved,
        isReserved: reserved,
        isOwner: owner,
      ),
      ownerId: 'owner-private',
      ownerName: 'Trường',
      materialDescription: 'Các kiến thức về giới hạn, đạo hàm và tích phân.',
      description: 'Có thể mượn trong học kỳ.',
      meetingArea: 'Khuôn viên Đại học Thủy Lợi',
      images: const [
        ListingImage(id: 'image-1'),
        ListingImage(id: 'image-2'),
      ],
    );
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(
            appBar: AppBar(title: const Text('Chi tiết tin đăng')),
            body: ListingDetailsContent(details: d),
          ),
        ),
        GoRoute(
          path: '/requests/new/:id',
          builder: (_, _) => const Scaffold(body: Text('Gửi yêu cầu')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await t.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
        theme: StudyShareTheme.build(Brightness.light),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (c, w) => MediaQuery(
          data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)),
          child: w!,
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  testWidgets('Người xem gửi yêu cầu từ nút cố định cuối màn', (t) async {
    await open(t);
    expect(find.text('1/2'), findsOneWidget);
    final button = find.byType(FilledButton);
    expect(t.getRect(button).bottom, lessThanOrEqualTo(800));
    await t.tap(button);
    await t.pumpAndSettle();
    expect(find.text('Gửi yêu cầu'), findsOneWidget);
  });
  testWidgets('Tin đã được đặt chặn gửi yêu cầu và giải thích rõ', (t) async {
    await open(t, reserved: true);
    expect(t.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);
    expect(find.textContaining('owner-private'), findsNothing);
  });
  testWidgets('Ảnh mở lớn; chi tiết trên mobile chữ lớn không tràn', (t) async {
    await open(t, owner: true, scale: 1.6);
    expect(t.takeException(), isNull);
    await t.tap(find.text('1/2')); // Bộ đếm không phát sinh thao tác nghiệp vụ.
    final image = find.byType(PageView);
    await t.tap(image);
    await t.pumpAndSettle();
    expect(find.text('Ảnh tài liệu'), findsOneWidget);
    await t.tap(find.byType(CloseButton));
    await t.pumpAndSettle();
    expect(find.text('Quản lý tin'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
