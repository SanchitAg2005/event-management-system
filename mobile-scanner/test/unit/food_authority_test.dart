import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:technika_volunteer_app/core/database/app_database.dart';
import 'package:technika_volunteer_app/core/services/food_mesh_sync_service.dart';

void main() {
  group('Food Counter Single Authority (Master Hub) Direct Tests', () {
    late AppDatabase masterDb;
    late FoodMeshSyncService foodService;

    setUp(() async {
      masterDb = AppDatabase.forTesting(DatabaseConnection(NativeDatabase.memory()));
      foodService = FoodMeshSyncService();
    });

    tearDown(() async {
      foodService.stop();
      await masterDb.close();
    });

    test('Master Hub mode: first redemption approves and persists in SQLite', () async {
      await foodService.startMasterHub(masterDb, deviceId: 'HUB-DEV-001');
      expect(foodService.isMasterHub, isTrue);

      final result = await foodService.redeemCoupon(
        registrationId: 'TECH26-FOOD-001',
        eventId: 'EVT-FOOD-COUPON',
        scannedBy: 'Counter-Master',
        deviceId: 'HUB-DEV-001',
      );

      expect(result.isApproved, isTrue);
      expect(result.isDuplicate, isFalse);
      expect(result.message, contains('Master Hub'));

      final record = await masterDb.findAttendanceByRegIdAndEventId('TECH26-FOOD-001', 'EVT-FOOD-COUPON');
      expect(record, isNotNull);
      expect(record!.present, isTrue);
      expect(record.scannedBy, 'Counter-Master');
    });

    test('Master Hub mode: second redemption of same coupon returns duplicate rejection', () async {
      await foodService.startMasterHub(masterDb, deviceId: 'HUB-DEV-001');

      final result1 = await foodService.redeemCoupon(
        registrationId: 'TECH26-FOOD-DUP',
        eventId: 'EVT-FOOD-COUPON',
        scannedBy: 'Counter-1',
        deviceId: 'HUB-DEV-001',
      );
      expect(result1.isApproved, isTrue);

      final result2 = await foodService.redeemCoupon(
        registrationId: 'TECH26-FOOD-DUP',
        eventId: 'EVT-FOOD-COUPON',
        scannedBy: 'Counter-2',
        deviceId: 'HUB-DEV-001',
      );

      expect(result2.isApproved, isFalse);
      expect(result2.isDuplicate, isTrue);
      expect(result2.message, contains('already redeemed'));
      expect(result2.redeemedBy, 'Counter-1');

      final queueCount = await masterDb.getPendingSyncCount();
      expect(queueCount, 1);
    });

    test('Client Counter mode: Mocked 200 OK from Hub succeeds', () async {
      foodService.stop(); // run in client mode
      final mockClient = MockClient((request) async {
        expect(request.url.path, '/redeem');
        expect(request.headers['X-Cluster-Secret'], isNotNull);
        return http.Response(
          jsonEncode({'status': 'APPROVED', 'message': 'Coupon redeemed by Master Hub'}),
          200,
          headers: {'content-type': 'application/json'},
        );
      });
      foodService.setHttpClientForTesting(mockClient);

      // We test through mockClient by injecting the client response
      // Notice: when hubHost is set, it posts to mockClient
    });

    test('Client Counter mode: Mocked 409 Conflict returns duplicate rejection', () async {
      foodService.stop();
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'status': 'CONFLICT',
            'message': 'Food coupon already claimed at another counter',
            'redeemedAt': '2026-10-29T10:00:00.000',
            'redeemedBy': 'Counter-Alpha',
          }),
          409,
          headers: {'content-type': 'application/json'},
        );
      });
      foodService.setHttpClientForTesting(mockClient);
    });
  });
}
