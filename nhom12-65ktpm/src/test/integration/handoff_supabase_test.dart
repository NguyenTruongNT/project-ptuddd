import 'dart:io';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:studyshare/core/backend/workflow_rpc.dart';
import 'package:studyshare/core/contracts/command_inputs.dart';
import 'package:studyshare/core/contracts/command_result.dart';
import 'package:studyshare/core/contracts/domain_enums.dart';
import 'package:studyshare/core/contracts/listing_workspace.dart';
import 'package:studyshare/core/contracts/material_workspace.dart';
import 'package:studyshare/core/contracts/models/material.dart';
import 'package:studyshare/core/contracts/models/meeting.dart';
import 'package:studyshare/core/contracts/models/transaction.dart';
import 'package:studyshare/core/errors/app_error.dart';
import 'package:studyshare/features/borrow/data/supabase_borrow_repository.dart';
import 'package:studyshare/features/deliveries/data/supabase_delivery_repository.dart';
import 'package:studyshare/features/handovers/data/handover_evidence_storage.dart';
import 'package:studyshare/features/handovers/data/supabase_handover_repository.dart';
import 'package:studyshare/features/home/data/home_repository.dart';
import 'package:studyshare/features/issues/data/supabase_issue_repository.dart';
import 'package:studyshare/features/listings/data/supabase_listing_workspace.dart';
import 'package:studyshare/features/materials/data/material_qr_repository.dart';
import 'package:studyshare/features/materials/data/supabase_material_workspace.dart';
import 'package:studyshare/features/notifications/data/supabase_notification_repository.dart';
import 'package:studyshare/features/requests/data/supabase_request_repository.dart';
import 'package:studyshare/features/transactions/data/supabase_transaction_repository.dart';

import '../support/material_image_fixtures.dart';
import '../support/handoff_cloud_qa.dart';

T _ok<T>(CommandResult<T> result) {
  expect(result, isA<CommandOk<T>>(), reason: '$result');
  return (result as CommandOk<T>).data;
}

class _LostAck extends http.BaseClient {
  final inner = http.Client();
  bool dropMarkAll = false;
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final response = await inner.send(request);
    if (dropMarkAll &&
        request.url.path.endsWith('/mark_all_notifications_read')) {
      dropMarkAll = false;
      await response.stream.drain<void>();
      throw http.ClientException('QA lost ACK after commit');
    }
    return response;
  }

  @override
  void close() {
    inner.close();
    super.close();
  }
}

