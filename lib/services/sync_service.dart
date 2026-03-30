import '../database/database_helper.dart';
import 'api_client.dart';

class SyncService {
  static final SyncService _instance = SyncService._internal();
  factory SyncService() => _instance;
  SyncService._internal();

  final ApiClient _api = ApiClient();
  final DatabaseHelper _db = DatabaseHelper();

  Future<void> syncAll() async {
    await syncCustomers();
    await syncAppointments();
    await syncEquipments();
    await syncOrders();
    await syncExpenses();
  }

  Future<void> syncCustomers() async {
    try {
      final resp = await _api.get('/api/customers');
      final List data = resp.data as List;
      await _db.clearTable('customers');
      for (final item in data) {
        final map = Map<String, dynamic>.from(item as Map);
        await _db.insertOrReplace('customers', {
          'id': map['id'],
          'name': map['name'],
          'phone': map['phone'],
          'email': map['email'],
          'created_at': map['created_at'],
        });
      }
    } catch (_) {}
  }

  Future<void> syncAppointments() async {
    try {
      final resp = await _api.get('/api/appointments');
      final List data = resp.data as List;
      await _db.clearTable('appointments');
      for (final item in data) {
        final map = Map<String, dynamic>.from(item as Map);
        await _db.insertOrReplace('appointments', {
          'id': map['id'],
          'customer_id': map['customer_id'],
          'date': map['date'],
          'time': map['time'],
          'service_type': map['service_type'],
          'status': map['status'],
          'notes': map['notes'],
          'created_at': map['created_at'],
        });
      }
    } catch (_) {}
  }

  Future<void> syncEquipments() async {
    try {
      final resp = await _api.get('/api/equipments');
      final List data = resp.data as List;
      final ids = <int>[];
      for (final item in data) {
        final map = Map<String, dynamic>.from(item as Map);
        ids.add(map['id'] as int);
        await _db.insertOrReplace('equipments', {
          'id': map['id'],
          'name': map['name'],
          'count': map['count'],
        });
      }
      await _db.deleteNotIn('equipments', ids);
    } catch (_) {}
  }

  Future<void> syncExpenses() async {
    try {
      final resp = await _api.get('/api/expenses');
      final List data = resp.data as List;
      await _db.clearTable('expenses');
      for (final item in data) {
        final map = Map<String, dynamic>.from(item as Map);
        await _db.insertOrReplace('expenses', {
          'id': map['id'],
          'amount': map['amount'],
          'date': map['date'],
          'description': map['description'],
          'created_at': map['created_at'],
        });
      }
    } catch (_) {}
  }

  Future<void> syncOrders() async {
    try {
      final resp = await _api.get('/api/orders');
      final List data = resp.data as List;

      final orderIds = <int>[];
      final dayIds = <int>[];
      final staffIds = <int>[];
      final staffEquipIds = <int>[];

      for (final item in data) {
        final map = Map<String, dynamic>.from(item as Map);
        final orderId = await _db.insertOrReplace('orders', {
          'id': map['id'],
          'customer_name': map['customer_name'],
          'customer_phone': map['customer_phone'],
          'total_amount': map['total_amount'],
          'paid_amount': map['paid_amount'],
          'remaining_amount': map['remaining_amount'],
          'order_type_id': map['order_type_id'],
          'created_at': map['created_at'],
        });
        orderIds.add(orderId);

        final days = (map['days'] as List?) ?? [];
        for (final d in days) {
          final day = Map<String, dynamic>.from(d as Map);
          dayIds.add(day['id'] as int);
          await _db.insertOrReplace('order_days', {
            'id': day['id'],
            'order_id': orderId,
            'date': day['date'],
            'address': day['address'],
            'daily_price': day['daily_price'],
            'time': day['time'],
          });
        }

        final staff = (map['staff'] as List?) ?? [];
        for (final s in staff) {
          final st = Map<String, dynamic>.from(s as Map);
          staffIds.add(st['id'] as int);
          await _db.insertOrReplace('order_staff', {
            'id': st['id'],
            'order_id': orderId,
            'user_id': st['user_id'] ?? 0,
          });
        }
      }

      // prune deleted items
      await _db.deleteNotIn('orders', orderIds);
      await _db.deleteNotIn('order_days', dayIds);
      await _db.deleteNotIn('order_staff', staffIds);
      await _db.deleteNotIn('order_staff_equipment', staffEquipIds);
    } catch (_) {}
  }
}
