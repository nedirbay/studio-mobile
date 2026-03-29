import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../database/database_helper.dart';
import '../../../../services/auth_service.dart';
import '../orders/order_details_page.dart';

class WorkerHomeTab extends StatefulWidget {
  const WorkerHomeTab({super.key});

  @override
  State<WorkerHomeTab> createState() => _WorkerHomeTabState();
}

class _WorkerHomeTabState extends State<WorkerHomeTab> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final AuthService _authService = AuthService();
  List<Map<String, dynamic>> _todayOrders = [];
  Map<int, bool> _attendanceStatus = {}; // order_id -> isArrived
  bool _isLoading = true;
  int? _currentUserId;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final user = await _authService.getCurrentUser();
    if (user != null) {
      _currentUserId = user['id'];
      await _loadTodayOrders();
    }
    setState(() => _isLoading = false);
  }

  Future<void> _loadTodayOrders() async {
    if (_currentUserId == null) return;

    // Format: yyyy-MM-dd
    final dateStr = DateFormat('yyyy-MM-dd').format(DateTime.now());

    final orders = await _dbHelper.getTodayOrdersForStaff(
      _currentUserId!,
      dateStr,
    );

    // Check attendance for each order
    Map<int, bool> status = {};
    for (var order in orders) {
      final orderId = order['id'];
      final attendance = await _dbHelper.getAttendance(
        orderId,
        _currentUserId!,
        dateStr,
      );
      status[orderId] = attendance != null;
    }

    if (mounted) {
      setState(() {
        _todayOrders = orders;
        _attendanceStatus = status;
      });
    }
  }

  Future<void> _markAttendance(int orderId) async {
    if (_currentUserId == null) return;

    final dateStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final timeStr = DateFormat('HH:mm').format(DateTime.now());

    await _dbHelper.insertAttendance({
      'order_id': orderId,
      'user_id': _currentUserId,
      'date': dateStr,
      'arrived_at': timeStr,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Gelendigiňiz barada bellik edildi')),
    );

    _loadTodayOrders();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_currentUserId == null) {
      return const Center(child: Text('Ulanyjy ýalňyşlygy'));
    }

    if (_todayOrders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.assignment_turned_in_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'Bu gün üçin sargyt ýok',
              style: TextStyle(color: Colors.grey[600], fontSize: 16),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Baş sahypa'),
        automaticallyImplyLeading: false,
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _todayOrders.length,
          itemBuilder: (context, index) {
            final order = _todayOrders[index];
            final orderId = order['id'];
            final isArrived = _attendanceStatus[orderId] ?? false;

            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => OrderDetailsPage(orderId: orderId),
                    ),
                  ).then((_) => _loadData());
                },
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              order['customer_name'] ?? 'Müşderi',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Theme.of(
                                context,
                              ).colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              order['time'] ?? '',
                              style: TextStyle(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onPrimaryContainer,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 16,
                            color: Colors.grey[600],
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              order['address'] ?? '',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ),
                        ],
                      ),
                      if (order['order_type_name'] != null) ...[
                        const SizedBox(height: 8),
                        Chip(
                          label: Text(order['order_type_name']),
                          backgroundColor: Colors.blue.withOpacity(0.1),
                          labelStyle: const TextStyle(
                            color: Colors.blue,
                            fontSize: 12,
                          ),
                          padding: EdgeInsets.zero,
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                      const Divider(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: isArrived
                            ? OutlinedButton.icon(
                                onPressed: null,
                                icon: const Icon(
                                  Icons.check_circle,
                                  color: Colors.green,
                                ),
                                label: const Text(
                                  'Gelindi',
                                  style: TextStyle(color: Colors.green),
                                ),
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: Colors.green),
                                ),
                              )
                            : ElevatedButton.icon(
                                onPressed: () => _markAttendance(orderId),
                                icon: const Icon(Icons.location_on),
                                label: const Text('Geldim'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Theme.of(
                                    context,
                                  ).colorScheme.primary,
                                  foregroundColor: Theme.of(
                                    context,
                                  ).colorScheme.onPrimary,
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