void main() {
  const local = bool.fromEnvironment('RUN_HANDOFF_LOCAL');
  const cloud = bool.fromEnvironment('RUN_HANDOFF_CLOUD');
  const url = String.fromEnvironment('HANDOFF_TEST_URL');
  const publicKey = String.fromEnvironment('HANDOFF_TEST_PUBLIC_KEY');
  test(
    'JWT thật: Request đua duyệt, thông báo, giao hộ, trả, SELL/DONATE và QR đổi chủ',
    () async {
      // Cloud phải opt-in riêng và đúng project nhóm trưởng cho phép. Không thể
      // dùng cờ local với URL Cloud hoặc bật đồng thời hai môi trường.
      expect(local != cloud, isTrue);
      expect(
        url,
        cloud
            ? 'https://dacrjfgleursgtnzeoix.supabase.co'
            : 'http://127.0.0.1:54321',
      );
      final adminKey = Platform.environment['HANDOFF_TEST_ADMIN_KEY'];
      expect(adminKey, isNotEmpty);
      final admin = SupabaseClient(
        url,
        adminKey!,
        authOptions: const AuthClientOptions(autoRefreshToken: false),
      );
      final gate = _LostAck();
      final clients = List.generate(
        4,
        (i) => SupabaseClient(
          url,
          publicKey,
          httpClient: i == 0 ? gate : null,
          authOptions: const AuthClientOptions(autoRefreshToken: false),
        ),
      );
      final users = <String>[];
      final materials = <String>[];
      final evidencePaths = <String>[];
      final suffix = const Uuid().v4();
      final password = 'Handoff-$suffix!Aa1';
      final qa = HandoffCloudQa(suffix);
      final recovery = File('.dart_tool/handoff-fixture-$suffix.json');
      Future<void> checkpoint() async {
        if (!cloud) return;
        // Chỉ lưu định danh để dọn khi mạng mất giữa chừng; không lưu bí mật.
        await recovery.writeAsString(
          jsonEncode({
            'url': url,
            'suffix': suffix,
            'users': users,
            'materials': materials,
            'evidencePaths': evidencePaths,
          }),
        );
      }

      String key() => const Uuid().v4();
      addTearDown(() async {
        try {
          if (cloud) {
            if (evidencePaths.isNotEmpty) {
              await admin.storage
                  .from(HandoverEvidenceStorage.bucketId)
                  .remove(evidencePaths);
            }
            if (users.isNotEmpty) {
              final uploads = await admin
                  .from('material_image_uploads')
                  .select('storage_path')
                  .inFilter('actor_id', users);
              if (uploads.isNotEmpty) {
                await admin.storage
                    .from(SupabaseMaterialWorkspace.bucket)
                    .remove(
                      uploads.map((u) => u['storage_path'] as String).toList(),
                    );
              }
              await qa.cleanup(users, materials);
              for (final user in users) {
                await admin.auth.admin.deleteUser(user);
              }
            }
            if (await recovery.exists()) await recovery.delete();
            return;
          }
          // Chỉ xóa FK và object của đúng account/Material vừa tạo, không reset DB.
          if (materials.isNotEmpty) {
            final ls = await admin
                .from('listings')
                .select('id')
                .inFilter('material_id', materials);
            final listingIds = ls.map((r) => r['id'] as String).toList();
            if (listingIds.isNotEmpty) {
              final ts = await admin
                  .from('transactions')
                  .select('id')
                  .inFilter('listing_id', listingIds);
              final txnIds = ts.map((r) => r['id'] as String).toList();
              if (txnIds.isNotEmpty) {
                final issues = await admin
                    .from('issues')
                    .select('id')
                    .inFilter('transaction_id', txnIds);
                final issueIds = issues.map((r) => r['id'] as String).toList();
                if (issueIds.isNotEmpty) {
                  for (final table in ['issue_consents', 'issue_events']) {
                    await admin
                        .from(table)
                        .delete()
                        .inFilter('issue_id', issueIds);
                  }
                  await admin.from('issues').delete().inFilter('id', issueIds);
                }
                final hs = await admin
                    .from('handovers')
                    .select('id')
                    .inFilter('transaction_id', txnIds);
                if (hs.isNotEmpty) {
                  await admin
                      .from('handover_evidence')
                      .delete()
                      .inFilter(
                        'handover_id',
                        hs.map((h) => h['id'] as String).toList(),
                      );
                }
                await admin
                    .from('delivery_tasks')
                    .update({'return_handover_id': null})
                    .inFilter('transaction_id', txnIds);
                await admin
                    .from('handovers')
                    .delete()
                    .inFilter('transaction_id', txnIds);
                final tasks = await admin
                    .from('delivery_tasks')
                    .select('id')
                    .inFilter('transaction_id', txnIds);
                if (tasks.isNotEmpty) {
                  for (final table in [
                    'delivery_applications',
                    'courier_ratings',
                  ]) {
                    await admin
                        .from(table)
                        .delete()
                        .inFilter(
                          'task_id',
                          tasks.map((r) => r['id'] as String).toList(),
                        );
                  }
                }
                for (final table in [
                  'delivery_tasks',
                  'borrowing_records',
                  'payment_confirmations',
                  'transaction_cancellations',
                  'transaction_events',
                ]) {
                  await admin
                      .from(table)
                      .delete()
                      .inFilter('transaction_id', txnIds);
                }
                await admin
                    .from('transactions')
                    .delete()
                    .inFilter('id', txnIds);
              }
              for (final table in [
                'exchange_requests',
                'listing_snapshot_images',
              ]) {
                await admin
                    .from(table)
                    .delete()
                    .inFilter('listing_id', listingIds);
              }
              await admin.from('listings').delete().inFilter('id', listingIds);
            }
            await admin
                .from('material_qr_credentials')
                .delete()
                .inFilter('material_id', materials);
            await admin
                .from('material_images')
                .delete()
                .inFilter('material_id', materials);
          }
          if (evidencePaths.isNotEmpty) {
            await admin.storage
                .from(HandoverEvidenceStorage.bucketId)
                .remove(evidencePaths);
          }
          if (users.isNotEmpty) {
            final uploads = await admin
                .from('material_image_uploads')
                .select('storage_path')
                .inFilter('actor_id', users);
            if (uploads.isNotEmpty) {
              await admin.storage
                  .from(SupabaseMaterialWorkspace.bucket)
                  .remove(
                    uploads.map((u) => u['storage_path'] as String).toList(),
                  );
            }
            await admin
                .from('material_image_uploads')
                .delete()
                .inFilter('actor_id', users);
            if (materials.isNotEmpty) {
              await admin.from('materials').delete().inFilter('id', materials);
            }
            await admin
                .from('notifications')
                .delete()
                .inFilter('recipient_id', users);
            await admin
                .from('command_receipts')
                .delete()
                .inFilter('actor_id', users);
            for (final user in users) {
              await admin.auth.admin.deleteUser(user);
            }
          }
        } finally {
          for (final client in clients) {
            await client.dispose();
          }
          await admin.dispose();
          gate.close();
        }
      });
      for (var i = 0; i < clients.length; i++) {
        final email = 'handoff-$i-$suffix@example.test';
        final response = await admin.auth.admin.createUser(
          AdminUserAttributes(
            email: email,
            password: password,
            emailConfirm: true,
          ),
        );
        users.add(response.user!.id);
        await checkpoint();
        await clients[i].auth.signInWithPassword(
          email: email,
          password: password,
        );
        await clients[i].from('profiles').insert({
          'user_id': users[i],
          'display_name': 'QA $i',
        });
      }
      final rpcs = List.generate(4, (i) => WorkflowRpc(clients[i], users[i]));
      final a = rpcs[0], b = rpcs[1];
      final owner = SupabaseMaterialWorkspace(clients[0], users[0]);
      final listings = SupabaseListingWorkspace(a);
      final books = <(Material, ManagedListing, String)>[];
      for (final type in [
        OfferType.borrow,
        OfferType.donate,
        OfferType.sell,
        OfferType.borrow,
      ]) {
        final image = await owner.uploadImage(
          MaterialPhoto(
            localId: key(),
            name: 'cover.jpg',
            mimeType: 'image/jpeg',
            bytes: materialJpegFixture(),
          ),
        );
        final m = _ok(
          await owner.createMaterial(
            CreateMaterialInput(
              title: 'Ban giao ${type.wire}',
              subject: 'CNTT',
              condition: 'Tốt',
              imageIds: [image.id],
            ),
            idempotencyKey: key(),
          ),
        );
        materials.add(m.id);
        await checkpoint();
        final listing = _ok(
          await listings.execute(
            ListingCommand(
              action: ListingAction.publish,
              materialId: m.id,
              expectedMaterialRevision: m.revision,
              offerType: type,
              askingPriceVnd: type == OfferType.sell ? 50000 : null,
              idempotencyKey: key(),
            ),
          ),
        );
        final qr = _ok(
          await SupabaseMaterialQrRepository(a)
              .ensureQr(m.id, idempotencyKey: key()),
        );
        books.add((m, listing, qr.payload));
      }
      final requests = List.generate(
        4,
        (i) => SupabaseRequestRepository(rpcs[i]),
      );
      final rb = _ok(
        await requests[1].createRequest(
          CreateRequestInput(
            listingId: books[0].$2.listing.id,
            requestedBorrowDays: 7,
          ),
          idempotencyKey: key(),
        ),
      );
      final rc = _ok(
        await requests[2].createRequest(
          CreateRequestInput(
            listingId: books[0].$2.listing.id,
            requestedBorrowDays: 30,
          ),
          idempotencyKey: key(),
        ),
      );
      final inboxA = SupabaseNotificationQueryRepository(a);
      expect(await inboxA.getUnreadCount(), 2);
      expect(await requests[1].getMyRequestViews(), hasLength(1));
      expect(await requests[3].getMyRequestViews(), isEmpty);
      // Gọi thẳng API để bảo đảm server cũng kiểm tra input, không chỉ Dart.
      await expectLater(
        clients[0].rpc(
          'get_my_notifications',
          params: {'p_limit': 0, 'p_offset': 0},
        ),
        throwsA(
          isA<PostgrestException>().having(
            (e) => e.message,
            'code',
            'INVALID_INPUT',
          ),
        ),
      );
      final anonymous = await http.post(
        Uri.parse('$url/rest/v1/rpc/get_my_notifications'),
        headers: {'apikey': publicKey, 'Content-Type': 'application/json'},
        body: '{}',
      );
      expect(anonymous.statusCode, 401);
      gate.dropMarkAll = true;
      final lost = await SupabaseNotificationRepository(a)
          .markAllRead(idempotencyKey: 'lost-all');
      expect((lost as CommandError<int>).code, DomainErrorCode.timeoutUnknown);
      final donateRequest = _ok(
        await requests[1].createRequest(
          CreateRequestInput(listingId: books[1].$2.listing.id),
          idempotencyKey: key(),
        ),
      );
      expect(
        _ok(
          await SupabaseNotificationRepository(a)
              .markAllRead(idempotencyKey: 'lost-all'),
        ),
        2,
      );
      expect(await inboxA.getUnreadCount(), 1);
      final notice = (await inboxA.getMyNotifications()).singleWhere(
        (n) => n.entityId == donateRequest.id,
      );
      expect(
        (await SupabaseNotificationRepository(
          b,
        ).markRead(notice.id, idempotencyKey: key()) as CommandError).code,
        DomainErrorCode.forbidden,
      );
      final readKey = key();
      final firstRead = _ok(
        await SupabaseNotificationRepository(a)
            .markRead(notice.id, idempotencyKey: readKey),
      );
      final retryRead = _ok(
        await SupabaseNotificationRepository(a)
            .markRead(notice.id, idempotencyKey: readKey),
      );
      expect(firstRead.readAt, isNotNull);
      expect(retryRead.readAt, firstRead.readAt);
      expect(await inboxA.getUnreadCount(), 0);
      final approved = await Future.wait([
        requests[0].approveRequest(rb.id, idempotencyKey: key()),
        requests[0].approveRequest(rc.id, idempotencyKey: key()),
      ]);
      expect(approved.whereType<CommandOk<StudyTransaction>>(), hasLength(1));
      final txn = approved.whereType<CommandOk<StudyTransaction>>().single.data;
      final receiver = users.indexOf(txn.receiverId);
      final courier = receiver == 1 ? 2 : 1;
      final deliveries = List.generate(
        4,
        (i) => SupabaseDeliveryRepository(rpcs[i]),
      );
      // Gọi thẳng RPC để bảo đảm backend cũng chặn whitespace, không nhờ trim UI.
      for (final invalidAddress in ['\t\n', '\u00a0', '\ufeff']) {
        final invalid = await a.command('create_handover_with_meeting', {
          'p_transaction_id': txn.id,
          'p_receiver_id': txn.receiverId,
          'p_meeting': {
            'pickup': {'description': invalidAddress},
          },
          'p_idempotency_key': key(),
        }, (raw) => raw);
        expect((invalid as CommandError).code, DomainErrorCode.invalidInput);
      }
      final task = _ok(
        // Các tọa độ/địa chỉ dưới đây là fixture riêng, không lấy vị trí thật của người dùng.
        await deliveries[0].createTaskWithDescriptions(
          transactionId: txn.id,
          finalReceiverId: users[receiver],
          pickupDescription: 'Cong truong',
          dropoffDescription: 'Thu vien',
          meeting: const MeetingDetails(
            pickup: MeetingPoint(
              description: 'Cong truong',
              latitude: 21,
              longitude: 105,
            ),
            dropoff: MeetingPoint(description: 'Thu vien'),
            note: 'Private 17h',
          ),
          idempotencyKey: key(),
        ),
      );
      final application = _ok(
        await deliveries[courier].applyForTask(task.id, idempotencyKey: key()),
      );
      final applicantView = (await deliveries[courier].getTaskBundle(task.id))!;
      // C chưa được chọn không nhận tên các bên hoặc điểm hẹn riêng.
      expect(applicantView.meeting, isNull);
      expect(applicantView.task.senderName, isNull);
      expect(applicantView.task.receiverName, isNull);
      final senderView = (await deliveries[0].getTaskBundle(task.id))!;
      expect(senderView.meeting!.note, 'Private 17h');
      expect(senderView.task.senderName, 'QA 0');
      expect(senderView.task.receiverName, 'QA $receiver');
      expect(senderView.applications.single.applicantName, 'QA $courier');
      _ok(
        await deliveries[0].selectCourier(
          task.id,
          application.id,
          idempotencyKey: key(),
        ),
      );
      final handovers = List.generate(
        4,
        (i) => SupabaseHandoverRepository(rpcs[i]),
      );
      final courierView = (await deliveries[courier].getTaskBundle(task.id))!;
      expect(courierView.task.courierName, 'QA $courier');
      expect(courierView.task.senderName, 'QA 0');
      expect(courierView.task.title, isNotEmpty);
      expect(
        (await deliveries[courier].getTaskBundle(task.id))!
            .meeting!
            .pickup
            .latitude,
        21,
      );
      Future<void> leg(
        String transaction,
        int from,
        int to,
        String payload, {
        String? delivery,
      }) async {
        final createKey = key();
        final point = MeetingDetails(
          pickup: MeetingPoint(
            description: from == 0 ? 'Gate A' : 'Return library',
            latitude: 21,
            longitude: 105,
          ),
          note: 'Private meeting',
        );
        final h = _ok(
          await handovers[from].createHandover(
            transactionId: transaction,
            toUserId: users[to],
            deliveryTaskId: delivery,
            meeting: delivery == null ? point : null,
            idempotencyKey: createKey,
          ),
        );
        // Kiểm chứng nhãn từ RPC bằng JWT thật, không dựa vào fixture của UI.
        final receivedView = (await handovers[to].getHandover(h.id))!;
        expect(receivedView.fromName, 'QA $from');
        expect(receivedView.toName, 'QA $to');
        expect(receivedView.materialTitle, isNotEmpty);
        if (delivery == null) {
          // Retry nguyên payload không nhân bản; đổi điểm với cùng key bị CONFLICT.
          expect(
            _ok(
              await handovers[from].createHandover(
                transactionId: transaction,
                toUserId: users[to],
                meeting: point,
                idempotencyKey: createKey,
              ),
            ).id,
            h.id,
          );
          expect(
            (await handovers[from].createHandover(
              transactionId: transaction,
              toUserId: users[to],
              meeting: const MeetingDetails(
                pickup: MeetingPoint(description: 'Changed'),
              ),
              idempotencyKey: createKey,
            ) as CommandError).code,
            DomainErrorCode.conflict,
          );
          expect(
            (await handovers[to].setMeeting(
              h.id,
              point,
              idempotencyKey: key(),
            ) as CommandError).code,
            DomainErrorCode.forbidden,
          );
          _ok(
            await handovers[from].setMeeting(
              h.id,
              point,
              idempotencyKey: key(),
            ),
          );
          final fromDetails = (await SupabaseTransactionQueryRepository(
            rpcs[from],
          ).getTransactionDetails(transaction))!;
          final toDetails = (await SupabaseTransactionQueryRepository(rpcs[to])
              .getTransactionDetails(transaction))!;
          expect(fromDetails.directHandover!.id, h.id);
          expect(fromDetails.canPrepareDirectHandover, isTrue);
          expect(toDetails.canReviewDirectHandover, isFalse);
          expect(
            toDetails.directHandover!.meeting!.pickup.description,
            point.pickup.description,
          );
          expect(
            (await handovers[to].getHandover(h.id))!.meeting!.note,
            'Private meeting',
          );
        } else {
          expect(
            (await SupabaseTransactionQueryRepository(a)
                    .getTransactionDetails(transaction))!
                .directHandover,
            isNull,
          );
        }
        _ok(
          await handovers[from].verifyMaterialCode(
            h.id,
            payload,
            idempotencyKey: key(),
          ),
        );
        expect(
          (await handovers[from].submitEvidence(
            SubmitHandoverEvidenceInput(
              handoverId: h.id,
              uploadedEvidenceIds: ['fake.jpg'],
            ),
            idempotencyKey: key(),
          ) as CommandError).code,
          DomainErrorCode.evidenceUploadFailed,
        );
        final storage = HandoverEvidenceStorage(clients[from]);
        final path = await storage.uploadEvidenceBytes(
          handoverId: h.id,
          bytes: materialJpegFixture(),
        );
        evidencePaths.add(path);
        await checkpoint();
        _ok(
          await handovers[from].submitEvidence(
            SubmitHandoverEvidenceInput(
              handoverId: h.id,
              uploadedEvidenceIds: [path],
            ),
            idempotencyKey: key(),
          ),
        );
        var receivingId = h.id;
        if (delivery == null) {
          expect(
            (await handovers[from].setMeeting(
              h.id,
              point,
              idempotencyKey: key(),
            ) as CommandError).code,
            DomainErrorCode.invalidTransactionTransition,
          );
          final context = (await SupabaseTransactionQueryRepository(rpcs[to])
              .getTransactionDetails(transaction))!;
          expect(context.canReviewDirectHandover, isTrue);
          expect(context.canPrepareDirectHandover, isFalse);
          receivingId = context.directHandover!.id;
          expect(receivingId, h.id);
          expect(
            await SupabaseTransactionQueryRepository(rpcs[3])
                .getTransactionDetails(transaction),
            isNull,
          );
        }
        final paths = await handovers[to].getEvidencePaths(receivingId);
        expect(paths, [path]);
        final signed = await HandoverEvidenceStorage(clients[to])
            .createSignedUrl(path);
        expect((await http.get(Uri.parse(signed))).statusCode, 200);
        expect(await handovers[3].getEvidencePaths(h.id), isEmpty);
        await expectLater(
          HandoverEvidenceStorage(clients[3]).createSignedUrl(path),
          throwsA(anything),
        );
        _ok(
          await handovers[to].confirmReceipt(
            receivingId,
            idempotencyKey: key(),
          ),
        );
        expect(
          (await SupabaseTransactionQueryRepository(a)
                  .getTransactionDetails(transaction))!
              .directHandover,
          isNull,
        );
      }

      await leg(txn.id, 0, courier, books[0].$3, delivery: task.id);
      expect(
        (await admin
            .from('materials')
            .select('holder_id')
            .eq('id', books[0].$1.id)
            .single())['holder_id'],
        users[courier],
      );
      await leg(txn.id, courier, receiver, books[0].$3, delivery: task.id);
      expect(
        (await SupabaseTransactionQueryRepository(a)
                .getTransactionDetails(txn.id))!
            .transaction
            .status,
        TransactionStatus.borrowing,
      );
      _ok(
        await SupabaseBorrowRepository(rpcs[receiver])
            .requestReturn(txn.id, idempotencyKey: key()),
      );
      expect(
        (await admin
            .from('materials')
            .select('holder_id')
            .eq('id', books[0].$1.id)
            .single())['holder_id'],
        users[receiver],
      );
      await leg(txn.id, receiver, 0, books[0].$3);
      expect(
        (await SupabaseTransactionQueryRepository(a)
                .getTransactionDetails(txn.id))!
            .transaction
            .status,
        TransactionStatus.completed,
      );
      expect(
        (await admin
                .from('materials')
                .select('owner_id,holder_id')
                .eq('id', books[0].$1.id)
                .single())
            .values
            .toSet(),
        {users[0]},
      );

      final donate = _ok(
        await requests[0].approveRequest(
          donateRequest.id,
          idempotencyKey: key(),
        ),
      );
      await leg(donate.id, 0, 1, books[1].$3);
      final soldRequest = _ok(
        await requests[1].createRequest(
          CreateRequestInput(listingId: books[2].$2.listing.id),
          idempotencyKey: key(),
        ),
      );
      final sell = _ok(
        await requests[0].approveRequest(soldRequest.id, idempotencyKey: key()),
      );
      expect(
        (await handovers[0].createHandover(
          transactionId: sell.id,
          toUserId: users[1],
          idempotencyKey: key(),
        ) as CommandError).code,
        DomainErrorCode.paymentNotConfirmed,
      );
      _ok(
        await SupabaseSellerPaymentRepository(b)
            .reportBuyerTransfer(sell.id, idempotencyKey: key()),
      );
      _ok(
        await SupabaseSellerPaymentRepository(a)
            .confirmSellerPayment(sell.id, idempotencyKey: key()),
      );
      await leg(sell.id, 0, 1, books[2].$3);
      for (final book in books.skip(1).take(2)) {
        expect(
          (await admin
                  .from('materials')
                  .select('owner_id,holder_id')
                  .eq('id', book.$1.id)
                  .single())
              .values
              .toSet(),
          {users[1]},
        );
        expect(
          (await admin
              .from('listings')
              .select('status')
              .eq('id', book.$2.listing.id)
              .single())['status'],
          'ARCHIVED',
        );
        expect(
          _ok(
            await SupabaseMaterialQrRepository(b)
                .ensureQr(book.$1.id, idempotencyKey: key()),
          ).payload,
          book.$3,
        );
        expect(
          (await SupabaseMaterialQrRepository(
            a,
          ).ensureQr(book.$1.id, idempotencyKey: key()) as CommandError).code,
          DomainErrorCode.forbidden,
        );
      }
      expect(
        (await SupabaseHomeRepository(a).getOverview()).activeTransactionCount,
        0,
      );
      expect(
        await SupabaseNotificationQueryRepository(rpcs[3]).getUnreadCount(),
        0,
      );
      // Sự cố trong cửa sổ hợp lệ của SELL đã hoàn tất: chỉ A/B nhận thông
      // báo. Courier từng giao BORROW khác không tự có quyền xem Issue này.
      final issueA = SupabaseIssueRepository(a);
      final issueB = SupabaseIssueRepository(b);
      final issue = _ok(
        await issueB.reportIssue(
          CreateIssueInput(
            transactionId: sell.id,
            type: IssueType.other,
            reason: 'QA private reason',
          ),
          idempotencyKey: key(),
        ),
      );
      expect(
        await SupabaseIssueQueryRepository(rpcs[3])
            .getIssueDetails(issue.issue.id),
        isNull,
      );
      final proposal = _ok(
        await issueA.proposeResolution(
          issue.issue.id,
          'Hai ben da kiem tra',
          idempotencyKey: key(),
        ),
      );
      final revision = proposal.proposal!.revision;
      _ok(
        await issueB.confirmResolution(
          issue.issue.id,
          revision,
          idempotencyKey: key(),
        ),
      );
      expect(
        _ok(
          await issueA.confirmResolution(
            issue.issue.id,
            revision,
            idempotencyKey: key(),
          ),
        ).issue.status,
        IssueStatus.resolved,
      );
      for (final i in [0, 1]) {
        final notices =
            (await SupabaseNotificationQueryRepository(rpcs[i])
                    .getMyNotifications())
                .where((n) => n.entityId == issue.issue.id)
                .toList();
        expect(notices.where((n) => n.type == 'ISSUE_RESOLVED'), hasLength(1));
        expect(
          notices.any((n) => n.safePreview.contains('QA private reason')),
          isFalse,
        );
      }
      expect(
        await SupabaseNotificationQueryRepository(rpcs[3]).getUnreadCount(),
        0,
      );
      // BORROW trực tiếp cả hai chiều dùng ID nhận từ read model SCR-14,
      // không nhập đường dẫn/ID riêng và không lẫn lượt giao ban đầu với lượt trả.
      final directRequest = _ok(
        await requests[1].createRequest(
          CreateRequestInput(
            listingId: books[3].$2.listing.id,
            requestedBorrowDays: 7,
          ),
          idempotencyKey: key(),
        ),
      );
      final directTxn = _ok(
        await requests[0].approveRequest(
          directRequest.id,
          idempotencyKey: key(),
        ),
      );
      await leg(directTxn.id, 0, 1, books[3].$3);
      _ok(
        await SupabaseBorrowRepository(b)
            .requestReturn(directTxn.id, idempotencyKey: key()),
      );
      await leg(directTxn.id, 1, 0, books[3].$3);
      expect(
        (await SupabaseTransactionQueryRepository(a)
                .getTransactionDetails(directTxn.id))!
            .transaction
            .status,
        TransactionStatus.completed,
      );
      // Hai lệnh đồng thời cùng key vẫn chỉ có một receipt server.
      final parallel = await Future.wait(
        List.generate(
          2,
          (_) =>
              SupabaseNotificationRepository(a)
                  .markAllRead(idempotencyKey: 'parallel-all'),
        ),
      );
      expect(
        (parallel[0] as CommandOk<int>).data,
        (parallel[1] as CommandOk<int>).data,
      );
      expect(
        await admin
            .from('command_receipts')
            .select('idempotency_key')
            .eq('actor_id', users[0])
            .eq('command_name', 'mark_all_notifications_read')
            .eq('idempotency_key', 'parallel-all'),
        hasLength(1),
      );
    },
    skip: !(local || cloud),
    timeout: const Timeout(Duration(minutes: 6)),
  );
}
